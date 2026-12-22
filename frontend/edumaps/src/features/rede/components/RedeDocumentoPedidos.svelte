<!-- src/features/rede/components/RedeDocumentoPedidos.svelte -->
<script>
  // #1031 (condição da P5): os pedidos da rede às escolas no documento para o
  // conselho. Só os totais do ano: nunca o título, o motivo ou a resposta.
  // Carrega à parte: um erro não derruba o documento.
  import { getRedePedidosConselho } from "../api/redeApi.js";

  // #1050 (CV-02): o ano de referência vem do documento; sem ele, o atual.
  let { ano = null } = $props();
  let r = $state(null);
  let falhou = $state(false);

  $effect(() => {
    const a = ano;
    falhou = false;
    getRedePedidosConselho(a).then((x) => { if (a === ano) r = x; }).catch(() => { if (a === ano) falhou = true; });
  });

  const n = (v, um, varios) => `${v} ${v === 1 ? um : varios}`;
  const linhas = (x) => [
    ["Pedidos da secretaria às escolas", `${n(x.pedidos, "pedido", "pedidos")}, ${n(x.escolas_pedidas, "escola pedida", "escolas pedidas")}`],
    ["Respondidos no prazo", n(x.respondido, "resposta", "respostas")],
    ["Respondidos com atraso", n(x.respondido_com_atraso, "resposta", "respostas")],
    ["Sem resposta, com o prazo vencido", n(x.atrasado, "escola", "escolas")],
    ["Sem resposta, ainda no prazo", n(x.pendente, "escola", "escolas")],
  ];
</script>

<section aria-labelledby="doc-pedidos" class="space-y-2" data-testid="doc-pedidos">
  <h2 id="doc-pedidos" class="text-base font-semibold">Os pedidos às escolas{r ? ` em ${r.ano}` : ""}</h2>
  {#if falhou}
    <p class="text-sm text-gray-600">Não foi possível ler os pedidos às escolas.</p>
  {:else if r}
    {#if r.pedidos === 0}
      <p class="text-sm" data-testid="doc-pedidos-vazio">Nenhum pedido da secretaria às escolas com prazo em {r.ano}.</p>
    {:else}
      <table class="w-full text-sm" aria-label="Os pedidos da secretaria às escolas">
        <tbody>
          {#each linhas(r) as [rotulo, valor] (rotulo)}
            <tr>
              <th scope="row" class="text-left font-normal border-b border-gray-100 px-2 py-1">{rotulo}</th>
              <td class="border-b border-gray-100 px-2 py-1 font-semibold">{valor}</td>
            </tr>
          {/each}
        </tbody>
      </table>
    {/if}
  {/if}
</section>
