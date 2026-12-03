<!-- src/features/comparar-redes/components/RepasseFederalRedes.svelte -->
<script>
  // #723 (épico #712): o repasse federal por aluno de TODAS as redes
  // municipais da UF (com ou sem a folha do SIOPE), com a complementação da
  // União ao Fundeb, a mediana do porte e a marca da Amazônia Legal (lista do
  // IBGE). Filtro dentro/fora da Amazônia Legal, ordenação e CSV.
  import { brl, int, vsMediana, normalizar } from "../utils/comparar.js";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";

  /** @type {{ repasse: object, uf: string, onAno?: (a: number) => void }} */
  let { repasse, uf, onAno = () => {} } = $props();

  let amz = $state("todas");   // todas | dentro | fora
  let busca = $state("");
  let coluna = $state("repasse_por_aluno");
  let sentido = $state("desc");

  const COLS = [
    { id: "municipio", label: "Município", num: false },
    { id: "matriculas", label: "Matrículas", num: true },
    { id: "repasse_por_aluno", label: "Repasse federal por aluno", num: true },
    { id: "repasse_vs_mediana_porte", label: "vs. mediana do porte", num: true },
    { id: "complementacao_fundeb_por_aluno", label: "Complementação do Fundeb por aluno", num: true },
    { id: "folha_por_aluno", label: "Folha por aluno (SIOPE)", num: true },
  ];

  const linhas = $derived.by(() => {
    const l = (repasse?.redes ?? [])
      .filter((r) => amz === "todas" || (amz === "dentro") === !!r.amazonia_legal)
      .filter((r) => !busca.trim() || normalizar(r.municipio).includes(normalizar(busca.trim())));
    const c = coluna;
    return [...l].sort((a, b) => {
      if (c === "municipio") return sentido === "asc" ? a.municipio.localeCompare(b.municipio) : b.municipio.localeCompare(a.municipio);
      if (a[c] == null && b[c] == null) return a.municipio.localeCompare(b.municipio);
      if (a[c] == null) return 1;
      if (b[c] == null) return -1;
      return sentido === "asc" ? a[c] - b[c] : b[c] - a[c];
    });
  });
  const nAmz = $derived((repasse?.redes ?? []).filter((r) => r.amazonia_legal).length);
  const semRepasse = $derived(linhas.filter((r) => r.repasse_por_aluno == null).length);

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = id === "municipio" ? "asc" : "desc"; }
  }

  // #772 (DR-03): os programas contínuos sem registro num ano, rede a rede
  let programaLacuna = $state("todos");
  const lacunasUf = $derived(repasse?.lacunas ?? []);
  const programasLacuna = $derived([...new Map(lacunasUf.map((l) => [l.programa, l.rotulo ?? l.programa])).entries()]);
  const lacunasVistas = $derived(
    lacunasUf.filter((l) => programaLacuna === "todos" || l.programa === programaLacuna)
      .sort((a, b) => a.municipio.localeCompare(b.municipio, "pt-BR") || a.ano - b.ano),
  );

  function exportarLacunas() {
    const cab = ["Código IBGE", "Município", "Programa", "Ação", "Ano sem registro"];
    const ls = lacunasVistas.map((l) => [l.codigo_ibge, l.municipio, l.rotulo ?? l.programa, l.acao ?? "", l.ano]);
    ls.push([], [`Fonte: ${repasse.fonte}.`], [repasse.texto_lacuna ?? ""]);
    baixarCsv(`programas-sem-registro-${uf}.csv`, csv(cab, ls));
  }

  function exportar() {
    const cab = ["Código IBGE", "Município", "Porte", "Amazônia Legal", "Matrículas", "Repasse federal no ano (R$)",
      "Repasse federal por aluno (R$)", "vs. mediana do porte (%)", "Complementação do Fundeb por aluno (R$)", "Folha por aluno (R$)"];
    const ls = linhas.map((r) => [r.codigo_ibge, r.municipio, rotuloPorte(r.porte), r.amazonia_legal ? "sim" : "não", r.matriculas,
      r.repasse_total, r.repasse_por_aluno, r.repasse_vs_mediana_porte, r.complementacao_fundeb_por_aluno, r.folha_por_aluno]);
    if (repasse.denominador) ls.push([], [`Denominador: ${repasse.denominador}`]);   // #747
    ls.push([], [`Fonte: ${repasse.fonte}. Ano do repasse: ${repasse.ano}; matrículas do Censo ${repasse.ano_censo}; Amazônia Legal: lista do IBGE, edição ${repasse.amazonia_legal_edicao ?? "—"}.`]);
    baixarCsv(`repasse-federal-por-aluno-${uf}-${repasse.ano ?? "sem-ano"}.csv`, csv(cab, ls));
  }
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="repasse-federal" data-testid="repasse-federal">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="repasse-federal" class="text-base font-bold text-gray-900">O repasse federal por aluno ({repasse.ano ?? "sem ano"})</h2>
      <p class="text-sm text-gray-700">
        Todas as {repasse.redes.length} redes municipais de {uf}, com ou sem a folha na base: o que a União repassou ao município na função
        Educação, por aluno da rede municipal{nAmz ? `; ${nAmz} na Amazônia Legal 🌳` : ""}.
      </p>
    </div>
    <div class="flex flex-wrap items-end gap-2">
      {#if (repasse.anos ?? []).length > 1}
        <label class="text-xs text-gray-600 flex flex-col gap-1">Ano do repasse
          <select value={repasse.ano} onchange={(e) => onAno(Number(e.currentTarget.value))} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
            {#each repasse.anos as a (a)}<option value={a}>{a}</option>{/each}
          </select></label>
      {/if}
      <label class="text-xs text-gray-600 flex flex-col gap-1">Amazônia Legal
        <select bind:value={amz} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-amazonia">
          <option value="todas">Todas as redes</option>
          <option value="dentro">Só dentro</option>
          <option value="fora">Só fora</option>
        </select></label>
      <label class="text-xs text-gray-600 flex flex-col gap-1">Buscar município
        <input type="search" bind:value={busca} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white w-44" /></label>
      <button type="button" onclick={exportar} class="h-8 px-3 rounded-md bg-gray-200 text-gray-800 text-sm hover:bg-gray-300">Baixar CSV</button>
    </div>
  </div>
  {#if (repasse.amazonia_por_porte ?? []).length}
    <!-- #747 (DM-05): dentro × fora da Amazônia Legal, por porte -->
    <div class="overflow-x-auto">
      <table class="w-full text-sm" aria-label="Repasse por aluno dentro e fora da Amazônia Legal">
        <caption class="text-left text-sm font-semibold text-gray-800 mb-1">🌳 Dentro × fora da Amazônia Legal (mediana por aluno, por porte)</caption>
        <thead>
          <tr class="text-left text-gray-500 text-xs">
            <th>Porte</th>
            <th class="text-right">Dentro: redes</th><th class="text-right">Dentro: repasse</th><th class="text-right">Dentro: complementação</th>
            <th class="text-right">Fora: redes</th><th class="text-right">Fora: repasse</th><th class="text-right">Fora: complementação</th>
          </tr>
        </thead>
        <tbody>
          {#each repasse.amazonia_por_porte as p (p.porte)}
            <tr class="border-t border-gray-100">
              <th scope="row" class="py-1.5 text-left font-normal">{rotuloPorte(p.porte)}</th>
              <td class="text-right">{p.dentro.n}</td>
              <td class="text-right font-medium">{p.dentro.n ? (p.dentro.repasse_por_aluno == null ? "poucas redes" : brl(p.dentro.repasse_por_aluno)) : "—"}</td>
              <td class="text-right">{p.dentro.complementacao_fundeb_por_aluno == null ? "" : brl(p.dentro.complementacao_fundeb_por_aluno)}</td>
              <td class="text-right">{p.fora.n}</td>
              <td class="text-right font-medium">{p.fora.n ? (p.fora.repasse_por_aluno == null ? "poucas redes" : brl(p.fora.repasse_por_aluno)) : "—"}</td>
              <td class="text-right">{p.fora.complementacao_fundeb_por_aluno == null ? "" : brl(p.fora.complementacao_fundeb_por_aluno)}</td>
            </tr>
          {/each}
        </tbody>
      </table>
      <p class="text-xs text-gray-500 mt-1">A mediana de cada lado só com {repasse.min_redes_mediana ?? 3} redes ou mais com repasse no porte; com menos, "poucas redes".
        Diferença entre os lados não é causa: o porte, a matrícula e o VAAF da UF também pesam.</p>
    </div>
  {/if}
  <div class="overflow-x-auto">
    <table class="w-full text-sm" aria-label="Repasse federal por aluno das redes municipais">
      <thead>
        <tr class="text-left text-gray-500 text-xs">
          {#each COLS as c (c.id)}
            <th class={c.num ? "text-right" : ""} aria-sort={coluna === c.id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
              <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(c.id)}>{c.label}{coluna === c.id ? (sentido === "asc" ? " ▲" : " ▼") : ""}</button>
            </th>
          {/each}
        </tr>
      </thead>
      <tbody>
        {#each linhas as r (r.codigo_ibge)}
          <tr class="border-t border-gray-100 align-top" data-testid="linha-repasse">
            <th scope="row" class="py-1.5 text-left font-normal">
              <a class="text-brand-700 underline" href={`/municipio/dinheiro?codigo_ibge=${r.codigo_ibge}`}>{r.municipio}</a>
              {#if r.amazonia_legal}<span class="ml-1" title="Na Amazônia Legal (lista do IBGE)" aria-label="Amazônia Legal">🌳</span>{/if}
              <span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>
            </th>
            <td class="text-right">{int(r.matriculas)}</td>
            <td class="text-right font-medium">{brl(r.repasse_por_aluno)}</td>
            <td class="text-right">{vsMediana(r.repasse_vs_mediana_porte)}</td>
            <td class="text-right">{brl(r.complementacao_fundeb_por_aluno)}</td>
            <td class="text-right">{brl(r.folha_por_aluno)}</td>
          </tr>
        {/each}
        {#if !linhas.length}
          <tr><td colspan="6" class="py-3 text-sm text-gray-600">Nenhuma rede com estes filtros.</td></tr>
        {/if}
      </tbody>
    </table>
  </div>
  <!-- #772 (DR-03): os programas sem registro num ano -->
  <div class="space-y-2 border-t border-gray-100 pt-3" data-testid="lacunas-uf">
    <div class="flex flex-wrap items-end justify-between gap-2">
      <h3 class="text-sm font-semibold text-gray-800">⚠️ Programas sem registro num ano ({lacunasUf.length})</h3>
      {#if lacunasUf.length}
        <div class="flex flex-wrap items-end gap-2">
          <label class="text-xs text-gray-600 flex flex-col gap-1">Programa
            <select bind:value={programaLacuna} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" aria-label="Programa sem registro">
              <option value="todos">Todos</option>
              {#each programasLacuna as [p, rot] (p)}<option value={p}>{rot}</option>{/each}
            </select></label>
          <button type="button" onclick={exportarLacunas} class="h-8 px-3 rounded-md bg-gray-200 text-gray-800 text-sm hover:bg-gray-300">Baixar CSV</button>
        </div>
      {/if}
    </div>
    {#if lacunasUf.length}
      <p class="text-xs text-amber-900">{repasse.texto_lacuna}</p>
      <div class="overflow-x-auto max-h-72 overflow-y-auto">
        <table class="w-full text-sm" aria-label="Programas sem registro num ano">
          <thead class="sticky top-0 bg-white"><tr class="text-left text-gray-500 text-xs"><th>Município</th><th>Programa</th><th class="text-right">Ano sem registro</th></tr></thead>
          <tbody>
            {#each lacunasVistas as l (`${l.codigo_ibge}-${l.programa}-${l.ano}`)}
              <tr class="border-t border-gray-100" data-testid="linha-lacuna">
                <th scope="row" class="py-1.5 text-left font-normal"><a class="text-brand-700 underline" href={`/municipio/dinheiro?codigo_ibge=${l.codigo_ibge}`}>{l.municipio}</a></th>
                <td title={l.acao ? `Ação orçamentária ${l.acao}` : ""}>{l.rotulo ?? l.programa}</td>
                <td class="text-right tabular-nums">{l.ano}</td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
      <p class="text-xs text-gray-500">Só os programas de repasse contínuo (merenda, transporte, PDDE e a complementação do Fundeb), no ano entre dois anos com registro. Os de obra ou convênio (Proinfância, infraestrutura) são esporádicos e não entram.</p>
    {:else}
      <p class="text-sm text-gray-600">Nenhum programa contínuo sem registro nos anos carregados.</p>
    {/if}
  </div>

  <div class="text-xs text-gray-500 space-y-1">
    <p><strong>Repasse federal por aluno</strong>: a soma do que a União transferiu ao município em {repasse.ano} na função Educação
      (PNAE, PNATE, PDDE, a complementação da União ao Fundeb e os demais programas; Portal da Transparência, CGU), dividida pelas matrículas
      da rede municipal no Censo {repasse.ano_censo ?? ""}. Não inclui a parte do Fundeb formada pelos impostos do estado e dos municípios, nem o
      salário-educação. <strong>vs. mediana do porte</strong>: acima (+) ou abaixo (−) da mediana das redes do mesmo porte de {uf} com repasse, só com {repasse.min_redes_mediana ?? 3} redes ou mais no porte.</p>
    <p><strong>Complementação do Fundeb</strong>: o dinheiro da União que completa o Fundeb das redes com menos recursos (VAAF, VAAT e VAAR):
      é o que mais muda entre as regiões. <strong>Folha por aluno</strong>: a do quadro acima, "—" onde a rede não tem a folha do SIOPE na base.
      {#if semRepasse}{semRepasse} rede(s) sem repasse registrado no ano aparecem com "—".{/if}</p>
    {#if repasse.denominador}<p data-testid="denominador"><strong>Por aluno</strong>: {repasse.denominador}</p>{/if}
    <p>🌳 <strong>Amazônia Legal</strong>: a lista oficial do IBGE{repasse.amazonia_legal_edicao ? ` (edição ${repasse.amazonia_legal_edicao})` : ""}.</p>
  </div>
</section>
