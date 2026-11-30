<script>
  // src/features/schools/components/panel/FolhaPorAluno.svelte
  // #619 (QG-02 da P5): a folha por aluno nas escolas da rede, pelo nível
  // socioeconômico (INSE) da escola, com as só de educação infantil à
  // parte. Responde "o recurso chegou às escolas que mais precisam?".
  import { textoEscolasComFolha, textoAvisoSemFolha } from "../../utils/redeFolha.js";   // #675
  import { textoIntroPorAluno, textoComparaNiveis, linhaNivel, textoExtremos, textoForaPorAluno, textoIndisponivelPorAluno, niveisPadraoReforco, simulaReforco, textoReforco } from "../../utils/porAluno.js";

  /** @type {{ porAluno: object|null, ano?: number|null, salarioMensal?: number|null }} */
  let { porAluno = null, ano = null, salarioMensal = null, semFolha = null } = $props();   // #675: semFolha
  let verSemFolha = $state(false);

  // #628 (QN-01 da P2): quanto custa levar as escolas à mediana da rede
  let etapaReforco = $state("outras");
  let niveisReforco = $state(null);   // null = o padrão (o nível mais baixo com 3 escolas ou mais)
  const niveisEscolhidos = $derived(niveisReforco ?? niveisPadraoReforco(porAluno, etapaReforco));
  const niveisDaEtapa = $derived(((porAluno?.grupos ?? []).find((g) => g.etapa === etapaReforco)?.niveis ?? []).map((y) => y.nivel));
  const sim = $derived(simulaReforco(porAluno, { etapa: etapaReforco, niveis: niveisEscolhidos, salarioMensal }));
  const noReforco = $derived(new Set(sim?.escolas ?? []));
  function alternaNivel(nv) {
    const atual = new Set(niveisEscolhidos);
    if (atual.has(nv)) atual.delete(nv); else atual.add(nv);
    niveisReforco = [...atual].sort();
  }

  // #625 (QV-02 da P6): a lista das escolas, ordenável e filtrável
  let filtroNivel = $state("");
  let filtroEtapa = $state("");
  let ordem = $state({ campo: "por_aluno", sobe: true });
  const niveisLista = $derived([...new Set((porAluno?.lista ?? []).map((e) => e.nivel ?? "sem INSE"))].sort());
  const linhas = $derived.by(() => {
    const l = (porAluno?.lista ?? []).filter((e) => (!filtroNivel || (e.nivel ?? "sem INSE") === filtroNivel)
      && (!filtroEtapa || e.etapa === filtroEtapa));
    const { campo, sobe } = ordem;
    return [...l].sort((a, b) => {
      const x = a[campo] ?? "", y = b[campo] ?? "";
      const c = typeof x === "number" && typeof y === "number" ? x - y : String(x).localeCompare(String(y), "pt-BR");
      return sobe ? c : -c;
    });
  });
  function ordenar(campo) {
    ordem = ordem.campo === campo ? { campo, sobe: !ordem.sobe } : { campo, sobe: true };
  }
  const seta = (campo) => (ordem.campo === campo ? (ordem.sobe ? " ↑" : " ↓") : "");
  const brlInt = (v) => `R$ ${Math.round(Number(v)).toLocaleString("pt-BR")}`;
  const umDec = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
  const ETAPA_CURTA = { outras: "Fundamental e outras", infantil: "Educação infantil" };

  const ROTULO = { outras: "Escolas com ensino fundamental ou outras etapas", infantil: "Escolas só de educação infantil (creche e pré-escola)" };
  const compara = $derived(textoComparaNiveis(porAluno));
</script>

{#if porAluno?.indisponivel}
  <p class="text-xs text-gray-500" data-testid="por-aluno-indisponivel">{textoIndisponivelPorAluno(porAluno, ano)}</p>
{:else if porAluno?.grupos?.length}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="folha-por-aluno">
    <h2 class="text-base font-bold text-gray-900 mb-1">A folha por aluno nas escolas da rede</h2>
    <p class="text-xs text-gray-500 mb-3">{textoIntroPorAluno(porAluno, ano)}</p>
    <!-- #675 (QG-17 da P5): as escolas municipais sem nenhuma linha na folha -->
    {#if semFolha?.escolas}
      <div class="text-xs mb-3" data-testid="escolas-sem-folha">
        <p class="text-gray-700" data-testid="escolas-com-folha">{textoEscolasComFolha(semFolha)}</p>
        {#if semFolha.aviso}
          <p class="mt-1 text-amber-800" data-testid="aviso-sem-folha">{textoAvisoSemFolha(semFolha)}</p>
        {/if}
        {#if semFolha.lista?.length}
          {#if semFolha.lista.length > 5}
            <button type="button" class="text-blue-700 underline mt-1" data-testid="ver-sem-folha" onclick={() => (verSemFolha = !verSemFolha)}>
              {verSemFolha ? "Esconder" : "Ver"} as {semFolha.lista.length} escolas sem folha
            </button>
          {/if}
          {#if semFolha.lista.length <= 5 || verSemFolha}
            <ul class="mt-1 list-disc ml-5 text-gray-700" data-testid="lista-sem-folha">
              {#each semFolha.lista as e (e.cod_inep)}
                <li>{e.escola} ({Number(e.matriculas).toLocaleString("pt-BR")} {e.matriculas === 1 ? "matrícula" : "matrículas"})</li>
              {/each}
            </ul>
          {/if}
        {/if}
      </div>
    {/if}
    {#if compara}
      <p class="text-sm text-gray-800 mb-3" data-testid="por-aluno-compara">{compara}</p>
    {/if}
    {#each porAluno.grupos as g (g.etapa)}
      <div class="mb-3" data-testid="por-aluno-{g.etapa}">
        <p class="text-sm font-semibold text-gray-800">{ROTULO[g.etapa]}: {g.escolas} {g.escolas === 1 ? "escola" : "escolas"}</p>
        <ul class="text-sm text-gray-700 mt-1 space-y-0.5">
          {#each g.niveis as y (y.nivel)}<li>{linhaNivel(y)}</li>{/each}
        </ul>
        {#if textoExtremos(g)}<p class="text-xs text-gray-600 mt-1">{textoExtremos(g)}</p>{/if}
      </div>
    {/each}
    {#if porAluno.lista?.length}
      <div class="mb-3 rounded-md border border-blue-100 bg-blue-50/40 p-3" data-testid="reforco">
        <p class="text-sm font-semibold text-gray-800">Quanto custa levar as escolas à mediana da rede</p>
        <div class="flex flex-wrap gap-3 items-center mt-2 text-xs text-gray-700">
          <label>Etapa
            <select class="ml-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={etapaReforco}
              onchange={() => (niveisReforco = null)} data-testid="reforco-etapa">
              {#each (porAluno.grupos ?? []) as g (g.etapa)}<option value={g.etapa}>{g.etapa === "infantil" ? "Educação infantil" : "Fundamental e outras"}</option>{/each}
            </select>
          </label>
          {#each niveisDaEtapa as nv (nv)}
            <label class="inline-flex items-center gap-1">
              <input type="checkbox" checked={niveisEscolhidos.includes(nv)} onchange={() => alternaNivel(nv)} data-testid="reforco-nivel" />
              {nv === "sem INSE" ? "Sem INSE" : `INSE ${nv.replace(/^Nível/, "nível")}`}
            </label>
          {/each}
        </div>
        <p class="text-sm text-gray-800 mt-2" data-testid="reforco-texto">{textoReforco(sim, niveisEscolhidos, salarioMensal) || "Escolha ao menos um nível."}</p>
        <p class="text-xs text-gray-500 mt-1">
          A conta soma, escola a escola, (mediana − folha por aluno) × matrículas. É uma estimativa pela folha declarada,
          não o custo real de contratar (encargos, vagas, concurso); a mediana muda com o reforço; não é a regra do VAAR.
          As escolas da conta aparecem marcadas na lista abaixo.
        </p>
      </div>
      <details class="mb-3" data-testid="por-aluno-lista">
        <summary class="text-sm font-medium text-blue-700 cursor-pointer">Ver as {porAluno.lista.length} escolas, uma a uma</summary>
        <div class="flex flex-wrap gap-3 items-end mt-2 mb-2">
          <label class="text-xs text-gray-600">Nível socioeconômico
            <select class="block h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={filtroNivel} data-testid="filtro-nivel">
              <option value="">Todos</option>
              {#each niveisLista as nv (nv)}<option value={nv}>{nv === "sem INSE" ? "Sem INSE" : `INSE ${nv.replace(/^Nível/, "nível")}`}</option>{/each}
            </select>
          </label>
          <label class="text-xs text-gray-600">Etapa
            <select class="block h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={filtroEtapa} data-testid="filtro-etapa">
              <option value="">Todas</option>
              <option value="outras">Fundamental e outras</option>
              <option value="infantil">Educação infantil</option>
            </select>
          </label>
          <span class="text-xs text-gray-500" data-testid="lista-contagem">{linhas.length} {linhas.length === 1 ? "escola" : "escolas"}</span>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-sm">
            <thead>
              <tr class="text-left text-xs text-gray-500 border-b">
                <th class="py-1 pr-2"><button type="button" onclick={() => ordenar("escola")}>Escola{seta("escola")}</button></th>
                <th class="py-1 pr-2"><button type="button" onclick={() => ordenar("etapa")}>Etapa{seta("etapa")}</button></th>
                <th class="py-1 pr-2"><button type="button" onclick={() => ordenar("nivel")}>INSE{seta("nivel")}</button></th>
                <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("matriculas")}>Matrículas{seta("matriculas")}</button></th>
                <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("por_aluno")}>Folha por aluno{seta("por_aluno")}</button></th>
                <th class="py-1 text-right"><button type="button" onclick={() => ordenar("prof_100")}>Profissionais por 100 alunos{seta("prof_100")}</button></th>
              </tr>
            </thead>
            <tbody>
              {#each linhas as e (e.cod_inep)}
                <tr class="border-b border-gray-100" data-testid="linha-escola">
                  <td class="py-1 pr-2"><a class="text-blue-700 underline" href={`/escola/financeiro?inep=${e.cod_inep}${ano ? `&ano=${ano}` : ""}`}>{e.escola ?? `Escola ${e.cod_inep}`}</a>{#if noReforco.has(e.cod_inep)}<span class="ml-1 text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded px-1" data-testid="marca-reforco">no reforço</span>{/if}</td>
                  <td class="py-1 pr-2">{ETAPA_CURTA[e.etapa]}</td>
                  <td class="py-1 pr-2">{e.nivel ? e.nivel.replace(/^Nível /, "") : "—"}</td>
                  <td class="py-1 pr-2 text-right">{Number(e.matriculas).toLocaleString("pt-BR")}</td>
                  <td class="py-1 pr-2 text-right">{brlInt(e.por_aluno)}</td>
                  <td class="py-1 text-right">{umDec(e.prof_100)}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      </details>
    {/if}
    <p class="text-xs text-gray-500" data-testid="por-aluno-fora">{textoForaPorAluno(porAluno)}</p>
    <p class="text-xs text-gray-500 mt-1" data-testid="por-aluno-aviso">
      A etapa pesa: creche e tempo integral custam mais por aluno, e escolas pequenas variam mais. O nível
      socioeconômico é o INSE do INEP (escolas sem SAEB ficam sem nível). A folha é a que o município declara ao
      SIOPE; não é a avaliação legal da equidade (VAAR).
    </p>
  </section>
{/if}
