<script>
  // src/features/rede/components/RedePedidos.svelte
  //
  // #1031 (rodada OP, OP-05): "quais escolas não entregaram o que pedi?". Os
  // pedidos da rede com o estado por escola (quem deve vem primeiro), a
  // resposta e o documento anexado. A rede muda o prazo ou cancela; o prazo
  // original fica registrado.
  import { onMount } from "svelte";
  import { getRedePedidos, getRedeMe, getRedeEscolas, mudarPrazoRedePedido, cancelarRedePedido, baixarDocumentoPedido } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import RedePedidoNovo from "./RedePedidoNovo.svelte";
  import { respostaRede, dataBr, ROTULO_SITUACAO } from "@/features/pedidos/utils/pedidos.js";

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);
  let vinculos = $state([]);
  let escolas = $state([]);
  let novoAberta = $state(false);
  let detalhe = $state({});
  let editandoPrazo = $state(null);
  let novoPrazo = $state("");
  let cancelando = $state(null);
  let erroAcao = $state("");

  const resposta = $derived(dados ? respostaRede(dados) : null);

  async function carregar() {
    error = null;
    try {
      dados = await getRedePedidos();
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar os pedidos.";
    } finally {
      carregando = false;
    }
  }

  async function acao(fn) {
    erroAcao = "";
    try { await fn(); await carregar(); }
    catch (e) { erroAcao = e instanceof ApiError ? e.message : "Não foi possível fazer isso agora."; }
  }

  const totaisTexto = (t) => {
    const partes = [`${t.respondido + t.respondido_com_atraso} de ${t.escolas} responderam`];
    if (t.atrasado) partes.push(`${t.atrasado} ${t.atrasado === 1 ? "atrasada" : "atrasadas"}`);
    if (t.sem_conta) partes.push(`${t.sem_conta} sem conta confirmada`);
    return partes.join("; ") + ".";
  };

  onMount(async () => {
    await carregar();
    try {
      const [me, esc] = await Promise.all([getRedeMe(), getRedeEscolas()]);
      vinculos = me.vinculos ?? [];
      escolas = esc.escolas ?? [];
    } catch { /* o formulário fica sem a lista */ }
  });
</script>

{#if carregando}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if dados}
  <Resposta frase={resposta.frase} itens={resposta.itens} />

  <Secao id="pedido-novo-secao" titulo="Fazer um pedido" resumo="Um documento ou uma confirmação, com o motivo e o prazo." recolhivel bind:aberta={novoAberta}>
    <RedePedidoNovo {vinculos} {escolas} onCriado={() => { novoAberta = false; carregar(); }} />
  </Secao>

  {#if erroAcao}<p class="text-sm text-gray-800" role="alert">{erroAcao}</p>{/if}

  {#if dados.pedidos.length}
    <Secao id="pedidos-lista" titulo="Os pedidos">
      <ul data-testid="rede-pedidos-lista">
        {#each dados.pedidos as p (p.id)}
          <li class="border-t border-regua py-4" data-testid="rede-pedido" data-aberto={p.aberto}>
            <div class="flex flex-wrap items-baseline justify-between gap-x-4">
              <h3 class="font-semibold text-tinta">{p.titulo}</h3>
              <span class="text-sm text-gray-700">prazo {dataBr(p.prazo)}{#if p.prazo_original} (era {dataBr(p.prazo_original)}){/if}</span>
            </div>
            <p class="mt-1 text-sm text-gray-700">{p.espera_rotulo}. <span class="text-gray-600">Motivo:</span> {p.motivo}</p>
            <p class="mt-1 font-medium {p.totais.atrasado ? 'text-atencao' : 'text-tinta'}" data-testid="rede-pedido-totais">{totaisTexto(p.totais)}</p>
            <div class="mt-2 flex flex-wrap gap-4 text-sm">
              <button type="button" class="text-acao underline underline-offset-2 hover:no-underline" aria-expanded={!!detalhe[p.id]}
                onclick={() => (detalhe = { ...detalhe, [p.id]: !detalhe[p.id] })} data-testid="rede-pedido-escolas-abrir">
                {detalhe[p.id] ? "Esconder as escolas" : "Ver as escolas"}
              </button>
              {#if p.aberto}
                {#if editandoPrazo === p.id}
                  <span class="inline-flex items-center gap-2">
                    <input type="date" class="rounded border border-gray-300 p-1" bind:value={novoPrazo} aria-label="Novo prazo" />
                    <button type="button" class="text-acao underline" onclick={() => acao(async () => { await mudarPrazoRedePedido(p.id, novoPrazo); editandoPrazo = null; })}>Salvar o prazo</button>
                    <button type="button" class="text-gray-700 underline" onclick={() => (editandoPrazo = null)}>Desistir</button>
                  </span>
                {:else}
                  <button type="button" class="text-acao underline underline-offset-2 hover:no-underline" onclick={() => { editandoPrazo = p.id; novoPrazo = p.prazo; }}>Mudar o prazo</button>
                {/if}
                {#if cancelando === p.id}
                  <span class="inline-flex items-center gap-2">
                    <button type="button" class="text-atencao underline" onclick={() => acao(async () => { await cancelarRedePedido(p.id); cancelando = null; })} data-testid="rede-pedido-confirmar-cancelar">Confirmar o cancelamento</button>
                    <button type="button" class="text-gray-700 underline" onclick={() => (cancelando = null)}>Manter o pedido</button>
                  </span>
                {:else}
                  <button type="button" class="text-gray-700 underline underline-offset-2 hover:no-underline" onclick={() => (cancelando = p.id)} data-testid="rede-pedido-cancelar">Cancelar o pedido</button>
                {/if}
              {/if}
            </div>
            {#if detalhe[p.id]}
              <ul class="mt-3 space-y-2 text-sm" data-testid="rede-pedido-escolas">
                {#each p.escolas as e (e.cod_inep)}
                  <li data-testid="rede-pedido-escola" data-situacao={e.situacao}>
                    <span class="font-medium text-tinta">{e.nome}</span>:
                    <span class={e.situacao === "atrasado" ? "text-atencao font-medium" : "text-gray-800"}>{ROTULO_SITUACAO[e.situacao]}</span>{#if e.sem_conta && !e.respondido_em}, sem conta confirmada{/if}
                    {#if e.resposta}
                      <p class="ml-4 text-gray-700">{dataBr(e.respondido_em)}: {e.resposta}
                        {#if e.documento}<button type="button" class="ml-1 text-acao underline" onclick={() => acao(() => baixarDocumentoPedido(p.id, e.cod_inep))}>Baixar {e.documento.nome}</button>{/if}
                      </p>
                    {/if}
                  </li>
                {/each}
              </ul>
            {/if}
          </li>
        {/each}
      </ul>
    </Secao>
  {/if}

  <p class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose" data-testid="rede-pedidos-nota">
    Cada pedido aparece no painel e no calendário da escola, com o motivo e o prazo. Só a conta da escola confirmada
    pela secretaria vê e responde: a escola "sem conta confirmada" precisa da confirmação em "As contas das escolas".
    O documento para o conselho traz só os totais do ano, sem os textos.
  </p>
{/if}
