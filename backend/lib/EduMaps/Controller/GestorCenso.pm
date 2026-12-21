package EduMaps::Controller::GestorCenso;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::ConferenciaCenso;

# #1030: a conferência do Censo da escola (só leitura do que o INEP publicou).
#   GET .../:cod_inep/censo → { escola, atual, anterior, avisos, matriculas,
#                               quantidades, infraestrutura, proximo_censo }
# Só a escola da conta (_gestor_inep_ok). Dado público: não depende da
# confirmação da conta pela rede.

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  my $out = eval { EduMaps::Model::ConferenciaCenso->escola($self->app->schema->storage->dbh, $self->param('cod_inep')) };
  unless ($out) { $self->app->log->error("GestorCenso: $@"); return $self->render(json => { error => 'Não foi possível carregar a conferência do Censo agora.' }, status => 500) }
  $self->render(json => $out);
}

1;
