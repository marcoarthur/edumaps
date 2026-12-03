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

our $METODO = 'minimos-v2';   # #745: a série dos exercícios e a marca "na margem"
# #771 (DR-02): o histórico publicado em /fontes; a primeira linha é a atual.
our @HISTORICO = (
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
    my $margem = defined $pct ? 0 + sprintf('%.2f', $pct - $min) : undef;
    push @{ $por{ $r->{indicador} } }, {
      exercicio => 0 + $r->{exercicio}, bimestre => 0 + $r->{bimestre}, fechado => ($fech ? \1 : \0),
      pct_aplicado => $pct, margem => $margem,
      na_margem => ($fech && defined $margem && $margem >= 0 && $margem < $MARGEM ? \1 : \0),
      abaixo => ($fech && defined $margem && $margem < 0 ? \1 : \0),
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
    my $abaixo = $fechado && defined $pct && $pct < $min;
    push @ind, {
      indicador => $k, nome => $nome, minimo_legal => $min, base => $base,
      pct_aplicado => $pct, valor_apurado => $r->{valor_apurado}, minimo_declarado => $r->{minimo_declarado},
      declarado => (defined $pct ? \1 : \0), alerta => ($abaixo ? 'abaixo' : undef),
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
                   grep { $fechado && defined $_->{pct_aplicado} && $_->{pct_aplicado} >= $_->{minimo_legal} && $_->{pct_aplicado} - $_->{minimo_legal} < $MARGEM } @ind ],
    fonte => { nome => 'SICONFI (Tesouro Nacional): RREO Anexo 14, demonstrativo simplificado', url => 'https://siconfi.tesouro.gov.br' },
  };
}

sub n_alertas ($class, $lista) {
  my $n = 0;
  $n += scalar @{ $_->{minimos}{alertas} } for grep { $_->{minimos} } @$lista;
  return $n;
}

1;
