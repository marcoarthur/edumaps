package EduMaps::Task::Territorio;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use Syntax::Keyword::Try;
use utf8;

# #690 (épico #689): dispara analytics.refresh_escola_territorio(), que liga
# cada escola ao setor censitário do Censo 2022 (contexto-v1). A lógica é
# PostGIS; o job só a chama, na fila `analytics`.
#
#   refresh_escola_territorio => []                         # país, Censo Escolar mais recente
#   refresh_escola_territorio => [{uf => 'SP'}]             # uma UF (lote)
#   refresh_escola_territorio => [{co_entidades => [...]}]  # escolas explícitas
#   refresh_escola_territorio => [{ano => 2025}]            # outro ano do Censo Escolar
#
# Idempotente (UPSERT). SP inteiro leva ~13 s no Docker local.

sub register ($self, $app, $config) {
  $app->minion->add_task(refresh_escola_territorio => \&_refresh);
  $app->helper(
    refresh_escola_territorio => sub ($c, $args = {}) {
      $app->minion->enqueue(refresh_escola_territorio => [$args] => { queue => 'analytics', attempts => 3 });
    }
  );
}

sub _refresh ($job, $args = undef) {
  $args ||= {};
  my $cos = ref $args->{co_entidades} eq 'ARRAY' && @{ $args->{co_entidades} }
    ? '{' . join(',', map { 0 + $_ } @{ $args->{co_entidades} }) . '}' : undef;
  my $linhas;
  try {
    $linhas = $job->app->schema->storage->dbh->selectrow_array(
      'SELECT analytics.refresh_escola_territorio(?::integer, ?::text, ?::bigint[])',
      {}, $args->{ano}, $args->{uf}, $cos);
  } catch ($err) {
    $job->app->log->error("refresh_escola_territorio falhou: $err");
    return $job->fail({ error => "$err" });
  }
  return $job->finish({ linhas => 0 + ($linhas // 0) });
}

1;
