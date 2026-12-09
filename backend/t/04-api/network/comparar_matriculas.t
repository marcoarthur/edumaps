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
  $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo LIKE 'DNYM%'})   # #808
    if $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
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
  is { %{ $m->{resumo} }{qw(redes com_variacao perderam ganharam total)} }, { redes => 4, com_variacao => 3, perderam => 1, ganharam => 2,
                     total => { de => $e1, ate => $e3, n => -240, pct => -14 } }, 'o resumo';
};

subtest '#799: as etapas de cada rede e o resumo da UF por etapa' => sub {
  my $up = $dbh->prepare('UPDATE clean.censo_matriculas_serie SET qt_mat_inf_cre = ?, qt_mat_inf_pre = ?, qt_mat_med = ?
                          WHERE nu_ano_censo = ? AND co_entidade = ?');
  # A: creche 100 → 120, pré 200 → 150, sem médio; B: abriu a creche (0 → 50), pré pequena (20 → 25)
  $up->execute(100, 200, 0, $e1, $I{a1}); $up->execute(120, 150, 0, $e3, $I{a1});
  $up->execute(0, 20, 0, $e1, $I{b1});    $up->execute(50, 25, 0, $e3, $I{b1});
  my $m = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  is [ map { $_->{etapa} } @{ $m->{etapas} } ], [qw(creche pre_escola anos_iniciais anos_finais medio)], 'as etapas do bloco';
  my %R = map { ($_->{codigo_ibge} => $_->{etapas}) } @{ $m->{redes} };
  is $R{ $M{A} }{creche}, { de => 100, ate => 120, variacao => { de => $e1, ate => $e3, n => 20, pct => 20 } }, 'A: a creche +20%';
  is $R{ $M{A} }{pre_escola}{variacao}{pct}, -25, 'A: a pré −25%';
  is $R{ $M{A} }{medio}{variacao_motivo}, 'sem_etapa', 'A: sem o médio';
  is $R{ $M{B} }{creche}{variacao_motivo}, 'abriu_etapa', 'B: abriu a creche, sem +100%';
  is [ @{ $R{ $M{B} }{pre_escola}{variacao} }{qw(n pct)} ], [5, undef], 'B: a pré pequena, só a diferença';
  is $R{ $M{C} }{creche}{variacao_motivo}, 'sem_etapa', 'C: sem a etapa carregada';
  is $R{ $M{D} }{creche}{variacao_motivo}, 'sem_edicao_anterior', 'D: rede nova';
  my $et = $m->{resumo}{etapas};
  is $et->{creche}, { com_variacao => 1, perderam => 0, ganharam => 1, total => { de => $e1, ate => $e3, n => 70, pct => 70 } },
     'o resumo da creche (a soma conta a que abriu)';
  is [ @{ $et->{pre_escola} }{qw(com_variacao perderam ganharam)}, $et->{pre_escola}{total}{pct} ], [2, 1, 1, -20.5], 'o resumo da pré';
  is $et->{medio}{total}, undef, 'nenhuma rede com médio: sem variação';
};

subtest '#808: a geração ao lado da rede, na creche e na pré' => sub {
  plan skip_all => 'clean.sinasc_nascidos ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 1;   # os arquivos DNYM* bastam como "todas as UFs"
  # A: 10 nascidos por mês em todos os anos da coorte (a geração estável); B: nenhum
  my $ins = $dbh->prepare(q{INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos) VALUES (?, ?, ?, ?, 10)});
  for my $ano ($e1 - 6 .. $e3) { $ins->execute("DNYM$ano.dbc", $M{A}, $ano, $_) for 1 .. 12 }
  my $m = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  my %R = map { ($_->{codigo_ibge} => $_->{etapas}) } @{ $m->{redes} };
  is $R{ $M{A} }{pre_escola}{geracao}, { de => 240, ate => 240, variacao => { de => $e1, ate => $e3, n => 0, pct => 0 } }, 'A: a geração da pré estável';
  is $R{ $M{A} }{pre_escola}{alem_geracao_pp}, -25, 'A: −25% na rede, 0% na geração: −25 pontos';
  is $R{ $M{A} }{creche}{alem_geracao_pp}, 20, 'A: a creche +20 pontos além da geração';
  ok !exists $R{ $M{A} }{anos_iniciais}{geracao}, 'só creche e pré';
  ok !exists $R{ $M{B} }{pre_escola}{alem_geracao_pp}, 'B: sem nascidos, sem a diferença';
  my $pre = $m->{resumo}{etapas}{pre_escola};
  is $pre->{geracao}{pct}, 0, 'a geração somada da UF';
  is $pre->{alem_geracao}, { redes => 1, perdem => 1, pp => 5, min_alunos => 1000 }, 'uma rede de mil alunos, que perde além da geração';
  is $m->{nascidos}{alem_pp}, 5, 'o limite vai na resposta';
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 2;
  my $m2 = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  my ($a2) = grep { $_->{codigo_ibge} == $M{A} } @{ $m2->{redes} };
  is [ $a2->{etapas}{pre_escola}{geracao}{de}, $a2->{etapas}{pre_escola}{alem_geracao_pp} ], [undef, undef], 'coorte sem todas as UFs: sem geração';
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
