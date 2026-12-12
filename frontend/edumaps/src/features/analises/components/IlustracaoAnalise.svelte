<script>
  // src/features/analises/components/IlustracaoAnalise.svelte
  // #829: o destaque visual de cada card da página de Análises: um desenho
  // vetorial (SVG, 96×64 no viewBox, 144×96 na tela) que mostra a forma da análise. As cores são as das
  // próprias telas (as classes do mapa da UF, os grupos do agrupamento). É
  // decorativo (aria-hidden): o título e a pergunta do card dizem o mesmo.
  // Análise nova no catálogo → um desenho novo aqui (o teste cobra).

  /** @type {{ id: string }} */
  let { id } = $props();

  // as classes do mapa da UF (da crítica à melhor)
  const C = ["#ca0020", "#f4a582", "#f7f7f7", "#92c5de", "#0571b0"];
  // os municípios do "estado" (polígonos com uma divisa em comum), com a classe
  const MUNICIPIOS = [
    ["M8,30 L20,14 L34,18 L30,34 Z", 3],
    ["M20,14 L40,8 L46,20 L34,18 Z", 4],
    ["M34,18 L46,20 L50,34 L30,34 Z", 1],
    ["M40,8 L62,10 L60,24 L46,20 Z", 3],
    ["M46,20 L60,24 L66,38 L50,34 Z", 0],
    ["M62,10 L82,18 L78,32 L60,24 Z", 2],
    ["M60,24 L78,32 L80,46 L66,38 Z", 0],
    ["M8,30 L30,34 L28,48 L14,44 Z", 4],
    ["M30,34 L50,34 L48,50 L28,48 Z", 2],
    ["M50,34 L66,38 L64,54 L48,50 Z", 1],
    ["M66,38 L80,46 L76,56 L64,54 Z", 0],
  ];
  // os setores censitários (um tom só, em quintis) e as escolas por cima
  const SETORES = [0.15, 0.35, 0.55, 0.8, 0.3, 0.6, 0.9, 0.45, 0.2, 0.7, 0.5, 0.85];
  // os grupos do agrupamento: cor e pontos
  const GRUPOS = [
    { cor: "#7c3aed", cx: 26, cy: 22, pts: [[20, 18], [27, 15], [31, 23], [23, 27], [28, 29], [18, 24]] },
    { cor: "#0891b2", cx: 66, cy: 20, pts: [[60, 16], [68, 13], [72, 21], [63, 24], [70, 27]] },
    { cor: "#f59e0b", cx: 46, cy: 46, pts: [[38, 44], [45, 40], [52, 45], [42, 51], [50, 52], [56, 48]] },
  ];
</script>

<svg viewBox="0 0 96 64" class="w-36 h-24" aria-hidden="true" focusable="false" data-ilustracao={id}>
  {#if id === "mapa-uf"}
    {#each MUNICIPIOS as [d, k], i (i)}
      <path {d} fill={C[k]} stroke="#ffffff" stroke-width="1.2" stroke-linejoin="round" />
    {/each}
    <path d="M8,30 L20,14 L40,8 L62,10 L82,18 L78,32 L80,46 L76,56 L64,54 L48,50 L28,48 L14,44 Z"
      fill="none" stroke="#475569" stroke-width="1.2" stroke-linejoin="round" />
  {:else if id === "contexto-ideb"}
    {#each SETORES as t, i (i)}
      <rect x={10 + (i % 4) * 19} y={6 + Math.floor(i / 4) * 18} width="18" height="17" rx="1.5"
        fill="#0d9488" fill-opacity={t} stroke="#ffffff" stroke-width="1" />
    {/each}
    <!-- as escolas: cheia na média do IDEB ou acima, vazada abaixo -->
    <circle cx="24" cy="16" r="4" fill="#c2410c" stroke="#c2410c" stroke-width="1.6" />
    <circle cx="55" cy="30" r="4" fill="#ffffff" stroke="#c2410c" stroke-width="1.6" />
    <circle cx="70" cy="48" r="4" fill="#c2410c" stroke="#c2410c" stroke-width="1.6" />
    <circle cx="36" cy="46" r="4" fill="#ffffff" stroke="#c2410c" stroke-width="1.6" />
  {:else if id === "mercado"}
    <rect x="4" y="4" width="88" height="56" rx="4" fill="#ecfdf5" />
    <path d="M4,40 C24,34 40,46 60,38 S84,30 92,34" fill="none" stroke="#bfdbfe" stroke-width="3" />
    <circle cx="48" cy="30" r="22" fill="#10b981" fill-opacity="0.12" stroke="#059669" stroke-width="1.4" stroke-dasharray="3 3" />
    {#each [[30, 20], [62, 16], [66, 40], [34, 44], [78, 52], [14, 12]] as [x, y], i (i)}
      <rect x={x - 3} y={y - 3} width="6" height="6" rx="1" fill={i < 4 ? "#2563eb" : "#94a3b8"} />
    {/each}
    <path d="M48,32 C48,32 41,24 41,19 A7,7 0 0 1 55,19 C55,24 48,32 48,32 Z" fill="#dc2626" />
    <circle cx="48" cy="19" r="2.6" fill="#ffffff" />
  {:else if id === "clusters"}
    {#each GRUPOS as g, i (i)}
      <ellipse cx={g.cx} cy={g.cy} rx="16" ry="12" fill={g.cor} fill-opacity="0.08" stroke={g.cor} stroke-width="1.2" stroke-dasharray="3 2" />
      {#each g.pts as [x, y], j (j)}
        <circle cx={x} cy={y} r="2.8" fill={g.cor} />
      {/each}
    {/each}
  {:else if id === "comparar-redes"}
    <path d="M12,6 L12,54 L90,54" fill="none" stroke="#475569" stroke-width="1.4" />
    <!-- a faixa central das redes (os quartis) -->
    <rect x="34" y="20" width="30" height="22" fill="#e2e8f0" />
    {#each [[22, 44, 3], [30, 36, 5], [42, 30, 4], [50, 24, 7], [58, 34, 3.5], [68, 18, 5], [76, 40, 4], [84, 46, 3]] as [x, y, r], i (i)}
      <circle cx={x} cy={y} {r} fill={i === 6 ? "#ca0020" : "#2563eb"} fill-opacity="0.75" />
    {/each}
  {:else if id === "fluxo-redes"}
    <!-- a barra do IDEB: a parte do aprendizado e a parte que o fluxo tira -->
    {#each [[10, 62, 14], [24, 50, 26], [38, 66, 10], [52, 44, 30]] as [y, n, f], i (i)}
      <rect x="10" y={y - 4} width={n} height="9" rx="2" fill="#2563eb" />
      <rect x={10 + n} y={y - 4} width={f} height="9" rx="2" fill={i === 3 ? "#ca0020" : "#f59e0b"} />
    {/each}
  {:else if id === "ranking"}
    {#each [76, 64, 54, 44, 34] as w, i (i)}
      <rect x="18" y={7 + i * 11} width={w} height="8" rx="2" fill={i === 0 ? "#f59e0b" : i < 3 ? "#2563eb" : "#93c5fd"} />
      <text x="8" y={14 + i * 11} font-size="8" font-weight="700" fill="#475569" font-family="sans-serif">{i + 1}</text>
    {/each}
  {:else if id === "base-analise"}
    <rect x="10" y="6" width="58" height="52" rx="3" fill="#ffffff" stroke="#475569" stroke-width="1.4" />
    <rect x="10" y="6" width="58" height="10" rx="3" fill="#16a34a" />
    {#each [26, 36, 46] as y (y)}
      <line x1="10" y1={y} x2="68" y2={y} stroke="#cbd5e1" stroke-width="1" />
    {/each}
    {#each [29, 48] as x (x)}
      <line x1={x} y1="16" x2={x} y2="58" stroke="#cbd5e1" stroke-width="1" />
    {/each}
    <circle cx="78" cy="44" r="12" fill="#2563eb" />
    <path d="M78,37 L78,49 M73,45 L78,50 L83,45" fill="none" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
  {:else}
    <rect x="20" y="10" width="56" height="44" rx="6" fill="#e2e8f0" />
  {/if}
</svg>
