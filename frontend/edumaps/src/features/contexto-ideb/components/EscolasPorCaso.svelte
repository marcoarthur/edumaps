<script>
  // src/features/contexto-ideb/components/EscolasPorCaso.svelte
  // #880 (épico #689): as escolas da rede por caso do IDEB decomposto
  // (aprendizado, fluxo ou os dois), com a série das medianas (#881).
  import { CASOS, num, rotuloCaso } from "../utils/idebDecomposto.js";
  import SerieDecomposta from "./SerieDecomposta.svelte";
  let { dados, onBaixar = null } = $props();
  const MAX = 15;
  let todas = $state(false);
  const lista = $derived(todas ? dados.escolas : dados.escolas.slice(0, MAX));
</script>

<div class="flex flex-col gap-3" data-testid="escolas-por-caso">
  <p class="text-sm text-gray-900" data-testid="frase-rede-caso">{dados.frase}</p>
  <ul class="flex flex-wrap gap-2 text-xs" aria-label="Escolas por caso">
    {#each CASOS as c (c.id)}
      <li class={`px-2 py-1 rounded ${c.cor}`} data-testid={`contagem-${c.id}`}><strong>{dados.contagem[c.id] ?? 0}</strong> {c.rotulo}</li>
    {/each}
    {#if dados.sem_decompor}<li class="px-2 py-1 rounded bg-gray-100 text-gray-700" data-testid="sem-decompor"><strong>{dados.sem_decompor}</strong> sem a nota do SAEB (não decompostas)</li>{/if}
  </ul>
  <table class="text-xs w-full" aria-label={`Escolas da rede, IDEB decomposto, ${dados.ano}`}>
    <thead class="text-gray-600">
      <tr><th scope="col" class="text-left font-medium py-1">Escola</th>
        <th scope="col" class="text-right font-medium">Nota (N)</th>
        <th scope="col" class="text-right font-medium">Rendimento (P)</th>
        <th scope="col" class="text-right font-medium">IDEB</th>
        <th scope="col" class="text-right font-medium">O fluxo tira</th>
        <th scope="col" class="text-left font-medium pl-3">O que pesa</th></tr>
    </thead>
    <tbody>
      {#each lista as e (e.id_escola)}
        <tr class="border-t border-gray-100">
          <th scope="row" class="text-left font-normal py-0.5"><a class="text-blue-700 hover:underline" href={`/escola/panel?inep=${e.id_escola}`}>{e.nome}</a></th>
          <td class="text-right">{num(e.n)}</td><td class="text-right">{num(e.p)}</td><td class="text-right">{num(e.ideb, 1)}</td>
          <td class="text-right">{num(e.perda_fluxo, 1)}</td><td class="pl-3">{rotuloCaso(e.caso)}</td>
        </tr>
      {/each}
    </tbody>
  </table>
  <div class="flex gap-2">
    {#if dados.escolas.length > MAX}
      <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={() => (todas = !todas)} data-testid="ver-todas-caso">
        {todas ? "Ver menos" : `Ver as ${dados.escolas.length} escolas`}</button>
    {/if}
    {#if onBaixar}<button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={onBaixar} data-testid="baixar-caso">Baixar CSV</button>{/if}
  </div>
  {#if dados.serie?.edicoes?.length > 1}
    {@const oficial = dados.serie.origem === "inep"}
    <!-- #928 (ideb-decomposto-v2): a série oficial da rede (INEP); a escola mediana só onde o INEP não divulga a rede -->
    <h4 class="text-sm font-semibold text-gray-900 mt-2">{oficial ? "A série da rede: o IDEB do INEP" : "A série da rede: a escola mediana"}</h4>
    <SerieDecomposta edicoes={dados.serie.edicoes} frase={dados.serie.frase} aviso={dados.serie.aviso}
      rotulo={oficial ? "Série da rede, INEP" : "Série da rede, medianas"} comEscolas={!oficial} />
    {#if dados.serie.fonte}<p class="text-xs text-gray-500" data-testid="fonte-serie">Fonte da série: {dados.serie.fonte}.</p>{/if}
  {/if}
  <p class="text-xs text-gray-500">IDEB = N × P: a nota padronizada do SAEB (0 a 10) vezes o indicador de rendimento (0 a 1), que cai com a reprovação e o
    abandono. O fluxo tira N × (1 − P); "pesa" a partir de {num(dados.limiar, 1)} ponto. Fonte: {dados.fonte}, edição {dados.ano}. Método {dados.versao}.</p>
</div>
