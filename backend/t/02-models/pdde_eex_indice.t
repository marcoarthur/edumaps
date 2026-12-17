# t/02-models/pdde_eex_indice.t
# #948: o PDDE retido da UF procura as escolas com pendência da EEx/EM por
# um regex no texto da prestação de contas. O índice parcial
# clean.ix_pdde_fnde_repasse_eex_pend tem o mesmo predicado; se o regex do
# código mudar sem o índice, o planner volta a ler a tabela inteira (1,3 GB
# no LXC) e a tela leva de novo dezenas de segundos, sem erro nenhum.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::PddePrestacao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

my $re = $EduMaps::Model::PddePrestacao::EEX_PEND_RE;
ok length $re, 'o regex é uma constante do módulo';

my ($pred) = $dbh->selectrow_array(<<~'SQL');
  SELECT pg_get_expr(i.indpred, i.indrelid)
    FROM pg_index i
   WHERE i.indexrelid = to_regclass('clean.ix_pdde_fnde_repasse_eex_pend')
  SQL
ok defined $pred, 'o índice parcial existe';
# pg_get_expr devolve: (pc_texto ~* 'EEx[^|]*h[áa] pend'::text)
is $pred, "(pc_texto ~* '$re'::text)", 'o predicado do índice é o regex do código';

subtest 'o planner usa o índice' => sub {
  local $dbh->{AutoCommit} = 0;
  $dbh->do('SET LOCAL enable_seqscan = off');
  my $plano = join "\n", map { $_->[0] } @{ $dbh->selectall_arrayref(
    "EXPLAIN SELECT codigo_inep FROM clean.pdde_fnde_repasse r WHERE r.ano = 2024 AND r.pc_texto ~* '$re'") };
  $dbh->rollback;
  like $plano, qr/ix_pdde_fnde_repasse_eex_pend/, 'a consulta casa com o predicado do índice';
};

done_testing;
