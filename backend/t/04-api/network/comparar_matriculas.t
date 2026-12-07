# t/04-api/network/comparar_matriculas.t
# #790 (DT-03): a evolução das matrículas de todas as redes municipais da UF
# na comparação de redes, pela rede e pelo município da escola em cada edição
# (a escola que fechou conta enquanto existiu), com o resumo e a variação na
# tabela principal. UF "YM", municípios 99790xx e INEPs 607900xx: só este
# teste usa (a "ZZ" é de vários testes e mudava a contagem com -j4).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::Redes;
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");

my %M = (A => 9979001, B => 9979002, C => 9979003, D => 9979004);
my %I = (a1 => 60790001, a2 => 60790002, b1 => 60790003, b2 => 60790004, c1 => 60790005, d1 => 60790006);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ANY(?)', {}, [ map {"$_"} values %M ]);
};
$limpar->();
END { $limpar->() }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (?, ?, ?, ?, ?, ?, 'YM', 1)});
# a2 fechou: não está no Censo corrente
$ce->execute($censo, $I{$_->[0]}, "Escola $_->[0]", $_->[1], $M{ $_->[2] }, "Vila $_->[2]")
  for [a1 => 3, 'A'], [b1 => 3, 'B'], [b2 => 4, 'B'], [c1 => 3, 'C'], [d1 => 3, 'D'];
$dbh->do('INSERT INTO clean.populacao_municipal (codigo_ibge, nome_municipio, populacao_estimada) VALUES (?, ?, ?)', {}, "$M{A}", 'Vila A', 3000);

my ($e1, $e2, $e3) = @{ EduMaps::Model::MatriculasSerie->edicoes($dbh) };
my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, tp_dependencia, co_municipio) VALUES (?, ?, ?, ?, ?)');
$ins->execute($e1, $I{a1}, 1000, 3, $M{A}); $ins->execute($e2, $I{a1}, 950, 3, $M{A}); $ins->execute($e3, $I{a1}, 900, 3, $M{A});
$ins->execute($e1, $I{a2}, 200, 3, $M{A});                                   # fechou
$ins->execute($e1, $I{b1}, 500, 3, $M{B}); $ins->execute($e3, $I{b1}, 550, 3, $M{B});
$ins->execute($e1, $I{b2}, 300, 4, $M{B}); $ins->execute($e3, $I{b2}, 100, 4, $M{B});   # privada: fora
$ins->execute($e1, $I{c1}, 10, 3, $M{C});  $ins->execute($e3, $I{c1}, 20, 3, $M{C});    # base pequena
$ins->execute($e3, $I{d1}, 80, 3, $M{D});                                    # rede nova

subtest 'as redes da UF, com o resumo' => sub {
  my $m = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  ok ${ $m->{disponivel} }, 'disponível';
  is $m->{edicoes}[0], $e1, 'as edições';
  my %R = map { ($_->{codigo_ibge} => $_) } @{ $m->{redes} };
  is [ @{ $R{ $M{A} } }{qw(de ate)} ], [1200, 900], 'A: a escola que fechou conta na primeira edição';
  is $R{ $M{A} }{variacao}{pct}, -25, 'A −25%';
  is [ @{ $R{ $M{B} } }{qw(de ate)} ], [500, 550], 'B: só a municipal (a privada fica fora)';
  is [ @{ $R{ $M{C} }{variacao} }{qw(n pct)} ], [10, undef], 'C: base pequena, só a diferença';
  is [ $R{ $M{D} }{variacao}, $R{ $M{D} }{variacao_motivo} ], [undef, 'sem_edicao_anterior'], 'D: rede nova, sem variação';
  is $m->{resumo}, { redes => 4, com_variacao => 3, perderam => 1, ganharam => 2,
                     total => { de => $e1, ate => $e3, n => -240, pct => -14 } }, 'o resumo';
};

subtest 'o filtro de porte vale para o bloco' => sub {
  my $m = EduMaps::Model::Redes->comparar($dbh, uf => 'YM', porte => 'ate_5mil')->{matriculas};
  is [ map { $_->{codigo_ibge} } @{ $m->{redes} } ], [ "$M{A}" ], 'só a rede do porte';
  is $m->{resumo}{perderam}, 1, 'o resumo do porte';
};

subtest 'sem a rede carregada em todas as edições' => sub {
  no warnings 'redefine';
  local *EduMaps::Model::MatriculasSerie::_rede_carregada = sub { 0 };
  my $m = EduMaps::Model::MatriculasSerie->por_municipio($dbh, [ $M{A} ]);
  is [ ${ $m->{disponivel} }, $m->{motivo} ], [0, 'serie_sem_rede'], 'serie_sem_rede';
};

done_testing;
