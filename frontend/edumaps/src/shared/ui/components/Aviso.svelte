<script>
  // src/shared/ui/components/Aviso.svelte
  //
  // Avisos em dois níveis (#1008); o terceiro, "como ler", é o ComoLer.
  //   - "acao": pede ação de quem lê. Régua âmbar à esquerda, ícone e o texto
  //     "Pede ação" para leitor de tela. Raro por construção: se tudo pede
  //     ação, nada pede.
  //   - "nota": uma ressalva do dado. Texto cinza, sem caixa.
  //
  // Uso:
  //   <Aviso nivel="acao">A secretaria ainda não confirmou esta conta. <a …>Como pedir</a></Aviso>
  //   <Aviso>Dados do Censo 2025.</Aviso>
  /** @type {{ nivel?: 'acao'|'nota', children?: import('svelte').Snippet }} */
  let { nivel = "nota", children } = $props();
</script>

{#if nivel === "acao"}
  <div role="note" class="my-3 flex max-w-prose gap-3 border-l-4 border-atencao bg-white py-2 pl-3 pr-4 text-tinta" data-testid="aviso" data-nivel="acao">
    <svg aria-hidden="true" viewBox="0 0 16 16" class="mt-1 w-4 h-4 shrink-0 text-atencao"><path fill="currentColor" d="M8 1 15 14H1L8 1Zm-.8 5v4h1.6V6H7.2Zm0 5v1.6h1.6V11H7.2Z"/></svg>
    <div><span class="sr-only">Pede ação:</span>{" "}{@render children?.()}</div>
  </div>
{:else}
  <p class="my-2 max-w-prose text-sm text-gray-600" data-testid="aviso" data-nivel="nota">{@render children?.()}</p>
{/if}
