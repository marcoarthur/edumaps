<!-- src/features/gestor/pages/GestorPesquisasPage.svelte -->
<script>
  // Lista de pesquisas da escola do gestor logado: status, perguntas, gestor
  // responsável e ações por estado (rascunho: continuar/excluir). A escola vem
  // da sessão (/me), não da URL; sem sessão, mostra o login.
  import { onMount } from "svelte";
  import { listPesquisas, deletePesquisa, encerrarPesquisa, fetchMe, logoutGestor } from "../api/gestorPesquisasApi.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken, clearSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { STATUS_LABELS } from "../constants/pesquisas.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";

  let inep = $state(null);
  let gestor = $state(null);
  let data = $state([]);
  let loading = $state(true);
  let error = $state(null);
  let deleting = $state(null);
  let precisaLogin = $state(false);
  // #1171: a confirmação de encerrar fica na própria linha
  let confirmando = $state(null);
  let encerrando = $state(null);

  async function load() {
    loading = true;
    error = null;
    precisaLogin = false;
    try {
      gestor = await fetchMe();
      inep = gestor.cod_inep;
      data = await listPesquisas(inep);
    } catch (err) {
      data = [];
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else
        error =
          err instanceof ApiError
            ? err.message
            : "Erro ao carregar as pesquisas.";
    } finally {
      loading = false;
    }
  }

  async function remove(id) {
    if (!window.confirm("Excluir este rascunho? A ação não pode ser desfeita.")) return;
    deleting = id;
    try {
      await deletePesquisa(id);
      addToast("Rascunho excluído.", "success");
      load();
    } catch (err) {
      addToast(
        err instanceof ApiError ? err.message : "Não foi possível excluir.",
        "error",
      );
    } finally {
      deleting = null;
    }
  }

  async function encerrar(id) {
    encerrando = id;
    try {
      await encerrarPesquisa(id);
      addToast("Pesquisa encerrada. O link não recebe mais respostas.", "success");
      confirmando = null;
      await load();
    } catch (err) {
      addToast(
        err instanceof ApiError ? err.message : "Não foi possível encerrar.",
        "error",
      );
    } finally {
      encerrando = null;
    }
  }

  function dataBr(iso) {
    const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(iso ?? "");
    return m ? `${m[3]}/${m[2]}/${m[1]}` : "—";
  }

  async function sair() {
    try {
      await logoutGestor();
    } catch {
      // sessão já inválida no servidor — segue limpando localmente
    }
    clearSessaoToken();
    gestor = null;
    data = [];
    precisaLogin = true;
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await load();
  }

  async function copiarLink(s) {
    if (!s.token) return;
    const url = `${window.location.origin}/p/${s.token}`;
    try {
      await navigator.clipboard.writeText(url);
      addToast("Link de resposta copiado!", "success");
    } catch {
      addToast("Não foi possível copiar o link.", "error");
    }
  }

  const statusBadge = {
    rascunho: "bg-amber-100 text-amber-800",
    publicada: "bg-green-100 text-green-800",
    arquivada: "bg-gray-100 text-gray-600",
  };

  function dataHora(iso) {
    if (!iso) return "—";
    const d = new Date(iso.replace(" ", "T"));
    if (Number.isNaN(d.getTime())) return iso;
    return d.toLocaleDateString("pt-BR") + " " + d.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" });
  }

  onMount(() => {
    restaurarSessao();
    load();
  });
</script>

<div class="space-y-6">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Pesquisas da comunidade</h1>
      <p class="text-sm text-gray-600 mt-1">
        Monte pesquisas rápidas para pais, alunos e professores {inep ? `· escola ${inep}` : ""}.
      </p>
    </div>
    <div class="flex items-center gap-2">
      <a
        href="/gestor/painel?inep={inep}"
        class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300 transition-colors"
      >
        ← Painel do gestor
      </a>
      <a
        href="/gestor/pesquisas/nova?inep={inep}"
        data-tour="pesq-nova"
        class="px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-semibold hover:bg-blue-700 transition-colors"
      >
        + Nova pesquisa
      </a>
    </div>
  </header>

  {#if gestor}
    <div class="flex items-center justify-between gap-3 rounded-md bg-blue-50 border border-blue-200 px-4 py-3">
      <p class="text-sm text-blue-900">
        Logado como <span class="font-semibold">{gestor.nome}</span>
        {gestor.cargo ? ` · ${gestor.cargo}` : ""}
      </p>
      <button
        type="button"
        onclick={sair}
        class="text-xs text-blue-700 hover:underline"
      >
        Sair
      </button>
    </div>
  {/if}

  {#if loading}
    <div class="text-center py-12">
      <p class="text-gray-500">Carregando pesquisas…</p>
    </div>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre para ver as pesquisas da sua escola." />
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">
      {error}
    </div>
  {:else if data.length === 0}
    <div class="rounded-card bg-white border border-gray-200 shadow-card p-10 text-center space-y-3" data-tour="pesq-conteudo">
      <p class="text-gray-500">Nenhuma pesquisa ainda para esta escola.</p>
      <a
        href="/gestor/pesquisas/nova?inep={inep}"
        class="inline-block px-5 py-2 rounded-md bg-blue-600 text-white text-sm font-semibold hover:bg-blue-700 transition-colors"
      >
        Criar a primeira pesquisa
      </a>
    </div>
  {:else}
    <ul class="space-y-3" data-tour="pesq-conteudo">
      {#each data as s (s.id)}
        <li class="rounded-card bg-white border border-gray-200 shadow-card p-4 flex flex-wrap items-center gap-3">
          <div class="flex-1 min-w-[220px]">
            <div class="flex items-center gap-2">
              <a
                href={s.status === "rascunho"
                  ? `/gestor/pesquisas/editar?id=${s.id}&inep=${inep}`
                  : `/gestor/pesquisas/editar?id=${s.id}&inep=${inep}`}
                class="text-base font-semibold text-gray-900 hover:text-blue-600"
              >
                {s.titulo}
              </a>
              <span class={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${statusBadge[s.status] ?? statusBadge.arquivada}`}>
                {STATUS_LABELS[s.status] ?? s.status}
              </span>
            </div>
            <p class="mt-1 text-xs text-gray-500">
              {s.n_perguntas} pergunta{s.n_perguntas === 1 ? "" : "s"} ·
              criada por {s.gestor?.nome} ·
              {#if s.status === "arquivada"}encerrada em {dataBr(s.updated_at)}{:else}atualizada {dataHora(s.updated_at)}{/if}
            </p>
            {#if s.status !== "rascunho"}
              <!-- #1171: quantos responderam, sem abrir o resultado -->
              <p class="mt-1 text-sm text-gray-800" data-testid="pesq-n-respostas">
                <span class="font-semibold">{s.n_respostas ?? 0}</span>
                {(s.n_respostas ?? 0) === 1 ? "resposta" : "respostas"}
              </p>
            {/if}
          </div>
          <div class="flex items-center gap-2">
            <a
              href={`/gestor/pesquisas/editar?id=${s.id}&inep=${inep}`}
              class="px-3 py-1.5 rounded-md bg-gray-100 text-gray-700 text-xs font-medium hover:bg-gray-200 transition-colors"
            >
              {s.status === "rascunho" ? "Continuar" : "Ver"}
            </a>
            {#if s.status === "rascunho"}
              <button
                type="button"
                onclick={() => remove(s.id)}
                disabled={deleting === s.id}
                class="px-3 py-1.5 rounded-md text-red-600 text-xs font-medium hover:bg-red-50 disabled:opacity-50 transition-colors"
              >
                {deleting === s.id ? "Excluindo…" : "Excluir"}
              </button>
            {:else if confirmando === s.id}
              <span class="text-xs text-gray-700" data-testid="pesq-encerrar-confirma">
                Encerrar de vez? O link para de aceitar respostas.
              </span>
              <button
                type="button"
                onclick={() => encerrar(s.id)}
                disabled={encerrando === s.id}
                class="px-3 py-1.5 rounded-md bg-red-600 text-white text-xs font-semibold hover:bg-red-700 disabled:opacity-50 transition-colors"
              >
                {encerrando === s.id ? "Encerrando…" : "Encerrar"}
              </button>
              <button
                type="button"
                onclick={() => (confirmando = null)}
                class="px-3 py-1.5 rounded-md bg-gray-100 text-gray-700 text-xs font-medium hover:bg-gray-200 transition-colors"
              >
                Cancelar
              </button>
            {:else}
              {#if s.status === "publicada"}
              <button
                type="button"
                onclick={() => copiarLink(s)}
                class="px-3 py-1.5 rounded-md bg-gray-100 text-gray-700 text-xs font-medium hover:bg-gray-200 transition-colors"
              >
                Copiar link
              </button>
              <button
                type="button"
                onclick={() => (confirmando = s.id)}
                class="px-3 py-1.5 rounded-md text-red-600 text-xs font-medium hover:bg-red-50 transition-colors"
              >
                Encerrar
              </button>
              {/if}
              <a
                href={`/gestor/pesquisas/resultados?pesquisa=${s.id}&inep=${inep}`}
                class="px-3 py-1.5 rounded-md bg-blue-600 text-white text-xs font-semibold hover:bg-blue-700 transition-colors"
              >
                Resultados
              </a>
            {/if}
          </div>
        </li>
      {/each}
    </ul>
  {/if}
</div>