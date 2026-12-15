<!-- src/features/rede/components/MinimosLegais.svelte -->
<script>
  // #721: os mínimos legais da educação declarados por um ente (RREO Anexo
  // 14): MDE 25%, Fundeb 70% e as partes do VAAT, contra o mínimo LEGAL. O
  // alerta só vale no exercício fechado. Na rede e na página pública.
  /** @type {{ m: object, nome: string, fundebFolha?: object|null }} */
  let { m, nome, fundebFolha = null } = $props();

  const pct = (v) => `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2 })}%`;
  const periodo = $derived(m.fechado ? `exercício ${m.exercicio}, fechado` : `${m.exercicio}, até o ${m.bimestre}º bimestre`);
  // #745 (DM-03): a série dos exercícios carregados, com a margem
  const anosSerie = $derived([...new Set((m.serie ?? []).flatMap((s) => s.anos.map((a) => a.exercicio)))].sort((a, b) => a - b));
  const celula = (s, ano) => s.anos.find((a) => a.exercicio === ano);
  const pts = (v) => `${v > 0 ? "+" : ""}${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2 })} p.p.`;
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
  {/if}
  {#if (m.na_margem ?? []).length}
    <ul class="flex flex-wrap gap-2" aria-label={`Mínimos na margem de ${nome}`}>
      {#each m.na_margem as a (a.indicador)}
        <li class="text-xs border rounded-md px-2 py-1 bg-amber-50 text-amber-900 border-amber-200">
          <span aria-hidden="true">⚠️</span> <strong>Na margem</strong>: {a.nome} — a menos de {m.margem} ponto acima do mínimo legal. Não é descumprimento.
        </li>
      {/each}
    </ul>
  {/if}
  {#if (m.fora_do_plausivel ?? []).length}
    <!-- #778 (DS-01): a declaração impossível não vira "cumpre" nem "abaixo" -->
    <ul class="flex flex-wrap gap-2" aria-label={`Declarações fora do plausível de ${nome}`}>
      {#each m.fora_do_plausivel as a (a.indicador)}
        <li class="text-xs border rounded-md px-2 py-1 bg-purple-50 text-purple-900 border-purple-200">
          <span aria-hidden="true">⚠️</span> <strong>Fora do plausível</strong>: {a.nome} declarado em {pct(a.pct_aplicado)}, fora da faixa de
          {a.faixa?.[0]}% a {a.faixa?.[1]}%. Provável erro de preenchimento; confira no SICONFI. Não conta como cumpre nem como abaixo.
        </li>
      {/each}
    </ul>
  {/if}
  {#if !m.fechado}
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
              {#if i.fora_do_plausivel}<span class="text-purple-800" data-testid="fora-plausivel">⚠️ Fora do plausível — confira no SICONFI</span>{:else if i.alerta}⛔ Abaixo do mínimo{:else if !i.declarado}—{:else if m.fechado}✓ Cumpre{:else}parcial{/if}
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
  {#if anosSerie.length > 1}
    <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
      <table class="w-full text-sm" aria-label={`Mínimos legais de ${nome} por exercício`}>
        <thead class="bg-gray-50 text-xs text-gray-600">
          <tr>
            <th class="px-3 py-2 text-left" scope="col">Mínimo (legal)</th>
            {#each anosSerie as a (a)}<th class="px-3 py-2 text-right" scope="col">{a}</th>{/each}
          </tr>
        </thead>
        <tbody>
          {#each m.serie as s (s.indicador)}
            <tr class="border-t border-gray-100">
              <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{s.nome} <span class="text-xs font-normal text-gray-500">({s.minimo_legal}%)</span></th>
              {#each anosSerie as a (a)}
                {@const c = celula(s, a)}
                <td class="px-3 py-2 text-right tabular-nums">
                  {#if !c}<span class="text-gray-400">não carregado</span>
                  {:else if c.pct_aplicado == null}<span class="text-gray-500">não declarado</span>
                  {:else if c.fora_do_plausivel}{pct(c.pct_aplicado)}<span class="block text-xs text-purple-800">fora do plausível</span>
                  {:else}{pct(c.pct_aplicado)}<span class="block text-xs {c.abaixo ? 'text-red-700' : c.na_margem ? 'text-amber-800' : 'text-gray-500'}">{pts(c.margem)}{c.abaixo ? " ⛔" : c.na_margem ? " ⚠️ na margem" : ""}{c.fechado ? "" : ` · até o ${c.bimestre}º bim.`}</span>{/if}
                </td>
              {/each}
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500">A margem é a diferença, em pontos percentuais, entre o declarado e o mínimo legal. "Na margem": o exercício fechado a menos de {m.margem} ponto acima do mínimo.</p>
  {/if}
  {#if m.fundeb}
    <!-- #901 (CS-01): o Fundeb inteiro, para a complementação da União não ser lida como o Fundeb -->
    <div class="text-sm text-gray-700" data-testid="minimos-fundeb">
      <p><strong>{m.fundeb.frase}</strong></p>
      <p class="text-xs text-gray-500">
        {#if m.fundeb.calculada}A receita do Fundeb do exercício não está carregada: o número é a base dos 70% que o ente declarou (o valor aplicado na remuneração sobre o percentual), que não é o Fundeb inteiro quando há complementação. {/if}A complementação da União é parte do Fundeb, não o Fundeb inteiro. Fonte: {m.fundeb.fonte}{m.fundeb.fonte_complementacao === "CGU" ? " Complementação: repasses da União (CGU, Portal da Transparência)." : ""}{m.fundeb.metodo ? ` Método ${m.fundeb.metodo}.` : ""}
      </p>
      {#if m.fundeb.calculada && m.fundeb.precisao}
        <!-- #905 (FU-02): a precisão do calculado, medida contra o DCA no exercício -->
        <p class="text-xs text-gray-500" data-testid="minimos-fundeb-precisao">{m.fundeb.precisao.texto}</p>
      {/if}
    </div>
  {/if}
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
