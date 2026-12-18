package EduMaps::Controller::Admin;
use Mojo::Base 'EduMaps::Controller::Base', -signatures;
use utf8;
use Mojo::JSON ();

# API administrativa da plataforma (/api/admin/...) — Painel de Configuração.
# Exige sessão de gestor com access_role = 'admin' (under admin#_require_admin,
# registrado no Plugin::API::Admin e reutilizando o _require_admin do
# Controller::Gestor). Exposição mínima: árvore de config, leitura/validação e
# gravação de itens — segredos nunca saem em claro (apenas { set: 0|1 }).
use EduMaps::Bots::Telegram;

# GET /api/admin/config/tree — árvore de configuração com estados.
sub config_tree ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  $self->render(json => $model->config_tree);
}

# GET /api/admin/config/ajuda — a ajuda do painel, item a item (#887).
sub config_ajuda ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  $self->render(json => $model->config_ajuda);
}

# GET /api/admin/config/:key — detalhe de uma folha (mascarado se segredo).
sub config_show ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  my $key   = $self->param('key');
  return $self->_render_not_found_config unless $model->is_config_key($key);

  my $item = $model->config_item($key);
  return $self->_render_not_found_config unless $item;
  $self->render(json => $item);
}

# PUT /api/admin/config/:key — grava o valor { value: ... }.
sub config_update ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  my $key   = $self->param('key');
  return $self->_render_not_found_config unless $model->is_config_key($key);

  my $input = $self->req->json;
  $input ||= {};
  return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400)
    unless ref $input eq 'HASH' && exists $input->{value};

  my $result = $model->config_validate($key, $input->{value});
  if ($result->{error}) {
    return $self->render(json => { error => $result->{error} }, status => 400);
  }

  my $updated_by = $self->stash('gestor')
    ? ($self->stash('gestor')->{email} // $self->stash('gestor')->{nome} // 'admin')
    : 'admin';
  my $ok = $self->_guard_config(sub { $model->config_put($key, $input->{value}, $updated_by) });
  return if $self->stash('guard_rendered');
  return $self->render(
    json => { error => 'Não foi possível salvar a configuração.' },
    status => 500,
  ) unless $ok;

  $self->render(json => $model->config_item($key));
}

# POST /api/admin/config/:key/validate — valida um valor sem gravar.
sub config_validate ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  my $key   = $self->param('key');
  return $self->_render_not_found_config unless $model->is_config_key($key);

  my $input = $self->req->json;
  $input ||= {};
  my $result = ref $input eq 'HASH'
    ? $model->config_validate($key, $input->{value})
    : { error => 'Corpo JSON inválido.' };
  if ($result->{error}) {
    return $self->render(json => { error => $result->{error} }, status => 400);
  }
  $self->render(json => { ok => 1, value => $key =~ /integrations\.assistant_censo\.api_key/ ? '[validada]' : $result->{value} });
}

# POST /api/admin/bot/telegram/test — envia uma mensagem de teste real para o
# chat configurado. Usa a config da AppConfig (token decifrado em memória,
# nunca retornado). Falha alto: 400 se incompleto/desligado, 502 se a API do
# Telegram responder erro.
sub bot_telegram_test ($self) {
  my $model = $self->instantiate_model(model => 'AppConfig');
  my $cfg   = $model->bot_telegram_config;

  return $self->render(json => {
    error => 'O bot está desativado — ative "Bot ativado" antes de testar.',
  }, status => 400) unless $cfg->{enabled};

  for my $campo (qw/token chat_id/) {
    return $self->render(json => {
      error => "Configuração incompleta: falta definir "
        . ($campo eq 'token' ? 'o token do bot' : 'o chat de destino') . '.',
    }, status => 400) unless defined $cfg->{$campo} && length $cfg->{$campo};
  }

  my $bot = EduMaps::Bots::Telegram->new(
    enabled => 1,
    config  => {
      telegram_token   => $cfg->{token},
      telegram_chat_id => $cfg->{chat_id},
    },
  );

  my $quem = $self->stash('gestor')
    ? ($self->stash('gestor')->{email} // 'admin') : 'admin';
  my $res = $bot->send_text(
    "✅ EduMaps — teste do bot Telegram.\n"
    . "Enviado pelo painel de configuração por $quem."
  );

  return $self->render(json => {
    error => 'A API do Telegram recusou a mensagem: '
      . ($res->{error} // "HTTP $res->{status}"),
  }, status => 502) unless $res->{ok};

  $self->render(json => { ok => 1, status => $res->{status} });
}

# ---------------------------------------------------------------------------
# Bot PÚBLICO do Telegram — confirmação de posse nas listas com QR (#212)
# ---------------------------------------------------------------------------
# Config em canais.telegram.* (AppConfig::telegram_publico_config); o token
# sai decifrado só em memória. Independente do bot de notificações internas
# (integrations.bot_telegram, acima).

# GET /api/admin/canais/telegram/status
#   { enabled, recebimento, bot_username,
#     webhook: { url, pending_update_count, last_error_message }   (só webhook)
#     polling: { ativo, offset } }
sub telegram_publico_status ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  my $cfg   = $model->telegram_publico_config;
  my $bot   = $cfg->{bot_username};

  my $out = {
    enabled      => $cfg->{enabled} ? 1 : 0,
    recebimento  => $cfg->{recebimento},
    bot_username => $bot,
    polling      => {
      ativo  => $self->telegram_polling_ativo,
      offset => (defined $bot && length $bot ? $model->telegram_offset($bot) : 0),
    },
  };

  if ($cfg->{recebimento} eq 'webhook' && _tem($cfg->{token})) {
    my $r = $self->_telegram_publico_bot($cfg)->api_call(getWebhookInfo => {});
    my $i = $r->{ok} && ref $r->{result} eq 'HASH' ? $r->{result} : {};
    $out->{webhook} = {
      url                  => (_tem($i->{url}) ? $i->{url} : undef),
      pending_update_count => $i->{pending_update_count} // 0,
      last_error_message   => $i->{last_error_message},
    };
    $out->{webhook}{erro} = $r->{error} unless $r->{ok};
  }

  $self->render(json => $out);
}

# POST /api/admin/canais/telegram/webhook — setWebhook com secret_token e
# allowed_updates [message]. URL: <canais.inscricao.public_base_url>
# /api/canais/telegram/webhook. 409 fora do modo webhook, bot desligado ou
# sem token/public_base_url/segredo; 502 se o Telegram recusar.
sub telegram_publico_webhook_set ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  my $cfg   = $model->telegram_publico_config;

  return $self->_conflito_telegram('O modo de recebimento não é "webhook".')
    unless $cfg->{recebimento} eq 'webhook';
  return $self->_conflito_telegram('O bot público está desativado ou sem token.')
    unless $cfg->{enabled} && _tem($cfg->{token});
  return $self->_conflito_telegram('Defina o segredo do webhook (canais.telegram.webhook_secret).')
    unless _tem($cfg->{webhook_secret});

  my $base = $model->inscricao_config->{public_base_url};
  return $self->_conflito_telegram('Defina a URL pública base (canais.inscricao.public_base_url).')
    unless _tem($base);
  $base =~ s{/+$}{};
  my $url = "$base/api/canais/telegram/webhook";

  my $r = $self->_telegram_publico_bot($cfg)->api_call(setWebhook => {
    url             => $url,
    secret_token    => $cfg->{webhook_secret},
    allowed_updates => ['message'],
  });
  return $self->_telegram_recusou($r) unless $r->{ok};

  $self->render(json => { ok => 1, url => $url });
}

# DELETE /api/admin/canais/telegram/webhook — deleteWebhook. 409 sem token;
# 502 se o Telegram recusar.
sub telegram_publico_webhook_delete ($self) {
  my $cfg = $self->instantiate_model(model => 'Canal')->telegram_publico_config;
  return $self->_conflito_telegram('O bot público está sem token.')
    unless _tem($cfg->{token});

  my $r = $self->_telegram_publico_bot($cfg)->api_call(deleteWebhook => {});
  return $self->_telegram_recusou($r) unless $r->{ok};
  $self->render(json => { ok => 1 });
}

# POST /api/admin/canais/telegram/polling — chama deleteWebhook e enfileira o
# job `telegram_polling` se não houver outro: 202 {ok, job_id}; já ativo →
# 200 {ok, ja_ativo:1}; fora do modo polling ou bot desligado/incompleto → 409.
sub telegram_publico_polling ($self) {
  my $cfg = $self->instantiate_model(model => 'Canal')->telegram_publico_config;

  return $self->_conflito_telegram('O modo de recebimento não é "polling".')
    unless $cfg->{recebimento} eq 'polling';
  return $self->_conflito_telegram('O bot público está desativado ou incompleto (token e usuário do bot).')
    unless $cfg->{enabled} && _tem($cfg->{token}) && _tem($cfg->{bot_username});

  my $r = $self->telegram_polling_start(delete_webhook => 1, config => $cfg);
  return $self->render(json => { ok => 1, ja_ativo => 1 }) if $r->{ja_ativo};
  $self->render(status => 202, json => { ok => 1, job_id => $r->{job_id} });
}

# ---------------------------------------------------------------------------
# Retenção (LGPD) das listas com QR (#214, RF-207)
# ---------------------------------------------------------------------------

# GET /api/admin/canais/retencao — 200 {enabled, metadados_dias,
# pendentes_dias, listas_inativas_meses, ultima_execucao {em, metadados,
# pendentes, listas_inativas} | null, agendado}.
sub canais_retencao_status ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  my $pub   = $model->retencao_publica;
  $self->render(json => {
    %$pub,
    ultima_execucao => scalar($model->retencao_ultima_execucao),
    agendado        => $self->canais_retencao_agendado ? \1 : \0,
  });
}

# POST /api/admin/canais/retencao/executar — execução avulsa (não reagenda):
# 202 {ok:1, job_id}.
sub canais_retencao_executar ($self) {
  my $id = $self->helpers->canais_retencao_executar;
  $self->render(status => 202, json => { ok => 1, job_id => $id + 0 });
}

# ---------------------------------------------------------------------------
# Envio por e-mail para listas (#216, onda 2, RF-304)
# ---------------------------------------------------------------------------

# GET /api/admin/canais/envios — 200 {limites, escolas: [...]}.
sub canais_envios_painel ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  $self->render(json => $model->envio_admin_painel);
}

# POST /api/admin/canais/envios/suspensoes {cod_inep, motivo} → 201
# {suspensao} · 400 · 409 (já suspensa). Envios em curso passam a suspenso.
sub canais_envios_suspender ($self) {
  my $input = $self->_json_hash
    // return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400);
  my $model = $self->instantiate_model(model => 'Canal');
  my $r = $model->envio_suspender(
    cod_inep => (defined $input->{cod_inep} && !ref $input->{cod_inep}
                 ? "$input->{cod_inep}" : undef),
    motivo   => $input->{motivo},
    admin_id => ($self->stash('gestor') // {})->{id},
  );
  return $self->render(json => { error => $r->{error} }, status => $r->{status} // 400)
    if $r->{error};
  $self->render(status => 201, json => $r);
}

# POST /api/admin/canais/envios/suspensoes/:cod_inep/reativar → 200 {ok:1,
# envios_retomados} · 404 (sem suspensão ativa). Cada envio suspenso volta a
# agendado (nunca começou) ou enviando e é reenfileirado; o job pendente
# anterior (se ainda na fila) é removido para não haver duas cadeias.
sub canais_envios_reativar ($self) {
  my $model  = $self->instantiate_model(model => 'Canal');
  my $minion = $self->app->minion;
  my $r = $model->envio_reativar(
    cod_inep => $self->param('cod_inep'),
    admin_id => ($self->stash('gestor') // {})->{id},
    enqueue  => sub ($id, $delay, $anterior) {
      if ($anterior) {
        eval {
          my $j = $minion->job($anterior);
          $j->remove if $j && $j->info->{state} eq 'inactive';
        };
      }
      return $self->canais_envio_enfileirar($id, $delay);
    },
  );
  return $self->render(json => { error => 'Nenhuma suspensão ativa para esta escola.' },
                       status => 404) unless $r;
  $self->render(json => { ok => 1, envios_retomados => $r->{envios_retomados} + 0 });
}

sub _tem ($v) { return defined $v && !ref $v && length $v ? 1 : 0 }

sub _telegram_publico_bot ($self, $cfg) {
  return EduMaps::Bots::Telegram->new(
    enabled => 1,
    config  => { telegram_token => $cfg->{token} },
    ua      => $self->canais_ua,
  );
}

sub _conflito_telegram ($self, $msg) {
  $self->render(json => { error => $msg }, status => 409);
}

sub _telegram_recusou ($self, $r) {
  $self->render(json => {
    error => 'A API do Telegram recusou o pedido: '
      . ($r->{error} // "HTTP " . ($r->{status} // 0)),
  }, status => 502);
}

# GET /api/admin/telemetry/overview — KPIs do fluxo de acesso de sessão
# (logins, sessões, rotas, buscas, série temporal). Só agregados; nunca IP,
# User-Agent, texto digitado ou sessão individual. `window` é validado contra
# a whitelist (6h/12h/24h/hoje/7d/30d).
sub telemetry_overview ($self) {
  my $model  = $self->instantiate_model(model => 'AdminTelemetry');
  my $window = $self->param('window') // '24h';
  return $self->render(json => { error => "Janela inválida: '$window'." }, status => 400)
    unless $model->is_window($window);

  my $data = eval { $model->overview({ window => $window }) };
  unless ($data) {
    $self->app->log->error('Admin::Telemetry error: ' . ($@ || 'erro desconhecido'));
    return $self->render(json => { error => 'Não foi possível gerar a telemetria.' }, status => 500);
  }

  $self->render(json => $data);
}

# ---------------------------------------------------------------------------
# helpers
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# Consentimento versionado da autoinscrição (#214, RF-208)
# ---------------------------------------------------------------------------
# Versões em clean.consentimento_versoes (Canal::Consentimento). Erros do
# modelo vêm como { error, status } (400 validação · 409 conflito).

# GET /api/admin/consentimento/versoes — todas, mais recente primeiro.
sub consentimento_versoes_index ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  $self->render(json => $model->consentimento_listar);
}

# POST /api/admin/consentimento/versoes {versao, texto} → 201 rascunho · 400 · 409.
sub consentimento_versoes_create ($self) {
  my $input = $self->_json_hash
    // return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400);
  my $model = $self->instantiate_model(model => 'Canal');
  my $r = $model->consentimento_criar_rascunho(
    versao     => $input->{versao},
    texto      => $input->{texto},
    criado_por => ($self->stash('gestor') // {})->{id},
  );
  return $self->render(json => { error => $r->{error} }, status => $r->{status} // 400)
    if $r->{error};
  $self->render(status => 201, json => $r);
}

# PUT /api/admin/consentimento/versoes/:id {versao?, texto?} → 200 · 400 · 404 · 409.
sub consentimento_versoes_update ($self) {
  my $input = $self->_json_hash
    // return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400);
  my %campos = map { $_ => $input->{$_} } grep { exists $input->{$_} } qw(versao texto);
  my $model = $self->instantiate_model(model => 'Canal');
  my $r = $model->consentimento_editar_rascunho($self->param('id'), %campos);
  return $self->_render_versao_not_found unless $r;
  return $self->render(json => { error => $r->{error} }, status => $r->{status} // 400)
    if $r->{error};
  $self->render(json => $r);
}

# POST /api/admin/consentimento/versoes/:id/publicar → 200 (vigente) · 404 · 409.
sub consentimento_versoes_publicar ($self) {
  my $model = $self->instantiate_model(model => 'Canal');
  my $r = $model->consentimento_publicar($self->param('id'));
  return $self->_render_versao_not_found unless $r;
  return $self->render(json => { error => $r->{error} }, status => $r->{status} // 409)
    if $r->{error};
  $self->render(json => $r);
}

sub _render_versao_not_found ($self) {
  $self->render(json => { error => 'Versão de consentimento não encontrada.' }, status => 404);
}

# Corpo JSON como hashref, ou undef se ausente/ inválido.
sub _json_hash ($self) {
  my $input = eval { $self->req->json };
  return ref $input eq 'HASH' ? $input : undef;
}

sub _render_not_found_config ($self) {
  $self->render(json => { error => 'Chave de configuração não encontrada.' }, status => 404);
}

sub _guard_config ($self, $code) {
  $self->stash(guard_rendered => undef);
  my ($ok, @out) = eval { (1, $code->()) };
  unless ($ok) {
    my $err = $@ || '';
    $self->app->log->error("Admin::AppConfig error: $err");
    if ($err =~ /EDUMAPS_CONFIG_MASTER_KEY/) {
      $self->render(
        json => { error => 'A chave mestra do servidor não está configurada (EDUMAPS_CONFIG_MASTER_KEY).' },
        status => 500,
      );
      $self->stash(guard_rendered => 1);
      return;
    }
    return $self->render(json => { error => 'Chave de configuração desconhecida.' }, status => 404)
      if $err =~ /desconhecida/;
    $self->render(json => { error => 'Erro interno ao salvar a configuração.' }, status => 500);
    $self->stash(guard_rendered => 1);
    return;
  }
  return $out[0];
}


# ---------------------------------------------------------------------------
# contas de rede (#394): criar, convidar, conceder e revogar vínculos
# ---------------------------------------------------------------------------

sub _rede_executar ($self, $code, $status = 200) {
  my $out = eval { $code->($self->instantiate_model(model => 'Pesquisa')) };
  if (my $err = $@) {
    if (ref $err && eval { $err->isa('EduMaps::Roles::Business::Pesquisa::Rede::Erro') }) {
      return $self->render(json => { error => $err->mensagem }, status => $err->status);
    }
    $self->app->log->error("Admin rede: $err");
    return $self->render(json => { error => 'Não foi possível concluir a operação.' }, status => 500);
  }
  $self->render(json => $out, status => $status);
}

sub _rede_json ($self) {
  my $in = eval { $self->req->json };
  return ref $in eq 'HASH' ? $in : undef;
}

sub rede_contas_index ($self) {
  $self->_rede_executar(sub ($m) { { contas => $m->rede_contas } });
}

# POST { nome, email, cargo } -> 201 { conta, convite: { token, expira_em } }
# O token só aparece nesta resposta (o banco guarda o hash): o admin copia o
# link e envia à pessoa.
sub rede_conta_create ($self) {
  my $in = $self->_rede_json or return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400);
  my %erros;
  my $nome  = ($in->{nome}  // '') =~ s/^\s+|\s+$//gr;
  my $email = ($in->{email} // '') =~ s/^\s+|\s+$//gr;
  my $cargo = ($in->{cargo} // '') =~ s/^\s+|\s+$//gr;
  $erros{nome}  = 'obrigatório (até 120 caracteres)' unless length $nome && length $nome <= 120;
  $erros{email} = 'e-mail inválido' unless $email =~ /^[\w.+\-]+@[\w.\-]+\.[A-Za-z]{2,}$/ && length $email <= 254;
  $erros{cargo} = 'até 80 caracteres' if length $cargo > 80;
  return $self->render(json => { error => 'Dados inválidos', campos => \%erros }, status => 400) if %erros;
  my $ator = $self->stash('gestor')->{id};
  $self->_rede_executar(sub ($m) {
    $m->rede_conta_criar($ator, { nome => $nome, email => $email, cargo => (length $cargo ? $cargo : undef) });
  }, 201);
}

sub rede_convite_create ($self) {
  my $ator = $self->stash('gestor')->{id};
  $self->_rede_executar(sub ($m) { $m->rede_convite_gerar($ator, $self->param('id')) }, 201);
}

# POST { tp_dependencia: 2|3, co_municipio: 7 dígitos }
sub rede_vinculo_create ($self) {
  my $in = $self->_rede_json or return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400);
  my ($tp, $mun) = @{$in}{qw(tp_dependencia co_municipio)};
  return $self->render(json => { error => 'Informe a dependência (2 ou 3) e o código IBGE do município (7 dígitos).' }, status => 400)
    unless defined $tp && "$tp" =~ /^\d$/ && defined $mun && "$mun" =~ /^\d{7}$/;
  my $ator = $self->stash('gestor')->{id};
  $self->_rede_executar(sub ($m) { $m->rede_vinculo_conceder($ator, $self->param('id'), $tp, $mun) }, 201);
}

sub rede_vinculo_destroy ($self) {
  my $ator = $self->stash('gestor')->{id};
  $self->_rede_executar(sub ($m) {
    $m->rede_vinculo_revogar($ator, $self->param('vid'));
    { revogado => Mojo::JSON::true };
  });
}

sub rede_auditoria ($self) {
  $self->_rede_executar(sub ($m) { { auditoria => $m->rede_auditoria($self->param('id')) } });
}


# #869: as janelas de adesão nacionais aos programas do PDDE (sem rede).
sub adesoes ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  $self->render(json => { programas => $M->programas,
    janelas => $M->listar($self->app->schema->storage->dbh, [], todas => scalar $self->param('todas')) });
}

sub adesao_criar ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  my ($d, $erro) = $M->validar($self->req->json);
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my $dbh = $self->app->schema->storage->dbh;
  my $id = eval { $M->criar($dbh, ($self->stash('gestor') // {})->{id}, $d) }
    or return $self->render(json => { error => 'Data inexistente.' }, status => 400);
  $self->render(json => { id => $id, janelas => $M->listar($dbh, []) }, status => 201);
}

sub adesao_remover ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  my $dbh = $self->app->schema->storage->dbh;
  return $self->render(json => { error => 'Janela nacional não encontrada.' }, status => 404)
    unless $M->remover($dbh, $self->param('id'));
  $self->render(json => { janelas => $M->listar($dbh, []) });
}


# #993 (rodada PD): a trilha de formação em gestão. A administração cadastra
# as ofertas nacionais e as de UF (as das redes, cada rede cadastra).
sub _hoje { my @t = localtime; sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3] }

sub _formacoes_lista ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  return { aviso => $M->aviso, ufs => \@EduMaps::Model::FormacoesGestao::UFS,
    formacoes => $M->para_admin($self->app->schema->storage->dbh, _hoje()) };
}

sub formacoes ($self) { $self->render(json => $self->_formacoes_lista) }

sub formacao_criar ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  my ($d, $erro) = $M->validar($self->req->json, _hoje(), uf => 1);
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my $id = $M->criar($self->app->schema->storage->dbh, ($self->stash('gestor') // {})->{id}, $d);
  $self->render(json => { id => $id, %{ $self->_formacoes_lista } }, status => 201);
}

sub formacao_editar ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  my ($d, $erro) = $M->validar($self->req->json, _hoje(), uf => 1);
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  return $self->render(json => { error => 'Formação nacional ou de UF não encontrada.' }, status => 404)
    unless $M->atualizar($self->app->schema->storage->dbh, ($self->stash('gestor') // {})->{id}, $self->param('id'), $d);
  $self->render(json => $self->_formacoes_lista);
}

sub formacao_remover ($self) {
  require EduMaps::Model::FormacoesGestao;
  return $self->render(json => { error => 'Formação nacional ou de UF não encontrada.' }, status => 404)
    unless EduMaps::Model::FormacoesGestao->remover($self->app->schema->storage->dbh, $self->param('id'));
  $self->render(json => $self->_formacoes_lista);
}

1;