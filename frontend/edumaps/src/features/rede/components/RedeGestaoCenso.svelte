<script>
  // src/features/rede/components/RedeGestaoCenso.svelte
  //
  // #992 (rodada PD): a gestão no Censo, só o agregado de cada rede
  // vinculada, com a UF ao lado. Nunca uma escola; com menos de 5 gestores,
  // o número não aparece. Descritivo: sem nota.
  import { onMount } from "svelte";
  import { getRedeGestaoCenso } from "../api/redeApi.js";

  let dados = $state(null);
  let error = $state(null);
  const pct = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);

  onMount(async () => {
    try { dados = await getRedeGestaoCenso(); }
    catch { error = "Não foi possível ler a gestão no Censo."; }
  });
</script>

{#if error || dados?.redes?.length}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" data-testid="rede-gestao-censo"
           aria-label="A gestão das escolas no Censo">
    <h2 class="text-lg font-bold text-gray-900">A gestão das escolas no Censo{dados?.ano ? ` ${dados.ano}` : ""}</h2>
    {#if error}
      <p class="text-sm text-red-700">{error}</p>
    {:else}
      <p class="rounded-md bg-gray-50 border border-gray-200 text-gray-700 text-sm p-3">{dados.aviso}</p>
      {#each dados.redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
        <div class="space-y-1" data-testid="rede-gestao-censo-rede">
          <h3 class="text-base font-semibold text-gray-900 capitalize">{r.nome}</h3>
          {#if r.rede.suprimido}
            <!-- #999 (GM-07): a rede pequena fica sem o número dela, mas com a UF. -->
            <p class="text-sm text-gray-700" data-testid="rede-gestao-censo-suprimida">
              {r.rede.escolas ? `${r.rede.escolas} ${r.rede.escolas === 1 ? "escola" : "escolas"} da rede com gestor no Censo; ` : ""}menos
              de 5 gestores: a proporção da rede não aparece, para não expor uma pessoa. A UF fica como referência.
            </p>
          {:else}
            <p class="text-xs text-gray-500">{r.rede.gestores} gestores em {r.rede.escolas} escolas.</p>
          {/if}
          {#if !r.rede.suprimido || r.itens.some((l) => l.uf != null)}
            <table class="w-full text-sm table-fixed">
              <thead>
                <tr class="text-xs text-gray-500 text-left">
                  <th class="py-1 pr-3 font-medium w-1/2">No Censo</th>
                  {#if !r.rede.suprimido}<th class="py-1 pr-3 font-medium">A rede</th>{/if}
                  <th class="py-1 font-medium">{r.uf.nome}</th>
                </tr>
              </thead>
              <tbody>
                {#each [...r.itens, ...(r.acesso ?? []).filter((l) => l.rede || l.uf)] as l (l.chave)}
                  <tr class="border-t border-gray-100">
                    <th scope="row" class="py-1.5 pr-3 font-normal text-gray-800 text-left">{l.rotulo}</th>
                    {#if !r.rede.suprimido}<td class="py-1.5 pr-3 text-gray-900">{pct(l.rede)}</td>{/if}
                    <td class="py-1.5 text-gray-900">{pct(l.uf)}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          {/if}
        </div>
      {/each}
    {/if}
  </section>
{/if}
