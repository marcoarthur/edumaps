package EduMaps::Model::PddeEscola;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0 min max);
use Digest::SHA ();
use EduMaps::Model::UexEscola;
use EduMaps::Roles::Business::Gestor::Planos ();

# #715 (épico #712, o dinheiro da escola): a linha do tempo dos repasses do
# PDDE da escola, o calendário usual e a comparação por aluno.
#
# O repasse da escola vem de analytics.pdde_escola_mes (#714): a UEx
# confirmada pelo gestor ou a ligada pelo nome com confiança alta ou média.
# Sem UEx ligada não há linha do tempo (nunca R$ 0 de quem não sabemos).

our $VERSAO_CALENDARIO = 'pdde-calendario-v1';

my @MESES = qw(janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro);
sub nome_mes ($m) { $MESES[ $m - 1 ] // '' }

# --------------------------------------------------------------------------
# O calendário usual: para cada ano, o mês da primeira parcela positiva de
# cada UEx do país; a mediana e o p75 entre as UEx.
# --------------------------------------------------------------------------
sub calcular_calendario ($class, $dbh) {
  $dbh->begin_work;
  eval {
    $dbh->do('DELETE FROM analytics.pdde_calendario');
    $dbh->do(<<~'SQL', undef, $VERSAO_CALENDARIO);
      WITH m AS (
        SELECT cnpj_uex, left(ano_mes, 4)::int AS ano, right(ano_mes, 2)::int AS mes
          FROM clean.pdde_uex
         GROUP BY 1, 2, 3
        HAVING sum(valor) > 0
      ), p AS (
        SELECT cnpj_uex, ano, min(mes) AS mes FROM m GROUP BY 1, 2
      )
      INSERT INTO analytics.pdde_calendario (ano, mes_mediano, mes_p75, n_uex, versao)
      SELECT ano,
             percentile_disc(0.5)  WITHIN GROUP (ORDER BY mes),
             percentile_disc(0.75) WITHIN GROUP (ORDER BY mes),
             count(*), ?
        FROM p
       GROUP BY ano
      SQL
    $dbh->commit;
  };
  if (my $err = $@) { eval { $dbh->rollback }; die "PddeEscola: calendário falhou: $err" }
  return $dbh->selectrow_array('SELECT count(*) FROM analytics.pdde_calendario');
}

# --------------------------------------------------------------------------
# Leituras
# --------------------------------------------------------------------------

sub _anos_carregados ($class, $dbh) {
  return $dbh->selectcol_arrayref(q{SELECT DISTINCT left(ano_mes, 4)::int FROM clean.pdde_uex ORDER BY 1});
}

sub _matriculas ($class, $dbh, $ineps) {
  return {} unless @$ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', undef, [ map { 0 + $_ } @$ineps ]);
    SELECT DISTINCT ON (co_entidade) co_entidade, qt_mat_bas, nu_ano_censo
      FROM clean.censo_matriculas
     WHERE co_entidade = ANY(?) AND qt_mat_bas > 0
     ORDER BY co_entidade, nu_ano_censo DESC
    SQL
  return { map { $_->[0] => { matriculas => $_->[1], ano_censo => $_->[2] } } @$rows };
}

# Total por escola num ano, só das escolas com algum repasse ligado.
sub _totais_ano ($class, $dbh, $ineps, $ano) {
  return {} unless @$ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', undef, "$ano", [ map { 0 + $_ } @$ineps ]);
    SELECT codigo_inep, sum(valor) FILTER (WHERE left(ano_mes, 4) = ?)::float8
      FROM analytics.pdde_escola_mes
     WHERE codigo_inep = ANY(?)
     GROUP BY codigo_inep
    SQL
  return { map { $_->[0] => ($_->[1] // 0) } @$rows };
}

sub _mediana (@v) {
  return undef unless @v;
  @v = sort { $a <=> $b } @v;
  my $n = @v;
  return $n % 2 ? $v[ $n / 2 ] : ($v[ $n / 2 - 1 ] + $v[ $n / 2 ]) / 2;
}

sub _fonte ($class, $dbh) {
  my $m = $dbh->selectrow_hashref(<<~'SQL');
    SELECT to_char(import_timestamp AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS data_carga, source_url
      FROM clean.import_metadata WHERE table_name = 'clean.pdde_uex'
     ORDER BY import_timestamp DESC LIMIT 1
    SQL
  return {
    nome       => 'CGU, Portal da Transparência: transferências mensais (PDDE, ação 0515)',
    url        => ($m && $m->{source_url}) || 'https://portaldatransparencia.gov.br/download-de-dados/transferencias',
    data_carga => $m ? $m->{data_carga} : undef,
  };
}

# A linha do tempo da escola. $semelhantes = [inep, ...] (do painel).
# #1077 (GP-01): o ano que a carga do PDDE ainda não fechou. É o ano da data
# da carga (COALESCE(retrieved_at, import_timestamp) de clean.pdde_uex), até
# o último mês carregado dele; uma carga em janeiro sem linha do ano novo
# deixa o anterior completo (a regra da #1067). Sem registro, nenhum aberto.
# Pelo ano da carga, e não pelo maior ano da tabela: o PDDE não sai todo mês,
# e os testes guardam anos fictícios no futuro.
sub ano_aberto ($class, $dbh) {
  my ($data) = eval { $dbh->selectrow_array(<<~'SQL') };
    SELECT to_char(COALESCE(retrieved_at, import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM')
      FROM clean.import_metadata WHERE table_name = 'clean.pdde_uex'
    SQL
  my ($ca, $cm) = ($data // '') =~ /^(\d{4})-(\d{2})$/ or return undef;
  my ($ate) = $dbh->selectrow_array(
    q{SELECT max(right(ano_mes, 2)::int) FROM clean.pdde_uex WHERE left(ano_mes, 4) = ?}, undef, $ca);
  return undef unless $ate;
  return { ano => 0 + $ca, ate_mes => 0 + $ate, mes_parcial => ($cm == $ate ? \1 : \0) };
}

sub linha_do_tempo ($class, $dbh, $inep, $semelhantes = []) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT ano_mes, sum(valor)::float8 AS valor
      FROM analytics.pdde_escola_mes WHERE codigo_inep = ?
     GROUP BY ano_mes ORDER BY ano_mes
    SQL
  my $uex = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT DISTINCT cnpj_uex, origem, confianca FROM analytics.pdde_escola_mes WHERE codigo_inep = ? ORDER BY 1
    SQL
  my $base = {
    codigo_inep => 0 + $inep,
    fonte       => $class->_fonte($dbh),
    versoes     => { ligacao => $EduMaps::Model::UexEscola::VERSAO, calendario => $VERSAO_CALENDARIO },
  };
  return { %$base, ligada => \0, anos => [] } unless @$uex;

  my %v = map { $_->{ano_mes} => $_->{valor} } @$rows;
  my $cal = $dbh->selectall_hashref('SELECT ano, mes_mediano, mes_p75, n_uex FROM analytics.pdde_calendario', 'ano');
  my $aberto = $class->ano_aberto($dbh);   # #1077

  # Os anos carregados a partir do primeiro com repasse da escola: com a UEx
  # ligada, um ano carregado sem repasse é R$ 0 de verdade.
  my ($primeiro_ano) = sort map { substr($_, 0, 4) } keys %v;
  # Os anos da carga e, sempre, os da própria escola (não dependem um do outro).
  my %anos_lista = map { $_ => 1 } (@{ $class->_anos_carregados($dbh) }, map { 0 + substr($_, 0, 4) } keys %v);
  my @anos;
  for my $ano (grep { !defined $primeiro_ano || $_ >= $primeiro_ano } sort { $a <=> $b } keys %anos_lista) {
    my @meses = map { my $k = sprintf('%04d%02d', $ano, $_); exists $v{$k} ? 0 + sprintf('%.2f', $v{$k}) : 0 } 1 .. 12;
    my ($primeira) = grep { $meses[ $_ - 1 ] > 0 } 1 .. 12;
    my $c = $cal->{$ano};
    my $total = 0 + sprintf('%.2f', sum0(@meses));
    my $depois = ($primeira && $c) ? ($primeira > $c->{mes_p75} ? \1 : \0) : undef;
    push @anos, {
      ano       => 0 + $ano,
      meses     => \@meses,
      total     => $total,
      primeira_parcela => $primeira,
      calendario => $c ? { mes_mediano => $c->{mes_mediano}, mes_p75 => $c->{mes_p75}, n_uex => $c->{n_uex} } : undef,
      depois_do_calendario => $depois,
      frase_calendario => _frase_calendario($ano, $primeira, $c,
        ($aberto && $aberto->{ano} == $ano ? $aberto->{ate_mes} : undef)),
      # #1077: o ano aberto diz até que mês a base vai (os meses depois dele
      # não foram carregados, não são "sem repasse")
      ($aberto && $aberto->{ano} == $ano ? (aberto => { ate_mes => $aberto->{ate_mes}, mes_parcial => $aberto->{mes_parcial} }) : ()),
    };
  }

  # A inconstância: o menor ano frente ao maior, só entre os anos completos
  # (#1077: o ano aberto parecia "recebeu menos" antes da 2ª parcela).
  my @completos = grep { !$_->{aberto} } @anos;
  my $inconstancia;
  if (@completos >= 2) {
    my ($min) = sort { $a->{total} <=> $b->{total} } @completos;
    my ($max) = sort { $b->{total} <=> $a->{total} } @completos;
    if ($max->{total} > 0) {
      my $pct = 0 + sprintf('%.0f', 100 * ($max->{total} - $min->{total}) / $max->{total});
      $inconstancia = {
        ano_menor => $min->{ano}, ano_maior => $max->{ano}, pct_abaixo => $pct,
        frase => $pct < 10
          ? "O repasse foi parecido nos anos carregados (o menor ficou $pct% abaixo do maior)."
          : "Em $min->{ano}, a escola recebeu $pct% menos do que em $max->{ano}, o ano de maior repasse.",
      };
    }
  }

  return { %$base, ligada => \1, uex => $uex, anos => \@anos, inconstancia => $inconstancia,
           # #1077: o último ano completo; só o aberto, se não houver outro
           por_aluno => $class->_por_aluno($dbh, $inep, $semelhantes, @completos ? \@completos : \@anos) };
}

sub _frase_calendario ($ano, $primeira, $c, $ate_mes = undef) {
  # #1077: no ano aberto, "não recebeu" só até o mês carregado
  return "Até " . nome_mes($ate_mes) . " de $ano, a escola ainda não recebeu repasse do PDDE." if !$primeira && $ate_mes;
  return "Em $ano, a escola não recebeu repasse do PDDE." unless $primeira;
  my $m = nome_mes($primeira);
  return "Em $ano, a primeira parcela chegou em $m." unless $c;
  my $usual = nome_mes($c->{mes_mediano});
  return $primeira > $c->{mes_p75}
    ? "Em $ano, a primeira parcela chegou em $m, depois do calendário usual: metade das UEx do país recebeu até $usual."
    : "Em $ano, a primeira parcela chegou em $m, dentro do calendário usual (metade das UEx do país recebeu até $usual).";
}

# O repasse por aluno no último ano completo carregado, frente às semelhantes.
sub _por_aluno ($class, $dbh, $inep, $semelhantes, $anos) {
  my ($ultimo) = reverse @$anos;
  return undef unless $ultimo;
  my $ano = $ultimo->{ano};
  my @ineps = grep { "$_" ne "$inep" } @$semelhantes;
  my $mat = $class->_matriculas($dbh, [ $inep, @ineps ]);
  my $tot = $class->_totais_ano($dbh, \@ineps, $ano);

  my $mine = $mat->{$inep};
  my $valor = $mine ? 0 + sprintf('%.2f', $ultimo->{total} / $mine->{matriculas}) : undef;
  my @grupo = map { $tot->{$_} / $mat->{$_}{matriculas} } grep { exists $tot->{$_} && $mat->{$_} } @ineps;
  my $med = _mediana(@grupo);
  my $posicao;
  if (defined $valor && defined $med && @grupo >= 3) {
    $posicao = $med == 0 ? undef
             : $valor > $med * 1.10 ? 'acima'
             : $valor < $med * 0.90 ? 'abaixo'
             : 'proximo';
  }
  return {
    ano        => $ano,
    ($ultimo->{aberto} ? (aberto => $ultimo->{aberto}) : ()),   # #1077: só o ano aberto, com o mês
    matriculas => $mine ? $mine->{matriculas} : undef,
    ano_censo  => $mine ? $mine->{ano_censo} : undef,
    valor      => $valor,
    semelhantes => {
      n        => scalar @grupo,
      mediana  => defined $med ? 0 + sprintf('%.2f', $med) : undef,
      posicao  => $posicao,
    },
  };
}

# --------------------------------------------------------------------------
# #716: recebido × planejado × executado e o saldo parado
# --------------------------------------------------------------------------

our $SALDO_PARADO_DIAS = 120;    # D4; a configuração (dinheiro.pdde.saldo_parado_dias) sobrepõe

# As ações dos planos não arquivados da escola, sem as canceladas.
sub _acoes ($class, $dbh, $inep) {
  return $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT a.custo_previsto::float8 AS custo_previsto, a.fonte_recurso,
           a.custo_executado::float8 AS custo_executado,
           a.prazo::text AS prazo, a.executado_em::text AS executado_em
      FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
     WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada'
    SQL
}

# Por fonte e ano: o recebido (só o PDDE tem fonte), o previsto e o executado
# do plano (o mesmo _pl_custos do relatório e da rede) e o saldo estimado.
sub recebido_planejado ($class, $dbh, $inep, $ano = undef) {
  my $rec = $dbh->selectall_arrayref(<<~'SQL', undef, 0 + $inep);
    SELECT left(ano_mes, 4)::int, sum(valor)::float8 FROM analytics.pdde_escola_mes WHERE codigo_inep = ? GROUP BY 1 ORDER BY 1
    SQL
  my %recebido = map { $_->[0] => $_->[1] } @$rec;
  my $acoes = $class->_acoes($dbh, $inep);
  my $todos = EduMaps::Roles::Business::Gestor::Planos::_pl_custos($acoes);
  my %anos = map { $_ => 1 } (keys %recebido, @{ $todos->{exercicios} });
  my @anos = sort { $a <=> $b } keys %anos;
  # #758 (DE-01): o padrão é o último ano com PDDE recebido (não o último
  # exercício do plano, que pode ser um ano ainda sem repasse); sem recebido,
  # o último ano do plano.
  $ano //= (sort { $a <=> $b } keys %recebido)[-1] // $anos[-1];
  my $c = defined $ano ? EduMaps::Roles::Business::Gestor::Planos::_pl_custos($acoes, $ano) : undef;

  my %por = map { $_->{fonte} => $_ } @{ $c ? $c->{por_fonte} : [] };
  my @fontes;
  for my $f (@EduMaps::Roles::Business::Gestor::Planos::FONTES_RECURSO, 'nao_informada') {
    my $x = $por{$f};
    my $tem_rec = $f eq 'pdde';
    next unless $x || ($tem_rec && exists $recebido{$ano // 0});
    my $recebido = $tem_rec ? (exists $recebido{$ano} ? 0 + sprintf('%.2f', $recebido{$ano}) : undef) : undef;
    my $exec = $x ? $x->{executado} : undef;
    push @fontes, {
      fonte        => $f,
      recebido     => $recebido,
      recebido_fonte => $tem_rec ? \1 : \0,   # só o PDDE tem o recebido conhecido
      previsto     => $x ? $x->{total} : undef,
      n_acoes      => $x ? $x->{n_acoes} : 0,
      executado    => $exec,
      n_executadas => $x ? $x->{n_executadas} : 0,
      saldo        => defined $recebido ? 0 + sprintf('%.2f', $recebido - ($exec // 0)) : undef,
    };
  }
  return {
    codigo_inep => 0 + $inep,
    ano         => $ano,
    anos        => \@anos,
    fontes      => \@fontes,
    n_acoes_sem_custo     => $c ? $c->{n_acoes_sem_custo} : 0,
    n_acoes_sem_executado => $c ? $c->{n_acoes_sem_executado} : 0,
    n_acoes_sem_prazo     => $c ? $c->{n_acoes_sem_prazo} : 0,
    n_executado_sem_data  => $c ? $c->{n_executado_sem_data} : 0,
  };
}

# O saldo parado das escolas: os repasses positivos do PDDE recebidos DEPOIS
# da última execução PDDE registrada no plano; se o mais antigo deles tem mais
# de $dias (contados do fim do mês do repasse), a escola tem saldo parado.
# Devolve { inep => { valor, desde (AAAAMM), dias } } só das escolas paradas.
#
# #743 (DM-01): duas regras para não chamar de "parado" o que é só falta de
# registro no EduMaps:
#   * só conta a escola que ACOMPANHA o PDDE no plano (alguma ação com a fonte
#     PDDE num plano não arquivado); as outras não têm como registrar;
#   * os repasses dos exercícios em que o FNDE marca a UEx como ADIMPLENTE (e
#     sem suspensão) em todos os programas não entram: a prestação daquele
#     ano está em dia no sistema oficial.
sub saldo_parado ($class, $dbh, $ineps, $dias = $SALDO_PARADO_DIAS, $hoje = undef) {
  return {} unless @$ineps;
  my @i = map { 0 + $_ } @$ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $hoje, \@i, \@i, \@i, \@i, $dias + 0);
    WITH hoje AS (SELECT COALESCE(?::date, (now() AT TIME ZONE 'America/Sao_Paulo')::date) AS d),
    acomp AS (
      SELECT DISTINCT p.cod_inep
        FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
    ),
    em_dia AS (
      SELECT codigo_inep, ano FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ANY(?)
       GROUP BY 1, 2
      HAVING bool_and(situacao_uex ILIKE 'adimplente%' AND NOT coalesce(suspensao_uex, false))
    ),
    rep AS (
      SELECT m.codigo_inep, m.ano_mes, sum(m.valor) AS v
        FROM analytics.pdde_escola_mes m
        JOIN acomp ac ON ac.cod_inep = m.codigo_inep
       WHERE m.codigo_inep = ANY(?)
         AND NOT EXISTS (SELECT 1 FROM em_dia e WHERE e.codigo_inep = m.codigo_inep AND e.ano = left(m.ano_mes, 4)::int)
       GROUP BY 1, 2 HAVING sum(m.valor) > 0
    ),
    ult AS (
      SELECT p.cod_inep, max(a.executado_em) AS ult
        FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada'
         AND a.fonte_recurso = 'pdde' AND a.custo_executado IS NOT NULL AND a.executado_em IS NOT NULL
       GROUP BY 1
    ),
    pend AS (
      SELECT r.codigo_inep, r.ano_mes, r.v,
             (to_date(r.ano_mes, 'YYYYMM') + interval '1 month' - interval '1 day')::date AS fim_mes
        FROM rep r LEFT JOIN ult u ON u.cod_inep = r.codigo_inep
       WHERE u.ult IS NULL OR u.ult < to_date(r.ano_mes, 'YYYYMM')
    )
    SELECT codigo_inep, sum(v)::float8 AS valor, min(ano_mes) AS desde,
           ((SELECT d FROM hoje) - min(fim_mes))::int AS dias
      FROM pend
     GROUP BY codigo_inep
    HAVING ((SELECT d FROM hoje) - min(fim_mes)) > ?
    SQL
  return { map { $_->{codigo_inep} => { valor => 0 + sprintf('%.2f', $_->{valor}), desde => $_->{desde}, dias => $_->{dias} } } @$rows };
}

# #761: as escolas (de uma lista de INEPs) que acompanham o PDDE no plano, isto
# é, com ação PDDE não cancelada num plano não arquivado (a regra da #743).
# Só delas o saldo estimado tem sentido; das demais seria o recebido inteiro.
sub acompanham_pdde ($class, $dbh, $ineps) {
  return {} unless @$ineps;
  my $c = $dbh->selectcol_arrayref(<<~'SQL', undef, [ map { 0 + $_ } @$ineps ]);
    SELECT DISTINCT p.cod_inep FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
     WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
    SQL
  return { map { (0 + $_) => 1 } @$c };
}

# #743: o contexto do saldo da escola para a tela: se ela acompanha o PDDE
# no plano e os exercícios em que o FNDE a marca em dia (adimplente, sem
# suspensão, em todos os programas).
sub contexto_saldo ($class, $dbh, $inep) {
  my ($acomp) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $inep);
    SELECT EXISTS (
      SELECT 1 FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde')
    SQL
  my $em_dia = $dbh->selectcol_arrayref(<<~'SQL', undef, 0 + $inep);
    SELECT ano FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ?
     GROUP BY 1 HAVING bool_and(situacao_uex ILIKE 'adimplente%' AND NOT coalesce(suspensao_uex, false))
     ORDER BY 1
    SQL
  return { acompanha_pdde => ($acomp ? \1 : \0), anos_fnde_em_dia => [ map { 0 + $_ } @$em_dia ],
           plano_vigente_id => $class->plano_vigente($dbh, $inep) };
}

# #759 (DE-02): o plano vigente mais recente da escola (onde registrar a ação
# paga com o PDDE); undef sem plano vigente.
sub plano_vigente ($class, $dbh, $inep) {
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $inep);
    SELECT id FROM clean.planos_gestao
     WHERE cod_inep = ? AND situacao = 'vigente' AND arquivado_em IS NULL
     ORDER BY fim DESC NULLS LAST, id DESC LIMIT 1
    SQL
  return defined $id ? 0 + $id : undef;
}

# Anexa o saldo parado aos resumos diários dos alertas (#373): só para os
# gestores de escola com algum plano vigente de alertas ligados. Quem não tem
# ação a vencer mas tem saldo parado passa a receber o resumo.
sub anexar_saldo_parado ($class, $dbh, $resumos, $dias, $hoje = undef) {
  my $cand = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} });
    SELECT DISTINCT g.id AS gestor_id, g.nome, g.email, p.cod_inep
      FROM clean.planos_gestao p
      JOIN clean.gestores g ON g.cod_inep::bigint = p.cod_inep
     WHERE p.situacao = 'vigente' AND p.arquivado_em IS NULL AND p.alertas_ativos AND g.email IS NOT NULL
    SQL
  return $resumos unless @$cand;
  my $sp = $class->saldo_parado($dbh, [ map { $_->{cod_inep} } @$cand ], $dias, $hoje);
  my %por_gestor = map { $_->{gestor_id} => $_ } @$resumos;
  for my $c (@$cand) {
    my $s = $sp->{ $c->{cod_inep} } or next;
    my $g = $por_gestor{ $c->{gestor_id} } //= do {
      push @$resumos, { gestor_id => $c->{gestor_id} + 0, nome => $c->{nome}, email => $c->{email},
                        cod_inep => $c->{cod_inep} + 0, planos => [], n_acoes => 0, assinatura => '' };
      $resumos->[-1];
    };
    $g->{saldo_parado} = $s;
    # Novidade = outro mês de início ou outro valor.
    $g->{assinatura} = Digest::SHA::sha256_hex(join "\n", $g->{assinatura}, "saldo:$s->{desde}:$s->{valor}");
  }
  return $resumos;
}

1;
