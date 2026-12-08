package EduMaps::Model::MatriculasSerie;
use Mojo::Base -strict, -signatures;
use utf8;

# #780 (DS-03 da P1/P2): a evolução das matrículas da escola e da rede, nas
# edições do Censo Escolar em clean.censo_matriculas_serie (#773). As mesmas
# regras do mercado: sem +100% para a escola sem a edição inicial, sem
# percentual de base pequena (menos de $BASE_MIN alunos na primeira edição).

our $EDICOES  = 3;
our $BASE_MIN = 30;
our @ETAPAS = (
  [ total         => 'qt_mat_bas',     'Educação básica (total)' ],
  [ creche        => 'qt_mat_inf_cre', 'Creche' ],
  [ pre_escola    => 'qt_mat_inf_pre', 'Pré-escola' ],
  [ anos_iniciais => 'qt_mat_fund_ai', 'Anos iniciais' ],
  [ anos_finais   => 'qt_mat_fund_af', 'Anos finais' ],
  [ medio         => 'qt_mat_med',     'Ensino médio' ],
  [ eja           => 'qt_mat_eja',     'EJA' ],
  [ especial      => 'qt_mat_esp',     'Educação especial' ],
);
our $FONTE = 'Censo Escolar (INEP): matrículas da educação básica por escola';

sub _tem ($dbh) { $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')") }

sub edicoes ($class, $dbh) {
  return [] unless _tem($dbh);
  my ($max) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_matriculas_serie');
  return defined $max ? [ map { 0 + $_ } ($max - $EDICOES + 1 .. $max) ] : [];
}

# { de, ate, n, pct | undef, base_pequena? } ou undef (com o motivo)
sub variacao ($class, $ini, $fim, $de, $ate) {
  return (undef, 'sem_edicao_anterior') unless defined $ini && $ini > 0;
  return (undef, 'sem_edicao_atual') unless defined $fim;
  my %v = (de => 0 + $de, ate => 0 + $ate, n => $fim - $ini,
           pct => ($ini >= $BASE_MIN ? 0 + sprintf('%.1f', 100 * ($fim - $ini) / $ini) : undef));
  $v{base_pequena} = \1 if $ini < $BASE_MIN;
  return (\%v, undef);
}

# As etapas a partir das somas por ano ({ano => {etapa => soma, n_etapa => escolas}}):
# [{ etapa, rotulo, anos => [{ano, total}], variacao }]. Etapa sem matrícula em
# nenhuma edição fica de fora, menos o total.
sub _etapas ($class, $rows, $eds) {
  my @out;
  for my $e (@ETAPAS) {
    my ($k, undef, $rot) = @$e;
    my @anos = map { my $r = $rows->{$_}; +{ ano => 0 + $_, total => ($r && $r->{"n_$k"} ? $r->{$k} : undef) } } @$eds;
    next if $k ne 'total' && !grep { $_->{total} } @anos;   # etapa que a escola/rede não oferece
    my ($v, $motivo) = $class->variacao($anos[0]{total}, $anos[-1]{total}, $eds->[0], $eds->[-1]);
    push @out, { etapa => $k, rotulo => $rot, anos => \@anos, variacao => $v, ($v ? () : (variacao_motivo => $motivo)) };
  }
  return \@out;
}

sub _somas { join ', ', map { "sum($_->[1])::int AS $_->[0], count($_->[1])::int AS n_$_->[0]" } @ETAPAS }

# A série por etapa de um conjunto de escolas
sub _por_etapa ($class, $dbh, $ineps, $eds) {
  my $rows = $dbh->selectall_hashref(
    "SELECT nu_ano_censo AS ano, ${\ _somas()} FROM clean.censo_matriculas_serie
      WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo BETWEEN ? AND ? GROUP BY 1", 'ano', undef,
    $ineps, $eds->[0], $eds->[-1]);
  return $class->_etapas($rows, $eds);
}

# #789 (DT-02): as redes do município, pela rede e pelo município da escola EM
# CADA edição (a que fechou ou mudou de rede conta onde estava). Só com a rede
# carregada em todas as edições: antes da recarga, a edição antiga não tem a
# coluna e a soma sairia errada.
our @REDES = (
  [ 3 => municipal => 'Rede municipal' ],
  [ 2 => estadual  => 'Rede estadual' ],
  [ 4 => privada   => 'Escolas privadas' ],
  [ 1 => federal   => 'Rede federal' ],
);
our %REDE_DE = map { ($_->[0] => $_) } @REDES;
our $AVISO_REDES = 'O Censo Escolar conta as matrículas de cada escola; não segue o aluno. Uma rede que perde ao '
  . 'lado de outra que ganha é uma coincidência no período, não prova que os alunos mudaram de rede. A mudança '
  . 'no número de crianças da cidade não aparece aqui.';

sub _rede_carregada ($class, $dbh, $eds) {
  my ($n) = $dbh->selectrow_array(
    'SELECT count(DISTINCT nu_ano_censo) FROM clean.censo_matriculas_serie
      WHERE nu_ano_censo = ANY(?::int[]) AND tp_dependencia IS NOT NULL', undef, $eds);
  return $n == @$eds;
}

# #790 (DT-03): a rede de UMA dependência (a municipal, por padrão) de cada
# município, na primeira e na última edição, pela rede e pelo município da
# escola em cada edição. { disponivel, motivo?, edicoes, base_min, fonte,
# redes => { codigo_ibge => { de_total, ate_total, variacao | variacao_motivo } } }
# #799 (DU-03): as etapas da comparação de redes (as do mercado, #800)
our @ETAPAS_REDES = qw(creche pre_escola anos_iniciais anos_finais medio);
my %ROTULO = map { ($_->[0] => $_->[2]) } @ETAPAS;

# Uma etapa da rede: { de, ate, variacao | variacao_motivo }. Sem matrícula na
# etapa na primeira edição: "sem_etapa" (nem na última) ou "abriu_etapa".
sub _etapa_rede ($class, $r0, $r1, $e, $eds) {
  my ($ini, $fim) = (($r0 ? $r0->{$e} : undef), ($r1 ? $r1->{$e} : undef));
  my %x = (de => $ini, ate => $fim);
  if ($r0 && $r1 && !($ini // 0)) { $x{variacao_motivo} = ($fim // 0) > 0 ? 'abriu_etapa' : 'sem_etapa'; return \%x }
  my ($v, $m) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
  $v ? ($x{variacao} = $v) : ($x{variacao_motivo} = $m);
  return \%x;
}

sub por_municipio ($class, $dbh, $codigos, $tp = 3) {
  my $eds = $class->edicoes($dbh);
  my @cod = map { 0 + $_ } @$codigos;
  my %out = (edicoes => $eds, base_min => $BASE_MIN, fonte => $FONTE, redes => {});
  return { %out, disponivel => \0, motivo => 'sem_serie' } unless @$eds && @cod;
  return { %out, disponivel => \0, motivo => 'serie_sem_rede' } unless $class->_rede_carregada($dbh, $eds);
  # #799 (DU-03): e as etapas, na mesma consulta
  my %col = map { ($_->[0] => $_->[1]) } @ETAPAS;
  my $somas = join ', ', map { "sum($col{$_})::int AS $_" } @ETAPAS_REDES;
  my $rows = $dbh->selectall_arrayref(
    "SELECT co_municipio AS c, nu_ano_censo AS a, sum(qt_mat_bas)::int AS total, $somas FROM clean.censo_matriculas_serie
      WHERE co_municipio = ANY(?::int[]) AND tp_dependencia = ? AND nu_ano_censo IN (?, ?) GROUP BY 1, 2",
    { Slice => {} }, \@cod, $tp, $eds->[0], $eds->[-1]);
  my %t;
  $t{ $_->{c} }{ $_->{a} } = $_ for @$rows;
  for my $c (@cod) {
    my ($r0, $r1) = ($t{$c}{ $eds->[0] }, $t{$c}{ $eds->[-1] });
    my ($ini, $fim) = map { $_ ? $_->{total} : undef } $r0, $r1;
    my ($v, $motivo) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
    my %et = map { my $e = $_; ($e => $class->_etapa_rede($r0, $r1, $e, $eds)) } @ETAPAS_REDES;
    $out{redes}{$c} = { de_total => $ini, ate_total => $fim, ($v ? (variacao => $v) : (variacao_motivo => $motivo)), etapas => \%et };
  }
  return { %out, etapas => [ map { +{ etapa => $_, rotulo => $ROTULO{$_} } } @ETAPAS_REDES ], disponivel => \1 };
}

# { disponivel, municipios => [{codigo_ibge, nome}], edicoes, redes => [{rede, rotulo, propria, etapas}], aviso }
# A última linha é o total do município (todas as redes).
sub municipio_redes ($class, $dbh, $municipios, $proprias = [], $eds = undef) {
  $eds //= $class->edicoes($dbh);
  my @mun = map { 0 + $_ } @$municipios;
  my %out = (edicoes => $eds, redes => [], aviso => $AVISO_REDES, fonte => $FONTE, base_min => $BASE_MIN, municipios => []);
  return { %out, disponivel => \0, motivo => 'sem_serie' } unless @$eds && @mun;
  return { %out, disponivel => \0, motivo => 'serie_sem_rede' } unless $class->_rede_carregada($dbh, $eds);
  $out{municipios} = [ map { +{ codigo_ibge => 0 + $_->[0], nome => $_->[1] } } @{ $dbh->selectall_arrayref(
    'SELECT codigo_ibge::int, nome_municipio FROM clean.malha_municipio WHERE codigo_ibge::int = ANY(?::int[]) ORDER BY 2',
    undef, \@mun) } ];
  my $sth = $dbh->prepare(
    "SELECT tp_dependencia AS tp, nu_ano_censo AS ano, ${\ _somas()} FROM clean.censo_matriculas_serie
      WHERE co_municipio = ANY(?::int[]) AND nu_ano_censo BETWEEN ? AND ? GROUP BY GROUPING SETS ((1, 2), (2))");
  $sth->execute(\@mun, $eds->[0], $eds->[-1]);
  my %por;
  while (my $r = $sth->fetchrow_hashref) { $por{ $r->{tp} // 'total' }{ $r->{ano} } = $r }
  my %prop = map { (0 + $_ => 1) } @$proprias;
  for my $rd (@REDES) {
    my ($tp, $k, $rot) = @$rd;
    next unless $por{$tp} && grep { $_->{total} } values %{ $por{$tp} };
    push @{ $out{redes} }, { rede => $k, rotulo => $rot, propria => ($prop{$tp} ? \1 : \0), etapas => $class->_etapas($por{$tp}, $eds) };
  }
  push @{ $out{redes} }, { rede => 'total', rotulo => 'Total do município', propria => \0, etapas => $class->_etapas($por{total} // {}, $eds) }
    if $por{total};
  return { %out, disponivel => \1 };
}

sub escola ($class, $dbh, $inep) {
  my $eds = $class->edicoes($dbh);
  return { edicoes => [], etapas => [], fonte => $FONTE } unless @$eds;
  return { cod_inep => 0 + $inep, edicoes => $eds, etapas => $class->_por_etapa($dbh, [ 0 + $inep ], $eds), fonte => $FONTE,
           base_min => $BASE_MIN, rede => $class->rede_da_escola($dbh, $inep, $eds) };
}

# #789 (DT-02): a variação, por etapa, da rede da escola no município dela (a
# rede e o município da edição mais recente da escola). undef sem a rede.
sub rede_da_escola ($class, $dbh, $inep, $eds) {
  my ($tp, $mun) = $dbh->selectrow_array(
    'SELECT tp_dependencia, co_municipio FROM clean.censo_matriculas_serie
      WHERE co_entidade = ? AND tp_dependencia IS NOT NULL AND co_municipio IS NOT NULL
      ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return undef unless $tp && $REDE_DE{$tp};
  my $m = $class->municipio_redes($dbh, [$mun], [$tp], $eds);
  return undef unless ${ $m->{disponivel} };
  my ($r) = grep { $_->{rede} eq $REDE_DE{$tp}[1] } @{ $m->{redes} };
  return undef unless $r;
  my $nome = $m->{municipios}[0] ? $m->{municipios}[0]{nome} : undef;
  return { rede => $r->{rede}, rotulo => lc($r->{rotulo}) . (defined $nome ? " de $nome" : ''), municipio => $nome,
           etapas => [ map { +{ etapa => $_->{etapa}, variacao => $_->{variacao},
                                ($_->{variacao} ? () : (variacao_motivo => $_->{variacao_motivo})) } } @{ $r->{etapas} } ] };
}

# A rede: a série somada e as escolas que mais ganharam e perderam alunos
# (o total, da primeira à última edição; só as que têm as duas edições).
# #789: e as outras redes do(s) município(s) da rede (outras_redes).
sub rede ($class, $dbh, $escolas, $n_destaque = 5) {
  my $eds = $class->edicoes($dbh);
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  return { edicoes => [], etapas => [], ganharam => [], perderam => [], fonte => $FONTE } unless @$eds && @ineps;
  my %tp_de = (Municipal => 3, Estadual => 2);
  my %mun = map { ($_->{co_municipio} => 1) } grep { $_->{co_municipio} } @$escolas;
  my %prop = map { ($tp_de{ $_->{dependencia} } => 1) } grep { $_->{dependencia} && $tp_de{ $_->{dependencia} } } @$escolas;
  my %nome = map { ((0 + $_->{cod_inep}) => $_->{nome}) } @$escolas;
  my $tot = $dbh->selectall_arrayref(
    'SELECT co_entidade, nu_ano_censo, qt_mat_bas FROM clean.censo_matriculas_serie
      WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo IN (?, ?)', undef, \@ineps, $eds->[0], $eds->[-1]);
  my %t;
  $t{ $_->[0] }{ $_->[1] } = $_->[2] for @$tot;
  my @var;
  for my $i (@ineps) {
    my ($ini, $fim) = ($t{$i}{ $eds->[0] }, $t{$i}{ $eds->[-1] });
    next unless defined $ini && defined $fim;
    my ($v) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
    push @var, { cod_inep => $i, nome => $nome{$i}, de => $ini, ate => $fim, variacao => $v } if $v;
  }
  my @desc = sort { $b->{variacao}{n} <=> $a->{variacao}{n} || $a->{nome} cmp $b->{nome} } @var;
  my @gan = grep { $_->{variacao}{n} > 0 } @desc;
  my @per = reverse grep { $_->{variacao}{n} < 0 } @desc;
  return { edicoes => $eds, etapas => $class->_por_etapa($dbh, \@ineps, $eds), n_escolas => scalar @ineps,
           ganharam => [ @gan[ 0 .. ($#gan < $n_destaque - 1 ? $#gan : $n_destaque - 1) ] ],
           perderam => [ @per[ 0 .. ($#per < $n_destaque - 1 ? $#per : $n_destaque - 1) ] ],
           fonte => $FONTE, base_min => $BASE_MIN,
           (%mun ? (outras_redes => $class->municipio_redes($dbh, [ sort keys %mun ], [ keys %prop ], $eds)) : ()) };
}

1;
