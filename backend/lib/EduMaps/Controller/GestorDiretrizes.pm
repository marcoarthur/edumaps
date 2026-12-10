package EduMaps::Controller::GestorDiretrizes;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Scalar::Util qw(blessed);
use EduMaps::Model::Diretrizes::Consulta;

# #840 (épico #837): o painel "O que as normas dizem" na ação do plano.
# Sessão do gestor + posse do cod_inep (outra escola: 403).
#
#   GET  .../diretrizes/destinacoes?exercicio=AAAA   as destinações que a escola recebeu
#   POST .../diretrizes/consultas                    {acao, destinacao, exercicio} -> 202 {id}
#   GET  .../diretrizes/consultas/:id                a consulta (pendente, pronta ou erro)
#   PUT  .../diretrizes/consultas/:id/decisao        {decisao?, motivo?, acao_id?, reuniao_id?} (sem decisão: só liga)

my $C = 'EduMaps::Model::Diretrizes::Consulta';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _executar($self, $code, $status = 200) {
  my $out = eval { $code->() };
  if (my $err = $@) {
    return $self->render(json => { error => $err->mensagem }, status => $err->status)
      if blessed $err && $err->isa("${C}::Erro");
    $self->app->log->error("GestorDiretrizes: $err");
    return $self->render(json => { error => 'Não foi possível consultar as normas agora. Tente de novo.' }, status => 500);
  }
  return $self->render(json => $out, status => $status);
}

sub _exercicio($self) {
  my $ex = $self->param('exercicio') // (localtime)[5] + 1900;
  return $ex =~ /^\d{4}$/ && $ex >= 2000 && $ex <= 2100 ? $ex : undef;
}

sub destinacoes($self) {
  return unless $self->_gestor_inep_ok;
  my $ex = $self->_exercicio // return $self->render(json => { error => 'Exercício: um ano entre 2000 e 2100.' }, status => 400);
  $self->_executar(sub { $C->destinacoes($self->_dbh, $self->param('cod_inep'), $ex) });
}

sub criar($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  $self->_executar(sub {
    my $c = $C->criar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $in);
    $self->app->minion->enqueue(diretrizes_consultar => [ $c->{id} ] => { queue => 'analytics' });
    $c;
  }, 202);
}

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  my $c = $C->mostrar($self->_dbh, $self->param('cod_inep'), $self->param('id'))
    // return $self->render(json => { error => 'Consulta não encontrada nesta escola.' }, status => 404);
  $self->render(json => $c);
}

sub decidir($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  $self->_executar(sub {
    $C->decidir($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $self->param('id'), $in);
  });
}

1;
