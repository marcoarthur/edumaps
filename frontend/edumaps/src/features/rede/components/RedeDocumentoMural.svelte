<!-- src/features/rede/components/RedeDocumentoMural.svelte -->
<script>
  // #1004 (rodada GM, GM-03): "As fotos do Mural" no documento da rede para o
  // conselho. Quem decide o pedido de retirada é a secretaria; o conselho vê
  // quantos pedidos houve no ano e o que foi decidido. Só os totais da rede:
  // nunca a escola, o texto do pedido ou a foto. Carrega à parte: um erro não
  // derruba o documento.
  import { getRedeMuralRetiradas } from "../api/redeApi.js";

  // #1050 (CV-02): o ano de referência vem do documento; sem ele, o atual.
  let { ano = null } = $props();
  let r = $state(null);
  let falhou = $state(false);

  $effect(() => {
    const a = ano;
    falhou = false;
    getRedeMuralRetiradas(a).then((x) => { if (a === ano) r = x; }).catch(() => { if (a === ano) falhou = true; });
  });

  const n = (v, um, varios) => `${v} ${v === 1 ? um : varios}`;
  const linhas = (x) => [
    ["Pedidos de retirada recebidos", `${x.pedidos} sobre ${n(x.fotos, "foto", "fotos")}`],
    ["Ainda sem decisão", n(x.em_aberto, "pedido", "pedidos")],
    ["Mantidas ou repostas pela secretaria", n(x.mantidos_pela_rede, "pedido", "pedidos")],
    ["Mantidas ou repostas pela escola", n(x.mantidos_pela_escola, "pedido", "pedidos")],
    ["Apagadas pela escola", n(x.apagados_pela_escola, "pedido", "pedidos")],
    ["Retiradas pela secretaria, fora do ar", n(x.fora_do_ar_pela_rede, "foto", "fotos")],
  ];
</script>

<section aria-labelledby="doc-mural" class="space-y-2" data-testid="doc-mural">
  <h2 id="doc-mural" class="text-base font-semibold">As fotos do Mural{r ? ` em ${r.ano}` : ""}</h2>
  {#if falhou}
    <p class="text-sm text-gray-600">Não foi possível ler os pedidos de retirada.</p>
  {:else if r}
    {#if r.pedidos === 0 && r.fora_do_ar_pela_rede === 0}
      <p class="text-sm" data-testid="doc-mural-vazio">Nenhum pedido de retirada de foto do Mural em {r.ano}.</p>
    {:else}
      <table class="w-full text-sm" aria-label="Os pedidos de retirada das fotos do Mural">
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
    <p class="text-[11px] text-gray-500">{r.regra}</p>
  {/if}
</section>
