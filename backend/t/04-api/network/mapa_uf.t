# t/04-api/network/mapa_uf.t
# #825 (GE-01): o mapa da UF pela API: a malha dos municípios (GeoJSON) e o
# mapa de cada indicador (os municípios com o valor e a classe, a legenda com
# o n, a concentração), contra os municípios de SP do banco de fixtures. Só
# lê: não grava nada.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'analytics.mv_malha_uf ausente' unless $dbh->selectrow_array("SELECT to_regclass('analytics.mv_malha_uf')");
my ($n_sp) = $dbh->selectrow_array("SELECT count(*) FROM analytics.mv_malha_uf WHERE sigla_uf = 'SP'");
plan skip_all => 'sem municípios de SP na malha' unless $n_sp;

subtest 'validação' => sub {
  $t->get_ok('/api/redes/mapa-uf?uf=XX')->status_is(400)->json_is('/erro', 'uf_invalida');
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=nada')->status_is(400)->json_is('/erro', 'indicador_invalido')
    ->json_has('/indicadores/0/id');
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=ideb&etapa=creche')->status_is(400)->json_is('/erro', 'etapa_invalida');
  $t->get_ok('/api/redes/mapa-uf/malha?uf=XX')->status_is(400);
};

subtest 'a malha da UF' => sub {
  $t->get_ok('/api/redes/mapa-uf/malha?uf=sp')->status_is(200)
    ->header_like('Cache-Control', qr/max-age=86400/)
    ->json_is('/type', 'FeatureCollection');
  my $g = $t->tx->res->json;
  is scalar @{ $g->{features} }, $n_sp, 'um feature por município';
  my ($f) = grep { $_->{id} eq '3550308' } @{ $g->{features} };
  ok $f, 'São Paulo está';
  is $f->{properties}{municipio}, 'São Paulo', 'com o nome';
  is $f->{properties}{regiao}, 'São Paulo', 'e a região intermediária';
  like $f->{geometry}{type}, qr/Polygon/, 'geometria de polígono';
};

subtest 'o mapa de cada indicador' => sub {
  for my $p (['geracao_futura', undef, 'divergente'], ['matriculas', 'total', 'divergente'], ['alem_geracao', 'creche', 'divergente'],
             ['ideb', 'anos_finais', 'quintis'], ['ideb_inse', 'anos_iniciais', 'divergente'], ['pdde_retido', undef, 'pdde'],
             ['magisterio_efetivo', undef, 'pne']) {
    my ($ind, $etapa, $escala) = @$p;
    my $url = "/api/redes/mapa-uf?uf=SP&indicador=$ind" . ($etapa ? "&etapa=$etapa" : '');
    $t->get_ok($url)->status_is(200)->json_is('/indicador', $ind)->json_is('/escala', $escala)
      ->json_is('/versao', 'mapa-uf-v5')->json_is('/rede', 'municipal')->json_has('/fonte')->json_has('/indicadores/5')
      ->json_is('/redes/1/id', 'estadual');
    my $r = $t->tx->res->json;
    is $r->{n_municipios}, $n_sp, "$ind: todos os municípios da UF";
    is scalar @{ $r->{classes} }, 5, "$ind: 5 classes na legenda";
    my $soma = $r->{sem_dado}; $soma += $_->{n} for @{ $r->{classes} };
    is $soma, $n_sp, "$ind: as classes e o sem dado somam os municípios";
    my %classes = map { ($_->{classe} // 'sem') => 1 } @{ $r->{municipios} };
    ok !(grep { $_ ne 'sem' && ($_ < 1 || $_ > 5) } keys %classes), "$ind: classes de 1 a 5";
    is $r->{etapa}, ($ind eq 'geracao_futura' ? 'pre_escola' : $etapa), "$ind: a etapa";
    ok exists $r->{municipios}[0]{nm_rgint}, "$ind: a região de cada município";
  }
  # PDDE: o município fora da lista de pendências é "sem pendência" (5), não "sem dado"
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=pdde_retido')->status_is(200);
  my $r = $t->tx->res->json;
  ok !(grep { !defined $_->{classe} && !defined $_->{valor} && !$_->{devido} } @{ $r->{municipios} }),
    'PDDE: sem pendência não vira sem dado';
};

subtest 'a rede estadual (#826)' => sub {
  $t->get_ok('/api/redes/mapa-uf?uf=SP&rede=nada')->status_is(400)->json_is('/erro', 'rede_invalida')->json_is('/redes/0/id', 'municipal');
  for my $ind (qw(geracao_futura geracao alem_geracao pdde_retido)) {
    $t->get_ok("/api/redes/mapa-uf?uf=SP&rede=estadual&indicador=$ind")->status_is(400)
      ->json_is('/erro', 'indicador_fora_da_rede')->json_is('/rede', 'estadual');
    is [ map { $_->{id} } @{ $t->tx->res->json->{indicadores} } ], [qw(matriculas ideb ideb_inse)], "$ind: o catálogo é o da rede";
  }
  $t->get_ok('/api/redes/mapa-uf?uf=SP&rede=estadual&indicador=ideb&etapa=creche')->status_is(400)->json_is('/erro', 'etapa_invalida');

  # sem indicador: o IDEB dos anos iniciais
  $t->get_ok('/api/redes/mapa-uf?uf=SP&rede=estadual')->status_is(200)
    ->json_is('/rede', 'estadual')->json_is('/rotulo_rede', 'Rede estadual')
    ->json_is('/indicador', 'ideb')->json_is('/etapa', 'anos_iniciais')
    ->json_like('/rotulo', qr/rede estadual/)->json_like('/fonte', qr/escolas estaduais/);

  for my $p (['ideb', 'medio', 'quintis'], ['ideb', 'anos_finais', 'quintis'], ['ideb_inse', 'medio', 'divergente'], ['matriculas', 'medio', 'divergente'], ['matriculas', 'total', 'divergente']) {
    my ($ind, $etapa, $escala) = @$p;
    $t->get_ok("/api/redes/mapa-uf?uf=SP&rede=estadual&indicador=$ind&etapa=$etapa")->status_is(200)
      ->json_is('/escala', $escala)->json_is('/etapa', $etapa)->json_is('/rede', 'estadual');
    my $r = $t->tx->res->json;
    is $r->{n_municipios}, $n_sp, "$ind/$etapa: todos os municípios";
    my $soma = $r->{sem_dado}; $soma += $_->{n} for @{ $r->{classes} };
    is $soma, $n_sp, "$ind/$etapa: as classes e o sem dado somam os municípios";
  }
  $t->get_ok('/api/redes/mapa-uf?uf=SP&rede=estadual&indicador=ideb&etapa=medio')->status_is(200)
    ->json_is('/rotulo_etapa', 'Ensino médio');

  # a rede estadual não é a municipal: o IDEB do mesmo município difere
  my $est = { map { ($_->{codigo_ibge} => $_->{valor}) } @{ $t->get_ok('/api/redes/mapa-uf?uf=SP&rede=estadual&indicador=ideb&etapa=anos_finais')->tx->res->json->{municipios} } };
  my $mun = { map { ($_->{codigo_ibge} => $_->{valor}) } @{ $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=ideb&etapa=anos_finais')->tx->res->json->{municipios} } };
  my @dois = grep { defined $est->{$_} && defined $mun->{$_} } keys %$est;
  ok !@dois || grep({ $est->{$_} != $mun->{$_} } @dois), 'os valores das duas redes não são os mesmos';
  ok scalar(grep { defined } values %$est), 'a rede estadual tem IDEB nos municípios de SP';
};

subtest '#825: o IDEB contra o esperado pelo INSE' => sub {
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=ideb_inse&etapa=anos_iniciais')->status_is(200)
    ->json_is('/unidade', 'ideb')->json_is('/quebras', [-0.6, -0.2, 0.2, 0.6])
    ->json_is('/reta/versao', 'ideb-inse-uf-v2')->json_is('/reta/min_escolas', 3)->json_has('/reta/n')
    ->json_like('/explica', qr/Não é efeito da gestão/)->json_is('/classes/0/texto', '0,6 ponto ou mais abaixo do esperado');
  my $r = $t->tx->res->json;
  ok defined $r->{reta}{r2} || $r->{aviso} =~ /sem a reta/, 'a reta com o R², ou o aviso de poucas redes';
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=ideb_inse&etapa=medio')->status_is(400)->json_is('/erro', 'etapa_invalida');
};

subtest 'sem indicador: a geração da pré até o último ano nascido' => sub {
  $t->get_ok('/api/redes/mapa-uf?uf=SP')->status_is(200)->json_is('/indicador', 'geracao_futura')->json_is('/etapa', 'pre_escola');
};

subtest 'o magistério efetivo: classes fixas pela referência do PNE (#1133)' => sub {
  require EduMaps::Model::MapaUf;
  my $M = 'EduMaps::Model::MapaUf';
  is $M->classe_pne(undef), undef, 'sem valor, sem classe (o vínculo incerto)';
  is $M->classe_pne(29.9), 1, 'menos de 30%: a crítica';
  is $M->classe_pne(30), 2, '30% abre a classe 2';
  is $M->classe_pne(69.9), 3, 'de 50% a 70%';
  is $M->classe_pne(89.9), 4, 'abaixo da referência';
  is $M->classe_pne(90), 5, '90%: a referência do PNE';
  my $txt = $M->textos('pne', 'pct');
  like $txt->[4], qr/referência do PNE/, 'a legenda diz referência';
  ok !(grep { /cumpre/i } @$txt), 'a legenda não diz se cumpre (D-MF-3)';
  $t->get_ok('/api/redes/mapa-uf?uf=SP&indicador=magisterio_efetivo')->status_is(200)
    ->json_is('/quebras', [30, 50, 70, 90])->json_like('/aviso', qr/não o quadro de pessoal/)
    ->json_like('/explica', qr/não diz se a rede cumpre/);
};

done_testing;
