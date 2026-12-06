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

# A série por etapa de um conjunto de escolas: [{ etapa, rotulo, anos => [{ano, total}], variacao }]
sub _por_etapa ($class, $dbh, $ineps, $eds) {
  my $cols = join ', ', map { "sum($_->[1])::int AS $_->[0], count($_->[1])::int AS n_$_->[0]" } @ETAPAS;
  my $rows = $dbh->selectall_hashref(
    "SELECT nu_ano_censo AS ano, $cols FROM clean.censo_matriculas_serie
      WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo BETWEEN ? AND ? GROUP BY 1", 'ano', undef,
    $ineps, $eds->[0], $eds->[-1]);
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

sub escola ($class, $dbh, $inep) {
  my $eds = $class->edicoes($dbh);
  return { edicoes => [], etapas => [], fonte => $FONTE } unless @$eds;
  return { cod_inep => 0 + $inep, edicoes => $eds, etapas => $class->_por_etapa($dbh, [ 0 + $inep ], $eds), fonte => $FONTE,
           base_min => $BASE_MIN };
}

# A rede: a série somada e as escolas que mais ganharam e perderam alunos
# (o total, da primeira à última edição; só as que têm as duas edições).
sub rede ($class, $dbh, $escolas, $n_destaque = 5) {
  my $eds = $class->edicoes($dbh);
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  return { edicoes => [], etapas => [], ganharam => [], perderam => [], fonte => $FONTE } unless @$eds && @ineps;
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
           fonte => $FONTE, base_min => $BASE_MIN };
}

1;
