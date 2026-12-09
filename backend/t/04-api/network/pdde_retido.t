# t/04-api/network/pdde_retido.t
# #797 (DU-01 da P5/P6/P2): as prefeituras da UF com escolas com pendência da
# prefeitura (EEx/EM) no PDDE Info e o PDDE devido e pago (pdde-retido-v2, #810:
# por exercício, com as que saíram da lista),
# na ordem do valor sem pagar, e a linha do país. UF "YP", municípios 99797xx
# e INEPs 607970xx: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::PddePrestacao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

my %M = (A => 9979701, B => 9979702, C => 9979703);
my %I = (a1 => 60797001, a2 => 60797002, a3 => 60797003, a4 => 60797004, b1 => 60797005, b2 => 60797006, c1 => 60797007);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ANY(?)', {}, [ map {"$_"} values %M ]);
};
$limpar->();
END { $limpar->() }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (?, ?, ?, 3, ?, ?, 'YP', 1)});
$ce->execute($censo, $I{$_}, "Escola $_", $M{ uc substr($_, 0, 1) }, 'Vila ' . uc substr($_, 0, 1)) for sort keys %I;
$dbh->do('INSERT INTO clean.populacao_municipal (codigo_ibge, nome_municipio, populacao_estimada) VALUES (?, ?, ?)', {}, "$M{A}", 'Vila A', 3000);
$dbh->do('INSERT INTO clean.populacao_municipal (codigo_ibge, nome_municipio, populacao_estimada) VALUES (?, ?, ?)', {}, "$M{B}", 'Vila B', 30000);

my %TXT = (eex => "UEx: Não foi identificada pendência.\nEEx/EM: Há pendência de prestação de contas.",
           uex => "UEx: Há pendência de prestação de contas.\nEEx/EM: Não foi identificada pendência.",
           sem => "UEx: Não foi identificada pendência.\nEEx/EM: Não foi identificada pendência.");
my $rp = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, final_devido, pago_total, pc_texto)
  VALUES (?, ?, 'YP', 'PDDE / PDDE Basico', 'PDDE', ?, ?, ?)});
$rp->execute(2025, $I{a1}, 1000, 0,   $TXT{eex});
$rp->execute(2025, $I{a2}, 500,  500, $TXT{eex});   # pago: conta no devido, não no sem pagar
$rp->execute(2025, $I{a3}, 800,  800, $TXT{sem});
$rp->execute(2025, $I{a4}, 300,  0,   $TXT{uex});
$rp->execute(2024, $I{b1}, 2000, 0,   $TXT{eex});   # o exercício da pendência é 2024
$rp->execute(2025, $I{b2}, 100,  0,   $TXT{uex});
$rp->execute(2025, $I{c1}, 700,  0,   $TXT{sem});

subtest 'as prefeituras da UF no exercício mais recente (pdde-retido-v2)' => sub {
  local $EduMaps::Model::PddePrestacao::CACHE_PAIS_TTL = -1;
  local %EduMaps::Model::PddePrestacao::CACHE_EXERCICIOS = ();   # o padrão é o mais recente da UF (YP: 2025)
  my $r = EduMaps::Model::PddePrestacao->retido_uf($dbh, 'YP');
  is $r->{exercicio}, 2025, 'abre no exercício mais recente';
  ok( (grep { $_ == 2024 } @{ $r->{exercicios_disponiveis} }), 'os exercícios disponíveis');
  is [ map { $_->{municipio} } @{ $r->{redes} } ], [ 'Vila A' ], 'só A: a pendência de B é de 2024';
  is { %{ $r->{redes}[0] }{qw(escolas escolas_rede devido pago sem_pagar escolas_sem_pagamento uex_escolas uex_sem_pagar porte)} },
     { escolas => 2, escolas_rede => 4, devido => 1500, pago => 500, sem_pagar => 1000, escolas_sem_pagamento => 1,
       uex_escolas => 1, uex_sem_pagar => 300, porte => 'ate_5mil' }, 'A, com a UEx de contexto';
  my %res = %{ $r->{resumo} };
  my $saiu = delete $res{saiu};
  is \%res, { prefeituras => 1, escolas => 2, devido => 1500, pago => 500, sem_pagar => 1000, escolas_sem_pagamento => 1,
               uex => { escolas => 2, sem_pagar => 400, redes => 2 } }, 'o resumo da UF';
  is $saiu, { exercicio_anterior => 2024, exercicio => 2025, prefeituras => 1, escolas => 1, devido => 2000, pago => 0, sem_pagar => 2000 },
     '#810: B tinha pendência em 2024, não tem em 2025 e os R$ 2.000 de 2024 seguem sem pagamento';
  is $r->{exercicios}, [2025], 'o exercício das pendências mostradas';
  is $r->{metodo}, 'pdde-retido-v2', 'o método';
  like $r->{aviso}, qr/coincidem/, 'o aviso';
  like $r->{aviso_saiu}, qr/retroativo/, 'o aviso do atrasado';
  ok $r->{pais}{escolas} >= 2 && $r->{pais}{sem_pagar} >= 1000 && $r->{pais}{prefeituras} >= 1, 'o país inclui a UF';
  ok $r->{pais}{saiu}{prefeituras} >= 1, 'o país também diz quem saiu';
};

subtest '#810: o exercício anterior' => sub {
  local $EduMaps::Model::PddePrestacao::CACHE_PAIS_TTL = -1;
  my $r = EduMaps::Model::PddePrestacao->retido_uf($dbh, 'YP', exercicio => 2024);
  is [ map { $_->{municipio} } @{ $r->{redes} } ], [ 'Vila B' ], 'em 2024, só B';
  is [ @{ $r->{redes}[0] }{qw(escolas devido pago sem_pagar)} ], [ 1, 2000, 0, 2000 ], 'o devido e o pago de 2024';
  is $r->{resumo}{saiu} ? $r->{resumo}{saiu}{prefeituras} : 0, 0, 'ninguém da UF saiu da lista em 2024';
};

subtest 'o porte' => sub {
  local $EduMaps::Model::PddePrestacao::CACHE_PAIS_TTL = -1;
  my $r = EduMaps::Model::PddePrestacao->retido_uf($dbh, 'YP', porte => 'ate_5mil');
  is [ map { $_->{municipio} } @{ $r->{redes} } ], [ 'Vila A' ], 'só a do porte';
  is [ @{ $r->{resumo} }{qw(prefeituras sem_pagar)}, $r->{resumo}{uex}{escolas} ], [ 1, 1000, 1 ], 'o resumo do porte';
  is $r->{resumo}{saiu}{prefeituras}, 0, 'B (10 a 50 mil hab.) fica fora do "saiu" do porte';
};

subtest 'o país: o pré-filtro dá o mesmo que a regra' => sub {
  local $EduMaps::Model::PddePrestacao::CACHE_PAIS_TTL = -1;
  my $p = EduMaps::Model::PddePrestacao->retido_pais($dbh);
  my $e = $dbh->selectcol_arrayref(q{SELECT co_entidade FROM clean.censo_escolas
    WHERE nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas) AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1});
  my $r = EduMaps::Model::PddePrestacao->retido_por_dono($dbh, $e);
  my ($eex) = grep { $_->{dono} eq 'eex' } @{ $r->{linhas} };
  is [ @$p{qw(escolas devido sem_pagar)} ], [ @$eex{qw(escolas devido sem_pagar)} ], 'igual ao retido_por_dono do país';
};

subtest 'a rota' => sub {
  my $j = $t->get_ok('/api/redes/pdde-retido?uf=ac')->status_is(200)->tx->res->json;
  is $j->{uf}, 'AC', 'a UF';
  $t->get_ok('/api/redes/pdde-retido?uf=YP&exercicio=2024')->status_is(400)->json_is('/erro', 'uf_invalida');
  if (my ($ex) = @{ EduMaps::Model::PddePrestacao->exercicios_retido($dbh, uf => 'AC') }) {
    $t->get_ok("/api/redes/pdde-retido?uf=AC&exercicio=$ex")->status_is(200)->json_is('/exercicio', $ex);
  }
  $t->get_ok('/api/redes/pdde-retido?uf=AC&exercicio=1990')->status_is(400)->json_is('/erro', 'exercicio_invalido');
  $t->get_ok('/api/redes/pdde-retido?uf=AC&exercicio=20x5')->status_is(400)->json_is('/erro', 'exercicio_invalido');
  ok exists $j->{pais} && ref $j->{redes} eq 'ARRAY', 'o país e as redes';
  $t->get_ok('/api/redes/pdde-retido?uf=XX')->status_is(400)->json_is('/erro', 'uf_invalida');
  $t->get_ok('/api/redes/pdde-retido?uf=SP&porte=gigante')->status_is(400)->json_is('/erro', 'porte_invalido');
};

done_testing;
