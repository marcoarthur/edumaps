use lib qw(t/lib lib);
use strict;
use warnings;
use Test::More;
use Mojo::Home;
use Mojo::File;
use Mojo::Log;
use Mojo::File qw(path);
use File::Temp qw(tempdir);
use Cwd qw(getcwd);
use SinascTeste;

use_ok('EduMaps::Ingestion::Runner');
use_ok('EduMaps::Ingestion::CLI');

my $IBGE = 'EduMaps::Ingestion::Job::IBGE';

{
  package TesteDBH;
  sub selectall_arrayref { $_[0]{rows} }
  sub do  { die "ESCREVEU NA BD EM DRY-RUN\n" }
  sub txn_do { die "ESCREVEU NA BD EM DRY-RUN\n" }
}
{ package TesteStorage; sub dbh { $_[0]{dbh} } }
{ package TesteSchema;  sub storage { $_[0]{storage} } }
{ package TesteApp;     sub schema  { $_[0]{schema} } }

sub mock_app {
  my ($rows) = @_;
  my $dbh    = bless { rows => $rows }, 'TesteDBH';
  my $store  = bless { dbh => $dbh },   'TesteStorage';
  my $schema = bless { storage => $store }, 'TesteSchema';
  bless { schema => $schema }, 'TesteApp';
}

my $JSON_SIDRA = [
  [ { id => 'header' } ],
  { D3C => 2022, D2C => 37, V => '1000', MN => 'R$ milhoes' },
  { D3C => 2021, D2C => 37, V => '900',  MN => 'R$ milhoes' },
];

{ package TesteRes; sub new { bless { json => $_[1] }, $_[0] } sub code { 200 } sub json { $_[0]{json} } }
{ package TesteTx;  sub new { bless { json => $_[1] }, $_[0] } sub res  { TesteRes->new($_[0]{json}) } }
{ package TesteUA;  sub new { bless {}, $_[0] } sub get { TesteTx->new($JSON_SIDRA) } }

my @MUNICIPIOS = (
  { codigo_ibge => '3550308', sigla_uf => 'SP', nome_municipio => 'Sao Paulo' },
  { codigo_ibge => '3304557', sigla_uf => 'RJ', nome_municipio => 'Rio de Janeiro' },
);

subtest '1. Runner passa app ao job' => sub {
  my $app = mock_app(\@MUNICIPIOS);
  my $runner = EduMaps::Ingestion::Runner->new(app => $app, log => Mojo::Log->new);
  $runner->load_jobs(['IBGE']);
  my $job = $runner->jobs->{IBGE};
  isa_ok $job, $IBGE;
  my $r = eval { $job->app };
  is $@, '', 'app acessível';
  is $r, $app, 'app passado';
};

subtest '2. lista de jobs derivada do directório' => sub {
  my @nomes = EduMaps::Ingestion::Runner->job_names;
  ok((grep { $_ eq 'IBGE' } @nomes), 'IBGE presente');
  ok(!(grep { $_ eq 'Base' } @nomes), 'Base ausente');
  opendir my $dh, 'lib/EduMaps/Ingestion/Job' or die $!;
  my @esperados = sort map { s/\.pm\z//r } grep { $_ ne 'Base.pm' && /\.pm\z/ } readdir $dh;
  closedir $dh;
  is_deeply \@nomes, \@esperados, 'lista bate com diretório';
};

subtest '3. print_results retorna nº de falhas' => sub {
  is(EduMaps::Ingestion::CLI->print_results([{job=>'A',success=>0,duration=>1,error=>'boom'}]), 1, '1 falha => 1');
  is(EduMaps::Ingestion::CLI->print_results([{job=>'B',success=>1,duration=>1},{job=>'C',success=>1,duration=>1}]), 0, '2 OK => 0');
  is(EduMaps::Ingestion::CLI->print_results([{job=>'D',success=>1,duration=>1},{job=>'E',success=>0,duration=>1,error=>'boom'}]), 1, 'misto => 1');
};

subtest '4. --config carregado e propagado' => sub {
  is_deeply(EduMaps::Ingestion::CLI->load_config(''), {}, 'vazio');
  my $tmpc = tempdir;
  my $f = path($tmpc, 'c.pl'); $f->spurt("return { dir_trabalho => '/tmp/x' };\n");
  my $c = EduMaps::Ingestion::CLI->load_config("$f");
  is $c->{dir_trabalho}, '/tmp/x', 'carrega';
  eval { EduMaps::Ingestion::CLI->load_config('/nao/existe.conf') };
  like $@, qr/encontrado|exist/, 'morre alto';
  my $runner = EduMaps::Ingestion::Runner->new(
    app    => mock_app([]),
    config => { dir_trabalho => '/tmp/chegou' },
    log    => Mojo::Log->new,
  );
  $runner->load_jobs(['IBGE']);
  is $runner->jobs->{IBGE}->config->{dir_trabalho}, '/tmp/chegou',
    'propaga';
};

subtest '5. dry-run IBGE: sanidade (1 GET), sem extração e sem escrever na BD (#231)' => sub {
  # Antes da #231 o dry-run corria a extração inteira (~11 mil GETs) e só
  # não gravava. Agora: lista de municípios (leitura) + 1 GET de sanidade.
  my $tmp = tempdir(CLEANUP=>1);
  my $job = $IBGE->new(log=>Mojo::Log->new,dry_run=>1,app=>mock_app(\@MUNICIPIOS),ua=>bless({},'TesteUA'),config=>{dir_trabalho=>$tmp});
  my $rc; my $morreu = !eval { $rc = $job->run; 1 };
  ok !$morreu, 'não morre' or diag $@;
  ok !-f "$tmp/dados_ibge.csv", 'sem dados_ibge.csv (não extrai)';
  ok !-f "$tmp/ibge_agregados.csv", 'sem ibge_agregados.csv (não extrai)';
  is $rc, 2, 'relata os 2 valores da amostra';
};

subtest '6. exit code != 0 quando job falha' => sub {
  my $tmp = tempdir;
  my $mod = path($tmp, 'EduMaps', 'Ingestion', 'Job');
  $mod->make_path;
  $mod->child('ZZTesteFalha.pm')->spurt(<<'PM');
package EduMaps::Ingestion::Job::ZZTesteFalha;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
has job_name => 'ZZTesteFalha';
has description => 'falha';
has schedule => 'manual';
sub run ($self, $args = {}) { die "falha deliberada\n" }
1;
PM
  my $cwd = getcwd();
  my $chdir_ok = chdir 'backend';
  my $saida = `$^X -I$tmp -Ilib ingestion_runner.pl --job=ZZTesteFalha 2>&1`;
  my $exit = $? >> 8;
  chdir $cwd if $chdir_ok;
  isnt $exit, 0, "exit != 0 (foi $exit)";
  like $saida, qr/falha(s)?/, 'reporta falhas';
};


subtest '7. Detecta stall (sem progresso) e aborta com exit != 0' => sub {
  # o watchdog lê contagens do banco (os nascidos, #801): sem a trava, um teste
  # paralelo gravando nascidos parecia progresso, e o stall não vinha
  SinascTeste::travar();
  my $tmp = tempdir;
  my $mod = path($tmp, 'EduMaps', 'Ingestion', 'Job');
  $mod->make_path;
  $mod->child('ZZStall.pm')->spurt(<<'PM');
package EduMaps::Ingestion::Job::ZZStall;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
has job_name     => 'ZZStall';
has description  => 'stall';
has schedule     => 'manual';
sub run ($self, $args = {}) { sleep 3; return 1 }
1;
PM
  my $cwd = getcwd();
  my $chdir_ok = chdir 'backend';
  my $saida = `$^X -I$tmp -Ilib ingestion_runner.pl --job=ZZStall --stall-timeout=1 --stall-check-interval=1 2>&1`;
  my $exit = $? >> 8;
  chdir $cwd if $chdir_ok;
  isnt $exit, 0, "exit != 0 (foi $exit)";
  like $saida, qr/\[STALL\]/, 'mensagem de stall emitida';
  SinascTeste::soltar();
};

{ package ZZJobOK;
  sub new { bless {}, $_[0] }
  sub run { return 1 }
}
{ package ZZJobFalha;
  sub new { bless {}, $_[0] }
  sub run { die "falha deliberada\n" }
}
{ package ZZJobStall;
  sub new { bless {}, $_[0] }
  sub run { die "[STALL] Sem progresso há 601s (timeout 600s). dir=data/ingestao sig=abc\n" }
}
{ package MockNotifier;
  sub new { bless { calls => [] }, $_[0] }
  sub notify { my ($self, $action, $text) = @_; push @{$self->{calls}}, [$action, $text]; return 1 }
}

# #238: um job com passos que só escrevem no banco declara prazo maior.
{ package ZZJobPrazo;
  our $visto;
  sub new { bless { runner => $_[1] }, $_[0] }
  sub stall_timeout { 3600 }
  sub run { $visto = $_[0]{runner}->stall_timeout; 1 }
}
{ package ZZJobPrazoCurto;
  our $visto;
  sub new { bless { runner => $_[1] }, $_[0] }
  sub stall_timeout { 60 }
  sub run { $visto = $_[0]{runner}->stall_timeout; 1 }
}

# #1063: o job que baixa numa subpasta própria (a CGU, em data/ingestao/cgu)
{ package ZZJobDir;
  sub new { bless { dir => $_[1] }, $_[0] }
  sub dir_trabalho { $_[0]{dir} }
}

subtest '7c. o vigia olha o diretório do job, não os ficheiros parados de outra carga (#1063)' => sub {
  my $raiz = path(tempdir);
  my $cwd = getcwd();
  chdir $raiz or die;
  path('data', 'ingestao', 'cgu')->make_path;
  path('data', 'ingestao', 'Acidentes_parado.csv')->spew("a\nb\n");   # outra carga, parada
  my $runner = EduMaps::Ingestion::Runner->new(log => Mojo::Log->new(level => 'fatal'), stall_timeout => 0);

  # sem job em execução, a assinatura de antes: os ficheiros soltos de data/ingestao
  like $runner->_progress_sig, qr/Acidentes_parado\.csv/, 'sem job: data/ingestao';

  $runner->_stall_job(ZZJobDir->new('data/ingestao/cgu'));
  my $antes = $runner->_progress_sig;
  unlike $antes, qr/Acidentes_parado/, 'com o job: os ficheiros de outra carga ficam de fora';
  path('data', 'ingestao', 'cgu', '202401')->make_path;
  path('data', 'ingestao', 'cgu', '202401', '202401_Transferencias.zip')->spew('x' x 100);
  my $depois = $runner->_progress_sig;
  isnt $depois, $antes, 'o download na subpasta do job conta como progresso';
  like $depois, qr{202401/202401_Transferencias\.zip:100:}, 'com o caminho relativo e o tamanho';

  $runner->_stall_job(ZZJobDir->new(undef));
  like $runner->_progress_sig, qr/Acidentes_parado/, 'job sem diretório: data/ingestao, como antes';
  chdir $cwd;
};

subtest '7b. prazo de stall do job vale só se maior, e só durante o job' => sub {
  my $runner = EduMaps::Ingestion::Runner->new(
    app => mock_app([]), log => Mojo::Log->new(level => 'fatal'),
    stall_timeout => 600, stall_check_interval => 3600,
  );
  $runner->jobs->{ZZPrazo} = ZZJobPrazo->new($runner);
  $runner->run_job('ZZPrazo');
  is $ZZJobPrazo::visto, 3600, 'durante o job vale o prazo maior do job';
  is $runner->stall_timeout, 600, 'restaurado depois';

  $runner->jobs->{ZZPrazoCurto} = ZZJobPrazoCurto->new($runner);
  $runner->run_job('ZZPrazoCurto');
  is $ZZJobPrazoCurto::visto, 600, 'prazo menor do job não encurta o do runner';
};

# #158: refresh das views materializadas ao fim de uma carga real.
{ package RefreshDBH;
  sub new { my ($c, %o) = @_; bless { sql => [], existe => 1, falhar => 0, %o }, $c }
  sub selectrow_array { my ($s, $sql) = @_; push @{ $s->{sql} }, $sql; return ($s->{existe}) }
  sub do { my ($s, $sql) = @_; push @{ $s->{sql} }, $sql; die "boom refresh\n" if $s->{falhar}; 1 }
}
{ package RefreshStorage; sub new { bless { dbh => $_[1] }, $_[0] } sub dbh { $_[0]{dbh} } }
{ package RefreshSchema;  sub new { bless { st => $_[1] }, $_[0] } sub storage { $_[0]{st} } }
{ package RefreshApp;     sub new { bless { sc => $_[1] }, $_[0] } sub schema { $_[0]{sc} } }

subtest '7c. refrescar_views: só em carga real com sucesso, e falha alta' => sub {
  my $app = sub { RefreshApp->new(RefreshSchema->new(RefreshStorage->new($_[0]))) };
  my $mk = sub { my ($dbh, %o) = @_;
    EduMaps::Ingestion::Runner->new(app => $app->($dbh), log => Mojo::Log->new(level => 'fatal'),
      notifier => MockNotifier->new, %o) };

  my $dbh = RefreshDBH->new;
  is($mk->($dbh)->refrescar_views([{ success => 1 }]), 1, 'carga real com sucesso refresca');
  ok((grep { /refresh_views_ingestao\(\)/ && /^SELECT analytics/ } @{ $dbh->{sql} }), 'chama a função');

  my $d2 = RefreshDBH->new;
  is($mk->($d2, dry_run => 1)->refrescar_views([{ success => 1 }]), 0, 'dry-run não refresca');
  is(scalar @{ $d2->{sql} }, 0, 'nem consulta o banco');

  my $d3 = RefreshDBH->new;
  is($mk->($d3)->refrescar_views([{ success => 0 }, { success => 0, nao_carregada => 1 }]), 0,
    'sem nenhum sucesso não refresca');

  my $d4 = RefreshDBH->new(existe => 0);
  is($mk->($d4)->refrescar_views([{ success => 1 }]), 0, 'banco sem a função: não faz nada');
  ok(!(grep { /^SELECT analytics/ } @{ $d4->{sql} }), 'e não chama');

  my $d5 = RefreshDBH->new(falhar => 1);
  my $r5 = $mk->($d5);
  is($r5->refrescar_views([{ success => 1 }]), 0, 'falha do refresh não derruba a execução');
  is($r5->notifier->{calls}[0][0], 'ingest_failed', 'mas é notificada');
  like($r5->notifier->{calls}[0][1], qr/boom refresh/, 'com o erro');
};

subtest '8. run_job notifica ingest_done no sucesso' => sub {
  my $notifier = MockNotifier->new;
  my $runner = EduMaps::Ingestion::Runner->new(
    app       => mock_app([]),
    log       => Mojo::Log->new,
    notifier  => $notifier,
    stall_timeout => 0,
  );
  $runner->jobs->{ZZOK} = ZZJobOK->new;
  my $r = $runner->run_job('ZZOK');
  is $r->{success}, 1, 'job OK';
  is scalar(@{$notifier->{calls}}), 1, '1 notificação';
  is $notifier->{calls}[0][0], 'ingest_done', 'ação ingest_done';
  like $notifier->{calls}[0][1], qr/ZZOK/, 'texto cita o job';
};

subtest '9. run_job notifica ingest_failed na falha' => sub {
  my $notifier = MockNotifier->new;
  my $runner = EduMaps::Ingestion::Runner->new(
    app       => mock_app([]),
    log       => Mojo::Log->new,
    notifier  => $notifier,
    stall_timeout => 0,
  );
  $runner->jobs->{ZZFalha} = ZZJobFalha->new;
  my $r = $runner->run_job('ZZFalha');
  is $r->{success}, 0, 'job falhou';
  is scalar(@{$notifier->{calls}}), 1, '1 notificação';
  is $notifier->{calls}[0][0], 'ingest_failed', 'ação ingest_failed';
  like $notifier->{calls}[0][1], qr/falha deliberada/, 'texto cita o erro';
};

subtest '10. run_job notifica ingest_stall quando erro tem [STALL]' => sub {
  my $notifier = MockNotifier->new;
  my $runner = EduMaps::Ingestion::Runner->new(
    app       => mock_app([]),
    log       => Mojo::Log->new,
    notifier  => $notifier,
    stall_timeout => 0,
  );
  $runner->jobs->{ZZStall2} = ZZJobStall->new;
  my $r = $runner->run_job('ZZStall2');
  is $r->{success}, 0, 'job falhou';
  is scalar(@{$notifier->{calls}}), 1, '1 notificação';
  is $notifier->{calls}[0][0], 'ingest_stall', 'ação ingest_stall';
  like $notifier->{calls}[0][1], qr/\[STALL\]/, 'texto cita stall';
};

done_testing();
