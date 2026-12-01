<script>
  // src/features/contexto-ideb/components/IntervalosFatores.svelte
  // #692 (épico #689): o gráfico de intervalos de um grupo de fatores. Cada
  // fator é uma linha: o ponto no ρ (Spearman) e a barra no intervalo de 95%,
  // com a linha do zero. O intervalo que cruza o zero ("nula") tem o ponto
  // vazado; o tipo vem sempre escrito ao lado (nunca só pela cor). Os fatores
  // sem coeficiente ("dado a carregar", "sem dado") ficam em cinza, sem barra.
  import { escalaIntervalo, temIntervalo, textoRho, textoIc, rotuloTipo } from "../utils/contexto.js";

  /** @type {{ fatores: Array<object> }} */
  let { fatores = [] } = $props();

  const W = 320, H = 22, X0 = 8, X1 = W - 8;
  const X = escalaIntervalo(X0, X1);
  const COR = "#2a78d6";
  const TICKS = [-1, -0.5, 0, 0.5, 1];
</script>

<ul class="space-y-2" data-testid="intervalos">
  {#each fatores as f (f.id)}
    <li class="grid grid-cols-1 sm:grid-cols-[minmax(0,1fr)_320px] gap-x-4 items-center {temIntervalo(f) ? '' : 'text-gray-400'}" data-testid="intervalo-{f.id}">
      <div class="text-sm">
        <span class={temIntervalo(f) ? "text-gray-900" : ""}>{f.rotulo}</span>
        <span class="block text-xs {temIntervalo(f) ? 'text-gray-600' : ''}" data-testid="tipo-{f.id}">
          {rotuloTipo(f)}{temIntervalo(f) ? ` · ρ ${textoRho(f.rho)}` : ""}
        </span>
      </div>
      {#if temIntervalo(f)}
        <svg viewBox="0 0 {W} {H}" class="w-full h-6" role="img"
          aria-label="{f.rotulo}: ρ {textoRho(f.rho)}, intervalo de 95% de {textoIc(f.ic95)}, {f.n} escolas">
          <title>{f.rotulo}: ρ {textoRho(f.rho)} · intervalo {textoIc(f.ic95)} · {f.n} escolas</title>
          {#each TICKS as t (t)}
            <line x1={X(t)} x2={X(t)} y1="3" y2={H - 3} stroke={t === 0 ? "#6b7280" : "#e5e7eb"} stroke-width={t === 0 ? 1.5 : 1} />
          {/each}
          <line x1={X(f.ic95[0])} x2={X(f.ic95[1])} y1={H / 2} y2={H / 2} stroke={COR} stroke-width="2" stroke-linecap="round" data-testid="barra-{f.id}" />
          <circle cx={X(f.rho)} cy={H / 2} r="5" fill={f.tipo === "nula" ? "#ffffff" : COR} stroke={COR} stroke-width="2" data-testid="ponto-{f.id}" />
        </svg>
      {:else}
        <span class="text-xs italic">sem gráfico</span>
      {/if}
    </li>
  {/each}
</ul>
<div class="hidden sm:grid grid-cols-[minmax(0,1fr)_320px] gap-x-4 mt-1" aria-hidden="true">
  <span></span>
  <div class="flex justify-between text-[10px] text-gray-500 px-1"><span>−1</span><span>−0,5</span><span>0</span><span>+0,5</span><span>+1</span></div>
</div>
