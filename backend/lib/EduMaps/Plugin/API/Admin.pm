package EduMaps::Plugin::API::Admin;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;

# Rotas administrativas da plataforma (Painel de Configuração). Exige sessão
# de gestor com papel admin (Bearer — under com gestor#_require_admin).

has admin_path => '/api/admin';

sub register ($self, $app, @args) {
  my $key_re = [ key => qr/[a-z0-9_.]+/ ];

  my $auth = $app->routes->under($self->admin_path)->to('gestor#_require_admin');

  # /config/tree antes de /config/:key para não colidir na especificidade.
  $auth->get('/config/tree')->to('admin#config_tree')->name('admin_config_tree');
  # #887: a ajuda do painel, item a item (só admin).
  $auth->get('/config/ajuda')->to('admin#config_ajuda')->name('admin_config_ajuda');
  $auth->get('/config/:key' => $key_re)->to('admin#config_show')->name('admin_config_show');
  $auth->put('/config/:key' => $key_re)->to('admin#config_update')->name('admin_config_update');
  $auth->post('/config/:key/validate' => $key_re)->to('admin#config_validate')->name('admin_config_validate');

  # #869: as janelas de adesão nacionais aos programas do PDDE.
  $auth->get('/adesoes')->to('admin#adesoes')->name('admin_adesoes');
  $auth->post('/adesoes')->to('admin#adesao_criar')->name('admin_adesao_criar');
  $auth->delete('/adesoes/:id' => [ id => qr/\d{1,18}/ ])->to('admin#adesao_remover')->name('admin_adesao_remover');

  # #993: a trilha de formação em gestão, as ofertas nacionais e de UF.
  $auth->get('/formacoes')->to('admin#formacoes')->name('admin_formacoes');
  $auth->post('/formacoes')->to('admin#formacao_criar')->name('admin_formacao_criar');
  $auth->put('/formacoes/:id' => [ id => qr/\d{1,18}/ ])->to('admin#formacao_editar')->name('admin_formacao_editar');
  $auth->delete('/formacoes/:id' => [ id => qr/\d{1,18}/ ])->to('admin#formacao_remover')->name('admin_formacao_remover');

  # Bot Telegram: envio de mensagem de teste (Fase 1B — #183).
  $auth->post('/bot/telegram/test')->to('admin#bot_telegram_test')->name('admin_bot_telegram_test');

  # Bot PÚBLICO do Telegram (confirmação de posse nas listas com QR, #212):
  # status do recebimento, registro/remoção do webhook e início do polling.
  $auth->get('/canais/telegram/status')
    ->to('admin#telegram_publico_status')->name('admin_telegram_publico_status');
  $auth->post('/canais/telegram/webhook')
    ->to('admin#telegram_publico_webhook_set')->name('admin_telegram_publico_webhook_set');
  $auth->delete('/canais/telegram/webhook')
    ->to('admin#telegram_publico_webhook_delete')->name('admin_telegram_publico_webhook_delete');
  $auth->post('/canais/telegram/polling')
    ->to('admin#telegram_publico_polling')->name('admin_telegram_publico_polling');

  # Retenção (LGPD) dos dados das listas com QR (#214, RF-207): prazos,
  # última execução e execução avulsa da task `canais_retencao`.
  $auth->get('/canais/retencao')
    ->to('admin#canais_retencao_status')->name('admin_canais_retencao_status');
  $auth->post('/canais/retencao/executar')
    ->to('admin#canais_retencao_executar')->name('admin_canais_retencao_executar');

  # Envio por e-mail para listas (#216, onda 2, RF-304): volume por escola,
  # suspensão e reativação (retoma os envios suspensos).
  $auth->get('/canais/envios')
    ->to('admin#canais_envios_painel')->name('admin_canais_envios_painel');
  $auth->post('/canais/envios/suspensoes')
    ->to('admin#canais_envios_suspender')->name('admin_canais_envios_suspender');
  $auth->post('/canais/envios/suspensoes/:cod_inep/reativar' => [ cod_inep => qr/\d+/ ])
    ->to('admin#canais_envios_reativar')->name('admin_canais_envios_reativar');

  # O WhatsApp das redes (#1032, fase 2): as contas, suspender e reativar.
  my $rwa = [ tp => qr/\d{1,2}/, mun => qr/\d{1,7}/ ];
  $auth->get('/canais/whatsapp-redes')
    ->to('rede_whatsapp#admin_lista')->name('admin_whatsapp_redes');
  $auth->post('/canais/whatsapp-redes/:tp/:mun/suspender' => $rwa)
    ->to('rede_whatsapp#admin_suspender')->name('admin_whatsapp_rede_suspender');
  $auth->post('/canais/whatsapp-redes/:tp/:mun/reativar' => $rwa)
    ->to('rede_whatsapp#admin_reativar')->name('admin_whatsapp_rede_reativar');

  # Consentimento versionado da autoinscrição (#214, RF-208): rascunho ->
  # publicar (vira vigente; a anterior é arquivada). Publicada é imutável.
  my $versao_id = [ id => qr/\d+/ ];
  $auth->get('/consentimento/versoes')
    ->to('admin#consentimento_versoes_index')->name('admin_consentimento_versoes_index');
  $auth->post('/consentimento/versoes')
    ->to('admin#consentimento_versoes_create')->name('admin_consentimento_versoes_create');
  $auth->put('/consentimento/versoes/:id' => $versao_id)
    ->to('admin#consentimento_versoes_update')->name('admin_consentimento_versoes_update');
  $auth->post('/consentimento/versoes/:id/publicar' => $versao_id)
    ->to('admin#consentimento_versoes_publicar')->name('admin_consentimento_versoes_publicar');

  # Contas de rede (#394): criar com convite, novo convite, vínculos, auditoria.
  my $conta = [ id => qr/\d+/ ];
  $auth->get('/rede/contas')->to('admin#rede_contas_index')->name('admin_rede_contas');
  $auth->post('/rede/contas')->to('admin#rede_conta_create')->name('admin_rede_conta_create');
  $auth->post('/rede/contas/:id/convite' => $conta)->to('admin#rede_convite_create')->name('admin_rede_convite');
  $auth->post('/rede/contas/:id/vinculos' => $conta)->to('admin#rede_vinculo_create')->name('admin_rede_vinculo_create');
  $auth->delete('/rede/contas/:id/vinculos/:vid' => [ @$conta, vid => qr/\d+/ ])
    ->to('admin#rede_vinculo_destroy')->name('admin_rede_vinculo_destroy');
  $auth->get('/rede/contas/:id/auditoria' => $conta)->to('admin#rede_auditoria')->name('admin_rede_auditoria');

  # Telemetria de sessão: KPIs do fluxo de acesso (só agregados).
  $auth->get('/telemetry/overview')->to('admin#telemetry_overview')->name('admin_telemetry_overview');
}

1;