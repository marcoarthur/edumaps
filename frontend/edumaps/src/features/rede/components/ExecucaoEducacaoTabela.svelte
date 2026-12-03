<!-- src/features/rede/components/ExecucaoEducacaoTabela.svelte -->
<script>
  // #720/#722: a execução orçamentária da educação de UM ente (os alertas, a
  // tabela por subfunção e as notas), na visão da rede e na página pública.
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";

  /** @type {{ x: object, nome: string }} */
  let { x, nome } = $props();

  const ALERTA = {
    nula: { rotulo: "Execução nula", icone: "⛔", classe: "bg-red-50 text-red-800 border-red-200" },
    baixa: { rotulo: "Execução baixa", icone: "⚠️", classe: "bg-amber-50 text-amber-900 border-amber-200" },
  };
  const pct = (v) => (v == null ? "—" : `${v.toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%`);
</script>

  {#if x.alertas.length}
    <ul class="flex flex-wrap gap-2" aria-label={`Alertas da execução de ${nome}`}>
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
    <table class="w-full text-sm" aria-label={`Execução da educação de ${nome}`}>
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
            <th scope="row" class="px-3 py-2 text-left text-gray-900">{l.nome}{#if l.peso != null}<span class="block text-xs font-normal text-gray-500">{pct(l.peso)} da dotação da Educação</span>{/if}</th>
            <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.dotacao_atualizada)}</td>
            <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.empenhado)}<span class="block text-xs text-gray-500">{pct(l.pct_empenhado)}</span></td>
            <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(l.liquidado)}<span class="block text-xs text-gray-500">{pct(l.pct_liquidado)}</span></td>
            <td class="px-3 py-2 text-right tabular-nums">{x.tem_pago ? fmtMoeda(l.pago) : "sem fonte"}{#if l.pago_acima_dotacao}<sup title="O pago vem do balanço anual (DCA) e a dotação do RREO" aria-label="pago acima da dotação: ver a nota">*</sup>{/if}<span class="block text-xs text-gray-500">{x.tem_pago ? pct(l.pct_pago) : ""}</span></td>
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
    {#if [x.total, ...x.subfuncoes].some((l) => l?.pago_acima_dotacao)}<span data-testid="nota-acima">* O pago vem do balanço anual (DCA) e a dotação do RREO: acima de 100% indica diferença entre os dois demonstrativos, não gasto acima do orçado.</span>{/if}
    Percentuais sobre a dotação atualizada. O liquidado e não pago no fim do ano vira restos a pagar e pode ser pago no ano seguinte.
    Fonte: SICONFI ({x.simplificado ? "RREO Simplificado" : "RREO"} Anexo 02 e DCA Anexo I-E), carga de {x.dt_snapshot ? x.dt_snapshot.split("-").reverse().join("/") : "data não registrada"}.
    Método {x.metodo}: execução baixa é o pago abaixo de {x.limite_pago}% da dotação atualizada; nula, a dotação sem nenhum empenho.
  </p>
