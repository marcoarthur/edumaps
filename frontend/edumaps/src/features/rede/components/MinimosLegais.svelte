<!-- src/features/rede/components/MinimosLegais.svelte -->
<script>
  // #721: os mínimos legais da educação declarados por um ente (RREO Anexo
  // 14): MDE 25%, Fundeb 70% e as partes do VAAT, contra o mínimo LEGAL. O
  // alerta só vale no exercício fechado. Na rede e na página pública.
  /** @type {{ m: object, nome: string, fundebFolha?: object|null }} */
  let { m, nome, fundebFolha = null } = $props();

  const pct = (v) => `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2 })}%`;
  const periodo = $derived(m.fechado ? `exercício ${m.exercicio}, fechado` : `${m.exercicio}, até o ${m.bimestre}º bimestre`);
</script>

<div class="space-y-2">
  <p class="text-sm text-gray-700">Declarado por {nome} — {periodo}.</p>
  {#if m.alertas.length}
    <ul class="flex flex-wrap gap-2" aria-label={`Alertas dos mínimos de ${nome}`}>
      {#each m.alertas as a (a.indicador)}
        <li class="text-xs border rounded-md px-2 py-1 bg-red-50 text-red-800 border-red-200">
          <span aria-hidden="true">⛔</span> <strong>Abaixo do mínimo legal</strong>: {a.nome} — {a.texto}
        </li>
      {/each}
    </ul>
  {:else if m.fechado && m.algum_declarado}
    <p class="text-sm text-gray-700">Nenhum mínimo declarado abaixo do legal.</p>
  {:else if !m.fechado}
    <p class="text-sm text-gray-700">Exercício em curso: o percentual é parcial e não gera alerta.</p>
  {/if}
  <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
    <table class="w-full text-sm" aria-label={`Mínimos legais da educação de ${nome}`}>
      <thead class="bg-gray-50 text-xs text-gray-600">
        <tr>
          <th class="px-3 py-2 text-left" scope="col">Mínimo</th>
          <th class="px-3 py-2 text-right" scope="col">Aplicado (declarado)</th>
          <th class="px-3 py-2 text-right" scope="col">Mínimo legal</th>
          <th class="px-3 py-2 text-left" scope="col">Situação</th>
        </tr>
      </thead>
      <tbody>
        {#each m.indicadores as i (i.indicador)}
          <tr class="border-t border-gray-100">
            <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{i.nome}</th>
            <td class="px-3 py-2 text-right tabular-nums">{i.declarado ? pct(i.pct_aplicado) : "não declarado"}</td>
            <td class="px-3 py-2 text-right tabular-nums">{i.minimo_legal}% {i.base}</td>
            <td class="px-3 py-2 text-xs">
              {#if i.alerta}⛔ Abaixo do mínimo{:else if !i.declarado}—{:else if m.fechado}✓ Cumpre{:else}parcial{/if}
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
  {#if fundebFolha}
    <p class="text-sm text-gray-700">
      Para conferir, pela folha da rede municipal: a remuneração paga com o Fundeb equivale a <strong>{pct(fundebFolha.parte_70)}</strong>
      da receita do Fundeb de {fundebFolha.ano_receita}{fundebFolha.estimada ? " (estimativa)" : ""} — cálculo do EduMaps.
    </p>
  {/if}
  <p class="text-xs text-gray-500">
    "Não declarado": o ente não informou o indicador no RREO (a complementação VAAT só existe para quem a recebe). Fonte:
    {m.fonte.nome}{m.simplificado ? " (RREO Simplificado)" : ""}, carga de {m.dt_snapshot ? m.dt_snapshot.split("-").reverse().join("/") : "data não registrada"}. Método {m.metodo}: compara o percentual
    declarado com o mínimo legal (não com o mínimo que o ente informou).
  </p>
  <p class="text-xs text-gray-600 font-medium">{m.aviso}</p>
</div>
