<script>
  // src/shared/ui/components/Resposta.svelte
  //
  // A frase-resposta do topo da página (#1008): a pergunta do público
  // respondida em português, com os itens clicáveis. É o único lugar da
  // página que chama a atenção; o resto fica quieto.
  //
  // Cada item tem um nível: "acao" (pede ação: âmbar, com ícone e o texto
  // "Pede ação" para leitor de tela) ou "emdia" (resolvido: verde). A cor
  // nunca é a única pista.
  //
  // Uso:
  //   <Resposta frase="A escola tem 2 coisas para resolver:"
  //             itens={[{ texto: "uma foto do Mural fora do ar", nivel: "acao",
  //                       acao: { rotulo: "Revisar", href: "/gestor/mural" } }]}
  //             vazio="Nada pede ação agora." />
  /** @typedef {{ texto: string, nivel?: 'acao'|'emdia'|'info', acao?: { rotulo: string, href?: string, onclick?: () => void } }} Item */
  /** @type {{ frase: string, itens?: Item[], vazio?: string, children?: import('svelte').Snippet }} */
  let { frase, itens = [], vazio = "", children } = $props();

  const ROTULO = { acao: "Pede ação", emdia: "Em dia", info: "" };
</script>

<section aria-label="Resumo" class="py-5" data-testid="resposta">
  <p class="text-resposta font-semibold text-tinta max-w-[38ch] sm:max-w-[48ch]" data-testid="resposta-frase">{frase}</p>

  {#if itens.length}
    <ul class="mt-3 space-y-2 max-w-prose">
      {#each itens as item, i (i)}
        {@const nivel = item.nivel ?? "acao"}
        <li class="grid grid-cols-[1rem_1fr] gap-x-2" data-testid="resposta-item" data-nivel={nivel}>
          {#if nivel === "acao"}
            <svg aria-hidden="true" viewBox="0 0 16 16" class="mt-1 w-4 h-4 text-atencao"><path fill="currentColor" d="M8 1 15 14H1L8 1Zm-.8 5v4h1.6V6H7.2Zm0 5v1.6h1.6V11H7.2Z"/></svg>
          {:else if nivel === "emdia"}
            <svg aria-hidden="true" viewBox="0 0 16 16" class="mt-1 w-4 h-4 text-emdia"><path fill="currentColor" d="M6.4 11.2 3 7.8l1.1-1.1 2.3 2.3 5.5-5.5L13 4.6z"/></svg>
          {:else}
            <span aria-hidden="true" class="text-center text-gray-400">–</span>
          {/if}
          <span>
            {#if ROTULO[nivel]}<span class="sr-only">{ROTULO[nivel]}:</span>{" "}{/if}{item.texto}
            {#if item.acao?.href}
              {" "}<a href={item.acao.href} class="ml-1 whitespace-nowrap text-acao font-semibold underline underline-offset-2 hover:no-underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao rounded-sm">{item.acao.rotulo}</a>
            {:else if item.acao?.onclick}
              {" "}<button type="button" onclick={item.acao.onclick} class="ml-1 whitespace-nowrap text-acao font-semibold underline underline-offset-2 hover:no-underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao rounded-sm">{item.acao.rotulo}</button>
            {/if}
          </span>
        </li>
      {/each}
    </ul>
  {:else if vazio}
    <p class="mt-2 inline-flex items-baseline gap-2 text-gray-700" data-testid="resposta-vazio">
      <svg aria-hidden="true" viewBox="0 0 16 16" class="w-4 h-4 self-center text-emdia"><path fill="currentColor" d="M6.4 11.2 3 7.8l1.1-1.1 2.3 2.3 5.5-5.5L13 4.6z"/></svg>
      {vazio}
    </p>
  {/if}

  {@render children?.()}
</section>
