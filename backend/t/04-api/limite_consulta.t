# t/04-api/limite_consulta.t
# #949 (LX-04): o pedido web tem limite de tempo por consulta; os jobs não.
# A consulta que passa do limite é cancelada pelo Postgres (libera o banco)
# e o pedido responde 503 com JSON. No fim do pedido a conexão volta sem
# limite, para os timers e os jobs que rodam no mesmo processo.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Plugin::LimiteConsulta;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $app = $t->app;
my $dbh = $app->schema->storage->dbh;

local $ENV{EDUMAPS_LIMITE_CONSULTA_WEB} = '0.5';

# Rotas só do teste.
$app->routes->get('/teste-949/lenta')->to(cb => sub ($c) {
  $c->app->schema->storage->dbh->do('SELECT pg_sleep(3)');
  $c->render(json => { ok => 1 });
});
$app->routes->get('/teste-949/limite')->to(cb => sub ($c) {
  my ($v) = $c->app->schema->storage->dbh->selectrow_array('SHOW statement_timeout');
  $c->render(json => { limite => $v });
});

subtest 'o pedido web tem o limite' => sub {
  $t->get_ok('/teste-949/limite')->status_is(200)->json_is('/limite', '500ms');
};

subtest 'a consulta que passa do limite é cancelada e vira 503' => sub {
  my $t0 = time;
  $t->get_ok('/teste-949/lenta')->status_is(503)
    ->json_is('/erro', 'tempo_esgotado')
    ->json_like('/mensagem', qr/tempo limite/)
    ->header_is('Retry-After', 30);
  cmp_ok time - $t0, '<', 3, 'não esperou o pg_sleep inteiro';
};

subtest 'fora do pedido (jobs, timers) a conexão não tem limite' => sub {
  my ($v) = $dbh->selectrow_array('SHOW statement_timeout');
  is $v, '0', 'RESET no fim do pedido';
  ok eval { $dbh->do('SELECT pg_sleep(0.8)'); 1 }, 'consulta acima do limite web roda fora do pedido';
};

subtest '0 desliga' => sub {
  local $ENV{EDUMAPS_LIMITE_CONSULTA_WEB} = '0';
  $t->get_ok('/teste-949/limite')->status_is(200)->json_is('/limite', '0');
};

subtest 'valor inválido cai no padrão' => sub {
  local $ENV{EDUMAPS_LIMITE_CONSULTA_WEB} = 'abc';
  is EduMaps::Plugin::LimiteConsulta::segundos($app), $EduMaps::Plugin::LimiteConsulta::PADRAO, 'padrão';
};

subtest 'outras exceções seguem 500' => sub {
  $app->routes->get('/teste-949/erro')->to(cb => sub ($c) { die "outra coisa\n" });
  $t->get_ok('/teste-949/erro')->status_is(500);
};

done_testing;
