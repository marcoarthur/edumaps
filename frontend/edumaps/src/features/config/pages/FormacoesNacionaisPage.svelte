<!-- src/features/config/pages/FormacoesNacionaisPage.svelte -->
<script>
  // #993: a trilha de formação em gestão, as ofertas nacionais e de UF (rota
  // admin /config/formacoes). Mesma proteção do /config: sessão com
  // access_role = 'admin'. A tela é a mesma das redes, no modo admin.
  import { onMount } from "svelte";
  import { listFormacoesNacionais, criarFormacaoNacional, editarFormacaoNacional, removerFormacaoNacional } from "../api/configApi.js";
  import { fetchMe } from "@/features/gestor/api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";
  import RedeFormacoes from "@/features/rede/components/RedeFormacoes.svelte";

  const api = { listar: listFormacoesNacionais, criar: criarFormacaoNacional, editar: editarFormacaoNacional, remover: removerFormacaoNacional };

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semPermissao = false;
    try {
      const me = await fetchMe();
      if (me.access_role !== "admin") semPermissao = true;
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível conferir a sessão.";
    } finally {
      carregando = false;
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-6 max-w-4xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Formação em gestão</h1>
      <p class="text-sm text-gray-600 mt-1">A trilha curta de formação em gestão escolar: as ofertas nacionais e as da UF.</p>
    </div>
    <a href="/config" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Configurações</a>
  </header>

  {#if carregando}
    <p class="text-gray-500">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre como administrador." />
  {:else if semPermissao}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">Acesso restrito a administradores da instalação.</div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else}
    <RedeFormacoes modo="admin" {api} />
  {/if}
</div>
