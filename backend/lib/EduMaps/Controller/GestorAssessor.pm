package EduMaps::Controller::GestorAssessor;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::Assessor;

# #855 (épico #854): o assessor do gestor da escola.
#   GET .../:cod_inep/assessor  → { versao, perfil, apontes }
# Lê o perfil, dispara as regras (assessor-vN) e grava o rastro dos apontes.
# Só a escola da conta (_gestor_inep_ok). A tela é da #856.

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} };
  my $out = eval {
    EduMaps::Model::Assessor->atualizar($self->app->schema->storage->dbh, $self->param('cod_inep'),
      (defined $dias ? (saldo_parado_dias => $dias) : ()));
  };
  if (my $err = $@) {
    $self->app->log->error("GestorAssessor: $err");
    return $self->render(json => { error => 'Não foi possível ler o perfil da escola agora.' }, status => 500);
  }
  $self->render(json => $out);
}

1;
