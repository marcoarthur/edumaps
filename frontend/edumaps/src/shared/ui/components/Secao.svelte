<script>
  import { onMount, tick } from "svelte";
  // src/shared/ui/components/Secao.svelte
  //
  // Uma seção de página (#1008). Separa-se das vizinhas por uma régua e por
  // espaço, não por cartão e sombra. Recolhível: fechada, mostra o título e o
  // resumo (a primeira frase do conteúdo), para se saber o que há dentro sem
  // abrir.
  //
  // Uso:
  //   <Secao id="matriculas" titulo="Matrículas" resumo="409 alunos; caiu 4% em 3 anos."
  //          recolhivel aberta={false}>
  //     {#snippet acoes()}<a href="…">Baixar CSV</a>{/snippet}
  //     … conteúdo …
  //   </Secao>
  /** @type {{ id: string, titulo: string, resumo?: string, recolhivel?: boolean, aberta?: boolean,
   *           nivel?: 2|3, acoes?: import('svelte').Snippet, children?: import('svelte').Snippet }} */
  let { id, titulo, resumo = "", recolhivel = false, aberta = $bindable(true), nivel = 2, acoes, children } = $props();

  // #1126 (D-BA-2): o link com #id abre a seção recolhida e rola até ela
  // (na chegada à página e quando o hash muda na mesma página).
  async function abrirPeloHash() {
    if (!recolhivel || typeof window === "undefined" || window.location.hash !== `#${id}`) return;
    aberta = true;
    await tick();
    document.getElementById(id)?.scrollIntoView?.({ block: "start" });
  }
  onMount(() => {
    abrirPeloHash();
    window.addEventListener("hashchange", abrirPeloHash);
    return () => window.removeEventListener("hashchange", abrirPeloHash);
  });

  const corpoId = $derived(`${id}-corpo`);
  const tituloId = $derived(`${id}-titulo`);
  const mostrar = $derived(!recolhivel || aberta);
</script>

<section {id} aria-labelledby={tituloId} class="border-t border-regua pt-5 pb-6 scroll-mt-24" data-testid="secao-{id}">
  <header class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-2">
    <svelte:element this={nivel === 3 ? "h3" : "h2"} id={tituloId} class="{nivel === 3 ? 'text-base' : 'text-secao'} font-semibold text-tinta">
      {#if recolhivel}
        <button type="button" class="group inline-flex items-baseline gap-2 text-left rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao"
          aria-expanded={aberta} aria-controls={corpoId} onclick={() => (aberta = !aberta)}>
          <span aria-hidden="true" class="inline-block w-3 text-sm text-gray-500 transition-transform motion-reduce:transition-none {aberta ? 'rotate-90' : ''}">▸</span>
          <span class="group-hover:underline">{titulo}</span>
        </button>
      {:else}
        {titulo}
      {/if}
    </svelte:element>
    {#if acoes && mostrar}
      <div class="flex flex-wrap items-center gap-2 text-sm">{@render acoes()}</div>
    {/if}
  </header>

  {#if resumo && !mostrar}
    <p class="mt-1 ml-5 max-w-prose text-gray-600" data-testid="secao-{id}-resumo">{resumo}</p>
  {/if}

  {#if mostrar}
    <div id={corpoId} class="mt-3">
      {@render children?.()}
    </div>
  {/if}
</section>
