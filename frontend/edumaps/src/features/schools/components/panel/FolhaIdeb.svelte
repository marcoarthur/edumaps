<script>
  // src/features/schools/components/panel/FolhaIdeb.svelte
  // #627 (QR-01 da P4): "as escolas que recebem mais por aluno têm IDEB
  // maior?". Um gráfico de dispersão por etapa do IDEB (folha por aluno ×
  // IDEB), com a cor do nível socioeconômico, a correlação e as metades.
  import { textoFolhaIdeb, coresInse, COR_SEM_INSE } from "../../utils/porAluno.js";

  /** @type {{ ideb: Array<object>|null, ano?: number|null, destaque?: string|null, titulo?: string }} */
  let { ideb = null, ano = null, destaque = null, titulo = "A folha por aluno e o IDEB" } = $props();   // #631: a escola destacada

  const W = 320, H = 220, M = { t: 10, r: 12, b: 34, l: 38 };
  const grupos = $derived((ideb ?? []).filter((g) => (g.pontos ?? []).length >= 3));
  const cor = $derived(coresInse(grupos.flatMap((g) => g.pontos.map((p) => p.nivel))));
  const legenda = $derived([...new Set(grupos.flatMap((g) => g.pontos.map((p) => p.nivel ?? "sem INSE")))]
    .sort((a, b) => (a === "sem INSE") - (b === "sem INSE") || a.localeCompare(b)));
  let hover = $state(null);   // { g, p, x, y }

  function escala(g) {
    const xs = g.pontos.map((p) => p.por_aluno), ys = g.pontos.map((p) => p.ideb);
    const [x0, x1] = [Math.min(...xs), Math.max(...xs)], [y0, y1] = [Math.min(...ys), Math.max(...ys)];
    const px = (x1 - x0) * 0.06 || 1, py = (y1 - y0) * 0.1 || 0.5;
    const X = (v) => M.l + ((v - (x0 - px)) / ((x1 + px) - (x0 - px))) * (W - M.l - M.r);
    const Y = (v) => H - M.b - ((v - (y0 - py)) / ((y1 + py) - (y0 - py))) * (H - M.t - M.b);
    const tx = [x0, (x0 + x1) / 2, x1], ty = [y0, (y0 + y1) / 2, y1];
    return { X, Y, tx, ty };
  }
  const k = (v) => `${Math.round(v / 1000).toLocaleString("pt-BR")} mil`;
  const brl = (v) => `R$ ${Math.round(v).toLocaleString("pt-BR")}`;
  const dec = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
  const nivelTxt = (nv) => (nv && nv !== "sem INSE" ? `INSE ${nv.replace(/^Nível/, "nível")}` : "Sem INSE");
</script>

{#if grupos.length}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="folha-ideb">
    <h2 class="text-base font-bold text-gray-900 mb-1">{titulo}</h2>
    <p class="text-xs text-gray-500 mb-3">
      Cada ponto é uma escola da rede (sem as só de educação infantil): a folha por aluno{ano ? ` de ${ano}` : ""} e o
      IDEB da edição mais recente da etapa (escolas sem nota nessa edição ficam de fora). A cor é o nível socioeconômico (INSE); clique num ponto para abrir o painel da escola.
    </p>
    <ul class="flex flex-wrap gap-3 text-xs text-gray-700 mb-2" data-testid="legenda-inse">
      {#each legenda as nv (nv)}
        <li class="inline-flex items-center gap-1">
          <span class="inline-block w-2.5 h-2.5 rounded-full" style={`background:${nv === "sem INSE" ? COR_SEM_INSE : cor(nv)}`}></span>{nivelTxt(nv)}
        </li>
      {/each}
      {#if destaque}
        <li class="inline-flex items-center gap-1" data-testid="legenda-destaque">
          <span class="inline-block w-3 h-3 rounded-full border-2 border-gray-900"></span>Esta escola
        </li>
      {/if}
    </ul>
    <div class="grid gap-4 md:grid-cols-2">
      {#each grupos as g (g.etapa)}
        {@const s = escala(g)}
        <figure class="relative" data-testid="ideb-{g.etapa}">
          <figcaption class="text-sm text-gray-800 mb-1" data-testid="ideb-texto-{g.etapa}">{textoFolhaIdeb(g)}</figcaption>
          <svg viewBox={`0 0 ${W} ${H}`} class="w-full h-auto" role="img" aria-label={`Dispersão da folha por aluno e do IDEB, ${g.rotulo}`}>
            {#each s.ty as t (t)}
              <line x1={M.l} x2={W - M.r} y1={s.Y(t)} y2={s.Y(t)} stroke="#e5e4e0" stroke-width="1" />
              <text x={M.l - 4} y={s.Y(t) + 3} font-size="9" text-anchor="end" fill="#898781">{dec(t)}</text>
            {/each}
            {#each s.tx as t (t)}
              <text x={s.X(t)} y={H - M.b + 12} font-size="9" text-anchor="middle" fill="#898781">{k(t)}</text>
            {/each}
            <text x={(M.l + W - M.r) / 2} y={H - 4} font-size="9" text-anchor="middle" fill="#6b6a66">Folha por aluno (R$ por ano)</text>
            <text x="10" y={(M.t + H - M.b) / 2} font-size="9" text-anchor="middle" fill="#6b6a66" transform={`rotate(-90 10 ${(M.t + H - M.b) / 2})`}>IDEB</text>
            {#each g.pontos as p (p.cod_inep)}
              <a href={`/escola/financeiro?inep=${p.cod_inep}${ano ? `&ano=${ano}` : ""}`} aria-label={`${p.escola}: ${brl(p.por_aluno)} por aluno, IDEB ${dec(p.ideb)}`}
                onfocus={() => (hover = { g: g.etapa, p, x: s.X(p.por_aluno), y: s.Y(p.ideb) })} onblur={() => (hover = null)}>
                <circle cx={s.X(p.por_aluno)} cy={s.Y(p.ideb)} r="9" fill="transparent"
                  role="presentation" onmouseenter={() => (hover = { g: g.etapa, p, x: s.X(p.por_aluno), y: s.Y(p.ideb) })}
                  onmouseleave={() => (hover = null)} />
                <circle cx={s.X(p.por_aluno)} cy={s.Y(p.ideb)} r="4.5" fill={cor(p.nivel)} stroke="#fcfcfb" stroke-width="2" pointer-events="none" />
              </a>
            {/each}
            {#each g.pontos.filter((p) => destaque && p.cod_inep === String(destaque)) as p (p.cod_inep)}
              <!-- #631: a escola por cima dos outros pontos, com anel escuro e o rótulo -->
              <circle cx={s.X(p.por_aluno)} cy={s.Y(p.ideb)} r="7" fill={cor(p.nivel)} stroke="#1f1f1d" stroke-width="2.5" pointer-events="none" data-testid="ponto-destaque" />
              <text x={s.X(p.por_aluno) + 10} y={s.Y(p.ideb) + 3} font-size="10" font-weight="600" fill="#1f1f1d" pointer-events="none">esta escola</text>
            {/each}
          </svg>
          {#if hover?.g === g.etapa}
            <div class="absolute pointer-events-none bg-white border border-gray-200 shadow-card rounded px-2 py-1 text-xs text-gray-800"
              style={`left:${(hover.x / W) * 100}%; top:${(hover.y / H) * 100}%; transform: translate(-50%, -120%);`} data-testid="ideb-tooltip">
              <strong>{hover.p.escola}</strong><br />{brl(hover.p.por_aluno)} por aluno · IDEB {dec(hover.p.ideb)} ({hover.p.ano}) · {nivelTxt(hover.p.nivel)}
            </div>
          {/if}
          <details class="mt-1">
            <summary class="text-xs text-blue-700 cursor-pointer">Ver os pontos em tabela</summary>
            <table class="w-full text-xs mt-1">
              <thead><tr class="text-left text-gray-500"><th>Escola</th><th>INSE</th><th class="text-right">Folha por aluno</th><th class="text-right">IDEB</th></tr></thead>
              <tbody>
                {#each g.pontos as p (p.cod_inep)}
                  <tr class="border-t border-gray-100"><td>{p.escola}</td><td>{p.nivel ? p.nivel.replace(/^Nível /, "") : "—"}</td>
                    <td class="text-right">{brl(p.por_aluno)}</td><td class="text-right">{dec(p.ideb)}</td></tr>
                {/each}
              </tbody>
            </table>
          </details>
        </figure>
      {/each}
    </div>
    <p class="text-xs text-gray-500 mt-2" data-testid="ideb-aviso">
      Associação não é causa. Os anos são diferentes (a folha do ano escolhido, o IDEB do último ano publicado), o nível
      socioeconômico pesa nos dois (compare os pontos da mesma cor) e, com poucas escolas, a correlação muda muito com uma só.
      {#if (ideb ?? []).some((g) => g.sem_ideb > 0)}Escolas sem IDEB na etapa ficam de fora
      ({(ideb ?? []).map((g) => `${g.sem_ideb} nos ${g.rotulo}`).join(", ")}).{/if}
    </p>
  </section>
{/if}
