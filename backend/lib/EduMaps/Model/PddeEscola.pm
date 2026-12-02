package EduMaps::Model::PddeEscola;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0 min max);
use EduMaps::Model::UexEscola;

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
      frase_calendario => _frase_calendario($ano, $primeira, $c),
    };
  }

  # A inconstância: o menor ano frente ao maior.
  my $inconstancia;
  if (@anos >= 2) {
    my ($min) = sort { $a->{total} <=> $b->{total} } @anos;
    my ($max) = sort { $b->{total} <=> $a->{total} } @anos;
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
           por_aluno => $class->_por_aluno($dbh, $inep, $semelhantes, \@anos) };
}

sub _frase_calendario ($ano, $primeira, $c) {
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

1;
