<script>
  // src/features/gestor/pages/ConferenciaCensoPage.svelte
  //
  // #1030 (rodada OP, OP-04): "o Censo deste ano vai sair certo?". O que a
  // escola declarou no último Censo publicado, ao lado do anterior, com aviso
  // nas mudanças fortes, para a diretora conferir ANTES de abrir o
  // Educacenso. Só o que o INEP publicou: o EduMaps não escreve no Educacenso
  // e não recebe correção.
  import { onMount, tick } from "svelte";
  import { getConferenciaCenso } from "../api/gestorCensoApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Resposta } from "@/shared/ui";
  import ConferenciaTabelas from "@/features/censo/components/ConferenciaTabelas.svelte";
  import { respostaEscola } from "@/features/censo/utils/conferencia.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let dados = $state(null);
  let abertas = $state({ matriculas: true, escola: false, infra: false });

  const resposta = $derived(dados ? respostaEscola(dados) : null);

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semAcesso = false;
    try {
      const me = await fetchMe();
      dados = await getConferenciaCenso(me.cod_inep);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar a conferência do Censo.";
    } finally {
      carregando = false;
    }
  }

  async function imprimir() {
    abertas = { matriculas: true, escola: true, infra: true };
    await tick();
    window.print();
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

<div class="mx-auto max-w-4xl space-y-2" data-testid="gestor-censo">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">{dados?.escola?.nome ?? "A escola"}</p>
      <h1 class="text-pagina font-semibold text-tinta">A conferência do Censo</h1>
      {#if dados?.anterior}
        <p class="mt-1 text-gray-700">O Censo {dados.atual} ao lado do {dados.anterior}, como o INEP publicou.</p>
      {/if}
    </div>
    <p class="flex gap-4 text-sm print:hidden">
      {#if dados && !dados.sem_dados}
        <button type="button" class="text-acao underline underline-offset-2 hover:no-underline" onclick={imprimir} data-testid="conferencia-imprimir">Imprimir a folha</button>
      {/if}
      <a href="/gestor/painel" class="text-acao underline underline-offset-2 hover:no-underline">Voltar ao painel</a>
    </p>
  </header>

  {#if carregando}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <p class="text-gray-700" role="note">Esta página é da conta da escola.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if dados}
    <Resposta frase={resposta.frase} itens={resposta.itens} />

    {#if !dados.sem_dados && dados.anterior}
      <ConferenciaTabelas {dados} bind:abertas />
    {/if}

    <div class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose space-y-2 print:text-xs" data-testid="conferencia-nota">
      <p>
        <strong class="font-semibold text-tinta">Como usar:</strong> antes de abrir o Educacenso, confira com a secretaria
        da escola o que mudou. Mudança forte é a matrícula total que caiu {dados.regra.queda_pct}% ou mais (e ao menos
        {dados.regra.queda_minima} alunos), a etapa que deixou de ter matrícula e o item essencial que a escola deixou de
        ter: água potável, energia, esgoto, banheiro, cozinha, alimentação e internet. A mudança pode ser real; a folha
        só pede para conferir.
      </p>
      <p>
        O EduMaps mostra o que o INEP publicou e não escreve no Educacenso. Quem declara é a escola, no sistema do
        INEP. A gestão declarada no Censo está no cartão <a href="/gestor/painel" class="text-acao underline underline-offset-2 hover:no-underline">"A gestão da escola no Censo"</a>, no painel.
      </p>
    </div>
  {/if}
</div>
