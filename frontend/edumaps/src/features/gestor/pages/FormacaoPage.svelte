<script>
  // src/features/gestor/pages/FormacaoPage.svelte
  //
  // #993 (rodada PD, PD-06): "onde faço as 80 horas?". A trilha curta de
  // formação em gestão escolar: as ofertas da rede da escola, da UF e as
  // nacionais, com o link oficial. O EduMaps aponta a oferta: a inscrição e
  // o curso são no site de quem oferece.
  import { onMount } from "svelte";
  import { getFormacoes } from "../api/gestorFormacoesApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import FormacoesLista from "../components/FormacoesLista.svelte";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let dados = $state(null);

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semAcesso = false;
    try {
      const me = await fetchMe();
      dados = await getFormacoes(me.cod_inep);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar as formações.";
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
      <h1 class="text-2xl font-bold text-gray-900">Formação em gestão escolar</h1>
      <p class="text-sm text-gray-600 mt-1">Onde fazer a formação em gestão: as ofertas da sua rede, da UF e as nacionais.</p>
    </div>
    <a href="/gestor/painel" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Painel</a>
  </header>

  {#if carregando}
    <p class="text-gray-500">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">
      Esta página é da conta da escola.
    </div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else}
    <p class="rounded-md bg-gray-50 border border-gray-200 text-gray-700 text-sm p-3" data-testid="formacao-aviso">{dados.aviso}</p>
    {#if dados.rede_oculta}
      <!-- #999 (GM-05): o nacional e a UF aparecem; a formação da rede espera a confirmação. -->
      <p class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-3" data-testid="formacao-rede-oculta">
        {#if dados.rede_oculta.situacao === "recusada"}
          A formação da sua rede não aparece: a secretaria{dados.rede_oculta.rede ? ` (${dados.rede_oculta.rede})` : ""} não reconheceu
          esta conta como da escola. Fale com a secretaria.
        {:else}
          A formação da sua rede aparece depois que a secretaria{dados.rede_oculta.rede ? ` (${dados.rede_oculta.rede})` : ""} confirmar
          esta conta. Abaixo, as ofertas nacionais e as da UF.
        {/if}
      </p>
    {/if}
    {#if dados.formacoes.length}
      <FormacoesLista formacoes={dados.formacoes} />
      {#if dados.formacoes.some((f) => f.indicada_pela_rede)}
        <p class="text-xs text-gray-500" data-testid="formacao-indicada-nota">
          "A sua rede indica" é o que a secretaria declarou às escolas. Não diz se o curso conta para a carreira: pergunte à secretaria.
        </p>
      {/if}
    {:else}
      <p class="text-sm text-gray-600" data-testid="formacao-vazia">
        Ainda não há formação cadastrada para a sua escola. As ofertas entram aqui depois de conferidas no site oficial, pela
        administração do EduMaps e pela sua rede.
      </p>
    {/if}
  {/if}
</div>
