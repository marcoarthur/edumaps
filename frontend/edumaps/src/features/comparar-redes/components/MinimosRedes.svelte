<!-- src/features/comparar-redes/components/MinimosRedes.svelte -->
<script>
  // #770 (DR-01): os mínimos legais declarados ao Tesouro (RREO Anexo 14) de
  // TODAS as redes municipais da UF, num exercício fechado: o MDE (25%) e o
  // Fundeb na remuneração (70%), com a marca do método dos mínimos (cumpre, na margem, fora do plausível,
  // abaixo, não declarado). Responde "que redes ficaram abaixo ou na margem?"
  // sem abrir município a município. É o declarado, não a auditoria.
  import { normalizar } from "../utils/comparar.js";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";

  /** @type {{ minimos: object, uf: string, onAno?: (a: number) => void }} */
  let { minimos, uf, onAno = () => {} } = $props();

  let soAtencao = $state(false);
  let busca = $state("");
  let coluna = $state("mde");
  let sentido = $state("asc");

  const MARCA = {
    cumpre: { txt: "✓ cumpre", cls: "text-emerald-800" },
    na_margem: { txt: "⚠️ na margem", cls: "text-amber-800 font-medium" },
    abaixo: { txt: "✗ abaixo", cls: "text-red-800 font-semibold" },
    nao_declarado: { txt: "não declarado", cls: "text-gray-500" },
    fora_do_plausivel: { txt: "⚠️ fora do plausível — confira no SICONFI", cls: "text-purple-800 font-medium" },   // #778
  };
  const pctBr = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2 })}%`);
  const atencao = (r) => ["abaixo", "na_margem"].includes(r.mde.marca) || ["abaixo", "na_margem"].includes(r.fundeb_70.marca);

  const linhas = $derived.by(() => {
    const l = (minimos?.redes ?? [])
      .filter((r) => !soAtencao || atencao(r))
      .filter((r) => !busca.trim() || normalizar(r.municipio).includes(normalizar(busca.trim())));
    const c = coluna;
    return [...l].sort((a, b) => {
      if (c === "municipio") return sentido === "asc" ? a.municipio.localeCompare(b.municipio) : b.municipio.localeCompare(a.municipio);
      // #778: declaração fora do plausível vai para o fim, junto do não declarado
      const va = a[c]?.marca === "fora_do_plausivel" ? null : a[c]?.pct, vb = b[c]?.marca === "fora_do_plausivel" ? null : b[c]?.pct;
      if (va == null && vb == null) return a.municipio.localeCompare(b.municipio);
      if (va == null) return 1;   // não declarado sempre por último
      if (vb == null) return -1;
      return sentido === "asc" ? va - vb : vb - va;
    });
  });

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = "asc"; }
  }

  function exportar() {
    const cab = ["Código IBGE", "Município", "Porte", "MDE declarado (%)", "MDE: marca", "Fundeb 70% declarado (%)", "Fundeb 70%: marca"];
    const rot = (m) => MARCA[m]?.txt.replace(/^[✓⚠️✗]+\s*/u, "") ?? m;
    const ls = linhas.map((r) => [r.codigo_ibge, r.municipio, rotuloPorte(r.porte), r.mde.pct, rot(r.mde.marca), r.fundeb_70.pct, rot(r.fundeb_70.marca)]);
    ls.push([], [`Fonte: ${minimos.fonte?.nome}. Exercício ${minimos.exercicio} (fechado). Método ${minimos.metodo}: "na margem" = até ${minimos.margem} ponto acima do mínimo legal; "fora do plausível" = MDE fora de 0% a 60% ou Fundeb fora de 0% a 150%.`],
      [minimos.aviso]);
    baixarCsv(`minimos-legais-${uf}-${minimos.exercicio ?? "sem-exercicio"}.csv`, csv(cab, ls));
  }
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="minimos-redes" data-testid="minimos-redes">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="minimos-redes" class="text-base font-bold text-gray-900">Os mínimos legais da educação ({minimos.exercicio ?? "sem exercício fechado"})</h2>
      <p class="text-sm text-gray-700" data-testid="minimos-cobertura">
        {#if minimos.exercicio}
          {minimos.n_declararam} de {minimos.n_redes} redes municipais de {uf} declararam o MDE no exercício {minimos.exercicio}:
          <strong>{minimos.n_abaixo} abaixo</strong> do mínimo e <strong>{minimos.n_na_margem} na margem</strong> (até {minimos.margem} ponto acima), no MDE ou no Fundeb 70%.
          {#if minimos.n_fora_do_plausivel}<span data-testid="minimos-implausiveis">{minimos.n_fora_do_plausivel} com declaração fora do plausível, fora das contagens.</span>{/if}
        {:else}
          Nenhuma rede de {uf} tem os mínimos de um exercício fechado carregados.
        {/if}
      </p>
    </div>
    {#if minimos.exercicio}
      <div class="flex flex-wrap items-end gap-2">
        {#if (minimos.exercicios ?? []).length > 1}
          <label class="text-xs text-gray-600 flex flex-col gap-1">Exercício
            <select value={minimos.exercicio} onchange={(e) => onAno(Number(e.currentTarget.value))} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" aria-label="Exercício dos mínimos">
              {#each minimos.exercicios as a (a)}<option value={a}>{a}</option>{/each}
            </select></label>
        {/if}
        <label class="text-xs text-gray-700 flex items-center gap-1 h-8">
          <input type="checkbox" bind:checked={soAtencao} data-testid="filtro-minimos-atencao" /> Só abaixo ou na margem
        </label>
        <label class="text-xs text-gray-600 flex flex-col gap-1">Buscar município
          <input type="search" bind:value={busca} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white w-44" /></label>
        <button type="button" onclick={exportar} class="h-8 px-3 rounded-md bg-gray-200 text-gray-800 text-sm hover:bg-gray-300">Baixar CSV</button>
      </div>
    {/if}
  </div>
  {#if minimos.exercicio}
    <div class="overflow-x-auto max-h-[28rem] overflow-y-auto">
      <table class="w-full text-sm" aria-label="Mínimos legais das redes municipais">
        <thead class="sticky top-0 bg-white">
          <tr class="text-left text-gray-500 text-xs">
            {#each [["municipio", "Município", false], ["mde", "MDE (mínimo 25%)", true], ["fundeb_70", "Fundeb na remuneração (mínimo 70%)", true]] as [id, label, num] (id)}
              <th class={num ? "text-right" : ""} aria-sort={coluna === id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
                <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(id)}>{label}{coluna === id ? (sentido === "asc" ? " ▲" : " ▼") : ""}</button>
              </th>
            {/each}
          </tr>
        </thead>
        <tbody>
          {#each linhas as r (r.codigo_ibge)}
            <tr class="border-t border-gray-100" data-testid="linha-minimos">
              <th scope="row" class="py-1.5 text-left font-normal">
                <a class="text-brand-700 underline" href={`/municipio/dinheiro?codigo_ibge=${r.codigo_ibge}`}>{r.municipio}</a>
                <span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>
              </th>
              {#each ["mde", "fundeb_70"] as k (k)}
                <td class="text-right">
                  <span class="tabular-nums">{pctBr(r[k].pct)}</span>
                  <span class={`block text-xs ${MARCA[r[k].marca]?.cls ?? ""}`}>{MARCA[r[k].marca]?.txt ?? r[k].marca}</span>
                </td>
              {/each}
            </tr>
          {:else}
            <tr><td colspan="3" class="py-2 text-gray-500">Nenhuma rede com o filtro.</td></tr>
          {/each}
        </tbody>
      </table>
    </div>
  {/if}
  <p class="text-xs text-gray-600 font-medium">{minimos.aviso}</p>
  <p class="text-xs text-gray-500">
    Fonte: {minimos.fonte?.nome}. Só exercícios fechados (6º bimestre). "Na margem" é até {minimos.margem} ponto acima do mínimo legal e não é
    descumprimento; "não declarado" é a rede que não declarou ou não está carregada, nunca 0%. "Fora do plausível": o valor declarado está
    fora da faixa possível (MDE de {minimos.faixa_plausivel?.mde?.[0] ?? 0}% a {minimos.faixa_plausivel?.mde?.[1] ?? 60}%, Fundeb de {minimos.faixa_plausivel?.fundeb_70?.[0] ?? 0}% a {minimos.faixa_plausivel?.fundeb_70?.[1] ?? 150}%),
    provavelmente um erro de preenchimento; não conta como abaixo nem como cumpre. Método {minimos.metodo}.
  </p>
</section>
