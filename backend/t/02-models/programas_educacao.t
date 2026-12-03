# t/02-models/programas_educacao.t
# #744 (DM-02): o rótulo legível dos programas das transferências da União e
# o nome oficial das ações sem rótulo (registrado pela carga da CGU).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::ProgramasEducacao;
use EduMaps::Ingestion::Job::CGU;
use Mojo::Log;

my $M = 'EduMaps::Model::ProgramasEducacao';
is($M->rotulo('PNAE'), { rotulo => 'Alimentação escolar (PNAE)', acao => '00PI' }, 'programa conhecido');
is($M->rotulo('FUNDEB')->{rotulo}, 'Complementação da União ao Fundeb', 'o FUNDEB da CGU é a complementação');
is($M->rotulo('ACAO_00VI'), { rotulo => 'Outra ação de educação (código 00VI)', acao => '00VI' }, 'sem o nome oficial');
is($M->rotulo('ACAO_00VI', { '00VI' => 'APOIO A EDUCACAO BASICA' })->{rotulo}, 'Apoio a educacao basica', 'com o nome oficial da CGU');

my $j = EduMaps::Ingestion::Job::CGU->new(log => Mojo::Log->new(level => 'fatal'));
my $nomes = $j->nomes_das_acoes([
  { educ => [ { acao => '00VI', nome_acao => 'NOME A' }, { acao => '00VI', nome_acao => 'NOME A' }, { acao => '00VI', nome_acao => 'NOME B' },
              { acao => '0969', nome_acao => 'PNATE' }, { acao => '', nome_acao => 'X' } ] },
]);
is($nomes, { '00VI' => 'NOME A', '0969' => 'PNATE' }, 'o nome mais frequente de cada ação; sem código não entra');

subtest 'BD real: registrar_acoes e o rótulo vindo do banco' => sub {
  my $t = Test::Mojo->new('EduMaps');
  $t->app->log->level('fatal');
  my $dbh = $t->app->schema->storage->dbh;
  plan skip_all => 'sem clean.cgu_acao_nome' unless $dbh->selectrow_array("SELECT to_regclass('clean.cgu_acao_nome')");
  $dbh->do(q{DELETE FROM clean.cgu_acao_nome WHERE acao = 'ZZ99'});
  my $jj = EduMaps::Ingestion::Job::CGU->new(log => Mojo::Log->new(level => 'fatal'), app => $t->app);
  is($jj->registrar_acoes([ { educ => [ { acao => 'ZZ99', nome_acao => 'APOIO DE TESTE' } ] } ], '2026-12-02'), 1, 'registrou');
  is($M->rotulo('ACAO_ZZ99', $M->nomes_oficiais($dbh))->{rotulo}, 'Apoio de teste', 'o rótulo com o nome do banco');
  $dbh->do(q{DELETE FROM clean.cgu_acao_nome WHERE acao = 'ZZ99'});
};

done_testing;
