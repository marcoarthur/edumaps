package EduMaps::Model::Calendario;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON ();
use Encode ();
use EduMaps::Model::PddePrestacao ();
use EduMaps::Roles::Business::Gestor::Planos ();
use EduMaps::Model::AdesaoJanelas ();
use EduMaps::Model::Assessor ();

# #1029 (rodada OP, OP-03): o calendário da escola e da rede.
#
# Só leitura: JUNTA o que já tem data no produto, sem tabela nem prazo novo.
# Cada fonte devolve itens no mesmo formato:
#
#   { id, tipo, data, fim?, hora?, titulo, detalhe?, situacao, link, escola? }
#
# A situação segue a regra da tela de origem, para o calendário não discordar
# dela:
#   * ação do plano: atrasada pela regra do plano (sql_atrasada, #760); vence
#     em breve em 7 dias, como o painel da rede;
#   * prazos do PDDE: vence em breve em 30 dias, como a prestação (#717);
#   * os demais prazos (relações, apontes): 7 dias.
# Situações: atrasado, vence_em_breve, no_prazo, feito, evento (data sem
# obrigação: reunião, marco de meta, fim do plano) e janela (período).
#
# "Hoje" é sempre America/Sao_Paulo. Os atrasados vêm à parte, qualquer que
# seja o período pedido: as ações sem limite de data; os prazos do PDDE até 60
# dias depois do vencimento, como o resumo diário (PddePrestacao::anexar_prazos).
#
# A visão da rede (decisão do developer, 20/12) traz os prazos dela (PDDE,
# janelas de adesão, período eleitoral do Mural) e, por dia, quantas ações das
# escolas vencem, com a lista das escolas; não traz cada ação de cada escola.

our $BREVE       = 7;
our $BREVE_PDDE  = $EduMaps::Model::PddePrestacao::VENCE_EM_BREVE;
our $ATRASO_PDDE = 60;
our $MAX_DIAS    = 400;

my $HOJE_SQL = q{(now() AT TIME ZONE 'America/Sao_Paulo')::date};

# ---------------------------------------------------------------------------
# período
# ---------------------------------------------------------------------------

# O período pedido, validado. Padrão: do primeiro dia do mês corrente até 60
# dias depois de hoje. Devolve ({de, ate, hoje}) ou (undef, 'mensagem').
sub periodo ($class, $dbh, $de = undef, $ate = undef, $hoje = undef) {
  for ($de, $ate, $hoje) {
    next unless defined && length;
    return (undef, 'Data inválida (AAAA-MM-DD).') unless /^\d{4}-\d{2}-\d{2}$/;
  }
  my $p = eval {
    $dbh->selectrow_hashref(<<~"SQL", undef, $hoje, $de, $ate);
      WITH h AS (SELECT COALESCE(NULLIF(?, '')::date, $HOJE_SQL) AS hoje)
      SELECT h.hoje::text AS hoje,
             COALESCE(NULLIF(?, '')::date, date_trunc('month', h.hoje)::date)::text AS de,
             COALESCE(NULLIF(?, '')::date, h.hoje + 60)::text AS ate
        FROM h
      SQL
  } or return (undef, 'Data inválida (AAAA-MM-DD).');
  return (undef, 'O fim do período não pode ser antes do início.') if $p->{ate} lt $p->{de};
  my ($dias) = $dbh->selectrow_array('SELECT ?::date - ?::date', undef, $p->{ate}, $p->{de});
  return (undef, "O período tem no máximo $MAX_DIAS dias.") if $dias > $MAX_DIAS;
  return ($p);
}

sub _situacao ($data, $hoje, $dias_breve, $dias) {
  return 'atrasado' if $data lt $hoje;
  return $dias <= $dias_breve ? 'vence_em_breve' : 'no_prazo';
}

sub _rede_da_escola ($class, $dbh, $inep) {
  return $dbh->selectrow_hashref(<<~'SQL', undef, 0 + $inep);
    SELECT co_entidade AS cod_inep, no_entidade AS nome, tp_dependencia, co_municipio
      FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
}

# ---------------------------------------------------------------------------
# fontes da escola
# ---------------------------------------------------------------------------

# Ações, metas e fim da vigência dos planos vigentes. Ações: as do período e,
# em atrasadas, todas as atrasadas.
sub _planos ($class, $dbh, $inep, $p) {
  my $atrasada = EduMaps::Roles::Business::Gestor::Planos::sql_atrasada('?::date');
  my $acoes = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $p->{hoje}, $p->{hoje}, 0 + $inep, $p->{de}, $p->{ate}, $p->{hoje});
    SELECT a.id, p.id AS plano_id, p.titulo AS plano, a.descricao, a.responsavel, a.situacao,
           a.prazo::text AS prazo, (a.prazo - ?::date) AS dias,
           (a.executado_em IS NOT NULL AND a.executado_em <= a.prazo) AS executada,
           $atrasada AS atrasada
      FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
     WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND p.situacao = 'vigente'
       AND a.situacao <> 'cancelada' AND a.prazo IS NOT NULL
       AND (a.prazo BETWEEN ?::date AND ?::date OR $atrasada)
     ORDER BY a.prazo, a.id
    SQL
  # o $atrasada aparece duas vezes: a do SELECT e a do WHERE (os binds acima)
  my @itens;
  for my $a (@$acoes) {
    my $sit = $a->{situacao} eq 'concluida' || $a->{executada} ? 'feito'
            : $a->{atrasada} ? 'atrasado'
            : $a->{dias} <= $BREVE ? 'vence_em_breve' : 'no_prazo';
    push @itens, {
      id => "acao-$a->{id}", tipo => 'acao', data => $a->{prazo}, situacao => $sit,
      titulo => $a->{descricao}, detalhe => join(' · ', grep { defined && length } "Plano: $a->{plano}", $a->{responsavel} && "Responsável: $a->{responsavel}"),
      link => "/gestor/planos/$a->{plano_id}",
    };
  }
  my $metas = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, $p->{de}, $p->{ate});
    SELECT m.id, p.id AS plano_id, p.titulo AS plano, m.descricao, m.prazo::text AS prazo
      FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_metas m     ON m.objetivo_id = o.id
     WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND p.situacao = 'vigente'
       AND m.prazo BETWEEN ?::date AND ?::date
     ORDER BY m.prazo, m.id
    SQL
  push @itens, map { +{
    id => "meta-$_->{id}", tipo => 'meta', data => $_->{prazo}, situacao => 'evento',
    titulo => "Meta: $_->{descricao}", detalhe => "Plano: $_->{plano}", link => "/gestor/planos/$_->{plano_id}",
  } } @$metas;
  my $fins = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, $p->{de}, $p->{ate});
    SELECT id, titulo, fim::text AS fim FROM clean.planos_gestao
     WHERE cod_inep = ? AND arquivado_em IS NULL AND situacao = 'vigente' AND fim BETWEEN ?::date AND ?::date
    SQL
  push @itens, map { +{
    id => "plano-$_->{id}", tipo => 'plano_fim', data => $_->{fim}, situacao => 'evento',
    titulo => "Fim da vigência do plano: $_->{titulo}", link => "/gestor/planos/$_->{id}",
  } } @$fins;
  return \@itens;
}

# Os prazos do PDDE que a rede informou (execução e prestação de contas).
sub _pdde ($class, $dbh, $rede, $p, $link) {
  return [] unless $rede && defined $rede->[0];
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $p->{hoje}, @$rede, @$p{qw(de ate)}, $p->{hoje}, $ATRASO_PDDE, $p->{hoje});
    SELECT ano, k.tipo, k.data::text AS data, (k.data - ?::date) AS dias
      FROM clean.rede_pdde_prazos z
      CROSS JOIN LATERAL (VALUES ('pdde_execucao', z.prazo_execucao), ('pdde_prestacao', z.prazo_prestacao)) k(tipo, data)
     WHERE z.tp_dependencia = ? AND z.co_municipio = ? AND k.data IS NOT NULL
       AND (k.data BETWEEN ?::date AND ?::date OR k.data BETWEEN ?::date - ?::int AND ?::date)
     ORDER BY k.data
    SQL
  my %nome = (pdde_execucao => 'Prazo de execução do PDDE', pdde_prestacao => 'Prestação de contas do PDDE');
  return [ map { +{
    id => "$_->{tipo}-$_->{ano}", tipo => $_->{tipo}, data => $_->{data},
    situacao => _situacao($_->{data}, $p->{hoje}, $BREVE_PDDE, $_->{dias}),
    titulo => "$nome{ $_->{tipo} } ($_->{ano})", detalhe => 'Prazo informado pela rede.', link => $link,
  } } @$rows ];
}

# As janelas de adesão: as nacionais e as da rede, que tocam o período.
sub _adesoes ($class, $dbh, $redes, $p, $link) {
  my $j = EduMaps::Model::AdesaoJanelas->listar($dbh, $redes, todas => 1);
  return [ map { +{
    id => "adesao-$_->{id}", tipo => 'adesao', data => $_->{inicio}, fim => $_->{fim}, situacao => 'janela',
    titulo => "Adesão: $_->{nome}",
    detalhe => ($_->{escopo} eq 'nacional' ? 'Janela nacional.' : 'Janela informada pela rede.')
             . ($_->{observacao} ? " $_->{observacao}" : ''),
    link => $link,
  } } grep { $_->{fim} ge $p->{de} && $_->{inicio} le $p->{ate} } @$j ];
}

# O período eleitoral do Mural das redes dadas.
sub _eleitoral ($class, $dbh, $redes, $p, $link) {
  return [] unless @$redes;
  my (@w, @b);
  for my $r (@$redes) { push @w, '(tp_dependencia = ? AND co_municipio = ?)'; push @b, @$r }
  my $rows = $dbh->selectall_arrayref(
    'SELECT id, inicio::text AS inicio, fim::text AS fim FROM clean.mural_periodos_eleitorais'
    . ' WHERE cancelado_em IS NULL AND (' . join(' OR ', @w) . ') AND fim >= ?::date AND inicio <= ?::date ORDER BY inicio',
    { Slice => {} }, @b, @$p{qw(de ate)});
  return [ map { +{
    id => "eleitoral-$_->{id}", tipo => 'eleitoral', data => $_->{inicio}, fim => $_->{fim}, situacao => 'janela',
    titulo => 'Período eleitoral: o Mural fica fora do ar', detalhe => 'Definido pela rede.', link => $link,
  } } @$rows ];
}

# #1030: a data de referência do Censo Escolar (a última quarta-feira de
# maio), de cada ano do período. O prazo de envio do Educacenso sai a cada
# ano em portaria do INEP e não é inventado aqui.
sub _censo ($class, $p, $link) {
  require EduMaps::Model::ConferenciaCenso;
  my ($a0) = $p->{de} =~ /^(\d{4})/;
  my ($a1) = $p->{ate} =~ /^(\d{4})/;
  my @out;
  for my $ano ($a0 .. $a1) {
    my $d = EduMaps::Model::ConferenciaCenso->data_referencia($ano);
    next unless $d ge $p->{de} && $d le $p->{ate};
    push @out, { id => "censo-$ano", tipo => 'censo', data => $d, situacao => 'evento',
      titulo => "Data de referência do Censo Escolar $ano",
      detalhe => 'O Censo retrata a escola como estava neste dia. O prazo de envio sai na portaria do INEP de cada ano.',
      link => $link };
  }
  return \@out;
}

# #1031: os pedidos da rede à escola (só a conta confirmada, como os apontes).
# Sem resposta: atrasado depois do prazo, vence em breve em 7 dias; respondido: feito.
sub _pedidos ($class, $dbh, $inep, $p) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $p->{hoje}, 0 + $inep, @$p{qw(de ate hoje)});
    SELECT p.id, p.titulo, p.motivo, p.prazo::text AS prazo, (p.prazo - ?::date) AS dias,
           pe.respondido_em IS NOT NULL AS respondido
      FROM clean.rede_pedidos p
      JOIN clean.rede_pedidos_escolas pe ON pe.pedido_id = p.id AND pe.cod_inep = ?
     WHERE p.cancelado_em IS NULL
       AND (p.prazo BETWEEN ?::date AND ?::date OR (p.prazo < ?::date AND pe.respondido_em IS NULL))
     ORDER BY p.prazo, p.id
    SQL
  return [ map { +{
    id => "pedido-$_->{id}", tipo => 'pedido', data => $_->{prazo},
    situacao => $_->{respondido} ? 'feito' : _situacao($_->{prazo}, $p->{hoje}, $BREVE, $_->{dias}),
    titulo => "Pedido da rede: $_->{titulo}", detalhe => $_->{motivo}, link => '/gestor/pedidos',
  } } @$rows ];
}

# #1031: o prazo de cada pedido aberto da rede, com quantas escolas não responderam.
sub _pedidos_rede ($class, $dbh, $redes, $p) {
  return [] unless @$redes;
  my (@w, @b);
  for my $r (@$redes) { push @w, '(p.tp_dependencia = ? AND p.co_municipio = ?)'; push @b, @$r }
  my $rows = $dbh->selectall_arrayref(
    'SELECT p.id, p.titulo, p.prazo::text AS prazo, (p.prazo - ?::date) AS dias, count(*) FILTER (WHERE pe.respondido_em IS NULL) AS faltam, count(*) AS escolas'
    . ' FROM clean.rede_pedidos p JOIN clean.rede_pedidos_escolas pe ON pe.pedido_id = p.id'
    . ' WHERE p.cancelado_em IS NULL AND (' . join(' OR ', @w) . ')'
    . ' GROUP BY p.id HAVING p.prazo BETWEEN ?::date AND ?::date'
    . ' OR (p.prazo < ?::date AND count(*) FILTER (WHERE pe.respondido_em IS NULL) > 0) ORDER BY p.prazo, p.id',
    { Slice => {} }, $p->{hoje}, @b, @$p{qw(de ate hoje)});
  return [ map { +{
    id => "pedido-$_->{id}", tipo => 'pedido', data => $_->{prazo},
    situacao => $_->{faltam} ? _situacao($_->{prazo}, $p->{hoje}, $BREVE, $_->{dias}) : 'feito',
    titulo => "Pedido: $_->{titulo}",
    detalhe => $_->{faltam} ? sprintf('%d de %d escolas sem resposta.', $_->{faltam}, $_->{escolas}) : 'Todas as escolas responderam.',
    link => '/rede/pedidos',
  } } @$rows ];
}

# Os apontes abertos do assessor com prazo. O de prestação de contas e o de
# adesão já entram pelas fontes acima (mesma data): ficam fora para não repetir.
sub _apontes ($class, $dbh, $inep, $p) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $p->{hoje}, 0 + $inep, @$p{qw(de ate hoje)});
    SELECT id, sinal, frase, dados, prazo::text AS prazo, (prazo - ?::date) AS dias
      FROM clean.assessor_apontes
     WHERE cod_inep = ? AND situacao = 'aberto' AND desfecho IS NULL AND prazo IS NOT NULL
       AND sinal NOT IN ('prestacao_chegando', 'adesao_aberta')
       AND (prazo BETWEEN ?::date AND ?::date OR prazo < ?::date)
     ORDER BY prazo, id
    SQL
  return [ map {
    my $g = eval { EduMaps::Model::Assessor->guia($_->{sinal}, Mojo::JSON::from_json($_->{dados})) } // {};
    my $t = $_->{frase};
    $t = substr($t, 0, 117) . '…' if length $t > 120;
    +{ id => "aponte-$_->{id}", tipo => 'aponte', data => $_->{prazo},
       situacao => _situacao($_->{prazo}, $p->{hoje}, $BREVE, $_->{dias}),
       titulo => $t, detalhe => 'Do assessor do gestor.', link => $g->{link} // '/gestor' }
  } @$rows ];
}

sub _reunioes ($class, $dbh, $inep, $p) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, @$p{qw(de ate)});
    SELECT id, titulo, status, onde_label,
           to_char(quando AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS data,
           to_char(quando AT TIME ZONE 'America/Sao_Paulo', 'HH24:MI') AS hora, duracao_min
      FROM clean.reunioes
     WHERE cod_inep = ? AND status <> 'cancelada'
       AND (quando AT TIME ZONE 'America/Sao_Paulo')::date BETWEEN ?::date AND ?::date
     ORDER BY quando, id
    SQL
  return [ map { +{
    id => "reuniao-$_->{id}", tipo => 'reuniao', data => $_->{data}, hora => $_->{hora}, duracao_min => 0 + $_->{duracao_min},
    situacao => $_->{status} eq 'realizada' ? 'feito' : 'evento',
    titulo => "Reunião: $_->{titulo}", ($_->{onde_label} ? (detalhe => "Local: $_->{onde_label}") : ()),
    link => "/gestor/reunioes/$_->{id}",
  } } @$rows ];
}

# #1044 (OE-04): o dia da autoavaliação do Indique (a data que a escola
# registrou). Um marco: concluída é feito; em registro, agendado.
sub _autoavaliacao ($class, $dbh, $inep, $p) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, @$p{qw(de ate)});
    SELECT id, ano, situacao, realizada_em::text AS data
      FROM clean.autoavaliacoes
     WHERE cod_inep = ? AND realizada_em BETWEEN ?::date AND ?::date
     ORDER BY realizada_em, id
    SQL
  return [ map { +{
    id => "autoavaliacao-$_->{id}", tipo => 'autoavaliacao', data => $_->{data},
    situacao => $_->{situacao} eq 'concluida' ? 'feito' : 'evento',
    titulo => "Autoavaliação da escola (Indique $_->{ano})",
    detalhe => $_->{situacao} eq 'concluida' ? 'Registro concluído' : 'Registro em andamento',
    link => '/gestor/autoavaliacao',
  } } @$rows ];
}

# As relações abertas com prazo e as tarefas pendentes com prazo.
sub _relacoes ($class, $dbh, $inep, $p) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, ($p->{hoje}, 0 + $inep, @$p{qw(de ate hoje)}) x 2);
    SELECT 'relacao' AS tipo, r.id, r.id AS relacao_id, r.assunto AS titulo, e.nome AS entidade,
           r.prazo::text AS prazo, (r.prazo - ?::date) AS dias
      FROM clean.relacoes r JOIN clean.relacoes_entidades e ON e.id = r.entidade_id
     WHERE r.cod_inep = ? AND r.status NOT IN ('concluida', 'cancelada') AND r.prazo IS NOT NULL
       AND (r.prazo BETWEEN ?::date AND ?::date OR r.prazo < ?::date)
    UNION ALL
    SELECT 'relacao_tarefa', t.id, r.id, t.descricao, e.nome, t.prazo::text, (t.prazo - ?::date)
      FROM clean.relacoes_tarefas t
      JOIN clean.relacoes r ON r.id = t.relacao_id
      JOIN clean.relacoes_entidades e ON e.id = r.entidade_id
     WHERE r.cod_inep = ? AND t.status = 'pendente' AND t.prazo IS NOT NULL
       AND r.status NOT IN ('concluida', 'cancelada')
       AND (t.prazo BETWEEN ?::date AND ?::date OR t.prazo < ?::date)
     ORDER BY 6, 2
    SQL
  return [ map { +{
    id => "$_->{tipo}-$_->{id}", tipo => $_->{tipo}, data => $_->{prazo},
    situacao => _situacao($_->{prazo}, $p->{hoje}, $BREVE, $_->{dias}),
    titulo => $_->{titulo}, detalhe => "Com: $_->{entidade}", link => "/gestor/relacoes/$_->{relacao_id}",
  } } @$rows ];
}

# ---------------------------------------------------------------------------
# montagem
# ---------------------------------------------------------------------------

my %ORDEM_SIT = (atrasado => 0, vence_em_breve => 1, janela => 2, evento => 3, no_prazo => 4, feito => 5);

sub _ordenar ($itens) {
  return [ sort { $a->{data} cmp $b->{data} || ($a->{hora} // '') cmp ($b->{hora} // '')
                  || $ORDEM_SIT{ $a->{situacao} } <=> $ORDEM_SIT{ $b->{situacao} } || $a->{id} cmp $b->{id} } @$itens ];
}

# Separa os atrasados (qualquer data) dos itens do período e resume.
sub _montar ($p, $todos) {
  # os atrasados vêm à parte (no alto da tela), qualquer que seja a data;
  # os itens são os demais que tocam o período
  my @atrasados = grep { $_->{situacao} eq 'atrasado' } @$todos;
  my @periodo   = grep { $_->{situacao} ne 'atrasado'
                         && ($_->{fim} // $_->{data}) ge $p->{de} && $_->{data} le $p->{ate} } @$todos;
  my ($proximo) = grep { $_->{data} ge $p->{hoje} && $_->{situacao} =~ /^(vence_em_breve|no_prazo)$/ } @{ _ordenar(\@periodo) };
  my $mes = substr($p->{hoje}, 0, 7);
  return {
    %$p,
    atrasados => _ordenar(\@atrasados),
    itens     => _ordenar(\@periodo),
    resumo    => {
      atrasados      => scalar @atrasados,
      vencem_7_dias  => scalar(grep { $_->{situacao} eq 'vence_em_breve' && $_->{data} ge $p->{hoje} } @$todos),
      prazos_no_mes  => scalar(grep { substr($_->{data}, 0, 7) eq $mes && $_->{situacao} =~ /^(atrasado|vence_em_breve|no_prazo|feito)$/ } @$todos),
      proximo        => $proximo,
    },
  };
}

# O calendário da escola. %o: sem_apontes => 1 quando a conta ainda não foi
# confirmada pela rede (o assessor só abre para a conta confirmada, #897).
sub escola ($class, $dbh, $inep, $p, %o) {
  my $e = $class->_rede_da_escola($dbh, $inep);
  my $rede = $e ? [ 0 + $e->{tp_dependencia}, 0 + $e->{co_municipio} ] : undef;
  my @todos = (
    @{ $class->_planos($dbh, $inep, $p) },
    @{ $class->_pdde($dbh, $rede, $p, '/gestor/dinheiro') },
    @{ $class->_adesoes($dbh, $rede ? [$rede] : [], $p, '/gestor/dinheiro') },
    @{ $class->_eleitoral($dbh, $rede ? [$rede] : [], $p, '/gestor/mural') },
    @{ $class->_censo($p, '/gestor/censo') },
    ($o{sem_apontes} ? () : @{ $class->_apontes($dbh, $inep, $p) }),
    ($o{sem_apontes} ? () : @{ $class->_pedidos($dbh, $inep, $p) }),
    @{ $class->_reunioes($dbh, $inep, $p) },
    @{ $class->_relacoes($dbh, $inep, $p) },
    @{ $class->_autoavaliacao($dbh, $inep, $p) },
  );
  return { escola => $e ? { cod_inep => 0 + $e->{cod_inep}, nome => $e->{nome} } : undef, %{ _montar($p, \@todos) } };
}

# O calendário da rede: os prazos dela e, por dia, as ações das escolas.
# $redes: [ [dep, mun], ... ]; $escolas: rede_escolas (cod_inep, nome).
sub rede ($class, $dbh, $redes, $escolas, $p) {
  my @todos = (
    (map { @{ $class->_pdde($dbh, $_, $p, '/rede/dinheiro') } } @$redes),
    @{ $class->_adesoes($dbh, $redes, $p, '/rede/dinheiro') },
    @{ $class->_eleitoral($dbh, $redes, $p, '/rede/mural') },
    @{ $class->_censo($p, '/rede/censo') },
    @{ $class->_pedidos_rede($dbh, $redes, $p) },
  );
  my %nome = map { ($_->{cod_inep} => $_->{nome}) } @$escolas;
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  my (@dias, @atrasadas);
  if (@ineps) {
    # por dia, de hoje em diante: as ações abertas (as de antes de hoje são
    # atrasadas e vão para escolas_com_atrasos)
    my $atrasada = EduMaps::Roles::Business::Gestor::Planos::sql_atrasada('?::date');
    my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $p->{hoje}, \@ineps, @$p{qw(de ate)});
      SELECT a.prazo::text AS data, p.cod_inep, count(*) AS n
        FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE a.prazo >= ?::date AND a.situacao IN ('nao_iniciada', 'em_andamento')
         AND NOT COALESCE(a.executado_em <= a.prazo, false)
         AND p.cod_inep = ANY(?::bigint[]) AND p.arquivado_em IS NULL AND p.situacao = 'vigente'
         AND a.prazo BETWEEN ?::date AND ?::date
       GROUP BY 1, 2 ORDER BY 1, 2
      SQL
    my %dia;
    for my $r (@$rows) {
      my $d = $dia{ $r->{data} } //= { data => $r->{data}, acoes => 0, escolas => [] };
      $d->{acoes} += $r->{n};
      push @{ $d->{escolas} }, { cod_inep => 0 + $r->{cod_inep}, nome => $nome{ $r->{cod_inep} }, acoes => 0 + $r->{n} };
    }
    @dias = map { $dia{$_} } sort keys %dia;
    my $at = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $p->{hoje}, \@ineps);
      SELECT p.cod_inep, count(*) AS n, min(a.prazo)::text AS desde
        FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE $atrasada AND p.cod_inep = ANY(?::bigint[]) AND p.arquivado_em IS NULL AND p.situacao = 'vigente'
       GROUP BY 1 ORDER BY 2 DESC, 1
      SQL
    @atrasadas = map { +{ cod_inep => 0 + $_->{cod_inep}, nome => $nome{ $_->{cod_inep} }, acoes => 0 + $_->{n}, desde => $_->{desde} } } @$at;
  }
  my $out = _montar($p, \@todos);
  $out->{acoes_por_dia} = \@dias;
  $out->{escolas_com_atrasos} = \@atrasadas;
  my $n = 0;
  $n += $_->{acoes} for @dias;
  $out->{resumo}{acoes_no_periodo} = $n;
  $out->{resumo}{escolas_com_atrasos} = scalar @atrasadas;
  return $out;
}

# ---------------------------------------------------------------------------
# ICS (RFC 5545), escrito à mão: sem dependência nova
# ---------------------------------------------------------------------------

sub _esc ($s) {
  $s //= '';
  $s =~ s/\\/\\\\/g; $s =~ s/;/\\;/g; $s =~ s/,/\\,/g; $s =~ s/\r?\n/\\n/g;
  return $s;
}

# Dobra a linha em 75 octetos (UTF-8), sem cortar um caractere ao meio.
sub _dobrar ($linha) {
  my @out;
  my $atual = '';
  my $lim = 75;
  for my $c (split //, $linha) {
    my $n = do { use bytes; length(Encode::encode('UTF-8', $c)) };
    if (do { use bytes; length(Encode::encode('UTF-8', $atual)) } + $n > $lim) {
      push @out, $atual;
      $atual = ' ';
      $lim = 75;
    }
    $atual .= $c;
  }
  push @out, $atual;
  return join("\r\n", @out);
}

sub _dia ($d) { (my $x = $d) =~ s/-//g; $x }

# O texto do .ics (caracteres; quem responde codifica em UTF-8). Os eventos de
# dia inteiro levam o dia seguinte no DTEND, como pede a RFC; a reunião leva a
# hora local (America/Sao_Paulo) com o TZID.
sub ics ($class, $nome, $itens, %o) {
  my $base = $o{base} // '';
  my $stamp = $o{stamp} // do { my @t = gmtime; sprintf '%04d%02d%02dT%02d%02d%02dZ', $t[5] + 1900, $t[4] + 1, @t[3, 2, 1, 0] };
  my @l = ('BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//EduMaps//Calendario//PT-BR', 'CALSCALE:GREGORIAN',
           'METHOD:PUBLISH', 'X-WR-CALNAME:' . _esc($nome), 'X-WR-TIMEZONE:America/Sao_Paulo');
  for my $i (@$itens) {
    push @l, 'BEGIN:VEVENT', "UID:$i->{id}" . ($o{uid_sufixo} // '') . '@edumaps', "DTSTAMP:$stamp";
    if ($i->{hora}) {
      my ($h, $m) = split /:/, $i->{hora};
      my $fim_min = $h * 60 + $m + ($i->{duracao_min} // 60);
      my $fim = $fim_min < 24 * 60 ? sprintf('%02d%02d00', int($fim_min / 60), $fim_min % 60) : '235900';
      push @l, 'DTSTART;TZID=America/Sao_Paulo:' . _dia($i->{data}) . "T$h${m}00",
               'DTEND;TZID=America/Sao_Paulo:' . _dia($i->{data}) . "T$fim";
    }
    else {
      my $fim = $i->{fim_ics} // $i->{data};
      push @l, 'DTSTART;VALUE=DATE:' . _dia($i->{data}), 'DTEND;VALUE=DATE:' . _dia($fim);
    }
    push @l, 'SUMMARY:' . _esc($i->{titulo});
    my $desc = join("\n", grep { defined && length } $i->{detalhe}, $i->{link} && "$base$i->{link}");
    push @l, 'DESCRIPTION:' . _esc($desc) if length $desc;
    push @l, 'URL:' . "$base$i->{link}" if $i->{link} && $base;
    push @l, 'TRANSP:TRANSPARENT' unless $i->{hora};
    push @l, 'END:VEVENT';
  }
  push @l, 'END:VCALENDAR';
  return join("\r\n", map { _dobrar($_) } @l) . "\r\n";
}

# O dia seguinte ao fim (DTEND exclusivo), calculado no banco para os itens.
sub preparar_ics ($class, $dbh, $itens) {
  for my $i (@$itens) {
    next if $i->{hora};
    ($i->{fim_ics}) = $dbh->selectrow_array('SELECT (?::date + 1)::text', undef, $i->{fim} // $i->{data});
  }
  return $itens;
}

1;
