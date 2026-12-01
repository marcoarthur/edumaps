use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

# #690: a task `refresh_escola_territorio` e o helper existem quando a app
# carrega. A lógica está em t/02-models/escola_territorio.t (função SQL).

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');

ok $t->app->minion->tasks->{refresh_escola_territorio}, 'refresh_escola_territorio registrada no Minion';
ok $t->app->helper('refresh_escola_territorio'), 'helper refresh_escola_territorio instalado';

done_testing;
