package EduMaps::Model::Autoavaliacao;
use Mojo::Base -base, -signatures;
use utf8;
use Mojo::JSON qw(encode_json decode_json);

# ============================================================================
# A autoavaliação da escola pelo Indique (#1033, rodada OP, OP-07)
# ============================================================================
#
# "Como a nossa comunidade avalia a escola, e o que vamos fazer primeiro?"
# (P1) e "em que dimensões a rede está pior, e o que as escolas me pedem?"
# (P2), pelos Indicadores da Qualidade na Educação (Indique), Ensino
# Fundamental, 4ª ed., 2013.
#
# Decisões do developer (21/12/2026):
#   - o caderno só permite a reprodução com a autorização dos organizadores:
#     o EduMaps traz só a ESTRUTURA (os nomes das dimensões e dos
#     indicadores), com a citação e o link. As perguntas ficam no caderno;
#   - a escola REGISTRA o que o coletivo decidiu. O EduMaps não calcula cor:
#     o caderno diz que a cor do indicador não é uma média das respostas;
#   - a rede vê o agregado por dimensão e indicador, sem nome de escola, e
#     os problemas que a escola decidiu encaminhar à secretaria;
#   - só o volume do Ensino Fundamental.
#
# Sem nota, sem média e sem ordem de escolas: o Indique não é ranking.
# O agregado da rede só aparece com pelo menos $PISO_REDE escolas concluídas
# no ano, para a contagem não apontar uma escola.

our $VERSAO    = 'indique-ef-2013';
our $PISO_REDE = 5;
our @CORES     = qw(verde amarelo vermelho);
our @SEGMENTOS = qw(gestao professores funcionarios familias estudantes comunidade);

my %SEGMENTO_ROTULO = (
  gestao       => 'Equipe gestora',
  professores  => 'Professores',
  funcionarios => 'Funcionários',
  familias     => 'Mães, pais e responsáveis',
  estudantes   => 'Estudantes',
  comunidade   => 'Comunidade',
);

# Os nomes das dimensões e dos indicadores, como no caderno (só os nomes).
my @DIMENSOES = (
  [ 'Ambiente educativo', [
    'Amizade e solidariedade',
    'Alegria',
    'Respeito ao outro',
    'Combate à discriminação',
    'Disciplina e tratamento adequado aos conflitos que ocorrem no dia a dia da escola',
    'Respeito aos direitos das crianças e dos adolescentes',
  ] ],
  [ 'Prática pedagógica e avaliação', [
    'Projeto político-pedagógico definido e conhecido por todos',
    'Planejamento',
    'Contextualização',
    'Prática pedagógica inclusiva',
    'Formas variadas e transparentes de avaliação',
    'Monitoramento da prática pedagógica e da aprendizagem',
  ] ],
  [ 'Ensino e aprendizagem da leitura e da escrita', [
    'Orientações para a alfabetização inicial implementadas',
    'Existência de práticas alfabetizadoras na escola',
    'Atenção ao processo de alfabetização de cada criança',
    'Ampliação das capacidades de leitura e escrita dos alunos ao longo do ensino fundamental',
    'Acesso e bom aproveitamento da biblioteca, salas de leitura e sala de aula, dos equipamentos de informática e da internet',
    'Existência de ações integradas entre a escola e toda a rede de ensino para favorecer a aprendizagem da leitura e da escrita',
  ] ],
  [ 'Gestão escolar democrática', [
    'Informação democratizada',
    'Conselhos Escolares atuantes',
    'Participação efetiva de estudantes, pais, mães e comunidade em geral',
    'Acesso, compreensão e uso dos indicadores oficiais de avaliação da escola e das redes de ensino',
    'Participação na gestão financeira da escola',
  ] ],
  [ 'Formação e condições de trabalho dos profissionais da escola', [
    'Formação inicial e continuada',
    'Suficiência e estabilidade da equipe escolar',
    'Assiduidade da equipe escolar',
  ] ],
  [ 'Acesso e permanência dos alunos na escola', [
    'Atenção especial aos alunos que faltam',
    'Preocupação com o abandono e com a evasão',
    'Atenção especial aos alunos com alguma defasagem de aprendizagem',
  ] ],
  [ 'Ambiente físico escolar', [
    'Suficiência do ambiente físico escolar',
    'Qualidade do ambiente físico escolar',
    'Bom aproveitamento do ambiente físico escolar',
  ] ],
);

sub catalogo ($class) {
  my $d = 0;
  return {
    versao  => $VERSAO,
    fonte   => 'Indicadores da Qualidade na Educação: Ensino Fundamental. Ação Educativa, Unicef, Pnud, Inep e SEB/MEC (coord.). '
             . 'São Paulo: Ação Educativa, 4ª ed. ampliada, 2013. ISBN 978-85-86382-27-7.',
    link    => 'https://www.unicef.org/brazil/relatorios/indicadores-da-qualidade-no-ensino-fundamental',
    licenca => 'A reprodução do caderno depende da autorização dos organizadores. Por isso o EduMaps traz só os nomes '
             . 'das dimensões e dos indicadores; as perguntas ficam no caderno, que a escola usa no dia da avaliação.',
    segmentos => [ map { { codigo => $_, rotulo => $SEGMENTO_ROTULO{$_} } } @SEGMENTOS ],
    dimensoes => [ map {
      my $i = 0; $d++;
      { numero => $d, nome => $_->[0], indicadores => [ map { { numero => ++$i, nome => $_ } } @{ $_->[1] } ] };
    } @DIMENSOES ],
  };
}

sub _n_indicadores ($d) { $d >= 1 && $d <= @DIMENSOES ? scalar @{ $DIMENSOES[ $d - 1 ][1] } : 0 }

sub nome_dimensao ($class, $d) { $DIMENSOES[ $d - 1 ][0] }
sub nome_indicador ($class, $d, $i) { $DIMENSOES[ $d - 1 ][1][ $i - 1 ] }

sub _hoje ($dbh) { scalar $dbh->selectrow_array(q{SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date::text}) }
sub ano_atual ($class, $dbh) { 0 + substr(_hoje($dbh), 0, 4) }

# O ano aceito: dos últimos 10 até o atual (registrar avaliações passadas
# para o histórico; nunca um ano futuro).
sub ano_valido ($class, $dbh, $ano) {
  return 0 unless defined $ano && $ano =~ /^\d{4}$/;
  my $atual = $class->ano_atual($dbh);
  return $ano <= $atual && $ano >= $atual - 10;
}

sub _texto ($v, $max) {
  return undef unless defined $v && !ref $v;
  $v = "$v"; $v =~ s/^\s+|\s+$//g;
  return undef unless length $v;
  return substr($v, 0, $max);
}

# ---------------------------------------------------------------------------
# a escola
# ---------------------------------------------------------------------------

# Os anos da escola, com as cores de cada um (para o painel e o histórico).
sub escola ($class, $dbh, $inep) {
  my $avs = $dbh->selectall_arrayref(q{
    SELECT a.id, a.ano, a.situacao, a.realizada_em::text AS realizada_em,
           (SELECT count(*) FROM clean.autoavaliacao_prioridades p WHERE p.autoavaliacao_id = a.id) AS prioridades,
           (SELECT count(*) FROM clean.autoavaliacao_prioridades p WHERE p.autoavaliacao_id = a.id AND p.objetivo_id IS NOT NULL) AS no_plano
      FROM clean.autoavaliacoes a WHERE a.cod_inep = ? ORDER BY a.ano DESC}, { Slice => {} }, 0 + $inep);
  my %cores;
  if (@$avs) {
    my $rows = $dbh->selectall_arrayref(q{SELECT autoavaliacao_id, dimensao, indicador, cor
        FROM clean.autoavaliacao_cores WHERE autoavaliacao_id = ANY(?::bigint[]) AND cor IS NOT NULL},
      { Slice => {} }, [ map { $_->{id} } @$avs ]);
    $cores{ $_->{autoavaliacao_id} }{"$_->{dimensao}.$_->{indicador}"} = $_->{cor} for @$rows;
  }
  my $atual = $class->ano_atual($dbh);
  return {
    ano_atual => $atual,
    catalogo  => $class->catalogo,
    anos      => [ map {
      my $c = $cores{ $_->{id} } // {};
      my %dims = map { (( split /\./ )[0] => 1) } grep { !/\.0$/ } keys %$c;
      { ano => 0 + $_->{ano}, situacao => $_->{situacao}, realizada_em => $_->{realizada_em},
        dimensoes_registradas => scalar keys %dims, prioridades => 0 + $_->{prioridades},
        no_plano => 0 + $_->{no_plano}, cores => $c };
    } @$avs ],
  };
}

sub _aval ($dbh, $inep, $ano) {
  return $dbh->selectrow_hashref(q{SELECT id, ano, situacao, realizada_em::text AS realizada_em, coordenacao,
      participantes::text AS participantes, observacao,
      to_char(concluida_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS concluida_em,
      to_char(reaberta_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS reaberta_em
      FROM clean.autoavaliacoes WHERE cod_inep = ? AND ano = ?}, undef, 0 + $inep, 0 + $ano);
}

# O registro de um ano (vazio se ainda não existe).
sub detalhe ($class, $dbh, $inep, $ano) {
  my $a = _aval($dbh, $inep, $ano);
  return { ano => 0 + $ano, existe => 0, situacao => 'rascunho', realizada_em => undef, coordenacao => undef,
    participantes => {}, observacao => undef, cores => [], prioridades => [] } unless $a;
  my $cores = $dbh->selectall_arrayref(q{SELECT dimensao, indicador, cor, divergencia, justificativa, encaminhar, problema
      FROM clean.autoavaliacao_cores WHERE autoavaliacao_id = ? ORDER BY dimensao, indicador}, { Slice => {} }, $a->{id});
  my $prs = $dbh->selectall_arrayref(q{SELECT p.id, p.dimensao, p.indicador, p.problema, p.ordem, p.objetivo_id,
      o.plano_id, pg.titulo AS plano_titulo,
      to_char(p.levada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS levada_em
      FROM clean.autoavaliacao_prioridades p
      LEFT JOIN clean.planos_objetivos o ON o.id = p.objetivo_id
      LEFT JOIN clean.planos_gestao pg ON pg.id = o.plano_id AND pg.arquivado_em IS NULL
     WHERE p.autoavaliacao_id = ? ORDER BY p.ordem, p.id}, { Slice => {} }, $a->{id});
  return {
    ano => 0 + $a->{ano}, existe => 1, situacao => $a->{situacao}, realizada_em => $a->{realizada_em},
    coordenacao => $a->{coordenacao}, observacao => $a->{observacao},
    participantes => eval { decode_json($a->{participantes}) } // {},
    concluida_em => $a->{concluida_em}, reaberta_em => $a->{reaberta_em},
    cores => [ map { {
      dimensao => 0 + $_->{dimensao}, indicador => 0 + $_->{indicador}, cor => $_->{cor},
      divergencia => $_->{divergencia} ? 1 : 0, justificativa => $_->{justificativa},
      encaminhar => $_->{encaminhar} ? 1 : 0, problema => $_->{problema},
    } } @$cores ],
    prioridades => [ map { {
      id => 0 + $_->{id}, dimensao => 0 + $_->{dimensao},
      indicador => defined $_->{indicador} ? 0 + $_->{indicador} : undef,
      problema => $_->{problema}, ordem => 0 + $_->{ordem},
      no_plano => $_->{objetivo_id} ? { objetivo_id => 0 + $_->{objetivo_id},
        plano_id => $_->{plano_titulo} ? 0 + $_->{plano_id} : undef, plano_titulo => $_->{plano_titulo},
        levada_em => $_->{levada_em} } : undef,
    } } @$prs ],
  };
}

# Valida e normaliza o corpo do registro. Devolve (\%dados) ou (undef, erro).
sub _validar ($class, $dbh, $in) {
  my %d;
  if (defined $in->{realizada_em} && length $in->{realizada_em}) {
    return (undef, 'A data da avaliação é inválida (AAAA-MM-DD).') unless $in->{realizada_em} =~ /^\d{4}-\d{2}-\d{2}$/;
    my ($ok) = eval { $dbh->selectrow_array('SELECT ?::date::text', undef, $in->{realizada_em}) };
    return (undef, 'A data da avaliação é inválida (AAAA-MM-DD).') unless $ok;
    return (undef, 'A data da avaliação não pode ser no futuro.') if $ok gt _hoje($dbh);
    $d{realizada_em} = $ok;
  }
  $d{coordenacao} = _texto($in->{coordenacao}, 200);
  $d{observacao}  = _texto($in->{observacao}, 2000);
  my %part;
  my $p = ref $in->{participantes} eq 'HASH' ? $in->{participantes} : {};
  for my $s (@SEGMENTOS) {
    my $v = $p->{$s};
    next unless defined $v && length $v;
    return (undef, 'O número de participantes deve ser um inteiro de 0 a 9999.') unless $v =~ /^\d{1,4}$/;
    $part{$s} = 0 + $v;
  }
  $d{participantes} = \%part;

  my (%visto, @cores);
  for my $c (@{ ref $in->{cores} eq 'ARRAY' ? $in->{cores} : [] }) {
    next unless ref $c eq 'HASH';
    my ($dim, $ind) = ($c->{dimensao} // '', $c->{indicador} // '');
    return (undef, 'Dimensão ou indicador fora do caderno.')
      unless $dim =~ /^\d$/ && $ind =~ /^\d$/ && _n_indicadores($dim) && $ind <= _n_indicadores($dim);
    return (undef, 'Indicador repetido no registro.') if $visto{"$dim.$ind"}++;
    my $cor = defined $c->{cor} && length $c->{cor} ? $c->{cor} : undef;
    return (undef, 'A cor deve ser verde, amarelo ou vermelho.') if defined $cor && !grep { $_ eq $cor } @CORES;
    my $enc = $c->{encaminhar} ? 1 : 0;
    my $prob = _texto($c->{problema}, 1000);
    return (undef, 'Para encaminhar à secretaria, escreva o problema (3 caracteres ou mais).')
      if $enc && (!defined $prob || length $prob < 3);
    my $just = _texto($c->{justificativa}, 2000);
    my $div = $c->{divergencia} ? 1 : 0;
    next unless defined $cor || defined $just || $div || $enc;   # linha vazia não se grava
    push @cores, { dimensao => 0 + $dim, indicador => 0 + $ind, cor => $cor, divergencia => $div,
      justificativa => $just, encaminhar => $enc, problema => $enc ? $prob : undef };
  }
  $d{cores} = \@cores;

  my @prs;
  my $ordem = 0;
  for my $p (@{ ref $in->{prioridades} eq 'ARRAY' ? $in->{prioridades} : [] }) {
    next unless ref $p eq 'HASH';
    my $prob = _texto($p->{problema}, 300);
    return (undef, 'Cada prioridade precisa do problema (de 3 a 300 caracteres).') unless defined $prob && length $prob >= 3;
    my $dim = $p->{dimensao} // '';
    return (undef, 'Escolha a dimensão de cada prioridade.') unless $dim =~ /^\d$/ && _n_indicadores($dim);
    my $ind = defined $p->{indicador} && length $p->{indicador} ? $p->{indicador} : undef;
    return (undef, 'Indicador fora do caderno.')
      if defined $ind && !($ind =~ /^\d$/ && $ind >= 1 && $ind <= _n_indicadores($dim));
    push @prs, { id => ($p->{id} // '') =~ /^\d{1,18}$/ ? 0 + $p->{id} : undef, dimensao => 0 + $dim,
      indicador => defined $ind ? 0 + $ind : undef, problema => $prob, ordem => ++$ordem };
  }
  return (undef, 'No máximo 20 prioridades.') if @prs > 20;
  $d{prioridades} = \@prs;
  return (\%d);
}

# Grava o registro do ano (cria se não existe). O concluído é só leitura.
# As prioridades já levadas ao plano ficam como estão (só mudam de ordem);
# as outras são substituídas pelas enviadas.
# Devolve (1) ou (undef, [status, erro]).
sub salvar ($class, $dbh, $gestor_id, $inep, $ano, $in) {
  return (undef, [ 400, 'Ano inválido: de até 10 anos atrás até o atual.' ]) unless $class->ano_valido($dbh, $ano);
  my ($d, $err) = $class->_validar($dbh, $in);
  return (undef, [ 400, $err ]) unless $d;
  my $a = _aval($dbh, $inep, $ano);
  return (undef, [ 409, 'A autoavaliação deste ano está concluída. Reabra para editar.' ])
    if $a && $a->{situacao} eq 'concluida';
  $dbh->begin_work;
  my $ok = eval {
    my $id = $a ? $a->{id} : undef;
    if ($id) {
      $dbh->do(q{UPDATE clean.autoavaliacoes SET realizada_em = ?, coordenacao = ?, participantes = ?::jsonb,
          observacao = ?, atualizado_em = now() WHERE id = ?}, undef,
        $d->{realizada_em}, $d->{coordenacao}, encode_json($d->{participantes}), $d->{observacao}, $id);
    }
    else {
      ($id) = $dbh->selectrow_array(q{INSERT INTO clean.autoavaliacoes
          (cod_inep, ano, versao, realizada_em, coordenacao, participantes, observacao, criado_por)
          VALUES (?, ?, ?, ?, ?, ?::jsonb, ?, ?) RETURNING id}, undef,
        0 + $inep, 0 + $ano, $VERSAO, $d->{realizada_em}, $d->{coordenacao}, encode_json($d->{participantes}),
        $d->{observacao}, $gestor_id);
    }
    $dbh->do('DELETE FROM clean.autoavaliacao_cores WHERE autoavaliacao_id = ?', undef, $id);
    for my $c (@{ $d->{cores} }) {
      $dbh->do(q{INSERT INTO clean.autoavaliacao_cores
          (autoavaliacao_id, dimensao, indicador, cor, divergencia, justificativa, encaminhar, problema)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)}, undef,
        $id, @$c{qw(dimensao indicador cor)}, $c->{divergencia} ? 1 : 0, $c->{justificativa},
        $c->{encaminhar} ? 1 : 0, $c->{problema});
    }
    my %levada = map { ($_->[0] => 1) } @{ $dbh->selectall_arrayref(
      'SELECT id FROM clean.autoavaliacao_prioridades WHERE autoavaliacao_id = ? AND levada_em IS NOT NULL', undef, $id) };
    for my $p (@{ $d->{prioridades} }) {
      if (defined $p->{id} && $levada{ $p->{id} }) {
        # a levada ao plano não muda de texto; só de ordem
        $dbh->do('UPDATE clean.autoavaliacao_prioridades SET ordem = ? WHERE id = ?', undef, $p->{ordem}, $p->{id});
      }
    }
    $dbh->do('DELETE FROM clean.autoavaliacao_prioridades WHERE autoavaliacao_id = ? AND levada_em IS NULL', undef, $id);
    for my $p (grep { !(defined $_->{id} && $levada{ $_->{id} }) } @{ $d->{prioridades} }) {
      $dbh->do(q{INSERT INTO clean.autoavaliacao_prioridades (autoavaliacao_id, dimensao, indicador, problema, ordem)
          VALUES (?, ?, ?, ?, ?)}, undef, $id, @$p{qw(dimensao indicador problema ordem)});
    }
    # a levada que não veio no corpo continua (o objetivo existe no plano)
    1;
  };
  if (!$ok) { my $e = $@; $dbh->rollback; die $e }
  $dbh->commit;
  return (1);
}

sub concluir ($class, $dbh, $gestor_id, $inep, $ano) {
  my $a = _aval($dbh, $inep, $ano) or return (undef, [ 404, 'Ainda não há autoavaliação neste ano.' ]);
  return (undef, [ 409, 'A autoavaliação deste ano já está concluída.' ]) if $a->{situacao} eq 'concluida';
  my ($n) = $dbh->selectrow_array(
    'SELECT count(*) FROM clean.autoavaliacao_cores WHERE autoavaliacao_id = ? AND cor IS NOT NULL', undef, $a->{id});
  return (undef, [ 400, 'Registre a cor de pelo menos um indicador antes de concluir.' ]) unless $n;
  $dbh->do(q{UPDATE clean.autoavaliacoes SET situacao = 'concluida', concluida_em = now(), concluida_por = ?,
      atualizado_em = now() WHERE id = ?}, undef, $gestor_id, $a->{id});
  return (1);
}

sub reabrir ($class, $dbh, $inep, $ano) {
  my $a = _aval($dbh, $inep, $ano) or return (undef, [ 404, 'Ainda não há autoavaliação neste ano.' ]);
  return (undef, [ 409, 'A autoavaliação deste ano não está concluída.' ]) unless $a->{situacao} eq 'concluida';
  $dbh->do(q{UPDATE clean.autoavaliacoes SET situacao = 'rascunho', concluida_em = NULL, concluida_por = NULL,
      reaberta_em = now(), atualizado_em = now() WHERE id = ?}, undef, $a->{id});
  return (1);
}

# As prioridades que ainda não foram ao plano, entre as pedidas ($ids; todas
# se vazio). Devolve (\@prioridades) ou (undef, [status, erro]).
sub prioridades_para_levar ($class, $dbh, $inep, $ano, $ids) {
  my $a = _aval($dbh, $inep, $ano) or return (undef, [ 404, 'Ainda não há autoavaliação neste ano.' ]);
  my $rows = $dbh->selectall_arrayref(q{SELECT id, dimensao, indicador, problema FROM clean.autoavaliacao_prioridades
      WHERE autoavaliacao_id = ? AND objetivo_id IS NULL AND levada_em IS NULL ORDER BY ordem, id},
    { Slice => {} }, $a->{id});
  if ($ids && @$ids) {
    my %quer = map { ($_ => 1) } @$ids;
    $rows = [ grep { $quer{ $_->{id} } } @$rows ];
  }
  return (undef, [ 400, 'Nenhuma prioridade para levar ao plano (já foram todas ou não há prioridades).' ]) unless @$rows;
  for (@$rows) {
    $_->{descricao} = "Autoavaliação (Indique) $ano. Dimensão $_->{dimensao}: " . $class->nome_dimensao($_->{dimensao})
      . (defined $_->{indicador} ? '. Indicador: ' . $class->nome_indicador($_->{dimensao}, $_->{indicador}) . '.' : '.');
  }
  return ($rows);
}

sub marcar_levada ($class, $dbh, $prioridade_id, $objetivo_id) {
  $dbh->do('UPDATE clean.autoavaliacao_prioridades SET objetivo_id = ?, levada_em = now() WHERE id = ?',
    undef, $objetivo_id, $prioridade_id);
}

# ---------------------------------------------------------------------------
# a rede
# ---------------------------------------------------------------------------

sub _confirmadas ($dbh, $ineps) {
  return {} unless @$ineps;
  my $r = $dbh->selectcol_arrayref(q{SELECT DISTINCT g.cod_inep FROM clean.gestores g
      JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = g.id AND gc.situacao = 'confirmada'
     WHERE g.cod_inep = ANY(?::bigint[]) AND g.access_role = 'gestor'}, undef, $ineps);
  return { map { ($_ => 1) } @$r };
}

# $escolas: rede_escolas (cod_inep, nome). Só as escolas com a conta
# confirmada pela rede e a autoavaliação concluída entram.
sub rede ($class, $dbh, $escolas, $ano) {
  my %nome = map { ($_->{cod_inep} => $_->{nome}) } @$escolas;
  my $conf = _confirmadas($dbh, [ keys %nome ]);
  my @ineps = grep { $conf->{$_} } keys %nome;
  my %out = (ano => 0 + $ano, piso => $PISO_REDE, escolas_rede => scalar @$escolas,
    escolas_confirmadas => scalar @ineps, concluidas => 0, em_registro => 0, anos => [],
    agregado => undef, encaminhados => [], catalogo => $class->catalogo);
  return \%out unless @ineps;
  $out{anos} = [ map { { ano => 0 + $_->[0], concluidas => 0 + $_->[1] } } @{ $dbh->selectall_arrayref(q{
      SELECT ano, count(*) FROM clean.autoavaliacoes WHERE situacao = 'concluida' AND cod_inep = ANY(?::bigint[])
       GROUP BY ano ORDER BY ano DESC}, undef, \@ineps) } ];
  my $avs = $dbh->selectall_arrayref(q{SELECT id, cod_inep, situacao FROM clean.autoavaliacoes
      WHERE ano = ? AND cod_inep = ANY(?::bigint[])}, { Slice => {} }, 0 + $ano, \@ineps);
  my @conc = grep { $_->{situacao} eq 'concluida' } @$avs;
  $out{concluidas} = scalar @conc;
  $out{em_registro} = @$avs - @conc;
  return \%out unless @conc;
  my %inep_de = map { ($_->{id} => $_->{cod_inep}) } @conc;
  my $cores = $dbh->selectall_arrayref(q{SELECT autoavaliacao_id, dimensao, indicador, cor, encaminhar, problema
      FROM clean.autoavaliacao_cores WHERE autoavaliacao_id = ANY(?::bigint[])}, { Slice => {} }, [ keys %inep_de ]);
  # os encaminhados: a escola decidiu mandar à secretaria (aparecem com o nome)
  $out{encaminhados} = [ sort { $a->{dimensao} <=> $b->{dimensao} || $a->{indicador} <=> $b->{indicador} || lc $a->{escola} cmp lc $b->{escola} }
    map { {
      cod_inep => 0 + $inep_de{ $_->{autoavaliacao_id} }, escola => $nome{ $inep_de{ $_->{autoavaliacao_id} } },
      dimensao => 0 + $_->{dimensao}, indicador => 0 + $_->{indicador}, cor => $_->{cor}, problema => $_->{problema},
    } } grep { $_->{encaminhar} } @$cores ];
  # o agregado: só com o piso de escolas concluídas, e sem nome de escola
  return \%out if @conc < $PISO_REDE;
  my %ag;
  for my $c (grep { defined $_->{cor} } @$cores) {
    $ag{"$c->{dimensao}.$c->{indicador}"}{ $c->{cor} }++;
  }
  my @dims;
  for my $dim (1 .. @DIMENSOES) {
    my $dk = $ag{"$dim.0"} // {};
    push @dims, {
      dimensao => $dim,
      cores => { map { ($_ => 0 + ($dk->{$_} // 0)) } @CORES },
      indicadores => [ map { my $k = $ag{"$dim.$_"} // {}; { indicador => $_, cores => { map { ($_ => 0 + ($k->{$_} // 0)) } @CORES } } }
        1 .. _n_indicadores($dim) ],
    };
  }
  $out{agregado} = \@dims;
  return \%out;
}

# #1043 (rodada OE, OE-02): para o conselho (P5), só os totais da rede no ano.
# Sem nome de escola, sem cor e sem o texto dos problemas; o agregado e os
# encaminhados com o nome ficam na tela da rede.
sub conselho ($class, $dbh, $escolas, $ano) {
  my $r = $class->rede($dbh, $escolas, $ano);
  my %enc_escolas = map { ($_->{cod_inep} => 1) } @{ $r->{encaminhados} };
  return {
    ano                      => $r->{ano},
    escolas_rede             => $r->{escolas_rede},
    escolas_confirmadas      => $r->{escolas_confirmadas},
    concluidas               => $r->{concluidas},
    em_registro              => $r->{em_registro},
    problemas_encaminhados   => scalar @{ $r->{encaminhados} },
    escolas_que_encaminharam => scalar keys %enc_escolas,
  };
}

1;
