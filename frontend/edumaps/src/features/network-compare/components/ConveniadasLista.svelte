<script>
  // src/features/network-compare/components/ConveniadasLista.svelte
  // #643 (QG-03 da P5): "quais creches conveniadas a prefeitura mantém, e
  // onde?". As escolas privadas conveniadas com a prefeitura que têm creche
  // ou pré-escola, uma a uma, com o link para o mercado em volta de cada uma.
  /** @type {{ lista: { escolas: Array<object>, sem_infantil: number, sem_coordenada: number, ano_censo?: number } }} */
  let { lista } = $props();
  const fmt = (v) => Math.round(Number(v) || 0).toLocaleString("pt-BR");
</script>

{#if lista?.escolas?.length}
  <details class="bg-white border border-gray-200 rounded-card shadow-card p-4" data-testid="lista-conveniadas">
    <summary class="text-sm font-medium text-blue-700 cursor-pointer">
      Ver as {lista.escolas.length} {lista.escolas.length === 1 ? "escola conveniada" : "escolas conveniadas"} com creche ou pré-escola
    </summary>
    <div class="overflow-x-auto mt-3">
      <table class="w-full text-sm">
        <thead><tr class="text-left text-xs text-gray-500 border-b">
          <th class="py-1 pr-2">Escola</th><th class="py-1 pr-2">Bairro</th><th class="py-1 pr-2">Convênio com</th>
          <th class="py-1 pr-2">Categoria</th><th class="py-1 pr-2 text-right">Creche</th><th class="py-1 text-right">Pré-escola</th>
        </tr></thead>
        <tbody>
          {#each lista.escolas as e (e.cod_inep)}
            <tr class="border-b border-gray-100" data-testid="conveniada">
              <td class="py-1 pr-2">
                {#if e.tem_coordenada}
                  <a class="text-blue-700 underline" href={`/escola/mercado?inep=${e.cod_inep}`}>{e.escola}</a>
                {:else}
                  <a class="text-blue-700 underline" href={`/escola/perfil?inep=${e.cod_inep}`}>{e.escola}</a>
                  <span class="ml-1 text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded px-1">sem coordenada</span>
                {/if}
              </td>
              <td class="py-1 pr-2">{e.bairro ?? "—"}</td>
              <td class="py-1 pr-2">{e.esfera === "Municipal" ? "Prefeitura" : "Prefeitura e estado"}</td>
              <td class="py-1 pr-2">{e.categoria ?? "—"}</td>
              <td class="py-1 pr-2 text-right">{fmt(e.creche)}</td>
              <td class="py-1 text-right">{fmt(e.pre_escola)}</td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500 mt-2" data-testid="nota-lista-conveniadas">
      Escolas privadas em funcionamento com parceria ou convênio com a prefeitura (sozinha ou com o estado), como declarado ao
      Censo Escolar{lista.ano_censo ? ` ${lista.ano_censo}` : ""}. O nome leva ao mercado em volta da escola.
      {#if lista.sem_coordenada}{fmt(lista.sem_coordenada)} sem coordenada no Censo não {lista.sem_coordenada === 1 ? "aparece" : "aparecem"} em nenhum mapa.{/if}
      {#if lista.sem_infantil}{fmt(lista.sem_infantil)} {lista.sem_infantil === 1 ? "conveniada não tem" : "conveniadas não têm"} creche nem pré-escola e {lista.sem_infantil === 1 ? "fica" : "ficam"} fora da lista.{/if}
      O Censo marca a escola, não a vaga, e não diz o valor do convênio.
    </p>
  </details>
{/if}
