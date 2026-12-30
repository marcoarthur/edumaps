<!-- src/features/comparar-redes/pages/CompararRedesPage.svelte -->
<script>
  // #648 (QG-04 da P5): "quanto cada rede da UF gasta por aluno, quanto do
  // Fundeb vai para a folha e que resultado tem?". As redes municipais da UF
  // lado a lado, com filtro de porte, numa tabela ordenável e num gráfico de
  // dispersão; cada rede abre o painel de folha e Fundeb dela. Os filtros
  // ficam no endereço (/municipio/comparar-redes?uf=MT&ano=2025&porte=…).
  import { onMount } from "svelte";
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { ApiError } from "@/shared/api/client.js";
  import { UFS, PORTES, rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { getCompararRedes, getPddeRetido, getAcumulo, getEfetivos } from "../api/compararRedesApi.js";
  import RedesDispersao from "../components/RedesDispersao.svelte";
  import RepasseFederalRedes from "../components/RepasseFederalRedes.svelte";   // #723
  import MatriculasRedes from "../components/MatriculasRedes.svelte";   // #790
  import { variacaoCurta } from "@/shared/utils/matriculasRedes.js";
  import MinimosRedes from "../components/MinimosRedes.svelte";   // #770
  import FundebRedes from "../components/FundebRedes.svelte";   // #906
  import PddeRetidoRedes from "../components/PddeRetidoRedes.svelte";   // #797
  import AcumuloRedes from "../components/AcumuloRedes.svelte";   // #1117
  import EfetivosRedes from "../components/EfetivosRedes.svelte";   // #1121
  import { ETAPAS, brl, pct, dec, int, idebDa, avisos, ordenar, resumo, endereco, vsMediana, normalizar, textoPiso, marcada, vsIdeb, textoCriterioGasta, tabelaComparacao, nomeCsvComparacao, temEstimada, textoDependencia, excluidaPelaEstimativa, excluidasPelaEstimativa, textoExcluida, linhasCortes, textoRegraCortes, brlCorte, idebCorte, alcance, textoAlcance, textoMotivoFora, textoInse, textoInseQuadro, fraseInseMarcadas, textoInseParecido, soComInseParecido, textoRegraInseParecido, textoResumoQuadro, textoIdebEscolas, textoIdebCelula, textoVariacaoIdeb, motivoSemVariacao, fraseVariacaoIdeb, textoPartesVariacao, tituloPartesVariacao, fraseIdebUmaEscola, textoPersistencia, textoRegraPersistencia, leiturasRede, contagemLeituras, textoContagem, ordenarPorLeituras } from "../utils/comparar.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { comFontes } from "@/features/ranking-recorte/utils/exportar.js";
  import { fontesDaTela } from "@/features/fontes/utils.js";
  import { getFontes } from "@/features/fontes/api/fontesApi.js";
  import { tick } from "svelte";
  import { IndiceSecoes, Secao } from "@/shared/ui";

  let uf = $state("");
  let ano = $state(null);
  let porte = $state("");
  let etapa = $state("anos_iniciais");
  let dados = $state(null);
  let loading = $state(false);
  let error = $state(null);
  let coluna = $state("folha_por_aluno");
  let sentido = $state("desc");
  let busca = $state("");          // #651: filtra a tabela pelo nome
  let destaque = $state(null);     // #651: a rede destacada (código IBGE), no endereço
  let soMarcadas = $state(false);  // #654: só as que gastam mais e entregam menos
  let anoRepasse = $state(null);   // #723: o ano do repasse federal (padrão: o da folha)
  let anoMinimos = $state(null);   // #770: o exercício dos mínimos (padrão: o último fechado com cobertura)
  // #1013: a tabela abre com as primeiras redes; a busca, o filtro e o
  // destaque mostram o que pedem, e "mostrar todas" o resto
  const LIMITE = 20;
  let todas = $state(false);

  const linhas = $derived(ordenar(dados?.redes ?? [], coluna, sentido, etapa)
    .filter((r) => !busca.trim() || normalizar(r.municipio).includes(normalizar(busca.trim())))
    .filter((r) => !soMarcadas || !temMarcadas || marcada(r, etapa) || excluidaPelaEstimativa(r, etapa)));   // #668: com as excluídas
  // #654 (QG-07 da P5): gasta mais e entrega menos que as semelhantes, na etapa
  // (sem nenhuma marcada na etapa, o filtro "só essas" não esvazia a tabela)
  const temMarcadas = $derived((dados?.redes ?? []).some((r) => marcada(r, etapa) || excluidaPelaEstimativa(r, etapa)));
  // #668 (QG-14 da P5): as que a declarada marcaria e a estimativa das outras tirou
  const excluidas = $derived(excluidasPelaEstimativa(dados?.redes ?? [], etapa));
  const soInse = $derived(soComInseParecido(dados?.redes ?? [], etapa));   // #679
  const cortes = $derived(linhasCortes(dados?.criterio_gasta, etapa));   // #671
  const alc = $derived(alcance(dados?.redes ?? [], dados?.criterio_gasta, etapa));   // #672
  const marcadas = $derived(ordenar((dados?.redes ?? []).filter((r) => marcada(r, etapa)), "vs_mediana_porte", "desc"));
  const rotEtapa = $derived(ETAPAS.find((e) => e.id === etapa)?.label.toLowerCase() ?? etapa);

  // #654: a tabela como está na tela, com as fontes do rodapé
  async function exportar() {
    let fontes = null;
    try { fontes = fontesDaTela(await getFontes(), "financeiro"); } catch { fontes = null; }
    const t = comFontes(tabelaComparacao(dados, linhas, etapa), fontes);
    baixarCsv(nomeCsvComparacao(dados, porte || null), csv(t.cabecalho, t.linhas));
  }
  const visiveis = $derived(
    todas || busca.trim() || soMarcadas || (destaque && !linhas.slice(0, LIMITE).some((r) => r.codigo_ibge === destaque))
      ? linhas
      : linhas.slice(0, LIMITE),
  );
  const SECOES = [
    { id: "grafico", rotulo: "Gráfico" },
    { id: "gastam", rotulo: "Gastam mais" },
    { id: "redes", rotulo: "Todas as redes" },
    { id: "matriculas-uf", rotulo: "Matrículas" },
    { id: "repasse", rotulo: "Repasse federal" },
    { id: "minimos", rotulo: "Mínimos e Fundeb" },
    { id: "pdde", rotulo: "PDDE parado" },
  ];
  const realce = $derived((dados?.redes ?? []).find((r) => r.codigo_ibge === destaque) ?? null);
  const frase = $derived(resumo(dados));
  const cob = $derived(dados?.cobertura ?? null);

  const COLUNAS = [
    { id: "municipio", label: "Município", num: false },
    { id: "matriculas", label: "Matrículas", num: true },
    { id: "variacao_matriculas", label: "Variação das matrículas", num: true },   // #790
    { id: "folha_por_aluno", label: "Folha por aluno", num: true },
    { id: "vs_mediana_porte", label: "vs. mediana do porte", num: true },   // #651
    { id: "ideb_vs_porte", label: "IDEB vs. mediana do porte", num: true },   // #654 (na etapa escolhida)
    { id: "fundeb_parte_70", label: "Fundeb na folha (70%)", num: true },
    { id: "abaixo_piso", label: "Abaixo do piso (% do magistério)", num: true },   // #655
    { id: "anos_iniciais", label: "IDEB anos iniciais", num: true },
    { id: "anos_finais", label: "IDEB anos finais", num: true },
    { id: "variacao_ideb", label: "IDEB desde a edição anterior", num: true },   // #916 (na etapa escolhida)
    { id: "inse", label: "INSE (escolas com INSE)", num: true },   // #677
  ];

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = id === "municipio" ? "asc" : "desc"; }
  }

  function atualizaEndereco() {
    // #1126: o #seção do link fica no endereço (a seção recolhida abre por ele)
    window.history.replaceState(window.history.state, "", endereco({ uf, ano, porte, etapa, destaque }) + window.location.hash);
  }

  async function carregar() {
    if (!uf) { dados = null; atualizaEndereco(); return; }
    loading = true;
    error = null;
    try {
      dados = await getCompararRedes({ uf, ano, porte: porte || null, ...(anoRepasse ? { anoRepasse } : {}), ...(anoMinimos ? { anoMinimos } : {}) });
      ano = dados.ano;
      atualizaEndereco();
      // #651: a rede destacada à vista
      if (destaque) {
        loading = false;   // a tabela precisa existir para rolar até a linha
        await tick();
        document.querySelector(`[data-ibge="${destaque}"]`)?.scrollIntoView?.({ block: "center" });
      }
    } catch (err) {
      dados = null;
      error = err instanceof ApiError ? err.message : "Erro ao carregar as redes.";
    } finally {
      loading = false;
    }
  }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    const u = (p.get("uf") ?? "").toUpperCase();
    uf = UFS.includes(u) ? u : "";
    const a = p.get("ano");
    ano = a && /^\d{4}$/.test(a) ? Number(a) : null;
    const pt = p.get("porte");
    porte = PORTES.some((x) => x.id === pt) ? pt : "";
    const e = p.get("etapa");
    etapa = ETAPAS.some((x) => x.id === e) ? e : "anos_iniciais";
    const d = p.get("destaque");
    destaque = d && /^\d{7}$/.test(d) ? d : null;
    carregar();
  });
</script>

<div class="mx-auto max-w-6xl space-y-4">
  <header class="space-y-1" data-tour="comparar-cabecalho">
    <h1 class="text-pagina font-semibold text-tinta">Comparar as redes municipais</h1>
    <p class="max-w-prose text-gray-700">
      Quanto cada rede municipal da UF gasta com a folha por aluno, quanto do Fundeb vai para a folha e qual o IDEB da rede,
      lado a lado. A folha é a declarada pelo município ao SIOPE; só entram as redes com folha carregada no ano.
    </p>
    <a href={uf ? `/uf/mapa?uf=${uf}` : "/uf/mapa"} class="text-sm text-acao underline underline-offset-2 hover:no-underline" data-testid="link-mapa-uf">Ver no mapa da UF</a>
  </header>

  <div class="flex flex-wrap items-end gap-3" data-testid="filtros" data-tour="comparar-filtros">
    <label class="text-sm text-gray-600 flex flex-col gap-1">UF
      <select bind:value={uf} onchange={() => { ano = null; anoRepasse = null; anoMinimos = null; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-uf">
        <option value="">Escolha a UF</option>
        {#each UFS as u (u)}<option value={u}>{u}</option>{/each}
      </select>
    </label>
    {#if (dados?.anos ?? []).length}
      <label class="text-sm text-gray-600 flex flex-col gap-1">Ano da folha
        <select value={ano} onchange={(e) => { ano = Number(e.currentTarget.value); carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-ano">
          {#each dados.anos as a (a)}<option value={a}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <label class="text-sm text-gray-600 flex flex-col gap-1">Porte do município
      <select bind:value={porte} onchange={carregar} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-porte">
        <option value="">Todos os portes</option>
        {#each PORTES as p (p.id)}<option value={p.id}>{p.label}</option>{/each}
      </select>
    </label>
    <label class="text-sm text-gray-600 flex flex-col gap-1">Etapa do IDEB no gráfico
      <select bind:value={etapa} onchange={atualizaEndereco} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-etapa">
        {#each ETAPAS as e (e.id)}<option value={e.id}>{e.label}</option>{/each}
      </select>
    </label>
  </div>

  {#if !uf}
    <p class="text-sm text-gray-600" data-testid="escolha-uf">Escolha a UF para comparar as redes municipais dela.</p>
  {:else if loading}
    <div class="text-center py-12">
      <p class="text-gray-500">Carregando as redes…</p>
      <!-- #651: a UF inteira pode demorar -->
      <p class="text-xs text-gray-400 mt-1" data-testid="carregando-uf">A primeira consulta de uma UF inteira pode levar alguns segundos.</p>
    </div>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4" role="alert">{error}</div>
  {:else if dados}
    {#if cob}
      <p class="text-sm text-gray-800" data-testid="cobertura">
        {cob.com_folha} de {cob.redes_municipais} redes municipais{porte ? ` (${rotuloPorte(porte)})` : ""} de {dados.uf} têm a folha {dados.ano ? `de ${dados.ano}` : "de algum ano"} na base
        ({int(cob.matriculas_com_folha)} de {int(cob.matriculas)} matrículas municipais).
        {#if cob.com_folha < cob.redes_municipais}As demais não estão na base: não foram carregadas ou não têm a planilha no SIOPE.{/if}
      </p>
    {/if}
    {#if frase}<p class="text-sm text-gray-800" data-testid="resumo">{frase}</p>{/if}

    <IndiceSecoes secoes={SECOES} tour="comparar-indice" />

    <div class="[&>section:first-child]:border-t-0">
    {#if (dados.redes ?? []).length}
      <Secao id="grafico" titulo="A folha por aluno e o IDEB das redes">
        <RedesDispersao redes={dados.redes} {etapa} ano={dados.ano} edicao={dados.ideb_edicao?.[etapa] ?? null} {destaque} />
      </Secao>

      <!-- #654 (QG-07 da P5): gasta mais e entrega menos que as semelhantes -->
      <Secao id="gastam" titulo={`Gastam mais e entregam menos que as semelhantes (${rotEtapa})`}>
      <div data-testid="quadro-gasta">
        <!-- #681 (QG-20 da P5): o resultado e o núcleo antes do método -->
        {#if textoResumoQuadro(marcadas, etapa, alc, rotEtapa)}
          <p class="text-sm text-gray-800 mb-2" data-testid="resumo-quadro">{textoResumoQuadro(marcadas, etapa, alc, rotEtapa)}</p>
        {/if}
        <!-- #677 (QG-18 da P5): o nível socioeconômico das redes marcadas -->
        {#if fraseInseMarcadas(marcadas, dados.criterio_inse)}
          <p class="text-xs text-gray-700 mb-2" data-testid="inse-marcadas">{fraseInseMarcadas(marcadas, dados.criterio_inse)}</p>
        {/if}
        <!-- #683 (QG-21 da P5): as marcadas com o IDEB de uma escola só -->
        {#if fraseIdebUmaEscola(marcadas, etapa, rotEtapa)}
          <p class="text-xs text-gray-700 mb-2" data-testid="ideb-uma-escola">{fraseIdebUmaEscola(marcadas, etapa, rotEtapa)}</p>
        {/if}
        {#if marcadas.length || excluidas.length || soInse.length}
          {#if marcadas.length}
          <!-- #1013: uma linha por rede marcada, que abre para o detalhe
               (antes, um parágrafo de 5 a 8 linhas por rede e a tabela das
               leituras à parte) -->
          <div class="mt-3 text-sm text-gray-800" data-testid="lista-gasta">
            <div class="hidden sm:grid grid-cols-[minmax(0,2fr)_repeat(5,minmax(0,1fr))] gap-3 border-b border-regua pb-1 pl-6 text-xs text-gray-600" aria-hidden="true">
              <span>Rede</span><span class="text-right">Folha por aluno</span><span class="text-right">vs. porte</span>
              <span class="text-right">IDEB</span><span class="text-right">vs. porte</span><span class="text-right">Resiste a</span>
            </div>
            {#each ordenarPorLeituras(marcadas, etapa) as m (m.codigo_ibge)}
              <details class="group border-b border-regua" data-testid="leituras-linha">
                <summary class="cursor-pointer list-none py-2 pl-6 relative hover:bg-white">
                  <span aria-hidden="true" class="absolute left-1 top-2.5 text-xs text-gray-500 transition-transform group-open:rotate-90 motion-reduce:transition-none">▸</span>
                  <span class="sm:grid sm:grid-cols-[minmax(0,2fr)_repeat(5,minmax(0,1fr))] sm:gap-3">
                    <span class="font-medium">{m.municipio} <span class="font-normal text-gray-600">({rotuloPorte(m.porte)})</span></span>
                    <span class="block text-gray-700 sm:hidden">
                      folha por aluno {brl(m.folha_por_aluno)} ({vsMediana(m.vs_mediana_porte)}), IDEB {dec(idebDa(m, etapa))} ({vsIdeb(m.ideb_vs_mediana_porte?.[etapa])}); resiste a {textoContagem(contagemLeituras(m, etapa))}
                    </span>
                    <span class="hidden sm:block text-right tabular-nums">{brl(m.folha_por_aluno)}</span>
                    <span class="hidden sm:block text-right tabular-nums">{vsMediana(m.vs_mediana_porte)}</span>
                    <span class="hidden sm:block text-right tabular-nums">{dec(idebDa(m, etapa))}</span>
                    <span class="hidden sm:block text-right tabular-nums">{vsIdeb(m.ideb_vs_mediana_porte?.[etapa])}</span>
                    <span class="hidden sm:block text-right font-semibold">{textoContagem(contagemLeituras(m, etapa))}</span>
                  </span>
                </summary>
                <div class="space-y-1 pb-3 pl-6 text-xs text-gray-700">
                  <p data-testid="ideb-escolas">{textoIdebEscolas(m, etapa)}</p>
                  <!-- #684 (QG-22 da P5): a entrega menor se repete? -->
                  {#if textoPersistencia(m, etapa)}<p data-testid="persistencia">{textoPersistencia(m, etapa)}</p>{/if}
                  <p data-testid="inse-quadro">{textoInseQuadro(m, dados.criterio_inse)}</p>
                  <!-- #663 (QG-11 da P5): a seleção depende da estimada? -->
                  <p data-testid="dependencia">{textoDependencia(m, etapa)}; {textoInseParecido(m, etapa)}</p>
                  <!-- #687 (QG-23 da P5): as leituras de sensibilidade -->
                  <p>Leituras: {leiturasRede(m, etapa).map((l) => `${l.rotulo}, ${l.valor === null ? "sem leitura" : l.valor ? "sim" : "não"}`).join("; ")}.</p>
                  <p class="flex flex-wrap gap-x-4 pt-1">
                    <a class="text-acao underline underline-offset-2" href={`/municipio/financeiro?codigo_ibge=${m.codigo_ibge}&ano=${dados.ano}`}>A folha e o Fundeb de {m.municipio}</a>
                    <!-- #692 (épico #689): o contexto do IDEB da rede -->
                    <a class="text-acao underline underline-offset-2" href={`/municipio/contexto-ideb?codigo_ibge=${m.codigo_ibge}${etapa === "anos_finais" ? "&etapa=anos_finais" : ""}`} data-testid="link-contexto-ideb">O que pesa no IDEB desta rede</a>
                  </p>
                </div>
              </details>
            {/each}
          </div>
          {:else}
            <p class="text-sm text-gray-700" data-testid="nenhuma-gasta">Nenhuma rede{porte ? " deste porte" : ""} cumpre o critério nos {rotEtapa} com a folha estimada.</p>
          {/if}
          {#if excluidas.length}
            <!-- #668 (QG-14 da P5): quem a estimativa das outras tirou do quadro -->
            <div class="mt-3 border-t border-gray-100 pt-2" data-testid="excluidas">
              <h3 class="text-sm font-semibold text-gray-800">Sairiam só pela estimativa das outras</h3>
              <p class="text-xs text-gray-600 mb-1">Com a folha declarada, estas redes também seriam marcadas. Com a estimada, ficam fora: a estimativa das outras redes do porte sobe o corte (o 3º quartil).</p>
              <ul class="text-sm text-gray-800 space-y-1" data-testid="lista-excluidas">
                {#each excluidas as x (x.codigo_ibge)}
                  <li>
                    <a class="text-brand-700 underline" href={`/municipio/financeiro?codigo_ibge=${x.codigo_ibge}&ano=${dados.ano}`}>{x.municipio}</a>
                    <span class="text-gray-500">({rotuloPorte(x.porte)})</span>:
                    IDEB {dec(idebDa(x, etapa))} ({vsIdeb(x.ideb_vs_mediana_porte?.[etapa])} da mediana do porte)
                    <span class="block text-xs text-gray-600">{textoIdebEscolas(x, etapa)}</span>
                    {#if textoPersistencia(x, etapa)}<span class="block text-xs text-gray-600">{textoPersistencia(x, etapa)}</span>{/if}
                    <span class="block text-xs text-gray-600">{textoInseQuadro(x, dados.criterio_inse)}</span>
                    <span class="block text-xs text-gray-600" data-testid="excluida-texto">{textoExcluida(x, dados.criterio_gasta)}</span>
                  </li>
                {/each}
              </ul>
            </div>
          {/if}
          <!-- #679 (QG-19 da P5): as que só entrariam entre as de INSE parecido -->
          {#if soInse.length}
            <div class="mt-3 border-t border-gray-100 pt-2" data-testid="so-inse">
              <h3 class="text-sm font-semibold text-gray-800">Entrariam só na comparação com INSE parecido</h3>
              <ul class="text-sm text-gray-800 space-y-1" data-testid="lista-so-inse">
                {#each soInse as x (x.codigo_ibge)}
                  <li>
                    <a class="text-brand-700 underline" href={`/municipio/financeiro?codigo_ibge=${x.codigo_ibge}&ano=${dados.ano}`}>{x.municipio}</a>
                    <span class="text-gray-500">({rotuloPorte(x.porte)})</span>:
                    folha por aluno {brl(x.folha_por_aluno)}, IDEB {dec(idebDa(x, etapa))}
                    <span class="block text-xs text-gray-600">{textoIdebEscolas(x, etapa)}</span>
                    {#if textoPersistencia(x, etapa)}<span class="block text-xs text-gray-600">{textoPersistencia(x, etapa)}</span>{/if}
                    <span class="block text-xs text-gray-600">{textoInseQuadro(x, dados.criterio_inse)}</span>
                  </li>
                {/each}
              </ul>
            </div>
          {/if}
          <label class="inline-flex items-center gap-2 mt-3 text-sm text-gray-700">
            <input type="checkbox" bind:checked={soMarcadas} data-testid="so-marcadas" /> Mostrar só essas redes na tabela
          </label>
        {:else}
          <p class="text-sm text-gray-700" data-testid="nenhuma-gasta">Nenhuma rede{porte ? " deste porte" : ""} cumpre o critério nos {rotEtapa}.</p>
        {/if}
        <details class="mt-4 border-t border-gray-100 pt-2" data-testid="como-selecao">
          <summary class="text-sm font-semibold text-gray-800 cursor-pointer">Como a seleção foi feita</summary>
          <div class="mt-2">
          <p class="text-xs text-gray-600 mb-2" data-testid="criterio-gasta">{textoCriterioGasta(etapa, dados.criterio_gasta?.min_redes ?? 5)}</p>
          <!-- #671 (QG-15 da P5): os cortes de cada porte, para refazer a seleção -->
          {#if cortes.length}
            <details class="mb-3" data-testid="cortes-porte">
              <summary class="text-xs font-semibold text-gray-700 cursor-pointer">Os cortes de cada porte ({rotEtapa})</summary>
              <div class="overflow-x-auto">
                <table class="text-xs text-gray-700 mt-1">
                  <thead>
                    <tr class="text-left text-gray-500">
                      <th class="pr-3 font-medium">Porte</th>
                      <th class="pr-3 font-medium text-right">Redes (folha · IDEB)</th>
                      <th class="pr-3 font-medium text-right">Folha por aluno, 3º quartil (estimada · declarada)</th>
                      <th class="font-medium text-right">IDEB, 1º quartil</th>
                    </tr>
                  </thead>
                  <tbody>
                    {#each cortes as c (c.porte)}
                      <tr data-testid="corte-porte">
                        <td class="pr-3">{rotuloPorte(c.porte)}</td>
                        <td class="pr-3 text-right">{int(c.n_folha)} · {int(c.n_ideb)}</td>
                        {#if c.avaliado}
                          <td class="pr-3 text-right whitespace-nowrap">{brlCorte(c.folha_p75)} · {brlCorte(c.folha_p75_declarada)}</td>
                          <td class="text-right">{idebCorte(c.ideb_p25)}</td>
                        {:else}
                          <td class="text-gray-500" colspan="2">não avaliado (menos de {dados.criterio_gasta?.min_redes ?? 5} redes)</td>
                        {/if}
                      </tr>
                    {/each}
                  </tbody>
                </table>
              </div>
              <p class="text-xs text-gray-500 mt-1" data-testid="regra-cortes">{textoRegraCortes(dados.criterio_gasta?.min_redes ?? 5)}</p>
            </details>
          {/if}
          <!-- #672 (QG-16 da P5): o alcance, o que ficou sem avaliação -->
          {#if alc.total && dados.criterio_gasta?.portes}
            <div class="mb-3 text-xs text-gray-700" data-testid="alcance">
              <p data-testid="alcance-frase">{textoAlcance(alc, rotEtapa)}</p>
              {#if alc.fora.length}
                <ul class="list-disc ml-5 mt-1 space-y-0.5" data-testid="alcance-fora">
                  {#each alc.fora as f (f.motivo)}
                    <li data-testid={`fora-${f.motivo}`}>{textoMotivoFora(f, dados.criterio_gasta?.min_redes ?? 5, rotEtapa)}</li>
                  {/each}
                </ul>
              {/if}
            </div>
          {/if}
            {#if textoRegraInseParecido(dados.criterio_inse_parecido)}
              <p class="text-xs text-gray-500 mt-2" data-testid="regra-inse-parecido">{textoRegraInseParecido(dados.criterio_inse_parecido)}</p>
            {/if}
            <!-- #687 (QG-23 da P5): a contagem das leituras -->
            <p class="text-xs text-gray-500 mt-2" data-testid="regra-leituras">As leituras de cada rede marcada: "sim" quando a rede seria marcada também com a folha declarada e também entre as de INSE parecido, quando a entrega menor é persistente nas edições anteriores do IDEB e quando o IDEB vem de mais de uma escola. "Resiste a N de M" conta só as leituras com resultado ("sem leitura" fica fora de M); a tabela segue a parte N/M. Nenhuma leitura muda a seleção.</p>
            <!-- #684 (QG-22 da P5): a regra da leitura de persistência -->
            {#if textoRegraPersistencia(dados.criterio_persistencia, etapa)}
              <p class="text-xs text-gray-500 mt-2" data-testid="regra-persistencia">{textoRegraPersistencia(dados.criterio_persistencia, etapa)}</p>
            {/if}
          </div>
        </details>
      </div>
      </Secao>

      <Secao id="redes" titulo="As redes, uma por linha">
        {#snippet acoes()}
          <!-- #654: a tabela como está na tela -->
          <button type="button" onclick={exportar} data-testid="baixar-csv"
            class="px-3 py-1.5 text-sm rounded-md bg-acao text-white hover:opacity-90">Baixar CSV</button>
        {/snippet}
        <div class="flex flex-wrap items-end justify-between gap-3 mb-2">
          <!-- #651: buscar um município -->
          <label class="text-xs text-gray-600 flex flex-col gap-1">Buscar município
            <input type="search" bind:value={busca} placeholder="ex.: Poconé" data-testid="busca-rede"
              class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white w-56" />
          </label>
        </div>
        {#if realce}
          <p class="text-sm text-gray-800 mb-2" data-testid="texto-destaque">
            <strong>{realce.municipio}</strong>: {brl(realce.folha_por_aluno)} por aluno{#if realce.vs_mediana_porte != null},
              {vsMediana(realce.vs_mediana_porte)} da mediana das {realce.redes_porte} redes do porte ({brl(realce.mediana_porte)}){/if}.
            <button type="button" class="text-blue-700 underline ml-1" onclick={() => { destaque = null; atualizaEndereco(); }}>tirar o destaque</button>
          </p>
        {/if}
        {#if fraseVariacaoIdeb(linhas, etapa, rotEtapa)}
          <p class="text-sm text-gray-700 mb-2" data-testid="frase-variacao-ideb">{fraseVariacaoIdeb(linhas, etapa, rotEtapa)}</p>
        {/if}
        <div class="overflow-x-auto">
        <table class="w-full text-sm [&_td]:px-1.5 [&_th]:px-1.5" data-testid="tabela-redes">
          <thead>
            <tr class="text-left text-gray-500 text-xs">
              {#each COLUNAS as c (c.id)}
                <th class={c.num ? "text-right" : ""} aria-sort={coluna === c.id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
                  <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(c.id)}>
                    {c.label}{coluna === c.id ? (sentido === "asc" ? " ▲" : " ▼") : ""}
                  </button>
                </th>
              {/each}
              <th class="pl-4">Avisos</th>
            </tr>
          </thead>
          <tbody>
            {#each visiveis as r (r.codigo_ibge)}
              {@const av = avisos(r, etapa)}
              <tr class={`border-t border-gray-100 align-top ${r.codigo_ibge === destaque ? "bg-amber-50 font-medium" : ""}`} data-testid="linha-rede" data-ibge={r.codigo_ibge}>
                <td class="py-1.5 min-w-40 pr-2">
                  <a class="text-brand-700 underline" href={`/municipio/financeiro?codigo_ibge=${r.codigo_ibge}&ano=${dados.ano}`}>{r.municipio}</a>
                  {#if r.amazonia_legal}<span class="ml-1" title="Na Amazônia Legal (lista do IBGE)" aria-label="Amazônia Legal">🌳</span>{/if}
                  <span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>
                </td>
                <td class="text-right">{int(r.matriculas)}</td>
                <td class="text-right whitespace-nowrap" data-testid="var-matriculas">{r.variacao_matriculas ? variacaoCurta(r.variacao_matriculas) : "—"}</td>
                <td class="text-right font-medium whitespace-nowrap">{brl(r.folha_por_aluno)}{#if temEstimada(r)}<span class="block text-xs font-normal text-gray-500" data-testid="folha-declarada">declarada {brl(r.folha_por_aluno_declarada)}{#if r.peso_estimativa != null}{` (+${dec(r.peso_estimativa)}%)`}{/if}</span>{/if}</td>
                <td class="text-right" title={r.mediana_porte ? `Mediana de ${brl(r.mediana_porte)} entre ${r.redes_porte} redes do porte` : ""}>{vsMediana(r.vs_mediana_porte)}</td>
                <td class="text-right" title={`IDEB dos ${rotEtapa} contra a mediana das redes do porte`}>{vsIdeb(r.ideb_vs_mediana_porte?.[etapa])}{#if marcada(r, etapa)}<span class="ml-1 text-[#b84c1f]" title="Gasta mais e entrega menos que as semelhantes">●</span>{/if}</td>
                <td class="text-right">{pct(r.fundeb_parte_70)}{#if r.fundeb_parte_70_declarada != null && r.fundeb_parte_70_declarada !== r.fundeb_parte_70}<span class="block text-xs text-gray-500">declarada {pct(r.fundeb_parte_70_declarada)}</span>{/if}</td>
                <td class="text-right whitespace-nowrap">{textoPiso(r)}</td>
                <td class="text-right whitespace-nowrap" data-testid="ideb-ai">{textoIdebCelula(r, "anos_iniciais")}</td>
                <td class="text-right whitespace-nowrap" data-testid="ideb-af">{textoIdebCelula(r, "anos_finais")}</td>
                <td class="text-right whitespace-nowrap" data-testid="ideb-variacao" title={motivoSemVariacao(r, etapa) || `IDEB dos ${rotEtapa}: ${dec(r.ideb?.[etapa]?.anterior?.ideb)} em ${r.ideb?.[etapa]?.anterior?.ano}. ${tituloPartesVariacao(r, etapa)}`.trim()}>{textoVariacaoIdeb(r, etapa)}{#if textoPartesVariacao(r, etapa)}<span class="block text-xs font-normal text-gray-500" data-testid="ideb-variacao-partes">{textoPartesVariacao(r, etapa)}</span>{/if}</td>
                <td class="text-right whitespace-nowrap" data-testid="inse-rede">{textoInse(r)}{#if r.inse?.baixo}<span class="ml-1 text-gray-500" title="No 1º quartil do INSE das redes da UF">▾</span>{/if}</td>
                <td class="pl-4 text-xs text-amber-900 min-w-72">{av.join("; ")}</td>
              </tr>
            {/each}
            {#if !linhas.length}
              <tr><td colspan="12" class="py-3 text-sm text-gray-600" data-testid="tabela-vazia">Nenhuma rede com esta busca.</td></tr>
            {/if}
          </tbody>
        </table>
        </div>
        {#if visiveis.length < linhas.length}
          <button type="button" class="mt-2 text-sm text-acao underline underline-offset-2 hover:no-underline" data-testid="mostrar-todas"
            onclick={() => (todas = true)}>Mostrar as {linhas.length} redes</button>
          <span class="ml-2 text-sm text-gray-600">({visiveis.length} na tela, na ordem escolhida)</span>
        {/if}
        <details class="mt-3 text-sm" data-testid="como-ler-tabela">
          <summary class="cursor-pointer text-acao">Como ler a tabela</summary>
        <div class="text-xs text-gray-600 mt-2 space-y-1" data-testid="notas-tabela">
          <p data-testid="nota-fragil"><strong>Estimativa frágil</strong>: a rede cuja folha estimada fica mais de {dados.criterio_gasta?.fragil_min_peso ?? 10}% acima da declarada.
            O peso, e não o número de meses estimados, decide: um mês pela metade que já está perto do mês típico quase não muda a folha.
            No quadro, cada rede diz se seria marcada também com a folha declarada ou só com a estimada.</p>
          <p data-testid="nota-estimada"><strong>Estimada e declarada</strong>: quando um mês veio pela metade ou falta na folha do SIOPE, a folha por aluno e a parte do Fundeb
            são estimadas com esse mês no valor de um mês típico da rede (a mediana dos meses completos, sem dezembro), como no painel da rede; a declarada fica embaixo.
            As medianas, os quartis, o gráfico e o quadro usam a estimada. Dezembro pela metade sobe só ao mês típico, sem o 13º: a estimativa é conservadora.
            Se a parte estimada do Fundeb passaria de 100% e a declarada não, vale a declarada (os meses estimados podem ter sido pagos por outra fonte).</p>
          <p><strong>Folha por aluno</strong>: a folha inteira declarada ao SIOPE no ano (escolas, Secretaria e apoio) dividida pelas
            matrículas da rede municipal no Censo {dados.ano_censo ?? ""}. É a conta do município, não o custo de uma vaga: rede com mais creche custa mais por aluno. O painel de folha e Fundeb de cada rede (o link no nome) mostra este mesmo número e, mais abaixo, a conta escola a escola (a mediana das escolas, só nos meses completos).</p>
          <p data-testid="nota-ideb-vs"><strong>IDEB vs. mediana do porte</strong>: o IDEB da rede na etapa escolhida menos a mediana das redes do mesmo porte de {dados.uf}
            (sem as de declaração parcial provável). ● marca a rede que gasta mais e entrega menos que as semelhantes. O CSV leva a tabela como está na tela (filtros, busca e ordem).</p>
          <p data-testid="nota-vs-mediana"><strong>vs. mediana do porte</strong>: a folha por aluno da rede acima (+) ou abaixo (−) da mediana das redes
            do mesmo porte de {dados.uf} com folha no ano, sem as de declaração parcial provável. A mediana é da UF inteira, com ou sem o filtro de porte.</p>
          <p><strong>Fundeb na folha</strong>: a parte da receita do Fundeb do ano (DCA, com a complementação da União) paga na remuneração pela parcela de 70%,
            como o município declara ao SIOPE. Não é a verificação legal do mínimo.</p>
          {#if dados.criterio_parcial?.limite}
            <!-- #650 (QG-05 da P5) -->
            <p data-testid="nota-parcial"><strong>Declaração parcial provável</strong>: a rede com mais de
              {dados.criterio_parcial.base === "uf"
                ? `${dec(dados.criterio_parcial.limite)} alunos por profissional do magistério pago no ano (2,5 vezes a mediana das ${dados.criterio_parcial.n} redes de ${dados.uf} com folha, ${dec(dados.criterio_parcial.mediana)})`
                : "30 alunos por profissional do magistério pago no ano (o corte usado quando a UF tem menos de 10 redes com folha)"}.
              A folha declarada tem poucos profissionais para o tamanho da rede: os números dela devem estar abaixo dos reais, e ela fica fora da frase da faixa.</p>
          {/if}
          <p data-testid="nota-piso"><strong>Abaixo do piso</strong>: a parte dos profissionais do magistério que receberam 3 meses ou mais no ano com o salário base
            para 40 horas abaixo do piso no mês típico (ex.: "87% · 20 de 23"). A coluna ordena pela parte, não pelo número: a rede pequena com quase todos abaixo
            vem antes da grande com poucos. Não é a verificação legal do piso.</p>
          <p data-testid="nota-ideb-oficial"><strong>IDEB</strong>: o IDEB oficial da rede municipal, o que o INEP divulga por município
            (calculado com os alunos da rede), na edição mais recente da etapa
            {#if dados.ideb_edicao?.anos_iniciais}({dados.ideb_edicao.anos_iniciais}){/if}. Onde o INEP não divulga a rede, a média das escolas
            municipais com nota, marcada com "*". Na tabela, ao lado do IDEB, o número de escolas com nota ("5,1 · 1 esc."): com poucas escolas,
            o IDEB da rede varia muito de uma edição para outra.</p>
          <p data-testid="nota-ideb-variacao"><strong>IDEB desde a edição anterior</strong>: a diferença, em pontos, entre o IDEB da rede na edição
            mais recente e na anterior, na etapa escolhida. Só quando as duas edições têm a mesma conta (o oficial do INEP nas duas, ou a média
            das escolas nas duas); senão, "—". Com poucas escolas, a variação é instável. Com a nota padronizada (N) e o rendimento (P) do INEP
            nas duas edições, a linha abaixo diz de onde veio a variação: o IDEB é N × P, e a conta separa exatamente a parte da nota do SAEB e a do
            rendimento (a aprovação). "A nota caiu" marca a rede que subiu ou ficou com a nota do SAEB menor.</p>
        </div>
        </details>
      </Secao>
    {:else}
      <p class="text-sm text-gray-600" data-testid="sem-redes">Nenhuma rede municipal{porte ? " desse porte" : ""} de {dados.uf} tem folha de {dados.ano ?? "algum ano"} na base.</p>
    {/if}

    <!-- #1013: o resto da comparação, recolhido com o resumo numa linha -->
    {#if dados.matriculas}
      <Secao id="matriculas-uf" titulo="As matrículas das redes" resumo={`As matrículas das redes de ${dados.uf} nos últimos anos, por etapa, e as crianças da idade.`} recolhivel aberta={false}>
        <MatriculasRedes matriculas={dados.matriculas} uf={dados.uf} />
      </Secao>
    {/if}
    {#if dados.repasse}
      <Secao id="repasse" titulo="O repasse federal por aluno" resumo={`Quanto cada rede de ${dados.uf} recebe da União por aluno, com a marca da Amazônia Legal.`} recolhivel aberta={false}>
        <RepasseFederalRedes repasse={dados.repasse} uf={dados.uf} onAno={(a) => { anoRepasse = a; carregar(); }} />
      </Secao>
    {/if}
    {#if dados.minimos}
      <Secao id="minimos" titulo="Os mínimos da educação e o Fundeb" resumo="Os 25% da receita na educação e os 70% do Fundeb na remuneração, rede a rede." recolhivel aberta={false}>
        <div class="space-y-6">
          <MinimosRedes minimos={dados.minimos} uf={dados.uf} onAno={(a) => { anoMinimos = a; carregar(); }} />
          <FundebRedes minimos={dados.minimos} uf={dados.uf} />
        </div>
      </Secao>
    {/if}
    <!-- #797 (DU-01): carrega à parte (ao abrir), pela UF e pelo porte da comparação -->
    <Secao id="pdde" titulo="O PDDE parado nas contas das escolas" resumo="Quanto do PDDE ficou sem gastar nas escolas de cada rede." recolhivel aberta={false}>
      {#key `${dados.uf}|${dados.porte ?? ""}`}
        <PddeRetidoRedes carregar={(exercicio) => getPddeRetido({ uf: dados.uf, porte: dados.porte || null, exercicio })} />
      {/key}
    </Secao>
    <!-- #1117 (BP-02): o indício de acúmulo na folha, só as contagens; carrega à parte -->
    <Secao id="acumulo" titulo="O indício de acúmulo na folha" resumo="Quantos profissionais de cada rede têm a carga somada acima de 60 h ou estão na folha de outro município." recolhivel aberta={false}>
      {#key `${dados.uf}|${dados.porte ?? ""}`}
        <AcumuloRedes carregar={(ano) => getAcumulo({ uf: dados.uf, porte: dados.porte || null, ano })} />
      {/key}
    </Secao>
    <!-- #1121 (EQ-01): os efetivos da folha, a referência do PNE; carrega à parte -->
    <Secao id="efetivos" titulo="Os efetivos na folha" resumo="Quanto do magistério e dos não docentes de cada rede é efetivo, ao lado da referência do PNE (90% e 50%)." recolhivel aberta={false}>
      {#key `${dados.uf}|${dados.porte ?? ""}`}
        <EfetivosRedes carregar={(ano) => getEfetivos({ uf: dados.uf, porte: dados.porte || null, ano })} />
      {/key}
    </Secao>
    </div>

    {#if (dados.sem_folha ?? []).length}
      <details class="text-sm" data-testid="sem-folha">
        <summary class="text-blue-700 cursor-pointer">As {dados.sem_folha.length} rede{dados.sem_folha.length > 1 ? "s" : ""} sem a folha na base</summary>
        <p class="text-xs text-gray-500 mt-1">Da maior para a menor matrícula. A folha é carregada do SIOPE município a município; um município novo pode ainda não ter a planilha lá.</p>
        <ul class="mt-1 columns-2 md:columns-3 text-xs text-gray-700">
          {#each dados.sem_folha as s (s.codigo_ibge)}<li>{s.municipio} ({int(s.matriculas)})</li>{/each}
        </ul>
      </details>
    {/if}
  {/if}
  <FonteDado tela="financeiro" class="pt-2" />
</div>
