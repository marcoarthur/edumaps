package EduMaps::Task::AssessorRede;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;
use EduMaps::Model::Assessor;
use EduMaps::Util::MinionFila qw(minion_fila);

# #899 (PL-03): a leitura do assessor nas escolas de uma conta de rede, em
# segundo plano. A visão da rede lê os apontes gravados e diz de quando são;
# este job os atualiza (pedido pela rede em "atualizar agora", ou sozinho
# quando a leitura mais velha passou de um dia). Uma execução por conta de
# cada vez (trava por conta).

our $TASK     = 'assessor_rede';
our $LOCK_TTL = 1_800;
our $VELHA    = 86_400;   # segundos: a partir daqui a leitura pede atualização

sub register ($self, $app, @args) {
  $app->minion->add_task($TASK => \&_run);
}

# O job da conta, se houver um na fila ou rodando.
sub pendente ($app, $gestor_id) {
  my $jobs = $app->minion->jobs({ tasks => [$TASK], states => [qw(inactive active)] });
  while (my $j = $jobs->next) {
    return $j->{id} if ref $j->{args} eq 'ARRAY' && ref $j->{args}[0] eq 'HASH' && ($j->{args}[0]{gestor_id} // 0) == $gestor_id;
  }
  return undef;
}

# Põe o job na fila (ou devolve o que já está). { job_id, ja_pendente }
sub pedir ($app, $gestor_id, %o) {
  if (my $id = pendente($app, $gestor_id)) { return { job_id => $id, ja_pendente => 1 } }
  my $id = $app->minion->enqueue($TASK => [{ gestor_id => 0 + $gestor_id, %o }] => {
    attempts => 1, queue => minion_fila($app, $TASK) });
  return { job_id => $id, ja_pendente => 0 };
}

sub _run ($job, $arg = {}) {
  my $app = $job->app;
  my $gid = ref $arg eq 'HASH' ? $arg->{gestor_id} : undef;
  return $job->fail({ erro => 'sem gestor_id' }) unless $gid;
  my $guard = $job->minion->guard("$TASK:$gid", $LOCK_TTL)
    or return $job->finish({ parado => 'lock' });
  my $pm = $app->model('Pesquisa');
  my $escolas = $pm->rede_escolas($gid);
  my $dias = eval { $app->model('AppConfig')->dinheiro_config->{saldo_parado_dias} };
  my $dbh = $app->schema->storage->dbh;
  my ($ok, $falhas) = (0, 0);
  for my $e (@$escolas) {
    if (eval { EduMaps::Model::Assessor->atualizar($dbh, $e->{cod_inep}, %{ $arg->{hoje} ? { hoje => $arg->{hoje} } : {} },
                 (defined $dias ? (saldo_parado_dias => $dias) : ())); 1 }) { $ok++ }
    else { $falhas++; $app->log->warn("assessor_rede: $e->{cod_inep}: $@") }
    $job->note(progresso => { feitas => $ok + $falhas, total => scalar @$escolas });
  }
  return $job->finish({ escolas => scalar @$escolas, ok => $ok, falhas => $falhas });
}

1;
