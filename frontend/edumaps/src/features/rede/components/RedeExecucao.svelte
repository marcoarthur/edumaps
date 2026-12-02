<!-- src/features/rede/components/RedeExecucao.svelte -->
<script>
  // #720 (épico #712): a execução orçamentária da educação por subfunção, do
  // município (rede municipal) ou do estado (rede estadual), declarada ao
  // Tesouro (SICONFI). Dotação, empenhado e liquidado do RREO; o pago do
  // balanço anual (DCA). Alertas execucao-v1 só no exercício fechado.
  import { onMount } from "svelte";
  import { getRedeExecucao, baixarRedeExecucaoCsv } from "../api/redeApi.js";
  import ExecucaoEducacaoTabela from "./ExecucaoEducacaoTabela.svelte";
  import MinimosLegais from "./MinimosLegais.svelte";   // #721

  let ano = $state("");
  let dados = $state(null);
  let erro = $state(false);
  let baixando = $state(false);

  const anos = $derived(
    [...new Set((dados?.execucao ?? []).flatMap((e) => e.anos.map((a) => a.exercicio)))].sort((a, b) => b - a),
  );
  const periodo = (x) => (x.fechado ? `exercício ${x.exercicio}, fechado` : `${x.exercicio}, até o ${x.bimestre}º bimestre`);

  async function carregar() {
    erro = false;
    try {
      dados = await getRedeExecucao(ano || undefined);
    } catch {
      erro = true;
    }
  }

  async function csv() {
    baixando = true;
    try {
      await baixarRedeExecucaoCsv(ano || undefined);
    } catch {
      erro = true;
    } finally {
      baixando = false;
    }
  }

  onMount(carregar);
</script>

<section class="space-y-3" aria-labelledby="rede-execucao">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="rede-execucao" class="text-lg font-semibold text-gray-900">A execução orçamentária e os mínimos legais da educação</h2>
      <p class="text-sm text-gray-600">
        Quanto do orçamento da educação foi empenhado, liquidado e pago, por subfunção, segundo o que o ente declarou ao Tesouro Nacional.
      </p>
    </div>
    <div class="flex flex-wrap items-end gap-2">
      {#if anos.length > 1}
        <label class="text-xs text-gray-600"><span class="block">Exercício</span>
          <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={ano} onchange={carregar}>
            <option value="">O último fechado</option>
            {#each anos as a (a)}<option value={String(a)}>{a}</option>{/each}
          </select></label>
      {/if}
      <button type="button" disabled={baixando || !dados} onclick={csv}
        class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50">Baixar CSV</button>
    </div>
  </div>

  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar a execução orçamentária.</p>
  {:else if dados}
    {#each dados.execucao as e (e.ente)}
      {@const x = e.execucao}
      <div class="space-y-2">
        <h3 class="text-sm font-semibold text-gray-800">{e.nome}{x ? ` — ${periodo(x)}` : ""}</h3>
        {#if !x}
          <p class="text-sm text-gray-600">Sem a execução deste ente carregada (o RREO ainda não foi publicado ou não foi carregado).</p>
        {:else}
          <ExecucaoEducacaoTabela {x} nome={e.nome} />
        {/if}
        <h4 class="text-sm font-semibold text-gray-800 pt-2">Os mínimos legais da educação</h4>
        {#if e.minimos}
          <MinimosLegais m={e.minimos} nome={e.nome} />
        {:else}
          <p class="text-sm text-gray-600">Os mínimos legais (MDE, Fundeb 70%, VAAT) deste ente não estão carregados.</p>
        {/if}
      </div>
    {/each}
    <p class="text-xs text-gray-600 font-medium">
      {dados.execucao.find((e) => e.execucao)?.execucao.aviso ?? "É a execução declarada ao Tesouro Nacional (SICONFI), não a auditoria."}
    </p>
  {/if}
</section>
