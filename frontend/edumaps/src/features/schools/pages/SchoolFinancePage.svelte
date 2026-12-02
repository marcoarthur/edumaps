<!-- src/features/schools/pages/SchoolFinancePage.svelte -->
<script>
  // src/features/schools/pages/SchoolFinancePage.svelte
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { onMount, onDestroy } from "svelte";
  import {
    getSchoolFinance,
    requestSchoolSiope,
    watchJobProgress,
  } from "../api/schoolApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { fetchMe } from "@/features/gestor/api/gestorPesquisasApi.js";
  import SchoolFinance from "../components/panel/SchoolFinance.svelte";
  import { urlPainelRede } from "../utils/redeFolha.js";   // #614
  import FinanceAusencia from "../components/panel/FinanceAusencia.svelte";

  let inep = $state(null);
  let escola = $state(null);
  let series = $state([]);
  let categorias = $state([]);
  let porFonte = $state(null);
  let mesesIncompletos = $state([]);
  let mesesSecretaria = $state([]);
  let docentes = $state(null);
  let salarioRede = $state(null);
  let municipioIbge = $state(null);   // #601
  let cargaFolha = $state(null);
  let salarioEscola = $state(null);
  let totalProfissionais = $state(0);
  let origem = $state("escola");
  let rede = $state(null);   // #610
  let fundeb = $state(null); // #611
  let porAluno = $state(null); // #619
  let declaracaoParcial = $state(null); // #650
  let folhaPorAlunoRede = $state(null); // #659
  let porAlunoEscola = $state(null); // #622
  let rotuloOrigem = $state(null);
  // #422: por que não há folha e onde há (vêm do /finance)
  let ausencia = $state(null);
  let cobertura = $state(null);
  // #491 (RJ-02): o ano (exercício) mostrado e os anos com folha.
  let ano = $state(null);
  let anos = $state([]);
  let periodo = $state(null);
  let loading = $state(true);
  let error = $state(null);
  // #615 (QF-02 da P2): o ano do painel no endereço (o link abre no ano escolhido)
  let avisoAno = $state(null);

  function poeAnoNoEndereco(a) {
    const u = new URL(window.location.href);
    if (a) u.searchParams.set("ano", String(a)); else u.searchParams.delete("ano");
    window.history.replaceState(window.history.state, "", u.pathname + u.search);
  }

  // SIOPE (remuneração municipal): só a rede municipal tem dados.
  let siope = $state(null);
  let gestorDaEscola = $state(false);
  let anoSelecionado = $state(null);
  let buscando = $state(false);
  let progresso = $state(null);
  let erroSiope = $state(null);
  let cancelarWatch = null;

  const siopeHabilitado = $derived(!!siope?.habilitado && gestorDaEscola);
  // #614 (QF-01 da P2): a porta do painel da rede pelo município (escola da rede municipal)
  const linkRede = $derived(siope?.habilitado ? urlPainelRede(municipioIbge, ano) : null);

  const anosDisponiveis = $derived.by(() => {
    if (!siope?.habilitado) return [];
    const presentes = new Set((siope.anos_presentes ?? []).map(Number));
    const out = [];
    for (let ano = siope.ano_inicial; ano <= siope.ano_atual; ano += 1) {
      if (!presentes.has(ano)) out.push(ano);
    }
    return out;
  });

  async function loadFinance(codInep, anoPedido = null) {
    loading = true;
    error = null;
    try {
      const data = await getSchoolFinance(codInep, anoPedido);
      ano = data.ano ?? null;
      poeAnoNoEndereco(ano);
      anos = data.anos ?? [];
      periodo = data.periodo ?? null;
      escola = data.escola ?? null;
      series = data.series ?? [];
      categorias = data.categorias ?? [];
      porFonte = data.por_fonte ?? null;
      mesesIncompletos = data.meses_incompletos ?? [];
      mesesSecretaria = data.meses_secretaria ?? [];
      docentes = data.docentes ?? null;
      salarioRede = data.salario_rede ?? null;
      municipioIbge = data.municipio_ibge ?? null;
      cargaFolha = data.carga_folha ?? null;
      salarioEscola = data.salario_escola ?? null;
      totalProfissionais = data.total_profissionais ?? 0;
      origem = data.origem ?? "escola";
      rede = data.rede ?? null;
      fundeb = data.fundeb ?? null;
      porAluno = data.folha_por_aluno ?? null;
      declaracaoParcial = data.declaracao_parcial ?? null;
      folhaPorAlunoRede = data.folha_por_aluno_rede ?? null;
      porAlunoEscola = data.folha_por_aluno_escola ?? null;
      rotuloOrigem = data.rotulo_origem ?? null;
      siope = data.siope ?? null;
      ausencia = data.ausencia ?? null;
      cobertura = data.cobertura ?? null;
      anoSelecionado = anosDisponiveis.at(-1) ?? null;
    } catch (err) {
      // #615: ano sem folha no endereço → o mais recente, com o aviso
      if (anoPedido && err instanceof ApiError && err.status === 400) {
        avisoAno = `Não há folha em ${anoPedido}; abrimos o ano mais recente.`;
        return loadFinance(codInep, null);
      }
      escola = null;
      rede = null;
      fundeb = null;
      porAluno = null;
      declaracaoParcial = null;
      folhaPorAlunoRede = null;
      porAlunoEscola = null;
      series = [];
      categorias = [];
      porFonte = null;
      mesesIncompletos = [];
      mesesSecretaria = [];
      docentes = null;
      salarioRede = null;
      cargaFolha = null;
      salarioEscola = null;
      siope = null;
      error =
        err instanceof ApiError
          ? err.message
          : "Erro ao carregar o painel financeiro.";
    } finally {
      loading = false;
    }
  }

  // O disparo do SIOPE exige sessão do gestor da escola; o card só aparece
  // para ele (sem validação adicional de titularidade).
  async function checarGestor(codInep) {
    restaurarSessao();
    try {
      const me = await fetchMe();
      gestorDaEscola = String(me.cod_inep) === String(codInep);
    } catch {
      gestorDaEscola = false;
    }
  }

  async function buscarSiope() {
    if (!anoSelecionado) return;
    buscando = true;
    erroSiope = null;
    progresso = { percent: 0, message: "Enfileirando…" };
    try {
      const { job_id } = await requestSchoolSiope(inep, Number(anoSelecionado));
      cancelarWatch = watchJobProgress(job_id, {
        onProgress: (p) => {
          progresso = p;
        },
        onDone: async () => {
          buscando = false;
          progresso = null;
          addToast("Dados do SIOPE atualizados.", "success");
          await loadFinance(inep);
        },
        onError: (msg) => {
          buscando = false;
          progresso = null;
          erroSiope = msg;
        },      });
    } catch (err) {
      buscando = false;
      progresso = null;
      erroSiope =
        err instanceof ApiError
          ? err.message
          : "Não foi possível iniciar a busca no SIOPE.";
    }
  }

  onMount(() => {
    const params = new URLSearchParams(window.location.search);
    const code = params.get("inep");
    const anoUrl = params.get("ano");
    if (code) {
      inep = code;
      loadFinance(code, anoUrl && /^\d{4}$/.test(anoUrl) ? Number(anoUrl) : null);
      checarGestor(code);
    } else {
      loading = false;
      error = "Nenhum código INEP informado (?inep=XXXXXXXX).";
    }
  });

  onDestroy(() => cancelarWatch?.());

  function goBack() {
    window.location.href = inep ? `/escola/panel?inep=${inep}` : "/escola/search";
  }
</script>

<div class="space-y-6">
  <header class="flex items-center justify-between flex-wrap gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Painel Financeiro</h1>
      {#if escola?.nome}
        <p class="text-sm text-gray-600 mt-1">
          {escola.nome} · INEP {inep}
        </p>
      {/if}
    </div>
    <button
      type="button"
      onclick={goBack}
      class="px-4 py-2 bg-gray-200 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-300 transition-colors"
    >
      ← Voltar ao painel
    </button>
  </header>

  {#if avisoAno}
    <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded-md p-3" role="note" data-testid="aviso-ano">{avisoAno}</p>
  {/if}

  {#if loading}
    <div class="text-center py-12">
      <p class="text-gray-500">Carregando dados financeiros…</p>
    </div>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4">
      {error}
    </div>
  {:else}
    {#if siopeHabilitado}
      <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3">
        <div>
          <h2 class="text-sm font-semibold text-gray-900">
            Dados do SIOPE (remuneração municipal)
          </h2>
          <p class="text-xs text-gray-600 mt-1">
            Baixe os dados de um ano que ainda não está disponível. A busca roda
            em segundo plano (você pode acompanhar o progresso abaixo).
          </p>
        </div>

        {#if anosDisponiveis.length === 0}
          <p class="text-sm text-gray-500">Todos os anos já foram baixados.</p>
        {:else}
          <div class="flex flex-wrap items-center gap-2">
            <label class="text-sm text-gray-600">
              Ano
              <select
                bind:value={anoSelecionado}
                disabled={buscando}
                class="ml-1 h-9 px-2 rounded-md border border-gray-300 text-sm bg-white disabled:opacity-50"
              >
                {#each anosDisponiveis as ano (ano)}
                  <option value={ano}>{ano}</option>
                {/each}
              </select>
            </label>
            <button
              type="button"
              onclick={buscarSiope}
              disabled={buscando}
              class="px-4 py-2 rounded-md bg-brand-700 text-white text-sm font-semibold hover:bg-brand-600 disabled:opacity-50 transition-colors"
            >
              {buscando ? "Buscando…" : "Buscar informações via SIOPE"}
            </button>
          </div>
        {/if}

        {#if progresso}
          <div class="space-y-1">
            <div class="h-2 bg-gray-100 rounded-full overflow-hidden">
              <div
                class="h-full bg-brand-600 transition-all"
                style={`width:${Math.min(100, Math.max(0, progresso.percent ?? 0))}%`}
              ></div>
            </div>
            <p class="text-xs text-gray-500">
              {progresso.message ?? "Processando…"}
              ({Math.round(progresso.percent ?? 0)}%)
            </p>
          </div>
        {/if}

        {#if erroSiope}
          <p class="text-sm text-red-600" role="alert">{erroSiope}</p>
        {/if}
      </section>
    {/if}

    {#if series.length === 0}
      <FinanceAusencia
        motivo={ausencia}
        rede={escola?.dependencia_administrativa}
        {cobertura}
        {gestorDaEscola}
      />
    {:else}
      {#if anos.length > 0}
        <div class="flex items-center gap-2">
          <label for="ano-folha" class="text-sm text-gray-600">Ano da folha</label>
          <select
            id="ano-folha"
            value={ano}
            onchange={(e) => { avisoAno = null; loadFinance(inep, Number(e.currentTarget.value)); }}
            class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white"
          >
            {#each anos as a (a)}<option value={a}>{a}</option>{/each}
          </select>
          <span class="text-xs text-gray-500">Os totais, as categorias e os gráficos são deste ano.</span>
        </div>
      {/if}
      {#if municipioIbge}
        <p class="text-sm"><a class="text-blue-700 hover:underline" href={`/municipio/dinheiro?codigo_ibge=${municipioIbge}`}>💰 O dinheiro da educação no município: repasses, PDDE, execução do orçamento →</a></p>
      {/if}
      <SchoolFinance {inep} {escola} {series} {categorias} {porFonte} {mesesIncompletos} {mesesSecretaria} {docentes} {salarioRede} {municipioIbge} {cargaFolha} {salarioEscola} {totalProfissionais} {origem} {rede} {fundeb} {porAluno} {declaracaoParcial} {folhaPorAlunoRede} {porAlunoEscola} {linkRede} {ano} {periodo} />
    {/if}
  {/if}
  <FonteDado tela="financeiro" class="pt-2" />
</div>
