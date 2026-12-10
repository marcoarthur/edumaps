# #839: a trava do provedor remoto nas normas do PDDE (o Painel). Sem a
# chave, ou desligada, a descrição da ação não sai do servidor; ligada, sai.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use ConfigSnapshot;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
ConfigSnapshot::guardar($dbh, q{integrations.assistant_censo.diretrizes_remoto});   # config restaurada no fim

my $cfg = $t->app->model('AppConfig');
my $K = 'integrations.assistant_censo.diretrizes_remoto';
$dbh->do('DELETE FROM app_config.items WHERE key = ?', undef, $K);

is $cfg->diretrizes_permite_remoto, 0, 'sem a chave: só o local';
ok $cfg->is_config_key($K), 'a chave existe no Painel';
is $cfg->config_item($K)->{type}, 'boolean', 'é um liga/desliga';
$cfg->config_put($K, 1);
is $cfg->diretrizes_permite_remoto, 1, 'ligada: o remoto liberado';
$cfg->config_put($K, 0);
is $cfg->diretrizes_permite_remoto, 0, 'desligada de novo';

done_testing;
