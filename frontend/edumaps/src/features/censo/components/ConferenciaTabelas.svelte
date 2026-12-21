<script>
  // src/features/censo/components/ConferenciaTabelas.svelte
  //
  // #1030: as tabelas da conferência do Censo. O ano anterior ao lado do
  // atual; a mudança forte diz "Conferir" em texto (a cor nunca é a única
  // pista). As seções abrem todas para imprimir.
  import { Secao } from "@/shared/ui";
  import { numero, diferenca, variacao, temOuNao } from "../utils/conferencia.js";

  /** @type {{ dados: any, abertas: Record<string, boolean> }} */
  let { dados, abertas = $bindable() } = $props();

  const mudaram = $derived(dados.infraestrutura.filter((i) => i.mudou));
  const total = $derived(dados.matriculas.find((m) => m.chave === "qt_mat_bas"));
  const resumoMat = $derived(total ? `${numero(total.atual)} matrículas em ${dados.atual} (${numero(total.anterior)} em ${dados.anterior}).` : "");
  const resumoInfra = $derived(mudaram.length ? `${mudaram.length} ${mudaram.length === 1 ? "item mudou" : "itens mudaram"} de um ano para o outro.` : "Nenhum item mudou.");
  const resumoQtd = $derived(dados.quantidades.map((q) => `${q.rotulo.toLowerCase()}: ${numero(q.atual)}`).join("; "));
</script>

{#snippet marca(forte)}
  {#if forte}
    <span class="ml-2 inline-flex items-center gap-1 text-sm font-medium text-atencao" data-testid="conferencia-conferir"><span aria-hidden="true">▲</span>Conferir</span>
  {/if}
{/snippet}

<Secao id="cc-matriculas" titulo="Matrículas por etapa" resumo={resumoMat} recolhivel bind:aberta={abertas.matriculas}>
  <table class="w-full max-w-2xl text-left text-sm" data-testid="conferencia-matriculas">
    <thead class="text-gray-600">
      <tr><th class="py-1 pr-3 font-medium">Etapa</th><th class="py-1 pr-3 text-right font-medium">{dados.anterior}</th>
        <th class="py-1 pr-3 text-right font-medium">{dados.atual}</th><th class="py-1 text-right font-medium">Diferença</th></tr>
    </thead>
    <tbody>
      {#each dados.matriculas as m (m.chave)}
        <tr class="border-t border-regua {m.chave === 'qt_mat_bas' ? 'font-semibold' : ''}" data-testid="conferencia-linha" data-forte={m.forte ? "1" : "0"}>
          <td class="py-1.5 pr-3">{m.rotulo}{@render marca(m.forte)}</td>
          <td class="py-1.5 pr-3 text-right tabular-nums">{numero(m.anterior)}</td>
          <td class="py-1.5 pr-3 text-right tabular-nums">{numero(m.atual)}</td>
          <td class="py-1.5 text-right tabular-nums whitespace-nowrap">{diferenca(m.diferenca)} <span class="text-gray-600">{variacao(m.variacao_pct)}</span></td>
        </tr>
      {/each}
    </tbody>
  </table>
</Secao>

{#if dados.quantidades.length}
  <Secao id="cc-escola" titulo="Docentes, salas e computadores" resumo={resumoQtd} recolhivel bind:aberta={abertas.escola}>
    <table class="w-full max-w-2xl text-left text-sm" data-testid="conferencia-quantidades">
      <thead class="text-gray-600">
        <tr><th class="py-1 pr-3 font-medium">Item</th><th class="py-1 pr-3 text-right font-medium">{dados.anterior}</th>
          <th class="py-1 pr-3 text-right font-medium">{dados.atual}</th><th class="py-1 text-right font-medium">Diferença</th></tr>
      </thead>
      <tbody>
        {#each dados.quantidades as q (q.chave)}
          <tr class="border-t border-regua">
            <td class="py-1.5 pr-3">{q.rotulo}</td>
            <td class="py-1.5 pr-3 text-right tabular-nums">{numero(q.anterior)}</td>
            <td class="py-1.5 pr-3 text-right tabular-nums">{numero(q.atual)}</td>
            <td class="py-1.5 text-right tabular-nums whitespace-nowrap">{diferenca(q.diferenca)} <span class="text-gray-600">{variacao(q.variacao_pct)}</span></td>
          </tr>
        {/each}
      </tbody>
    </table>
  </Secao>
{/if}

<Secao id="cc-infra" titulo="Infraestrutura" resumo={resumoInfra} recolhivel bind:aberta={abertas.infra}>
  <table class="w-full max-w-2xl text-left text-sm" data-testid="conferencia-infra">
    <thead class="text-gray-600">
      <tr><th class="py-1 pr-3 font-medium">Item</th><th class="py-1 pr-3 font-medium">{dados.anterior}</th>
        <th class="py-1 pr-3 font-medium">{dados.atual}</th><th class="py-1 font-medium">Mudança</th></tr>
    </thead>
    <tbody>
      {#each dados.infraestrutura as i (i.chave)}
        <tr class="border-t border-regua" data-testid="conferencia-item" data-mudou={i.mudou ?? ""}>
          <td class="py-1.5 pr-3">{i.rotulo}</td>
          <td class="py-1.5 pr-3">{temOuNao(i.anterior)}</td>
          <td class="py-1.5 pr-3">{temOuNao(i.atual)}</td>
          <td class="py-1.5">
            {#if i.forte}{@render marca(true)}
            {:else if i.mudou === "sumiu"}<span class="text-gray-700">Deixou de ter</span>
            {:else if i.mudou === "apareceu"}<span class="text-gray-700">Passou a ter</span>{/if}
          </td>
        </tr>
      {/each}
    </tbody>
  </table>
</Secao>
