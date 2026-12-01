<script>
  // src/features/gestor/components/dinheiro/RepassesAno.svelte
  //
  // #715: os repasses de um ano, mês a mês. Uma série só (o PDDE), na mesma
  // escala para todos os anos (`escala`), para comparar os anos de olho.
  // Estorno (valor negativo) fica abaixo da linha de base. A dica aparece ao
  // passar o mouse ou focar a coluna; a tabela equivalente fica na página.
  /** @type {{ ano: number, meses: number[], escala: { max: number, min: number }, mesUsual?: number|null, primeira?: number|null }} */
  let { ano, meses, escala, mesUsual = null, primeira = null } = $props();

  const ROTULO = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];
  const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });

  const W = 600;
  const H = 120;
  const PAD_L = 8;
  const PAD_R = 8;
  const PAD_T = 8;
  const PAD_B = 18;
  const colW = (W - PAD_L - PAD_R) / 12;
  const barW = Math.min(18, colW * 0.5);

  const max = $derived(Math.max(escala.max, 1));
  const min = $derived(Math.min(escala.min, 0));
  const y = (v) => PAD_T + ((max - v) / (max - min)) * (H - PAD_T - PAD_B);
  const y0 = $derived(y(0));

  let foco = $state(null);

  // Barra com a ponta arredondada (4px) do lado do dado, ancorada na base.
  function caminho(i, v) {
    const x = PAD_L + i * colW + (colW - barW) / 2;
    const yv = y(v);
    const r = Math.min(4, Math.abs(yv - y0), barW / 2);
    if (v >= 0) {
      return `M${x},${y0} V${yv + r} Q${x},${yv} ${x + r},${yv} H${x + barW - r} Q${x + barW},${yv} ${x + barW},${yv + r} V${y0} Z`;
    }
    return `M${x},${y0} V${yv - r} Q${x},${yv} ${x + r},${yv} H${x + barW - r} Q${x + barW},${yv} ${x + barW},${yv - r} V${y0} Z`;
  }
</script>

<div class="relative">
  <svg viewBox={`0 0 ${W} ${H}`} class="w-full h-auto" role="img" aria-label={`Repasses do PDDE em ${ano}, mês a mês`}>
    <line x1={PAD_L} x2={W - PAD_R} y1={y0} y2={y0} class="stroke-gray-300" stroke-width="1" />
    {#each meses as v, i (i)}
      <g
        role="listitem"
        tabindex="0"
        aria-label={`${ROTULO[i]}/${ano}: ${brl.format(v)}`}
        onmouseenter={() => (foco = i)}
        onmouseleave={() => (foco = null)}
        onfocus={() => (foco = i)}
        onblur={() => (foco = null)}
      >
        <!-- alvo maior que a barra -->
        <rect x={PAD_L + i * colW} y={PAD_T} width={colW} height={H - PAD_T - PAD_B} fill="transparent" />
        {#if v !== 0}
          <path d={caminho(i, v)} class={v > 0 ? (primeira === i + 1 ? "fill-sky-700" : "fill-sky-500") : "fill-amber-500"} />
        {/if}
      </g>
      <text x={PAD_L + i * colW + colW / 2} y={H - 4} text-anchor="middle" class="fill-gray-500" font-size="10">{ROTULO[i]}</text>
    {/each}
    {#if mesUsual}
      <!-- o mês usual da primeira parcela no país (mediana), por cima das barras -->
      <line
        x1={PAD_L + (mesUsual - 0.5) * colW}
        x2={PAD_L + (mesUsual - 0.5) * colW}
        y1={PAD_T - 4}
        y2={H - PAD_B}
        class="stroke-gray-400"
        stroke-dasharray="3 3"
        stroke-width="1"
      />
    {/if}
  </svg>
  {#if foco !== null}
    <div
      class="absolute -top-2 pointer-events-none bg-white border border-gray-200 shadow-sm rounded px-2 py-1 text-xs text-gray-800 whitespace-nowrap"
      style={`left: ${((PAD_L + foco * colW + colW / 2) / W) * 100}%; transform: translate(${foco >= 10 ? '-100%' : foco <= 1 ? '0' : '-50%'}, -100%)`}
    >
      {ROTULO[foco]}/{ano}: <strong>{brl.format(meses[foco])}</strong>{meses[foco] < 0 ? " (estorno)" : ""}
    </div>
  {/if}
</div>
