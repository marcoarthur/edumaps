<script>
  // src/features/comparar-redes/components/RedesDispersao.svelte
  // #648 (QG-04 da P5): "quanto cada rede gasta por aluno e que resultado
  // tem?". Cada ponto é uma rede municipal: a folha por aluno no eixo x, o
  // IDEB da rede na etapa no y, o tamanho pela matrícula. Ponto vazado: ano
  // com mês faltando ou pela metade (a folha por aluno fica abaixo da real).
  import { brl, dec, int, idebDa, anoCompleto, raio, parcial, ETAPAS } from "../utils/comparar.js";

  /** @type {{ redes: Array<object>, etapa?: string, ano?: number|null, edicao?: number|null }} */
  let { redes = [], etapa = "anos_iniciais", ano = null, edicao = null } = $props();

  const COR = "#2a78d6";
  const COR_PARCIAL = "#898781";   // #650: declaração parcial provável
  const W = 640, H = 340, M = { t: 16, r: 24, b: 40, l: 44 };
  const pontos = $derived(redes.filter((r) => r.folha_por_aluno != null && idebDa(r, etapa) != null));
  const sem = $derived(redes.length - pontos.length);
  const maxMat = $derived(Math.max(1, ...pontos.map((p) => p.matriculas ?? 0)));
  const rotulo = $derived(ETAPAS.find((e) => e.id === etapa)?.label ?? etapa);
  let hover = $state(null);

  const esc = $derived.by(() => {
    const xs = pontos.map((p) => p.folha_por_aluno), ys = pontos.map((p) => idebDa(p, etapa));
    const [x0, x1] = [Math.min(...xs), Math.max(...xs)], [y0, y1] = [Math.min(...ys), Math.max(...ys)];
    const px = (x1 - x0) * 0.08 || 500, py = (y1 - y0) * 0.12 || 0.5;
    const X = (v) => M.l + ((v - (x0 - px)) / ((x1 + px) - (x0 - px))) * (W - M.l - M.r);
    const Y = (v) => H - M.b - ((v - (y0 - py)) / ((y1 + py) - (y0 - py))) * (H - M.t - M.b);
    return { X, Y, tx: [x0, (x0 + x1) / 2, x1], ty: [y0, (y0 + y1) / 2, y1] };
  });
  // os maiores atrás, para os pequenos ficarem clicáveis
  const ordem = $derived([...pontos].sort((a, b) => (b.matriculas ?? 0) - (a.matriculas ?? 0)));
  const rotular = $derived(pontos.length <= 15);
  const temParcial = $derived(pontos.some(parcial));
</script>

{#if pontos.length >= 2}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="redes-dispersao">
    <h2 class="text-base font-bold text-gray-900 mb-1">A folha por aluno e o IDEB das redes</h2>
    <p class="text-xs text-gray-500 mb-2">
      Cada ponto é uma rede municipal: a folha inteira{ano ? ` de ${ano}` : ""} por aluno da rede e o IDEB da rede nos
      {rotulo.toLowerCase()}{edicao ? ` (${edicao})` : ""}, média das escolas municipais. O tamanho é a matrícula. Clique num ponto para abrir a folha e o Fundeb da rede.
    </p>
    <ul class="flex flex-wrap gap-4 text-xs text-gray-700 mb-2" data-testid="legenda-dispersao">
      <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style={`background:${COR}`}></span>Ano completo</li>
      <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full border-2 bg-white" style={`border-color:${COR}`}></span>Mês faltando ou pela metade (folha por aluno abaixo da real)</li>
      {#if temParcial}
        <li class="inline-flex items-center gap-1" data-testid="legenda-parcial"><span class="inline-block w-3 h-3 rounded-full border-2 border-dashed bg-white" style={`border-color:${COR_PARCIAL}`}></span>Declaração parcial provável (poucos profissionais para o tamanho da rede)</li>
      {/if}
    </ul>
    <div class="relative">
      <svg viewBox={`0 0 ${W} ${H}`} class="w-full h-auto" role="img" aria-label={`Dispersão da folha por aluno e do IDEB das redes municipais, ${rotulo}`}>
        {#each esc.ty as t (t)}
          <line x1={M.l} x2={W - M.r} y1={esc.Y(t)} y2={esc.Y(t)} stroke="#e5e4e0" stroke-width="1" />
          <text x={M.l - 6} y={esc.Y(t) + 3} font-size="10" text-anchor="end" fill="#898781">{dec(t)}</text>
        {/each}
        {#each esc.tx as t (t)}
          <text x={esc.X(t)} y={H - M.b + 14} font-size="10" text-anchor="middle" fill="#898781">{brl(t)}</text>
        {/each}
        <text x={(M.l + W - M.r) / 2} y={H - 6} font-size="10" text-anchor="middle" fill="#6b6a66">Folha por aluno (R$ por ano)</text>
        <text x="12" y={(M.t + H - M.b) / 2} font-size="10" text-anchor="middle" fill="#6b6a66" transform={`rotate(-90 12 ${(M.t + H - M.b) / 2})`}>IDEB</text>
        {#each ordem as p (p.codigo_ibge)}
          {@const x = esc.X(p.folha_por_aluno)}
          {@const y = esc.Y(idebDa(p, etapa))}
          {@const r = raio(p.matriculas, maxMat)}
          <a href={`/municipio/financeiro?codigo_ibge=${p.codigo_ibge}${ano ? `&ano=${ano}` : ""}`}
            aria-label={`${p.municipio}: ${brl(p.folha_por_aluno)} por aluno, IDEB ${dec(idebDa(p, etapa))}, ${int(p.matriculas)} matrículas`}
            onfocus={() => (hover = { p, x, y })} onblur={() => (hover = null)} data-testid="ponto-rede">
            <circle cx={x} cy={y} r={Math.max(r, 9)} fill="transparent" role="presentation"
              onmouseenter={() => (hover = { p, x, y })} onmouseleave={() => (hover = null)} />
            {#if parcial(p)}
              <circle cx={x} cy={y} r={r} pointer-events="none" fill="#fcfcfb" stroke={COR_PARCIAL} stroke-width="2"
                stroke-dasharray="3 2" data-testid="ponto-parcial" />
            {:else}
              <circle cx={x} cy={y} r={r} pointer-events="none"
                fill={anoCompleto(p) ? COR : "#fcfcfb"} fill-opacity={anoCompleto(p) ? 0.85 : 1}
                stroke={anoCompleto(p) ? "#fcfcfb" : COR} stroke-width="2" />
            {/if}
          </a>
        {/each}
        <!-- #650: os nomes de todas com até 15 redes; acima disso, só os das de declaração parcial -->
        {#each pontos.filter((p) => rotular || parcial(p)) as p (p.codigo_ibge)}
          <text x={esc.X(p.folha_por_aluno) + raio(p.matriculas, maxMat) + 3} y={esc.Y(idebDa(p, etapa)) + 3}
            font-size="10" fill="#3d3c39" pointer-events="none">{p.municipio}</text>
        {/each}
      </svg>
      {#if hover}
        <div class="absolute pointer-events-none bg-white border border-gray-200 shadow-card rounded px-2 py-1 text-xs text-gray-800"
          style={`left:${(hover.x / W) * 100}%; top:${(hover.y / H) * 100}%; transform: translate(-50%, -125%);`} data-testid="dispersao-tooltip">
          <strong>{hover.p.municipio}</strong><br />{brl(hover.p.folha_por_aluno)} por aluno · IDEB {dec(idebDa(hover.p, etapa))} · {int(hover.p.matriculas)} matrículas
          {#if parcial(hover.p)}<br /><span class="text-gray-600">Declaração parcial provável: {dec(hover.p.declaracao_parcial.razao)} alunos por profissional do magistério</span>{/if}
        </div>
      {/if}
    </div>
    <p class="text-xs text-gray-500 mt-2" data-testid="dispersao-aviso">
      Associação não é causa: o tamanho da rede, a parte de educação infantil (que custa mais por aluno) e o nível
      socioeconômico dos alunos pesam nos dois eixos. Os anos são diferentes (a folha do ano escolhido, o IDEB da última edição).
      {#if sem > 0}{sem} rede{sem > 1 ? "s" : ""} sem IDEB da rede nos {rotulo.toLowerCase()} fica{sem > 1 ? "m" : ""} fora do gráfico, só na tabela.{/if}
    </p>
  </section>
{/if}
