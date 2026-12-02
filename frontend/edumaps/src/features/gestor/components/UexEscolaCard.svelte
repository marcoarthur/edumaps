<script>
  // src/features/gestor/components/UexEscolaCard.svelte
  //
  // #714 (épico #712): "A UEx da sua escola". O PDDE é pago à UEx (a
  // associação da escola) e o arquivo da CGU não traz o INEP: o EduMaps liga a
  // UEx à escola pelo nome, com uma confiança, e o gestor confirma ou corrige.
  // A palavra do gestor vale sobre a ligação automática.
  //
  // Só para o gestor da própria escola (401/403: o cartão não aparece).
  import { onMount } from "svelte";
  import { getUex, buscarUex, confirmarUex } from "../api/gestorPddeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let loading = $state(true);
  let canView = $state(false);
  let dados = $state(null);
  let error = $state(null);
  let salvando = $state(false);
  let buscando = $state(false);
  let q = $state("");
  let alternativas = $state([]);
  let corrigindo = $state(false);

  const CONFIANCA = {
    confirmada: { rotulo: "confirmada por você", cls: "bg-emerald-50 text-emerald-800 border-emerald-200" },
    fnde: { rotulo: "ligação pelo FNDE (PDDE Info)", cls: "bg-emerald-50 text-emerald-800 border-emerald-200" },
    alta: { rotulo: "ligação pelo nome: confiança alta", cls: "bg-sky-50 text-sky-800 border-sky-200" },
    media: { rotulo: "ligação pelo nome: confiança média", cls: "bg-sky-50 text-sky-800 border-sky-200" },
    baixa: { rotulo: "sugestão pelo nome: confiança baixa", cls: "bg-gray-50 text-gray-700 border-gray-200" },
  };
  const ACAO = {
    confirmou: "Confirmou a UEx",
    escolheu_outra: "Escolheu outra UEx",
    sem_uex: "Marcou que a escola não tem UEx",
  };

  const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
  const fmtValor = (v) => (v == null ? "—" : brl.format(v));
  const fmtCnpj = (c) =>
    c && c.length === 14
      ? `${c.slice(0, 2)}.${c.slice(2, 5)}.${c.slice(5, 8)}/${c.slice(8, 12)}-${c.slice(12)}`
      : (c ?? "");
  const fmtMes = (am) => (am && am.length === 6 ? `${am.slice(4)}/${am.slice(0, 4)}` : "");

  async function load() {
    loading = true;
    error = null;
    try {
      dados = await getUex(inep);
      canView = true;
    } catch (err) {
      dados = null;
      if (err instanceof ApiError && (err.status === 401 || err.status === 403)) canView = false;
      else {
        canView = true;
        error = err instanceof ApiError ? err.message : "Não foi possível carregar a UEx da escola.";
      }
    } finally {
      loading = false;
    }
  }

  async function salvar(body) {
    salvando = true;
    error = null;
    try {
      dados = await confirmarUex(inep, body);
      corrigindo = false;
      alternativas = [];
      q = "";
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível salvar.";
    } finally {
      salvando = false;
    }
  }

  async function buscar(event) {
    event?.preventDefault();
    buscando = true;
    try {
      const r = await buscarUex(inep, q.trim());
      alternativas = r.uex ?? [];
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível buscar as UEx.";
    } finally {
      buscando = false;
    }
  }

  function abrirCorrecao() {
    corrigindo = true;
    buscar();
  }

  onMount(() => {
    if (restaurarSessao()) load();
    else loading = false;
  });

  const atual = $derived(dados?.ligacao ?? null);
  const sugestao = $derived(dados?.sugestao ?? null);
</script>

{#if canView && !loading}
  <section id="uex" class="space-y-3 scroll-mt-4" data-tour="gestor-uex">
    <div>
      <h2 class="text-lg font-bold text-gray-900">A UEx da sua escola</h2>
      <p class="text-sm text-gray-600 mt-1">
        O PDDE é pago à Unidade Executora (UEx), a associação da escola. O EduMaps liga a UEx
        à escola pelo cadastro do FNDE (PDDE Info) e, quando o FNDE não traz a escola, pelo nome.
        O que você confirmar vale sobre os dois.
      </p>
    </div>

    {#if error}
      <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-3" role="alert">{error}</div>
    {/if}

    {#if dados && !dados.tem_pdde}
      <p class="text-sm text-gray-600">Ainda não há repasses do PDDE carregados para o município desta escola.</p>
    {:else if dados}
      <div class="bg-white border border-gray-200 rounded-lg p-4 space-y-3">
        {#if dados.sem_uex}
          <p class="text-sm text-gray-800">
            Você marcou que a escola <strong>não tem UEx</strong>
            {#if dados.confirmado_em}<span class="text-gray-500">(em {dados.confirmado_em})</span>{/if}.
          </p>
        {:else if atual}
          <div>
            <p class="font-medium text-gray-900">{atual.nome_uex}</p>
            <p class="text-sm text-gray-600">CNPJ {fmtCnpj(atual.cnpj_uex)}</p>
            <span class={`inline-block mt-2 text-xs border rounded px-2 py-0.5 ${CONFIANCA[atual.confianca]?.cls ?? ""}`}>
              {CONFIANCA[atual.confianca]?.rotulo ?? atual.confianca}{atual.confirmado_em ? ` em ${atual.confirmado_em}` : ""}
            </span>
            {#if atual.total != null}
              <p class="text-sm text-gray-700 mt-2">
                Recebeu {fmtValor(atual.total)} do PDDE de {fmtMes(atual.desde)} a {fmtMes(atual.ate)}.
              </p>
            {/if}
          </div>
        {:else}
          <p class="text-sm text-gray-700">Nenhuma UEx está ligada a esta escola.</p>
        {/if}

        {#if sugestao && !dados.sem_uex}
          <div class="border-t border-gray-100 pt-3">
            <p class="text-sm text-gray-700">
              {atual ? "Outra UEx parecida com o nome da escola:" : "Sugestão pelo nome da escola:"}
            </p>
            <p class="font-medium text-gray-900">{sugestao.nome_uex}</p>
            <p class="text-sm text-gray-600">
              CNPJ {fmtCnpj(sugestao.cnpj_uex)} · {CONFIANCA[sugestao.confianca]?.rotulo ?? sugestao.confianca}
              {#if sugestao.total != null} · recebeu {fmtValor(sugestao.total)}{/if}
            </p>
          </div>
        {/if}

        <div class="flex flex-wrap gap-2 pt-1">
          {#if (atual && atual.origem !== "gestor") || (!atual && sugestao)}
            <button
              type="button"
              class="px-3 py-1.5 bg-emerald-600 text-white text-sm rounded-md hover:bg-emerald-700 disabled:opacity-50"
              disabled={salvando}
              onclick={() => salvar({ cnpj_uex: (atual ?? sugestao).cnpj_uex })}
            >
              Confirmar {atual ? "esta UEx" : "a sugestão"}
            </button>
          {/if}
          <button
            type="button"
            class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50"
            disabled={salvando}
            onclick={abrirCorrecao}
          >
            {atual || sugestao ? "Não é esta" : "Escolher a UEx"}
          </button>
          {#if !dados.sem_uex}
            <button
              type="button"
              class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50"
              disabled={salvando}
              onclick={() => salvar({ sem_uex: true })}
            >
              Minha escola não tem UEx
            </button>
          {/if}
        </div>

        {#if corrigindo}
          <div class="border-t border-gray-100 pt-3 space-y-2">
            <form class="flex gap-2" onsubmit={buscar}>
              <label class="sr-only" for="uex-busca">Buscar UEx do município por nome ou CNPJ</label>
              <input
                id="uex-busca"
                class="flex-1 border border-gray-300 rounded-md px-2 py-1 text-sm"
                placeholder="Nome ou CNPJ da UEx"
                bind:value={q}
              />
              <button type="submit" class="px-3 py-1 bg-gray-200 text-sm rounded-md" disabled={buscando}>Buscar</button>
            </form>
            {#if alternativas.length === 0 && !buscando}
              <p class="text-sm text-gray-500">Nenhuma UEx do município com esse nome ou CNPJ.</p>
            {/if}
            <ul class="divide-y divide-gray-100">
              {#each alternativas as a (a.cnpj_uex)}
                <li class="py-2 flex items-center justify-between gap-3">
                  <div class="min-w-0">
                    <p class="text-sm font-medium text-gray-900 truncate">{a.nome_uex}</p>
                    <p class="text-xs text-gray-600">
                      CNPJ {fmtCnpj(a.cnpj_uex)} · {fmtValor(a.total)}
                      {#if a.fnde_para && String(a.fnde_para) !== String(inep)} · ligada pelo FNDE a outra escola{:else if a.sugerida_para && String(a.sugerida_para) !== String(inep)} · ligada pelo nome a outra escola{/if}
                    </p>
                  </div>
                  <button
                    type="button"
                    class="shrink-0 px-2 py-1 bg-emerald-600 text-white text-xs rounded-md disabled:opacity-50"
                    disabled={salvando}
                    onclick={() => salvar({ cnpj_uex: a.cnpj_uex })}
                  >
                    É esta
                  </button>
                </li>
              {/each}
            </ul>
          </div>
        {/if}
      </div>

      {#if dados.auditoria?.length}
        <details class="text-sm text-gray-700">
          <summary class="cursor-pointer">Histórico das alterações</summary>
          <ul class="mt-2 space-y-1">
            {#each dados.auditoria as h, i (i)}
              <li>
                {h.em} · {ACAO[h.acao] ?? h.acao}{#if h.cnpj_novo}: {fmtCnpj(h.cnpj_novo)}{/if}{#if h.cnpj_anterior} (antes: {fmtCnpj(h.cnpj_anterior)}){/if}
              </li>
            {/each}
          </ul>
        </details>
      {/if}
      <p class="text-xs text-gray-500">Método {dados.versao}. Fonte: CGU, Portal da Transparência (transferências mensais).</p>
    {/if}
  </section>
{/if}
