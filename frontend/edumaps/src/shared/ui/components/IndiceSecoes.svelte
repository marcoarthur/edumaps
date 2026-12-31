<script>
  // src/shared/ui/components/IndiceSecoes.svelte
  //
  // O índice fixo de uma página longa (#1008): âncoras das seções numa faixa
  // que fica sob o cabeçalho ao rolar; no celular, um seletor. Marca a seção
  // que está na tela (IntersectionObserver, quando o navegador tem).
  //
  // Uso:
  //   <IndiceSecoes secoes={[{ id: "matriculas", rotulo: "Matrículas" }, …]} />
  /** @type {{ secoes: { id: string, rotulo: string }[], rotulo?: string }} */
  // `tour`: o alvo da ajuda guiada (data-tour) no próprio <nav>; um invólucro
  // quebraria o `sticky` (#1131).
  let { secoes = [], rotulo = "Nesta página", tour = undefined } = $props();

  let atual = $state("");

  $effect(() => {
    if (typeof IntersectionObserver === "undefined" || !secoes.length) return;
    const obs = new IntersectionObserver(
      (entradas) => {
        const visivel = entradas.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top)[0];
        if (visivel) atual = visivel.target.id;
      },
      { rootMargin: "-20% 0px -70% 0px" },
    );
    for (const s of secoes) {
      const el = document.getElementById(s.id);
      if (el) obs.observe(el);
    }
    return () => obs.disconnect();
  });

  function ir(id) {
    const el = document.getElementById(id);
    if (!el) return;
    const reduzir = window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches;
    el.scrollIntoView?.({ behavior: reduzir ? "auto" : "smooth", block: "start" });
    atual = id;
    history.replaceState?.(history.state, "", `#${id}`);
  }
</script>

{#if secoes.length}
  <nav aria-label={rotulo} class="sticky top-0 z-20 bg-papel/95 py-2 backdrop-blur-sm border-b border-regua print:hidden" data-testid="indice-secoes" data-tour={tour}>
    <ul class="hidden sm:flex flex-wrap gap-x-5 gap-y-1 text-sm">
      {#each secoes as s (s.id)}
        <li>
          <a href={`#${s.id}`} aria-current={atual === s.id ? "location" : undefined}
             onclick={(e) => { e.preventDefault(); ir(s.id); }}
             class="inline-block py-1 border-b-2 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao {atual === s.id ? 'border-acao text-tinta font-semibold' : 'border-transparent text-gray-600 hover:text-tinta'}">{s.rotulo}</a>
        </li>
      {/each}
    </ul>
    <label class="sm:hidden flex items-center gap-2 text-sm">
      <span class="text-gray-600">{rotulo}</span>
      <select class="flex-1 rounded border border-regua bg-white px-2 py-1.5 text-tinta" value={atual || ""} onchange={(e) => ir(e.currentTarget.value)}>
        <option value="" disabled>Ir para…</option>
        {#each secoes as s (s.id)}<option value={s.id}>{s.rotulo}</option>{/each}
      </select>
    </label>
  </nav>
{/if}
