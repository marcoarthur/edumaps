<!-- src/features/rede/components/RedeSaldoParado.svelte -->
<script>
  // #716 (épico #712): as escolas da rede com o saldo do PDDE parado —
  // repasse recebido há mais de N dias sem execução PDDE registrada no plano.
  import { onMount } from "svelte";
  import { getRedeSaldoParado } from "../api/redeApi.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";

  let dados = $state(null);
  let erro = $state(false);
  const mes = (am) => (am && am.length === 6 ? `${am.slice(4)}/${am.slice(0, 4)}` : "");

  onMount(async () => {
    try {
      dados = await getRedeSaldoParado();
    } catch {
      erro = true;
    }
  });
</script>

<section class="space-y-2" aria-labelledby="rede-saldo-parado">
  <h2 id="rede-saldo-parado" class="text-lg font-semibold text-gray-900">Escolas com saldo do PDDE parado</h2>
  {#if erro}
    <p class="text-sm text-red-700">Não foi possível carregar o saldo parado das escolas.</p>
  {:else if dados}
    <p class="text-sm text-gray-600">
      Repasse do PDDE recebido há mais de {dados.dias} dias sem execução registrada no plano da escola.
      {dados.escolas.length} de {dados.n_escolas} escolas da rede.
    </p>
    {#if dados.escolas.length}
      <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
        <table class="w-full text-sm" aria-label="Escolas com saldo do PDDE parado">
          <thead class="bg-gray-50 text-xs text-gray-600">
            <tr>
              <th class="px-3 py-2 text-left" scope="col">Escola</th>
              <th class="px-3 py-2 text-right" scope="col">Valor parado</th>
              <th class="px-3 py-2 text-right" scope="col">Desde</th>
              <th class="px-3 py-2 text-right" scope="col">Dias</th>
            </tr>
          </thead>
          <tbody>
            {#each dados.escolas as e (e.cod_inep)}
              <tr class="border-t border-gray-100">
                <th class="px-3 py-2 text-left font-medium text-gray-900" scope="row">{e.nome}</th>
                <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(e.valor)}</td>
                <td class="px-3 py-2 text-right tabular-nums">{mes(e.desde)}</td>
                <td class="px-3 py-2 text-right tabular-nums">{e.dias}</td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
  {/if}
</section>
