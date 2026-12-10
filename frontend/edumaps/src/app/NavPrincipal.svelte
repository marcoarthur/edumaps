<script>
  // src/app/NavPrincipal.svelte
  //
  // A barra do topo (#734). A partir de 1024 px (lg), os links em linha, com o
  // rótulo numa linha só; abaixo disso, o botão ☰ abre uma lista em largura
  // total sob a barra (alvos grandes de toque). A lista fecha com Esc (o foco
  // volta ao ☰), com clique fora e ao navegar. Nunca há rolagem horizontal.
  //
  // Tour: os links em linha mantêm o `data-tour`; o ☰ é o `menu-celular`,
  // destacado no lugar deles quando a tela é estreita (alvoCelular nos passos).
  import { onMount } from "svelte";
  import { router, link } from "./router.svelte.js";
  import Logo from "@/shared/ui/components/Logo.svelte";

  /** @type {{ links: Array<{to: string, label: string, tour?: string, tambem?: string[]}>, ajuda?: import('svelte').Snippet }} */
  let { links, ajuda } = $props();

  let aberto = $state(false);
  let raiz;
  let botao;

  // #829: o item pode valer também para outras rotas (`tambem`): "Análises"
  // fica marcado dentro de cada análise do catálogo
  const atual = (to) => {
    const p = router.path.split("?")[0];
    return p === to || (links.find((l) => l.to === to)?.tambem ?? []).includes(p);
  };
  const classeLinha = (to) =>
    `px-3 py-1.5 rounded-md whitespace-nowrap transition-colors ${atual(to) ? "bg-white/20" : "hover:bg-white/10"}`;
  const classeLista = (to) =>
    `block px-6 py-3 text-base ${atual(to) ? "bg-white/20 font-semibold" : "hover:bg-white/10"}`;

  // navegar fecha
  $effect(() => {
    router.path;
    aberto = false;
  });

  onMount(() => {
    const clique = (e) => { if (aberto && raiz && !raiz.contains(e.target)) aberto = false; };
    const tecla = (e) => {
      if (e.key === "Escape" && aberto) {
        aberto = false;
        botao?.focus();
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

<nav bind:this={raiz} class="bg-brand-700 text-white shadow-sm print:hidden" aria-label="Principal">
  <div class="max-w-5xl mx-auto px-4 sm:px-6 py-3 lg:py-4 flex items-center gap-3 lg:gap-6">
    <a href="/" use:link class="flex items-center gap-2 shrink-0" aria-label="EduMaps — início">
      <Logo size={28} variant="light" />
      <span class="font-bold text-lg">EduMaps</span>
    </a>

    <div class="hidden lg:flex gap-2 xl:gap-4 text-sm min-w-0">
      {#each links as item (item.to)}
        <a href={item.to} use:link class={classeLinha(item.to)} data-tour={item.tour}
          aria-current={atual(item.to) ? "page" : undefined}>{item.label}</a>
      {/each}
    </div>

    <div class="ml-auto flex items-center gap-2">
      {#if ajuda}{@render ajuda()}{/if}
      <button
        bind:this={botao}
        type="button"
        class="lg:hidden inline-flex items-center gap-2 px-3 py-2 rounded-md bg-white/10 hover:bg-white/20 text-sm font-medium"
        aria-expanded={aberto}
        aria-controls="menu-principal"
        aria-label={aberto ? "Fechar menu" : "Abrir menu"}
        data-tour="menu-celular"
        onclick={() => (aberto = !aberto)}
      >
        <span aria-hidden="true">{aberto ? "✕" : "☰"}</span><span>Menu</span>
      </button>
    </div>
  </div>

  <ul id="menu-principal" class={`lg:hidden border-t border-white/15 ${aberto ? "" : "hidden"}`}>
    {#each links as item (item.to)}
      <li>
        <a href={item.to} use:link class={classeLista(item.to)} aria-current={atual(item.to) ? "page" : undefined}
          onclick={() => (aberto = false)}>{item.label}</a>
      </li>
    {/each}
  </ul>
</nav>
