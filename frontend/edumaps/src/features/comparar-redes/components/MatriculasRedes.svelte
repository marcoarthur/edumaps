<!-- src/features/comparar-redes/components/MatriculasRedes.svelte -->
<script>
  // #790 (DT-03): a evolução das matrículas de TODAS as redes municipais da
  // UF, da primeira à última edição do Censo, com o repasse federal e a folha
  // por aluno ao lado ("quem perde alunos recebe menos por aluno?"). Filtro
  // "perdeu mais de X%", o mínimo de alunos, a ordenação e o CSV.
  import { brl, int, normalizar } from "../utils/comparar.js";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { variacaoCurta } from "@/shared/utils/matriculasRedes.js";
  import { MIN_ALUNOS, linhasMatriculas, textoResumoMatriculas, tabelaMatriculas, redesNaEtapa, textoEtapasUf,
    filtrosDa, temGeracao, textoGeracaoUf, textoPp, ALEM_PP, temFutura, textoGeracaoFuturaUf } from "../utils/matriculasRedes.js";
  // #819 (DW-02): a geração até a última edição já nascida, na pré
  // #808 (DV-02): na creche e na pré, a geração (crianças da idade) e a
  // diferença em pontos ao lado da rede, o filtro "além da geração" e a frase.

  /** @type {{ matriculas: object, uf: string }} */
  let { matriculas, uf } = $props();

  let filtro = $state("todas");
  let soGrandes = $state(true);
  let busca = $state("");
  let coluna = $state("variacao");
  let sentido = $state("asc");
  // #799 (DU-03): a etapa do bloco; "total" é a educação básica
  let etapa = $state("total");
  const ETAPAS = $derived([{ etapa: "total", rotulo: "Total" }, ...(matriculas?.etapas ?? [])]);
  const rotuloEtapa = $derived(etapa === "total" ? "" : `${ETAPAS.find((e) => e.etapa === etapa)?.rotulo ?? ""}: `);

  const ed = $derived(matriculas?.edicoes ?? []);
  const comGeracao = $derived(temGeracao(matriculas, etapa));
  const anoFutura = $derived(matriculas?.resumo?.etapas?.[etapa]?.perde_futura?.ano ?? null);
  const filtros = $derived(filtrosDa(matriculas, etapa));
  const pp = $derived(matriculas?.nascidos?.alem_pp ?? ALEM_PP);
  // fora da creche e da pré, o filtro e a coluna da geração voltam ao padrão
  $effect(() => {
    if (!comGeracao && filtro === "alem_geracao") filtro = "todas";
    if (!temFutura(matriculas, etapa) && filtro === "perde_futura") filtro = "todas";
    if (!comGeracao && coluna === "futura") coluna = "variacao";
    if (!comGeracao && (coluna === "geracao" || coluna === "alem_geracao_pp")) coluna = "variacao";
  });
  const linhas = $derived(linhasMatriculas(redesNaEtapa(matriculas?.redes, etapa), { filtro, minAlunos: soGrandes ? MIN_ALUNOS : 0, coluna, sentido, pp })
    .filter((r) => !busca.trim() || normalizar(r.municipio).includes(normalizar(busca.trim()))));
  const COLS = $derived([
    { id: "municipio", label: "Município", num: false },
    { id: "de", label: `${rotuloEtapa}Matrículas ${ed[0] ?? ""}`, num: true },
    { id: "ate", label: `${rotuloEtapa}Matrículas ${ed[ed.length - 1] ?? ""}`, num: true },
    { id: "variacao", label: "Variação", num: true },
    ...(comGeracao ? [{ id: "geracao", label: "Crianças da idade", num: true }, { id: "alem_geracao_pp", label: "Além da geração", num: true },
                      { id: "futura", label: anoFutura ? `Crianças até ${anoFutura}` : "Crianças nos próximos anos", num: true }] : []),
    { id: "repasse_por_aluno", label: "Repasse federal por aluno", num: true },
    { id: "folha_por_aluno", label: "Folha por aluno (SIOPE)", num: true },
  ]);

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = id === "municipio" || id === "variacao" || id === "alem_geracao_pp" || id === "futura" ? "asc" : "desc"; }
  }
  function exportar() {
    const t = tabelaMatriculas(matriculas, linhas, uf);
    baixarCsv(`matriculas-redes-${uf}-${ed[0] ?? ""}-${ed[ed.length - 1] ?? ""}.csv`, csv(t.cabecalho, t.linhas));
  }
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="matriculas-redes" data-testid="matriculas-redes">
  <h2 id="matriculas-redes" class="text-base font-bold text-gray-900">As matrículas das redes{ed.length ? `, ${ed[0]} a ${ed[ed.length - 1]}` : ""}</h2>
  {#if !matriculas?.disponivel}
    <p class="text-sm text-gray-600" data-testid="matriculas-redes-indisponivel">
      {matriculas?.motivo === "serie_sem_rede"
        ? "A série das matrículas por rede ainda não está carregada para todas as edições."
        : "Sem a série das matrículas do Censo Escolar."}
    </p>
  {:else}
    <p class="text-sm text-gray-800" data-testid="matriculas-redes-resumo">{textoResumoMatriculas(matriculas, etapa)}</p>
    {#if textoEtapasUf(matriculas)}<p class="text-sm text-gray-800" data-testid="matriculas-etapas-uf">{textoEtapasUf(matriculas)}</p>{/if}
    {#if textoGeracaoUf(matriculas, etapa, uf)}<p class="text-sm text-gray-800" data-testid="matriculas-geracao-uf">{textoGeracaoUf(matriculas, etapa, uf)}</p>{/if}
    {#if textoGeracaoFuturaUf(matriculas, etapa, uf)}<p class="text-sm text-gray-800" data-testid="matriculas-geracao-futura-uf">{textoGeracaoFuturaUf(matriculas, etapa, uf)}</p>{/if}
    {#if matriculas.etapas?.length}
      <div class="flex flex-wrap items-center gap-2 text-sm" role="group" aria-label="Etapa das matrículas" data-testid="etapa-matriculas">
        <span class="text-gray-600 text-xs">Etapa:</span>
        {#each ETAPAS as e (e.etapa)}
          <button type="button" aria-pressed={etapa === e.etapa} onclick={() => (etapa = e.etapa)} data-testid="etapa-matriculas-{e.etapa}"
            class="px-2 py-0.5 rounded-md border {etapa === e.etapa ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">{e.rotulo}</button>
        {/each}
      </div>
    {/if}
    <div class="flex flex-wrap items-end gap-2">
      <label class="text-xs text-gray-600 flex flex-col gap-1">Mostrar
        <select bind:value={filtro} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-matriculas">
          {#each filtros as f (f.id)}<option value={f.id}>{f.label}</option>{/each}
        </select></label>
      <label class="text-xs text-gray-700 flex items-center gap-1 h-8">
        <input type="checkbox" bind:checked={soGrandes} data-testid="filtro-min-alunos" />
        com pelo menos {int(MIN_ALUNOS)} alunos na rede, na primeira edição</label>
      <label class="text-xs text-gray-600 flex flex-col gap-1">Buscar município
        <input type="search" bind:value={busca} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white w-44" /></label>
      <button type="button" onclick={exportar} class="h-8 px-3 rounded-md bg-gray-200 text-gray-800 text-sm hover:bg-gray-300" data-testid="baixar-csv-matriculas">Baixar CSV</button>
    </div>
    <p class="text-xs text-gray-600" data-testid="matriculas-redes-n">{linhas.length} {linhas.length === 1 ? "rede" : "redes"} na lista.</p>
    <div class="overflow-x-auto max-h-[28rem] overflow-y-auto">
      <table class="w-full text-sm" aria-label="Matrículas das redes municipais por edição">
        <thead class="sticky top-0 bg-white"><tr class="text-left text-gray-500 text-xs">
          {#each COLS as c (c.id)}
            <th class={c.num ? "text-right" : ""} aria-sort={coluna === c.id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
              <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(c.id)}>{c.label}{coluna === c.id ? (sentido === "asc" ? " ▲" : " ▼") : ""}</button>
            </th>
          {/each}
        </tr></thead>
        <tbody>
          {#each linhas as r (r.codigo_ibge)}
            <tr class="border-t border-gray-100" data-testid="mat-rede-{r.codigo_ibge}">
              <th scope="row" class="py-1.5 text-left font-normal">
                <a class="text-brand-700 underline" href={`/municipio/perfil?codigo_ibge=${r.codigo_ibge}`}>{r.municipio}</a>
                {#if r.porte}<span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>{/if}
              </th>
              <td class="text-right tabular-nums">{r.de == null ? "—" : int(r.de)}</td>
              <td class="text-right tabular-nums">{r.ate == null ? "—" : int(r.ate)}</td>
              <td class="text-right whitespace-nowrap {r.variacao?.n < 0 ? 'text-red-800' : ''}">{variacaoCurta(r.variacao, r.variacao_motivo)}</td>
              {#if comGeracao}
                <td class="text-right whitespace-nowrap" data-testid="geracao">{r.geracao?.variacao ? variacaoCurta(r.geracao.variacao) : "—"}</td>
                <td class="text-right whitespace-nowrap {r.alem_geracao_pp < -pp ? 'text-red-800 font-semibold' : ''}" data-testid="alem-geracao">{textoPp(r.alem_geracao_pp)}</td>
                <td class="text-right whitespace-nowrap {r.futura?.variacao?.pct <= -15 ? 'text-red-800 font-semibold' : ''}" data-testid="geracao-futura">
                  {r.futura?.variacao ? variacaoCurta(r.futura.variacao) : r.futura_motivo === "nascendo" ? "ainda nascendo" : "—"}</td>
              {/if}
              <td class="text-right">{r.repasse_por_aluno == null ? "—" : brl(r.repasse_por_aluno)}</td>
              <td class="text-right">{r.folha_por_aluno == null ? "—" : brl(r.folha_por_aluno)}</td>
            </tr>
          {:else}
            <tr><td colspan={COLS.length} class="py-3 text-sm text-gray-600" data-testid="matriculas-redes-vazia">Nenhuma rede com este filtro.</td></tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500">
      Fonte: {matriculas.fonte}, edições {ed.join(", ")}. A matrícula da rede municipal em cada edição: a escola conta na rede e no município
      em que estava naquela edição (a que fechou conta enquanto existiu). Sem a edição anterior, sem variação; com menos de
      {matriculas.base_min ?? 30} alunos na primeira edição, só a diferença em alunos. O repasse federal é o do bloco abaixo; a folha, a do
      SIOPE quando a rede está na base. Com uma etapa escolhida, as colunas, a variação e o filtro "perdeu mais de X%" são os da etapa; o
      mínimo de alunos continua olhando a rede inteira, e o CSV traz todas as etapas. A coincidência entre perder alunos e receber menos por aluno não diz o que causou o quê.
    </p>
    {#if comGeracao}
      <p class="text-xs text-gray-600" role="note" data-testid="matriculas-geracao-aviso">
        ⚠️ "Crianças da idade" é a variação dos nascidos no município na idade da etapa, na coorte de cada edição (a idade em 31 de março);
        "Além da geração" é a variação da rede menos essa, em pontos. "Crianças até {anoFutura ?? "…"}" é a geração das edições seguintes, que
        já nasceram (da última edição do Censo até a última com a coorte completa; na creche, ainda nascendo): é a geração, não a
        matrícula prevista. A rede divide as crianças com as outras redes do município, e
        {matriculas.nascidos.aviso.charAt(0).toLowerCase() + matriculas.nascidos.aviso.slice(1)} Fonte: {matriculas.nascidos.fonte}.
      </p>
    {/if}
  {/if}
</section>
