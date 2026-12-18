package EduMaps::Model::Mural::Identidade;
use Mojo::Base -strict, -signatures;
use utf8;
use Unicode::Normalize ();
use Mojo::JSON ();
use Mojo::URL;
use Mojo::File ();
use Digest::SHA ();
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Imagem;

# #980 (rodada PZ): a identidade da escola no Mural.
#
#   * os links das redes sociais (PZ-03): só links, nunca o feed embutido; de
#     domínios aceitos, em https; a rede escolhe quais redes as escolas podem
#     ligar (PZ-05);
#   * a capa (PZ-01, PZ-02, PZ-04, PZ-09, PZ-10): uma imagem, sem pessoa
#     identificável, com a declaração a cada envio e o texto alternativo; o
#     arquivo publicado é o conferido e limpo (Mural::Imagem);
#   * a galeria (#981, PZ-06): até 12 imagens, na ordem da escola, com a data
#     da foto; cada uma pode ser ligada a uma entrada publicada (ação, meta,
#     parceria, PDDE) e aparece nela. Com a entrada fora do ar, a imagem sai
#     também. A rede permite ou não a galeria (PZ-05): desligada, sai do ar;
#   * o pedido de retirada (PZ-08): sem login; a imagem sai do ar no primeiro
#     pedido, até a escola ou a rede revisar. A rede vê os pedidos no painel
#     dela, retira e repõe qualquer imagem (PZ-02). A imagem retirada pela
#     rede só a rede repõe.
#
# O fora do ar da rede (#961: suspensão e período eleitoral) tira também a
# capa e os links: quem lê confere Mural::Rede->fora_do_ar antes.

# As redes aceitas, na ordem da tela. `hosts`: o host exato; `sufixos`: o
# host termina com um deles (os sites oficiais).
our @REDES = (
  { rede => 'instagram', rotulo => 'Instagram', hosts => [qw(instagram.com www.instagram.com)] },
  { rede => 'facebook',  rotulo => 'Facebook',  hosts => [qw(facebook.com www.facebook.com m.facebook.com)] },
  { rede => 'youtube',   rotulo => 'YouTube',   hosts => [qw(youtube.com www.youtube.com m.youtube.com)] },
  { rede => 'tiktok',    rotulo => 'TikTok',    hosts => [qw(tiktok.com www.tiktok.com)] },
  { rede => 'site',      rotulo => 'Site oficial', sufixos => [qw(.gov.br .edu.br)] },
);
our %REDE = map { ($_->{rede} => $_) } @REDES;

our $DECLARACAO = 'Declaro que a imagem não mostra criança, adolescente ou outra pessoa identificável, '
  . 'nem nomes, símbolos ou slogans de gestão (promoção pessoal).';
our $AVISO_LINKS = 'Perfis mantidos pela escola. O EduMaps não confere o conteúdo deles.';
our $ALT_MIN = 10;
our $ALT_MAX = 200;
our $LIMITE_PEDIDOS_DIA = 3;
our $LIMITE_GALERIA = 12;
our @TIPOS_LIGAVEIS = qw(acao meta parceria pdde);   # #981 (PZ-06)
our $AVISO_PDDE = 'Na foto do PDDE, não mostre marca, sala ou local de guarda dos equipamentos: mostre a obra ou o espaço.';

sub _trim ($v) { $v = '' unless defined $v && !ref $v; $v =~ s/^\s+|\s+$//g; $v }

# ---------------------------------------------------------------------------
# As redes sociais
# ---------------------------------------------------------------------------

# A rede (tp_dependencia, co_municipio) da escola, pelo Censo mais recente.
sub rede_da_escola ($class, $dbh, $inep) {
  my $r = $dbh->selectrow_arrayref(<<~'SQL', undef, $inep);
    SELECT tp_dependencia, co_municipio FROM clean.censo_escolas
     WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  return $r ? [ 0 + $r->[0], 0 + $r->[1] ] : undef;
}

# As redes que a rede permite (sem linha: todas).
sub redes_permitidas ($class, $dbh, $dep, $mun) {
  my ($arr) = $dbh->selectrow_array(
    q{SELECT redes FROM clean.mural_rede_redes_sociais WHERE tp_dependencia = ? AND co_municipio = ?}, undef, $dep, $mun);
  return [ map { $_->{rede} } @REDES ] unless $arr;
  my %ok = map { ($_ => 1) } @$arr;
  return [ grep { $ok{$_} } map { $_->{rede} } @REDES ];
}

sub redes_permitidas_escola ($class, $dbh, $inep) {
  my $r = $class->rede_da_escola($dbh, $inep) // return [ map { $_->{rede} } @REDES ];
  return $class->redes_permitidas($dbh, @$r);
}

# undef (ok) ou [status, erro].
sub definir_redes ($class, $dbh, $gid, $dep, $mun, $redes) {
  return [ 400, 'Informe a lista de redes.' ] unless ref $redes eq 'ARRAY';
  my %v = map { ($_ => 1) } grep { defined && !ref && $REDE{$_} } @$redes;
  return [ 400, 'Rede desconhecida.' ] if grep { !defined || ref || !$REDE{$_} } @$redes;
  my @lista = grep { $v{$_} } map { $_->{rede} } @REDES;
  $dbh->do(<<~'SQL', undef, $dep, $mun, \@lista, $gid);
    INSERT INTO clean.mural_rede_redes_sociais (tp_dependencia, co_municipio, redes, definido_por)
    VALUES (?, ?, ?, ?)
    ON CONFLICT (tp_dependencia, co_municipio)
    DO UPDATE SET redes = EXCLUDED.redes, definido_em = now(), definido_por = EXCLUDED.definido_por
    SQL
  return undef;
}

# A URL normalizada, se é da rede e aceitável; senão { erro }.
sub conferir_link ($class, $rede, $url) {
  my $def = $REDE{ $rede // '' } // return { erro => 'Rede desconhecida.' };
  $url = _trim($url);
  return { erro => "O endereço do $def->{rotulo} está vazio." } unless length $url;
  return { erro => 'O endereço passa de 300 caracteres.' } if length $url > 300;
  return { erro => 'O endereço tem espaços ou caracteres inválidos.' } if $url =~ /[\s<>"'\\]/ || $url =~ /[^\x21-\x7E]/;
  my $u = Mojo::URL->new($url);
  return { erro => 'Use o endereço completo, começando com https://.' } unless ($u->scheme // '') eq 'https';
  return { erro => 'O endereço não pode ter usuário, senha ou porta.' } if defined $u->userinfo || defined $u->port;
  my $host = lc($u->host // '');
  my $ok = $def->{hosts} ? (grep { $host eq $_ } @{ $def->{hosts} })
                         : (grep { length($host) > length($_) && substr($host, -length $_) eq $_ } @{ $def->{sufixos} });
  unless ($ok) {
    return { erro => $def->{sufixos}
      ? 'O site oficial precisa ser um endereço .gov.br ou .edu.br.'
      : "O endereço não é do $def->{rotulo} ($def->{hosts}[0])." };
  }
  return { erro => "Informe o perfil da escola no $def->{rotulo}, não só o endereço do site." }
    if $def->{hosts} && ($u->path->to_string eq '' || $u->path->to_string eq '/');
  $u->host($host);
  return { url => $u->to_string };
}

# Os links gravados (todos, para o gestor).
sub links ($class, $dbh, $inep) {
  my ($j) = $dbh->selectrow_array(q{SELECT links::text FROM clean.mural_identidade WHERE cod_inep = ?}, undef, $inep);
  my $l = defined $j ? (eval { Mojo::JSON::decode_json($j) } // []) : [];
  return [ grep { ref eq 'HASH' && $REDE{ $_->{rede} // '' } } @$l ];
}

# Grava a lista inteira ([{rede, url}], uma por rede). { links } ou { erro, status }.
sub salvar_links ($class, $dbh, $inep, $links, $gid) {
  return { erro => 'Informe a lista de links.', status => 400 } unless ref $links eq 'ARRAY';
  my %perm = map { ($_ => 1) } @{ $class->redes_permitidas_escola($dbh, $inep) };
  my (%visto, @ok);
  for my $l (@$links) {
    return { erro => 'Cada link tem a rede e o endereço.', status => 400 } unless ref $l eq 'HASH';
    my $rede = $l->{rede} // '';
    next if !length _trim($l->{url});    # vazio: sem link desta rede
    my $def = $REDE{$rede} // return { erro => 'Rede desconhecida.', status => 400 };
    return { erro => "A secretaria de educação não permite links do $def->{rotulo} no Mural.", status => 400 } unless $perm{$rede};
    return { erro => "Só um link do $def->{rotulo}.", status => 400 } if $visto{$rede}++;
    my $c = $class->conferir_link($rede, $l->{url});
    return { erro => $c->{erro}, status => 400 } if $c->{erro};
    push @ok, { rede => $rede, url => $c->{url} };
  }
  my $ord = 0;
  my %pos = map { ($_->{rede} => $ord++) } @REDES;
  @ok = sort { $pos{ $a->{rede} } <=> $pos{ $b->{rede} } } @ok;
  $dbh->do(<<~'SQL', undef, $inep, Mojo::JSON::encode_json(\@ok), $gid);
    INSERT INTO clean.mural_identidade (cod_inep, links, atualizado_por) VALUES (?, ?::jsonb, ?)
    ON CONFLICT (cod_inep) DO UPDATE SET links = EXCLUDED.links, atualizado_em = now(), atualizado_por = EXCLUDED.atualizado_por
    SQL
  return { links => \@ok };
}

# ---------------------------------------------------------------------------
# A capa
# ---------------------------------------------------------------------------

my $COLS_IMG = q{id, cod_inep, papel, caminho, mime, largura, altura, tamanho, texto_alt, ordem, entrada_id, data_foto::text AS data_foto,
  to_char(enviada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS enviada_em,
  to_char(retirada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS retirada_em, retirada_por, retirada_motivo,
  to_char(revisada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS revisada_em, revisada_pela};

sub _imagem_json ($r, %o) {
  return undef unless $r;
  my $i = { map { ($_ => $r->{$_}) } qw(id papel mime largura altura tamanho texto_alt enviada_em) };
  $i->{$_} += 0 for qw(id largura altura tamanho);
  $i->{retirada} = defined $r->{retirada_em}
    ? { em => $r->{retirada_em}, por => $r->{retirada_por}, motivo => ($r->{retirada_por} eq 'rede' ? $r->{retirada_motivo} : undef) }
    : undef;
  # #984 (PE-01): revisada, a imagem fica no ar nos pedidos seguintes
  $i->{revisada} = defined $r->{revisada_em} ? { em => $r->{revisada_em}, pela => $r->{revisada_pela} } : undef;
  if ($r->{papel} eq 'galeria') {
    $i->{ordem} = 0 + ($r->{ordem} // 0);
    $i->{entrada_id} = defined $r->{entrada_id} ? 0 + $r->{entrada_id} : undef;
    $i->{data_foto} = $r->{data_foto};
  }
  $i->{url} = $o{url} if $o{url};
  return $i;
}

sub _capa_row ($dbh, $inep) {
  $dbh->selectrow_hashref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE cod_inep = ? AND papel = 'capa' AND removida_em IS NULL}, undef, $inep);
}

# A imagem ativa (não removida) desta escola, ou undef.
sub imagem ($class, $dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE id = ? AND cod_inep = ? AND removida_em IS NULL}, undef, $id, $inep);
}

# Se a imagem está no ar na página pública: não retirada; na galeria, a rede
# permite e a entrada ligada (se houver) está publicada. O fora do ar da rede
# é conferido à parte.
sub _visivel ($class, $dbh, $inep, $r) {
  return 0 if defined $r->{retirada_em};
  return 1 if $r->{papel} eq 'capa';
  return 0 unless $class->galeria_permitida_escola($dbh, $inep);
  return 1 unless defined $r->{entrada_id};
  my ($pub) = $dbh->selectrow_array(q{SELECT estado = 'publicado' FROM clean.mural_entradas WHERE id = ? AND cod_inep = ?},
    undef, $r->{entrada_id}, $inep);
  return $pub ? 1 : 0;
}

# O arquivo de uma imagem no ar (para a página pública): { caminho, mime } ou undef.
sub arquivo_publico ($class, $dbh, $inep, $id) {
  my $r = $class->imagem($dbh, $inep, $id) // return undef;
  return undef unless $class->_visivel($dbh, $inep, $r);
  require EduMaps::Model::Mural::Rede;
  return undef if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  return { caminho => $r->{caminho}, mime => $r->{mime} };
}

# ---------------------------------------------------------------------------
# A galeria (#981)
# ---------------------------------------------------------------------------

sub galeria_permitida ($class, $dbh, $dep, $mun) {
  my ($p) = $dbh->selectrow_array(
    q{SELECT permitida FROM clean.mural_rede_galeria WHERE tp_dependencia = ? AND co_municipio = ?}, undef, $dep, $mun);
  return defined $p ? ($p ? 1 : 0) : 1;
}

sub galeria_permitida_escola ($class, $dbh, $inep) {
  my $r = $class->rede_da_escola($dbh, $inep) // return 1;
  return $class->galeria_permitida($dbh, @$r);
}

# undef (ok) ou [status, erro].
sub definir_galeria ($class, $dbh, $gid, $dep, $mun, $permitida) {
  return [ 400, 'Informe se a galeria é permitida (true ou false).' ] unless defined $permitida;
  $dbh->do(<<~'SQL', undef, $dep, $mun, ($permitida ? 1 : 0), $gid);
    INSERT INTO clean.mural_rede_galeria (tp_dependencia, co_municipio, permitida, definido_por) VALUES (?, ?, ?::int::boolean, ?)
    ON CONFLICT (tp_dependencia, co_municipio)
    DO UPDATE SET permitida = EXCLUDED.permitida, definido_em = now(), definido_por = EXCLUDED.definido_por
    SQL
  return undef;
}

# As entradas publicadas a que uma imagem pode se ligar: [{ id, tipo, rotulo, titulo }].
sub entradas_ligaveis ($class, $dbh, $inep) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, \@TIPOS_LIGAVEIS);
    SELECT id, tipo, conteudo::text AS conteudo FROM clean.mural_entradas
     WHERE cod_inep = ? AND estado = 'publicado' AND tipo = ANY(?)
     ORDER BY publicado_em DESC, id DESC
    SQL
  # o conteúdo pelo decode_json (como em Mural::_linha): o ->> devolve bytes sem decodificar
  return [ map { +{ id => 0 + $_->{id}, tipo => $_->{tipo}, titulo => Mojo::JSON::decode_json($_->{conteudo})->{titulo},
                    rotulo => ($EduMaps::Model::Mural::TIPOS{ $_->{tipo} } // {})->{rotulo} // $_->{tipo} } } @$rows ];
}

# A entrada e a data de uma imagem da galeria. ([entrada_id|undef, data|undef]) ou { erro }.
sub _ligacao ($class, $dbh, $inep, $o) {
  my $ent = $o->{entrada_id};
  $ent = undef if defined $ent && !ref $ent && $ent eq '';
  if (defined $ent) {
    return { erro => 'Entrada inválida.' } unless !ref $ent && $ent =~ /^\d+$/;
    my %ok = map { ($_->{id} => 1) } @{ $class->entradas_ligaveis($dbh, $inep) };
    return { erro => 'A imagem só se liga a uma ação, meta, parceria ou PDDE publicados no Mural desta escola.' } unless $ok{$ent};
  }
  my $data = _trim($o->{data_foto});
  if (length $data) {
    return { erro => 'Informe a data da foto (AAAA-MM-DD).' } unless $data =~ /^\d{4}-\d{2}-\d{2}$/;
    my ($valida, $futura, $antiga) = eval {
      $dbh->selectrow_array(q{SELECT true, ?::date > (now() AT TIME ZONE 'America/Sao_Paulo')::date, ?::date < '2000-01-01'}, undef, $data, $data) };
    return { erro => 'Data da foto inexistente.' } unless $valida;
    return { erro => 'A data da foto não pode ser no futuro.' } if $futura;
    return { erro => 'A data da foto é antiga demais.' } if $antiga;
  }
  return [ (defined $ent ? 0 + $ent : undef), (length $data ? $data : undef) ];
}

sub _galeria_rows ($dbh, $inep) {
  $dbh->selectall_arrayref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE cod_inep = ? AND papel = 'galeria' AND removida_em IS NULL ORDER BY ordem, id},
    { Slice => {} }, $inep);
}

# Uma imagem nova na galeria. $o: { texto_alt, declaracao, entrada_id?, data_foto?, base }.
sub salvar_galeria ($class, $dbh, $inep, $bytes, $o, $gid) {
  return { erro => 'A secretaria de educação não permite a galeria no Mural das escolas da rede.', status => 403 }
    unless $class->galeria_permitida_escola($dbh, $inep);
  return { erro => "A galeria tem no máximo $LIMITE_GALERIA imagens. Apague uma antes de enviar outra.", status => 409 }
    if @{ _galeria_rows($dbh, $inep) } >= $LIMITE_GALERIA;
  my $lig = $class->_ligacao($dbh, $inep, $o);
  return { erro => $lig->{erro}, status => 400 } if ref $lig eq 'HASH';
  return $class->_salvar_imagem($dbh, $inep, 'galeria', $bytes, { %$o, entrada_id => $lig->[0], data_foto => $lig->[1] }, $gid);
}

# Muda o texto alternativo, a entrada ou a data de uma imagem da galeria.
sub editar_imagem ($class, $dbh, $inep, $id, $o, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return { erro => 'Imagem não encontrada.', status => 404 };
  return { erro => 'Só as imagens da galeria têm entrada e data.', status => 400 } if $r->{papel} ne 'galeria';
  my $alt = exists $o->{texto_alt} ? _trim($o->{texto_alt}) : $r->{texto_alt};
  my $e = $class->_alt_erro($alt, $class->_nome_escola($dbh, $inep));
  return { erro => $e, status => 400 } if $e;
  my $lig = $class->_ligacao($dbh, $inep, {
    entrada_id => (exists $o->{entrada_id} ? $o->{entrada_id} : $r->{entrada_id}),
    data_foto  => (exists $o->{data_foto} ? $o->{data_foto} : $r->{data_foto}) });
  return { erro => $lig->{erro}, status => 400 } if ref $lig eq 'HASH';
  $dbh->do(q{UPDATE clean.mural_imagens SET texto_alt = ?, entrada_id = ?, data_foto = ? WHERE id = ?}, undef, $alt, @$lig, $r->{id});
  return { imagem => _imagem_json($class->imagem($dbh, $inep, $id)) };
}

# A ordem da galeria: a lista inteira dos ids, na ordem nova.
sub ordenar ($class, $dbh, $inep, $ids) {
  return { erro => 'Informe a lista das imagens.', status => 400 } unless ref $ids eq 'ARRAY';
  my @atuais = map { $_->{id} } @{ _galeria_rows($dbh, $inep) };
  my @novos = grep { defined && !ref && /^\d+$/ } @$ids;
  return { erro => 'A lista precisa ter todas as imagens da galeria, cada uma uma vez.', status => 400 }
    unless @novos == @$ids && join(',', sort { $a <=> $b } @novos) eq join(',', sort { $a <=> $b } @atuais);
  my $i = 0;
  $dbh->do(q{UPDATE clean.mural_imagens SET ordem = ? WHERE id = ?}, undef, ++$i, $_) for @novos;
  return { ok => 1 };
}

# Os cargos de autoridade (PE-04, PZ-02): citar o prefeito ou o vereador na
# foto da escola é promoção pessoal (Constituição, art. 37, § 1º). O órgão
# ("Secretaria Municipal de Educação", "sala da secretaria") segue aceito: só
# o cargo de pessoa ("secretário de", "secretária municipal de") é recusado.
# "Secretaria", sem acento, é o órgão; no feminino, só "secretária" recusa.
our $AUTORIDADE_MSG = 'Não cite autoridades: é promoção pessoal (Constituição, art. 37, § 1º). Descreva o lugar ou a obra.';
my $RE_AUTORIDADE = qr/
    \b(?:vice[\s-]?)?prefeit[oa]s?\b
  | \bsecret(?:[aá]rios?|árias?)\s+(?:(?:municipal|estadual|adjunt[oa])\s+)?d[eoa]s?\b
  | \bvereador(?:a|as|es)?\b
  | \bdeputad[oa]s?\b
  | \b(?:vice[\s-]?)?governador(?:a|as|es)?\b
  | \bsenador(?:a|as|es)?\b
  | \bpresidente\s+da\s+c[aâ]mara\b
  | \bpresidente\s+da\s+rep[uú]blica\b
  | \bprimeiras?[\s-]damas?\b
  | \bministr[oa]s?\b
  | \bemendas?\s+parlamentar(?:es)?\b
/xi;

# #998 (GM-01): o cargo em nome de lugar é homenagem, não a pessoa: "Escola
# Estadual Governador Valadares", "EMEF Prefeito João", "Praça Senador
# Pompeu", "Avenida Governador Roberto Silveira". 2,0% das escolas públicas
# têm um cargo no nome (Censo 2025). O cargo passa quando vem logo depois de
# uma palavra de lugar ou de escola (com "Municipal", "de Ensino
# Fundamental"… no meio) e antes de um nome com maiúscula. "Com o prefeito",
# "visita do deputado Fulano" seguem recusados: o artigo ou a preposição
# antes do cargo não é lugar.
my $CARGO_HOMENAGEM = qr/(?i:(?:vice[\s-]?)?prefeit[oa]|vereador[a]?|deputad[oa]|(?:vice[\s-]?)?governador[a]?|senador[a]?|ministr[oa])/;
my $LUGAR = qr/
    (?i:\b(?:rua|avenida|av\.?|pra[çc]a|travessa|rodovia|estrada|alameda|largo|viaduto|ponte|parque|bairro|vila|conjunto|residencial
          |escola|col[ée]gio|creche|centro|unidade|gin[áa]sio|est[áa]dio|biblioteca|instituto|grupo\s+escolar))
  | \b(?:E\.?\s?M\.?|EMEF|EMEI|EMEIF|EMEB|EMEFM|EE|EEEF|EEEM|EEF|EEB|CEI|CMEI|CEMEI|NEI|UEF|UEB|CIEP|CAIC|CEU|CEEJA|CEF|CED|CE|ETE)(?=\s)
/x;
my $MEIO = qr/(?:\s+(?i:municipal|estadual|federal|de|do|da|ensino|fundamental|m[ée]dio|infantil|educa[çc][ãa]o|integral|tempo|e|escolar|b[áa]sica|unidade|centro|ii|i))*/;
my $HOMENAGEM = qr/($LUGAR$MEIO\s+)$CARGO_HOMENAGEM(?=\s+\p{Lu})/;

# O texto sem acento, com o mesmo comprimento (letra por letra, na forma
# composta): as posições achadas nele valem no original.
sub _sem_acento ($s) {
  return join '', map { (my $d = Unicode::Normalize::NFD($_)) =~ s/\p{Mn}//g; length $d == 1 ? $d : $_ } split //, $s;
}

my $CARGO_NOME = qr/(?:vice[\s-]?)?(?:prefeit[oa]s?|vereador(?:a|as|es)?|deputad[oa]s?|governador(?:a|as|es)?|senador(?:a|as|es)?|ministr[oa]s?)/;
my %NAO_NOME = map { ($_ => 1) } qw(de do da dos das e em no na o a);

# #998 (GM-01): o nome da própria escola, do Censo. O cargo que nele vem com
# um nome ("E M E F PREFEITO RAIMUNDO SIQUEIRA", "MARIO COVAS JUNIOR
# GOVERNADOR") passa no texto da imagem quando vem com esse nome: é a
# homenagem (a Lei 6.454/1977 veda nome de pessoa viva em bem público), não a
# autoridade de hoje. Devolve os pares [cargo antes?, palavra] a isentar.
sub _homenagens_do_nome ($nome) {
  return () unless defined $nome && length $nome;
  my $n = lc _sem_acento(Unicode::Normalize::NFC($nome));
  my @w = split /[^\w]+/, $n;
  my @h;
  for my $i (0 .. $#w) {
    next unless $w[$i] =~ /^$CARGO_NOME$/;
    push @h, [ 1, $w[ $i + 1 ] ] if $i < $#w && !$NAO_NOME{ $w[ $i + 1 ] };
    push @h, [ 0, $w[ $i - 1 ] ] if $i > 0 && !$NAO_NOME{ $w[ $i - 1 ] } && length $w[ $i - 1 ] > 3;
    push @h, [ 1, $w[0] ] if $i > 0 && length $w[0] > 3 && !$NAO_NOME{ $w[0] };
  }
  return @h;
}

sub autoridade ($class, $texto, $nome_escola = undef) {
  return 0 unless defined $texto;
  my $t = Unicode::Normalize::NFC($texto);
  $t =~ s/$HOMENAGEM/$1/g;
  if (my @h = _homenagens_do_nome($nome_escola)) {
    my $n = lc _sem_acento($t);
    my @spans;
    # o nome inteiro, como no Censo (às vezes com o cargo no fim)
    my $nome = join ' ', grep { length } split /[^\w]+/, lc _sem_acento(Unicode::Normalize::NFC($nome_escola));
    (my $re_nome = quotemeta $nome) =~ s/\\ /[^\\w]+/g;
    push @spans, [ $-[0], $+[0] ] while $n =~ /\b$re_nome\b/g;
    for my $h (@h) {
      my $re = $h->[0] ? qr/\b$CARGO_NOME\s+\Q$h->[1]\E\b/ : qr/\b\Q$h->[1]\E\s+$CARGO_NOME\b/;
      push @spans, [ $-[0], $+[0] ] while $n =~ /$re/g;
    }
    substr($t, $_->[0], $_->[1] - $_->[0]) = ' ' x ($_->[1] - $_->[0]) for @spans;
  }
  return $t =~ $RE_AUTORIDADE ? 1 : 0;
}

# O nome da escola no Censo mais recente (a isenção da homenagem).
sub _nome_escola ($class, $dbh, $inep) {
  return scalar $dbh->selectrow_array(
    'SELECT no_entidade FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
}

sub _alt_erro ($class, $alt, $nome_escola = undef) {
  return "Descreva a imagem em $ALT_MIN a $ALT_MAX caracteres (o texto alternativo, para quem não vê a imagem)."
    if length $alt < $ALT_MIN || length $alt > $ALT_MAX;
  my $prob = EduMaps::Model::Mural->pii_problemas({ texto_alt => $alt });
  return "O texto alternativo $prob->[0]{motivo}: não escreva dado pessoal." if @$prob;
  return $AUTORIDADE_MSG if $class->autoridade($alt, $nome_escola);
  return undef;
}

# Grava a capa. $bytes: o arquivo enviado; $o: { texto_alt, declaracao, base }.
# { imagem } ou { erro, status }.
sub salvar_capa ($class, $dbh, $inep, $bytes, $o, $gid) {
  return $class->_salvar_imagem($dbh, $inep, 'capa', $bytes, $o, $gid);
}

# A gravação comum da capa e da galeria: a declaração, o texto alternativo, a
# conferência do arquivo. A capa substitui a anterior; a galeria vai ao fim.
sub _salvar_imagem ($class, $dbh, $inep, $papel, $bytes, $o, $gid) {
  return { erro => 'Marque a declaração: a imagem não mostra pessoa identificável nem promoção pessoal.', status => 400 }
    unless $o->{declaracao};
  my $alt = _trim($o->{texto_alt});
  my $e = $class->_alt_erro($alt, $class->_nome_escola($dbh, $inep));
  return { erro => $e, status => 400 } if $e;
  my $c = EduMaps::Model::Mural::Imagem->conferir($bytes);
  return { erro => $c->{erro}, status => 400 } if $c->{erro};

  my $sha = Digest::SHA::sha1_hex($c->{bytes});
  my $uuid = Digest::SHA::sha1_hex(join '|', time, $$, rand, $sha);
  my $rel  = "$inep/mural/$uuid.$c->{ext}";
  my $abs  = Mojo::File->new($o->{base}, $rel);
  my $ok = eval { $abs->dirname->make_path; $abs->spew($c->{bytes}); 1 };
  return { erro => 'Não foi possível salvar a imagem.', status => 500 } unless $ok;

  my $antiga = $papel eq 'capa' ? _capa_row($dbh, $inep) : undef;
  my $id = eval {
    $dbh->begin_work;
    $dbh->do(q{UPDATE clean.mural_imagens SET removida_em = now() WHERE id = ?}, undef, $antiga->{id}) if $antiga;
    my ($ordem) = $dbh->selectrow_array(
      q{SELECT coalesce(max(ordem), 0) + 1 FROM clean.mural_imagens WHERE cod_inep = ? AND papel = ? AND removida_em IS NULL}, undef, $inep, $papel);
    my ($novo) = $dbh->selectrow_array(<<~'SQL', undef, $inep, $papel, $rel, @{$c}{qw(mime largura altura tamanho)}, $sha, $alt, $DECLARACAO, $gid, $ordem, $o->{entrada_id}, $o->{data_foto});
      INSERT INTO clean.mural_imagens (cod_inep, papel, caminho, mime, largura, altura, tamanho, sha1, texto_alt, declaracao, enviada_por,
                                       ordem, entrada_id, data_foto)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
      SQL
    $dbh->commit;
    $novo;
  };
  unless ($id) {
    eval { $dbh->rollback };
    unlink "$abs";
    return { erro => 'Não foi possível gravar a imagem.', status => 500 };
  }
  unlink Mojo::File->new($o->{base}, $antiga->{caminho})->to_string if $antiga;
  return { imagem => _imagem_json($class->imagem($dbh, $inep, $id)) };
}

# Apaga uma imagem (a escola): removida, o arquivo também; resolve os pedidos.
# A retirada pela rede: a escola não apaga para repor (pode só apagar).
sub apagar ($class, $dbh, $inep, $id, $base, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return { erro => 'Imagem não encontrada.', status => 404 };
  $dbh->do(q{UPDATE clean.mural_imagens SET removida_em = now() WHERE id = ?}, undef, $r->{id});
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET resolvido_em = now(), resolvido_por = ?, decisao = 'apagar'
              WHERE imagem_id = ? AND resolvido_em IS NULL}, undef, $gid, $r->{id});
  unlink Mojo::File->new($base, $r->{caminho})->to_string;
  return { ok => 1 };
}

sub _abertos ($dbh, $id) {
  ($dbh->selectrow_array(q{SELECT count(*) FROM clean.mural_imagem_pedidos WHERE imagem_id = ? AND resolvido_em IS NULL}, undef, $id))[0];
}

# A escola repõe a imagem retirada por pedido (a retirada pela rede, não) ou,
# com a imagem no ar e pedidos na fila (#984), a mantém. Nos dois casos, a
# imagem fica revisada pela escola.
sub repor_escola ($class, $dbh, $inep, $id, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return { erro => 'Imagem não encontrada.', status => 404 };
  return { erro => 'A secretaria de educação retirou esta imagem; só ela pode repor.', status => 403 }
    if ($r->{retirada_por} // '') eq 'rede';
  return { erro => 'A imagem está no ar e não tem pedido aberto.', status => 409 }
    unless defined $r->{retirada_em} || _abertos($dbh, $r->{id});
  $class->_repor($dbh, $r, $gid, 'escola');
  return { imagem => _imagem_json($class->imagem($dbh, $inep, $id)) };
}

# Repõe (retirada) ou mantém (no ar, com pedidos na fila); resolve os pedidos e
# marca a revisão (#984).
sub _repor ($class, $dbh, $r, $gid, $pela) {
  my $decisao = defined $r->{retirada_em} ? 'repor' : 'manter';
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = NULL, retirada_por = NULL, retirada_gestor = NULL, retirada_motivo = NULL,
                     revisada_em = now(), revisada_por = ?, revisada_pela = ?
              WHERE id = ?}, undef, $gid, $pela, $r->{id});
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET resolvido_em = now(), resolvido_por = ?, decisao = ?
              WHERE imagem_id = ? AND resolvido_em IS NULL}, undef, $gid, $decisao, $r->{id});
}

# A rede retira (com o motivo) ou repõe. undef (ok) ou [status, erro].
sub retirar_rede ($class, $dbh, $inep, $id, $motivo, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return [ 404, 'Imagem não encontrada.' ];
  $motivo = _trim($motivo);
  return [ 400, 'Escreva o motivo da retirada (10 a 500 caracteres).' ] if length $motivo < 10 || length $motivo > 500;
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = now(), retirada_por = 'rede', retirada_gestor = ?, retirada_motivo = ?
              WHERE id = ?}, undef, $gid, $motivo, $r->{id});
  return undef;
}

sub repor_rede ($class, $dbh, $inep, $id, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return [ 404, 'Imagem não encontrada.' ];
  return [ 409, 'A imagem está no ar e não tem pedido aberto.' ] unless defined $r->{retirada_em} || _abertos($dbh, $r->{id});
  $class->_repor($dbh, $r, $gid, 'rede');
  return undef;
}

# ---------------------------------------------------------------------------
# O pedido de retirada (sem login)
# ---------------------------------------------------------------------------

sub pedir_retirada ($class, $dbh, $inep, $id, $motivo, $origem_hash) {
  my $r = $class->imagem($dbh, $inep, $id);
  return { erro => 'Imagem não encontrada.', status => 404 } unless $r && $class->_visivel($dbh, $inep, $r);
  require EduMaps::Model::Mural::Rede;
  return { erro => 'O Mural está fora do ar.', status => 404 } if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  $motivo = _trim($motivo);
  return { erro => 'Explique o motivo em 10 a 1000 caracteres.', status => 400 } if length $motivo < 10 || length $motivo > 1000;
  my ($n) = $dbh->selectrow_array(
    q{SELECT count(*) FROM clean.mural_imagem_pedidos WHERE origem_hash = ? AND criado_em > now() - interval '24 hours'},
    undef, $origem_hash);
  return { erro => 'Muitos pedidos enviados daqui hoje. Tente amanhã.', status => 429 } if $n >= $LIMITE_PEDIDOS_DIA;
  $dbh->begin_work;
  $dbh->do(q{INSERT INTO clean.mural_imagem_pedidos (imagem_id, motivo, origem_hash) VALUES (?, ?, ?)}, undef, $r->{id}, $motivo, $origem_hash);
  # #984 (PE-01): a imagem revisada fica no ar; o pedido vai à fila
  my $revisada = defined $r->{revisada_em};
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = now(), retirada_por = 'pedido' WHERE id = ? AND retirada_em IS NULL}, undef, $r->{id})
    unless $revisada;
  $dbh->commit;
  return { ok => 1, revisada => $revisada ? 1 : 0 };
}

# Os pedidos de uma imagem (para a escola e a rede), os abertos primeiro.
# #984 (PE-02): o que a escola precisa revisar, para o aviso no cartão do Mural:
# { fora_do_ar => imagens retiradas (por pedido ou pela rede), na_fila => imagens
# no ar (revisadas) com pedido aberto }.
sub pendencias ($class, $dbh, $inep) {
  my ($fora, $fila) = $dbh->selectrow_array(<<~'SQL', undef, $inep);
    SELECT count(*) FILTER (WHERE i.retirada_em IS NOT NULL),
           count(*) FILTER (WHERE i.retirada_em IS NULL AND EXISTS (
             SELECT 1 FROM clean.mural_imagem_pedidos p WHERE p.imagem_id = i.id AND p.resolvido_em IS NULL))
      FROM clean.mural_imagens i
     WHERE i.cod_inep = ? AND i.removida_em IS NULL
    SQL
  return { fora_do_ar => 0 + ($fora // 0), na_fila => 0 + ($fila // 0) };
}

sub pedidos ($class, $dbh, $id) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $id);
    SELECT id, motivo, to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS em, decisao,
           (resolvido_em IS NULL) AS aberto
      FROM clean.mural_imagem_pedidos WHERE imagem_id = ? ORDER BY resolvido_em IS NOT NULL, criado_em DESC LIMIT 50
    SQL
  $_->{id} += 0, $_->{aberto} = $_->{aberto} ? \1 : \0 for @$rows;
  return $rows;
}

# ---------------------------------------------------------------------------
# O que cada um vê
# ---------------------------------------------------------------------------

sub _regras ($class = undef) {
  { max_bytes => $EduMaps::Model::Mural::Imagem::MAX_BYTES, max_lado => $EduMaps::Model::Mural::Imagem::MAX_LADO,
    min_lado => $EduMaps::Model::Mural::Imagem::MIN_LADO, alt_min => $ALT_MIN, alt_max => $ALT_MAX,
    formatos => [qw(image/jpeg image/webp)], declaracao => $DECLARACAO }
}

sub redes_def ($class = undef) { [ map { +{ rede => $_->{rede}, rotulo => $_->{rotulo},
  exemplo => ($_->{hosts} ? "https://$_->{hosts}[1]/…" : 'https://….gov.br ou https://….edu.br') } } @REDES ] }

# Para o gestor: tudo, inclusive o retirado e os pedidos.
sub gestor ($class, $dbh, $inep) {
  my $capa = _imagem_json(_capa_row($dbh, $inep));
  $capa->{pedidos} = $class->pedidos($dbh, $capa->{id}) if $capa;
  my @gal = map { my $i = _imagem_json($_); $i->{pedidos} = $class->pedidos($dbh, $i->{id}); $i } @{ _galeria_rows($dbh, $inep) };
  return {
    capa => $capa,
    galeria => \@gal,
    galeria_permitida => ($class->galeria_permitida_escola($dbh, $inep) ? \1 : \0),
    limite_galeria => $LIMITE_GALERIA,
    entradas_ligaveis => $class->entradas_ligaveis($dbh, $inep),
    aviso_pdde => $AVISO_PDDE,
    links => $class->links($dbh, $inep),
    redes => redes_def(),
    redes_permitidas => $class->redes_permitidas_escola($dbh, $inep),
    regras => _regras(),
    aviso_links => $AVISO_LINKS,
  };
}

# Para a página pública: a capa no ar e os links permitidos. Fora do ar: nada.
sub publico ($class, $dbh, $inep) {
  require EduMaps::Model::Mural::Rede;
  return { capa => undef, links => [], galeria => [], por_entrada => {} } if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  my $r = _capa_row($dbh, $inep);
  my $capa = $r && !defined $r->{retirada_em} ? _imagem_json($r, url => "/mural/$inep/imagem/$r->{id}") : undef;
  my %perm = map { ($_ => 1) } @{ $class->redes_permitidas_escola($dbh, $inep) };
  my @links = map { +{ %$_, rotulo => $REDE{ $_->{rede} }{rotulo} } } grep { $perm{ $_->{rede} } } @{ $class->links($dbh, $inep) };
  my (@gal, %por);
  for my $g (grep { $class->_visivel($dbh, $inep, $_) } @{ _galeria_rows($dbh, $inep) }) {
    my $i = _imagem_json($g, url => "/mural/$inep/imagem/$g->{id}");
    defined $i->{entrada_id} ? push @{ $por{ $i->{entrada_id} } }, $i : push @gal, $i;
  }
  return { capa => $capa, links => \@links, aviso_links => $AVISO_LINKS, galeria => \@gal, por_entrada => \%por };
}

# ---------------------------------------------------------------------------
# Para a rede (#985, PE-03): a fila primeiro, as demais imagens por escola.
# Sempre um número fixo de consultas, qualquer que seja o número de imagens.
# ---------------------------------------------------------------------------

# Os pedidos abertos de várias imagens numa consulta só: { imagem_id => [...] }
# (até 50 por imagem, o mais recente primeiro).
sub _pedidos_abertos ($dbh, $ids) {
  return {} unless @$ids;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ids);
    SELECT imagem_id, id, motivo, em FROM (
      SELECT imagem_id, id, motivo, to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS em,
             row_number() OVER (PARTITION BY imagem_id ORDER BY criado_em DESC, id DESC) AS n
        FROM clean.mural_imagem_pedidos WHERE imagem_id = ANY(?) AND resolvido_em IS NULL) p
     WHERE n <= 50 ORDER BY imagem_id, n
    SQL
  my %por;
  push @{ $por{ $_->{imagem_id} } }, { id => 0 + $_->{id}, motivo => $_->{motivo}, em => $_->{em}, decisao => undef, aberto => \1 } for @$rows;
  return \%por;
}

sub _rede_json ($dbh, $rows) {
  my $ped = _pedidos_abertos($dbh, [ map { $_->{id} } @$rows ]);
  [ map {
    my $i = _imagem_json($_, url => "/api/rede/mural/imagens/$_->{id}");
    $i->{cod_inep} = 0 + $_->{cod_inep};
    $i->{pedidos} = $ped->{ $_->{id} } // [];
    $i;
  } @$rows ];
}

# A fila da rede: as imagens fora do ar (por pedido ou pela rede) e as que
# seguem no ar com pedido aberto, das escolas $ineps. O pedido mais antigo
# primeiro; as retiradas pela rede, sem pedido, no fim.
sub fila_rede ($class, $dbh, $ineps) {
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ineps);
    SELECT $COLS_IMG FROM (
      SELECT i.*, (SELECT min(p.criado_em) FROM clean.mural_imagem_pedidos p
                    WHERE p.imagem_id = i.id AND p.resolvido_em IS NULL) AS primeiro_pedido
        FROM clean.mural_imagens i
       WHERE i.cod_inep = ANY(?) AND i.removida_em IS NULL) i
     WHERE i.retirada_em IS NOT NULL OR i.primeiro_pedido IS NOT NULL
     ORDER BY i.primeiro_pedido NULLS LAST, i.retirada_em, i.id
    SQL
  return _rede_json($dbh, $rows);
}

# { cod_inep => { imagens => n, na_fila => n } }, numa consulta só.
sub contagem_rede ($class, $dbh, $ineps) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ineps);
    SELECT i.cod_inep, count(*) AS imagens,
           count(*) FILTER (WHERE i.retirada_em IS NOT NULL OR EXISTS (
             SELECT 1 FROM clean.mural_imagem_pedidos p WHERE p.imagem_id = i.id AND p.resolvido_em IS NULL)) AS na_fila
      FROM clean.mural_imagens i
     WHERE i.cod_inep = ANY(?) AND i.removida_em IS NULL
     GROUP BY 1
    SQL
  return { map { ($_->{cod_inep} => { imagens => 0 + $_->{imagens}, na_fila => 0 + $_->{na_fila} }) } @$rows };
}

# #1004 (rodada GM, GM-03): os pedidos de retirada das fotos do Mural no ano,
# nas escolas $ineps, para o documento da rede "para o conselho". Só os totais
# da rede: nunca por escola, nem o texto do pedido, nem a foto. Os pedidos
# são contados pela data em que chegaram (hora de Brasília); a decisão é a
# do pedido, e quem decidiu sai do papel da conta (a rede ou a escola).
sub retiradas_ano ($class, $dbh, $ineps, $ano) {
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $ineps, $ano);
    SELECT count(*) AS pedidos,
           count(*) FILTER (WHERE p.resolvido_em IS NULL) AS em_aberto,
           count(*) FILTER (WHERE p.decisao = 'apagar') AS apagados_pela_escola,
           count(*) FILTER (WHERE p.decisao IN ('repor', 'manter') AND g.access_role = 'rede') AS mantidos_pela_rede,
           count(*) FILTER (WHERE p.decisao IN ('repor', 'manter') AND g.access_role IS DISTINCT FROM 'rede') AS mantidos_pela_escola,
           count(DISTINCT p.imagem_id) AS fotos
      FROM clean.mural_imagem_pedidos p
      JOIN clean.mural_imagens i ON i.id = p.imagem_id
      LEFT JOIN clean.gestores g ON g.id = p.resolvido_por
     WHERE i.cod_inep = ANY(?) AND extract(year FROM p.criado_em AT TIME ZONE 'America/Sao_Paulo') = ?
    SQL
  my ($rede) = $dbh->selectrow_array(<<~'SQL', undef, $ineps, $ano);
    SELECT count(*) FROM clean.mural_imagens
     WHERE cod_inep = ANY(?) AND retirada_por = 'rede' AND removida_em IS NULL
       AND extract(year FROM retirada_em AT TIME ZONE 'America/Sao_Paulo') = ?
    SQL
  my %o = map { ($_ => 0 + ($r->{$_} // 0)) } qw(pedidos em_aberto apagados_pela_escola mantidos_pela_rede mantidos_pela_escola fotos);
  return { ano => 0 + $ano, %o, fora_do_ar_pela_rede => 0 + ($rede // 0),
    regra => 'A foto do Mural não pode mostrar pessoa identificável nem nomes, símbolos ou slogans de gestão: é promoção pessoal '
           . '(Constituição, art. 37, § 1º). Qualquer pessoa pode pedir a retirada, sem login; a foto sai do ar no primeiro pedido, '
           . 'a escola revisa, e a secretaria decide por último. Só os totais da rede: nunca a escola, o texto do pedido ou a foto.' };
}

# Todas as imagens de uma escola, para a rede (inclusive as retiradas): a capa
# primeiro, depois a galeria na ordem da escola.
sub escola_rede ($class, $dbh, $inep) {
  my $rows = $dbh->selectall_arrayref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE cod_inep = ? AND removida_em IS NULL ORDER BY papel = 'galeria', ordem, id},
    { Slice => {} }, $inep);
  return _rede_json($dbh, $rows);
}

1;
