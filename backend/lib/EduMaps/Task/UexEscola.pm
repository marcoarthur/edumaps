package EduMaps::Task::UexEscola;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use Syntax::Keyword::Try;
use utf8;
use EduMaps::Model::UexEscola;
use EduMaps::Model::PddeEscola;
use EduMaps::BaseAnalise;

# #714 (épico #712): liga as UEx do PDDE às escolas pelo nome e refaz o
# repasse por escola (analytics.pdde_escola_mes).
#
#   ligar_uex_escola => [{uf => 'SP'}]   # uma UF
#   ligar_uex_escola => []               # enfileira um job por UF
#
# Fila `analytics`; idempotente. Depende da carga CGU (clean.pdde_uex).
# Rodar de novo depois de cada carga da CGU.

sub register ($self, $app, $config) {
  $app->minion->add_task(ligar_uex_escola => \&_ligar);
  $app->helper(
    ligar_uex_escola => sub ($c, $args = {}) {
      $app->minion->enqueue(ligar_uex_escola => [$args] => { queue => 'analytics', attempts => 2 });
    }
  );
}

sub _ligar ($job, $args = undef) {
  $args ||= {};
  my $uf = $args->{uf};
  unless (defined $uf && length $uf) {
    # #715: o calendário usual é do país inteiro; refeito antes das UFs.
    EduMaps::Model::PddeEscola->calcular_calendario($job->app->schema->storage->dbh);
    my @ids = map { $job->app->minion->enqueue(ligar_uex_escola => [{ uf => $_ }] => { queue => 'analytics', attempts => 2 }) }
      @EduMaps::BaseAnalise::UFS;
    return $job->finish({ enfileirados => scalar @ids });
  }
  my $r;
  try {
    $r = EduMaps::Model::UexEscola->calcular_uf($job->app->schema->storage->dbh, uc $uf);
  } catch ($err) {
    $job->app->log->error("ligar_uex_escola($uf) falhou: $err");
    return $job->fail({ error => "$err" });
  }
  return $job->finish({ uf => uc $uf, versao => $EduMaps::Model::UexEscola::VERSAO, %$r });
}

1;
