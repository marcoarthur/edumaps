<script>
  // src/features/gestor/pages/PedidosPage.svelte
  //
  // #1031 (rodada OP, OP-05): "o que a rede me pediu, e até quando?". Tudo o
  // que a secretaria pediu num lugar só, cada pedido com o motivo e o prazo
  // (o cuidado da P1: não virar caixa de cobrança). Só a conta confirmada
  // pela rede vê e responde (decisão do developer, 21/12/2026).
  import { onMount } from "svelte";
  import { getPedidos } from "../api/gestorPedidosApi.js";
  import { getDocumentos } from "../api/gestorDocumentosApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Resposta, Secao } from "@/shared/ui";
  import PedidoResponder from "@/features/pedidos/components/PedidoResponder.svelte";
  import { respostaEscola, quandoVence, dataBr, ROTULO_SITUACAO } from "@/features/pedidos/utils/pedidos.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let inep = $state(null);
  let dados = $state(null);
  let documentos = $state([]);
  let abertoResponder = $state(null);
  let respondidosAberta = $state(false);

  const resposta = $derived(dados ? respostaEscola(dados) : null);
  const abertos = $derived(dados?.pedidos?.filter((p) => p.situacao === "pendente" || p.situacao === "atrasado") ?? []);
  const respondidos = $derived(dados?.pedidos?.filter((p) => p.situacao.startsWith("respondido")) ?? []);

  async function carregar() {
    carregando = !dados;
    error = null;
    precisaLogin = false;
    semAcesso = false;
    try {
      if (!inep) inep = (await fetchMe()).cod_inep;
      dados = await getPedidos(inep);
      if (dados.confirmada && dados.pedidos.length) {
        try { documentos = (await getDocumentos(inep)).documentos ?? []; } catch { documentos = []; }
      }
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar os pedidos da rede.";
    } finally {
      carregando = false;
    }
  }

  async function respondido() {
    abertoResponder = null;
    await carregar();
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

{#snippet pedidoCard(p)}
  <li id="pedido-{p.id}" class="border-t border-regua py-4 scroll-mt-24" data-testid="pedido" data-situacao={p.situacao}>
    <div class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
      <h3 class="font-semibold text-tinta">{p.titulo}</h3>
      <span class="text-sm font-medium {p.situacao === 'atrasado' ? 'text-atencao' : 'text-gray-700'}" data-testid="pedido-situacao">
        {#if p.situacao === "atrasado"}<span aria-hidden="true">▲ </span>{/if}{ROTULO_SITUACAO[p.situacao]}
      </span>
    </div>
    <p class="mt-1 text-gray-800"><span class="text-gray-600">Por quê:</span> {p.motivo}</p>
    <p class="mt-1 text-sm text-gray-700">
      {[`${p.espera_rotulo}; prazo ${dataBr(p.prazo)}`, p.situacao === "pendente" || p.situacao === "atrasado" ? ` (${quandoVence(p)})` : "", p.prazo_original ? `, o prazo era ${dataBr(p.prazo_original)}` : ""].join("")}.
    </p>
    {#if p.resposta}
      <p class="mt-2 text-sm text-gray-800" data-testid="pedido-respondido">
        <span class="text-gray-600">Respondido em {dataBr(p.respondido_em)}:</span> {p.resposta}{#if p.documento} (anexo: {p.documento.nome}){/if}
      </p>
    {/if}
    {#if abertoResponder === p.id}
      <PedidoResponder {inep} pedido={p} {documentos} onRespondido={respondido} />
    {:else}
      <button type="button" class="mt-2 text-sm text-acao underline underline-offset-2 hover:no-underline print:hidden"
        onclick={() => (abertoResponder = p.id)} data-testid="pedido-abrir">{p.resposta ? "Responder de novo" : "Responder"}</button>
    {/if}
  </li>
{/snippet}

<div class="mx-auto max-w-4xl space-y-2" data-testid="gestor-pedidos">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">A escola</p>
      <h1 class="text-pagina font-semibold text-tinta">Os pedidos da rede</h1>
    </div>
    <a href="/gestor/painel" class="text-sm text-acao underline underline-offset-2 hover:no-underline print:hidden">Voltar ao painel</a>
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

    {#if abertos.length}
      <Secao id="pedidos-abertos" titulo="A responder">
        <ul data-testid="pedidos-abertos">{#each abertos as p (p.id)}{@render pedidoCard(p)}{/each}</ul>
      </Secao>
    {/if}
    {#if respondidos.length}
      <Secao id="pedidos-respondidos" titulo="Respondidos" resumo={`${respondidos.length} ${respondidos.length === 1 ? "pedido respondido" : "pedidos respondidos"}.`}
        recolhivel bind:aberta={respondidosAberta}>
        <ul data-testid="pedidos-respondidos">{#each respondidos as p (p.id)}{@render pedidoCard(p)}{/each}</ul>
      </Secao>
    {/if}

    <p class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose" data-testid="pedidos-nota">
      Os pedidos vêm da secretaria de educação, sempre com o motivo e o prazo. Os prazos também estão no calendário da
      escola. A secretaria vê a resposta e o documento anexado; o conselho vê só os totais, sem os textos.
    </p>
  {/if}
</div>
