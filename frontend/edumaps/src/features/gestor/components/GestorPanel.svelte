<script>
  // src/features/gestor/components/GestorPanel.svelte
  import { onMount } from "svelte";
  import EnrollmentSection from "./EnrollmentSection.svelte";
  import TeachersSection from "./TeachersSection.svelte";
  import EquipmentSection from "./EquipmentSection.svelte";
  import StatusGrid from "./StatusGrid.svelte";
  import SimilarSchoolsSearch from "./SimilarSchoolsSearch.svelte";
  import OsmPoisPanel from "./OsmPoisPanel.svelte";
  import InfluenciaPanel from "./InfluenciaPanel.svelte";
  import UexEscolaCard from "./UexEscolaCard.svelte";
  import AssessorCard from "./AssessorCard.svelte";
  import IdebEsperadoEscolaCard from "./IdebEsperadoEscolaCard.svelte";
  import GestaoCensoCard from "./GestaoCensoCard.svelte";   // #992
  import { formatInt, formatNumber } from "../utils/transformGestorData.js";
  import { respostaPainel } from "../utils/respostaPainel.js";
  import { getMuralPainel } from "../api/gestorMuralApi.js";
  import { getPedidos } from "../api/gestorPedidosApi.js";   // #1031
  import { Resposta, IndiceSecoes, Secao } from "@/shared/ui";

  /**
   * @typedef {Object} Props
   * @property {string|number} inep
   * @property {Object} escola
   * @property {Object} resumo
   * @property {Object} matriculas
   * @property {Object} turmas
   * @property {Object} docentes
   * @property {Object} infraestrutura
   * @property {Object} equipamentos
   * @property {Array} acessibilidade
   */

  /** @type {Props} */
  let {
    inep,
    escola = {},
    resumo = {},
    matriculas = {},
    turmas = {},
    docentes = {},
    infraestrutura = {},
    equipamentos = {},
    acessibilidade = [],
  } = $props();

  // #1010: a frase-resposta no topo e o resto em seções; o Mural foi para
  // /gestor/mural. O assessor conta o que achou por `onestado`.
  let assessor = $state(null);
  let mural = $state(undefined);   // undefined: lendo; null: sem leitura
  const verApontes = () => document.getElementById("atencao")?.scrollIntoView({ block: "start" });
  let pedidos = $state(null);   // #1031: os pedidos da rede (sem leitura: nada)
  const resposta = $derived(assessor && mural !== undefined ? respostaPainel(assessor, mural, { verApontes }, pedidos) : null);

  onMount(async () => {
    getPedidos(inep).then((r) => (pedidos = r), () => (pedidos = null));
    try {
      mural = await getMuralPainel(inep);
    } catch {
      mural = null;
    }
  });

  const SECOES = [
    { id: "atencao", rotulo: "Atenção" },
    { id: "matriculas", rotulo: "Matrículas" },
    { id: "docentes", rotulo: "Docentes" },
    { id: "infraestrutura", rotulo: "Infraestrutura" },
    { id: "gestao", rotulo: "Gestão no Censo" },
    { id: "entorno", rotulo: "Entorno" },
  ];

  // metadados em frase, não com "·" (#1010)
  const metadados = $derived(
    [
      [escola.municipio, escola.uf ? `(${escola.uf})` : ""].filter(Boolean).join(" "),
      escola.rede ? `rede ${String(escola.rede).toLowerCase()}` : "",
      escola.ano_censo ? `Censo ${escola.ano_censo}` : "",
    ].filter(Boolean).join(", ") + `. INEP ${inep}.`,
  );

  const num = (v) => (v == null || v === "" ? null : Number(v));
  const resumoMatriculas = $derived.by(() => {
    const m = num(resumo.matriculas);
    if (m == null) return "Sem dado de matrículas no Censo.";
    const porSala = num(resumo.alunos_por_sala);
    return `${formatInt(m)} ${m === 1 ? "aluno" : "alunos"}` + (porSala ? `, ${formatNumber(porSala)} por sala.` : ".");
  });
  const resumoDocentes = $derived.by(() => {
    const d = num(resumo.docentes);
    return d == null ? "Sem dado de docentes no Censo." : `${formatInt(d)} ${d === 1 ? "docente" : "docentes"} no Censo.`;
  });
  const resumoInfra = $derived.by(() => {
    const itens = [...(infraestrutura.basica ?? []), ...(infraestrutura.espacos ?? [])];
    if (!itens.length) return "Sem dado de infraestrutura no Censo.";
    const faltam = itens.filter((i) => !i.present).map((i) => i.label.toLowerCase());
    if (!faltam.length) return `Tem os ${itens.length} itens de serviços e espaços do Censo.`;
    const lista = faltam.length > 3 ? `${faltam.slice(0, 3).join(", ")} e mais ${faltam.length - 3}` : faltam.join(", ");
    return `Tem ${itens.length - faltam.length} de ${itens.length} itens; falta ${lista}.`;
  });
</script>

<div class="space-y-2">
  <header class="pb-1" data-tour="gestor-escola">
    <h1 class="text-pagina font-semibold text-tinta">{escola.nome}</h1>
    <p class="mt-1 text-gray-700">
      {metadados}
    </p>
    <p class="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-sm">
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/perfil?inep=${inep}`}>Perfil analítico</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/panel?inep=${inep}`}>Painel público</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href={`/escola/financeiro?inep=${inep}`}>Painel financeiro</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/calendario" data-testid="link-gestor-calendario">O calendário</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/censo" data-testid="link-gestor-censo">A conferência do Censo</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/equipe" data-testid="link-gestor-equipe">A equipe da escola</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/pedidos" data-testid="link-gestor-pedidos">Os pedidos da rede</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/autoavaliacao" data-testid="link-gestor-autoavaliacao">A autoavaliação</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/mural" data-testid="link-gestor-mural">O Mural da escola</a>
    </p>
  </header>

  <div data-tour="gestor-resposta" class="min-h-16">
    {#if resposta}
      <Resposta frase={resposta.frase} itens={resposta.itens} />
    {:else}
      <p class="py-5 text-gray-600" data-testid="resposta-lendo">Lendo o que a escola precisa fazer…</p>
    {/if}
  </div>

  <div data-tour="gestor-atalhos"><IndiceSecoes secoes={SECOES} /></div>

  <div class="space-y-6 pt-4">
    <!-- #856: o que merece atenção (o assessor) -->
    <AssessorCard {inep} onestado={(e) => (assessor = e)} />

    <!-- #891 (IE-03): o IDEB da escola e o esperado pelo contexto (só o gestor) -->
    <IdebEsperadoEscolaCard {inep} />
  </div>

  <div class="pt-4">
    <div data-tour="gestor-matriculas">
      <Secao id="matriculas" titulo="Matrículas" resumo={resumoMatriculas} recolhivel aberta={false}>
        <EnrollmentSection {matriculas} {resumo} />
      </Secao>
    </div>

    <Secao id="docentes" titulo="Docentes" resumo={resumoDocentes} recolhivel aberta={false}>
      <TeachersSection {docentes} />
    </Secao>

    <div data-tour="gestor-infraestrutura">
      <Secao id="infraestrutura" titulo="Infraestrutura" resumo={resumoInfra} recolhivel aberta={false}>
        <dl class="grid grid-cols-2 sm:grid-cols-4 gap-4">
          <div><dt class="text-sm text-gray-600">Salas utilizadas</dt><dd class="text-secao font-semibold">{formatInt(turmas.salas_utilizadas)}</dd></div>
          <div><dt class="text-sm text-gray-600">Alunos por sala</dt><dd class="text-secao font-semibold">{formatInt(resumo.alunos_por_sala)}</dd></div>
          <div><dt class="text-sm text-gray-600">Salas climatizadas</dt><dd class="text-secao font-semibold">{formatInt(turmas.salas_climatizadas)}</dd></div>
          <div><dt class="text-sm text-gray-600">Salas acessíveis</dt><dd class="text-secao font-semibold">{formatInt(turmas.salas_acessiveis)}</dd></div>
        </dl>
        {#if turmas.nota}<p class="mt-2 text-sm text-gray-600">{turmas.nota}</p>{/if}

        <div class="mt-6 grid grid-cols-1 lg:grid-cols-2 gap-6">
          <div>
            <h3 class="font-semibold mb-3">Serviços básicos</h3>
            <StatusGrid items={infraestrutura.basica ?? []} />
          </div>
          <div>
            <h3 class="font-semibold mb-3">Espaços</h3>
            <StatusGrid items={infraestrutura.espacos ?? []} />
          </div>
        </div>

        <div class="mt-6" id="equipamentos"><EquipmentSection {equipamentos} /></div>

        <h3 class="mt-6 font-semibold mb-3" id="acessibilidade">Acessibilidade</h3>
        <StatusGrid items={acessibilidade} />
      </Secao>
    </div>

    <Secao id="gestao" titulo="A gestão da escola no Censo" resumo="A formação e a via de acesso dos gestores, ao lado da rede." recolhivel aberta={false}>
      <!-- #992 (PD-02): só o gestor -->
      <GestaoCensoCard {inep} embutido />
    </Secao>

    <Secao id="entorno" titulo="Escolas parecidas e o entorno" resumo="As escolas com perfil parecido, o que há em volta, a área de influência e a UEx da escola." recolhivel aberta={false}>
      <div class="space-y-8">
        <SimilarSchoolsSearch {inep} />
        <OsmPoisPanel {inep} />
        <InfluenciaPanel {inep} />
        <UexEscolaCard {inep} />
      </div>
    </Secao>
  </div>
</div>
