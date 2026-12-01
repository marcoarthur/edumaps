use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

# #695: a task `refresh_contexto_ideb_redes` e o helper existem quando a app
# carrega. O cálculo está em t/04-api/network/contexto_ideb.t.

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');

ok $t->app->minion->tasks->{refresh_contexto_ideb_redes}, 'refresh_contexto_ideb_redes registrada no Minion';
ok $t->app->helper('refresh_contexto_ideb_redes'), 'helper refresh_contexto_ideb_redes instalado';

done_testing;
