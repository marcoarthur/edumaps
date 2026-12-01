package EduMaps::Controller::GestorPdde;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::UexEscola;

# #714 (épico #712): a UEx da escola no painel do gestor.
# Sessão do gestor (gestor#_require_gestor) + posse do cod_inep: outra
# escola recebe 403.
#
#   GET .../pdde/uex                     a ligação que vale, a sugestão e o histórico
#   GET .../pdde/uex/alternativas?q=     as UEx do município, por nome ou CNPJ
#   PUT .../pdde/uex                     { cnpj_uex } ou { sem_uex: true }

my $M = 'EduMaps::Model::UexEscola';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => $M->da_escola($self->_dbh, $self->param('cod_inep')));
}

sub alternativas($self) {
  return unless $self->_gestor_inep_ok;
  my $q = $self->param('q') // '';
  $q = substr($q, 0, 100);
  $self->render(json => { uex => $M->alternativas($self->_dbh, $self->param('cod_inep'), $q) });
}

sub confirmar($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  my $out = eval { $M->confirmar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $in) };
  if (my $err = $@) {
    return $self->render(json => { error => $err->{error} }, status => $err->{status}) if ref $err eq 'HASH';
    $self->app->log->error("GestorPdde: $err");
    return $self->render(json => { error => 'Não foi possível salvar. Tente novamente.' }, status => 500);
  }
  $self->render(json => $out);
}

1;
