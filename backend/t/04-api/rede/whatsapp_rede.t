# t/04-api/rede/whatsapp_rede.t
# #1032 (rodada OP, OP-06), fase 2: o WhatsApp da rede nas listas da escola.
# A rede cadastra a própria conta da Meta (o token e o segredo cifrados, nunca
# devolvidos), testa a conexão (o número e os modelos), liga; a escola da rede
# envia por modelo aprovado só a quem confirmou o telefone; o webhook de
# status (assinado) diz o que foi cobrado; o gasto é a contagem × o preço do
# Painel (sem preço, só a contagem). O admin suspende a rede.
# Graph API falsa: nenhuma mensagem sai para a Meta.
use lib qw(t/lib lib);
use Imports;
use ConfigSnapshot;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Digest::SHA qw(sha256_hex hmac_sha256_hex);
use Mojo::JSON qw(encode_json);
use EduMaps::Model::WhatsAppRede;

{
  package WhatsAppRedeTest::Graph;
  use Mojo::Base -base, -signatures;
  our (@ENVIADOS, $N);
  has 'token';
  our %MODELOS = (
    convite_reuniao => { ok => 1, encontrado => 1, situacao => 'APPROVED', categoria => 'UTILITY', parametros => 4,
                         corpo => 'A escola {{1}} convida para a reunião: {{2}}, {{3}}. Para sair da lista: {{4}}' },
    aviso_pesquisa  => { ok => 1, encontrado => 1, situacao => 'PENDING', categoria => 'MARKETING', parametros => 3,
                         corpo => '{{1}}: responda a pesquisa {{2}}. Sair: {{3}}' },
  );
  sub numero ($self, $id) {
    return { ok => 0, error => 'Meta: Invalid OAuth access token' } if $self->token =~ /ERRADO/;
    return { ok => 1, numero => '+55 61 99999-0000', nome => 'Secretaria' };
  }
  sub modelo ($self, $waba, $nome, $idioma) { $MODELOS{$nome} // { ok => 1, encontrado => 0 } }
  sub enviar_modelo ($self, $pnid, $to, $nome, $idioma, $params) {
    push @ENVIADOS, { to => $to, nome => $nome, params => $params, pnid => $pnid, token => $self->token };
    return $to =~ /0003$/ ? { ok => 0, error => 'Meta: (#131026) Message undeliverable' }
                          : { ok => 1, mensagem_id => 'wamid.T' . ++$N };
  }
}

$ENV{EDUMAPS_CONFIG_MASTER_KEY} = 'chave-mestra-de-teste-12345';   # só de teste
my $t = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
ConfigSnapshot::guardar($dbh, q{%});
$t->app->log->level($ENV{WA_LOG} // 'fatal');
skip_all('clean.rede_whatsapp_contas ausente (migrations não aplicadas)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.rede_whatsapp_contas') IS NOT NULL});
$t->app->config->{whatsapp_graph_class} = 'WhatsAppRedeTest::Graph';

my $W      = 'EduMaps::Model::WhatsAppRede';
my $M      = $t->app->model('Canal');
my $MUN    = 9910321;
my $OUT    = 9910322;
my $A      = '60104101';   # escola da rede com WhatsApp
my $B      = '60104102';   # escola de outra rede (e a conta admin)
my $P      = sprintf '%04d', $$ % 10000;
my $EA     = "wa.a.$P\@edumaps.test";
my $EADM   = "wa.adm.$P\@edumaps.test";
my $REDE   = "wa.rede.$P\@edumaps.test";
my $SENHA  = 'senha123';
my $SECRET = $t->app->secrets->[0];
my $TOKEN  = "EAAG-token-de-teste-$P-0123456789";
my $APPSEC = "segredo-do-app-de-teste-$P";

my $limpar = sub {
  $dbh->do('DELETE FROM clean.rede_whatsapp_contas WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  for my $i ($A, $B) {
    $dbh->do('DELETE FROM clean.canal_envios WHERE cod_inep = ?', {}, $i);
    $dbh->do(q{DELETE FROM clean.canal_optouts o USING clean.canal_listas l WHERE o.lista_id = l.id AND l.cod_inep = ?}, {}, $i);
    $dbh->do(q{DELETE FROM clean.canal_lista_membros m USING clean.canal_listas l WHERE m.lista_id = l.id AND l.cod_inep = ?}, {}, $i);
    $dbh->do('DELETE FROM clean.canal_listas WHERE cod_inep = ?', {}, $i);
    $dbh->do('DELETE FROM clean.contatos WHERE cod_inep = ?', {}, $i);
    $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ?', {}, $i);
  }
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?, ?)', {}, $EA, $EADM, $REDE);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2005, ?, ?, 3, ?, 'Vila 1032', 'ZZ', 1)});
$censo->execute($A, 'Escola Zap', $MUN);
$censo->execute($B, 'Escola de Outra Rede', $OUT);
$dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, 'Escola Zap'), (?, 'Escola de Outra Rede')}, {}, $A, $B);

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestora Zap', email => $EA, senha => $SENHA })->status_is(200);
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $B, nome => 'Admin', email => $EADM, senha => $SENHA })->status_is(200);
$dbh->do(q{UPDATE clean.gestores SET access_role = 'admin' WHERE email = ?}, {}, $EADM);
my $pm = $t->app->model('Pesquisa');
my $cr = $pm->rede_conta_criar(undef, { nome => 'Rede Zap', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($cr->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $cr->{conta}{id}, 3, $MUN);
my $tok = sub ($e) { $t->post_ok('/api/gestor/login', json => { email => $e, senha => $SENHA })->tx->res->json->{token} };
my $HA = { Authorization => 'Bearer ' . $tok->($EA) };
my $HR = { Authorization => 'Bearer ' . $tok->($REDE) };
my $HX = { Authorization => 'Bearer ' . $tok->($EADM) };
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EA);

# a lista da escola A: 1 e 2 confirmaram o telefone (formatos diferentes),
# 3 confirmou mas a Meta recusa, 4 não confirmou, 5 só tem e-mail, 6 saiu do WhatsApp
my $lista = $M->criar_lista(cod_inep => $A, gestor_id => $gid, nome => 'Pais do 5º', coleta => 'telefone')->{id};
for my $m ([1, '(61) 98888-0001', 1], [2, '5561988880002', 1], [3, '61 98888-0003', 1], [4, '61988880004', 0],
           [5, undef, 1], [6, '61988880006', 1]) {
  my ($i, $tel, $conf) = @$m;
  my ($cid) = $dbh->selectrow_array(
    'INSERT INTO clean.contatos (cod_inep, gestor_id, nome, email, telefone) VALUES (?, ?, ?, ?, ?) RETURNING id',
    {}, $A, $gid, "Pessoa $i", "p$i.$P\@exemplo.org", $tel);
  $dbh->do(q{INSERT INTO clean.canal_lista_membros (lista_id, contato_id, origem, confirmado_em, confirmado_via)
             VALUES (?, ?, 'manual', CASE WHEN ? THEN now() END, CASE WHEN ? THEN 'whatsapp' END)}, {}, $lista, $cid, $conf, $conf);
}
$dbh->do(q{INSERT INTO clean.canal_optouts (lista_id, canal, email_hash) VALUES (?, 'whatsapp', ?)}, {}, $lista, sha256_hex('wa:5561988880006'));

my $cfg = sub ($k, $v) { $M->config_put("canais.$k", $v, 'teste') };

subtest 'a conta: só a rede, e o token não volta' => sub {
  $t->get_ok('/api/rede/whatsapp')->status_is(401);
  $t->get_ok('/api/rede/whatsapp', $HA)->status_is(403);
  $t->get_ok('/api/rede/whatsapp', $HR)->status_is(200)->json_is('/configurada' => 0)->json_is('/ligado' => 0);
  $t->put_ok('/api/rede/whatsapp', $HR, json => { waba_id => '123', phone_number_id => '1234567' })
    ->status_is(400)->json_like('/error' => qr/WABA/);
  $t->put_ok('/api/rede/whatsapp', $HR, json => { waba_id => '9876543210', phone_number_id => '1234567' })
    ->status_is(400)->json_like('/error' => qr/token/);
  $t->put_ok('/api/rede/whatsapp', $HR, json => {
    waba_id => '9876543210', phone_number_id => '1234567', token => $TOKEN, app_secret => $APPSEC,
    modelos => { reuniao => { nome => 'convite_reuniao' }, pesquisa => { nome => 'aviso_pesquisa' }, prazo => { nome => 'Ruim!' } } })
    ->status_is(400)->json_like('/error' => qr/Lembrete de prazo/);
  $t->put_ok('/api/rede/whatsapp', $HR, json => {
    waba_id => '9876543210', phone_number_id => '1234567', token => $TOKEN, app_secret => $APPSEC,
    modelos => { reuniao => { nome => 'convite_reuniao' }, pesquisa => { nome => 'aviso_pesquisa' } } })
    ->status_is(200)->json_is('/configurada' => 1)->json_is('/token_definido' => 1)->json_is('/ligado' => 0);
  my $body = $t->tx->res->body;
  unlike $body, qr/\Q$TOKEN\E|\Q$APPSEC\E/, 'nem o token nem o segredo na resposta';
  like $t->tx->res->json->{webhook_caminho}, qr{^/api/canais/whatsapp/webhook/[0-9a-f]{48}$}, 'o endereço do webhook';
  my $c = $dbh->selectrow_hashref('SELECT * FROM clean.rede_whatsapp_contas WHERE co_municipio = ?', {}, $MUN);
  unlike $c->{token_cifrado}, qr/\Q$TOKEN\E/, 'o token fica cifrado';
  is scalar $dbh->selectrow_array(q{SELECT pgp_sym_decrypt(decode(?, 'hex'), ?)}, {}, $c->{token_cifrado}, $ENV{EDUMAPS_CONFIG_MASTER_KEY}),
     $TOKEN, 'e só a chave mestra o abre';
  $t->put_ok('/api/rede/whatsapp', $HR, json => { waba_id => '9876543210' })->status_is(200, 'alterar sem reenviar o token');
};

subtest 'testar e ligar' => sub {
  $t->post_ok('/api/rede/whatsapp/ligar', $HR, json => { ligado => \1 })->status_is(409)->json_like('/error' => qr/Teste a conex/);
  $t->post_ok('/api/rede/whatsapp/testar', $HR)->status_is(200)
    ->json_is('/numero_exibicao' => '+55 61 99999-0000')
    ->json_is('/modelos/0/tipo' => 'reuniao')->json_is('/modelos/0/situacao' => 'APPROVED')->json_is('/modelos/0/usavel' => 1)
    ->json_is('/modelos/1/situacao' => 'PENDING')->json_is('/modelos/1/usavel' => 0)
    ->json_is('/modelos/2/nome' => undef);
  $t->post_ok('/api/rede/whatsapp/ligar', $HR, json => { ligado => \1 })->status_is(200)->json_is('/ligado' => 1);
};

subtest 'a escola: o WhatsApp só aparece para a escola da rede' => sub {
  my $l = $M->envio_limites($A)->{whatsapp};
  ok $l->{disponivel}, 'disponível na escola A';
  is [ map { $_->{tipo} } @{ $l->{modelos} } ], ['reuniao'], 'só o modelo aprovado';
  is $l->{modelos}[0]{campos}, 2, 'a escola preenche dois campos';
  is $M->envio_limites($B)->{whatsapp}, undef, 'a escola de outra rede nem vê a opção';
};

my $e;
subtest 'o rascunho pelo modelo e a prévia com o gasto' => sub {
  my %b = (cod_inep => $A, gestor_id => $gid, alvo_tipo => 'lista', alvo_id => $lista, canal => 'whatsapp',
           operacao => 'convite', assunto => 'Reunião de pais');
  is $M->envio_criar(%b, modelo_tipo => 'pesquisa', modelo_campos => ['x'])->{status}, 400, 'modelo não aprovado';
  like $M->envio_criar(%b, modelo_tipo => 'reuniao', modelo_campos => ['quinta, 19h'])->{error}, qr/2 campo/, 'faltou um campo';
  $e = $M->envio_criar(%b, modelo_tipo => 'reuniao', modelo_campos => ['quinta, 19h', 'no pátio']);
  is $e->{canal}, 'whatsapp', 'criado';
  is $e->{modelo_campos}, ['quinta, 19h', 'no pátio'], 'os campos guardados';
  is $e->{corpo}, 'A escola Escola Zap convida para a reunião: quinta, 19h, no pátio. Para sair da lista: [link para sair da lista]',
     'o corpo é o modelo preenchido';
  my $p = $M->envio_previa($A, $e->{id});
  is { %{ $p->{estimativa} }{qw(destinatarios ignorados_optout sem_canal)} }, { destinatarios => 3, ignorados_optout => 1, sem_canal => 2 },
     '1, 2 e 3; a 6 saiu; a 4 não confirmou e a 5 não tem telefone';
  is $p->{estimativa}{custo}{estimativa}, undef, 'sem preço no Painel, sem valor';
  $cfg->('whatsapp_rede.preco_utility', '0,05');
  is $M->envio_previa($A, $e->{id})->{estimativa}{custo}, { categoria => 'utility', preco => 0.05, estimativa => 0.15 },
     'com o preço: 3 × R$ 0,05';
  like $p->{texto}, qr{reunião: quinta, 19h, no pátio\. Para sair da lista: .*/privacidade/sair/EXEMPLO}, 'a prévia com o link';
  is $M->envio_teste(cod_inep => $A, id => $e->{id}, gestor_id => $gid)->{motivo}, 'teste_so_email', 'sem teste no WhatsApp';
};

subtest 'o disparo e o lote pela conta da rede' => sub {
  is $M->envio_disparar(cod_inep => $A, id => $e->{id}, secret => $SECRET)->{status}, 'enviando', 'disparado';
  is $dbh->selectcol_arrayref(q{SELECT telefone FROM clean.canal_envio_destinatarios WHERE envio_id = ? AND status = 'pendente' ORDER BY 1}, {}, $e->{id}),
     [qw(5561988880001 5561988880002 5561988880003)], 'os telefones, no formato da Meta';
  @WhatsAppRedeTest::Graph::ENVIADOS = ();
  $WhatsAppRedeTest::Graph::N = 0;
  my $r = $M->envio_processar_lote($e->{id}, secret => $SECRET, graph_class => 'WhatsAppRedeTest::Graph');
  is $r->{fim}, 'concluido', 'concluído';
  my $env = \@WhatsAppRedeTest::Graph::ENVIADOS;
  is scalar @$env, 3, 'três tentativas';
  is $env->[0]{nome}, 'convite_reuniao', 'pelo modelo da rede';
  is $env->[0]{token}, $TOKEN, 'com o token da rede';
  is $env->[0]{pnid}, '1234567', 'pelo número da rede';
  is [ @{ $env->[0]{params} }[0 .. 2] ], ['Escola Zap', 'quinta, 19h', 'no pátio'], 'a escola e os campos';
  like $env->[0]{params}[3], qr{/privacidade/sair/[0-9a-f]{32}$}, 'o link de saída por último';
  my $d = $M->envio_detalhe($A, $e->{id});
  is [ @{ $d->{contadores} }{qw(enviados falhas)} ], [2, 1], 'a recusa da Meta é falha';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.canal_envio_destinatarios WHERE envio_id = ? AND telefone IS NOT NULL', {}, $e->{id}),
     0, 'o telefone some ao concluir';
  is $dbh->selectcol_arrayref(q{SELECT wa_mensagem_id FROM clean.canal_envio_destinatarios WHERE envio_id = ? AND wa_mensagem_id IS NOT NULL ORDER BY 1}, {}, $e->{id}),
     ['wamid.T1', 'wamid.T2'], 'o id da Meta fica (para o status e o gasto)';
  ok !grep({ defined $_->{email} } @{ $M->envio_destinatarios($A, $e->{id})->{items} }), 'sem endereço na lista';
};

subtest 'o webhook: verificação, assinatura e o que foi cobrado' => sub {
  my $c = $dbh->selectrow_hashref('SELECT * FROM clean.rede_whatsapp_contas WHERE co_municipio = ?', {}, $MUN);
  my $url = "/api/canais/whatsapp/webhook/$c->{verify_token}";
  $t->get_ok("$url?hub.mode=subscribe&hub.verify_token=$c->{verify_token}&hub.challenge=1158201444")
    ->status_is(200)->content_is('1158201444');
  $t->get_ok("$url?hub.mode=subscribe&hub.verify_token=outro&hub.challenge=1")->status_is(403);
  $t->get_ok('/api/canais/whatsapp/webhook/' . ('0' x 48))->status_is(404);
  my $payload = encode_json({ object => 'whatsapp_business_account', entry => [ { changes => [
    { field => 'messages', value => { metadata => { phone_number_id => '1234567' }, statuses => [
      { id => 'wamid.T1', status => 'sent', pricing => { billable => \1, category => 'utility' } },
      { id => 'wamid.T1', status => 'delivered' },
      { id => 'wamid.T2', status => 'sent', pricing => { billable => \0, category => 'utility' } } ] } },
    { field => 'messages', value => { metadata => { phone_number_id => '999' }, statuses => [
      { id => 'wamid.T2', status => 'read', pricing => { billable => \1, category => 'marketing' } } ] } } ] } ] });
  $t->post_ok($url, { 'Content-Type' => 'application/json', 'X-Hub-Signature-256' => 'sha256=' . ('a' x 64) } => $payload)->status_is(401);
  $t->post_ok($url, { 'Content-Type' => 'application/json', 'X-Hub-Signature-256' => 'sha256=' . hmac_sha256_hex($payload, $APPSEC) } => $payload)
    ->status_is(200);
  my $st = $dbh->selectall_hashref(q{SELECT wa_mensagem_id, wa_situacao, wa_cobrada, wa_categoria FROM clean.canal_envio_destinatarios
                                      WHERE envio_id = ? AND wa_mensagem_id IS NOT NULL}, 'wa_mensagem_id', {}, $e->{id});
  is [ @{ $st->{'wamid.T1'} }{qw(wa_situacao wa_cobrada wa_categoria)} ], ['delivered', 1, 'utility'], 'T1 entregue e cobrada';
  is [ @{ $st->{'wamid.T2'} }{qw(wa_situacao wa_cobrada)} ], ['sent', 0], 'T2 não cobrada; o número de outra conta não mexe';
};

subtest 'o gasto da rede' => sub {
  $t->get_ok('/api/rede/whatsapp', $HR)->status_is(200)
    ->json_is('/gasto/meses/0/cobradas' => 1)->json_is('/gasto/meses/0/estimativa' => 0.05)
    ->json_is('/gasto/meses/0/escolas/0/cod_inep' => $A + 0)->json_is('/gasto/meses/0/escolas/0/escola' => 'Escola Zap');
  $dbh->do(q{DELETE FROM app_config.items WHERE key = 'canais.whatsapp_rede.preco_utility'});
  $t->get_ok('/api/rede/whatsapp', $HR)->status_is(200)
    ->json_is('/gasto/meses/0/cobradas' => 1)->json_is('/gasto/meses/0/estimativa' => undef)->json_is('/gasto/meses/0/sem_preco' => 1);
};

subtest 'a saída é do WhatsApp' => sub {
  my ($did) = $dbh->selectrow_array(q{SELECT id FROM clean.canal_envio_destinatarios WHERE envio_id = ? AND wa_mensagem_id = 'wamid.T2'}, {}, $e->{id});
  my $tk = $M->envio_token_saida($did, $SECRET);
  $t->get_ok("/api/canais/sair/$tk")->status_is(200)->json_is('/canal' => 'whatsapp');
  is $M->sair_por_token($tk)->{ja_saiu}, 0, 'saiu';
  is $dbh->selectrow_array(q{SELECT canal FROM clean.canal_optouts WHERE lista_id = ? AND email_hash = ?}, {}, $lista, sha256_hex('wa:5561988880002')),
     'whatsapp', 'gravada no canal do envio';
};

subtest 'a administração suspende a rede' => sub {
  $t->get_ok('/api/admin/canais/whatsapp-redes', $HA)->status_is(403);
  $t->get_ok('/api/admin/canais/whatsapp-redes', $HX)->status_is(200);
  ok grep({ $_->{co_municipio} == $MUN } @{ $t->tx->res->json->{redes} }), 'a rede na lista';
  $t->post_ok("/api/admin/canais/whatsapp-redes/3/$MUN/suspender", $HX, json => { motivo => '' })->status_is(400);
  $t->post_ok("/api/admin/canais/whatsapp-redes/3/$MUN/suspender", $HX, json => { motivo => 'Reclamação de spam.' })->status_is(200);
  is $M->envio_limites($A)->{whatsapp}{motivo}, 'suspenso', 'a escola vê suspenso';
  my $e2 = $M->envio_criar(cod_inep => $A, gestor_id => $gid, alvo_tipo => 'lista', alvo_id => $lista, canal => 'whatsapp',
                           operacao => 'convite', assunto => 'x', modelo_tipo => 'reuniao', modelo_campos => ['a', 'b']);
  is $e2->{status}, 'rascunho', 'o rascunho continua possível (como no e-mail)';
  is $M->envio_disparar(cod_inep => $A, id => $e2->{id}, secret => $SECRET)->{motivo}, 'whatsapp_indisponivel', 'mas não sai';
  $t->post_ok('/api/rede/whatsapp/ligar', $HR, json => { ligado => \1 })->status_is(409)->json_like('/error' => qr/suspendeu/);
  $t->post_ok("/api/admin/canais/whatsapp-redes/3/$MUN/reativar", $HX)->status_is(200);
  $t->post_ok('/api/rede/whatsapp/ligar', $HR, json => { ligado => \1 })->status_is(200)->json_is('/ligado' => 1);
};

subtest 'credencial nova desliga até testar de novo; remover' => sub {
  $t->put_ok('/api/rede/whatsapp', $HR, json => { token => "EAAG-token-ERRADO-$P-0123456789" })
    ->status_is(200)->json_is('/ligado' => 0)->json_is('/verificado_em' => undef);
  $t->post_ok('/api/rede/whatsapp/testar', $HR)->status_is(502)->json_like('/error' => qr/Invalid OAuth/);
  unlike $t->tx->res->body, qr/ERRADO/, 'o token não aparece no erro';
  $t->delete_ok('/api/rede/whatsapp', $HR)->status_is(200);
  $t->get_ok('/api/rede/whatsapp', $HR)->status_is(200)->json_is('/configurada' => 0);
  is $M->envio_limites($A)->{whatsapp}, undef, 'a escola deixa de ver';
};

done_testing;
