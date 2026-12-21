package EduMaps::Controller::GestorCalendario;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Encode ();
use EduMaps::Model::Calendario;

# #1029: o calendário da escola (só leitura; junta os prazos que já existem).
#   GET .../:cod_inep/calendario?de=&ate=   → { hoje, de, ate, atrasados, itens, resumo }
#   GET .../:cod_inep/calendario/ics?de=&ate= → text/calendar (baixar para a agenda)
# Só a escola da conta (_gestor_inep_ok). Os apontes do assessor entram só
# para a conta confirmada pela rede (#897).

my $M = 'EduMaps::Model::Calendario';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _dados($self, $de, $ate) {
  my ($p, $erro) = $M->periodo($self->_dbh, $de, $ate);
  return (undef, $erro) unless $p;
  my $conf = $self->instantiate_model(model => 'Pesquisa')->gestor_confirmacao($self->stash('gestor'));
  my $sem = $conf->{exigida} && $conf->{situacao} ne 'confirmada';
  return ($M->escola($self->_dbh, $self->param('cod_inep'), $p, sem_apontes => $sem));
}

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  my ($out, $erro) = eval { $self->_dados($self->param('de'), $self->param('ate')) };
  if ($@) { $self->app->log->error("GestorCalendario: $@"); return $self->render(json => { error => 'Não foi possível carregar o calendário agora.' }, status => 500) }
  return $self->render(json => { error => $erro }, status => 400) unless $out;
  $self->render(json => $out);
}

sub ics($self) {
  return unless $self->_gestor_inep_ok;
  # o padrão do arquivo: de 30 dias atrás a um ano adiante
  my ($p0) = $M->periodo($self->_dbh);
  my ($de, $ate) = ($self->param('de'), $self->param('ate'));
  unless ($de || $ate) {
    ($de, $ate) = $self->_dbh->selectrow_array('SELECT (?::date - 30)::text, (?::date + 365)::text', undef, ($p0->{hoje}) x 2);
  }
  my ($out, $erro) = eval { $self->_dados($de, $ate) };
  if ($@) { $self->app->log->error("GestorCalendario: $@"); return $self->render(json => { error => 'Não foi possível carregar o calendário agora.' }, status => 500) }
  return $self->render(json => { error => $erro }, status => 400) unless $out;
  $self->_responder_ics($M, "EduMaps: " . ($out->{escola}{nome} // 'a escola'), [ @{ $out->{atrasados} }, @{ $out->{itens} } ],
    'calendario-' . $self->param('cod_inep') . '.ics', '-' . $self->param('cod_inep'));
}

1;
