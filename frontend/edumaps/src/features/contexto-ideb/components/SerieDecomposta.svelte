<script>
  // src/features/contexto-ideb/components/SerieDecomposta.svelte
  // #881: a série da nota padronizada (N) e do rendimento (P), com o IDEB e,
  // na rede, o número de escolas de cada edição.
  import { num } from "../utils/idebDecomposto.js";
  let { edicoes = [], frase = null, aviso = null, rotulo = "Série", comEscolas = false } = $props();
</script>

<div class="flex flex-col gap-1" data-testid="serie-decomposta">
  {#if frase}<p class="text-sm text-gray-800" data-testid="frase-serie">{frase}</p>{/if}
  <table class="text-xs w-full max-w-xl" aria-label={rotulo}>
    <thead class="text-gray-600">
      <tr><th scope="col" class="text-left font-medium py-1">Edição</th>
        {#if comEscolas}<th scope="col" class="text-right font-medium">Escolas</th>{/if}
        <th scope="col" class="text-right font-medium">Nota (N)</th>
        <th scope="col" class="text-right font-medium">Rendimento (P)</th>
        <th scope="col" class="text-right font-medium">IDEB</th></tr>
    </thead>
    <tbody>
      {#each edicoes as e (e.ano)}
        <tr class="border-t border-gray-100"><th scope="row" class="text-left font-normal py-0.5">{e.ano}</th>
          {#if comEscolas}<td class="text-right">{e.escolas}</td>{/if}
          <td class="text-right">{num(e.n)}</td><td class="text-right">{num(e.p)}</td><td class="text-right">{num(e.ideb, 1)}</td></tr>
      {/each}
    </tbody>
  </table>
  {#if aviso}<p class="text-xs text-amber-800" data-testid="aviso-serie">{aviso}</p>{/if}
</div>
