<script>
  // src/features/contexto-ideb/components/IntervalosFatores.svelte
  // #692 (épico #689): o gráfico de intervalos de um grupo de fatores. Cada
  // fator é uma linha: o ponto no ρ (Spearman) e a barra no intervalo de 95%,
  // com a linha do zero. O intervalo que cruza o zero ("nula") tem o ponto
  // vazado; o tipo vem sempre escrito ao lado (nunca só pela cor). Os fatores
  // sem coeficiente ("dado a carregar", "sem dado") ficam em cinza, sem barra.
  import { escalaIntervalo, temIntervalo, textoRho, textoIc, rotuloTipo, temParcial, textoParcial, TEXTO_NO_LIMITE } from "../utils/contexto.js";

  /** @type {{ fatores: Array<object> }} */
  let { fatores = [] } = $props();

  const W = 320, H = 30, X0 = 8, X1 = W - 8;
  const X = escalaIntervalo(X0, X1);
  const COR = "#2a78d6";
  const COR_P = "#6b7280";   // #707: a parcial, em cinza
  const TICKS = [-1, -0.5, 0, 0.5, 1];
</script>

<ul class="space-y-2" data-testid="intervalos">
  {#each fatores as f (f.id)}
    <li class="grid grid-cols-1 sm:grid-cols-[minmax(0,1fr)_320px] gap-x-4 items-center {temIntervalo(f) ? '' : 'text-gray-400'}" data-testid="intervalo-{f.id}">
      <div class="text-sm">
        <span class={temIntervalo(f) ? "text-gray-900" : ""}>{f.rotulo}</span>
        <span class="block text-xs {temIntervalo(f) ? 'text-gray-600' : ''}" data-testid="tipo-{f.id}">
          {rotuloTipo(f)}{temIntervalo(f) ? ` · ρ ${textoRho(f.rho)}` : ""}{#if f.no_limite}<span title={TEXTO_NO_LIMITE} class="underline decoration-dotted" data-testid="no-limite-{f.id}"> · no limite</span>{/if}
        </span>
        {#if f.parcial}<span class="block text-xs text-gray-500" data-testid="parcial-{f.id}">{textoParcial(f)}</span>{/if}
      </div>
      {#if temIntervalo(f)}
        <svg viewBox="0 0 {W} {H}" class="w-full h-8" role="img"
          aria-label="{f.rotulo}: ρ {textoRho(f.rho)}, intervalo de 95% de {textoIc(f.ic95)}, {f.n} escolas">
          <title>{f.rotulo}: ρ {textoRho(f.rho)} · intervalo {textoIc(f.ic95)} · {f.n} escolas{f.parcial ? ` · ${textoParcial(f)}` : ""}</title>
          {#each TICKS as t (t)}
            <line x1={X(t)} x2={X(t)} y1="3" y2={H - 3} stroke={t === 0 ? "#6b7280" : "#e5e7eb"} stroke-width={t === 0 ? 1.5 : 1} />
          {/each}
          <line x1={X(f.ic95[0])} x2={X(f.ic95[1])} y1="11" y2="11" stroke={COR} stroke-width="2" stroke-linecap="round" data-testid="barra-{f.id}" />
          <circle cx={X(f.rho)} cy="11" r="5" fill={f.tipo === "nula" ? "#ffffff" : COR} stroke={COR} stroke-width="2" data-testid="ponto-{f.id}" />
          <!-- #707: além do INSE, uma linha mais fina embaixo -->
          {#if temParcial(f)}
            <line x1={X(f.parcial.ic95[0])} x2={X(f.parcial.ic95[1])} y1="24" y2="24" stroke={COR_P} stroke-width="1" data-testid="barra-parcial-{f.id}" />
            <circle cx={X(f.parcial.rho)} cy="24" r="3" fill={f.parcial.tipo === "resiste" ? COR_P : "#ffffff"} stroke={COR_P} stroke-width="1.5" data-testid="ponto-parcial-{f.id}" />
          {/if}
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
