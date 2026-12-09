<!-- src/shared/components/GeracaoSerie.svelte -->
<script>
  // #807 (DV-01): a série das crianças da idade de uma etapa, das edições do
  // Censo às seguintes que já nasceram (marcadas, como o dado preliminar).
  // Usada nas outras redes do município (#801) e no mercado.
  import { serieGeracao } from "@/shared/utils/matriculasRedes.js";

  /** @type {{ dados: object, rotulo?: string }} */
  let { dados, rotulo = "Crianças da idade" } = $props();
  const serie = $derived(serieGeracao(dados));
  const temFutura = $derived(serie.some((a) => a.futura));
  const temPre = $derived(serie.some((a) => a.preliminar));
  const fmt = (v) => (v == null ? "—" : Math.round(Number(v)).toLocaleString("pt-BR"));
</script>

{#if serie.length}
  <div class="overflow-x-auto" data-testid="geracao-serie">
    <table class="w-full text-sm" aria-label="{rotulo} por edição">
      <thead><tr class="text-left text-xs text-gray-500 border-b">
        <th class="py-1 pr-2"></th>
        {#each serie as a (a.ano)}
          <th class="py-1 pr-2 text-right {a.futura ? 'italic' : ''}">{a.ano}{a.futura ? "*" : ""}{a.preliminar ? "†" : ""}</th>
        {/each}
      </tr></thead>
      <tbody>
        <tr>
          <th scope="row" class="py-1 pr-2 text-left font-normal">{rotulo}</th>
          {#each serie as a (a.ano)}
            <td class="py-1 pr-2 text-right tabular-nums {a.futura ? 'italic text-gray-600' : ''}" data-testid="geracao-ano-{a.ano}">{fmt(a.total)}</td>
          {/each}
        </tr>
      </tbody>
    </table>
    {#if temFutura || temPre}
      <p class="text-xs text-gray-500 mt-1" data-testid="geracao-legenda">
        {#if temFutura}* edições seguintes: as crianças já nasceram; é a geração, não a matrícula prevista.{/if}
        {#if temPre} † com nascidos de dado preliminar.{/if}
      </p>
    {/if}
  </div>
{/if}
