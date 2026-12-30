package EduMaps::Plugin::API::Rede;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;

# Visão da rede (#394, #375). Convite: anônimo, com limite de tentativas por
# IP (pesquisa#rede_convite_*). Demais rotas: sessão com papel `rede`.

has rede_path => '/api/rede';

sub register ($self, $app, @args) {
  my $token = [ token => qr/[A-Za-z0-9_-]{43}/ ];

  my $publico = $app->routes->under($self->rede_path);
  $publico->get('/convite/:token' => $token)->to('pesquisa#rede_convite_show')->name('rede_convite_show');
  $publico->post('/convite/:token' => $token)->to('pesquisa#rede_convite_aceitar')->name('rede_convite_aceitar');

  my $auth = $app->routes->under($self->rede_path)->to('gestor#_require_rede');
  $auth->get('/me')->to('rede#me')->name('rede_me');
  $auth->get('/escolas')->to('rede#escolas')->name('rede_escolas');
  $auth->get('/escolas/:cod_inep' => [ cod_inep => qr/\d{8}/ ])->to('rede#escola')->name('rede_escola');
  $auth->get('/painel')->to('rede#painel')->name('rede_painel');
  $auth->get('/calendario')->to('rede#calendario')->name('rede_calendario');                         # #1029
  $auth->get('/calendario/ics')->to('rede#calendario_ics')->name('rede_calendario_ics');
  $auth->get('/censo')->to('rede#conferencia_censo')->name('rede_conferencia_censo');                 # #1030
  # #1031: os pedidos da rede às escolas (o literal antes de /:id)
  my $pid = [ id => qr/\d{1,18}/ ];
  # #1033: a autoavaliação das escolas (o agregado e os encaminhados)
  $auth->get('/autoavaliacao')->to('rede#autoavaliacao')->name('rede_autoavaliacao');
  $auth->get('/autoavaliacao/conselho')->to('rede#autoavaliacao_conselho')->name('rede_autoavaliacao_conselho');   # #1043
  $auth->get('/pedidos')->to('rede#pedidos')->name('rede_pedidos');
  $auth->post('/pedidos')->to('rede#pedido_criar')->name('rede_pedido_criar');
  $auth->get('/pedidos/conselho')->to('rede#pedidos_conselho')->name('rede_pedidos_conselho');
  $auth->put('/pedidos/:id/prazo' => $pid)->to('rede#pedido_prazo')->name('rede_pedido_prazo');
  $auth->post('/pedidos/:id/cancelar' => $pid)->to('rede#pedido_cancelar')->name('rede_pedido_cancelar');
  $auth->get('/pedidos/:id/escolas/:cod_inep/documento' => [ @$pid, cod_inep => qr/\d{8}/ ])
    ->to('rede#pedido_documento')->name('rede_pedido_documento');
  # #1032 (fase 2): o WhatsApp da rede
  $auth->get('/whatsapp')->to('rede_whatsapp#ver')->name('rede_whatsapp');
  $auth->put('/whatsapp')->to('rede_whatsapp#salvar')->name('rede_whatsapp_salvar');
  $auth->post('/whatsapp/testar')->to('rede_whatsapp#testar')->name('rede_whatsapp_testar');
  $auth->post('/whatsapp/ligar')->to('rede_whatsapp#ligar')->name('rede_whatsapp_ligar');
  $auth->delete('/whatsapp')->to('rede_whatsapp#remover')->name('rede_whatsapp_remover');
  $auth->get('/acumulo')->to('rede#acumulo')->name('rede_acumulo');                                 # #1117 (BP-02)
  $auth->get('/equipe')->to('rede#equipe')->name('rede_equipe');                                    # #1116 (BP-01)
  # #1092 (RT-03): os relatórios do território pela conta da rede (os salvos: literais antes de /:id)
  $auth->get('/relatorios/recorte-padrao')->to('rede_relatorios#recorte_padrao')->name('rede_relatorios_recorte_padrao');
  $auth->get('/relatorios/assistentes')->to('rede_relatorios#assistentes')->name('rede_relatorios_assistentes');
  $auth->get('/relatorios/temas')->to('rede_relatorios#temas')->name('rede_relatorios_temas');
  $auth->post('/relatorios')->to('rede_relatorios#criar')->name('rede_relatorios_criar');
  $auth->get('/relatorios/jobs/:job_id' => [ job_id => qr/\d+/ ])->to('rede_relatorios#job')->name('rede_relatorios_job');
  $auth->post('/relatorios/salvos')->to('rede_relatorios#salvos_criar')->name('rede_relatorios_salvos_criar');
  $auth->get('/relatorios/salvos')->to('rede_relatorios#salvos_listar')->name('rede_relatorios_salvos');
  $auth->get('/relatorios/salvos/:id' => $pid)->to('rede_relatorios#salvos_detalhe')->name('rede_relatorios_salvos_detalhe');
  $auth->delete('/relatorios/salvos/:id' => $pid)->to('rede_relatorios#salvos_excluir')->name('rede_relatorios_salvos_excluir');
  $auth->get('/matriculas')->to('rede#matriculas')->name('rede_matriculas');                        # #780
  $auth->get('/indicadores')->to('rede#indicadores')->name('rede_indicadores');
  $auth->get('/custos')->to('rede#custos')->name('rede_custos');
  $auth->get('/pdde/saldo-parado')->to('rede#pdde_saldo_parado')->name('rede_pdde_saldo_parado');   # #716
  $auth->get('/pdde/prazos')->to('rede#pdde_prazos')->name('rede_pdde_prazos');                    # #717
  $auth->get('/mural')->to('rede#mural')->name('rede_mural');                                        # #961
  $auth->get('/mural/feed')->to('rede#mural_feed')->name('rede_mural_feed');
  $auth->get('/mural/retiradas')->to('rede#mural_retiradas')->name('rede_mural_retiradas');                # #1004
  $auth->post('/mural/suspender')->to('rede#mural_suspender')->name('rede_mural_suspender');
  $auth->post('/mural/retomar')->to('rede#mural_retomar')->name('rede_mural_retomar');
  $auth->put('/mural/periodo')->to('rede#mural_periodo')->name('rede_mural_periodo');
  $auth->delete('/mural/periodo')->to('rede#mural_periodo_cancelar')->name('rede_mural_periodo_cancelar');
  $auth->put('/mural/galeria')->to('rede#mural_galeria')->name('rede_mural_galeria');                              # #981
  $auth->put('/mural/redes-sociais')->to('rede#mural_redes_sociais')->name('rede_mural_redes_sociais');           # #980
  $auth->get('/mural/escolas/:cod_inep/imagens' => [ cod_inep => qr/\d{8}/ ])->to('rede#mural_escola_imagens')->name('rede_mural_escola_imagens');
  $auth->get('/mural/imagens/:id' => [ id => qr/\d+/ ])->to('rede#mural_imagem')->name('rede_mural_imagem');
  $auth->post('/mural/imagens/:id/retirar' => [ id => qr/\d+/ ])->to('rede#mural_imagem_retirar')->name('rede_mural_imagem_retirar');
  $auth->post('/mural/imagens/:id/repor' => [ id => qr/\d+/ ])->to('rede#mural_imagem_repor')->name('rede_mural_imagem_repor');
  $auth->put('/pdde/prazos')->to('rede#pdde_prazos_definir')->name('rede_pdde_prazos_definir');
  $auth->get('/adesoes')->to('rede#adesoes')->name('rede_adesoes');                                  # #869
  $auth->get('/politicas')->to('rede#politicas')->name('rede_politicas');                            # #894
  $auth->put('/politicas')->to('rede#politica_informar')->name('rede_politica_informar');
  $auth->post('/adesoes')->to('rede#adesao_criar')->name('rede_adesao_criar');
  $auth->delete('/adesoes/:id' => [ id => qr/\d{1,18}/ ])->to('rede#adesao_remover')->name('rede_adesao_remover');
  $auth->get('/pdde/adimplencia')->to('rede#pdde_adimplencia')->name('rede_pdde_adimplencia');
  $auth->get('/manutencao')->to('rede#manutencao')->name('rede_manutencao');                        # #718
  $auth->get('/dinheiro')->to('rede#dinheiro')->name('rede_dinheiro');                                # #719
  $auth->get('/dinheiro.csv')->to('rede#dinheiro_csv')->name('rede_dinheiro_csv');
  $auth->get('/dinheiro/execucao')->to('rede#dinheiro_execucao')->name('rede_dinheiro_execucao');          # #720
  $auth->get('/dinheiro/execucao.csv')->to('rede#dinheiro_execucao_csv')->name('rede_dinheiro_execucao_csv');   # #720
  $auth->get('/diretrizes')->to('rede#diretrizes')->name('rede_diretrizes');                        # #842
  $auth->get('/diretrizes.csv')->to('rede#diretrizes_csv')->name('rede_diretrizes_csv');
  $auth->get('/assessor')->to('rede#assessor')->name('rede_assessor');                              # #859
  $auth->get('/ideb-esperado')->to('rede#ideb_esperado')->name('rede_ideb_esperado');                  # #697 (D5: só a rede)
  $auth->get('/gestao-censo')->to('rede#gestao_censo')->name('rede_gestao_censo');                    # #992 (só o agregado)
  $auth->get('/formacoes')->to('rede#formacoes')->name('rede_formacoes');                              # #993: a trilha
  $auth->post('/formacoes')->to('rede#formacao_criar')->name('rede_formacao_criar');
  $auth->put('/formacoes/:id' => [ id => qr/\d{1,18}/ ])->to('rede#formacao_editar')->name('rede_formacao_editar');
  $auth->delete('/formacoes/:id' => [ id => qr/\d{1,18}/ ])->to('rede#formacao_remover')->name('rede_formacao_remover');
  $auth->put('/formacoes/:id/indicacao' => [ id => qr/\d{1,18}/ ])->to('rede#formacao_indicar')->name('rede_formacao_indicar');  # #1003
  $auth->post('/assessor/atualizar')->to('rede#assessor_atualizar')->name('rede_assessor_atualizar');   # #899
  $auth->get('/contas-escolas')->to('rede#contas_escolas')->name('rede_contas_escolas');                  # #897, #898
  $auth->put('/contas-escolas/:id' => [ id => qr/\d{1,18}/ ])->to('rede#conta_escola_decidir')->name('rede_conta_escola_decidir');
  $auth->post('/contas-escolas/:id/convite' => [ id => qr/\d{1,18}/ ])->to('rede#conta_escola_convite')->name('rede_conta_escola_convite');
  $auth->post('/escolas/:cod_inep/convite' => [ cod_inep => qr/\d{8}/ ])->to('rede#escola_convidar')->name('rede_escola_convidar');
  # #1042 (OE-01): o convite em lote, por e-mail
  $auth->post('/escolas/convites/previa')->to('rede#escolas_convites_previa')->name('rede_escolas_convites_previa');
  $auth->post('/escolas/convites')->to('rede#escolas_convites')->name('rede_escolas_convites');
  $auth->post('/contas-escolas/convites-vencidos/reenviar')->to('rede#contas_escolas_reenviar_vencidos')->name('rede_contas_escolas_reenviar_vencidos');   # #1048
  $auth->post('/contas-escolas/:id/convite-email' => [ id => qr/\d{1,18}/ ])->to('rede#conta_escola_convite_email')->name('rede_conta_escola_convite_email');
  $auth->get('/assessor.csv')->to('rede#assessor_csv')->name('rede_assessor_csv');
  $auth->get('/escolas/:cod_inep/planos' => [ cod_inep => qr/\d{8}/ ])->to('rede#escola_planos')->name('rede_escola_planos');
  $auth->get('/escolas/:cod_inep/planos/:id/relatorio' => [ cod_inep => qr/\d{8}/, id => qr/\d{1,18}/ ])
    ->to('rede#relatorio')->name('rede_relatorio');
}

1;
