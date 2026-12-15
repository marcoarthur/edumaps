package EduMaps::Model::MinimosEducacao;
use Mojo::Base -strict, -signatures;
use utf8;

# #721 (épico #712): os mínimos legais da educação declarados pelo ente no
# RREO Anexo 14 (clean.siconfi_minimos_educacao, job SICONFI). O Anexo 08
# (MDE) não está na API do SICONFI; o complemento pelo SIOPE é a #739.
#
# Método `minimos-v1`:
#   * o mínimo é o LEGAL e fixo (25% MDE, 70% Fundeb, 50% e 15% do VAAT); o
#     "% mínimo a aplicar" declarado não entra (há ente que declara 0,15);
#   * alerta "abaixo do mínimo" só no exercício fechado (6º bimestre); o ano
#     em curso aparece "até o Nº bimestre", sem alerta;
#   * pct nulo = consultado e não declarado (o VAAT só existe para quem
#     recebe a complementação); sem linha = não carregado. Nunca zero.

our $METODO = 'minimos-v4';   # #905: o Fundeb do exercício (#901), com a precisão do calculado; #778, #745
# #771 (DR-02): o histórico publicado em /fontes; a primeira linha é a atual.
our @HISTORICO = (
  { versao => 'minimos-v4', data => '2026-12-15', mudou => 'O Fundeb do exercício ao lado dos mínimos (#901, #905): a receita realizada do DCA (SICONFI, Anexo I-C) quando carregada; sem ela, a base dos 70% que o ente declarou no RREO (o valor aplicado na remuneração sobre o percentual), que não é o Fundeb inteiro quando há complementação da União. A precisão, medida contra o DCA onde há os dois, vai junto. Sem percentual plausível, nada é calculado.' },
  { versao => 'minimos-v3', data => '2026-12-06', mudou => 'A declaração fora da faixa plausível (MDE de 0% a 60%, Fundeb 70% de 0% a 150%, VAAT de 0% a 100%) recebe a marca "fora do plausível — confira no SICONFI": o valor continua visível, mas não conta como abaixo, na margem ou cumpre, nem gera alerta (#778).' },
  { versao => 'minimos-v2', data => '2026-12-02', mudou => 'A série dos exercícios e a marca "na margem": até 1 ponto percentual acima do mínimo legal, que não é descumprimento (#745).' },
  { versao => 'minimos-v1', data => '2026-12-02', mudou => 'O mínimo legal e fixo (25% MDE, 70% Fundeb, 50% e 15% do VAAT) contra o declarado no RREO Anexo 14; o alerta "abaixo do mínimo" só no exercício fechado; pct nulo = não declarado, nunca zero (#721).' },
);
our $MARGEM = 1;              # pontos percentuais acima do mínimo legal: "na margem" (não é descumprimento)
our $AVISO  = 'É o que o ente declarou ao Tesouro (SICONFI, RREO Anexo 14). Não é a verificação legal; vale o julgamento do tribunal de contas.';

my @IND = (
  [ mde           => 25, 'Manutenção e desenvolvimento do ensino (MDE)', 'das receitas de impostos' ],
  [ fundeb_70     => 70, 'Fundeb na remuneração dos profissionais da educação', 'do Fundeb' ],
  [ vaat_infantil => 50, 'Complementação VAAT na educação infantil', 'da complementação VAAT' ],
  [ vaat_capital  => 15, 'Complementação VAAT em despesas de capital', 'da complementação VAAT' ],
);
my %IND = map { $_->[0] => $_ } @IND;

# #778 (DS-01): a faixa plausível de cada indicador. Fora dela, a declaração
# é impossível (ex.: o valor em reais no campo do percentual, 6.297.270,99%)
# e não vira "cumpre" nem "abaixo". O Fundeb vai a 150%: o saldo do ano
# anterior pode levar a aplicação acima de 100%.
our %FAIXA_PLAUSIVEL = (mde => [0, 60], fundeb_70 => [0, 150], vaat_infantil => [0, 100], vaat_capital => [0, 100]);
sub plausivel ($class, $indicador, $pct) {
  return 1 unless defined $pct;
  my $f = $FAIXA_PLAUSIVEL{$indicador} or return 1;
  return $pct >= $f->[0] && $pct <= $f->[1] ? 1 : 0;
}

sub anos ($class, $dbh, $ente) {
  return $dbh->selectall_arrayref(
    'SELECT exercicio, max(bimestre) AS bimestre FROM clean.siconfi_minimos_educacao
      WHERE ente = ? GROUP BY exercicio ORDER BY exercicio DESC', { Slice => {} }, $ente);
}

sub ano_padrao ($class, $anos) {
  my ($fechado) = grep { $_->{bimestre} == 6 } @$anos;
  return ($fechado // $anos->[0] // {})->{exercicio};
}

# #745 (DM-03): a série de cada indicador nos exercícios carregados (o
# último bimestre de cada um), com a margem sobre o mínimo legal e a marca
# "na margem" no exercício fechado a menos de $MARGEM ponto do mínimo.
sub serie ($class, $dbh, $ente) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ente);
    SELECT DISTINCT ON (exercicio, indicador) exercicio, bimestre, indicador, pct_aplicado::float8
      FROM clean.siconfi_minimos_educacao WHERE ente = ?
     ORDER BY exercicio, indicador, bimestre DESC
    SQL
  my %por;
  for my $r (@$rows) {
    my $min = $IND{ $r->{indicador} } ? $IND{ $r->{indicador} }[1] : next;
    my $fech = $r->{bimestre} == 6;
    my $pct = $r->{pct_aplicado};
    my $ok = $class->plausivel($r->{indicador}, $pct);   # #778
    my $margem = (defined $pct && $ok) ? 0 + sprintf('%.2f', $pct - $min) : undef;
    push @{ $por{ $r->{indicador} } }, {
      exercicio => 0 + $r->{exercicio}, bimestre => 0 + $r->{bimestre}, fechado => ($fech ? \1 : \0),
      pct_aplicado => $pct, margem => $margem,
      na_margem => ($fech && defined $margem && $margem >= 0 && $margem < $MARGEM ? \1 : \0),
      abaixo => ($fech && defined $margem && $margem < 0 ? \1 : \0),
      fora_do_plausivel => ($ok ? \0 : \1),
    };
  }
  return [ map { { indicador => $_->[0], nome => $_->[2], minimo_legal => $_->[1], anos => $por{ $_->[0] } // [] } } @IND ];
}

sub _br ($v) { (my $s = sprintf('%.2f', $v)) =~ s/0+$//; $s =~ s/\.$//; $s =~ tr/./,/; $s }

# Os mínimos do ente no exercício (o último bimestre carregado); undef sem
# carga. $ano undef: o padrão (o último fechado).
sub por_ente ($class, $dbh, $ente, $ano = undef) {
  $ano //= $class->ano_padrao($class->anos($dbh, $ente)) or return undef;
  my $rows = $dbh->selectall_hashref(<<~'SQL', 'indicador', undef, $ente, $ano, $ente, $ano);
    SELECT indicador, bimestre, pct_aplicado::float8, valor_apurado::float8, minimo_declarado::float8,
           simplificado, dt_snapshot::text AS dt_snapshot
      FROM clean.siconfi_minimos_educacao
     WHERE ente = ? AND exercicio = ?
       AND bimestre = (SELECT max(bimestre) FROM clean.siconfi_minimos_educacao WHERE ente = ? AND exercicio = ?)
    SQL
  return undef unless %$rows;
  my ($um) = values %$rows;
  my $fechado = $um->{bimestre} == 6;
  my (@ind, @alertas);
  for my $d (@IND) {
    my ($k, $min, $nome, $base) = @$d;
    my $r = $rows->{$k} // {};
    my $pct = $r->{pct_aplicado};
    my $ok = $class->plausivel($k, $pct);   # #778: a declaração impossível não é "abaixo"
    my $abaixo = $ok && $fechado && defined $pct && $pct < $min;
    push @ind, {
      indicador => $k, nome => $nome, minimo_legal => $min, base => $base,
      pct_aplicado => $pct, valor_apurado => $r->{valor_apurado}, minimo_declarado => $r->{minimo_declarado},
      declarado => (defined $pct ? \1 : \0), alerta => ($abaixo ? 'abaixo' : undef),
      fora_do_plausivel => ($ok ? \0 : \1),
      faixa_plausivel => $FAIXA_PLAUSIVEL{$k},
    };
    push @alertas, { indicador => $k, nome => $nome,
      texto => sprintf('declarou %s%% %s, abaixo do mínimo legal de %d%%', _br($pct), $base, $min) } if $abaixo;
  }
  return {
    exercicio => 0 + $ano, bimestre => 0 + $um->{bimestre}, fechado => ($fechado ? \1 : \0),
    simplificado => ($um->{simplificado} ? \1 : \0), dt_snapshot => $um->{dt_snapshot},
    algum_declarado => ((grep { ${ $_->{declarado} } } @ind) ? \1 : \0),
    indicadores => \@ind, alertas => \@alertas, metodo => $METODO, aviso => $AVISO,
    serie => $class->serie($dbh, $ente), margem => $MARGEM,   # #745
    na_margem => [ map { +{ indicador => $_->{indicador}, nome => $_->{nome} } }
                   grep { $fechado && !${ $_->{fora_do_plausivel} } && defined $_->{pct_aplicado} && $_->{pct_aplicado} >= $_->{minimo_legal} && $_->{pct_aplicado} - $_->{minimo_legal} < $MARGEM } @ind ],
    fora_do_plausivel => [ map { +{ indicador => $_->{indicador}, nome => $_->{nome}, pct_aplicado => $_->{pct_aplicado}, faixa => $_->{faixa_plausivel} } }
                           grep { ${ $_->{fora_do_plausivel} } } @ind ],   # #778
    fonte => { nome => 'SICONFI (Tesouro Nacional): RREO Anexo 14, demonstrativo simplificado', url => 'https://siconfi.tesouro.gov.br' },
    fundeb => $class->fundeb($dbh, $ente, 0 + $ano, $rows->{fundeb_70}),   # #901
  };
}

# #901 (CS-01): o Fundeb inteiro do exercício, para ninguém ler a
# complementação da União como o Fundeb. A receita realizada (DCA, Anexo I-C)
# quando carregada; senão, a base calculada do próprio RREO: o valor aplicado
# na remuneração sobre o percentual declarado (marcada "calculada"). A
# complementação da União do ano vem do DCA ou, sem ele, dos repasses (CGU).
# Sem receita nem percentual plausível: undef (a tela mostra "—").
sub fundeb ($class, $dbh, $ente, $ano, $f70) {
  return undef unless $ente =~ /^\d{7}$/;
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, substr($ente, 0, 6), $ano);
    SELECT SUM(valor)::float8 AS receita,
           SUM(valor) FILTER (WHERE coluna_receita = '1.7.1.5.00.0.0')::float8 AS complementacao
      FROM (SELECT DISTINCT ON (codigo_ibge, exercicio, coluna_receita) *
              FROM clean.siconfi_receita
             WHERE tipo_receita = 'fundeb' AND classificacao = 'realizada'
               AND left(codigo_ibge, 6) = ? AND exercicio = ?
             ORDER BY codigo_ibge, exercicio, coluna_receita, dt_snapshot DESC) x
    SQL
  my ($cgu) = $dbh->selectrow_array(<<~'SQL', undef, $ente, $ano);
    SELECT round(sum(valor_transferido), 2)::float8
      FROM (SELECT DISTINCT ON (programa, data_inicio, data_fim) valor_transferido
              FROM clean.transferencia_educ
             WHERE codigo_ibge = ? AND programa = 'FUNDEB' AND extract(year FROM data_inicio) = ?
             ORDER BY programa, data_inicio, data_fim, dt_snapshot DESC) t
    SQL
  my %o = (exercicio => $ano);
  if ($r && $r->{receita} && $r->{receita} > 0) {
    %o = (%o, receita => 0 + sprintf('%.2f', $r->{receita}), calculada => \0,
          fonte => 'SICONFI (Tesouro Nacional), DCA, Anexo I-C: receita bruta realizada do Fundeb e da complementação da União');
    if (defined $r->{complementacao}) { $o{complementacao} = 0 + sprintf('%.2f', $r->{complementacao}); $o{fonte_complementacao} = 'DCA' }
  }
  else {
    my $pct = $f70 ? $f70->{pct_aplicado} : undef;
    my $val = $f70 ? $f70->{valor_apurado} : undef;
    return undef unless defined $pct && defined $val && $pct > 0 && $val > 0 && $class->plausivel('fundeb_70', $pct);
    %o = (%o, receita => 0 + sprintf('%.2f', $val / ($pct / 100)), calculada => \1,
          fonte => sprintf('Calculado do declarado ao Tesouro (RREO Anexo 14): R$ %s aplicados na remuneração são %s%% do Fundeb.',
                           _reais($val), _br($pct)));
  }
  if (!defined $o{complementacao} && defined $cgu && $cgu > 0) { $o{complementacao} = $cgu; $o{fonte_complementacao} = 'CGU' }
  if (${ $o{calculada} }) {
    # #905: sem o DCA, o calculado é a base dos 70% declarada. Com
    # complementação, ela não é o Fundeb inteiro (a precisão diz quanto falta)
    $o{frase} = sprintf('A base dos 70%% do Fundeb que o município declarou para %d: R$ %s%s.', $ano, _reais($o{receita}),
      defined $o{complementacao} ? sprintf('. A complementação da União do ano foi de R$ %s, e a base declarada pode não incluir toda ela', _reais($o{complementacao})) : '');
    $o{precisao} = $class->fundeb_precisao($dbh, $ano);
  }
  else {
    $o{frase} = sprintf('O Fundeb de %d: R$ %s%s.', $ano, _reais($o{receita}),
      defined $o{complementacao} ? sprintf(', dos quais R$ %s de complementação da União', _reais($o{complementacao})) : '');
  }
  $o{metodo} = $METODO;
  return \%o;
}

# #905 (FU-02): a precisão da base calculada, medida no exercício contra a
# receita do DCA, onde há os dois. Sem complementação, a base declarada deve
# bater com a receita (até 2%); com ela, a mediana da parte da complementação
# que ficou de fora. undef sem município com os dois no exercício.
sub fundeb_precisao ($class, $dbh, $ano) {
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $ano, $ano);
    WITH d AS (
      SELECT left(codigo_ibge, 6) AS c6, sum(valor) AS rec,
             coalesce(sum(valor) FILTER (WHERE coluna_receita = '1.7.1.5.00.0.0'), 0) AS comp
        FROM (SELECT DISTINCT ON (codigo_ibge, coluna_receita) *
                FROM clean.siconfi_receita
               WHERE tipo_receita = 'fundeb' AND classificacao = 'realizada' AND exercicio = ?
               ORDER BY codigo_ibge, coluna_receita, dt_snapshot DESC) x
       GROUP BY 1 HAVING sum(valor) > 0),
    m AS (
      SELECT left(ente, 6) AS c6, valor_apurado / (pct_aplicado / 100) AS base
        FROM clean.siconfi_minimos_educacao
       WHERE indicador = 'fundeb_70' AND bimestre = 6 AND exercicio = ? AND length(ente) = 7
         AND pct_aplicado > 0 AND pct_aplicado <= 150 AND valor_apurado > 0)
    SELECT count(*) FILTER (WHERE comp = 0)::int AS n_sem,
           count(*) FILTER (WHERE comp = 0 AND abs(base / rec - 1) <= 0.02)::int AS n_sem_ate2,
           count(*) FILTER (WHERE comp > 0)::int AS n_com,
           (percentile_cont(0.5) WITHIN GROUP (ORDER BY (rec - base) / comp) FILTER (WHERE comp > 0))::float8 AS falta_med
      FROM d JOIN m USING (c6)
    SQL
  return undef unless $r && ($r->{n_sem} + $r->{n_com});
  my $falta = defined $r->{falta_med} ? 0 + sprintf('%.0f', 100 * $r->{falta_med}) : undef;
  my @p;
  push @p, sprintf('sem complementação da União, a base declarada bate com a receita do Fundeb (até 2%%) em %d de %d', $r->{n_sem_ate2}, $r->{n_sem}) if $r->{n_sem};
  push @p, sprintf('com complementação, deixa de fora, em mediana, %d%% dela (%d município%s)', $falta, $r->{n_com}, $r->{n_com} == 1 ? '' : 's') if $r->{n_com} && defined $falta;
  return {
    exercicio => 0 + $ano, n_sem_complementacao => $r->{n_sem}, n_sem_complementacao_ate_2pct => $r->{n_sem_ate2},
    n_com_complementacao => $r->{n_com}, falta_complementacao_mediana_pct => $falta,
    texto => sprintf('Conferido contra a receita realizada (DCA) nos municípios com os dois em %d: %s.', $ano, join('; ', @p)),
  };
}

sub _reais ($v) {
  my $s = sprintf('%.2f', $v);
  my ($i, $d) = split /\./, $s;
  1 while $i =~ s/^(\d+)(\d{3})/$1.$2/;
  return "$i,$d";
}

# #770 (DR-01): os mínimos de TODAS as redes de uma lista (as municipais da
# UF), num exercício fechado, para a comparação de redes. Exercício padrão: o
# último fechado com cobertura (ao menos metade dos entes do exercício fechado
# mais coberto), para que um ano em carga, com poucos entes, não vire o padrão.
# Marca por indicador: cumpre, na_margem (até $MARGEM ponto acima), abaixo ou
# nao_declarado (sem pct ou sem linha). Nunca zero.
our $COBERTURA_MIN = 0.5;
sub redes ($class, $dbh, $redes, $ano_pedido = undef) {
  my @entes = map { "$_->{codigo_ibge}" } @$redes;
  my $base = { exercicio => undef, exercicios => [], redes => [], n_redes => scalar @entes, n_declararam => 0, n_fora_do_plausivel => 0,
               n_abaixo => 0, n_na_margem => 0, metodo => $METODO, margem => $MARGEM, aviso => $AVISO,
               fonte => { nome => 'SICONFI (Tesouro Nacional): RREO Anexo 14, demonstrativo simplificado', url => 'https://siconfi.tesouro.gov.br' } };
  return $base unless @entes;
  # os exercícios fechados (6º bimestre) com quantos entes declararam o MDE
  my $cob = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@entes);
    SELECT exercicio, count(DISTINCT ente) FILTER (WHERE pct_aplicado IS NOT NULL) AS n
      FROM clean.siconfi_minimos_educacao
     WHERE ente = ANY(?) AND bimestre = 6 AND indicador = 'mde'
     GROUP BY 1 ORDER BY 1 DESC
    SQL
  my ($max) = sort { $b <=> $a } map { $_->{n} } @$cob;
  my @validos = grep { $max && $_->{n} >= $COBERTURA_MIN * $max } @$cob;
  my ($pedido) = defined $ano_pedido ? grep { $_->{exercicio} == $ano_pedido } @$cob : ();
  my $ano = $pedido ? $pedido->{exercicio} : @validos ? $validos[0]{exercicio} : undef;
  $base->{exercicios} = [ map { 0 + $_->{exercicio} } @$cob ];
  return $base unless defined $ano;
  my %v;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@entes, $ano);
    SELECT ente, indicador, pct_aplicado::float8 FROM clean.siconfi_minimos_educacao
     WHERE ente = ANY(?) AND exercicio = ? AND bimestre = 6 AND indicador IN ('mde', 'fundeb_70')
    SQL
  $v{ $_->{ente} }{ $_->{indicador} } = $_->{pct_aplicado} for @$rows;
  my $marca = sub ($pct, $min, $ind) {
    return 'nao_declarado' unless defined $pct;
    return 'fora_do_plausivel' unless $class->plausivel($ind, $pct);   # #778
    return 'abaixo' if $pct < $min;
    return $pct - $min < $MARGEM ? 'na_margem' : 'cumpre';
  };
  my @l;
  for my $r (@$redes) {
    my $x = $v{"$r->{codigo_ibge}"} // {};
    my %ind = map { my $min = $IND{$_}[1];
      ($_ => { pct => (defined $x->{$_} ? 0 + sprintf('%.2f', $x->{$_}) : undef), marca => $marca->($x->{$_}, $min, $_) }) } qw(mde fundeb_70);
    push @l, { codigo_ibge => "$r->{codigo_ibge}", municipio => $r->{municipio}, porte => $r->{porte}, %ind };
  }
  # #906 (FU-01): o Fundeb do exercício de cada rede, para a pauta entre municípios
  my $fb = $class->fundeb_redes($dbh, $redes, 0 + $ano);
  $_->{fundeb} = $fb->{por_ente}{ $_->{codigo_ibge} } for @l;
  $base->{fundeb} = { map { ($_ => $fb->{$_}) } grep { $_ ne 'por_ente' } keys %$fb };
  $base->{exercicio}    = 0 + $ano;
  $base->{redes}        = \@l;
  $base->{n_declararam} = scalar grep { defined $_->{mde}{pct} } @l;
  $base->{n_fora_do_plausivel} = scalar grep { $_->{mde}{marca} eq 'fora_do_plausivel' || $_->{fundeb_70}{marca} eq 'fora_do_plausivel' } @l;   # #778
  $base->{faixa_plausivel} = { map { ($_ => $FAIXA_PLAUSIVEL{$_}) } qw(mde fundeb_70) };
  $base->{n_abaixo}     = scalar grep { $_->{mde}{marca} eq 'abaixo' || $_->{fundeb_70}{marca} eq 'abaixo' } @l;
  $base->{n_na_margem}  = scalar grep { ($_->{mde}{marca} eq 'na_margem' || $_->{fundeb_70}{marca} eq 'na_margem')
                                        && $_->{mde}{marca} ne 'abaixo' && $_->{fundeb_70}{marca} ne 'abaixo' } @l;
  return $base;
}

# #906 (FU-01): o Fundeb do exercício de várias redes de uma vez, com a
# mesma regra do `fundeb` (#901/#905): o DCA, senão a base dos 70% declarada.
# A parte da União no Fundeb só com o DCA (a base declarada pode não incluir
# a complementação). A complementação por matrícula (CGU, ou o DCA) cobre
# todas as redes com repasse: é a medida da dependência da União que se
# compara entre municípios. Matrículas (#911): as que o Fundeb do município
# paga, a rede municipal e as conveniadas com o município, no Censo mais
# recente, sem os fatores de ponderação (uma aproximação).
sub fundeb_redes ($class, $dbh, $redes, $ano) {
  my @entes = map { "$_->{codigo_ibge}" } @$redes;
  my %c6 = map { (substr($_, 0, 6) => $_) } @entes;
  my $dca = $dbh->selectall_hashref(<<~'SQL', 'c6', undef, [ keys %c6 ], $ano);
    SELECT left(codigo_ibge, 6) AS c6, sum(valor)::float8 AS receita,
           sum(valor) FILTER (WHERE coluna_receita = '1.7.1.5.00.0.0')::float8 AS complementacao
      FROM (SELECT DISTINCT ON (codigo_ibge, coluna_receita) *
              FROM clean.siconfi_receita
             WHERE tipo_receita = 'fundeb' AND classificacao = 'realizada'
               AND left(codigo_ibge, 6) = ANY(?) AND exercicio = ?
             ORDER BY codigo_ibge, coluna_receita, dt_snapshot DESC) x
     GROUP BY 1 HAVING sum(valor) > 0
    SQL
  my $rreo = $dbh->selectall_hashref(<<~'SQL', 'ente', undef, \@entes, $ano);
    SELECT ente, pct_aplicado::float8 AS pct, valor_apurado::float8 AS valor
      FROM clean.siconfi_minimos_educacao
     WHERE ente = ANY(?) AND exercicio = ? AND bimestre = 6 AND indicador = 'fundeb_70'
    SQL
  my $cgu = $dbh->selectall_hashref(<<~'SQL', 'codigo_ibge', undef, \@entes, $ano);
    SELECT codigo_ibge, round(sum(valor_transferido), 2)::float8 AS valor
      FROM (SELECT DISTINCT ON (codigo_ibge, data_inicio, data_fim) codigo_ibge, valor_transferido
              FROM clean.transferencia_educ
             WHERE codigo_ibge = ANY(?) AND programa = 'FUNDEB' AND extract(year FROM data_inicio) = ?
             ORDER BY codigo_ibge, data_inicio, data_fim, dt_snapshot DESC) t
     GROUP BY 1
    SQL
  # #911 (FR-01): o Fundeb do município paga também as matrículas das
  # conveniadas com ele (parceria municipal, ou estadual e municipal)
  my $conv = $dbh->selectall_hashref(<<~'SQL', 'codigo_ibge', undef, \@entes);
    SELECT e.co_municipio::text AS codigo_ibge, coalesce(sum(m.qt_mat_bas), 0)::int AS matriculas
      FROM clean.censo_escolas e
      JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = e.nu_ano_censo
     WHERE e.nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas)
       AND e.co_municipio::text = ANY(?) AND e.tp_dependencia = 4 AND e.tp_situacao_funcionamento = 1
       AND e.in_poder_publico_parceria = 1 AND e.tp_poder_publico_parceria IN (1, 3)
     GROUP BY 1
    SQL
  my $r2 = sub ($v) { defined $v ? 0 + sprintf('%.2f', $v) : undef };
  my (%por, $n_dca, $n_base, $n_comp);
  for my $r (@$redes) {
    my $e = "$r->{codigo_ibge}";
    my $d = $dca->{ substr($e, 0, 6) };
    my $m = $rreo->{$e};
    my ($valor, $origem);
    if ($d) { ($valor, $origem) = ($d->{receita}, 'dca') }
    elsif ($m && defined $m->{pct} && defined $m->{valor} && $m->{pct} > 0 && $m->{valor} > 0 && $class->plausivel('fundeb_70', $m->{pct})) {
      ($valor, $origem) = ($m->{valor} / ($m->{pct} / 100), 'base_declarada');
    }
    my $comp = $d && defined $d->{complementacao} ? $d->{complementacao} : $cgu->{$e} ? $cgu->{$e}{valor} : undef;
    my $mat_rede = $r->{matriculas};
    my $mat_conv = $conv->{$e} ? $conv->{$e}{matriculas} : 0;
    my $mat = ($mat_rede // 0) + $mat_conv || undef;   # #911: as que o Fundeb do município paga
    $n_dca++ if ($origem // '') eq 'dca';
    $n_base++ if ($origem // '') eq 'base_declarada';
    $n_comp++ if $comp;
    $por{$e} = {
      valor => $r2->($valor), origem => $origem,
      complementacao => $r2->($comp), fonte_complementacao => ($comp ? ($d && defined $d->{complementacao} ? 'DCA' : 'CGU') : undef),
      parte_uniao_pct => (($origem // '') eq 'dca' && defined $comp ? 0 + sprintf('%.1f', 100 * $comp / $valor) : undef),
      complementacao_por_matricula => ($comp && $mat ? 0 + sprintf('%.2f', $comp / $mat) : undef),
      fundeb_por_matricula => (defined $valor && $mat ? 0 + sprintf('%.2f', $valor / $mat) : undef),
      matriculas => $mat, matriculas_rede => $mat_rede, matriculas_conveniadas => $mat_conv,
    };
  }
  return {
    exercicio => $ano, metodo => $METODO, n_redes => scalar @entes,
    n_dca => $n_dca // 0, n_base_declarada => $n_base // 0, n_sem => @entes - ($n_dca // 0) - ($n_base // 0),
    n_com_complementacao => $n_comp // 0,
    precisao => $class->fundeb_precisao($dbh, $ano),
    fonte => 'Fundeb: SICONFI (Tesouro Nacional), DCA Anexo I-C, ou a base dos 70% declarada no RREO Anexo 14. Complementação: DCA ou CGU (Portal da Transparência). Matrículas: Censo Escolar (INEP), a rede municipal e as conveniadas com o município.',
    por_ente => \%por,
  };
}

sub n_alertas ($class, $lista) {
  my $n = 0;
  $n += scalar @{ $_->{minimos}{alertas} } for grep { $_->{minimos} } @$lista;
  return $n;
}

1;
