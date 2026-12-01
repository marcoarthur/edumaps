<script>
  // src/features/contexto-ideb/components/QuadroExtremos.svelte
  // #694 (épico #689): as escolas nas pontas da rede, como no estudo de caso
  // do TGI. As escolas de maior e de menor IDEB nas colunas, os fatores nas
  // linhas (por grupo), e a comparação dos grupos na última coluna.
  import { valorFator, textoComparacao } from "../utils/contexto.js";

  /** @type {{ extremos: object, grupos: Array<{id:string, rotulo:string}> }} */
  let { extremos, grupos = [] } = $props();

  const escolas = $derived([...(extremos?.maiores ?? []), ...(extremos?.menores ?? [])]);
  const porGrupo = $derived(grupos.map((g) => ({ ...g, fatores: (extremos?.comparacao ?? []).filter((c) => c.grupo === g.id) }))
    .filter((g) => g.fatores.length));
  const n = $derived(extremos?.n_por_lado ?? 0);
</script>

<div class="overflow-x-auto" data-testid="quadro-extremos">
  <table class="text-xs text-gray-800 border-collapse min-w-full">
    <caption class="sr-only">As escolas de maior e de menor IDEB da rede, com os fatores e a comparação dos grupos</caption>
    <thead>
      <tr>
        <th class="text-left py-1 pr-3"></th>
        <th colspan={n} class="text-center py-1 px-2 font-semibold text-gray-900 border-b-2 border-gray-800" scope="colgroup">As {n} de maior IDEB</th>
        <th colspan={n} class="text-center py-1 px-2 font-semibold text-gray-900 border-b-2 border-gray-400 border-dashed" scope="colgroup">As {n} de menor IDEB</th>
        <th class="text-right py-1 pl-3 font-semibold text-gray-900" scope="col">Maiores vs. menores</th>
      </tr>
      <tr class="text-gray-600 align-bottom">
        <th class="text-left py-1 pr-3 font-medium" scope="col">Fator</th>
        {#each escolas as e (e.co_entidade)}
          <th class="py-1 px-2 font-medium text-right max-w-[9rem]" scope="col">
            <a href={`/escola/panel?inep=${e.co_entidade}`} class="text-blue-700 hover:underline">{e.escola}</a>
          </th>
        {/each}
        <th></th>
      </tr>
      <tr class="border-b border-gray-200">
        <th class="text-left py-1 pr-3 font-semibold" scope="row">IDEB</th>
        {#each escolas as e (e.co_entidade)}<td class="py-1 px-2 text-right font-semibold">{e.ideb.toLocaleString("pt-BR")}</td>{/each}
        <td></td>
      </tr>
    </thead>
    <tbody>
      {#each porGrupo as g (g.id)}
        <tr><th colspan={escolas.length + 2} class="text-left pt-3 pb-1 font-semibold text-gray-900" scope="rowgroup">{g.rotulo}</th></tr>
        {#each g.fatores as c (c.id)}
          <tr class="border-b border-gray-100" data-testid="extremo-{c.id}">
            <th class="text-left py-1 pr-3 font-normal" scope="row">{c.rotulo}</th>
            {#each escolas as e (e.co_entidade)}<td class="py-1 px-2 text-right whitespace-nowrap">{valorFator(c.id, e[c.id])}</td>{/each}
            <td class="py-1 pl-3 text-right font-semibold whitespace-nowrap">{textoComparacao(c)}</td>
          </tr>
        {/each}
      {/each}
    </tbody>
  </table>
</div>
