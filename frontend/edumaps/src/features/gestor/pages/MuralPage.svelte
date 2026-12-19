<script>
  // src/features/gestor/pages/MuralPage.svelte
  //
  // #1010: o Mural Público da escola na sua própria página. Antes os cartões
  // (contador e contestações, identidade, galeria) ocupavam o meio do painel
  // do gestor, com os formulários; agora o painel só aponta o que pede ação
  // (na frase-resposta) e a edição mora aqui.
  import { onMount } from "svelte";
  import MuralContadorCard from "../components/mural/MuralContadorCard.svelte";
  import MuralIdentidadeCard from "../components/mural/MuralIdentidadeCard.svelte";   // #980
  import MuralGaleriaCard from "../components/mural/MuralGaleriaCard.svelte";         // #981
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";

  let inep = $state(null);
  let carregando = $state(true);
  let error = $state(null);

  onMount(async () => {
    if (!restaurarSessao()) {
      error = "Entre com a conta da escola para cuidar do Mural.";
      carregando = false;
      return;
    }
    try {
      inep = (await fetchMe()).cod_inep;
    } catch (err) {
      error =
        err instanceof ApiError && err.status === 401
          ? "Entre com a conta da escola para cuidar do Mural."
          : "Não foi possível abrir o Mural da escola.";
    } finally {
      carregando = false;
    }
  });
</script>

<div class="mx-auto max-w-5xl space-y-6" data-testid="gestor-mural-pagina">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">Painel do gestor</p>
      <h1 class="text-pagina font-semibold text-tinta">O Mural da escola</h1>
      <p class="mt-1 max-w-prose text-gray-700">
        O que a escola publica sobre o próprio trabalho, a foto, as redes sociais e a galeria. Publicar é voluntário.
      </p>
    </div>
    <a href={inep ? `/gestor/painel?inep=${inep}` : "/gestor"} class="text-sm text-acao underline underline-offset-2 hover:no-underline">Voltar ao painel</a>
  </header>

  {#if carregando}
    <p class="text-gray-600">Abrindo o Mural…</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error} <a class="text-acao underline" href="/gestor">Entrar</a></p>
  {:else if inep}
    <MuralContadorCard {inep} />
    <MuralIdentidadeCard {inep} />
    <MuralGaleriaCard {inep} />
  {/if}
</div>
