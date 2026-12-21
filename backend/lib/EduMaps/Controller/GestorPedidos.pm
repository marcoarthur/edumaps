package EduMaps::Controller::GestorPedidos;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::PedidosRede;

# #1031 (rodada OP, OP-05): os pedidos da rede à escola.
#   GET  .../:cod_inep/pedidos                → { confirmada, hoje, resumo, pedidos }
#   POST .../:cod_inep/pedidos/:id/responder  { resposta, documento_id? }
# Só a conta confirmada pela rede (#897; decisão do developer, 21/12/2026):
# a não confirmada vê quantos pedidos abertos há e o recado, sem o conteúdo.

my $M = 'EduMaps::Model::PedidosRede';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _confirmada($self) {
  my $conf = $self->instantiate_model(model => 'Pesquisa')->gestor_confirmacao($self->stash('gestor'));
  return !$conf->{exigida} || $conf->{situacao} eq 'confirmada';
}

sub lista($self) {
  return unless $self->_gestor_inep_ok;
  my $out = $M->escola($self->_dbh, $self->param('cod_inep'));
  return $self->render(json => { confirmada => 1, %$out }) if $self->_confirmada;
  my $abertos = grep { $_->{situacao} =~ /^(pendente|atrasado)$/ } @{ $out->{pedidos} };
  $self->render(json => { confirmada => 0, hoje => $out->{hoje}, abertos => 0 + $abertos, resumo => undef, pedidos => [] });
}

sub responder($self) {
  return unless $self->_gestor_inep_ok;
  return $self->render(json => { error => 'Os pedidos da rede são respondidos pela conta confirmada pela rede.' }, status => 403)
    unless $self->_confirmada;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Envie a resposta em JSON.' }, status => 400) unless ref $in eq 'HASH';
  my ($ok, $err) = $M->responder($self->_dbh, $self->stash('gestor')->{id}, $self->param('cod_inep'), $self->param('id'), $in);
  return $self->render(json => { error => $err->[1] }, status => $err->[0]) unless $ok;
  $self->render(json => { ok => 1 });
}

1;
