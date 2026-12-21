package EduMaps::Controller::RedeWhatsapp;
use Mojo::Base 'EduMaps::Controller::Rede', -signatures;
use utf8;
use EduMaps::Model::WhatsAppRede;

# O WhatsApp da rede (#1032, fase 2).
#
# A rede (sessão com papel `rede`, under gestor#_require_rede):
#   GET    /api/rede/whatsapp          a conta (sem segredos), os modelos e o gasto
#                                      (?tp_dependencia&co_municipio se a conta tem mais de uma rede)
#   PUT    /api/rede/whatsapp          cadastra/altera a conta e os modelos
#   POST   /api/rede/whatsapp/testar   lê o número e os modelos na Meta
#   POST   /api/rede/whatsapp/ligar    {ligado: true|false}
#   DELETE /api/rede/whatsapp          remove a conta
# A administração (under admin):
#   GET  /api/admin/canais/whatsapp-redes                        as redes com conta
#   POST /api/admin/canais/whatsapp-redes/:tp/:mun/suspender     {motivo}
#   POST /api/admin/canais/whatsapp-redes/:tp/:mun/reativar
# A Meta (público; o verify_token da URL identifica a rede):
#   GET  /api/canais/whatsapp/webhook/:vt   desafio de verificação (hub.*)
#   POST /api/canais/whatsapp/webhook/:vt   status das mensagens (X-Hub-Signature-256)

sub _M { 'EduMaps::Model::WhatsAppRede' }
sub _db ($self) { $self->app->schema->storage->dbh }
sub _chave { $ENV{EDUMAPS_CONFIG_MASTER_KEY} }

sub _erro ($self, $status, $msg) { $self->render(json => { error => $msg }, status => $status) }

# A rede pedida (query ou corpo) entre as da conta.
sub _rede_pedida ($self, $in = {}) {
  my (undef, $redes) = $self->_redes_vinculo;
  my %q = (
    tp_dependencia => $in->{tp_dependencia} // $self->param('tp_dependencia'),
    co_municipio   => $in->{co_municipio}   // $self->param('co_municipio'),
  );
  delete $q{$_} for grep { !defined $q{$_} || $q{$_} !~ /^\d{1,7}$/ } keys %q;
  return ($self->_M->rede_da_conta(\%q, $redes), $redes);
}

sub _precos ($self) { $self->instantiate_model(model => 'Canal')->whatsapp_rede_precos }

sub ver ($self) {
  my ($rede, $redes) = $self->_rede_pedida;
  return $self->_erro(404, 'Esta conta não tem rede vinculada.') unless @$redes;
  return $self->render(json => { escolha => [ map { +{ tp_dependencia => $_->[0], co_municipio => $_->[1] } } @$redes ] })
    unless $rede;
  my $precos = $self->_precos;
  $self->render(json => {
    %{ $self->_M->conta($self->_db, $rede) },
    gasto  => $self->_M->gasto($self->_db, [$rede], $precos),
    redes  => [ map { +{ tp_dependencia => $_->[0], co_municipio => $_->[1] } } @$redes ],
  });
}

sub salvar ($self) {
  my $in = $self->req->json;
  return $self->_erro(400, 'Envie a conta em JSON.') unless ref $in eq 'HASH';
  my ($rede) = $self->_rede_pedida($in);
  return $self->_erro(404, 'Rede não encontrada nesta conta.') unless $rede;
  return $self->_erro(503, 'A chave mestra do servidor não está configurada; não é possível guardar o token.')
    unless defined _chave() && length _chave();
  my ($ok, $msg) = $self->_M->salvar($self->_db, $self->stash('gestor')->{id}, $rede, $in, _chave());
  return $self->_erro(400, $msg) unless $ok;
  $self->render(json => $self->_M->conta($self->_db, $rede));
}

sub testar ($self) {
  my ($rede) = $self->_rede_pedida($self->req->json // {});
  return $self->_erro(404, 'Rede não encontrada nesta conta.') unless $rede;
  my ($conta, $err) = $self->_M->testar($self->_db, $rede, _chave(),
    ($self->app->config->{whatsapp_graph_class} ? (graph_class => $self->app->config->{whatsapp_graph_class}) : ()));
  return $self->_erro(@$err) unless $conta;
  $self->render(json => $conta);
}

sub ligar ($self) {
  my $in = $self->req->json // {};
  my ($rede) = $self->_rede_pedida($in);
  return $self->_erro(404, 'Rede não encontrada nesta conta.') unless $rede;
  my ($ok, $err) = $self->_M->ligar($self->_db, $rede, $in->{ligado} ? 1 : 0);
  return $self->_erro(@$err) unless $ok;
  $self->render(json => $self->_M->conta($self->_db, $rede));
}

sub remover ($self) {
  my ($rede) = $self->_rede_pedida;
  return $self->_erro(404, 'Rede não encontrada nesta conta.') unless $rede;
  return $self->_erro(404, 'Esta rede não tem conta do WhatsApp.') unless $self->_M->remover($self->_db, $rede);
  $self->render(json => { ok => 1 });
}

# --- administração -----------------------------------------------------------

sub admin_lista ($self) {
  $self->render(json => { redes => $self->_M->admin_lista($self->_db), precos => $self->_precos });
}

sub admin_suspender ($self) {
  my ($ok, $err) = $self->_M->suspender($self->_db, [ $self->param('tp') + 0, $self->param('mun') + 0 ],
                                        ($self->req->json // {})->{motivo});
  return $self->_erro(@$err) unless $ok;
  $self->render(json => { ok => 1 });
}

sub admin_reativar ($self) {
  my ($ok, $err) = $self->_M->reativar($self->_db, [ $self->param('tp') + 0, $self->param('mun') + 0 ]);
  return $self->_erro(@$err) unless $ok;
  $self->render(json => { ok => 1 });
}

# --- webhook da Meta ---------------------------------------------------------

sub webhook_verificar ($self) {
  my $conta = $self->_M->por_verify_token($self->_db, $self->param('vt'));
  return $self->_erro(404, 'Não encontrado.') unless $conta;
  return $self->_erro(403, 'Verificação recusada.')
    unless ($self->param('hub.mode') // '') eq 'subscribe'
        && ($self->param('hub.verify_token') // '') eq $conta->{verify_token};
  my $ch = $self->param('hub.challenge') // '';
  return $self->_erro(400, 'Desafio inválido.') unless $ch =~ /^[A-Za-z0-9_-]{1,200}$/;
  $self->render(text => $ch);
}

sub webhook ($self) {
  my $conta = $self->_M->por_verify_token($self->_db, $self->param('vt'));
  return $self->_erro(404, 'Não encontrado.') unless $conta;
  my $ok = eval {
    $self->_M->assinatura_ok($self->_db, $conta, $self->req->body,
                             $self->req->headers->header('X-Hub-Signature-256'), _chave());
  };
  return $self->_erro(401, 'Assinatura inválida.') unless $ok;
  my $n = eval { $self->_M->registrar_status($self->_db, $conta, $self->req->json) };
  $self->app->log->error("WhatsApp da rede, webhook: $@") unless defined $n;
  $self->render(json => { ok => 1 });
}

1;
