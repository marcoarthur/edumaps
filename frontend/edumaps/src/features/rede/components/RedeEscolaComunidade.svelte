<!-- src/features/rede/components/RedeEscolaComunidade.svelte -->
<script>
  // #937 (rodada OF, OF-05): o PDDE Escola e Comunidade das escolas da rede e
  // quantas associações de cultura, esporte e educação cada uma tem a até
  // 3 km. A parceria (acordo de cooperação, termo com repasse, chamamento) é da
  // secretaria; as escolas com menos de 3 perto são onde ela mais ajuda. Sem
  // nota nem indicação de associação.
  let { ec } = $props();
  const brl = (v) => (v ?? 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
  let soMenos = $state(false);
  const escolas = $derived((ec?.escolas ?? []).filter((e) => !soMenos || e.menos_de_tres || e.sem_ponto));
</script>

{#if ec?.n_escolas}
  <section class="space-y-2" aria-labelledby="rede-escola-comunidade" data-testid="rede-escola-comunidade">
    <h3 id="rede-escola-comunidade" class="text-sm font-semibold text-gray-900">O Escola e Comunidade nas escolas da rede</h3>
    <p class="text-sm text-gray-700" data-testid="ec-resumo">
      {ec.n_escolas} {ec.n_escolas === 1 ? "escola recebeu" : "escolas receberam"} o PDDE Escola e Comunidade (até {ec.ano}), {brl(ec.valor)} no total,
      para o Projeto de Formação com as famílias e a comunidade.
      {#if ec.associacoes_carregadas}
        {ec.n_menos_tres} {ec.n_menos_tres === 1 ? "tem" : "têm"} menos de 3 associações de cultura, esporte ou educação a até 3 km{ec.n_sem_ponto ? `, e ${ec.n_sem_ponto} não ${ec.n_sem_ponto === 1 ? "tem" : "têm"} localização no cadastro` : ""}.
      {/if}
    </p>
    <p class="text-xs text-gray-600">
      A escola contrata a oficina pela UEx, com 3 orçamentos. Onde há poucas associações perto, a parceria da secretaria ajuda: o acordo de cooperação
      (sem dinheiro) ou o termo com repasse, com chamamento público (Lei 13.019/2014, arts. 24 e 29). O EduMaps não indica associação.
    </p>
    {#if ec.associacoes_carregadas && (ec.n_menos_tres || ec.n_sem_ponto)}
      <label class="text-xs flex items-center gap-1">
        <input type="checkbox" bind:checked={soMenos} data-testid="ec-so-menos" /> Só as com menos de 3 perto ou sem localização
      </label>
    {/if}
    <div class="overflow-x-auto">
      <table class="text-sm bg-white border border-gray-200" aria-label="Escola e Comunidade por escola" data-testid="ec-tabela">
        <thead class="bg-gray-50 text-xs text-gray-600">
          <tr><th class="text-left px-3 py-2">Escola</th><th class="text-right px-3">Ano</th><th class="text-right px-3">Recebido</th>
            <th class="text-right px-3">Associações a até 3 km</th></tr>
        </thead>
        <tbody>
          {#each escolas as e (e.cod_inep)}
            <tr class="border-t" data-testid="ec-linha">
              <th scope="row" class="text-left font-normal px-3 py-1">{e.escola || e.cod_inep}</th>
              <td class="px-3 text-right tabular-nums">{e.ano}</td>
              <td class="px-3 text-right tabular-nums">{brl(e.valor)}</td>
              <td class={`px-3 text-right ${e.menos_de_tres ? "text-amber-800 font-semibold" : ""}`}>
                {#if !ec.associacoes_carregadas}—{:else if e.sem_ponto}sem localização{:else}{e.associacoes}{e.menos_de_tres ? " (menos de 3)" : ""}{/if}
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500">
      Fontes: PDDE Info (FNDE), o ano mais recente pago no exercício ou no anterior; associações pelo CNPJ da Receita Federal localizado pelo CNEFE (IBGE),
      pela atividade declarada, que nem sempre está atualizada.
    </p>
  </section>
{/if}
