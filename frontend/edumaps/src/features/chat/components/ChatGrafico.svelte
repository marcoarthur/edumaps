<!-- src/features/chat/components/ChatGrafico.svelte -->
<script>
  // Gráfico da resposta do Assistente do Censo (#224): barras, linhas ou
  // pizza (Donut) pelos wrappers Carbon de shared/ui/components/charts.
  // Acessibilidade: descrição textual dos valores (aria-describedby) e os
  // mesmos dados numa tabela recolhível. A spec já vem normalizada
  // (utils/chatGrafico.js → graficoDoChat).
  // #832: a dispersão (dois eixos numéricos, o nome do ponto no tooltip, o r
  // de Pearson com o aviso "associação, não causa").
  import BarChartGrouped from "@/shared/ui/components/charts/BarChartGrouped.svelte";
  import LineChart from "@/shared/ui/components/charts/LineChart.svelte";
  import DonutChart from "@/shared/ui/components/charts/DonutChart.svelte";
  import ScatterChart from "@/shared/ui/components/charts/ScatterChart.svelte";
  import { linhasGrafico, descricaoGraficoChat, textoR } from "../utils/chatGrafico.js";

  /** @type {{spec: {tipo: string, titulo: string, xRotulo: string, yRotulo: string, pontos: Array<{key: string, value?: number, x?: number, y?: number}>, r?: number|null}}} */
  let { spec } = $props();

  const uid = $props.id();
  const rows = $derived(linhasGrafico(spec));
  const descricao = $derived(descricaoGraficoChat(spec));

  const esc = (t) => String(t).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
  // o nome do ponto (a escola, o município) no topo do tooltip do Carbon
  const tooltipComNome = (dados, html) => {
    const nome = Array.isArray(dados) ? dados[0]?.nome : dados?.nome;
    return nome ? `<div style="padding:4px 8px;font-weight:600">${esc(nome)}</div>${html}` : html;
  };

  const options = $derived(
    spec.tipo === "dispersao"
      ? {
          title: spec.titulo,
          axes: {
            bottom: { mapsTo: "x", scaleType: "linear", title: spec.xRotulo, includeZero: false },
            left: { mapsTo: "y", scaleType: "linear", title: spec.yRotulo, includeZero: false },
          },
          data: { groupMapsTo: "group" },
          legend: { enabled: false },
          tooltip: { customHTML: tooltipComNome },
        }
      : spec.tipo === "pizza"
      ? {
          title: spec.titulo,
          data: { groupMapsTo: "group" },
          legend: { position: "bottom" },
        }
      : {
          title: spec.titulo,
          axes: {
            left: { mapsTo: "value", title: spec.yRotulo },
            bottom: { mapsTo: "key", scaleType: "labels", title: spec.xRotulo },
          },
          data: { groupMapsTo: "group" },
          legend: { enabled: false },
          ...(spec.tipo === "linha" ? { curve: "curveMonotoneX" } : {}),
        },
  );

  const fmt = (v) => v.toLocaleString("pt-BR");
</script>

<div class="mt-3 space-y-2" data-testid="chat-grafico" data-grafico={spec.tipo}>
  <figure class="bg-white border border-gray-200 rounded-lg p-3" aria-describedby="chat-grafico-desc-{uid}">
    {#if spec.tipo === "dispersao"}
      <ScatterChart data={rows} {options} height="300px" />
    {:else if spec.tipo === "pizza"}
      <DonutChart data={rows} {options} height="280px" />
    {:else if spec.tipo === "linha"}
      <LineChart data={rows} {options} height="280px" />
    {:else}
      <BarChartGrouped data={rows} {options} height="280px" />
    {/if}
    <figcaption id="chat-grafico-desc-{uid}" class="sr-only" data-testid="chat-grafico-descricao">
      {descricao}
    </figcaption>
  </figure>
  {#if spec.tipo === "dispersao"}
    <p class="text-xs opacity-80" data-testid="chat-grafico-r">
      {#if spec.r !== null}r de Pearson = {textoR(spec.r)} em {spec.pontos.length} pontos: mostra associação, não causa.
      {:else}{spec.pontos.length} {spec.pontos.length === 1 ? "ponto" : "pontos"}: poucos para o r de Pearson.{/if}
    </p>
  {/if}
  <details class="text-xs">
    <summary class="cursor-pointer opacity-70 hover:opacity-100">Ver os dados do gráfico em tabela</summary>
    <table class="mt-2 min-w-full text-xs bg-white border border-gray-200 rounded">
      <caption class="sr-only">Dados: {spec.titulo || "gráfico da resposta"}</caption>
      <thead class="bg-gray-50 text-gray-600">
        <tr>
          {#if spec.tipo === "dispersao"}
            <th scope="col" class="text-left font-medium px-2 py-1">Ponto</th>
            <th scope="col" class="text-right font-medium px-2 py-1">{spec.xRotulo || "x"}</th>
            <th scope="col" class="text-right font-medium px-2 py-1">{spec.yRotulo || "y"}</th>
          {:else}
            <th scope="col" class="text-left font-medium px-2 py-1">{spec.xRotulo || "Categoria"}</th>
            <th scope="col" class="text-right font-medium px-2 py-1">{spec.yRotulo || "Valor"}</th>
          {/if}
        </tr>
      </thead>
      <tbody class="divide-y divide-gray-100">
        {#each spec.pontos as p, i (i)}
          <tr>
            <th scope="row" class="text-left font-normal px-2 py-1">{p.key}</th>
            {#if spec.tipo === "dispersao"}
              <td class="text-right px-2 py-1 tabular-nums">{fmt(p.x)}</td>
              <td class="text-right px-2 py-1 tabular-nums">{fmt(p.y)}</td>
            {:else}
              <td class="text-right px-2 py-1 tabular-nums">{fmt(p.value)}</td>
            {/if}
          </tr>
        {/each}
      </tbody>
    </table>
  </details>
</div>
