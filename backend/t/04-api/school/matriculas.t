# t/04-api/school/matriculas.t
# #780 (DS-03 da P1/P2): a evolução das matrículas da escola (rota pública) e
# da rede (modelo), sobre clean.censo_matriculas_serie. INEPs 6078xxxx: só
# este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $tem = $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $tem;

my %I = (a => 60780001, b => 60780002, nova => 60780003, peq => 60780004);
my $limpar = sub { $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ values %I ]) };
$limpar->();
END { $limpar->() if $dbh && $tem }

my $eds = EduMaps::Model::MatriculasSerie->edicoes($dbh);
my ($e1, $e2, $e3) = @$eds;
my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre, qt_mat_inf_pre) VALUES (?, ?, ?, ?, ?)');
# a: 237 → 234 → 229, com a creche subindo e a pré caindo
$ins->execute($e1, $I{a}, 237, 104, 133); $ins->execute($e2, $I{a}, 234, 105, 129); $ins->execute($e3, $I{a}, 229, 130, 99);
# b: 100 → 150 (ganhou); nova: só as duas últimas; peq: 10 → 40 (base pequena)
$ins->execute($e1, $I{b}, 100, undef, undef); $ins->execute($e3, $I{b}, 150, undef, undef);
$ins->execute($e2, $I{nova}, 50, undef, undef); $ins->execute($e3, $I{nova}, 60, undef, undef);
$ins->execute($e1, $I{peq}, 10, undef, undef); $ins->execute($e3, $I{peq}, 40, undef, undef);

subtest 'a escola, pela rota pública' => sub {
  my $r = $t->get_ok("/api/school/$I{a}/matriculas")->status_is(200)->tx->res->json;
  is $r->{edicoes}, [ $e1, $e2, $e3 ], 'as três edições';
  my %E = map { ($_->{etapa} => $_) } @{ $r->{etapas} };
  is [ map { $_->{total} } @{ $E{total}{anos} } ], [237, 234, 229], 'o total';
  is $E{total}{variacao}, { de => $e1, ate => $e3, n => -8, pct => -3.4 }, 'perdeu 8 (−3,4%)';
  is $E{creche}{variacao}{pct}, 25, 'a creche +25%';
  ok !$E{medio}, 'etapa que a escola não oferece fica de fora';
  my $nova = $t->get_ok("/api/school/$I{nova}/matriculas")->tx->res->json;
  my ($tn) = grep { $_->{etapa} eq 'total' } @{ $nova->{etapas} };
  is [ $tn->{variacao}, $tn->{variacao_motivo} ], [ undef, 'sem_edicao_anterior' ], 'escola nova: sem variação, nunca +100%';
  my $peq = $t->get_ok("/api/school/$I{peq}/matriculas")->tx->res->json;
  my ($tp) = grep { $_->{etapa} eq 'total' } @{ $peq->{etapas} };
  is [ @{ $tp->{variacao} }{qw(n pct)} ], [30, undef], 'base pequena: só a diferença em alunos';
  $t->get_ok('/api/school/1234/matriculas')->status_is(404, 'INEP inválido');
};

subtest 'a rede: a soma e as que mais ganharam e perderam' => sub {
  my $r = EduMaps::Model::MatriculasSerie->rede($dbh, [ map { { cod_inep => $I{$_}, nome => "Escola $_" } } sort keys %I ]);
  my ($tot) = grep { $_->{etapa} eq 'total' } @{ $r->{etapas} };
  is [ map { $_->{total} } @{ $tot->{anos} } ], [ 347, 284, 479 ], 'a soma por edição (só quem tem a edição)';
  is $r->{n_escolas}, 4, 'as escolas da rede';
  is [ map { $_->{nome} } @{ $r->{ganharam} } ], [ 'Escola b', 'Escola peq' ], 'ganharam, do maior ganho ao menor';
  is [ map { $_->{nome} } @{ $r->{perderam} } ], [ 'Escola a' ], 'perderam';
  ok !(grep { $_->{nome} eq 'Escola nova' } @{ $r->{ganharam} }, @{ $r->{perderam} }), 'a escola nova fica fora dos destaques';
};

$t->get_ok('/api/rede/matriculas')->status_is(401, 'a da rede exige a conta de rede');

done_testing;
