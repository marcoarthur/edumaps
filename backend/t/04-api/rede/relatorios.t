# t/04-api/rede/relatorios.t
# #1092 (RT-03): os relatórios do território pela conta da rede —
# /api/rede/relatorios/... Os mesmos assistentes (os de `publico: rede`), os
# mesmos temas e os mesmos salvos (por conta) do gestor, sem escola:
#   * só a conta da rede entra (gestor: 403; sem sessão: 401);
#   * recorte padrão no município do vínculo, com a lista dos vínculos;
#   * nível escola recusado; o job leva conta=rede e vai ao R sem escola;
#   * jobs e salvos isolados entre a rede e o gestor.
# O serviço R é simulado (app Mojolicious no UA do EduMaps::Analytics::Client).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use Mojolicious;
use Mojo::File qw(tempfile);
use Mojo::JSON qw(encode_json decode_json);
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
$t->app->config->{relatorio_queue} = 'relatorio_rede_test';
my $minion = $t->app->minion;
my $dbh    = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.rede_vinculos')")
  && !$dbh->selectrow_array(q{SELECT attnotnull FROM pg_attribute
       WHERE attrelid = 'clean.relatorios_salvos'::regclass AND attname = 'cod_inep'});
skip_all('rede ou relatorios_salvos_rede ausente (migration nao aplicada)') unless $has;

# --- R simulado ------------------------------------------------------------
my @TEMAS = (
  { id => 'ideb_territorio', titulo => 'IDEB do território', niveis => [qw(municipio uf regiao)] },
  { id => 'minha_escola', titulo => 'Minha escola', niveis => ['escola'] },
);
my @ASSISTENTES = (
  { id => 'relatorio', titulo => 'Relatório por tema', modo => 'tema',
    niveis => [qw(escola municipio uf regiao)], publico => [qw(gestor rede)],
    temas => [ map { $_->{id} } @TEMAS ], opcoes => {}, padroes => {} },
  { id => 'eda_municipio', titulo => 'EDA do município', modo => 'composto',
    niveis => ['municipio'], publico => [qw(gestor rede)],
    capitulos => [ { tema => 'ideb_territorio', titulo => 'IDEB do município' } ],
    opcoes => {}, padroes => {} },
  { id => 'so_gestor', titulo => 'Só gestor', modo => 'tema', niveis => ['uf'],
    publico => ['gestor'], temas => ['ideb_territorio'], opcoes => {}, padroes => {} },
);
# Corpos recebidos pelo POST /report, num arquivo: o job pode rodar num
# processo filho, onde um array do teste não seria visto.
my $CORPOS = tempfile;
sub corpos { map { decode_json($_) } grep { length } split /\n/, $CORPOS->slurp }
my $mock = Mojolicious->new;
$mock->log->level('fatal');
$mock->routes->get('/report/assistentes' => sub ($c) { $c->render(json => { assistentes => \@ASSISTENTES }) });
$mock->routes->get('/report/temas' => sub ($c) {
  my $nivel = $c->param('nivel');
  $c->render(json => { temas => [ grep { !$nivel || grep { $_ eq $nivel } @{ $_->{niveis} } } @TEMAS ] });
});
$mock->routes->post('/report' => sub ($c) {
  my $body = $c->req->json;
  my $fh = $CORPOS->open('>>'); print $fh encode_json($body), "\n"; close $fh;
  $c->render(json => {
    titulo  => 'Relatório da rede',
    recorte => { %{ $body->{geotag} }, nome => 'Vila Relatório' },
    tema    => { id => $body->{tema} // $body->{assistente}, titulo => 'T' },
    gerado_em => '2026-12-28T12:00:00Z',
    secoes  => [ { id => 'resumo', tipo => 'texto', titulo => 'Resumo', markdown => 'ok' } ],
    fontes  => [], avisos => [], rastreio => { provedor => 'mock', llm => 'ok' },
  });
});

my $client = $t->app->analytics;
my %orig = (url => $client->url, source_version => $client->source_version);
my $SV = "edumapsr-test-rede-relatorios-$$";
$client->ua->server->app($mock);
$client->url('');
$client->source_version($SV);

# --- fixtures ----------------------------------------------------------------
my $P     = sprintf '%04d', $$ % 10000;
my $M     = 9990921;
my $INEP  = '60920921';    # escola do gestor (para o isolamento)
my $REDE  = "relatorios.rede.$P\@edumaps.test";
my $GEST  = "relatorios.gestor.$P\@edumaps.test";

my $limpa = sub {
  $minion->backend->pg->db->query(
    q{DELETE FROM minion_jobs WHERE task = 'relatorio_gerar' AND queue = 'relatorio_rede_test'});
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $REDE, $GEST ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP);
  $dbh->do('DELETE FROM analytics.analysis_cache WHERE source_version = ?', {}, $SV);
};
$limpa->();
END {
  if ($has) {
    $limpa->();
    $client->url($orig{url});
    $client->source_version($orig{source_version});
  }
}

$dbh->do(q{INSERT INTO clean.censo_escolas
             (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio,
              sg_uf, no_uf, co_regiao, no_regiao, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Relatório Rede', 3, ?, 'Vila Relatório', 'SP', 'São Paulo', 3, 'Sudeste', 1)},
         {}, $INEP, $M);

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Relatório', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $M);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 2, $M);    # o mesmo município, outra dependência
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })
  ->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->post_ok('/api/gestor/pesquisas/perfil', json => {
  cod_inep => $INEP, nome => 'Gestor Relatório Rede', email => $GEST, senha => 'senha123',
})->status_is(200);
my $gtok = $t->post_ok('/api/gestor/login', json => { email => $GEST, senha => 'senha123' })
  ->status_is(200)->tx->res->json->{token};
my $G = { Authorization => "Bearer $gtok" };

my $base = '/api/rede/relatorios';

subtest 'só a conta da rede' => sub {
  $t->get_ok("$base/recorte-padrao")->status_is(401);
  $t->get_ok("$base/recorte-padrao", $G)->status_is(403);
  $t->post_ok($base, $G, json => {})->status_is(403);
};

subtest 'recorte padrão: o município do vínculo, sem escola' => sub {
  $t->get_ok("$base/recorte-padrao", $H)->status_is(200)
    ->json_is('/escola' => undef)
    ->json_is('/municipio' => { codigo => "$M", nome => 'Vila Relatório' })
    ->json_is('/uf/codigo' => 'SP')
    ->json_is('/regiao/codigo' => 'SE')
    ->json_is('/municipios' => [ { codigo => "$M", nome => 'Vila Relatório', uf => 'SP' } ]);
};

subtest 'assistentes do público rede' => sub {
  my $r = $t->get_ok("$base/assistentes", $H)->status_is(200)->tx->res->json;
  is [ map { $_->{id} } @{ $r->{assistentes} } ], [qw(relatorio eda_municipio)], 'sem o só do gestor';
  $t->get_ok("$base/temas?assistente=so_gestor", $H)->status_is(400);
  $t->get_ok("$base/temas?nivel=municipio", $H)->status_is(200)->json_is('/temas/0/id' => 'ideb_territorio');
};

my ($job_rede, $job_gestor);
subtest 'gerar: sem escola, com conta=rede' => sub {
  $t->post_ok($base, $H, json => { geotag => { nivel => 'escola', codigo => $INEP }, tema => 'minha_escola' })
    ->status_is(400)->json_like('/error' => qr/não gera relatórios por escola/);
  $t->post_ok($base, $H, json => { assistente => 'so_gestor', geotag => { nivel => 'uf', codigo => 'SP' }, tema => 'ideb_territorio' })
    ->status_is(400);

  $job_rede = $t->post_ok($base, $H, json => { assistente => 'eda_municipio', geotag => { nivel => 'municipio', codigo => "$M" } })
    ->status_is(202)->header_like(Location => qr{^/api/rede/relatorios/jobs/\d+$})->tx->res->json->{job_id};
  my $args = $minion->job($job_rede)->info->{args}[0];
  is $args->{conta}, 'rede', 'job da rede';
  is $args->{cod_inep}, undef, 'sem escola';

  $job_gestor = $t->post_ok("/api/gestor/$INEP/relatorios", $G,
    json => { geotag => { nivel => 'municipio', codigo => "$M" }, tema => 'ideb_territorio' })
    ->status_is(202)->tx->res->json->{job_id};

  $minion->perform_jobs({ queues => ['relatorio_rede_test'] });
  my ($corpo_rede) = grep { ($_->{assistente} // '') eq 'eda_municipio' } corpos();
  is $corpo_rede->{contexto}, {}, 'o R recebe o pedido da rede sem escola';
  my ($corpo_gestor) = grep { ($_->{tema} // '') eq 'ideb_territorio' } corpos();
  is $corpo_gestor->{contexto}, { cod_inep => $INEP }, 'o do gestor segue com a escola';

  $t->get_ok("$base/jobs/$job_rede", $H)->status_is(200)->json_is('/state' => 'finished')
    ->json_is('/result/titulo' => 'Relatório da rede');
};

subtest 'a EDA do gestor no mesmo município não vem do cache da rede' => sub {
  my $j = $t->post_ok("/api/gestor/$INEP/relatorios", $G,
    json => { assistente => 'eda_municipio', geotag => { nivel => 'municipio', codigo => "$M" } })
    ->status_is(202)->tx->res->json->{job_id};
  $minion->perform_jobs({ queues => ['relatorio_rede_test'] });
  ok !$minion->job($j)->info->{result}{cache_hit}, 'sem cache';
  is [ map { $_->{contexto} } grep { ($_->{assistente} // '') eq 'eda_municipio' } corpos() ],
    [ {}, { cod_inep => $INEP } ], 'o R gera a do gestor, com a escola dele';
};

subtest 'jobs isolados entre a rede e o gestor' => sub {
  $t->get_ok("$base/jobs/$job_gestor", $H)->status_is(404);
  $t->get_ok("/api/gestor/$INEP/relatorios/jobs/$job_rede", $G)->status_is(404);
};

subtest 'salvos por conta' => sub {
  $t->post_ok("$base/salvos", $H, json => { job_id => $job_gestor })->status_is(404);
  my $s = $t->post_ok("$base/salvos", $H, json => { job_id => $job_rede })->status_is(201)
    ->header_like(Location => qr{^/api/rede/relatorios/salvos/\d+$})->tx->res->json;
  is $dbh->selectrow_array('SELECT cod_inep FROM clean.relatorios_salvos WHERE id = ?', {}, $s->{id}), undef,
    'salvo sem escola';
  $t->post_ok("$base/salvos", $H, json => { job_id => $job_rede })->status_is(200)->json_is('/id' => $s->{id});

  $t->get_ok("$base/salvos", $H)->status_is(200)->json_is('/total' => 1);
  $t->get_ok("$base/salvos/$s->{id}", $H)->status_is(200)->json_is('/relatorio/titulo' => 'Relatório da rede');
  $t->get_ok("/api/gestor/$INEP/relatorios/salvos", $G)->status_is(200)->json_is('/total' => 0);
  $t->get_ok("/api/gestor/$INEP/relatorios/salvos/$s->{id}", $G)->status_is(404);

  $t->delete_ok("$base/salvos/$s->{id}", $H)->status_is(200);
  $t->get_ok("$base/salvos", $H)->json_is('/total' => 0);
};

done_testing;
