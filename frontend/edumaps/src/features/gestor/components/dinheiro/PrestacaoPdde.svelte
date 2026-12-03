<script>
  // src/features/gestor/components/dinheiro/PrestacaoPdde.svelte
  //
  // #717 (épico #712): a prestação de contas assistida do PDDE, por exercício.
  // O calendário vem dos prazos que a rede informa (o FNDE delegou à EEx o
  // prazo da UEx); a adimplência, do PDDE Info (a situação do exercício e a
  // pendência de hoje, com os seus rótulos). O EduMaps não envia nada ao FNDE.
  import { onMount } from "svelte";
  import { urlRegistrarPdde, urlPlano } from "../../utils/registrarPdde.js";   // #759
  import { getPrestacao, baixarPrestacaoCsv } from "../../api/gestorPddeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { fmtMoeda } from "../../constants/planos.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let dados = $state(null);
  let error = $state(null);
  let baixando = $state(false);

  const data = (iso) => (iso ? iso.split("-").reverse().join("/") : "");
  const PRAZO = {
    nao_informado: "A rede ainda não informou o prazo da prestação de contas deste ano. Sem prazo, o EduMaps não alerta.",
    no_prazo: "Dentro do prazo.",
    vence_em_breve: "O prazo está perto.",
    vencido: "O prazo informado pela rede já passou.",
  };

  async function carregar(ano = null) {
    error = null;
    try {
      dados = await getPrestacao(inep, ano);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar a prestação de contas.";
    }
  }

  async function csv() {
    baixando = true;
    try {
      await baixarPrestacaoCsv(inep, dados.ano);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível baixar o CSV.";
    } finally {
      baixando = false;
    }
  }

  onMount(() => carregar());
</script>

<section class="space-y-3" aria-labelledby="prestacao-pdde">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="prestacao-pdde" class="text-lg font-bold text-gray-900">Prestação de contas do PDDE</h2>
      <p class="text-sm text-gray-600">O que falta para a UEx prestar contas do ano, a partir do plano de gestão e das evidências.</p>
    </div>
    {#if dados?.anos?.length}
      <label class="text-xs text-gray-600"><span class="block">Exercício</span>
        <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" value={dados.ano}
          onchange={(e) => carregar(Number(e.currentTarget.value))}>
          {#each [...dados.anos].reverse() as a (a)}<option value={a}>{a}</option>{/each}
        </select>
      </label>
    {/if}
  </div>

  {#if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-3" role="alert">{error}</div>
  {/if}

  {#if dados}
    <div class="grid gap-3 md:grid-cols-2">
      <div class="bg-white border border-gray-200 rounded-lg p-3 text-sm space-y-1" aria-label="Calendário">
        <h3 class="font-semibold text-gray-900">Calendário ({dados.ano})</h3>
        {#if dados.calendario.informado}
          {#if dados.calendario.prazo_execucao}<p>Execução até <strong>{data(dados.calendario.prazo_execucao)}</strong></p>{/if}
          {#if dados.calendario.prazo_prestacao}<p>Prestação de contas até <strong>{data(dados.calendario.prazo_prestacao)}</strong></p>{/if}
          <p class="text-xs text-gray-500">Prazos informados pela rede em {data(dados.calendario.definido_em)}.</p>
        {/if}
        <p class={dados.calendario.situacao === "vencido" ? "text-amber-800" : "text-gray-700"}>{PRAZO[dados.calendario.situacao]}</p>
      </div>

      <div class="bg-white border border-gray-200 rounded-lg p-3 text-sm space-y-1" aria-label="Situação no FNDE">
        <h3 class="font-semibold text-gray-900">Situação no FNDE</h3>
        {#if !dados.adimplencia.fonte}
          <p class="text-gray-700">Não há dado do FNDE (PDDE Info) para esta escola. O EduMaps não consulta o FNDE em tempo real.</p>
        {:else}
          {#each dados.adimplencia.situacao as s (s.programa)}
            <p>{s.programa_rotulo} em {dados.ano}: <strong>{s.situacao_uex ?? "—"}</strong>{s.suspensao_uex ? ", com o pagamento suspenso" : ""}</p>
          {/each}
          {#if dados.adimplencia.pendencia_atual.length}
            <p class="text-xs text-gray-600 pt-1">Pendência no relatório por escola do FNDE{#if dados.adimplencia.pendencia_exercicio}{" "}(exercício {dados.adimplencia.pendencia_exercicio}){/if}:</p>
            {#if dados.adimplencia.pendencia_uex || dados.adimplencia.pendencia_eex}
              <!-- #762: de quem é -->
              <p class="text-sm" data-testid="pendencia-dono">
                {#if dados.adimplencia.pendencia_uex}<strong>Da escola (UEx):</strong> a associação precisa prestar contas.{/if}
                {#if dados.adimplencia.pendencia_eex}{" "}<strong>Da rede (EEx/EM):</strong> a pendência é da prefeitura ou secretaria, não da escola.{/if}
              </p>
            {/if}
            <ul class="text-xs text-gray-700 list-disc pl-5">
              {#each dados.adimplencia.pendencia_atual as l, i (i)}<li>{l}</li>{/each}
            </ul>
          {/if}
          <p class="text-xs text-gray-500">PDDE Info (FNDE), carga de {data(dados.adimplencia.data_carga)}. {dados.adimplencia.nota}</p>
        {/if}
      </div>
    </div>

    <div class="bg-white border border-gray-200 rounded-lg p-3">
      <h3 class="font-semibold text-gray-900 text-sm mb-2">O que falta</h3>
      <ul class="space-y-2" aria-label="Checklist da prestação de contas">
        {#each dados.checklist as c (c.item)}
          <li class="flex gap-2 text-sm">
            <span aria-hidden="true">{c.ok ? "✅" : "⬜"}</span>
            <div>
              <p class="font-medium text-gray-900">{c.rotulo}{c.ok ? "" : " — falta"}{c.valor != null ? `: ${fmtMoeda(c.valor)}` : ""}</p>
              <p class="text-xs text-gray-600">{c.detalhe}</p>
              <!-- #759 (DE-02): o item que falta leva ao plano -->
              {#if !c.ok && c.item === "execucao"}
                <a href={urlRegistrarPdde(dados.plano_vigente_id)} class="text-xs text-blue-700 hover:underline" data-testid="checklist-registrar">Registrar uma ação paga com o PDDE →</a>
              {:else if !c.ok && ["comprovantes", "pagamentos", "ata"].includes(c.item)}
                <a href={urlPlano(dados.plano_vigente_id)} class="text-xs text-blue-700 hover:underline" data-testid={`checklist-${c.item}`}>Abrir o plano para completar →</a>
              {/if}
            </div>
          </li>
        {/each}
      </ul>
    </div>

    <div class="flex flex-wrap items-center gap-2">
      <a href={`/gestor/dinheiro/prestacao?ano=${dados.ano}`} class="px-3 py-1.5 bg-emerald-600 text-white text-sm rounded-md hover:bg-emerald-700">
        Relatório (imprimir ou PDF)
      </a>
      <button type="button" disabled={baixando} onclick={csv} class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50">
        Baixar CSV
      </button>
    </div>
    <p class="text-xs text-gray-600" role="note">{dados.aviso}</p>
  {/if}
</section>
