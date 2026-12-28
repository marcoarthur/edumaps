# t/04-api/school/mercado.t
# #429 (AN-10 da P3): o mercado em volta da escola. Público; raio de 500 m,
# 1 km ou 2 km. A demanda: setores do Censo 2022 ponderados pela área dentro
# do raio; a oferta: escolas do raio por rede; os concorrentes: as privadas.
# Fixtures no Atlântico (lat -30, lon -20), longe de qualquer dado real.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use SinascTeste;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
SinascTeste::travar($dbh);   # o watchdog conta os nascidos: um de cada vez com o teste do stall

plan skip_all => 'clean.malha_setor_censitario ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('clean.malha_setor_censitario')");

my $CO_MUN = '6006131';
my %I = (centro => '60061301', perto => '60061302', conv => '60061303', longe => '60061304', semcoord => '60061305',
         irma => '60061306',   # #636: outra unidade da mesma mantenedora da "Privada Perto"
         fechada => '60061307',    # #781: uma privada que fechou no período
         estadual => '60061308', est_fechada => '60061309');   # #791: as públicas do raio
my $SETOR = 'TSTMERCADO01';

sub limpar {
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?)', {}, [values %I]);
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [values %I])   # #773
    if $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [values %I]);
  $dbh->do('DELETE FROM clean.censo2022_setor WHERE codigo_setor LIKE ?', {}, "$SETOR%");
  $dbh->do('DELETE FROM clean.malha_setor_censitario WHERE codigo_setor LIKE ?', {}, "$SETOR%");
  $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo LIKE 'DNXM%'})   # #807
    if $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, $CO_MUN);
}
limpar();
END { limpar() }

# #634: o município com a malha (o ponto livre precisa cair num município)
$dbh->do(q{INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf, geometry)
           VALUES (?, ?, ?, ST_Multi(ST_MakeEnvelope(-20.1, -30.1, -19.9, -29.9, 4674)))}, {}, $CO_MUN, 'Teste Mercado', 'XX');
# um setor de 0,04° × 0,04° centrado na escola (3,9 km × 4,4 km a 30° S,
# 17,1 km²): o raio de 1 km (3,14 km²) cobre ~18% dele
$dbh->do(q{INSERT INTO clean.malha_setor_censitario (codigo_setor, codigo_ibge, geometry)
           VALUES (?, ?, ST_SetSRID(ST_MakeEnvelope(-20.02, -30.02, -19.98, -29.98), 4674))}, {}, $SETOR, $CO_MUN);
$dbh->do(q{INSERT INTO clean.censo2022_setor (codigo_setor, codigo_ibge, pop_total, idade_0_4, idade_5_9, idade_10_14, idade_15_19,
           rend_media, rend_mediana, rend_resp_count) VALUES (?, ?, 10000, 1000, 1000, 1000, 1000, 3000, 2500, 3000)}, {}, $SETOR, $CO_MUN);
# #645: um segundo setor a leste (ponto em -19,94), a ~2,9 km da creche mais próxima (a Privada Longe)
$dbh->do(q{INSERT INTO clean.malha_setor_censitario (codigo_setor, codigo_ibge, geometry)
           VALUES (?, ?, ST_SetSRID(ST_MakeEnvelope(-19.95, -30.01, -19.93, -29.99), 4674))}, {}, "${SETOR}L", $CO_MUN);
$dbh->do(q{INSERT INTO clean.censo2022_setor (codigo_setor, codigo_ibge, pop_total, idade_0_4) VALUES (?, ?, 2000, 500)}, {}, "${SETOR}L", $CO_MUN);

my ($ano) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($ano_mat) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_matriculas');
my $e = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
  tp_situacao_funcionamento, in_poder_publico_parceria, tp_categoria_escola_privada, nu_cnpj_mantenedora, geometry)
  VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, CASE WHEN ?::float IS NULL THEN NULL ELSE ST_SetSRID(ST_MakePoint(?, ?), 4674) END)});
# centro (municipal); privada a ~550 m; conveniada a ~900 m; longe a ~3,3 km; privada sem coordenada
$e->execute($ano, @$_) for
  [$I{centro},   'Escola Centro',   3, $CO_MUN, 0, undef, undef,            -20,      -20,      -30],
  [$I{perto},    'Privada Perto',   4, $CO_MUN, 0, 1,     '60000000000113', -19.995, -19.995, -30.002],
  [$I{conv},     'Conveniada',      4, $CO_MUN, 1, 4,     '60000000000202', -20.007, -20.007, -30.005],
  [$I{longe},    'Privada Longe',   4, $CO_MUN, 0, 1,     undef,            -19.97,  -19.97,  -30.01],
  [$I{semcoord}, 'Privada Sem Mapa', 4, $CO_MUN, 0, 1,    undef,            undef,   undef,   undef],
  # a ~580 m da Perto e a ~1,08 km do centro (fora do raio de 1 km dele)
  [$I{irma},     'Irmã da Perto',   4, $CO_MUN, 0, 1,     '60000000000113', -19.989, -19.989, -30.002];
$dbh->do(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre, qt_mat_inf_pre, qt_mat_fund_ai)
           VALUES (?, ?, ?, ?, ?, ?)}, {}, $ano_mat, @$_)
  # a Perto: 30 matrículas em outras modalidades (o total menos as etapas)
  for [$I{centro}, 300, 0, 100, 200], [$I{perto}, 150, 60, 60, 0], [$I{conv}, 80, 80, 0, 0], [$I{longe}, 50, 50, 0, 0];

subtest 'a demanda, a oferta e os concorrentes no raio de 1 km' => sub {
  my $r = $t->get_ok("/api/school/$I{centro}/mercado?raio=1000")->status_is(200)->tx->res->json;
  is [ @{ $r->{escola} }{qw(cod_inep escola rede)} ], [$I{centro}, 'Escola Centro', 'municipal'], 'a escola';
  is [ $r->{raio_m}, $r->{raios} ], [1000, [500, 1000, 2000]], 'o raio e os disponíveis';
  my $d = $r->{demanda};
  is $d->{setores}, 1, 'um setor no raio';
  ok $d->{idade_0_4} > 170 && $d->{idade_0_4} < 200, "crianças de 0 a 4 ponderadas pela área (~18% de 1.000): $d->{idade_0_4}";
  is [ @$d{qw(renda_media renda_mediana setores_sem_idade)} ], [3000, 2500, 0], 'a renda do responsável';
  is [ map { [ @$_{qw(rede escolas creche pre_escola anos_iniciais total)} ] } @{ $r->{oferta} } ],
     [['municipal', 1, 0, 100, 200, 300], ['privada', 1, 60, 60, 0, 150], ['privada_conveniada', 1, 80, 0, 0, 80]],
     'a oferta por rede, com a conveniada à parte; a longe fica de fora';
  is [ map { [ $_->{escola}, !!$_->{conveniada}, $_->{categoria} ] } @{ $r->{concorrentes} } ],
     [['Privada Perto', !!0, 'Particular'], ['Conveniada', !!1, 'Filantrópica']], 'os concorrentes, do mais perto ao mais longe';
  ok $r->{concorrentes}[0]{distancia_m} > 400 && $r->{concorrentes}[0]{distancia_m} < 700, 'a distância em metros';
  is $r->{privadas_sem_coordenada}, 1, 'a privada sem coordenada contada à parte';
  # #637 (QM-01 da P3): as outras modalidades fecham o total; os índices (da
  # matview, que o teste não alimenta) vêm com as seis chaves ou vazios
  is [ map { $_->{outras} } @{ $r->{concorrentes} } ], [30, 0], 'as outras modalidades: o total menos as etapas';
  like $r->{indices_versao}, qr/^indices-v\d+$/, 'a versão citável dos índices';
  ok( (!defined $r->{concorrentes}[0]{indices} || keys %{ $r->{concorrentes}[0]{indices} } == 6), 'os seis índices, ou nenhum');
  is $r->{publicas}, [], 'nenhuma outra pública no raio (a do centro não entra no mapa)';
  is $r->{mesma_mantenedora}, [], 'a escola do centro (pública, sem CNPJ) não tem unidades irmãs';
};

subtest '#773: a evolução das matrículas dos concorrentes' => sub {
  plan skip_all => 'clean.censo_matriculas_serie ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)
                           ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET qt_mat_bas = EXCLUDED.qt_mat_bas');
  # a Perto: 100 → 120 → 150; a Conveniada: só a edição atual
  $ins->execute($ano_mat - 2, $I{perto}, 100);
  $ins->execute($ano_mat - 1, $I{perto}, 120);
  $ins->execute($ano_mat,     $I{perto}, 150);
  $ins->execute($ano_mat,     $I{conv},  80);
  my $r = $t->get_ok("/api/school/$I{centro}/mercado?raio=1000")->status_is(200)->tx->res->json;
  is $r->{edicoes_serie}, [ $ano_mat - 2, $ano_mat - 1, $ano_mat ], 'as três edições';
  my %C = map { ($_->{escola} => $_) } @{ $r->{concorrentes} };
  is [ map { $_->{total} } @{ $C{'Privada Perto'}{matriculas_serie} } ], [100, 120, 150], 'a série da Perto';
  is $C{'Privada Perto'}{variacao}, { de => $ano_mat - 2, ate => $ano_mat, n => 50, pct => 50 }, 'ganhou 50 alunos (+50%)';
  is $C{'Conveniada'}{variacao}, undef, 'sem a edição anterior: sem variação';
  is $C{'Conveniada'}{variacao_motivo}, 'sem_edicao_anterior', 'com o motivo (nunca +100%)';
  # base pequena: a diferença em alunos, sem o percentual
  $ins->execute($ano_mat - 2, $I{conv}, 10);
  $r = $t->get_ok("/api/school/$I{centro}/mercado?raio=1000")->tx->res->json;
  ($C{c}) = grep { $_->{escola} eq 'Conveniada' } @{ $r->{concorrentes} };
  is [ @{ $C{c}{variacao} }{qw(n pct)} ], [70, undef], 'de 10 para 80: +70 alunos, sem %';
  ok ${ $C{c}{variacao}{base_pequena} }, 'marcada como base pequena';
};

subtest '#781: o total do mercado privado do raio por edição' => sub {
  plan skip_all => 'clean.censo_matriculas_serie ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)
                           ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET qt_mat_bas = EXCLUDED.qt_mat_bas');
  # vista da Perto, raio de 2 km: concorrente a Conveniada (40 → — → 80);
  # mesma mantenedora a Irmã, que entrou depois (— → 45 → 50); e uma
  # privada que fechou (situação 3), com 25 alunos na edição inicial
  $ins->execute($ano_mat - 2, $I{conv}, 40);
  $ins->execute($ano_mat - 1, $I{irma}, 45);
  $ins->execute($ano_mat,     $I{irma}, 50);
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
             tp_situacao_funcionamento, geometry) VALUES (?, ?, 'Privada Fechada', 4, ?, 3, ST_SetSRID(ST_MakePoint(-19.99, -30.0), 4674))},
           {}, $ano, $I{fechada}, $CO_MUN);
  $ins->execute($ano_mat - 2, $I{fechada}, 25);
  my $r = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->status_is(200)->tx->res->json;
  my $ts = $r->{totais_serie};
  is [ map { $_->{total} } @{ $ts->{concorrentes}{serie} } ], [40, 0, 80], 'os concorrentes por edição';
  is $ts->{concorrentes}{variacao}, { de => $ano_mat - 2, ate => $ano_mat, n => 40, pct => 100 }, 'os concorrentes: +40 (+100%)';
  is [ map { $_->{total} } @{ $ts->{mercado}{serie} } ], [40, 45, 130], 'o mercado inteiro, com a mesma mantenedora';
  is [ map { $_->{escolas} } @{ $ts->{mercado}{serie} } ], [1, 1, 2], 'as escolas com matrícula em cada edição';
  is $ts->{mercado}{variacao}{pct}, 225, 'o mercado: +225%';
  is $ts->{entraram}, 1, 'a Irmã entrou no período';
  is $ts->{fecharam}, { escolas => 1, matriculas => 25, etapas => { creche => 0, pre_escola => 0, anos_iniciais => 0, anos_finais => 0, medio => 0 }, escolas_etapas => { creche => 0, pre_escola => 0, anos_iniciais => 0, anos_finais => 0, medio => 0 } }, 'a fechada, à parte, com os alunos da edição inicial';
  ok !(grep { $_->{escola} eq 'Privada Fechada' } @{ $r->{concorrentes} }), 'a fechada não é concorrente';
  # base pequena no total: sem percentual
  $ins->execute($ano_mat - 2, $I{conv}, 10);
  $r = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->tx->res->json;
  is [ @{ $r->{totais_serie}{concorrentes}{variacao} }{qw(n pct)} ], [70, undef], 'base pequena: só em alunos';
};

subtest '#791: as públicas do raio por edição, por rede, com as fechadas à parte' => sub {
  plan skip_all => 'clean.censo_matriculas_serie ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)
                           ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET qt_mat_bas = EXCLUDED.qt_mat_bas');
  my $pe = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
             tp_situacao_funcionamento, geometry) VALUES (?, ?, ?, 2, ?, ?, ST_SetSRID(ST_MakePoint(?, ?), 4674))});
  # uma estadual a ~200 m da Perto e uma estadual que parou (situação 2)
  $pe->execute($ano, $I{estadual}, 'Estadual Perto', $CO_MUN, 1, -19.993, -30.001);
  $pe->execute($ano, $I{est_fechada}, 'Estadual Parada', $CO_MUN, 2, -19.994, -30.0);
  # o centro (municipal) 300 → 270; a estadual 200 → 150; a parada tinha 40
  $ins->execute($ano_mat - 2, $I{centro}, 300); $ins->execute($ano_mat, $I{centro}, 270);
  $ins->execute($ano_mat - 2, $I{estadual}, 200); $ins->execute($ano_mat, $I{estadual}, 150);
  $ins->execute($ano_mat - 2, $I{est_fechada}, 40);
  my $p = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->status_is(200)->tx->res->json->{totais_serie}{publicas};
  is [ map { $_->{total} } @{ $p->{serie} } ], [500, 0, 420], 'as públicas por edição (a parada fora)';
  is $p->{variacao}{pct}, -16, 'as públicas −16%';
  is [ map { [ $_->{rede}, $_->{variacao}{pct} ] } @{ $p->{redes} } ], [ [municipal => -10], [estadual => -25] ], 'uma linha por rede';
  is $p->{fecharam}, { escolas => 1, matriculas => 40, etapas => { creche => 0, pre_escola => 0, anos_iniciais => 0, anos_finais => 0, medio => 0 }, escolas_etapas => { creche => 0, pre_escola => 0, anos_iniciais => 0, anos_finais => 0, medio => 0 } }, 'a parada, à parte, com os alunos da edição inicial';
  my $c = $t->get_ok("/api/school/$I{centro}/mercado?raio=2000")->tx->res->json->{totais_serie}{publicas};
  is [ map { $_->{rede} } @{ $c->{redes} } ], ['estadual'], 'a escola do centro fica fora das públicas';
  $ins->execute($ano_mat - 2, $I{estadual}, 20);
  $c = $t->get_ok("/api/school/$I{centro}/mercado?raio=2000")->tx->res->json->{totais_serie}{publicas};
  is [ @{ $c->{variacao} }{qw(n pct)} ], [130, undef], 'base pequena: só em alunos';
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ @I{qw(centro estadual est_fechada)} ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ @I{qw(estadual est_fechada)} ]);
};

subtest '#800: a série do raio por etapa' => sub {
  plan skip_all => 'clean.censo_matriculas_serie ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [values %I]);
  my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre,
                           qt_mat_inf_pre, qt_mat_fund_ai, qt_mat_fund_af, qt_mat_med) VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
  my $pe = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
             tp_situacao_funcionamento, geometry) VALUES (?, ?, ?, 2, ?, 1, ST_SetSRID(ST_MakePoint(-19.993, -30.001), 4674))});
  $pe->execute($ano, $I{estadual}, 'Estadual Perto', $CO_MUN);
  # vista da Perto, raio de 2 km. A Conveniada cresce no total (100 → 130)
  # e no médio (0 → 50), perde creche (60 → 30) e tem a pré pequena (20 → 30)
  $ins->execute($ano_mat - 2, $I{conv}, 100, 60, 20, 20, 0, 0);
  $ins->execute($ano_mat,     $I{conv}, 130, 30, 30, 20, 0, 50);
  # a estadual: anos iniciais 100 → 80; a fechada tinha 25 na creche
  $ins->execute($ano_mat - 2, $I{estadual}, 100, 0, 0, 100, 0, 0);
  $ins->execute($ano_mat,     $I{estadual}, 80, 0, 0, 80, 0, 0);
  $ins->execute($ano_mat - 2, $I{fechada}, 25, 25, 0, 0, 0, 0);
  my $r = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->status_is(200)->tx->res->json;
  my $ts = $r->{totais_serie};
  my $mk = $ts->{mercado};
  is [ map { [ @$_{qw(total creche pre_escola medio)} ] } @{ $mk->{serie} }[0, -1] ], [ [100, 60, 20, 0], [130, 30, 30, 50] ],
     'o mercado: o total e as etapas por edição';
  is $mk->{variacao}{pct}, 30, 'o total: +30%';
  is $mk->{variacao_etapas}{creche}, { de => $ano_mat - 2, ate => $ano_mat, n => -30, pct => -50 }, 'a creche: −50%';
  is [ @{ $mk->{variacao_etapas}{pre_escola} }{qw(n pct base_pequena)} ], [10, undef, T()], 'a pré pequena: só em alunos';
  is $mk->{variacao_etapas}{medio}, undef, 'o médio sem matrícula na edição inicial: sem variação';
  is $mk->{variacao_etapas}{anos_finais}, undef, 'etapa sem matrícula: sem variação';
  my ($c) = grep { $_->{cod_inep} eq $I{conv} } @{ $r->{concorrentes} };
  is $c->{variacao_etapas}{creche}{pct}, -50, 'a escola: a variação por etapa';
  is [ map { $_->{medio} } @{ $c->{matriculas_serie} } ], [0, undef, 50], 'a escola: a etapa em cada edição (sem a edição: nula)';
  is $ts->{publicas}{variacao_etapas}{anos_iniciais}{pct}, -20, 'as públicas: os anos iniciais −20%';
  my ($est) = grep { $_->{rede} eq 'estadual' } @{ $ts->{publicas}{redes} };
  is $est->{variacao_etapas}{anos_iniciais}{pct}, -20, 'a rede estadual: a mesma etapa';
  is $ts->{fecharam}{etapas}{creche}, 25, 'a fechada: a creche da edição inicial';
  is [ @{ $ts->{fecharam}{escolas_etapas} }{qw(creche medio)} ], [1, 0], 'a fechada conta só na etapa que tinha';
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [values %I]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $I{estadual});
};

subtest '#636: as unidades da mesma mantenedora fora dos concorrentes' => sub {
  my $r = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->status_is(200)->tx->res->json;
  is [ map { $_->{escola} } @{ $r->{mesma_mantenedora} } ], ['Irmã da Perto'], 'a irmã, pelo CNPJ da mantenedora, à parte';
  is [ map { $_->{escola} } @{ $r->{concorrentes} } ], ['Conveniada'], 'os concorrentes, sem a irmã (a longe está a 2,4 km)';
  ok !(grep { exists $_->{cnpj_mantenedora} } @{ $r->{concorrentes} }, @{ $r->{mesma_mantenedora} }), 'o CNPJ não sai na resposta';
};

subtest '#909: o CNPJ fictício ou inválido não liga unidades' => sub {
  my $set = $dbh->prepare('UPDATE clean.censo_escolas SET nu_cnpj_mantenedora = ? WHERE co_entidade = ? AND nu_ano_censo = ?');
  my $leitura = sub { my $r = $t->get_ok("/api/school/$I{perto}/mercado?raio=2000")->status_is(200)->tx->res->json;
                      [ [ map { $_->{escola} } @{ $r->{mesma_mantenedora} } ], [ sort map { $_->{escola} } @{ $r->{concorrentes} } ] ] };
  $set->execute('99999999999999', $_, $ano) for $I{perto}, $I{irma};
  is $leitura->(), [ [], ['Conveniada', 'Irmã da Perto'] ], 'o 99999999999999 do Censo: a outra escola é concorrente';
  $set->execute('60000000000101', $_, $ano) for $I{perto}, $I{irma};
  is $leitura->(), [ [], ['Conveniada', 'Irmã da Perto'] ], 'o dígito verificador errado: não liga';
  $set->execute('60000000000113', $_, $ano) for $I{perto}, $I{irma};
  is $leitura->(), [ ['Irmã da Perto'], ['Conveniada'] ], 'o CNPJ válido volta a ligar';
  ok  EduMaps::Model::Mercado->cnpj_valido('03779133000104'), 'um CNPJ real';
  ok !EduMaps::Model::Mercado->cnpj_valido($_), "inválido: $_" for '00000000000000', '6000000000011', '6000000000011X', undef;
};

subtest '#634: o mercado em volta de um ponto do mapa' => sub {
  my $r = $t->get_ok('/api/mercado?lat=-30&lon=-20&raio=1000')->status_is(200)->tx->res->json;
  is [ @{ $r->{municipio} }{qw(codigo_ibge nome uf)} ], [$CO_MUN, 'Teste Mercado', 'XX'], 'o município do ponto';
  is [ @{ $r->{ponto} }{qw(latitude longitude)} ], [-30, -20], 'o ponto';
  ok !exists $r->{escola}, 'sem escola de referência';
  is [ $r->{demanda}{setores}, $r->{indices_escola}, $r->{mesma_mantenedora} ], [1, undef, []], 'a demanda; sem índices de referência nem irmãs';
  is [ map { $_->{escola} } @{ $r->{concorrentes} } ], ['Privada Perto', 'Conveniada'], 'os concorrentes do ponto';
  is [ map { $_->{escola} } @{ $r->{publicas} } ], ['Escola Centro'], 'a pública do ponto entra no mapa (não há escola excluída)';
  is $r->{privadas_sem_coordenada}, 1, 'as privadas sem coordenada do município do ponto';
  $t->get_ok('/api/mercado?lat=-30&lon=-40')->status_is(404);
  $t->get_ok('/api/mercado?lat=abc&lon=-20')->status_is(400);
  $t->get_ok('/api/mercado?lat=-30&lon=-20&raio=300')->status_is(400);
  $t->get_ok('/api/mercado?lon=-20')->status_is(400);
};

# #1088 (MV-02): a escola sem coordenada no Censo e o ponto que o mantenedor
# marca para ela. Com a mesma mantenedora da Perto, só neste subteste.
subtest '#1088: o ponto marcado para a escola sem coordenada' => sub {
  my $s = $t->get_ok("/api/school/$I{semcoord}/mercado")->status_is(200)->tx->res->json;
  is [ $s->{erro}, $s->{escola}{co_municipio} ], ['sem_coordenada', $CO_MUN], 'sem coordenada: o município da escola, para o atalho';
  my $set = $dbh->prepare('UPDATE clean.censo_escolas SET nu_cnpj_mantenedora = ? WHERE co_entidade = ? AND nu_ano_censo = ?');
  $set->execute('60000000000113', $I{semcoord}, $ano);
  my $r = $t->get_ok("/api/mercado?lat=-30&lon=-20&raio=1000&inep=$I{semcoord}")->status_is(200)->tx->res->json;
  is [ @{ $r->{escola} }{qw(cod_inep escola rede co_municipio)} ], [$I{semcoord}, 'Privada Sem Mapa', 'privada', $CO_MUN], 'a escola do ponto marcado';
  ok !$r->{escola}{tem_coordenada} && $r->{escola}{mesmo_municipio}, 'sem coordenada no Censo; o ponto no município dela';
  is [ map { $_->{escola} } @{ $r->{mesma_mantenedora} } ], ['Privada Perto'], 'a Perto é da mesma mantenedora: à parte';
  is [ map { $_->{escola} } @{ $r->{concorrentes} } ], ['Conveniada'], 'os concorrentes sem a irmã';
  is $r->{privadas_sem_coordenada}, 0, 'a própria escola não conta entre as privadas sem coordenada';
  ok !exists $r->{escola}{cnpj_mantenedora}, 'o CNPJ não sai na resposta';
  $set->execute(undef, $I{semcoord}, $ano);

  $r = $t->get_ok('/api/mercado?lat=-30&lon=-20&raio=1000&inep=60061399')->status_is(200)->tx->res->json;
  ok !exists $r->{escola}, 'INEP que não está no Censo: o ponto sem escola';
  $t->get_ok('/api/mercado?lat=-30&lon=-20&inep=123')->status_is(400);
};

subtest '#807: a geração da pré-escola da cidade (a escola e o ponto)' => sub {
  plan skip_all => 'clean.sinasc_nascidos ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 1;   # os arquivos DNXM* bastam como "todas as UFs"
  my $ins = $dbh->prepare(q{INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos, preliminar) VALUES (?, ?, ?, ?, 10, ?)});
  for my $ano (2017 .. 2025) { $ins->execute("DNXM$ano.dbc", $CO_MUN, $ano, $_, ($ano == 2025 ? 1 : 0)) for 1 .. 12 }
  my $eds = EduMaps::Model::MatriculasSerie->edicoes($dbh);
  for my $url ("/api/school/$I{centro}/mercado?raio=1000", '/api/mercado?lat=-30&lon=-20&raio=1000') {
    my $g = $t->get_ok($url)->status_is(200)->tx->res->json->{geracao};
    is $g->{municipio}, { codigo_ibge => 0 + $CO_MUN, nome => 'Teste Mercado' }, "o município da cidade ($url)";
    is $g->{etapa}, 'pre_escola', 'a pré-escola';
    ok @{ $g->{proximas} }, 'as edições seguintes já nascidas';
    is $g->{proximas}[0]{total}, 240, 'a coorte de 24 meses';
    is $g->{proximas}[0]{ano}, $eds->[-1] + 1, 'a primeira depois da última edição' if @$eds;
    like $g->{aviso}, qr/não é o morador/, 'o aviso';
  }
};

subtest '#634: a camada guia dos setores' => sub {
  my $r = $t->get_ok('/api/mercado/setores?bbox=-20.05,-30.05,-19.95,-29.95&camada=idade_0_4')->status_is(200)->tx->res->json;
  my ($s) = grep { $_->{setor} eq $SETOR } @{ $r->{setores} };
  ok $s && $s->{valor} > 55 && $s->{valor} < 62, "crianças de 0 a 4 por km² (1.000 em ~17,1 km²): $s->{valor}";
  is [ $r->{unidade}, $s->{geometria}{type} ], ['por_km2', 'Polygon'], 'a unidade e a geometria';
  my $g = $t->get_ok('/api/mercado/setores?bbox=-20.05,-30.05,-19.95,-29.95&camada=renda')->status_is(200)->tx->res->json;
  my ($sr) = grep { $_->{setor} eq $SETOR } @{ $g->{setores} };
  is [ $g->{unidade}, $sr->{valor} ], ['reais', 3000], 'a renda do responsável';
  $t->get_ok('/api/mercado/setores?bbox=-20.05,-30.05,-19.95,-29.95&camada=xx')->status_is(400);
  $t->get_ok('/api/mercado/setores?bbox=1,2,3')->status_is(400);
  local $EduMaps::Model::Mercado::MAX_SETORES = 0;
  $t->get_ok('/api/mercado/setores?bbox=-20.05,-30.05,-19.95,-29.95&camada=idade_0_4')->status_is(400)
    ->json_like('/error', qr/aproxime/);
};

subtest '#641: a oferta da etapa no mapa guia' => sub {
  my $bb = 'bbox=-20.05,-30.05,-19.95,-29.95';
  my $r = $t->get_ok("/api/mercado/escolas?$bb&camada=idade_0_4")->status_is(200)->tx->res->json;
  my %m = map { ($_->{escola} => [ $_->{matriculas}, $_->{rede}, !!$_->{conveniada} ]) } @{ $r->{escolas} };
  is $m{'Privada Perto'}, [120, 'privada', !!0], 'creche + pré-escola da privada';
  is $m{'Escola Centro'}, [100, 'publica', !!0], 'só a pré-escola da pública';
  is $m{'Conveniada'}, [80, 'privada', !!1], 'a conveniada';
  my $f = $t->get_ok("/api/mercado/escolas?$bb&camada=idade_5_9")->status_is(200)->tx->res->json;
  is [ map { $_->{escola} } @{ $f->{escolas} } ], ['Escola Centro'], 'nos anos iniciais, só quem oferece a etapa';
  my $g = $t->get_ok("/api/mercado/escolas?$bb&camada=renda")->status_is(200)->tx->res->json;
  ok !(grep { $_->{rede} ne 'privada' } @{ $g->{escolas} }), 'na camada da renda, só as privadas';
  $t->get_ok("/api/mercado/escolas?$bb&camada=xx")->status_is(400);
  local $EduMaps::Model::Mercado::MAX_ESCOLAS = 0;
  $t->get_ok("/api/mercado/escolas?$bb&camada=idade_0_4")->status_is(400)->json_like('/error', qr/aproxime/);
};

subtest '#645: as crianças longe de uma escola com a etapa' => sub {
  # #1087 (MV-01): a Privada Sem Mapa com creche: fora da conta, e contada
  $dbh->do(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre) VALUES (?, ?, 20, 20)}, {}, $ano_mat, $I{semcoord});
  my $r = $t->get_ok("/api/mercado/longe/$CO_MUN?camada=idade_0_4")->status_is(200)->tx->res->json;
  is [ @$r{qw(municipio etapa total longe_1km longe_2km pct_1km setores)} ], ['Teste Mercado', 'creche', 1500, 500, 500, 33.3, 2],
     'o setor perto da creche (Perto, a ~550 m) fica fora; o de leste, a ~2,9 km, conta nos dois raios';
  is $r->{setores_longe}, ["${SETOR}L"], 'o setor longe, para o contorno no mapa';
  ok $r->{escolas_etapa} >= 3, 'as escolas com creche do município';
  ok defined $r->{escolas_entorno}, 'e as do entorno, à parte';
  is [ $r->{escolas_sem_coordenada}, !!$r->{teto} ], [1, !!1], '#1087: a creche sem coordenada fica fora da conta, e o número vira teto';
  my $f = $t->get_ok("/api/mercado/longe/$CO_MUN?camada=idade_5_9")->status_is(200)->tx->res->json;
  is [ @$f{qw(etapa total longe_1km)} ], ['anos iniciais', 1000, 0], 'anos iniciais: a Escola Centro atende o setor do centro';
  is [ $f->{escolas_sem_coordenada}, !!$f->{teto} ], [0, !!0], '#1087: sem escola dos anos iniciais sem coordenada, não é teto';
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $I{semcoord});
  $t->get_ok("/api/mercado/longe/$CO_MUN?camada=renda")->status_is(400);
  $t->get_ok('/api/mercado/longe/6006139?camada=idade_0_4')->status_is(404);
};

subtest '#634: a caixa do município' => sub {
  my $r = $t->get_ok("/api/mercado/municipio/$CO_MUN")->status_is(200)->tx->res->json;
  is [ $r->{nome}, $r->{uf}, $r->{bbox} ], ['Teste Mercado', 'XX', [-20.1, -30.1, -19.9, -29.9]], 'o nome e a caixa';
  $t->get_ok('/api/mercado/municipio/6006139')->status_is(404);
};

subtest 'outros raios e erros' => sub {
  my $r = $t->get_ok("/api/school/$I{centro}/mercado?raio=500")->status_is(200)->tx->res->json;
  is [ map { $_->{escola} } @{ $r->{concorrentes} } ], [], 'no raio de 500 m, nenhuma privada';
  my $g = $t->get_ok("/api/school/$I{centro}/mercado")->status_is(200)->tx->res->json;
  is $g->{raio_m}, 1000, 'o padrão é 1 km';
  $t->get_ok("/api/school/$I{centro}/mercado?raio=300")->status_is(400);
  $t->get_ok('/api/school/99999999/mercado')->status_is(404);
  my $s = $t->get_ok("/api/school/$I{semcoord}/mercado")->status_is(200)->tx->res->json;
  is [ $s->{erro}, $s->{escola}{escola} ], ['sem_coordenada', 'Privada Sem Mapa'], 'escola sem coordenada: diz por quê';
};

done_testing;
