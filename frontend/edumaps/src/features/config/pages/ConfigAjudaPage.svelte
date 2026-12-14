<!-- src/features/config/pages/ConfigAjudaPage.svelte -->
<script>
  // #887: a ajuda do Painel de Configuração, item a item, só para
  // administradores. O texto vem de GET /api/admin/config/ajuda (a mesma
  // guarda das outras rotas do painel). Abre pelo botão "Ajuda" do painel e
  // pelo link "Ajuda deste item" do editor (/config/ajuda#<chave>).
  import { onMount, tick } from "svelte";
  import { getConfigAjuda } from "../api/configApi.js";
  import { fetchMe } from "@/features/gestor/api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);
  let ajuda = $state(null);
  let busca = $state("");

  const TIPOS = {
    text: "texto",
    number: "número",
    boolean: "liga/desliga",
    select: "escolha",
    multiselect: "várias escolhas",
    secret: "segredo (cifrado)",
  };

  const norm = (s) =>
    (s ?? "")
      .toString()
      .toLowerCase()
      .normalize("NFD")
      .replace(/\p{Mn}/gu, "");

  // Uma categoria vira uma lista de blocos: grupos (com folhas) e folhas soltas.
  const blocos = (cat) => {
    const soltas = cat.children.filter((n) => !n.children);
    const grupos = cat.children.filter((n) => n.children);
    return [...(soltas.length ? [{ key: `${cat.key}__itens`, label: null, intro: null, children: soltas }] : []), ...grupos];
  };

  const casa = (f, termo) =>
    !termo ||
    [f.label, f.key, f.description, f.ajuda?.o_que, f.ajuda?.quando, f.ajuda?.cuidado].some((t) => norm(t).includes(termo));

  let termo = $derived(norm(busca.trim()));
  let categorias = $derived(
    (ajuda?.categories ?? [])
      .map((c) => ({
        ...c,
        blocos: blocos(c)
          .map((b) => ({ ...b, children: b.children.filter((f) => casa(f, termo)) }))
          .filter((b) => b.children.length),
      }))
      .filter((c) => !termo || c.blocos.length),
  );
  let total = $derived(categorias.reduce((n, c) => n + c.blocos.reduce((m, b) => m + b.children.length, 0), 0));

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semPermissao = false;
    try {
      const me = await fetchMe();
      if (me.access_role !== "admin") {
        semPermissao = true;
        return;
      }
      ajuda = await getConfigAjuda();
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível carregar a ajuda.";
    } finally {
      carregando = false;
    }
    await irParaAncora();
  }

  // /config/ajuda#<chave>: rola até o item e o destaca.
  async function irParaAncora() {
    const alvo = decodeURIComponent(window.location.hash.replace(/^#/, ""));
    if (!alvo || !ajuda) return;
    await tick();
    const el = document.getElementById(alvo);
    if (el) {
      el.scrollIntoView?.({ block: "start" });
      el.focus?.({ preventScroll: true });
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-6 max-w-4xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Ajuda do Painel de Configuração</h1>
      <p class="text-sm text-gray-600 mt-1">
        O que cada item faz, quando mexer, o padrão e os cuidados. Só para a administração da instalação.
      </p>
    </div>
    <a href="/config" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Configurações</a>
  </header>

  {#if carregando}
    <p class="text-gray-500">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre como administrador." />
  {:else if semPermissao}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">Acesso restrito a administradores da instalação.</div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else}
    <section class="rounded-md border border-indigo-100 bg-indigo-50 text-indigo-900 text-sm p-4 space-y-1">
      <p><strong>Como usar o painel.</strong> Escolha um item na árvore, digite o valor, use <em>Validar</em> para conferir sem gravar e <em>Salvar</em> para aplicar. A mudança vale na hora, sem reiniciar nada.</p>
      <p><strong>Segredos</strong> (chaves, tokens e senhas) ficam cifrados e nunca são mostrados de volta: o painel só diz se estão definidos. Para trocar, grave o novo valor.</p>
      <p>Itens com o selo <strong>Em breve</strong> aparecem, mas ainda não têm efeito.</p>
    </section>

    <div class="flex flex-wrap items-center gap-3">
      <label class="flex-1 min-w-60">
        <span class="sr-only">Buscar na ajuda</span>
        <input
          type="search"
          bind:value={busca}
          placeholder="Buscar um item (ex.: SMTP, chave, prazo)"
          class="w-full px-3 py-2 border border-gray-300 rounded-md text-sm"
        />
      </label>
      {#if termo}
        <span class="text-sm text-gray-600" aria-live="polite">{total} {total === 1 ? "item" : "itens"}</span>
      {/if}
    </div>

    {#if !termo}
      <nav aria-label="Categorias da ajuda" class="flex flex-wrap gap-2 text-sm">
        {#each categorias as c (c.key)}
          <a href={`#cat-${c.key}`} class="px-3 py-1 rounded-full border border-gray-300 text-gray-700 hover:bg-gray-100">{c.label}</a>
        {/each}
      </nav>
    {/if}

    {#if termo && !total}
      <p class="text-gray-500">Nenhum item com “{busca}”.</p>
    {/if}

    {#each categorias as c (c.key)}
      <section id={`cat-${c.key}`} aria-labelledby={`h-${c.key}`} class="space-y-4">
        <div>
          <h2 id={`h-${c.key}`} class="text-xl font-bold text-gray-900">{c.label}</h2>
          {#if c.intro}<p class="text-sm text-gray-600 mt-1">{c.intro}</p>{/if}
        </div>
        {#each c.blocos as b (b.key)}
          <div class="space-y-3">
            {#if b.label}
              <div>
                <h3 class="font-semibold text-gray-800">{b.label}</h3>
                {#if b.intro}<p class="text-sm text-gray-600">{b.intro}</p>{/if}
              </div>
            {/if}
            {#each b.children as f (f.key)}
              <article
                id={f.key}
                tabindex="-1"
                aria-label={f.label}
                class="rounded-lg border border-gray-200 bg-white p-4 space-y-2 target:ring-2 target:ring-indigo-400 focus:outline-none focus:ring-2 focus:ring-indigo-400"
              >
                <header class="flex flex-wrap items-baseline gap-2">
                  <h4 class="font-semibold text-gray-900">{f.label}</h4>
                  <span class="text-xs text-gray-500">{TIPOS[f.type] ?? f.type}</span>
                  {#if !f.enabled}
                    <span class="text-xs px-2 py-0.5 rounded-full bg-gray-100 text-gray-600">Em breve</span>
                  {/if}
                  <code class="text-xs text-gray-400 ml-auto">{f.key}</code>
                </header>
                <dl class="text-sm space-y-1">
                  <div><dt class="inline font-medium text-gray-700">O que faz: </dt><dd class="inline text-gray-800">{f.ajuda?.o_que}</dd></div>
                  <div><dt class="inline font-medium text-gray-700">Quando mexer: </dt><dd class="inline text-gray-800">{f.ajuda?.quando}</dd></div>
                  {#if f.ajuda?.padrao}
                    <div><dt class="inline font-medium text-gray-700">Padrão: </dt><dd class="inline text-gray-800">{f.ajuda.padrao}</dd></div>
                  {/if}
                  {#if f.options?.length}
                    <div><dt class="inline font-medium text-gray-700">Opções: </dt><dd class="inline text-gray-800">{f.options.join(", ")}</dd></div>
                  {/if}
                  {#if f.example && f.type !== "secret"}
                    <div><dt class="inline font-medium text-gray-700">Exemplo: </dt><dd class="inline text-gray-800"><code>{f.example}</code></dd></div>
                  {/if}
                  {#if f.ajuda?.cuidado}
                    <div class="rounded bg-amber-50 border border-amber-100 px-2 py-1">
                      <dt class="inline font-medium text-amber-900">Cuidado: </dt><dd class="inline text-amber-900">{f.ajuda.cuidado}</dd>
                    </div>
                  {/if}
                </dl>
              </article>
            {/each}
          </div>
        {/each}
      </section>
    {/each}
  {/if}
</div>
