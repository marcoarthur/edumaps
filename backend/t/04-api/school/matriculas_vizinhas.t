# t/04-api/school/matriculas_vizinhas.t
# #798 (DU-02 da P1/P2): as escolas públicas vizinhas da escola, por etapa,
# na série das matrículas (rota pública). INEPs 607980xx num ponto do mar
# (-18,7; -31,7) que nenhum outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");

my %I = (c => 60798001, v1 => 60798002, v2 => 60798003, fechou => 60798004, abriu => 60798005, priv => 60798006,
         longe => 60798007, solta => 60798008);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
};
$limpar->();
END { $limpar->() }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($e1, $e2, $e3) = @{ EduMaps::Model::MatriculasSerie->edicoes($dbh) };
my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento, geometry)
  VALUES (?, ?, ?, ?, 9979801, 'Vila do Mar', 'YN', 1, ST_SetSRID(ST_MakePoint(?, -31.7), 4674))});
# a 1 grau de longitude em -31,7 ≈ 94,7 km: 0,003 ≈ 284 m, 0,005 ≈ 473 m, 0,009 ≈ 852 m, 0,015 ≈ 1,4 km
for ([c => 3, 0], [v1 => 3, 0.005], [v2 => 2, 0.009], [abriu => 3, 0.007], [priv => 4, 0.004], [longe => 3, 0.015]) {
  $ce->execute($censo, $I{ $_->[0] }, "Escola $_->[0]", $_->[1], -18.7 + $_->[2]);
}
$ce->execute($e1, $I{fechou}, 'Escola fechou', 3, -18.7 + 0.003);   # só no Censo antigo
$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
  tp_situacao_funcionamento) VALUES (?, ?, 'Escola solta', 3, 9979801, 'Vila do Mar', 'YN', 1)}, undef, $censo, $I{solta});

my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_pre, qt_mat_inf_cre, tp_dependencia, co_municipio)
  VALUES (?, ?, ?, ?, ?, ?, 9979801)');
my $par = sub ($k, $tp, $pre0, $pre1, $cre0 = 0, $cre1 = 0) {
  $ins->execute($e1, $I{$k}, $pre0 + $cre0, $pre0, $cre0, $tp) if defined $pre0;
  $ins->execute($e3, $I{$k}, $pre1 + $cre1, $pre1, $cre1, $tp) if defined $pre1;
};
$par->(c => 3, 133, 99, 104, 130);
$par->(v1 => 3, 100, 120);
$par->(v2 => 2, 80, 46);
$par->(fechou => 3, 40, undef);
$par->(abriu => 3, undef, 25);
$par->(priv => 4, 50, 10);
$par->(longe => 3, 10, 60);

my $url = "/api/school/$I{c}/matriculas/vizinhas";

subtest 'a 1 km: as públicas, com a que fechou e a que abriu' => sub {
  my $r = $t->get_ok($url)->status_is(200)->tx->res->json;
  ok ${ $r->{disponivel} }, 'disponível';
  is $r->{raio_m}, 1000, 'o raio padrão';
  is [ map { $_->{nome} } @{ $r->{escolas} } ], [ map {"Escola $_"} qw(fechou v1 abriu v2) ], 'da mais perto à mais longe, sem a privada';
  my %E = map { ($_->{nome} => $_) } @{ $r->{escolas} };
  is [ @{ $E{'Escola v2'} }{qw(rede situacao)} ], [ 'estadual', undef ], 'a rede de cada uma';
  is $E{'Escola fechou'}{situacao}, 'fechou', 'a que fechou';
  is $E{'Escola fechou'}{etapas}{pre_escola}, { de => 40, ate => undef, n => -40, variacao_motivo => 'fechou' }, 'fechou: perdeu todos';
  is $E{'Escola abriu'}{etapas}{pre_escola}, { de => undef, ate => 25, n => 25, variacao_motivo => 'abriu' }, 'abriu: sem +100%';
  is $E{'Escola v1'}{etapas}{pre_escola}{variacao}{pct}, 20, 'v1 +20%';
  ok !$E{'Escola v1'}{etapas}{creche}, 'sem a etapa nas duas edições: fora';
  my ($pre) = grep { $_->{etapa} eq 'pre_escola' } @{ $r->{etapas} };
  is { %$pre{qw(escolas ganharam n_ganharam perderam n_perderam)} },
     { escolas => 4, ganharam => 45, n_ganharam => 2, perderam => 74, n_perderam => 2 }, 'o resumo da pré';
  is $pre->{escola}{variacao}{pct}, -25.6, 'e a própria escola';
  ok !(grep { $_->{etapa} eq 'medio' } @{ $r->{etapas} }), 'etapa sem ninguém fica de fora';
  like $r->{aviso}, qr/não segue o aluno/, 'o aviso';
};

subtest 'o raio' => sub {
  my $r5 = $t->get_ok("$url?raio=500")->status_is(200)->tx->res->json;
  is [ map { $_->{nome} } @{ $r5->{escolas} } ], [ 'Escola fechou', 'Escola v1' ], '500 m';
  my $r2 = $t->get_ok("$url?raio=2000")->tx->res->json;
  my ($pre) = grep { $_->{etapa} eq 'pre_escola' } @{ $r2->{etapas} };
  is $pre->{ganharam}, 95, '2 km: a mais longe entra';
  $t->get_ok("$url?raio=750")->status_is(400, 'raio fora da lista');
};

subtest 'sem a localização da escola' => sub {
  my $r = $t->get_ok("/api/school/$I{solta}/matriculas/vizinhas")->status_is(200)->tx->res->json;
  is [ ${ $r->{disponivel} }, $r->{motivo} ], [ 0, 'sem_localizacao' ], 'sem_localizacao';
};

done_testing;
