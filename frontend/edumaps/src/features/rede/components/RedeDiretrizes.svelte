<!-- src/features/rede/components/RedeDiretrizes.svelte -->
<script>
  // #842 (épico #837, DN-07): antes do prazo da prestação de contas, as ações
  // PDDE das escolas da rede com vedação apontada (seguidas ou não) e sem base
  // encontrada, por escola e por programa. A rede só lê o que a escola já
  // consultou no plano: a decisão e o motivo são da escola. O link leva ao
  // relatório do plano, só leitura.
  import { onMount } from "svelte";
  import { getRedeDiretrizes, baixarRedeDiretrizesCsv } from "../api/redeApi.js";

  const anoAtual = new Date().getFullYear();
  let ano = $state(anoAtual);
  let dados = $state(null);
  let erro = $state(false);
  let soAlerta = $state(true);
  let programa = $state("");
  let aberta = $state(null);
  let baixando = $state(false);

  const CAT = {
    vedacao_seguida: "vedação apontada, seguiu apesar",
    vedacao_sem_decisao: "vedação apontada, sem decisão",
    sem_base: "sem base encontrada",
  };
  const data = (iso) => (iso ? iso.split("-").reverse().join("/") : "");

  const programas = $derived([...new Set((dados?.linhas ?? []).map((l) => l.programa))].sort());
  const linhas = $derived(
    (dados?.linhas ?? []).filter((l) => (!soAlerta || l.alerta) && (!programa || l.programa === programa)),
  );
  const acoesDe = (l) => (dados?.acoes ?? []).filter((a) => a.cod_inep === l.cod_inep && a.programa === l.programa);

  async function carregar() {
    erro = false;
    aberta = null;
    try {
      dados = await getRedeDiretrizes(ano);
    } catch {
      erro = true;
    }
  }
  async function csv() {
    baixando = true;
    try { await baixarRedeDiretrizesCsv(ano); } catch { erro = true; } finally { baixando = false; }
  }
  onMount(carregar);
</script>

<section class="space-y-2" aria-labelledby="rede-diretrizes" data-testid="rede-diretrizes">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="rede-diretrizes" class="text-lg font-semibold text-gray-900">Normas do PDDE nas ações das escolas</h2>
      <p class="text-sm text-gray-600">
        As ações PDDE dos planos das escolas em que o sistema apontou vedação ou não encontrou base nas normas, pela consulta que
        a própria escola fez.
        {#if dados?.prazo_prestacao}Prazo da prestação de contas definido pela rede: <strong>{data(dados.prazo_prestacao)}</strong>.{:else if dados}A rede não informou o prazo da prestação de contas de {dados.ano}.{/if}
      </p>
    </div>
    <div class="flex flex-wrap items-end gap-2">
      <label class="text-xs text-gray-600"><span class="block">Exercício</span>
        <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={ano} onchange={carregar}>
          {#each [anoAtual, anoAtual - 1, anoAtual - 2] as a (a)}<option value={a}>{a}</option>{/each}
        </select></label>
      <label class="text-xs text-gray-600"><span class="block">Programa</span>
        <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={programa}>
          <option value="">Todos</option>
          {#each programas as p (p)}<option value={p}>{p}</option>{/each}
        </select></label>
      <label class="flex items-center gap-1 text-xs text-gray-700 h-8"><input type="checkbox" bind:checked={soAlerta} /> Só ações com alerta</label>
      <button type="button" disabled={baixando || !dados} onclick={csv}
        class="h-8 px-3 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50">Baixar CSV</button>
    </div>
  </div>

  {#if erro}
    <p class="text-sm text-red-700">Não foi possível carregar as normas nas ações das escolas.</p>
  {:else if dados}
    <p class="text-xs text-gray-700 border border-gray-200 rounded p-2 bg-white">{dados.aviso}</p>
    <p class="text-sm text-gray-700">
      {dados.totais.acoes} ação(ões) PDDE em {dados.ano}: {dados.totais.vedacao_sem_decisao} com vedação sem decisão,
      {dados.totais.vedacao_seguida} seguida(s) apesar da vedação, {dados.totais.sem_base} sem base encontrada e
      {dados.totais.nao_consultada} não consultada(s).
    </p>
    {#if linhas.length === 0}
      <p class="text-sm text-gray-700">{soAlerta ? "Nenhuma escola com alerta neste exercício." : "Nenhuma ação PDDE nos planos das escolas neste exercício."}</p>
    {:else}
      <div class="overflow-x-auto">
        <table class="w-full text-sm bg-white border border-gray-200" aria-label="Normas do PDDE nas ações das escolas da rede">
          <thead class="bg-gray-50 text-xs text-gray-600">
            <tr>
              <th class="text-left px-3 py-2">Escola</th><th class="text-left px-3">Programa</th>
              <th class="text-right px-3">Vedação, sem decisão</th><th class="text-right px-3">Vedação, seguiu apesar</th>
              <th class="text-right px-3">Sem base</th><th class="text-right px-3">Não consultadas</th><th class="text-right px-3">Ações PDDE</th><th></th>
            </tr>
          </thead>
          <tbody>
            {#each linhas as l (`${l.cod_inep}|${l.programa}`)}
              <tr class="border-t">
                <th scope="row" class="text-left font-normal px-3 py-2">{l.escola}</th>
                <td class="px-3">{l.programa}</td>
                <td class={`px-3 text-right tabular-nums ${l.vedacao_sem_decisao ? "text-red-700 font-semibold" : ""}`}>{l.vedacao_sem_decisao}</td>
                <td class="px-3 text-right tabular-nums">{l.vedacao_seguida}</td>
                <td class="px-3 text-right tabular-nums">{l.sem_base}</td>
                <td class="px-3 text-right tabular-nums">{l.nao_consultada}</td>
                <td class="px-3 text-right tabular-nums">{l.acoes}</td>
                <td class="px-3 text-right">
                  {#if l.alerta}
                    <button type="button" class="text-xs underline" aria-expanded={aberta === `${l.cod_inep}|${l.programa}`}
                      onclick={() => (aberta = aberta === `${l.cod_inep}|${l.programa}` ? null : `${l.cod_inep}|${l.programa}`)}>Ver ações</button>
                  {/if}
                </td>
              </tr>
              {#if aberta === `${l.cod_inep}|${l.programa}`}
                <tr><td colspan="8" class="px-3 pb-3">
                  <ul class="space-y-2 text-xs" aria-label={`Ações sinalizadas de ${l.escola}`}>
                    {#each acoesDe(l) as a (a.acao_id)}
                      <li class="border-l-2 border-gray-300 pl-2">
                        <p class="font-medium text-gray-900">{a.acao}</p>
                        <p class="text-gray-700">
                          {CAT[a.categoria]}{#if a.sem_norma}{" (sem norma vigente para a destinação)"}{/if}{#if a.motivo}: “{a.motivo}”{/if}
                          {#if a.trecho} · {a.trecho.norma}, {a.trecho.dispositivo}{/if}
                          · consulta em {data(a.consultada_em)} ({a.versao})
                        </p>
                        <a class="text-blue-700 underline" href={`/rede/escolas/${a.cod_inep}/planos/${a.plano_id}/relatorio`}>Ver no plano: {a.plano}</a>
                      </li>
                    {/each}
                  </ul>
                </td></tr>
              {/if}
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
  {/if}
</section>
