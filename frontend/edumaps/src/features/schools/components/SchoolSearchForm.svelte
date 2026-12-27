<script>
  // src/features/schools/components/SchoolSearchForm.svelte
  import { router } from "@/app/router.svelte.js";
  import { eventBus } from "@/shared/events";
  import InputAutocomplete from "@/shared/ui/components/InputAutocomplete.svelte";
  import { SCHOOL_EVENTS } from "../constants/events.js";
  import { fetchSchoolSuggestions, fetchMunicipioSuggestions } from "../api/autocompleteApi.js";

  /**
   * @typedef {Object} Props
   * @property {boolean} [loading]
   * @property {(filters: { escola: string, municipio: string, codigo_ibge: number|null }) => void} [onSearch] -
   *   chamado direto pelo pai (SchoolSearchPageRx) pra orquestrar a busca de fato.
   * @property {() => void} [onClear]
   */

  /** @type {Props} */
  let { loading = false, onSearch, onClear } = $props();

  let nomeEscola = $state("");
  let municipio = $state("");
  // Município escolhido no autocomplete: o código IBGE filtra a busca só
  // nele (#431, "Vitória" não mistura Porto Vitória) e abre a comparação de
  // redes já pré-selecionada. Texto digitado à mão não preenche, e editar o
  // campo depois da escolha descarta o código.
  let selectedCity = $state(null);
  let selectedCityCode = $derived(
    selectedCity && municipio.trim() === selectedCity.nome ? selectedCity.codigo_ibge : null
  );

  // Espelha a validação do backend (qr/.{3,100}/) só como hint de UX —
  // o servidor continua sendo a fonte de verdade da validação real.
  let canSubmit = $derived(nomeEscola.trim().length >= 3 || municipio.trim().length >= 3);

  function handleSubmit(event) {
    event.preventDefault();
    if (!canSubmit) return;

    const filters = {
      escola: nomeEscola.trim(),
      municipio: municipio.trim(),
      codigo_ibge: selectedCityCode,
    };

    // eventBus: para quem, fora desta árvore de componentes, precisa
    // saber que "uma busca de escola aconteceu" sem se acoplar a este
    // formulário — ex.: o mapa recentralizando no município buscado.
    eventBus.emit(SCHOOL_EVENTS.SEARCH, filters, { source: "SchoolSearchForm" });

    // callback prop: para o pai direto orquestrar a busca (chamar a API,
    // atualizar paginação). É uma relação 1:1 pai/filho — prop é mais
    // simples e mais fácil de testar do que ir e voltar pelo bus pra isso.
    onSearch?.(filters);
  }

  function handleClear() {
    nomeEscola = "";
    municipio = "";
    selectedCity = null;

    eventBus.emit(SCHOOL_EVENTS.CLEAR, undefined, { source: "SchoolSearchForm" });
    onClear?.();
  }

  function handleSelectMunicipio(city) {
    selectedCity = city?.codigo_ibge ? { codigo_ibge: city.codigo_ibge, nome: city.nome } : null;
  }

  function handleCompareNetworks() {
    const query = selectedCityCode ? `?codigo_ibge=${selectedCityCode}` : "";
    router.navigate(`/municipio/compare${query}`);
  }
</script>

<form onsubmit={handleSubmit} class="bg-white border border-gray-200 rounded-card shadow-card p-5">
  <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
    <div data-tour="busca-nome">
      <InputAutocomplete
        id="nome-escola"
        label="Nome da Escola"
        placeholder="Ex: Paulo Freire"
        bind:value={nomeEscola}
        disabled={loading}
        fetchSuggestions={fetchSchoolSuggestions}
        getOptionLabel={(school) => school.nome}
        getOptionKey={(school) => school.id}
        noResultsText="Nenhuma escola encontrada"
      >
        {#snippet option(school)}
          <span>{school.nome}</span>
          {#if school.municipio}
            <span class="text-gray-400"> · {school.municipio}</span>
          {/if}
          {#if school.situacao && school.situacao !== "em_atividade"}
            <!-- #1081: a busca lista só as escolas em funcionamento -->
            <span
              class="ml-1 text-xs text-amber-800 bg-amber-100 rounded px-1"
              title="A busca lista só as escolas em funcionamento; o perfil desta escola diz a situação dela."
              data-testid="sugestao-situacao">{school.situacao}{school.ano_censo ? ` no Censo de ${school.ano_censo}` : ""}</span>
          {/if}
        {/snippet}
      </InputAutocomplete>
    </div>

    <div data-tour="busca-municipio">
      <InputAutocomplete
        id="municipio"
        label="Município"
        placeholder="Ex: Ubatuba"
        bind:value={municipio}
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
  </div>
  <p class="text-xs text-gray-500 mt-2">Mínimo de 3 caracteres em pelo menos um dos campos.</p>
  <div class="flex flex-wrap gap-3 mt-4">
    <button
      type="submit"
      data-tour="busca-enviar"
      disabled={loading || !canSubmit}
      class="px-4 py-2 bg-brand-600 text-white text-sm font-medium rounded-md disabled:opacity-50 disabled:cursor-not-allowed hover:bg-brand-700 transition-colors"
    >
      {loading ? "Buscando..." : "Buscar Escolas"}
    </button>
    <button
      type="button"
      onclick={handleClear}
      disabled={loading}
      class="px-4 py-2 border border-gray-300 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-50 transition-colors"
    >
      Limpar
    </button>
    <button
      type="button"
      onclick={handleCompareNetworks}
      data-tour="busca-comparar"
      disabled={loading}
      class="px-4 py-2 border border-brand-600 text-brand-700 text-sm font-medium rounded-md hover:bg-brand-50 transition-colors"
      title={selectedCityCode
        ? "Abrir comparação das redes deste município"
        : "Abrir comparação de redes (selecione um município para pré-preenchê-lo)"}
    >
      Comparar Redes do Município
    </button>
  </div>
</form>
