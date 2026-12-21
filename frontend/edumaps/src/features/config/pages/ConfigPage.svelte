<!-- src/features/config/pages/ConfigPage.svelte -->
<script>
  // Painel de Configuração do EduMaps (administrativo). Exige sessão de gestor
  // com access_role = 'admin'. Árvore em GET /api/admin/config/tree e editor
  // por folha (PUT/POST validate). Folhas desabilitadas aparecem como "Em breve".
  import { onMount } from "svelte";
  import { getConfigTree, getConfigItem, updateConfigItem, validateConfigItem } from "../api/configApi.js";
  import { fetchMe, logoutGestor } from "@/features/gestor/api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";
  import ConfigArvore from "../components/ConfigArvore.svelte";
  import ConfigEditor from "../components/ConfigEditor.svelte";
  import TelegramPublicoStatus from "../components/TelegramPublicoStatus.svelte";
  import RetencaoStatus from "../components/RetencaoStatus.svelte";
  import EnviosAdmin from "../components/EnviosAdmin.svelte";
  import WhatsappRedesAdmin from "../components/WhatsappRedesAdmin.svelte";
  import { link } from "@/app/router.svelte.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);

  let tree = $state(null);
  let categorias = $derived(tree?.categories ?? []);
  let selecionada = $state(null);
  let item = $state(null);
  let salvando = $state(false);
  // Folha do grupo "Telegram (bot público)" → painel de status/ações do bot.
  let grupoTelegramPublico = $derived(selecionada?.startsWith("canais.telegram.") ?? false);
  // Incrementa ao salvar uma folha do bot público: remonta o painel de status.
  let revisaoTelegram = $state(0);
  // Folha do grupo "Retenção (LGPD)" → painel de prazos/última execução (#214).
  let grupoRetencao = $derived(selecionada?.startsWith("canais.retencao.") ?? false);
  let revisaoRetencao = $state(0);
  // Folha do grupo "Envios" → painel de volume/suspensões por escola (#216).
  let grupoEnvio = $derived(selecionada?.startsWith("canais.envio.") ?? false);
  let grupoWhatsappRede = $derived(selecionada?.startsWith("canais.whatsapp_rede.") ?? false);   // #1032
  let revisaoEnvio = $state(0);

  const onApiError = (err, padrao) => {
    if (err instanceof ApiError && (err.status === 401)) {
      precisaLogin = true;
      return "";
    }
    if (err instanceof ApiError && err.status === 403) {
      semPermissao = true;
      return "";
    }
    return err instanceof ApiError ? err.message : padrao;
  };

  async function carregarTree() {
    try {
      tree = await getConfigTree();
    } catch (err) {
      error = onApiError(err, "Não foi possível carregar a configuração.");
    }
  }

  function achatar(node, alvo = []) {
    if (node.children?.length) {
      for (const c of node.children) achatar(c, alvo);
    } else {
      alvo.push(node);
    }
    return alvo;
  }

  async function carregarItem(key) {
    selecionada = key;
    item = null;
    try {
      item = await getConfigItem(key);
    } catch (err) {
      addToast(onApiError(err, "Não foi possível carregar o item."), "error");
    }
  }

  async function salvar(key, valor) {
    salvando = true;
    try {
      item = await updateConfigItem(key, valor);
      addToast("Configuração salva.", "success");
      if (key.startsWith("canais.telegram.")) revisaoTelegram += 1;
      if (key.startsWith("canais.retencao.")) revisaoRetencao += 1;
      if (key.startsWith("canais.envio.")) revisaoEnvio += 1;
      await carregarTree();
    } finally {
      salvando = false;
    }
  }

  async function validar(key, valor) {
    return validateConfigItem(key, valor);
  }

  // Encontra a folha na árvore e seleciona a primeira habilitada (Chaves).
  async function iniciar() {
    await carregarTree();
    if (!tree) return;
    const folhas = [];
    for (const cat of tree.categories) achatar(cat, folhas);
    const habilitada = folhas.find((f) => f.enabled && f.key !== selecionada);
    if (!item && habilitada) await carregarItem(habilitada.key);
  }

  onMount(() => {
    if (restaurarSessao()) {
      fetchMe()
        .then((me) => {
          if (me.access_role !== "admin") {
            semPermissao = true;
            carregando = false;
            return;
          }
          return iniciar().finally(() => {
            carregando = false;
          });
        })
        .catch((err) => {
          carregando = false;
          if (err instanceof ApiError && err.status === 401) precisaLogin = true;
          else error = err?.message ?? "Não foi possível carregar a configuração.";
        });
    } else {
      precisaLogin = true;
      carregando = false;
    }
  });

  function onLogin() {
    restaurarSessao();
    carregando = true;
    semPermissao = false;
    precisaLogin = false;
    fetchMe()
      .then((me) => {
        if (me.access_role !== "admin") {
          semPermissao = true;
          carregando = false;
          return;
        }
        return iniciar().finally(() => {
          carregando = false;
        });
      })
      .catch(() => {
        carregando = false;
      });
  }

  function sair() {
    logoutGestor().finally(() => {
      clearSessaoToken();
      precisaLogin = true;
    });
  }
</script>

<div class="space-y-5">
  {#if !precisaLogin && !semPermissao}
    <header class="flex items-center justify-between flex-wrap gap-3">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Painel de Configuração</h1>
        <p class="text-sm text-gray-600 mt-1">
          Configurações gerais da plataforma, feitas pela administração da instalação.
        </p>
      </div>
      <div class="flex items-center gap-2">
      <a
        href="/config/consentimento"
        data-tour="config-consentimento"
        use:link
        class="px-4 py-2 border border-indigo-200 text-indigo-700 text-sm font-medium rounded-md hover:bg-indigo-50"
      >
        Versões do consentimento
      </a>
      <a
        href="/config/rede"
        use:link
        class="px-4 py-2 border border-indigo-200 text-indigo-700 text-sm font-medium rounded-md hover:bg-indigo-50"
      >
        Contas de rede
      </a>
      <a
        href="/config/adesoes"
        use:link
        class="px-4 py-2 border border-indigo-200 text-indigo-700 text-sm font-medium rounded-md hover:bg-indigo-50"
      >
        Janelas de adesão
      </a>
      <a
        href="/config/formacoes"
        use:link
        class="px-4 py-2 border border-indigo-200 text-indigo-700 text-sm font-medium rounded-md hover:bg-indigo-50"
      >
        Formação em gestão
      </a>
      <a
        href="/config/ajuda"
        target="_blank"
        rel="noopener"
        data-tour="config-ajuda"
        class="px-4 py-2 border border-indigo-200 text-indigo-700 text-sm font-medium rounded-md hover:bg-indigo-50"
      >
        Ajuda
      </a>
      <button
        type="button"
        onclick={sair}
        class="px-4 py-2 border border-gray-300 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-100"
      >
        Sair
      </button>
      </div>
    </header>
  {/if}

  <div class="bg-indigo-50 border border-indigo-100 text-indigo-800 text-sm rounded-md p-3">
    Já é possível configurar <strong>Integrações</strong> (dados.gov.br, Assistente do Censo e Bot
    Telegram), <strong>Canais de comunicação</strong> e os limites do dinheiro da escola em
    <strong>Comportamento</strong>. Os itens “Em breve” ainda não têm efeito. Dúvida sobre um item? Abra a
    <a href="/config/ajuda" target="_blank" rel="noopener" class="underline font-medium">Ajuda</a>.
  </div>

  {#if carregando}
    <div class="text-center py-12">
      <p class="text-gray-500">Carregando configuração…</p>
    </div>
  {:else if precisaLogin}
    <GestorLoginCard
      onLogin={onLogin}
      titulo="Entrar como administrador"
      mensagem={precisaLogin ? "Entre para acessar as configurações da plataforma." : null}
      descricao="Use o e-mail e a senha de um gestor com perfil de administração."
    />
  {:else if semPermissao}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4">
      Esta área é restrita a administradores da instalação.
    </div>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4">{error}</div>
  {:else}
    <div class="grid lg:grid-cols-3 gap-5" data-tour="config-grade">
      <section class="border border-gray-200 rounded-lg p-3 bg-white" data-tour="config-categorias">
        <h2 class="font-semibold text-gray-800 mb-1">Categorias</h2>
        <ConfigArvore categories={categorias} {selecionada} onSelecionarItem={carregarItem} />
      </section>
      <section class="lg:col-span-2 border border-gray-200 rounded-lg p-4 bg-white" data-tour="config-editor">
        <ConfigEditor {item} {salvando} onSalvar={salvar} onValidar={validar} />
        {#if grupoTelegramPublico}
          {#key revisaoTelegram}
            <TelegramPublicoStatus />
          {/key}
        {/if}
        {#if grupoRetencao}
          {#key revisaoRetencao}
            <RetencaoStatus />
          {/key}
        {/if}
        {#if grupoEnvio}
          {#key revisaoEnvio}
            <EnviosAdmin />
          {/key}
        {/if}
        {#if grupoWhatsappRede}
          <WhatsappRedesAdmin />
        {/if}
      </section>
    </div>
  {/if}
</div>