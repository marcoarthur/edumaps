<!-- src/features/chat/pages/ChatHistoricoPage.svelte -->
<script>
  import { onMount } from "svelte";
  import { router } from "@/app/router.svelte.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import {
    listConversas,
    searchConversas,
    getCalendar,
    deleteConversa,
    exportConversas,
  } from "../api/chatApi.js";
  import ChatCalendar from "../components/ChatCalendar.svelte";
  import ChatConversaList from "../components/ChatConversaList.svelte";
  import { diaLocal, formatarDia, fusoDoNavegador } from "../utils/dia.js";

  // Os dias (calendário e filtro) são contados no fuso do navegador, o mesmo
  // da data "Criada em" de cada conversa.
  const fuso = fusoDoNavegador();
  const comFuso = (params) => (fuso ? { ...params, tz: fuso } : params);

  // ---- estado ----
  let loading = $state(false);
  let error = $state(null);
  let sessaoExpirada = $state(false);
  // Só depois da 1ª lista carregada com sessão: o tour (prontoQuando
  // "historico-conversas") não abre na tela de "Sessão não encontrada".
  let carregou = $state(false);
  let ultimoPedido = 0;

  // lista
  let conversas = $state([]);
  let page = $state(1);
  let perPage = $state(20);
  let total = $state(0);
  let totalPages = $state(0);

  // busca
  let searchQuery = $state("");
  let searchDebounce = $state(null);
  let searchResults = $state([]);
  let searchPage = $state(1);
  let searchTotal = $state(0);
  let isSearching = $state(false);

  // O endpoint de busca devolve **uma linha por mensagem casada**, então a
  // mesma conversa aparece repetida (achado 14, no SQL). Como a lista usa
  // `{#each}` com key, ids repetidos derrubam a tela inteira com
  // `each_key_duplicate`. Deduplicar aqui deixa a lista coerente enquanto o
  // backend não é corrigido — e vira no-op quando for.
  let listaExibida = $derived.by(() => {
    const base = searchQuery.trim() ? searchResults : conversas;
    const vistos = new Set();
    return base.filter(c => {
      if (vistos.has(c.id)) return false;
      vistos.add(c.id);
      return true;
    });
  });

  // calendário
  let calendarData = $state({});
  let currentMonth = $state(new Date());
  let selectedDate = $state("");

  // sessão
  onMount(async () => {
    if (!restaurarSessao()) {
      error = "Sessão não encontrada. Faça login novamente.";
      return;
    }
    await loadConversas();
    await loadCalendar();
  });

  async function loadConversas(resetPage = true) {
    if (resetPage) page = 1;
    // Cliques rápidos em dias diferentes: só a resposta do último pedido vale.
    const pedido = ++ultimoPedido;
    loading = true;
    error = null;
    try {
      // Dia escolhido no calendário: from = to = o dia (inclusivo no backend).
      const filtroDia = selectedDate ? { from: selectedDate, to: selectedDate } : {};
      const res = await listConversas(comFuso({ page, per_page: perPage, ...filtroDia }));
      if (pedido !== ultimoPedido) return;
      conversas = res.items;
      total = res.total;
      totalPages = res.total_pages;
      carregou = true;
    } catch (err) {
      if (pedido !== ultimoPedido) return;
      error = err instanceof ApiError ? err.message : "Falha ao carregar conversas";
      if (err instanceof ApiError && err.status === 401) sessaoExpirada = true;
    } finally {
      if (pedido === ultimoPedido) loading = false;
    }
  }

  async function loadCalendar() {
    const year = currentMonth.getFullYear();
    const month = currentMonth.getMonth();
    const firstDay = diaLocal(new Date(year, month, 1));
    const lastDay = diaLocal(new Date(year, month + 1, 0));
    try {
      const cal = await getCalendar(comFuso({ from: firstDay, to: lastDay }));
      calendarData = cal;
    } catch (err) {
      console.warn("[historico] falha ao carregar calendário:", err);
    }
  }

  // #1147 (rodada HD): a busca recebe o dia do calendário (D-HD-1) e traz as
  // páginas seguintes com "Mostrar mais" (D-HD-2), de 20 em 20.
  const POR_BUSCA = 20;
  let ultimaBusca = 0;
  async function buscar(pagina = 1) {
    const termo = searchQuery.trim();
    if (!termo) {
      searchResults = [];
      searchTotal = 0;
      isSearching = false;
      return;
    }
    const pedido = ++ultimaBusca;
    isSearching = true;
    try {
      const filtroDia = selectedDate ? { from: selectedDate, to: selectedDate } : {};
      const res = await searchConversas(comFuso({ q: termo, page: pagina, per_page: POR_BUSCA, ...filtroDia }));
      if (pedido !== ultimaBusca) return;
      searchResults = pagina === 1 ? res.items : [...searchResults, ...res.items];
      searchTotal = res.total;
      searchPage = pagina;
    } catch (err) {
      if (pedido !== ultimaBusca) return;
      console.warn("[historico] erro na busca:", err);
      if (pagina === 1) searchResults = [];
    } finally {
      if (pedido === ultimaBusca) isSearching = false;
    }
  }

  function debouncedSearch() {
    if (searchDebounce) clearTimeout(searchDebounce);
    searchDebounce = setTimeout(() => buscar(1), 300);
  }

  function handleSearchInput() {
    debouncedSearch();
  }

  // Clicar no dia filtra a lista (e a busca, se houver); clicar de novo no
  // mesmo dia volta a todas.
  function onCalendarSelect(date) {
    selectedDate = date === selectedDate ? "" : date;
    if (searchQuery.trim()) buscar(1);
    loadConversas();
  }

  function limparDia() {
    selectedDate = "";
    if (searchQuery.trim()) buscar(1);
    loadConversas();
  }

  const mensagemVazia = $derived(
    selectedDate
      ? searchQuery.trim()
        ? `Nenhuma conversa salva em ${formatarDia(selectedDate)} casa com a busca.`
        : `Nenhuma conversa salva em ${formatarDia(selectedDate)}.`
      : "Nenhuma conversa encontrada.",
  );

  function handleMonthChange(m) {
    currentMonth = m;
    loadCalendar();
  }

  async function handleDelete(id) {
    if (!confirm("Tem certeza que deseja excluir esta conversa?")) return;
    try {
      await deleteConversa(id);
      await loadConversas();
      await loadCalendar();
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Falha ao excluir";
    }
  }

  // #1128 (HC-01): "Ver conversa" abre a conversa salva no Assistente, para
  // ler e continuar (as perguntas novas entram na mesma conversa).
  function abrirConversa(id) {
    if (!/^\d+$/.test(String(id ?? ""))) return;
    router.navigate(`/chat/censo?conversa=${id}`);
  }

  // baixa o .md devolvido pela API. O `revokeObjectURL` vai num setTimeout:
  // revogar no mesmo tick pode cancelar o download antes de ele começar.
  function salvarMarkdown({ blob, filename }) {
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = filename || `conversas-${new Date().toISOString().split("T")[0]}.md`;
    document.body.appendChild(a);
    a.click();
    a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  function exportSelected(ids) {
    // o fuso vai sempre: as datas do arquivo saem na hora de quem exporta
    exportConversas(comFuso({ ids }))
      .then(salvarMarkdown)
      .catch(err => {
        error = "Falha ao exportar: " + err.message;
      });
  }

  // "Todas" segue o recorte da tela: com busca, as que casam com ela (todas,
  // não só as mostradas); com um dia escolhido, as daquele dia; com os dois,
  // as do dia que casam (#1147).
  function exportAll() {
    const termo = searchQuery.trim();
    const recorte = {
      ...(termo ? { q: termo } : {}),
      ...(selectedDate ? { from: selectedDate, to: selectedDate } : {}),
    };
    exportConversas(comFuso({ all: true, ...recorte }))
      .then(salvarMarkdown)
      .catch(err => {
        error = "Falha ao exportar: " + err.message;
      });
  }

  function goToPage(newPage) {
    if (newPage >= 1 && newPage <= totalPages) {
      page = newPage;
      loadConversas(false);
    }
  }
</script>

<div class="flex flex-col h-full">
  <header class="mb-6">
    <div class="flex items-center justify-between flex-wrap gap-3">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Histórico de Conversas</h1>
        <p class="text-sm text-gray-600 mt-1">
          Gerencie suas conversas salvas com o Assistente do Censo. Busque por texto,
          filtre por dia no calendário e exporte em Markdown.
        </p>
      </div>
    </div>
  </header>

  {#if error}
    <div class="mb-4 bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-3 flex items-center justify-between">
      <span>{error}</span>
      <button onclick={() => (error = null)} class="text-red-500 hover:text-red-700 font-bold text-lg leading-none" aria-label="Fechar erro">×</button>
    </div>
  {/if}

  {#if sessaoExpirada}
    <div class="mb-4 bg-amber-50 border border-amber-200 text-amber-800 text-sm rounded-md p-3 flex items-center justify-between gap-3">
      <span>Sua sessão expirou. <a href="/gestor" class="underline font-medium">Entre novamente</a>.</span>
      <button onclick={() => (sessaoExpirada = false)} class="text-amber-600 hover:text-amber-800 font-bold text-lg leading-none" aria-label="Fechar aviso">×</button>
    </div>
  {/if}

  <div class="flex flex-col lg:flex-row gap-6 min-h-[500px] h-full">
    <aside class="lg:w-72 flex-shrink-0 h-full" data-tour="historico-calendario">
      <ChatCalendar
        diasComConversa={calendarData}
        selectedDate={selectedDate}
        onSelect={onCalendarSelect}
        currentMonth={currentMonth}
        onMonthChange={handleMonthChange}
      />
    </aside>

    <div class="flex-1 flex flex-col min-h-0" data-tour={carregou ? "historico-conversas" : undefined}>
      <div class="mb-4">
        <label class="block">
          <span class="sr-only">Buscar nas conversas salvas</span>
          <input
            type="text"
            bind:value={searchQuery}
            placeholder="Buscar por texto nas conversas salvas..."
            class="w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
            oninput={handleSearchInput}
          />
          {#if isSearching}
            <p class="text-xs text-gray-500 mt-1">Buscando...</p>
          {:else if searchQuery.trim() && searchTotal}
            <p class="text-xs text-gray-600 mt-1" data-testid="historico-busca-total">
              {searchTotal === 1 ? "1 conversa casa" : `${searchTotal} conversas casam`} com a busca{searchResults.length < searchTotal ? `; mostrando ${searchResults.length}` : ""}.
            </p>
          {/if}
        </label>
      </div>

        <!-- A busca preenchia `searchResults`, mas o template sempre passava
             `conversas` para a lista: o resultado era buscado no servidor e
             descartado, e a busca não filtrava nada na tela. Agora a lista
             recebe `listaExibida`, que escolhe entre os dois e ainda
             deduplica os ids repetidos que a busca devolve.
             Há um único campo de busca, o desta página: a lista tinha um
             segundo, ligado ao mesmo texto, que fazia a mesma busca. Os
             handlers de exportar/excluir também eram stubs vazios na lista. -->
        {#if selectedDate}
          <div
            class="mb-3 flex items-center justify-between gap-2 rounded-md bg-blue-50 border border-blue-100 px-3 py-2 text-sm text-blue-900"
            role="status"
            data-testid="historico-filtro-dia"
          >
            <span>{searchQuery.trim() ? "Mostrando as que casam com a busca, salvas em" : "Mostrando as conversas salvas em"} <strong>{formatarDia(selectedDate)}</strong>.</span>
            <button type="button" onclick={limparDia} class="text-blue-700 font-medium hover:underline">Ver todas</button>
          </div>
        {/if}
        <ChatConversaList
          {mensagemVazia}
          rotuloExportarTodas={searchQuery.trim()
            ? "Exportar as da busca (.md)"
            : selectedDate
              ? "Exportar as do dia (.md)"
              : "Exportar todas (.md)"}
          conversas={listaExibida}
          {loading}
          {selectedDate}
          onExportSelected={ids => exportSelected(ids)}
          onExportAll={exportAll}
          onExportOne={id => exportSelected([id])}
          onDelete={handleDelete}
          onOpen={abrirConversa}
        />
      {#if searchQuery.trim() && searchResults.length < searchTotal}
        <div class="mt-3 flex justify-center">
          <button type="button" onclick={() => buscar(searchPage + 1)} disabled={isSearching} data-testid="historico-mostrar-mais"
            class="px-3 py-1.5 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 disabled:opacity-50">Mostrar mais</button>
        </div>
      {/if}
      <!-- A paginação é da lista completa (ou do dia); com busca ativa a tela
           mostra os resultados da busca, e paginar por baixo não muda nada. -->
      {#if totalPages > 1 && !searchQuery.trim()}
    <nav class="mt-4 flex items-center justify-center gap-2" aria-label="Paginação">
      <button onclick={() => goToPage(page - 1)} disabled={page === 1} class="px-3 py-1.5 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 disabled:opacity-50">Anterior</button>
      <span class="px-3 text-sm text-gray-600">Página {page} de {totalPages} ({total} conversas)</span>
      <button onclick={() => goToPage(page + 1)} disabled={page === totalPages} class="px-3 py-1.5 bg-gray-100 text-gray-700 text-sm font-medium rounded-md hover:bg-gray-200 disabled:opacity-50">Próxima</button>
    </nav>
  {/if}
</div>
</div>
</div>