package EduMaps::Controller::GestorAssessor;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Scalar::Util qw(blessed);
use EduMaps::Model::Assessor;

# #855/#856 (épico #854): o assessor do gestor da escola.
#   GET  .../:cod_inep/assessor                          → { versao, perfil, apontes }
#   PUT  .../:cod_inep/assessor/apontes/:id/desfecho     { motivo } → dispensar
#   POST .../:cod_inep/assessor/apontes/:id/acao         { plano_id, descricao?, prazo?, fonte_recurso?, natureza? }
#   POST .../:cod_inep/assessor/apontes/:id/necessidade  { descricao?, categoria? }
# Só a escola da conta (_gestor_inep_ok) e, numa escola de rede com conta de
# rede, só a conta confirmada pela rede (#897, _conta_confirmada_ok).

my $M = 'EduMaps::Model::Assessor';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _executar($self, $code, $status = 200) {
  my $out = eval { $code->() };
  if (my $err = $@) {
    return $self->render(json => { error => $err->{error} }, status => $err->{status}) if ref $err eq 'HASH';
    return $self->render(json => { error => $err->mensagem }, status => $err->status)
      if blessed $err && $err->isa('EduMaps::Roles::Business::Gestor::Planos::Erro');
    $self->app->log->error("GestorAssessor: $err");
    return $self->render(json => { error => 'Não foi possível ler o perfil da escola agora.' }, status => 500);
  }
  return $self->render(json => $out, status => $status);
}

sub _in($self) { my $in = $self->req->json; ref $in eq 'HASH' ? $in : {} }

sub mostrar($self) {
  return unless $self->_gestor_inep_ok && $self->_conta_confirmada_ok;   # #897
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} };
  $self->_executar(sub {
    my $out = $M->atualizar($self->_dbh, $self->param('cod_inep'), (defined $dias ? (saldo_parado_dias => $dias) : ()));
    $M->marcar_vistos($self->_dbh, [ map { $_->{id} } @{ $out->{apontes} } ]);   # #859
    $out;
  });
}

sub dispensar($self) {
  return unless $self->_gestor_inep_ok && $self->_conta_confirmada_ok;   # #897
  $self->_executar(sub {
    $M->dispensar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $self->param('id'), $self->_in->{motivo});
  });
}

sub virar_acao($self) {
  return unless $self->_gestor_inep_ok && $self->_conta_confirmada_ok;   # #897
  $self->_executar(sub {
    $M->virar_acao($self->_dbh, $self->model('Gestor'), $self->param('cod_inep'), $self->stash('gestor')->{id}, $self->param('id'), $self->_in);
  }, 201);
}

sub virar_necessidade($self) {
  return unless $self->_gestor_inep_ok && $self->_conta_confirmada_ok;   # #897
  $self->_executar(sub {
    $M->virar_necessidade($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $self->param('id'), $self->_in);
  }, 201);
}

1;
