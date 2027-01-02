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
  import InputAutocomplete from "@/shared/ui/components/InputAutocomplete.svelte";
  import { fetchSchoolSuggestions } from "@/features/schools/api/autocompleteApi.js";

  // #1183 (HI-01, D-HI-1): a escola pelo nome, na própria página inicial,
  // com as sugestões do cadastro (município, UF, rede, situação)
  const REDES = { municipal: "rede municipal", estadual: "rede estadual", federal: "rede federal", privada: "rede privada" };
  const SITUACOES = { paralisada: "paralisada", extinta: "extinta" };
  let busca = $state("");

  function abrirEscola(e) {
    router.navigate(`/escola/panel?inep=${String(e.id).padStart(8, "0")}`);
  }

  const PUBLICOS = [
    {
      id: "escola",
      rotulo: "Conhecer uma escola",
      quem: "Famílias, a comunidade e as escolas particulares",
      pergunta: "Como está a escola do meu bairro: o IDEB, a infraestrutura e o que ela mesma publica.",
      href: "/escola/search",
      acao: "Ou buscar no mapa, com filtros",
    },
    {
      id: "gestor",
      rotulo: "Minha escola",
      quem: "Quem dirige uma escola pública",
      pergunta: "O que a minha escola precisa fazer agora, e como ela está ao lado das parecidas.",
      href: "/gestor",
      acao: "Entrar no painel da escola",
      // #1183 (HI-02): quem ainda não tem conta a cria na hora
      extras: [{ href: "/gestor?modo=cadastro", rotulo: "Criar a conta da escola" }],
    },
    {
      id: "rede",
      rotulo: "Minha rede",
      quem: "Secretarias municipais e estaduais de educação",
      pergunta: "Quais escolas da rede pedem atenção, e para onde vai o dinheiro da educação.",
      href: "/rede",
      acao: "Entrar no painel da rede",
      // #1183 (HI-03, D-HI-2)
      nota: "A conta da rede é aberta pela administração do EduMaps. Sem ela, a comparação das redes do município já responde muita coisa.",
      extras: [{ href: "/municipio/compare", rotulo: "Ver a rede do município sem conta" }],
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
      // #1183 (HI-04, D-HI-3): o terceiro setor pergunta onde atuar
      rotulo: "Pesquisar e atuar",
      quem: "Universidades, institutos e o terceiro setor",
      pergunta: "Os indicadores por escola de uma UF, com a fonte e a versão de cada coluna, e onde as redes mais precisam.",
      href: "/base-analise",
      acao: "Baixar a base de análise",
      extras: [
        { href: "/analises", rotulo: "Ver as análises" },
        { href: "/uf/mapa", rotulo: "Onde as redes mais precisam (o mapa da UF)" },
      ],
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
            {#if p.id === "escola"}
              <div class="max-w-md" data-testid="home-busca-escola">
                <InputAutocomplete
                  id="home-escola"
                  label="Nome da escola"
                  placeholder="Digite o nome da escola"
                  bind:value={busca}
                  fetchSuggestions={fetchSchoolSuggestions}
                  getOptionLabel={(e) => e.nome}
                  getOptionKey={(e) => e.id}
                  noResultsText="Nenhuma escola com este nome"
                  onSelect={abrirEscola}
                >
                  {#snippet option(e)}
                    <span>{e.nome}</span>
                    <span class="text-gray-500"> · {e.municipio}{e.uf ? ` (${e.uf})` : ""}{e.rede && REDES[e.rede] ? ` · ${REDES[e.rede]}` : ""}</span>
                    {#if e.situacao && e.situacao !== "em_atividade"}
                      <span class="ml-1 text-xs text-amber-800 bg-amber-100 rounded px-1">{SITUACOES[e.situacao] ?? e.situacao}</span>
                    {/if}
                  {/snippet}
                </InputAutocomplete>
              </div>
            {/if}
            {#if p.nota}<p class="text-sm text-gray-600" data-testid="nota-{p.id}">{p.nota}</p>{/if}
            <p class="flex flex-wrap gap-x-5 gap-y-1">
              <a href={p.href} onclick={(e) => go(e, p.href)}
                class="font-semibold text-acao underline underline-offset-4 hover:no-underline">{p.acao}</a>
              {#each p.extras ?? [] as x (x.href)}
                <a href={x.href} onclick={(e) => go(e, x.href)}
                  class="text-acao underline underline-offset-4 hover:no-underline">{x.rotulo}</a>
              {/each}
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
