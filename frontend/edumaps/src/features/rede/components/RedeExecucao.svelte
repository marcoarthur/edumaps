<!-- src/features/rede/components/RedeExecucao.svelte -->
<script>
  // #720 (épico #712): a execução orçamentária da educação por subfunção, do
  // município (rede municipal) ou do estado (rede estadual), declarada ao
  // Tesouro (SICONFI). Dotação, empenhado e liquidado do RREO; o pago do
  // balanço anual (DCA). Alertas execucao-v1 só no exercício fechado.
  import { onMount } from "svelte";
  import { getRedeExecucao, baixarRedeExecucaoCsv } from "../api/redeApi.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";

  let ano = $state("");
  let dados = $state(null);
  let erro = $state(false);
  let baixando = $state(false);

  const anos = $derived(
    [...new Set((dados?.execucao ?? []).flatMap((e) => e.anos.map((a) => a.exercicio)))].sort((a, b) => b - a),
  );
  const ALERTA = {
    nula: { rotulo: "Execução nula", icone: "⛔", classe: "bg-red-50 text-red-800 border-red-200" },
    baixa: { rotulo: "Execução baixa", icone: "⚠️", classe: "bg-amber-50 text-amber-900 border-amber-200" },
  };
  const pct = (v) => (v == null ? "—" : `${v.toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%`);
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
      <h2 id="rede-execucao" class="text-lg font-semibold text-gray-900">A execução orçamentária da educação</h2>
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
          {#if x.alertas.length}
            <ul class="flex flex-wrap gap-2" aria-label={`Alertas da execução de ${e.nome}`}>
              {#each x.alertas as a (a.subfuncao)}
                <li class={`text-xs border rounded-md px-2 py-1 ${ALERTA[a.tipo].classe}`}>
                  <span aria-hidden="true">{ALERTA[a.tipo].icone}</span> <strong>{ALERTA[a.tipo].rotulo}</strong>:
                  {a.subfuncao ? a.nome : "Educação (total)"} — {a.texto}
                </li>
              {/each}
            </ul>
          {:else if x.fechado}
            <p class="text-sm text-gray-700">Nenhuma subfunção com execução baixa ou nula.</p>
          {:else}
            <p class="text-sm text-gray-700">Exercício em curso: os alertas só valem para o exercício fechado.</p>
          {/if}
          <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
            <table class="w-full text-sm" aria-label={`Execução da educação de ${e.nome}`}>
              <thead class="bg-gray-50 text-xs text-gray-600">
                <tr>
                  <th class="px-3 py-2 text-left" scope="col">Subfunção</th>
                  <th class="px-3 py-2 text-right" scope="col">Dotação atualizada</th>
                  <th class="px-3 py-2 text-right" scope="col">Empenhado</th>
                  <th class="px-3 py-2 text-right" scope="col">Liquidado</th>
                  <th class="px-3 py-2 text-right" scope="col">Pago</th>
                  <th class="px-3 py-2 text-left" scope="col">Alerta</th>
                </tr>
              </thead>
              <tbody>
                {#each [...x.subfuncoes, ...(x.total ? [{ ...x.total, nome: "Educação (total)" }] : [])] as l (l.subfuncao)}
                  <tr class={`border-t border-gray-100 ${l.subfuncao === 0 ? "font-semibold bg-gray-50" : ""}`}>
                    <th scope="row" class="px-3 py-2 text-left text-gray-900">{l.nome}</th>
                    <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.dotacao_atualizada)}</td>
                    <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.empenhado)}<span class="block text-xs text-gray-500">{pct(l.pct_empenhado)}</span></td>
                    <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.liquidado)}<span class="block text-xs text-gray-500">{pct(l.pct_liquidado)}</span></td>
                    <td class="px-3 py-2 text-right tabular-nums">{x.tem_pago ? fmtMoeda(l.pago) : "sem fonte"}<span class="block text-xs text-gray-500">{x.tem_pago ? pct(l.pct_pago) : ""}</span></td>
                    <td class="px-3 py-2 text-xs">{l.alerta ? `${ALERTA[l.alerta].icone} ${ALERTA[l.alerta].rotulo}` : "—"}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
          <p class="text-xs text-gray-500">
            {#if !x.tem_pago}
              {x.fechado
                ? "O pago sai do balanço anual (DCA), que este ente ainda não publicou ou que não foi carregado: sem ele, não há alerta de execução baixa."
                : "O pago só sai no balanço anual (DCA), depois do fim do exercício."}
            {/if}
            Percentuais sobre a dotação atualizada. O liquidado e não pago no fim do ano vira restos a pagar e pode ser pago no ano seguinte.
            Fonte: SICONFI ({x.simplificado ? "RREO Simplificado" : "RREO"} Anexo 02 e DCA Anexo I-E), carga de {x.dt_snapshot}.
            Método {x.metodo}: execução baixa é o pago abaixo de {x.limite_pago}% da dotação atualizada; nula, a dotação sem nenhum empenho.
          </p>
        {/if}
      </div>
    {/each}
    <p class="text-xs text-gray-600 font-medium">
      {dados.execucao.find((e) => e.execucao)?.execucao.aviso ?? "É a execução declarada ao Tesouro Nacional (SICONFI), não a auditoria."}
    </p>
  {/if}
</section>
