<script>
  // src/app/App.svelte
  import { router, link } from "./router.svelte.js";
  import { matchRoute, redirecionamento } from "./routes.js";
  import { eventBus, EVENTS } from "@/shared/events";
  import Toast from '@/shared/ui/components/Toast.svelte';
  import NavPrincipal from './NavPrincipal.svelte';
  import { ROTAS_ANALISES } from '@/features/analises';
  import NovaVersaoAviso from '@/shared/ui/components/NovaVersaoAviso.svelte';
  import { untrack } from "svelte";
  import { tourManager, BotaoAjuda } from "@/shared/tour";
  import { getSessaoPapel } from "@/features/gestor/utils/gestorSession.js";

  const NAV_LINKS = [
    { to: "/", label: "Home" },
    { to: "/escola/search", label: "Busca Escola", tour: "menu-busca" },
    { to: "/analises", label: "Análises", tour: "menu-analises", tambem: ROTAS_ANALISES },   // #829
    { to: "/chat/censo", label: "Assistente do Censo", tour: "menu-assistente" },
    { to: "/gestor", label: "Gestor", tour: "menu-gestor" },
  ];
  // #1014: Configurações e Administração só para a conta de administração
  // (antes, ocupavam 2 dos 7 lugares do menu do visitante)
  const NAV_ADMIN = [
    { to: "/config", label: "Configurações" },
    { to: "/admin", label: "Administração" },
  ];
  // "Rede" só para a conta de rede (#394). O papel guardado no login é uma dica
  // de UI; quem autoriza é o servidor. Relido a cada navegação.
  // #1011: as páginas que saíram do painel da rede mantêm o "Rede" aceso
  const NAV_REDE = { to: "/rede", label: "Rede", tambem: ["/rede/escolas", "/rede/mural", "/rede/formacoes", "/rede/calendario", "/rede/censo", "/rede/acumulo", "/rede/equipe", "/rede/pedidos", "/rede/autoavaliacao"] };
  let navLinks = $derived.by(() => {
    router.path;
    const papel = getSessaoPapel();
    if (papel === "rede") return [...NAV_LINKS, NAV_REDE];
    if (papel === "admin") return [...NAV_LINKS, ...NAV_ADMIN];
    return NAV_LINKS;
  });

  // Páginas públicas abertas por link pessoal (token na URL): sem o menu da
  // plataforma e fora de qualquer sessão.
  const PUBLICAS_SEM_MENU = new Set([
    "/p/:token",
    "/inscricao/:token",
    "/privacidade/exclusao/:token",
    "/privacidade/sair/:token",
    "/rede/convite/:token",
  ]);

  let match = $derived(matchRoute(router.path.split("?")[0]));

  // Endereços antigos (ex.: /about, a página "Sobre o Refactor" removida na
  // #392) trocam de URL sem entrar no histórico.
  $effect(() => {
    const destino = redirecionamento(router.path.split("?")[0]);
    if (destino) untrack(() => router.replace(destino));
  });

  // Navegação -> telemetria. Emite o PADRÃO da rota (ex.: /p/:token), nunca o
  // pathname cru — o link público de resposta carrega um token na URL, que não
  // pode ir para o repositório de eventos. O efeito roda no mount e a cada
  // mudança de router.path (pushState do router.navigate ou popstate).
  $effect(() => {
    eventBus.emit(
      EVENTS.NAVIGATE,
      { route: match?.path ?? router.path.split("?")[0] },
      { source: "App" }
    );
  });

  // Ajuda guiada: a cada rota, o tourManager decide se abre um tour
  // (`?tour=<id>`, retomada após recarregar, ou primeira visita). Só
  // `router.path` é dependência: o estado do próprio tour fica em `untrack`,
  // senão o fim de um tour re-dispararia este efeito.
  $effect(() => {
    const path = router.path.split("?")[0];
    untrack(() => {
      tourManager.aoNavegar(path, window.location.search);
      // `?tour=` é consumido uma vez: tirá-lo da URL evita reabrir no reload.
      const url = new URL(window.location.href);
      if (url.searchParams.has("tour")) {
        url.searchParams.delete("tour");
        window.history.replaceState(window.history.state, "", url);
      }
    });
  });

</script>

<div class="min-h-screen flex flex-col">
  {#if PUBLICAS_SEM_MENU.has(match?.path)}
    {#if match}
      <match.component token={match.params.token} />
    {/if}
  {:else}
  <NavPrincipal links={navLinks}>
    {#snippet ajuda()}<BotaoAjuda path={router.path.split("?")[0]} manager={tourManager} />{/snippet}
  </NavPrincipal>
  <div class="print:hidden"><Toast /></div>
  <main class="flex-1 max-w-5xl mx-auto w-full px-6 py-8 print:max-w-none print:p-0">
    {#if match}
      <match.component {...(match.params ?? {})} />
    {:else}
      <p class="text-gray-500">Página não encontrada.</p>
    {/if}
  </main>
  <!-- #428: de onde vêm os números, em todas as páginas com menu. -->
  <footer class="print:hidden border-t border-gray-200 bg-white">
    <div class="max-w-5xl mx-auto w-full px-6 py-3 text-xs text-gray-500 flex flex-wrap gap-x-4 gap-y-1">
      <a href="/fontes" class="hover:underline">Fontes e metodologia</a>
      <a href="/privacidade" class="hover:underline">Privacidade</a>
    </div>
  </footer>
  {/if}
  <!-- Aviso de nova versão (#225): em todas as páginas, inclusive as públicas. -->
  <NovaVersaoAviso />
</div>
