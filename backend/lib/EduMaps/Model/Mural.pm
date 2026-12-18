package EduMaps::Model::Mural;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(encode_json decode_json);

# #953 (épico #962): o Mural Público da Escola, a base.
#
# O Mural não cria conteúdo: publica a PROJEÇÃO de um objeto que a escola já
# registra na gestão. Cada tipo (ação, meta, documento, parceria, reunião,
# consulta, demonstrativo do PDDE; #955 a #960) se registra aqui com:
#
#   rotulo    => 'Ação do plano'
#   projetar  => sub ($dbh, $cod_inep, $origem_id) -> { titulo, ... } ou undef
#                (undef: a origem não existe mais, ou não é desta escola)
#   publicavel=> sub ($dbh, $cod_inep, $origem_id, $projecao) -> undef ou o motivo
#                (opcional: a regra do tipo, ex. parceria só com CNPJ)
#   total     => sub ($dbh, $cod_inep) -> quantos objetos publicáveis a escola tem
#                (o denominador "N de M", público por decisão do developer)
#   campos    => { ler    => sub ($dbh, $cod_inep, $origem_id) -> {..},
#                  salvar => sub ($dbh, $cod_inep, $origem_id, $dados) -> undef ou o erro }
#                (opcional: o que só o Mural usa, ex. o cargo do responsável da ação)
#   contestavel => 1   (opcional: a página pública oferece "contestar esta
#                informação", MP-07; #957, a parceria)
#
# A projeção passa SEMPRE pelo filtro de dados pessoais (pii_problemas) antes
# de ir ao ar: CPF, e-mail, telefone e as chaves que nunca vão a público.
# A entrada acompanha a origem (atualizar); se a origem some, vira histórico:
# sai do feed e fica guardada com quem publicou e quando (MP-09).

our $VERSAO = 'mural-v1';

our $SELO  = 'Dado autodeclarado pela gestão da escola';
our $AVISO = 'Publicação voluntária da escola. Não substitui o portal de transparência da prefeitura ou do estado.';

our @ORDEM = qw(acao meta documento parceria reuniao consulta pdde);
our %TIPOS;   # tipo => { rotulo, projetar, publicavel?, total? }

our $POR_PAGINA = 20;

# #957 (MP-07): o prazo de resposta da contestação (15 dias, decisão do
# developer em 17/12) e o limite de envios por origem em 24 horas.
our $PRAZO_CONTESTACAO_DIAS = 15;
our $LIMITE_CONTESTACOES_DIA = 3;

sub registrar_tipo ($class, $tipo, %def) {
  die "tipo do Mural desconhecido: $tipo" unless grep { $_ eq $tipo } @ORDEM;
  die "tipo $tipo sem projetar" unless ref $def{projetar} eq 'CODE';
  $TIPOS{$tipo} = { rotulo => $def{rotulo} // $tipo, %def };
  return 1;
}

sub tipos ($class) { [ grep { $TIPOS{$_} } @ORDEM ] }

# ---------------------------------------------------------------------------
# O filtro de dados pessoais (o gate da LGPD, MP-01 a MP-04)
# ---------------------------------------------------------------------------

# Chaves que nunca vão a público, em qualquer nível da projeção.
our %CHAVES_PROIBIDAS = map { $_ => 1 } qw(
  cpf email e_mail telefone celular whatsapp contato contatos
  responsavel_externo nome_responsavel_externo endereco_pessoal
  ata ata_texto pauta_texto resposta respostas resposta_livre
  participantes aluno alunos nome_aluno
);

my $RE_CPF   = qr/(?<![\d.\/-])(?:\d{3}\.\d{3}\.\d{3}-\d{2}|\d{11})(?![\d\/-])/;
my $RE_EMAIL = qr/[\w.+-]+@[\w-]+\.[\w.-]+/;
my $RE_FONE  = qr/(?<!\d)(?:\(?\d{2}\)?\s?)?9?\d{4}-\d{4}(?!\d)/;

# Lista de problemas da projeção ([] = pode ir ao ar). Cada um: { caminho, motivo }.
sub pii_problemas ($class, $v, $caminho = '') {
  my @p;
  if (ref $v eq 'HASH') {
    for my $k (sort keys %$v) {
      my $c = length $caminho ? "$caminho.$k" : $k;
      push @p, { caminho => $c, motivo => 'campo que nunca vai a público' } if $CHAVES_PROIBIDAS{ lc $k };
      push @p, @{ $class->pii_problemas($v->{$k}, $c) };
    }
  }
  elsif (ref $v eq 'ARRAY') {
    my $i = 0;
    push @p, @{ $class->pii_problemas($_, "$caminho\[" . $i++ . ']') } for @$v;
  }
  elsif (defined $v && !ref $v) {
    push @p, { caminho => $caminho, motivo => 'parece um CPF' }      if $v =~ $RE_CPF;
    push @p, { caminho => $caminho, motivo => 'parece um e-mail' }   if $v =~ $RE_EMAIL;
    push @p, { caminho => $caminho, motivo => 'parece um telefone' } if $v =~ $RE_FONE;
  }
  return \@p;
}

# ---------------------------------------------------------------------------
# Gestor: prévia, publicar, despublicar, estado
# ---------------------------------------------------------------------------

sub _tipo ($class, $tipo) { $TIPOS{ $tipo // '' } }

# A projeção e se pode ir ao ar: { tipo, rotulo, origem_id, conteudo, pode, problemas, motivo }
# undef se o tipo não existe ou a origem não é desta escola.
sub previa ($class, $dbh, $cod_inep, $tipo, $origem_id) {
  my $t = $class->_tipo($tipo) or return undef;
  my $proj = $t->{projetar}->($dbh, $cod_inep, $origem_id) or return undef;
  my $prob   = $class->pii_problemas($proj);
  my $motivo = $t->{publicavel} ? $t->{publicavel}->($dbh, $cod_inep, $origem_id, $proj) : undef;
  return {
    tipo => $tipo, rotulo => $t->{rotulo}, origem_id => 0 + $origem_id,
    conteudo => $proj, selo => $SELO,
    ($t->{campos} ? (campos => $t->{campos}{ler}->($dbh, $cod_inep, $origem_id)) : ()),
    pode => (!@$prob && !defined $motivo) ? \1 : \0,
    problemas => $prob, motivo => $motivo,
  };
}

# Grava o que só o Mural usa (campos do tipo). Devolve { ok => 1, previa } ou { erro, status }.
# A entrada já publicada acompanha (atualizar).
sub salvar_campos ($class, $dbh, $cod_inep, $tipo, $origem_id, $dados) {
  my $t = $class->_tipo($tipo) or return { erro => 'Tipo desconhecido.', status => 404 };
  return { erro => 'Este tipo não tem campos próprios do Mural.', status => 404 } unless $t->{campos};
  $t->{projetar}->($dbh, $cod_inep, $origem_id)
    or return { erro => 'Objeto não encontrado nesta escola.', status => 404 };
  my $erro = $t->{campos}{salvar}->($dbh, $cod_inep, $origem_id, $dados // {});
  return { erro => $erro, status => 400 } if defined $erro;
  $class->atualizar($dbh, $cod_inep);
  return { ok => 1, previa => $class->previa($dbh, $cod_inep, $tipo, $origem_id) };
}

sub _auditar ($class, $dbh, $entrada_id, $acao, $gestor_id) {
  $dbh->do('INSERT INTO clean.mural_auditoria (entrada_id, acao, gestor_id) VALUES (?, ?, ?)',
    undef, $entrada_id, $acao, $gestor_id);
}

# Publica (ou republica) a projeção. Devolve { ok => 1, entrada } ou { erro, status, previa }.
sub publicar ($class, $dbh, $cod_inep, $tipo, $origem_id, $gestor_id) {
  my $pv = $class->previa($dbh, $cod_inep, $tipo, $origem_id)
    // return { erro => 'Objeto não encontrado nesta escola.', status => 404 };
  return { erro => 'Esta entrada não pode ir ao Mural.', status => 422, previa => $pv } unless ${ $pv->{pode} };
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef, $cod_inep, $tipo, $origem_id, encode_json($pv->{conteudo}), $gestor_id);
    INSERT INTO clean.mural_entradas (cod_inep, tipo, origem_id, conteudo, publicado_por)
    VALUES (?, ?, ?, ?::jsonb, ?)
    ON CONFLICT (cod_inep, tipo, origem_id) DO UPDATE
       SET estado = 'publicado', conteudo = EXCLUDED.conteudo, publicado_em = now(),
           atualizado_em = now(), publicado_por = EXCLUDED.publicado_por,
           despublicado_em = NULL, despublicado_por = NULL
    RETURNING id
    SQL
  $class->_auditar($dbh, $id, 'publicou', $gestor_id);
  return { ok => 1, entrada => $class->entrada($dbh, $id) };
}

sub despublicar ($class, $dbh, $cod_inep, $tipo, $origem_id, $gestor_id) {
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef, $gestor_id, $cod_inep, $tipo, $origem_id);
    UPDATE clean.mural_entradas
       SET estado = 'despublicado', despublicado_em = now(), despublicado_por = ?, atualizado_em = now()
     WHERE cod_inep = ? AND tipo = ? AND origem_id = ? AND estado = 'publicado'
    RETURNING id
    SQL
  return { erro => 'Esta entrada não está no Mural.', status => 404 } unless $id;
  $class->_auditar($dbh, $id, 'despublicou', $gestor_id);
  return { ok => 1, entrada => $class->entrada($dbh, $id) };
}

sub _linha ($r) {
  return undef unless $r;
  return {
    id => 0 + $r->{id}, tipo => $r->{tipo}, rotulo => ($TIPOS{ $r->{tipo} } // {})->{rotulo} // $r->{tipo},
    origem_id => 0 + $r->{origem_id}, estado => $r->{estado},
    conteudo => (ref $r->{conteudo} ? $r->{conteudo} : decode_json($r->{conteudo})),
    primeira_publicacao => $r->{primeira_publicacao}, publicado_em => $r->{publicado_em},
    atualizado_em => $r->{atualizado_em}, despublicado_em => $r->{despublicado_em},
  };
}

my $COLS = q{id, tipo, origem_id, estado, conteudo::text AS conteudo,
             to_char(primeira_publicacao AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI:SS') AS primeira_publicacao,
             to_char(publicado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI:SS') AS publicado_em,
             to_char(atualizado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI:SS') AS atualizado_em,
             to_char(despublicado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI:SS') AS despublicado_em};

sub entrada ($class, $dbh, $id) {
  _linha($dbh->selectrow_hashref("SELECT $COLS FROM clean.mural_entradas WHERE id = ?", undef, $id));
}

# O estado de publicação de um objeto, para o controle na tela de origem:
# { publicado => bool, publicado_em, primeira_publicacao } (nunca publicado: publicado falso).
sub estado ($class, $dbh, $cod_inep, $tipo, $origem_id) {
  my $e = _linha($dbh->selectrow_hashref(
    "SELECT $COLS FROM clean.mural_entradas WHERE cod_inep = ? AND tipo = ? AND origem_id = ?",
    undef, $cod_inep, $tipo, $origem_id));
  return { publicado => \0 } unless $e;
  return { publicado => ($e->{estado} eq 'publicado' ? \1 : \0), estado => $e->{estado},
           publicado_em => $e->{publicado_em}, primeira_publicacao => $e->{primeira_publicacao} };
}

# ---------------------------------------------------------------------------
# A entrada acompanha a origem
# ---------------------------------------------------------------------------

# Reprojeta as entradas publicadas da escola: a origem mudou, a entrada muda
# (a primeira publicação fica); a origem sumiu, vira histórico; a projeção nova
# não passa no filtro, sai do ar (despublicada pelo sistema). Devolve as contagens.
sub atualizar ($class, $dbh, $cod_inep) {
  my %n = (atualizadas => 0, historico => 0, retiradas => 0);
  my $rows = $dbh->selectall_arrayref(
    q{SELECT id, tipo, origem_id, conteudo::text AS conteudo FROM clean.mural_entradas WHERE cod_inep = ? AND estado = 'publicado'},
    { Slice => {} }, $cod_inep);
  for my $r (@$rows) {
    my $t = $TIPOS{ $r->{tipo} } or next;   # tipo sem registro: fica como está
    my $proj = $t->{projetar}->($dbh, $cod_inep, $r->{origem_id});
    if (!$proj) {
      $dbh->do(q{UPDATE clean.mural_entradas SET estado = 'historico', atualizado_em = now() WHERE id = ?}, undef, $r->{id});
      $class->_auditar($dbh, $r->{id}, 'virou_historico', undef);
      $n{historico}++;
      next;
    }
    my $motivo = $t->{publicavel} ? $t->{publicavel}->($dbh, $cod_inep, $r->{origem_id}, $proj) : undef;
    if (@{ $class->pii_problemas($proj) } || defined $motivo) {
      $dbh->do(q{UPDATE clean.mural_entradas SET estado = 'despublicado', despublicado_em = now(), atualizado_em = now() WHERE id = ?},
        undef, $r->{id});
      $class->_auditar($dbh, $r->{id}, 'despublicou', undef);
      $n{retiradas}++;
      next;
    }
    my $novo = encode_json($proj);
    next if _canon($novo) eq _canon($r->{conteudo});
    $dbh->do(q{UPDATE clean.mural_entradas SET conteudo = ?::jsonb, atualizado_em = now() WHERE id = ?}, undef, $novo, $r->{id});
    $class->_auditar($dbh, $r->{id}, 'atualizou', undef);
    $n{atualizadas}++;
  }
  return \%n;
}

# JSON canônico (chaves ordenadas) para comparar a projeção nova com a guardada.
sub _canon ($json) {
  my $d = decode_json($json);
  my $c; $c = sub ($v) {
    return '{' . join(',', map { encode_json("$_") . ':' . $c->($v->{$_}) } sort keys %$v) . '}' if ref $v eq 'HASH';
    return '[' . join(',', map { $c->($_) } @$v) . ']' if ref $v eq 'ARRAY';
    return encode_json($v);
  };
  return $c->($d);
}

# ---------------------------------------------------------------------------
# O contador (painel do gestor) e o denominador (página pública)
# ---------------------------------------------------------------------------

# { tipo => { rotulo, publicados, total } } e os totais. total: objetos
# publicáveis que a escola tem (o denominador "3 de 12"), quando o tipo sabe contar.
sub contador ($class, $dbh, $cod_inep) {
  my %pub = map { ($_->[0] => 0 + $_->[1]) } @{ $dbh->selectall_arrayref(
    q{SELECT tipo, count(*) FROM clean.mural_entradas WHERE cod_inep = ? AND estado = 'publicado' GROUP BY 1},
    undef, $cod_inep) };
  my %por;
  my ($p, $t) = (0, 0);
  for my $tipo (@{ $class->tipos }) {
    my $def = $TIPOS{$tipo};
    my $tot = $def->{total} ? 0 + $def->{total}->($dbh, $cod_inep) : undef;
    $por{$tipo} = { rotulo => $def->{rotulo}, publicados => $pub{$tipo} // 0, total => $tot };
    $p += $pub{$tipo} // 0;
    $t += $tot // 0;
  }
  return { por_tipo => \%por, publicados => $p, publicaveis => $t, nao_publicados => ($t > $p ? $t - $p : 0) };
}

# ---------------------------------------------------------------------------
# Os campos da entrada em texto simples (#954: a página pública)
# ---------------------------------------------------------------------------

# A ordem e o rótulo de cada campo que os tipos projetam. Campo fora da lista
# não aparece na página (o tipo novo acrescenta aqui o que mostra).
our @CAMPOS = (
  [ data => 'Data' ], [ deliberacoes => 'Deliberações' ], [ conselho => 'Conselho escolar' ],
  [ periodo => 'Período' ], [ total_respostas => 'Respostas' ], [ metodologia => 'Metodologia' ],
  [ situacao => 'Situação' ], [ prazo => 'Prazo' ], [ concluida_em => 'Concluída em' ],
  [ plano => 'Plano' ], [ objetivo => 'Objetivo' ], [ meta => 'Meta' ],
  [ responsavel => 'Responsável' ], [ resumo => 'Resumo' ],
  [ indicador => 'Indicador' ], [ unidade => 'Unidade' ], [ sentido => 'Sentido' ],
  [ linha_base => 'Linha de base' ], [ alvo => 'Alvo' ], [ ultima_medicao => 'Última medição' ],
  [ evidencias => 'Evidências' ],
  [ cnpj => 'CNPJ' ], [ assunto => 'Assunto' ], [ finalidade => 'Finalidade' ], [ vigencia => 'Vigência' ],
  [ base_legal => 'Base legal' ], [ cadastro => 'Cadastro' ], [ area => 'Área de atuação' ],
  [ tipo_documento => 'Tipo' ], [ versao => 'Versão' ], [ versao_data => 'Data da versão' ],
);

sub _data_br ($v) { $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : $v }

sub _num_br ($v) {
  my ($i, $d) = split /\./, (0 + $v) . '';
  1 while $i =~ s/^(-?\d+)(\d{3})/$1.$2/;
  return defined $d ? "$i,$d" : $i;
}

sub _valor_texto ($k, $v) {
  return undef unless defined $v && $v ne '';
  if (ref $v eq 'ARRAY') {
    return undef unless @$v;
    return join '; ', map { ref $_ eq 'HASH' ? ($_->{titulo} ? "$_->{tipo}: $_->{titulo}" : $_->{tipo}) : $_ } @$v;
  }
  if (ref $v eq 'HASH') {
    return defined $v->{valor}
      ? _num_br($v->{valor}) . ' (' . join(', ', grep { defined } _data_br($v->{referencia} // ''), $v->{origem}) . ')'
      : undef;
  }
  return _num_br($v) if $v =~ /^-?\d+(?:\.\d+)?$/ && $k ne 'unidade';
  return _data_br($v);
}

# [ [rótulo, texto], ... ] dos campos que a entrada tem, na ordem de @CAMPOS.
sub campos_texto ($class, $conteudo) {
  my @l;
  for my $c (@CAMPOS) {
    my $t = _valor_texto($c->[0], $conteudo->{ $c->[0] });
    push @l, [ $c->[1], $t ] if defined $t;
  }
  return \@l;
}

# ---------------------------------------------------------------------------
# A página pública
# ---------------------------------------------------------------------------

# O feed: só as publicadas, cronológico (a mais recente primeiro), filtro por
# tipo, paginado; com o selo, o aviso e o denominador por tipo.
sub feed ($class, $dbh, $cod_inep, %o) {
  # #961 (MP-05): suspenso pela rede ou no período eleitoral, nada vai ao ar
  # (sem apagar nada). Conferido a cada pedido: sai do ar na hora.
  require EduMaps::Model::Mural::Rede;
  if (my $off = EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $cod_inep)) {
    return { cod_inep => 0 + $cod_inep, versao => $VERSAO, selo => $SELO, aviso => $AVISO, fora_do_ar => $off,
             tipo => undef, pagina => 1, por_pagina => $POR_PAGINA, total => 0, denominador => {}, entradas => [] };
  }
  $class->atualizar($dbh, $cod_inep);
  my $tipo   = (defined $o{tipo} && $TIPOS{ $o{tipo} }) ? $o{tipo} : undef;
  my $pg     = $o{pagina} // 1;
  my $pagina = ($pg =~ /^\d+$/ && $pg > 0) ? 0 + $pg : 1;
  my ($total) = $dbh->selectrow_array(
    q{SELECT count(*) FROM clean.mural_entradas WHERE cod_inep = ? AND estado = 'publicado' AND (?::text IS NULL OR tipo = ?)},
    undef, $cod_inep, $tipo, $tipo);
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $cod_inep, $tipo, $tipo, $POR_PAGINA, ($pagina - 1) * $POR_PAGINA);
    SELECT $COLS FROM clean.mural_entradas
     WHERE cod_inep = ? AND estado = 'publicado' AND (?::text IS NULL OR tipo = ?)
     ORDER BY publicado_em DESC, id DESC
     LIMIT ? OFFSET ?
    SQL
  my @ent = map {
    my $e = _linha($_);
    my $o = +{ map { ($_ => $e->{$_}) } qw(tipo rotulo conteudo primeira_publicacao atualizado_em) };
    $o->{id} = $e->{id} if $o{com_id};   # #981: só a página HTML (as imagens ligadas); a API pública não expõe o id
    if (($TIPOS{ $e->{tipo} } // {})->{contestavel}) {
      $o->{contestar} = $e->{id};    # o que o formulário de contestação envia
      $o->{contestacoes} = $class->_contestacoes_publicas($dbh, $e->{id});
    }
    $o;
  } @$rows;
  my $c = $class->contador($dbh, $cod_inep);
  return {
    cod_inep => 0 + $cod_inep, versao => $VERSAO, selo => $SELO, aviso => $AVISO,
    tipo => $tipo, pagina => $pagina, por_pagina => $POR_PAGINA, total => 0 + $total,
    denominador => { map { ($_ => { rotulo => $c->{por_tipo}{$_}{rotulo},
                                     publicados => $c->{por_tipo}{$_}{publicados},
                                     total => $c->{por_tipo}{$_}{total} }) } keys %{ $c->{por_tipo} } },
    entradas => \@ent,
  };
}

# ---------------------------------------------------------------------------
# A contestação (#957, MP-07)
# ---------------------------------------------------------------------------

# O que a página pública mostra de cada contestação: a data e a resposta da
# escola; sem resposta, "aguardando" até o prazo e "sem_resposta" depois. O
# texto de quem contestou não vai (fica para o gestor).
sub _contestacoes_publicas ($class, $dbh, $entrada_id) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $PRAZO_CONTESTACAO_DIAS, $PRAZO_CONTESTACAO_DIAS, $entrada_id);
    SELECT to_char(criada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS em,
           to_char((criada_em + make_interval(days => ?)) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS prazo,
           resposta,
           to_char(respondida_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS respondida_em,
           (resposta IS NULL AND now() > criada_em + make_interval(days => ?)) AS vencida
      FROM clean.mural_contestacoes WHERE entrada_id = ? ORDER BY criada_em, id
    SQL
  return [ map {
    +{ em => $_->{em},
       (defined $_->{resposta}
         ? (estado => 'respondida', resposta => $_->{resposta}, respondida_em => $_->{respondida_em})
         : (estado => ($_->{vencida} ? 'sem_resposta' : 'aguardando'), prazo => $_->{prazo})) }
  } @$rows ];
}

# Registra a contestação de uma entrada publicada e contestável. origem_hash
# identifica a origem sem guardar o IP (o limite de envios por dia).
sub contestar ($class, $dbh, $cod_inep, $entrada_id, $texto, $origem_hash) {
  return { erro => 'Entrada não encontrada.', status => 404 } unless defined $entrada_id && $entrada_id =~ /^\d+$/;
  my ($tipo) = $dbh->selectrow_array(
    q{SELECT tipo FROM clean.mural_entradas WHERE id = ? AND cod_inep = ? AND estado = 'publicado'},
    undef, $entrada_id, $cod_inep);
  return { erro => 'Entrada não encontrada.', status => 404 } unless $tipo && ($TIPOS{$tipo} // {})->{contestavel};
  require EduMaps::Model::Mural::Rede;
  return { erro => 'O Mural está fora do ar.', status => 404 } if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $cod_inep);
  $texto = '' unless defined $texto && !ref $texto;
  $texto =~ s/^\s+|\s+$//g;
  return { erro => 'Explique a contestação em 20 a 1000 caracteres.', status => 400 }
    if length $texto < 20 || length $texto > 1000;
  my ($n) = $dbh->selectrow_array(
    q{SELECT count(*) FROM clean.mural_contestacoes WHERE origem_hash = ? AND criada_em > now() - interval '24 hours'},
    undef, $origem_hash);
  return { erro => 'Muitas contestações enviadas daqui hoje. Tente amanhã.', status => 429 } if $n >= $LIMITE_CONTESTACOES_DIA;
  $dbh->do(q{INSERT INTO clean.mural_contestacoes (entrada_id, texto, origem_hash) VALUES (?, ?, ?)},
    undef, $entrada_id, $texto, $origem_hash);
  return { ok => 1 };
}

# As contestações da escola, para o gestor (com o texto), as sem resposta primeiro.
sub contestacoes ($class, $dbh, $cod_inep) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $PRAZO_CONTESTACAO_DIAS, $cod_inep);
    SELECT c.id, c.texto, c.resposta, e.tipo, e.conteudo->>'titulo' AS titulo, e.estado AS entrada_estado,
           to_char(c.criada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS em,
           to_char((c.criada_em + make_interval(days => ?)) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS prazo,
           to_char(c.respondida_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS respondida_em
      FROM clean.mural_contestacoes c JOIN clean.mural_entradas e ON e.id = c.entrada_id
     WHERE e.cod_inep = ?
     ORDER BY (c.resposta IS NULL) DESC, c.criada_em DESC, c.id DESC
     LIMIT 200
    SQL
  return [ map { +{ %$_, id => 0 + $_->{id} } } @$rows ];
}

sub contestacoes_pendentes ($class, $dbh, $cod_inep) {
  my ($n) = $dbh->selectrow_array(<<~'SQL', undef, $cod_inep);
    SELECT count(*) FROM clean.mural_contestacoes c JOIN clean.mural_entradas e ON e.id = c.entrada_id
     WHERE e.cod_inep = ? AND c.resposta IS NULL
    SQL
  return 0 + $n;
}

# O gestor responde (a resposta é pública: passa pelo filtro de dados pessoais).
sub responder ($class, $dbh, $cod_inep, $id, $resposta, $gestor_id) {
  $resposta = '' unless defined $resposta && !ref $resposta;
  $resposta =~ s/^\s+|\s+$//g;
  return { erro => 'A resposta tem de 5 a 1000 caracteres.', status => 400 } if length $resposta < 5 || length $resposta > 1000;
  my $prob = $class->pii_problemas({ resposta_publica => $resposta });
  return { erro => 'A resposta é pública e ' . $prob->[0]{motivo} . '. Tire o dado pessoal.', status => 422 } if @$prob;
  my $n = $dbh->do(<<~'SQL', undef, $resposta, $gestor_id, $id, $cod_inep);
    UPDATE clean.mural_contestacoes c SET resposta = ?, respondida_em = now(), respondida_por = ?
      FROM clean.mural_entradas e
     WHERE c.id = ? AND e.id = c.entrada_id AND e.cod_inep = ?
    SQL
  return { erro => 'Contestação não encontrada.', status => 404 } unless $n && $n > 0;
  return { ok => 1 };
}

1;
