<script>
  // src/features/home/pages/HomePage.svelte
  //
  // #1014: a página inicial entra pelo público, não pela ferramenta. Cada
  // entrada diz para quem é e a pergunta que responde, e leva à tela que a
  // responde. O tour de primeiro acesso não abre mais sozinho por cima desta
  // tela: fica o convite discreto no fim.
  import { router } from "@/app/router.svelte.js";
  import Logo from "@/shared/ui/components/Logo.svelte";
  import { tourManager } from "@/shared/tour";

  const PUBLICOS = [
    {
      id: "escola",
      rotulo: "Conhecer uma escola",
      quem: "Famílias, a comunidade e as escolas particulares",
      pergunta: "Como está a escola do meu bairro: o IDEB, a infraestrutura e o que ela mesma publica.",
      href: "/escola/search",
      acao: "Buscar a escola",
    },
    {
      id: "gestor",
      rotulo: "Minha escola",
      quem: "Quem dirige uma escola pública",
      pergunta: "O que a minha escola precisa fazer agora, e como ela está ao lado das parecidas.",
      href: "/gestor",
      acao: "Entrar no painel da escola",
    },
    {
      id: "rede",
      rotulo: "Minha rede",
      quem: "Secretarias municipais e estaduais de educação",
      pergunta: "Quais escolas da rede pedem atenção, e para onde vai o dinheiro da educação.",
      href: "/rede",
      acao: "Entrar no painel da rede",
    },
    {
      id: "fiscalizar",
      rotulo: "Fiscalizar",
      quem: "Tribunais de contas, conselhos e o controle social",
      pergunta: "Quanto cada rede gasta com a folha por aluno, e o que entrega no IDEB.",
      href: "/municipio/comparar-redes",
      acao: "Comparar as redes da UF",
    },
    {
      id: "pesquisar",
      rotulo: "Pesquisar dados",
      quem: "Universidades e o terceiro setor",
      pergunta: "Os indicadores por escola de uma UF, com a fonte e a versão de cada coluna.",
      href: "/base-analise",
      acao: "Baixar a base de análise",
      extra: { href: "/analises", rotulo: "Ver as análises" },
    },
  ];

  function go(event, path) {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.button === 1) return;
    event.preventDefault();
    router.navigate(path);
  }
</script>

<article class="mx-auto max-w-3xl space-y-10 py-4">
  <header class="space-y-3" data-tour="home-apresentacao">
    <div class="flex items-center gap-3 text-tinta">
      <Logo size={44} />
      <span class="text-secao font-semibold">EduMaps</span>
    </div>
    <h1 class="text-destaque font-semibold leading-tight text-tinta">O que você quer saber sobre a escola pública?</h1>
    <p class="max-w-prose text-lg text-gray-700">
      Os dados públicos das escolas brasileiras (Censo Escolar, IDEB, a folha e o dinheiro da educação),
      lidos para cada pergunta, com a fonte e o ano de cada número.
    </p>
  </header>

  <nav aria-label="Por onde começar" data-tour="home-publicos">
    <ul class="divide-y divide-regua border-y border-regua">
      {#each PUBLICOS as p (p.id)}
        <li class="grid gap-x-8 gap-y-1 py-5 sm:grid-cols-[12rem_1fr]" data-testid="publico-{p.id}">
          <div>
            <h2 class="text-secao font-semibold text-tinta">{p.rotulo}</h2>
            <p class="text-sm text-gray-600">{p.quem}</p>
          </div>
          <div class="space-y-2">
            <p class="text-gray-800">{p.pergunta}</p>
            <p class="flex flex-wrap gap-x-5 gap-y-1">
              <a href={p.href} onclick={(e) => go(e, p.href)}
                class="font-semibold text-acao underline underline-offset-4 hover:no-underline">{p.acao}</a>
              {#if p.extra}
                <a href={p.extra.href} onclick={(e) => go(e, p.extra.href)}
                  class="text-acao underline underline-offset-4 hover:no-underline">{p.extra.rotulo}</a>
              {/if}
            </p>
          </div>
        </li>
      {/each}
    </ul>
  </nav>

  <footer class="flex flex-wrap gap-x-6 gap-y-2 text-sm text-gray-700">
    <span>
      Primeira vez aqui?
      <button type="button" class="text-acao underline underline-offset-2 hover:no-underline" data-testid="iniciar-tour"
        onclick={() => tourManager.iniciar("primeiro-acesso")}>Conheça o EduMaps em 7 passos</button>
    </span>
    <a href="/fontes" onclick={(e) => go(e, "/fontes")} class="text-acao underline underline-offset-2 hover:no-underline">De onde vêm os números</a>
  </footer>
</article>
