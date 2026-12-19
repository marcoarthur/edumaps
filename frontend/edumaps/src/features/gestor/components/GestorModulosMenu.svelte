<script>
  // src/features/gestor/components/GestorModulosMenu.svelte
  //
  // Os módulos do painel do gestor agrupados por tema, em vez de dez botões
  // numa linha (que estourava a largura e criava rolagem horizontal). Cada
  // grupo é um <details> nativo (teclado e toque funcionam sem JS); só um fica
  // aberto por vez, e Esc ou um clique fora fecha. A linha quebra quando falta
  // espaço: nunca há rolagem horizontal.
  import { onMount } from "svelte";

  /** @type {{ inep: string|number|null, onVoltar: () => void }} */
  let { inep, onVoltar } = $props();

  let raiz;

  const GRUPOS = $derived([
    { id: "comunidade", rotulo: "👥 Comunidade", itens: [
      { href: `/gestor/pesquisas?inep=${inep}`, rotulo: "📋 Pesquisas da comunidade" },
      { href: "/gestor/reunioes", rotulo: "📅 Reuniões da escola" },
      { href: "/gestor/relacoes", rotulo: "🤝 Relações institucionais" },
      { href: "/gestor/mural", rotulo: "🖼️ Mural da escola" },   // #1010
    ] },
    { id: "gestao", rotulo: "🎯 Gestão", itens: [
      { href: "/gestor/planos", rotulo: "🎯 Planos de gestão" },
      { href: "/gestor/manutencao", rotulo: "🛠️ Manutenção" },
      { href: "/gestor/inventario", rotulo: "📦 Inventário" },
    ] },
    { id: "dinheiro", rotulo: "💰 Dinheiro da escola", href: "/gestor/dinheiro" },
    { id: "documentos", rotulo: "📁 Documentos", itens: [
      { href: "/gestor/documentos", rotulo: "📁 Documentos e planos" },
      { href: "/gestor/relatorios", rotulo: "📊 Relatórios" },
      { href: "/gestor/relatorios/salvos", rotulo: "🗂️ Meus relatórios" },
    ] },
  ]);

  const BOTAO = "px-4 py-2 bg-gray-200 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-300 transition-colors";

  function fecharTodos(exceto = null) {
    raiz?.querySelectorAll("details[open]").forEach((d) => { if (d !== exceto) d.open = false; });
  }

  function aoAlternar(e) {
    if (e.currentTarget.open) fecharTodos(e.currentTarget);
  }

  onMount(() => {
    const clique = (e) => { if (raiz && !raiz.contains(e.target)) fecharTodos(); };
    const tecla = (e) => {
      if (e.key !== "Escape") return;
      const aberto = raiz?.querySelector("details[open]");
      if (aberto) {
        aberto.open = false;
        aberto.querySelector("summary")?.focus();
      }
    };
    document.addEventListener("click", clique);
    document.addEventListener("keydown", tecla);
    return () => {
      document.removeEventListener("click", clique);
      document.removeEventListener("keydown", tecla);
    };
  });
</script>

<nav bind:this={raiz} aria-label="Módulos do gestor" class="flex flex-wrap items-center gap-2 max-w-full" data-tour="gestor-modulos">
  {#if inep}
    <!-- #1010: no celular, um botão só ("Módulos") no lugar de três linhas de botões -->
    <details class="relative sm:hidden" ontoggle={aoAlternar} data-testid="modulos-celular">
      <summary class={`${BOTAO} list-none cursor-pointer select-none [&::-webkit-details-marker]:hidden`}>
        Módulos <span aria-hidden="true">▾</span>
      </summary>
      <ul class="absolute z-20 mt-1 min-w-56 max-w-[calc(100vw-2rem)] left-0 bg-white border border-gray-200 rounded-md shadow-lg py-1">
        {#each GRUPOS as g (g.id)}
          {#if g.href}
            <li><a href={g.href} class="block px-4 py-2 text-sm text-gray-800 hover:bg-gray-100">{g.rotulo}</a></li>
          {:else}
            {#each g.itens as it (it.href)}
              <li><a href={it.href} class="block px-4 py-2 text-sm text-gray-800 hover:bg-gray-100">{it.rotulo}</a></li>
            {/each}
          {/if}
        {/each}
      </ul>
    </details>
    {#each GRUPOS as g (g.id)}
      {#if g.href}
        <a href={g.href} class={`${BOTAO} hidden sm:inline-block`}>{g.rotulo}</a>
      {:else}
        <details class="relative hidden sm:block" ontoggle={aoAlternar}>
          <summary class={`${BOTAO} list-none cursor-pointer select-none [&::-webkit-details-marker]:hidden`}>
            {g.rotulo} <span aria-hidden="true">▾</span>
          </summary>
          <ul class="absolute z-20 mt-1 min-w-56 max-w-[calc(100vw-2rem)] right-0 sm:left-0 sm:right-auto bg-white border border-gray-200 rounded-md shadow-lg py-1">
            {#each g.itens as it (it.href)}
              <li><a href={it.href} class="block px-4 py-2 text-sm text-gray-800 hover:bg-gray-100 whitespace-nowrap">{it.rotulo}</a></li>
            {/each}
          </ul>
        </details>
      {/if}
    {/each}
  {/if}
  <button type="button" onclick={onVoltar} class={BOTAO}>← Voltar</button>
</nav>
