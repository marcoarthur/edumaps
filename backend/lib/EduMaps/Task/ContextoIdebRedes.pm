package EduMaps::Task::ContextoIdebRedes;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use Syntax::Keyword::Try;
use utf8;
use EduMaps::Model::ContextoIdeb;
use EduMaps::BaseAnalise;

# #695 (épico #689): pré-calcula a síntese do contexto do IDEB de cada rede
# municipal (analytics.contexto_ideb_redes) para a comparação entre redes.
#
#   refresh_contexto_ideb_redes => [{uf => 'SP'}]   # uma UF
#   refresh_contexto_ideb_redes => []               # enfileira um job por UF
#
# Fila `analytics`; idempotente (UPSERT). Depende da base da #690
# (analytics.escola_territorio) já materializada.

sub register ($self, $app, $config) {
  $app->minion->add_task(refresh_contexto_ideb_redes => \&_refresh);
  $app->helper(
    refresh_contexto_ideb_redes => sub ($c, $args = {}) {
      $app->minion->enqueue(refresh_contexto_ideb_redes => [$args] => { queue => 'analytics', attempts => 2 });
    }
  );
}

sub _refresh ($job, $args = undef) {
  $args ||= {};
  my $uf = $args->{uf};
  unless (defined $uf && length $uf) {
    my @ids = map { $job->app->minion->enqueue(refresh_contexto_ideb_redes => [{ uf => $_ }] => { queue => 'analytics', attempts => 2 }) }
      @EduMaps::BaseAnalise::UFS;
    return $job->finish({ enfileirados => scalar @ids });
  }
  my $n;
  try {
    my $dbh = $job->app->schema->storage->dbh;
    $n = EduMaps::Model::ContextoIdeb->calcular_uf($dbh, uc $uf);
  } catch ($err) {
    $job->app->log->error("refresh_contexto_ideb_redes($uf) falhou: $err");
    return $job->fail({ error => "$err" });
  }
  return $job->finish({ uf => uc $uf, linhas => 0 + ($n // 0) });
}

1;
