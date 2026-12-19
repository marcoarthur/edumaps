<script>
  // src/features/schools/pages/SchoolPanelPage.svelte
  import { onMount } from 'svelte';
  import SchoolPanel from '../components/panel/SchoolPanel.svelte';
  import { getSchoolPanelData } from '../api/schoolApi.js';
  import { getSchoolIvet, getSchoolIsocrona } from '../api/schoolIvetApi.js';
  import { transformPanelData } from '../utils/transformPanelData.js';
  import { ApiError } from '@/shared/api/client.js';
  import MatriculasEvolucao from '@/shared/components/MatriculasEvolucao.svelte';   // #780
  import { getSchoolMatriculas, getSchoolMatriculasVizinhas } from '../api/schoolApi.js';

  // Estados reativos (Svelte 5 runes)
  let inep = $state(null);
  let school = $state(null);
  let indicators = $state([]);
  let similarSchools = $state([]);
  let similarSchoolsMotivo = $state(null);
  let desempenho = $state([]);
  let idebDecomposto = $state(null);   // #871
  let loading = $state(true);
  let error = $state(null);
  let loadingSimilar = $state(false); // já vem junto na mesma requisição
  let ivet = $state(null);            // GET /api/school/:cod_inep/ivet
  let isocrona = $state(null);        // GET /api/school/:cod_inep/isocrona

  // IVET e isócrona são acessórios: a ausência (404 = escola fora da
  // cobertura) não pode derrubar o painel — ficam null e o card/Legenda
  // mostram "não calculado".
  async function loadIvet(codInep) {
    try {
      ivet = await getSchoolIvet(codInep);
    } catch {
      ivet = null;
    }
  }

  async function loadIsocrona(codInep) {
    try {
      isocrona = await getSchoolIsocrona(codInep);
    } catch {
      isocrona = null;
    }
  }

  // Função para carregar os dados
  async function loadPanelData(codInep) {
    loading = true;
    error = null;
    // Dispara IVET/isócrona em paralelo: não bloqueiam o painel principal.
    loadIvet(codInep);
    loadIsocrona(codInep);
    try {
      const raw = await getSchoolPanelData(codInep);
      const transformed = transformPanelData(raw);
      school = transformed.school;
      indicators = transformed.indicators;
      similarSchools = transformed.similarSchools;
      similarSchoolsMotivo = transformed.similarSchoolsMotivo;
      desempenho = transformed.desempenho;
      idebDecomposto = transformed.idebDecomposto;
    } catch (err) {
      school = null;
      indicators = [];
      similarSchools = [];
      similarSchoolsMotivo = null;
      desempenho = [];
      idebDecomposto = null;
      error = err instanceof ApiError ? err.message : 'Erro ao carregar dados da escola.';
    } finally {
      loading = false;
    }
  }

  // Lê o parâmetro `inep` da query string na montagem
  onMount(() => {
    const params = new URLSearchParams(window.location.search);
    const code = params.get('inep');
    if (code) {
      inep = code;
      loadPanelData(code);
    } else {
      loading = false;
      error = 'Nenhum código INEP informado.';
    }
  });

  // Callback ao selecionar uma escola semelhante
  function handleSelectSimilarSchool(schoolId) {
    // Navega para o painel da escola selecionada (recarrega a página com novo INEP)
    window.location.href = `/escola/panel?inep=${schoolId}`;
  }

</script>

<div class="mx-auto max-w-5xl space-y-2">
  <div class="flex flex-wrap items-baseline justify-between gap-3">
    <p class="text-sm text-gray-600">Painel da escola</p>
    <a href="/escola/search" class="text-sm text-acao underline underline-offset-2 hover:no-underline">Voltar para a busca</a>
  </div>

  {#if loading}
    <p class="py-12 text-center text-gray-600">Carregando dados da escola…</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if school}
    <SchoolPanel
      {school}
      {indicators}
      {similarSchools}
      {similarSchoolsMotivo}
      {desempenho}
      {idebDecomposto}
      {ivet}
      {isocrona}
      loadingSimilarSchools={loadingSimilar}
      onSelectSimilarSchool={handleSelectSimilarSchool}
    >
      {#snippet matriculas()}
        {#key inep}
          <MatriculasEvolucao carregar={() => getSchoolMatriculas(inep)} titulo="As matrículas da escola"
            vizinhas={(raio) => getSchoolMatriculasVizinhas(inep, raio)} />
        {/key}
      {/snippet}
    </SchoolPanel>
  {/if}
</div>
