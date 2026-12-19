<script>
  // src/features/rede/components/RedeSubpagina.svelte
  //
  // #1011: o molde das páginas da rede que saíram do painel (as contas, o
  // Mural e as formações): a sessão, o login, o aviso de conta de escola, o
  // título e o caminho de volta ao painel.
  import { onMount } from "svelte";
  import { getRedeMe } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";

  /** @type {{ titulo: string, intro?: string, testid?: string, children?: import('svelte').Snippet }} */
  let { titulo, intro = "", testid = "rede-subpagina", children } = $props();

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);
  let conta = $state(null);

  async function carregar() {
    carregando = true;
    precisaLogin = semPermissao = false;
    error = null;
    try {
      conta = await getRedeMe();
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível abrir a página da rede.";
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

<div class="mx-auto max-w-5xl space-y-6" data-testid={testid}>
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">Painel da rede</p>
      <h1 class="text-pagina font-semibold text-tinta">{titulo}</h1>
      {#if intro}<p class="mt-1 max-w-prose text-gray-700">{intro}</p>{/if}
    </div>
    <a href="/rede" class="text-sm text-acao underline underline-offset-2 hover:no-underline">Voltar ao painel</a>
  </header>

  {#if carregando}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard {onLogin} mensagem="Entre com a conta da rede." />
  {:else if semPermissao}
    <p class="text-gray-700" role="note">Esta página é das contas de rede (secretarias). A sua conta é de escola: use o menu <strong>Gestor</strong>.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if conta}
    {@render children?.()}
  {/if}
</div>
