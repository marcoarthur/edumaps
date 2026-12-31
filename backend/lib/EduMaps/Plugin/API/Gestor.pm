package EduMaps::Plugin::API::Gestor;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;

# Rotas do painel do gestor escolar. Módulo isolado: não altera os plugins
# de API pré-existentes (School, City, Rank, ...).
#
# Sub-módulo Reuniões e Atas: exige sessão do gestor (Bearer — under com
# gestor#_require_gestor) e o cod_inep da rota precisa ser o da escola logada.

has gestor_path => '/api/gestor';

sub register($self, $app, @args) {
  my $api = $app->routes->under($self->gestor_path);

  my $check = [ cod_inep => qr/\d{8}/ ];
  my $rid   = [ id => qr/\d+/ ];
  my $tipo  = [ tipo => qr/pauta|ata/ ];

  # Painel (público — dados do Censo; sem PII).
  $api->get('/:cod_inep/painel' => $check)->to('gestor#panel')->name('gestor_panel');
  $api->get('/:cod_inep/similares' => $check)->to('gestor#similares')->name('gestor_similares');

  # Autenticação (mesma sessão de /api/gestor/login — registrado no
  # Plugin::API::Pesquisa): /me e /logout também ficam aqui.
  my $sessao = $app->routes->under($self->gestor_path)->to('gestor#_require_sessao');
  $sessao->get('/me')->to('gestor#me')->name('gestor_me');
  $sessao->post('/logout')->to('gestor#logout')->name('gestor_logout');

  # Módulo Reuniões e Atas (agenda PII do gestor da escola).
  my $auth = $app->routes->under($self->gestor_path)->to('gestor#_require_gestor');

  # --- contatos -----------------------------------------------------------
  $auth->get('/:cod_inep/contatos' => $check)->to('gestor#contatos_index')->name('gestor_contatos_index');
  $auth->post('/:cod_inep/contatos' => $check)->to('gestor#contatos_create')->name('gestor_contatos_create');
  # import ANTES de /:id para ganhar na especificidade.
  $auth->post('/:cod_inep/contatos/import' => $check)->to('gestor#contatos_import')->name('gestor_contatos_import');
  $auth->post('/:cod_inep/contatos/importar-folha' => $check)->to('gestor#contatos_importar_folha')->name('gestor_contatos_importar_folha');
  $auth->put('/:cod_inep/contatos/:id' => $check)->to('gestor#contatos_update')->name('gestor_contatos_update');
  $auth->delete('/:cod_inep/contatos/:id' => $check)->to('gestor#contatos_destroy')->name('gestor_contatos_destroy');

  # --- grupos (drag-and-drop no painel de contatos) -----------------------
  $auth->get('/:cod_inep/grupos' => $check)->to('gestor#grupos_index')->name('gestor_grupos_index');
  $auth->post('/:cod_inep/grupos' => $check)->to('gestor#grupos_create')->name('gestor_grupos_create');
  $auth->put('/:cod_inep/grupos/:id' => $check)->to('gestor#grupos_update')->name('gestor_grupos_update');
  $auth->delete('/:cod_inep/grupos/:id' => $check)->to('gestor#grupos_destroy')->name('gestor_grupos_destroy');

  # --- canais: listas nomeadas com QR para autoinscrição (issue #208) ------
  # Base /canais/listas (Bearer + posse do cod_inep). O par público é a rota
  # anônima /api/canais/inscricao/:token (Plugin::API::Canais).
  my $lista_check = [ @$check, id => qr/\d+/ ];
  $auth->get('/:cod_inep/canais/listas' => $check)
    ->to('gestor#canais_listas_index')->name('gestor_canais_listas_index');
  $auth->post('/:cod_inep/canais/listas' => $check)
    ->to('gestor#canais_listas_create')->name('gestor_canais_listas_create');
  $auth->get('/:cod_inep/canais/listas/:id' => $lista_check)
    ->to('gestor#canais_listas_show')->name('gestor_canais_listas_show');
  $auth->patch('/:cod_inep/canais/listas/:id' => $lista_check)
    ->to('gestor#canais_listas_update')->name('gestor_canais_listas_update');
  $auth->delete('/:cod_inep/canais/listas/:id' => $lista_check)
    ->to('gestor#canais_listas_destroy')->name('gestor_canais_listas_destroy');
  $auth->post('/:cod_inep/canais/listas/:id/qrcode' => $lista_check)
    ->to('gestor#canais_qrcode_create')->name('gestor_canais_qrcode_create');
  $auth->delete('/:cod_inep/canais/listas/:id/qrcode' => $lista_check)
    ->to('gestor#canais_qrcode_revoke')->name('gestor_canais_qrcode_revoke');
  $auth->get('/:cod_inep/canais/listas/:id/inscricoes' => $lista_check)
    ->to('gestor#canais_inscricoes_index')->name('gestor_canais_inscricoes');
  # Funil de conversão da lista (#216, onda 2, RF-306): ?de&ate (YYYY-MM-DD).
  $auth->get('/:cod_inep/canais/listas/:id/funil' => $lista_check)
    ->to('gestor#canais_listas_funil')->name('gestor_canais_listas_funil');
  # Exclusão pelo gestor (#214, RF-205): anonimiza o contato do membro (sai de
  # todas as listas da escola) + histórico de exclusões da escola (sem PII).
  $auth->delete('/:cod_inep/canais/listas/:id/membros/:membro_id'
                => [ @$lista_check, membro_id => qr/\d+/ ])
    ->to('gestor#canais_membro_destroy')->name('gestor_canais_membro_destroy');
  $auth->get('/:cod_inep/canais/exclusoes' => $check)
    ->to('gestor#canais_exclusoes_index')->name('gestor_canais_exclusoes_index');

  # Envio por e-mail para listas (#216, Fase 3): envios em massa (rascunho,
  # prévia, teste, disparo, cancelamento, destinatários mascarados, limites)
  # e listas dinâmicas (segmentos). Literais antes de /:id.
  my $envio_check = [ @$check, id => qr/\d+/ ];
  $auth->get('/:cod_inep/canais/envios' => $check)
    ->to('gestor#canais_envios_index')->name('gestor_canais_envios_index');
  $auth->post('/:cod_inep/canais/envios' => $check)
    ->to('gestor#canais_envios_create')->name('gestor_canais_envios_create');
  $auth->get('/:cod_inep/canais/envios/limites' => $check)
    ->to('gestor#canais_envios_limites')->name('gestor_canais_envios_limites');
  $auth->get('/:cod_inep/canais/envios/:id' => $envio_check)
    ->to('gestor#canais_envios_show')->name('gestor_canais_envios_show');
  $auth->patch('/:cod_inep/canais/envios/:id' => $envio_check)
    ->to('gestor#canais_envios_update')->name('gestor_canais_envios_update');
  $auth->delete('/:cod_inep/canais/envios/:id' => $envio_check)
    ->to('gestor#canais_envios_destroy')->name('gestor_canais_envios_destroy');
  $auth->post('/:cod_inep/canais/envios/:id/previa' => $envio_check)
    ->to('gestor#canais_envios_previa')->name('gestor_canais_envios_previa');
  $auth->post('/:cod_inep/canais/envios/:id/teste' => $envio_check)
    ->to('gestor#canais_envios_teste')->name('gestor_canais_envios_teste');
  $auth->post('/:cod_inep/canais/envios/:id/disparar' => $envio_check)
    ->to('gestor#canais_envios_disparar')->name('gestor_canais_envios_disparar');
  $auth->post('/:cod_inep/canais/envios/:id/cancelar' => $envio_check)
    ->to('gestor#canais_envios_cancelar')->name('gestor_canais_envios_cancelar');
  $auth->get('/:cod_inep/canais/envios/:id/destinatarios' => $envio_check)
    ->to('gestor#canais_envios_destinatarios')->name('gestor_canais_envios_destinatarios');

  $auth->get('/:cod_inep/canais/segmentos' => $check)
    ->to('gestor#canais_segmentos_index')->name('gestor_canais_segmentos_index');
  $auth->post('/:cod_inep/canais/segmentos' => $check)
    ->to('gestor#canais_segmentos_create')->name('gestor_canais_segmentos_create');
  $auth->post('/:cod_inep/canais/segmentos/previa' => $check)
    ->to('gestor#canais_segmentos_previa')->name('gestor_canais_segmentos_previa');
  $auth->get('/:cod_inep/canais/segmentos/:id' => $envio_check)
    ->to('gestor#canais_segmentos_show')->name('gestor_canais_segmentos_show');
  $auth->put('/:cod_inep/canais/segmentos/:id' => $envio_check)
    ->to('gestor#canais_segmentos_update')->name('gestor_canais_segmentos_update');
  $auth->delete('/:cod_inep/canais/segmentos/:id' => $envio_check)
    ->to('gestor#canais_segmentos_destroy')->name('gestor_canais_segmentos_destroy');
  $auth->get('/:cod_inep/canais/segmentos/:id/previa' => $envio_check)
    ->to('gestor#canais_segmentos_previa_salvo')->name('gestor_canais_segmentos_previa_salvo');

  # --- reuniões -----------------------------------------------------------
  $auth->get('/:cod_inep' => $check)->to('gestor#escola_perfil')->name('gestor_escola_perfil');
  $auth->post('/:cod_inep/transferencia' => $check)->to('gestor#agenda_transferir')->name('gestor_agenda_transferir');
  $auth->get('/:cod_inep/reunioes' => $check)->to('gestor#reunioes_index')->name('gestor_reunioes_index');
  $auth->post('/:cod_inep/reunioes' => $check)->to('gestor#reunioes_create')->name('gestor_reunioes_create');
  $auth->get('/:cod_inep/reunioes/:id' => $check)->to('gestor#reunioes_show')->name('gestor_reunioes_show');
  $auth->put('/:cod_inep/reunioes/:id' => $check)->to('gestor#reunioes_update')->name('gestor_reunioes_update');
  $auth->delete('/:cod_inep/reunioes/:id' => $check)->to('gestor#reunioes_destroy')->name('gestor_reunioes_destroy');
  $auth->post('/:cod_inep/reunioes/:id/ata' => $check)->to('gestor#reunioes_salvar_ata')->name('gestor_reunioes_ata');
  $auth->post('/:cod_inep/reunioes/:id/marcar-realizada' => $check)->to('gestor#reunioes_marcar_realizada')->name('gestor_reunioes_marcar_realizada');
  $auth->post('/:cod_inep/reunioes/:id/cancelar' => $check)->to('gestor#reunioes_cancelar')->name('gestor_reunioes_cancelar');
  # anexos (multipart) e download — registro da reunião protegido por cod_inep.
  $auth->post('/:cod_inep/reunioes/:id/anexos/:tipo' => [ @$check, @$tipo ])
    ->to('gestor#reunioes_anexos')->name('gestor_reunioes_anexos');
  $auth->get('/:cod_inep/reunioes/:id/anexos/:tipo' => [ @$check, @$tipo ])
    ->to('gestor#reunioes_anexo_get')->name('gestor_reunioes_anexo_get');

  # --- inventário escolar (recursos e serviços) ---------------------------
  my $id_check    = [ @$check, @$rid ];
  my $anexo_check = [ @$check, anexo_id => qr/\d+/ ];

  $auth->get('/:cod_inep/inventario' => $check)->to('gestor#inventario_index')->name('gestor_inventario');
  $auth->post('/:cod_inep/inventario/importar-censo' => $check)
    ->to('gestor#inventario_importar_censo')->name('gestor_inventario_importar_censo');

  $auth->post('/:cod_inep/inventario/categorias' => $check)
    ->to('gestor#inventario_categoria_create')->name('gestor_inventario_categoria_create');
  $auth->put('/:cod_inep/inventario/categorias/:id' => $id_check)
    ->to('gestor#inventario_categoria_update')->name('gestor_inventario_categoria_update');
  $auth->delete('/:cod_inep/inventario/categorias/:id' => $id_check)
    ->to('gestor#inventario_categoria_destroy')->name('gestor_inventario_categoria_destroy');

  $auth->post('/:cod_inep/inventario/fornecedores' => $check)
    ->to('gestor#inventario_fornecedor_create')->name('gestor_inventario_fornecedor_create');
  $auth->put('/:cod_inep/inventario/fornecedores/:id' => $id_check)
    ->to('gestor#inventario_fornecedor_update')->name('gestor_inventario_fornecedor_update');
  $auth->delete('/:cod_inep/inventario/fornecedores/:id' => $id_check)
    ->to('gestor#inventario_fornecedor_destroy')->name('gestor_inventario_fornecedor_destroy');

  $auth->get('/:cod_inep/inventario/itens' => $check)
    ->to('gestor#inventario_itens_index')->name('gestor_inventario_itens');
  $auth->post('/:cod_inep/inventario/itens' => $check)
    ->to('gestor#inventario_item_create')->name('gestor_inventario_item_create');
  $auth->get('/:cod_inep/inventario/itens/:id' => $id_check)
    ->to('gestor#inventario_item_show')->name('gestor_inventario_item');
  $auth->put('/:cod_inep/inventario/itens/:id' => $id_check)
    ->to('gestor#inventario_item_update')->name('gestor_inventario_item_update');
  $auth->delete('/:cod_inep/inventario/itens/:id' => $id_check)
    ->to('gestor#inventario_item_destroy')->name('gestor_inventario_item_destroy');

  $auth->post('/:cod_inep/inventario/itens/:id/anexos' => $id_check)
    ->to('gestor#inventario_anexo_create')->name('gestor_inventario_anexo_create');
  $auth->get('/:cod_inep/inventario/itens/:id/anexos/:anexo_id' => $anexo_check)
    ->to('gestor#inventario_anexo_get')->name('gestor_inventario_anexo_get');
  $auth->delete('/:cod_inep/inventario/itens/:id/anexos/:anexo_id' => $anexo_check)
    ->to('gestor#inventario_anexo_delete')->name('gestor_inventario_anexo_delete');

  # --- relações institucionais (entidades externas + relações) ------------
  # #891 (IE-03, D5 revista): a própria escola vê a sua faixa do IDEB esperado.
  $auth->get('/:cod_inep/ideb-esperado' => $check)->to('gestor#ideb_esperado')->name('gestor_ideb_esperado');
  $auth->get('/:cod_inep/gestao-censo' => $check)->to('gestor#gestao_censo')->name('gestor_gestao_censo');   # #992
  $auth->get('/:cod_inep/formacoes' => $check)->to('gestor#formacoes')->name('gestor_formacoes');             # #993: a trilha
  $auth->get('/:cod_inep/relacoes' => $check)->to('gestor#relacoes_index')->name('gestor_relacoes');

  $auth->post('/:cod_inep/relacoes/categorias' => $check)
    ->to('gestor#relacoes_categoria_create')->name('gestor_relacoes_categoria_create');
  $auth->put('/:cod_inep/relacoes/categorias/:id' => $id_check)
    ->to('gestor#relacoes_categoria_update')->name('gestor_relacoes_categoria_update');
  $auth->delete('/:cod_inep/relacoes/categorias/:id' => $id_check)
    ->to('gestor#relacoes_categoria_destroy')->name('gestor_relacoes_categoria_destroy');

  $auth->get('/:cod_inep/relacoes/entidades' => $check)
    ->to('gestor#relacoes_entidade_index')->name('gestor_relacoes_entidades');
  $auth->post('/:cod_inep/relacoes/entidades' => $check)
    ->to('gestor#relacoes_entidade_create')->name('gestor_relacoes_entidade_create');
  $auth->get('/:cod_inep/relacoes/entidades/:id' => $id_check)
    ->to('gestor#relacoes_entidade_show')->name('gestor_relacoes_entidade');
  $auth->put('/:cod_inep/relacoes/entidades/:id' => $id_check)
    ->to('gestor#relacoes_entidade_update')->name('gestor_relacoes_entidade_update');
  $auth->delete('/:cod_inep/relacoes/entidades/:id' => $id_check)
    ->to('gestor#relacoes_entidade_destroy')->name('gestor_relacoes_entidade_destroy');

  # #989: as associações do entorno (CNPJ da Receita) nas relações
  $auth->get('/:cod_inep/relacoes/associacoes' => $check)->to('gestor#relacoes_associacoes')->name('gestor_relacoes_associacoes');
  $auth->post('/:cod_inep/relacoes/associacoes/:cnpj' => $check)
    ->to('gestor#relacoes_associacao_registrar')->name('gestor_relacoes_associacao_registrar');
  $auth->post('/:cod_inep/relacoes' => $check)->to('gestor#relacoes_create')->name('gestor_relacoes_create');
  # agenda e indicadores (derivados) antes de /:id para ganhar na especificidade.
  $auth->get('/:cod_inep/relacoes/agenda' => $check)->to('gestor#relacoes_agenda')->name('gestor_relacoes_agenda');
  $auth->get('/:cod_inep/relacoes/indicadores' => $check)->to('gestor#relacoes_indicadores')->name('gestor_relacoes_indicadores');
  $auth->get('/:cod_inep/relacoes/:id' => $id_check)->to('gestor#relacoes_show')->name('gestor_relacoes_show');
  $auth->put('/:cod_inep/relacoes/:id' => $id_check)->to('gestor#relacoes_update')->name('gestor_relacoes_update');
  $auth->delete('/:cod_inep/relacoes/:id' => $id_check)->to('gestor#relacoes_destroy')->name('gestor_relacoes_destroy');

  # gestão da relação: interações (timeline) e documentos (anexos).
  my $inter_check = [ @$check, id => qr/\d+/, interacao_id => qr/\d+/ ];
  my $doc_check   = [ @$check, id => qr/\d+/, documento_id => qr/\d+/ ];

  $auth->post('/:cod_inep/relacoes/:id/interacoes' => $id_check)
    ->to('gestor#relacoes_interacao_create')->name('gestor_relacoes_interacao_create');
  $auth->put('/:cod_inep/relacoes/:id/interacoes/:interacao_id' => $inter_check)
    ->to('gestor#relacoes_interacao_update')->name('gestor_relacoes_interacao_update');
  $auth->delete('/:cod_inep/relacoes/:id/interacoes/:interacao_id' => $inter_check)
    ->to('gestor#relacoes_interacao_destroy')->name('gestor_relacoes_interacao_destroy');

  $auth->post('/:cod_inep/relacoes/:id/documentos' => $id_check)
    ->to('gestor#relacoes_documento_create')->name('gestor_relacoes_documento_create');
  $auth->get('/:cod_inep/relacoes/:id/documentos/:documento_id' => $doc_check)
    ->to('gestor#relacoes_documento_get')->name('gestor_relacoes_documento_get');
  $auth->delete('/:cod_inep/relacoes/:id/documentos/:documento_id' => $doc_check)
    ->to('gestor#relacoes_documento_delete')->name('gestor_relacoes_documento_delete');

  # tarefas (checklist da relação).
  my $tarefa_check = [ @$check, id => qr/\d+/, tarefa_id => qr/\d+/ ];
  $auth->post('/:cod_inep/relacoes/:id/tarefas' => $id_check)
    ->to('gestor#relacoes_tarefa_create')->name('gestor_relacoes_tarefa_create');
  $auth->put('/:cod_inep/relacoes/:id/tarefas/:tarefa_id' => $tarefa_check)
    ->to('gestor#relacoes_tarefa_update')->name('gestor_relacoes_tarefa_update');
  $auth->delete('/:cod_inep/relacoes/:id/tarefas/:tarefa_id' => $tarefa_check)
    ->to('gestor#relacoes_tarefa_destroy')->name('gestor_relacoes_tarefa_destroy');

  # --- financeiro: download assíncrono dos dados do SIOPE (rede municipal) --
  $auth->post('/:cod_inep/financeiro/siope' => $check)
    ->to('gestor#finance_siope')->name('gestor_financeiro_siope');

  # --- OSM: equipamentos públicos no entorno da escola (buffer) -------------
  $auth->post('/:cod_inep/osm/pois' => $check)
    ->to('gestor#osm_pois_request')->name('gestor_osm_pois_request');
  $auth->get('/:cod_inep/osm/pois' => $check)
    ->to('gestor#osm_pois_status')->name('gestor_osm_pois_status');

  # --- influência: área de influência materializada (#255/#137) -------------
  # Somente leitura (a camada é do job refresh_influencia); gestor da escola.
  $auth->get('/:cod_inep/influencia' => $check)
    ->to('gestor#influencia')->name('gestor_influencia');

  # --- Assistente de Relatório (#219): recorte, assistentes, temas, job ------
  $auth->get('/:cod_inep/relatorios/recorte-padrao' => $check)
    ->to('gestor_relatorios#recorte_padrao')->name('gestor_relatorios_recorte_padrao');
  $auth->get('/:cod_inep/relatorios/assistentes' => $check)
    ->to('gestor_relatorios#assistentes')->name('gestor_relatorios_assistentes');
  $auth->get('/:cod_inep/relatorios/temas' => $check)
    ->to('gestor_relatorios#temas')->name('gestor_relatorios_temas');
  $auth->post('/:cod_inep/relatorios' => $check)
    ->to('gestor_relatorios#criar')->name('gestor_relatorios_criar');
  $auth->get('/:cod_inep/relatorios/jobs/:job_id' => [ @$check, job_id => qr/\d+/ ])
    ->to('gestor_relatorios#job')->name('gestor_relatorios_job');

  # Fase 3: relatórios salvos (literais antes de /:id).
  my $salvo_check = [ @$check, id => qr/\d{1,18}/ ];
  $auth->post('/:cod_inep/relatorios/salvos' => $check)
    ->to('gestor_relatorios#salvos_criar')->name('gestor_relatorios_salvos_criar');
  $auth->get('/:cod_inep/relatorios/salvos' => $check)
    ->to('gestor_relatorios#salvos_listar')->name('gestor_relatorios_salvos');
  $auth->get('/:cod_inep/relatorios/salvos/:id' => $salvo_check)
    ->to('gestor_relatorios#salvos_detalhe')->name('gestor_relatorios_salvos_detalhe');
  $auth->delete('/:cod_inep/relatorios/salvos/:id' => $salvo_check)
    ->to('gestor_relatorios#salvos_excluir')->name('gestor_relatorios_salvos_excluir');

  # --- documentos e planos escolares (pastas, versões, tags, auditoria) -----
  my $doc_id_check = [ @$check, id => qr/\d+/ ];

  $auth->get('/:cod_inep/documentos' => $check)
    ->to('gestor#documentos_index')->name('gestor_documentos');
  # literal antes de /:id para ganhar na especificidade.
  $auth->get('/:cod_inep/documentos/auditoria' => $check)
    ->to('gestor#documentos_auditoria_index')->name('gestor_documentos_auditoria');

  $auth->post('/:cod_inep/documentos/pastas' => $check)
    ->to('gestor#documentos_pasta_create')->name('gestor_documentos_pasta_create');
  $auth->patch('/:cod_inep/documentos/pastas/:id' => $doc_id_check)
    ->to('gestor#documentos_pasta_update')->name('gestor_documentos_pasta_update');
  $auth->delete('/:cod_inep/documentos/pastas/:id' => $doc_id_check)
    ->to('gestor#documentos_pasta_delete')->name('gestor_documentos_pasta_delete');

  $auth->post('/:cod_inep/documentos' => $check)
    ->to('gestor#documentos_upload')->name('gestor_documentos_upload');
  $auth->patch('/:cod_inep/documentos/:id' => $doc_id_check)
    ->to('gestor#documentos_update')->name('gestor_documentos_update');
  $auth->put('/:cod_inep/documentos/:id/tags' => $doc_id_check)
    ->to('gestor#documentos_tags_update')->name('gestor_documentos_tags');
  $auth->delete('/:cod_inep/documentos/:id' => $doc_id_check)
    ->to('gestor#documentos_delete')->name('gestor_documentos_delete');
  $auth->get('/:cod_inep/documentos/:id/versoes' => $doc_id_check)
    ->to('gestor#documentos_versoes_index')->name('gestor_documentos_versoes');
  $auth->get('/:cod_inep/documentos/:id/historico' => $doc_id_check)
    ->to('gestor#documentos_historico_index')->name('gestor_documentos_historico');
  $auth->get('/:cod_inep/documentos/:id/download' => $doc_id_check)
    ->to('gestor#documentos_download')->name('gestor_documentos_download');

  # --- o plano de manutenção (#718) ------------------------------------------
  my $mn_check = [ @$check, id => qr/\d{1,18}/ ];
  # #953 (épico #962): o Mural Público da Escola (o controle de publicação).
  my $mu_check = [ @$check, tipo => qr/[a-z]+/, origem_id => qr/\d+/ ];
  $auth->get('/:cod_inep/mural' => $check)->to('gestor_mural#painel')->name('gestor_mural');
  # #957: as contestações (antes das rotas :tipo/:origem_id)
  $auth->get('/:cod_inep/mural/contestacoes' => $check)->to('gestor_mural#contestacoes')->name('gestor_mural_contestacoes');
  $auth->post('/:cod_inep/mural/contestacoes/:id/responder' => [ @$check, id => qr/\d+/ ])->to('gestor_mural#responder')->name('gestor_mural_responder');
  # #980 (rodada PZ): a identidade da escola no Mural (a capa, os links, a retirada)
  my $mi_check = [ @$check, id => qr/\d+/ ];
  $auth->get('/:cod_inep/mural/identidade' => $check)->to('gestor_mural#identidade')->name('gestor_mural_identidade');
  $auth->put('/:cod_inep/mural/identidade/links' => $check)->to('gestor_mural#links')->name('gestor_mural_links');
  $auth->post('/:cod_inep/mural/identidade/capa' => $check)->to('gestor_mural#capa')->name('gestor_mural_capa');
  # #981: a galeria (antes de imagens/:id)
  $auth->post('/:cod_inep/mural/identidade/galeria' => $check)->to('gestor_mural#galeria')->name('gestor_mural_galeria');
  $auth->put('/:cod_inep/mural/identidade/galeria/ordem' => $check)->to('gestor_mural#galeria_ordem')->name('gestor_mural_galeria_ordem');
  $auth->put('/:cod_inep/mural/imagens/:id' => $mi_check)->to('gestor_mural#imagem_editar')->name('gestor_mural_imagem_editar');
  $auth->get('/:cod_inep/mural/imagens/:id' => $mi_check)->to('gestor_mural#imagem_arquivo')->name('gestor_mural_imagem');
  $auth->post('/:cod_inep/mural/imagens/:id/repor' => $mi_check)->to('gestor_mural#imagem_repor')->name('gestor_mural_imagem_repor');
  $auth->delete('/:cod_inep/mural/imagens/:id' => $mi_check)->to('gestor_mural#imagem_apagar')->name('gestor_mural_imagem_apagar');
  $auth->get('/:cod_inep/mural/:tipo/:origem_id' => $mu_check)->to('gestor_mural#mostrar')->name('gestor_mural_mostrar');
  $auth->post('/:cod_inep/mural/:tipo/:origem_id/publicar' => $mu_check)->to('gestor_mural#publicar')->name('gestor_mural_publicar');
  $auth->post('/:cod_inep/mural/:tipo/:origem_id/despublicar' => $mu_check)->to('gestor_mural#despublicar')->name('gestor_mural_despublicar');
  $auth->put('/:cod_inep/mural/:tipo/:origem_id/campos' => $mu_check)->to('gestor_mural#campos')->name('gestor_mural_campos');

  $auth->get('/:cod_inep/manutencao' => $check)->to('gestor_manutencao#listar')->name('gestor_manutencao');
  $auth->post('/:cod_inep/manutencao' => $check)->to('gestor_manutencao#criar')->name('gestor_manutencao_criar');
  $auth->put('/:cod_inep/manutencao/:id' => $mn_check)->to('gestor_manutencao#atualizar')->name('gestor_manutencao_atualizar');
  $auth->post('/:cod_inep/manutencao/:id/acao' => $mn_check)->to('gestor_manutencao#virar_acao')->name('gestor_manutencao_acao');

  # --- o dinheiro da escola (#714): a UEx que recebe o PDDE -----------------
  $auth->get('/:cod_inep/pdde/uex' => $check)->to('gestor_pdde#mostrar')->name('gestor_pdde_uex');
  $auth->get('/:cod_inep/pdde/uex/alternativas' => $check)
    ->to('gestor_pdde#alternativas')->name('gestor_pdde_uex_alternativas');
  $auth->put('/:cod_inep/pdde/uex' => $check)->to('gestor_pdde#confirmar')->name('gestor_pdde_uex_confirmar');
  $auth->get('/:cod_inep/pdde/linha-do-tempo' => $check)
    ->to('gestor_pdde#linha_do_tempo')->name('gestor_pdde_linha_do_tempo');   # #715
  $auth->get('/:cod_inep/pdde/execucao' => $check)
    ->to('gestor_pdde#execucao')->name('gestor_pdde_execucao');   # #716
  $auth->get('/:cod_inep/pdde/prestacao' => $check)
    ->to('gestor_pdde#prestacao')->name('gestor_pdde_prestacao');   # #717
  $auth->get('/:cod_inep/pdde/prestacao/relatorio' => $check)
    ->to('gestor_pdde#prestacao_relatorio')->name('gestor_pdde_prestacao_relatorio');

  # --- o calendário da escola (#1029) ---------------------------------------
  $auth->get('/:cod_inep/calendario' => $check)->to('gestor_calendario#mostrar')->name('gestor_calendario');
  $auth->get('/:cod_inep/calendario/ics' => $check)->to('gestor_calendario#ics')->name('gestor_calendario_ics');
  # #1030: a conferência do Censo (o último publicado ao lado do anterior)
  $auth->get('/:cod_inep/censo' => $check)->to('gestor_censo#mostrar')->name('gestor_conferencia_censo');
  # #1116 (BP-01): a equipe da escola pela folha do SIOPE
  $auth->get('/:cod_inep/equipe' => $check)->to('gestor_equipe#mostrar')->name('gestor_equipe');
  # #1031: os pedidos da rede à escola (só a conta confirmada responde)
  $auth->get('/:cod_inep/pedidos' => $check)->to('gestor_pedidos#lista')->name('gestor_pedidos');
  $auth->post('/:cod_inep/pedidos/:id/responder' => [ @$check, id => qr/\d{1,18}/ ])
    ->to('gestor_pedidos#responder')->name('gestor_pedido_responder');

  # #1033: a autoavaliação da escola pelo Indique
  my $aano = [ @$check, ano => qr/\d{4}/ ];
  $auth->get('/:cod_inep/autoavaliacao' => $check)->to('gestor_autoavaliacao#lista')->name('gestor_autoavaliacao');
  $auth->get('/:cod_inep/autoavaliacao/:ano' => $aano)->to('gestor_autoavaliacao#ver')->name('gestor_autoavaliacao_ver');
  $auth->put('/:cod_inep/autoavaliacao/:ano' => $aano)->to('gestor_autoavaliacao#salvar')->name('gestor_autoavaliacao_salvar');
  $auth->post('/:cod_inep/autoavaliacao/:ano/concluir' => $aano)->to('gestor_autoavaliacao#concluir')->name('gestor_autoavaliacao_concluir');
  $auth->post('/:cod_inep/autoavaliacao/:ano/reabrir' => $aano)->to('gestor_autoavaliacao#reabrir')->name('gestor_autoavaliacao_reabrir');
  $auth->post('/:cod_inep/autoavaliacao/:ano/levar-ao-plano' => $aano)
    ->to('gestor_autoavaliacao#levar_ao_plano')->name('gestor_autoavaliacao_levar');

  # --- o assessor do gestor: o perfil e os apontes (#855, épico #854) ------
  $auth->get('/:cod_inep/assessor' => $check)
    ->to('gestor_assessor#mostrar')->name('gestor_assessor');
  my $as_check = [ @$check, id => qr/\d{1,18}/ ];
  $auth->put('/:cod_inep/assessor/apontes/:id/desfecho' => $as_check)
    ->to('gestor_assessor#dispensar')->name('gestor_assessor_dispensar');
  $auth->post('/:cod_inep/assessor/apontes/:id/acao' => $as_check)
    ->to('gestor_assessor#virar_acao')->name('gestor_assessor_acao');
  $auth->post('/:cod_inep/assessor/apontes/:id/necessidade' => $as_check)
    ->to('gestor_assessor#virar_necessidade')->name('gestor_assessor_necessidade');

  # --- o que as normas do PDDE dizem sobre a ação (#840) -------------------
  my $dz_check = [ @$check, id => qr/\d{1,18}/ ];
  $auth->get('/:cod_inep/diretrizes/destinacoes' => $check)
    ->to('gestor_diretrizes#destinacoes')->name('gestor_diretrizes_destinacoes');
  $auth->post('/:cod_inep/diretrizes/consultas' => $check)
    ->to('gestor_diretrizes#criar')->name('gestor_diretrizes_criar');
  $auth->get('/:cod_inep/diretrizes/consultas/:id' => $dz_check)
    ->to('gestor_diretrizes#mostrar')->name('gestor_diretrizes_mostrar');
  $auth->put('/:cod_inep/diretrizes/consultas/:id/decisao' => $dz_check)
    ->to('gestor_diretrizes#decidir')->name('gestor_diretrizes_decidir');

  # --- planos de gestão (#369): plano -> objetivos -> metas e ações ----------
  my $pl_check  = [ @$check, id => qr/\d{1,18}/ ];
  my $pl_filho  = sub ($nome) { [ @$pl_check, $nome => qr/\d{1,18}/ ] };

  $auth->get('/:cod_inep/planos' => $check)->to('gestor_planos#index')->name('gestor_planos');
  # literal antes de /:id (o :id só casa dígitos, mas a ordem deixa explícito).
  $auth->get('/:cod_inep/planos/indicadores' => $check)
    ->to('gestor_planos#indicadores')->name('gestor_planos_indicadores');
  $auth->get('/:cod_inep/planos/evidencias/origens' => $check)
    ->to('gestor_planos#evidencia_origens')->name('gestor_planos_evidencia_origens');
  $auth->post('/:cod_inep/planos' => $check)->to('gestor_planos#create')->name('gestor_planos_create');
  $auth->get('/:cod_inep/planos/:id' => $pl_check)->to('gestor_planos#show')->name('gestor_planos_show');
  $auth->put('/:cod_inep/planos/:id' => $pl_check)->to('gestor_planos#update')->name('gestor_planos_update');
  $auth->delete('/:cod_inep/planos/:id' => $pl_check)->to('gestor_planos#destroy')->name('gestor_planos_destroy');
  $auth->get('/:cod_inep/planos/:id/relatorio' => $pl_check)
    ->to('gestor_planos#relatorio')->name('gestor_planos_relatorio');
  $auth->get('/:cod_inep/planos/:id/auditoria' => $pl_check)
    ->to('gestor_planos#auditoria')->name('gestor_planos_auditoria');

  $auth->post('/:cod_inep/planos/:id/metas/:mid/medicoes' => $pl_filho->('mid'))
    ->to('gestor_planos#medicao_create')->name('gestor_planos_medicao_create');
  $auth->delete('/:cod_inep/planos/:id/metas/:mid/medicoes/:medid' => [ @{ $pl_filho->('mid') }, medid => qr/\d{1,18}/ ])
    ->to('gestor_planos#medicao_destroy')->name('gestor_planos_medicao_destroy');

  # evidências (#372): só criar e excluir (não há o que editar num vínculo).
  $auth->post('/:cod_inep/planos/:id/evidencias' => $pl_check)
    ->to('gestor_planos#evidencia_create')->name('gestor_planos_evidencia_create');
  $auth->delete('/:cod_inep/planos/:id/evidencias/:eid' => $pl_filho->('eid'))
    ->to('gestor_planos#evidencia_destroy')->name('gestor_planos_evidencia_destroy');

  for my $f ([ objetivos => 'objetivo', 'oid' ], [ metas => 'meta', 'mid' ], [ acoes => 'acao', 'aid' ]) {
    my ($rota, $acao, $param) = @$f;
    $auth->post("/:cod_inep/planos/:id/$rota" => $pl_check)
      ->to("gestor_planos#${acao}_create")->name("gestor_planos_${acao}_create");
    $auth->put("/:cod_inep/planos/:id/$rota/:$param" => $pl_filho->($param))
      ->to("gestor_planos#${acao}_update")->name("gestor_planos_${acao}_update");
    $auth->delete("/:cod_inep/planos/:id/$rota/:$param" => $pl_filho->($param))
      ->to("gestor_planos#${acao}_destroy")->name("gestor_planos_${acao}_destroy");
  }
}

1;
