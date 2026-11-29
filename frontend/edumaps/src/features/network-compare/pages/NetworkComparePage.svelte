<script>
  // src/features/network-compare/pages/NetworkComparePage.svelte
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { ufDoMunicipio } from "@/features/ranking-recorte/constants.js";
  import { onMount } from "svelte";
  import InputAutocomplete from "@/shared/ui/components/InputAutocomplete.svelte";
  import { ApiError } from "@/shared/api/client.js";
  import { router } from "@/app/router.svelte.js";
  import {
    fetchMunicipioSuggestions,
    getNetworkMarkers,
    getNetworkPerformance,
    getNetworkSummary,
    getNetworkConveniadas,
  } from "../api/networkCompareApi.js";
  import NetworkSummaryBanner from "../components/NetworkSummaryBanner.svelte";
  import NetworkKpis from "../components/NetworkKpis.svelte";
  import NetworkRadar from "../components/NetworkRadar.svelte";
  import NetworkStageBars from "../components/NetworkStageBars.svelte";
  import NetworkShareDonut from "../components/NetworkShareDonut.svelte";
  import NetworkIdedTimeline from "../components/NetworkIdedTimeline.svelte";
  import NetworkCompareTable from "../components/NetworkCompareTable.svelte";
  import NetworkAtendimentoInfantil from "../components/NetworkAtendimentoInfantil.svelte";
  import NetworkSchoolMap from "../components/NetworkSchoolMap.svelte";
  import ConveniadasLista from "../components/ConveniadasLista.svelte";   // #643
  import { formatInt, ehDistritoFederal } from "../utils/transformNetworkData.js";

  const CITY_KEY = "municipio";

  let codigoIbge = $state(null);
  let municipioName = $state("");
  let networks = $state([]);
  let performance = $state([]);
  let markers = $state([]);
  let loading = $state(false);
  let error = $state(null);

  // #518 (QW-01): parte da oferta de creche das prefeituras é feita por
  // convênio com escolas privadas; elas continuam na rede privada.
  // #643 (QG-03 da P5): a lista das conveniadas (a frase conta as da lista)
  let listaConveniadas = $state(null);
  const conveniadas = $derived(
    networks.find((n) => n.rede === "privada" && Number(n.escolas_conveniadas) > 0) ?? null,
  );

  async function loadMunicipality(code) {
    if (!code) return;
    loading = true;
    error = null;
    try {
      const [summary, perf, features] = await Promise.all([
        getNetworkSummary(code),
        getNetworkPerformance(code),
        getNetworkMarkers(code),
      ]);
      networks = summary;
      performance = perf;
      markers = features?.features ?? [];
      codigoIbge = code;
      municipioName = summary[0]?.no_municipio ?? "";
      listaConveniadas = null;
      Promise.resolve(getNetworkConveniadas(code)).then((l) => { if (codigoIbge === code) listaConveniadas = l ?? null; })
        .catch(() => { listaConveniadas = null; });
    } catch (err) {
      networks = [];
      performance = [];
      markers = [];
      error = err instanceof ApiError
        ? err.message
        : "Erro ao carregar dados do município.";
    } finally {
      loading = false;
    }
  }

  function handleSelectMunicipio(city) {
    if (!city?.codigo_ibge) return;
    loadMunicipality(city.codigo_ibge);
    // Mantém a URL compartilhável sem recarregar a página.
    if (window.location.search !== `?codigo_ibge=${city.codigo_ibge}`) {
      window.history.replaceState({}, "", `/municipio/compare?codigo_ibge=${city.codigo_ibge}`);
    }
  }

  onMount(() => {
    const params = new URLSearchParams(window.location.search);
    const code = params.get("codigo_ibge");
    if (code) {
      municipioName = "";
      loadMunicipality(code);
    } else {
      loading = false;
    }
  });

  function voltarParaBusca() {
    router.navigate("/escola/search");
  }
</script>

<div class="space-y-6">
  <header class="flex items-center justify-between flex-wrap gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Comparar redes por município</h1>
      <p class="text-sm text-gray-600 mt-1">
        Busque um município para comparar as redes de ensino que o atendem.
      </p>
    </div>
    <button
      onclick={voltarParaBusca}
      class="px-4 py-2 bg-gray-200 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-300 transition-colors"
    >
      ← Voltar para busca
    </button>
  </header>
  {#if codigoIbge && ufDoMunicipio(codigoIbge)}
    <!-- #648 (QG-04 da P5): a rede municipal ao lado das outras da UF -->
    <a href={`/municipio/comparar-redes?uf=${ufDoMunicipio(codigoIbge)}&destaque=${codigoIbge}`} data-testid="link-comparar-redes"
      class="inline-block text-sm text-blue-700 underline">
      Comparar a rede municipal com as outras de {ufDoMunicipio(codigoIbge)}: folha por aluno, Fundeb e IDEB →
    </a>
  {/if}

  <div class="bg-white border border-gray-200 rounded-card shadow-card p-5 max-w-xl" data-tour="comparar-municipio">
    <InputAutocomplete
      id={CITY_KEY}
      label="Município"
      placeholder="Ex: Sertãozinho"
      bind:value={municipioName}
      disabled={loading}
      fetchSuggestions={fetchMunicipioSuggestions}
      getOptionLabel={(city) => city.nome}
      getOptionKey={(city) => city.codigo_ibge}
      noResultsText="Nenhum município encontrado"
      onSelect={handleSelectMunicipio}
    >
      {#snippet option(city)}
        <span>{city.nome}</span>
        <span class="text-gray-400"> · {city.uf}</span>
      {/snippet}
    </InputAutocomplete>
  </div>

  {#if loading}
    <div class="text-center py-12">
      <p class="text-gray-500">Carregando dados do município…</p>
    </div>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4">
      {error}
    </div>
  {:else if networks.length > 0}
    <NetworkSummaryBanner {networks} />

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <NetworkRadar {networks} />
      <NetworkStageBars {networks} />
      <NetworkShareDonut {networks} field="total_escolas" title="Escolas por rede" />
      <NetworkShareDonut {networks} field="total_matriculas" title="Matrículas por rede" />
    </div>

    {#if conveniadas}
      <p class="bg-amber-50 border border-amber-200 text-amber-900 text-sm rounded-md p-4" data-testid="nota-conveniadas">
        Na rede privada, {formatInt(conveniadas.matriculas_creche_conveniada)} matrículas em creche e
        {formatInt(conveniadas.matriculas_pre_conveniada)} na pré-escola estão em
        {#if listaConveniadas?.escolas}
          <!-- #643: a mesma contagem da lista (só as com creche ou pré-escola) -->
          {formatInt(listaConveniadas.escolas.length)} {listaConveniadas.escolas.length === 1 ? "escola conveniada" : "escolas conveniadas"}
        {:else}
          {formatInt(conveniadas.escolas_conveniadas)} {Number(conveniadas.escolas_conveniadas) === 1 ? "escola conveniada" : "escolas conveniadas"}
        {/if}
        {#if ehDistritoFederal(codigoIbge)}
          <!-- #545: no DF o convênio é com o governo distrital -->
          com o governo do DF. Somadas às da rede distrital, dão o máximo da oferta pública:
        {:else}
          com a prefeitura. Somadas às da rede municipal, dão o máximo da oferta pública:
        {/if}
        o Censo marca a escola conveniada, não a vaga.
      </p>
      <ConveniadasLista lista={listaConveniadas} />
    {/if}

    <NetworkAtendimentoInfantil {networks} />

    <NetworkIdedTimeline {performance} />

    <NetworkCompareTable {networks} {codigoIbge} />

    <NetworkSchoolMap {markers} />
  {:else}
    <div class="bg-gray-50 border border-dashed border-gray-300 rounded-card p-10 text-center">
      <p class="text-gray-500 text-sm">
        Selecione um município acima para ver a comparação das redes.
      </p>
    </div>
  {/if}
  {#if codigoIbge}
    <p class="text-sm flex flex-wrap gap-x-4" data-testid="links-ranking">
      <a href="/ranking?aba=escolas&codigo_ibge={codigoIbge}" class="text-blue-700 hover:underline">Ranking das escolas deste município</a>
      {#if ufDoMunicipio(codigoIbge)}
        <a href="/ranking?aba=redes&uf={ufDoMunicipio(codigoIbge)}" class="text-blue-700 hover:underline">Ranking das redes municipais de {ufDoMunicipio(codigoIbge)}</a>
        <!-- #516 (QX-02): as matrículas por escola, para baixar; #518: com a parceria -->
        <a href="/base-analise?uf={ufDoMunicipio(codigoIbge)}&codigo_ibge={codigoIbge}&blocos=etapas%2Cmatriculas%2Cparceria"
          class="text-blue-700 hover:underline" data-testid="link-base">Baixar as escolas deste município (base de análise)</a>
      {/if}
    </p>
  {/if}
  <FonteDado tela="comparacao_redes" class="pt-2" />
</div>