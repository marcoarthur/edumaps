<script>
  // src/features/network-compare/components/NetworkIdedTimeline.svelte
  import LineChart from "@/shared/ui/components/charts/LineChart.svelte";
  import { NETWORK_COLORS } from "../constants/indicators.js";
  import { buildIdedTimeline, idebTooltipText } from "../utils/transformNetworkData.js";

  let { performance = [] } = $props();

  const rows = $derived(buildIdedTimeline(performance));

  const colorScale = $derived(
    Object.fromEntries(
      [...new Set(rows.map((r) => r.group))].map((group) => [
        group,
        NETWORK_COLORS[group.split(" · ")[0].toLowerCase()] ?? "#64748b",
      ]),
    ),
  );

  const options = $derived({
    title: "IDEB da rede por etapa (o oficial do INEP)",
    axes: {
      left: { mapsTo: "value", title: "IDEB" },
      bottom: { mapsTo: "key", scaleType: "labels", title: "Ano" },
    },
    data: { groupMapsTo: "group" },
    color: { scale: colorScale },
    legend: { position: "bottom" },
    curve: "curveMonotoneX",
    // #479 (RP-03): o tooltip diz em quantas escolas cada média se apoia.
    tooltip: {
      customHTML: (data) => {
        const d = data?.[0]?.datum ?? data?.[0];
        if (!d || d.value === undefined) return "";
        return `<div class="cds--tooltip-text">${idebTooltipText(d)}</div>`;
      },
    },
  });
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5">
  {#if rows.length > 0}
    <LineChart data={rows} {options} height="340px" />
    <p class="text-xs text-gray-500 mt-2">
      O IDEB oficial de cada rede no município, como o INEP divulga (calculado com os alunos
      da rede). Onde o INEP não divulga a rede, a média simples das escolas com nota, marcada
      com "*" no ponto. Passe o mouse num ponto para ver a origem e quantas escolas têm IDEB.
    </p>
  {:else}
    <h2 class="text-lg font-bold text-gray-900">IDEB observado</h2>
    <p class="text-sm text-gray-500 mt-2">
      Sem resultados de IDEB disponíveis para este município.
    </p>
  {/if}
</section>