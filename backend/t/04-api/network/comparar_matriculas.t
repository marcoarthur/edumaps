# t/04-api/network/comparar_matriculas.t
# #790 (DT-03): a evolução das matrículas de todas as redes municipais da UF
# na comparação de redes, pela rede e pelo município da escola em cada edição
# (a escola que fechou conta enquanto existiu), com o resumo e a variação na
# tabela principal. UF "YM", municípios 99790xx e INEPs 607900xx: só este
# teste usa (a "ZZ" é de vários testes e mudava a contagem com -j4).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use SinascTeste;
use utf8;
use EduMaps::Model::Redes;
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
SinascTeste::travar($dbh);   # o watchdog conta os nascidos: um de cada vez com o teste do stall
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");

my %M = (A => 9979001, B => 9979002, C => 9979003, D => 9979004);
my %I = (a1 => 60790001, a2 => 60790002, b1 => 60790003, b2 => 60790004, c1 => 60790005, d1 => 60790006);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ANY(?)', {}, [ map {"$_"} values %M ]);
  if ($dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')")) {   # #808/#819
    $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo ~ '^YM[0-9]{2}[0-9]{4}[.]dbc$'});
    $dbh->do('REFRESH MATERIALIZED VIEW analytics.mv_criancas_idade') if $dbh->selectrow_array("SELECT to_regclass('analytics.mv_criancas_idade')");
  }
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

subtest '#808 e #819: a geração (pela MV) ao lado da rede, e a geração até a última edição já nascida' => sub {
  plan skip_all => 'analytics.mv_criancas_idade ausente' unless $dbh->selectrow_array("SELECT to_regclass('analytics.mv_criancas_idade')");
  # A MV só dá a coorte completa com 27 arquivos (UFs) por ano de nascimento:
  # 27 arquivos YM01..YM27 por ano (só este teste usa), os nascidos de A no
  # YM01 e uma linha zerada nos outros. A: 10 por mês até e3-2; 6 por mês
  # depois (a geração futura cai). B: nenhum.
  my $ins = $dbh->prepare(q{INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos) VALUES (?, ?, ?, ?, ?)});
  for my $ano ($e1 - 6 .. $e3) {
    $ins->execute("YM01$ano.dbc", $M{A}, $ano, $_, ($ano >= $e3 - 1 ? 6 : 10)) for 1 .. 12;
    $ins->execute(sprintf('YM%02d%d.dbc', $_, $ano), $M{A}, $ano, 1, 0) for 2 .. 27;
  }
  $dbh->do('REFRESH MATERIALIZED VIEW analytics.mv_criancas_idade');
  my $m = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  my %R = map { ($_->{codigo_ibge} => $_->{etapas}) } @{ $m->{redes} };
  my $g = $R{ $M{A} }{pre_escola}{geracao};
  is [ @$g{qw(de ate)}, $g->{variacao}{pct} ], [240, 240, 0], 'A: a geração da pré estável de e1 a e3';
  is $R{ $M{A} }{pre_escola}{alem_geracao_pp}, -25, 'A: −25% na rede, 0% na geração: −25 pontos';
  # a creche de e3 pega os anos de 6 por mês: 420 contra 480 (−12,5%); a rede +20%
  is $R{ $M{A} }{creche}{alem_geracao_pp}, 32.5, 'A: a creche +32,5 pontos além da geração';
  ok !exists $R{ $M{A} }{anos_iniciais}{geracao}, 'só creche e pré';
  ok !exists $R{ $M{B} }{pre_escola}{alem_geracao_pp}, 'B: sem nascidos, sem a diferença';
  # #819: a pré de e3+4 (abril de e3-2 a março de e3): 9×10 + 12×6 + 3×6 = 180
  is $g->{futura}, { de => 240, ate => 180, ano => $e3 + 4, variacao => { de => $e3, ate => $e3 + 4, n => -60, pct => -25 } },
     'A: a geração futura da pré, até a última edição já nascida';
  is $R{ $M{A} }{creche}{geracao}{futura_motivo}, 'nascendo', 'a creche: ainda nascendo';
  my $pre = $m->{resumo}{etapas}{pre_escola};
  is $pre->{geracao}{pct}, 0, 'a geração somada da UF';
  is $pre->{alem_geracao}, { redes => 1, perdem => 1, pp => 5, min_alunos => 1000 }, 'uma rede de mil alunos, que perde além da geração';
  is $pre->{geracao_futura}{pct}, -25, 'a geração futura somada da UF';
  is $pre->{perde_futura}, { redes => 1, perdem => 1, pct => 15, min_alunos => 1000, ano => $e3 + 4 }, 'a rede de mil alunos perde 15% ou mais';
  ok !$m->{resumo}{etapas}{creche}{perde_futura}, 'a creche sem a contagem futura';
  is $m->{nascidos}{alem_pp}, 5, 'o limite vai na resposta';
  # sem um dos 27 arquivos num ano da coorte de e1: a coorte fica incompleta
  $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo = ?}, undef, sprintf('YM05%d.dbc', $e1 - 5));
  $dbh->do('REFRESH MATERIALIZED VIEW analytics.mv_criancas_idade');
  my $m2 = EduMaps::Model::Redes->comparar($dbh, uf => 'YM')->{matriculas};
  my ($a2) = grep { $_->{codigo_ibge} == $M{A} } @{ $m2->{redes} };
  is [ $a2->{etapas}{pre_escola}{geracao}{de}, $a2->{etapas}{pre_escola}{alem_geracao_pp} ], [undef, undef], 'coorte sem todas as UFs: sem a geração de e1';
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
