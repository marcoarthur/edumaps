<script>
  // src/features/schools/components/panel/SchoolPanel.svelte
  import SchoolStages from './TeachingStages.svelte';
  import SchoolInfrastructure from './InfrastructureGrid.svelte';
  import SchoolIndicators from './SchoolIndicator.svelte';
  import SimilarSchools from './SimilarSchools.svelte';
  import SchoolPerformance from './SchoolPerformance.svelte';
  import IdebDecomposto from './IdebDecomposto.svelte';   // #871
  import SchoolMap from './SchoolMap.svelte';
  import SchoolIvet from './SchoolIvet.svelte';
  import { Resposta, IndiceSecoes, Secao } from '@/shared/ui';
  import EquipeLinhaPainel from './EquipeLinhaPainel.svelte';   // #1137
  import { respostaEscola, resumoEtapas, resumoInfra } from '../../utils/respostaEscola.js';

  /**
   * @typedef {Object} Props
   * @property {Object} school - {
   *   id_escola, nome, municipio, uf,
   *   rede: 'municipal'|'estadual'|'privada',
   *   matriculas: number,
   *   etapas: { creche, pre_escola, fundamental_i, fundamental_ii,
   *             ensino_medio, eja, profissionalizante },
   *   infraestrutura: { agua_potavel, energia, esgoto, coleta_lixo,
   *             internet, biblioteca, laboratorio_ciencias,
   *             laboratorio_informatica, quadra_esportes,
   *             acessibilidade, alimentacao },
   * }
   * Campos internos de `school` mantidos em português: contrato da API.
   * @property {Array} [indicators] - saída de rank() para os indicadores exibidos
   * @property {Array} [similarSchools] - saída do endpoint de escolas semelhantes
   * @property {string|null} [similarSchoolsMotivo] - por que não há semelhantes ("sem_dado")
   * @property {Array} [desempenho] - série histórica de IDEB { ano, etapa, ideb_observado }
   * @property {Object|null} [idebDecomposto] - onde o IDEB perde, N × P por etapa (#871)
   * @property {Object|null} [ivet] - última medição vigente do IVET (#296)
   * @property {Object|null} [isocrona] - células H3 da área de influência (#296)
   * @property {boolean} [loadingSimilarSchools]
   * @property {(schoolId: number) => void} [onSelectSimilarSchool]
   * @property {import('svelte').Snippet} [matriculas] - a evolução das matrículas (a página carrega)
   */

  /** @type {Props} */
  let {
    school,
    indicators = [],
    similarSchools = [],
    similarSchoolsMotivo = null,
    desempenho = [],
    idebDecomposto = null,
    ivet = null,
    isocrona = null,
    loadingSimilarSchools = false,
    onSelectSimilarSchool = () => {},
    matriculas,
  } = $props();

  // #1012: o que o visitante procura primeiro (o IDEB, a posição e o básico
  // que falta), depois o índice e as seções; etapas e infraestrutura numa
  // linha cada, com os ícones ao abrir.
  const resposta = $derived(respostaEscola(school, desempenho, indicators));
  const REDE = { municipal: 'Escola municipal', estadual: 'Escola estadual', federal: 'Escola federal', privada: 'Escola privada' };
  const metadados = $derived.by(() => {
    const onde = `${REDE[school.rede] ?? 'Escola'} em ${school.municipio} (${school.uf})`;
    const mat = school.matriculas != null
      ? `, ${Number(school.matriculas).toLocaleString('pt-BR')} ${school.matriculas === 1 ? 'matrícula' : 'matrículas'}${school.anoCenso ? ` no Censo ${school.anoCenso}` : ''}`
      : '';
    return `${onde}${mat}. INEP ${school.id_escola}.`;
  });
  const temMapa = $derived(!!(school.latitude && school.longitude));
  const secoes = $derived([
    ...(indicators.length ? [{ id: 'indicadores', rotulo: 'Indicadores' }] : []),
    ...(desempenho.length ? [{ id: 'desempenho', rotulo: 'Desempenho' }] : []),
    { id: 'escola', rotulo: 'Etapas e infraestrutura' },
    { id: 'semelhantes', rotulo: 'Semelhantes' },
    { id: 'acesso', rotulo: 'Acesso' },
    ...(temMapa ? [{ id: 'localizacao', rotulo: 'Localização' }] : []),
    ...(matriculas ? [{ id: 'matriculas', rotulo: 'Matrículas' }] : []),
  ]);
  const resumoSemelhantes = $derived(
    similarSchools.length
      ? `${similarSchools.length} ${similarSchools.length === 1 ? 'escola parecida' : 'escolas parecidas'} pelas seis notas do EduMaps.`
      : 'As escolas parecidas pelas seis notas do EduMaps.',
  );
</script>

<div class="flex flex-col gap-2">
  <header class="space-y-1" data-tour="escola-cabecalho">
    <h1 class="text-pagina font-semibold text-tinta">{school.nome}</h1>
    <p class="text-gray-700" data-testid="escola-metadados">{metadados}</p>
    <nav aria-label="Outras páginas da escola" class="flex flex-wrap gap-x-4 gap-y-1 pt-1 text-sm">
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/perfil?inep=${school.id_escola}`}>Perfil analítico</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/financeiro?inep=${school.id_escola}`}>Painel financeiro</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/mercado?inep=${school.id_escola}`} data-testid="link-mercado">Mercado em volta</a>
      <!-- #954: a página pública do Mural (HTML do servidor, fora da SPA) -->
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/mural/${school.id_escola}`} data-testid="link-mural"
        title="O que a própria escola publica sobre o seu trabalho (publicação voluntária)">Mural da escola</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/gestor?inep=${school.id_escola}`}>Você é o gestor?</a>
    </nav>
  </header>

  <div class="pt-3" data-tour="escola-resposta">
    <Resposta frase={resposta.frase} itens={resposta.itens} />
  </div>
  {#if school.id_escola}<EquipeLinhaPainel inep={school.id_escola} />{/if}

  <IndiceSecoes {secoes} tour="escola-indice" />

  <div class="[&>section:first-child]:border-t-0">
    {#if indicators.length > 0}
      <Secao id="indicadores" titulo="Indicadores">
        {#snippet acoes()}
          <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/ranking?inep=${school.id_escola}`}>Ver a posição da escola</a>
        {/snippet}
        <SchoolIndicators {indicators} primaryScope="municipio" />
      </Secao>
    {/if}

    {#if desempenho.length > 0}
      <Secao id="desempenho" titulo="Desempenho">
        <SchoolPerformance {desempenho} />
        {#if idebDecomposto?.etapas?.length}<IdebDecomposto dados={idebDecomposto} />{/if}
      </Secao>
    {/if}

    <Secao id="escola" titulo="Etapas e infraestrutura" resumo={`${resumoEtapas(school.etapas)} ${resumoInfra(school.infraestrutura)}`} recolhivel aberta={false}>
      <div class="space-y-5">
        <p class="text-sm text-gray-600" data-testid="fonte-censo">
          Censo Escolar{school.anoCenso ? ` ${school.anoCenso}` : ''}, como as matrículas.
          × = não oferece/não tem; n/d = sem dado no Censo.
        </p>
        <div>
          <h3 class="mb-2 text-base font-semibold text-tinta">Etapas de ensino</h3>
          <SchoolStages stages={school.etapas} />
        </div>
        <div>
          <h3 class="mb-2 text-base font-semibold text-tinta">Infraestrutura</h3>
          <SchoolInfrastructure infrastructure={school.infraestrutura} detail={school.infraDetalhe} />
        </div>
      </div>
    </Secao>

    <Secao id="semelhantes" titulo="Escolas semelhantes" resumo={resumoSemelhantes} recolhivel aberta={false}>
      {#if loadingSimilarSchools}
        <p class="text-sm text-gray-500">Buscando escolas semelhantes…</p>
      {:else}
        <SimilarSchools schools={similarSchools} motivo={similarSchoolsMotivo} onSelect={onSelectSimilarSchool} />
      {/if}
    </Secao>

    <Secao id="acesso" titulo="Vulnerabilidade de acesso" resumo="O IVET: o quanto chegar à escola é difícil para quem mora em volta." recolhivel aberta={false}>
      <SchoolIvet {ivet} />
    </Secao>

    {#if temMapa}
      <Secao id="localizacao" titulo="Localização" resumo="O mapa da escola, das parecidas e da área de onde vêm os alunos." recolhivel aberta={false}>
        <SchoolMap
          latitude={school.latitude}
          longitude={school.longitude}
          schoolName={school.nome}
          height="300px"
          similarSchools={similarSchools}
          {isocrona}
        />
      </Secao>
    {/if}

    {#if matriculas}
      <Secao id="matriculas" titulo="As matrículas da escola" resumo="Como as matrículas mudaram nos últimos anos, por etapa, e as das escolas vizinhas." recolhivel aberta={false}>
        {@render matriculas()}
      </Secao>
    {/if}
  </div>
</div>
