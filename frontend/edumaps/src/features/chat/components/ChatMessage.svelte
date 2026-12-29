<!-- src/features/chat/components/ChatMessage.svelte -->
<script>
  /**
   * @param {'user'|'assistant'} role
   * @param {string} content
   * @param {{ sql?: string, resultado?: object, origem?: string[], linhas?: number, colunas?: number, chart?: object, timestamp?: string,
   *   consultas?: {sql: string, linhas: number, origem: string[]}[], redacao?: string, numeros_sem_fonte?: string[] }} [meta]
   */
  // #1095 (rodada AC): todas as consultas da resposta (não só a última), o
  // aviso dos números que não aparecem em nenhum resultado e, quando o modelo
  // não redige, o aviso e a tabela do resultado no lugar do balão vazio.
  // Resposta do assistente em markdown seguro (TextoMarkdown, sem {@html});
  // o gráfico (`meta.chart`, spec estilo Plotly do R) é desenhado com os
  // wrappers Carbon quando reconhecível — senão é ignorado (#224).
  import TextoMarkdown from "@/features/inscricao/components/TextoMarkdown.svelte";
  import ChatGrafico from "./ChatGrafico.svelte";
  import { graficoDoChat } from "../utils/chatGrafico.js";

  let { role, content, meta = {} } = $props();

  const isUser = $derived(role === "user");
  const semRedacao = $derived(!isUser && meta?.redacao === "vazia");
  const soltos = $derived(isUser ? [] : (meta?.numeros_sem_fonte ?? []).filter(Boolean));
  const consultas = $derived(isUser ? [] : (meta?.consultas ?? []).filter((c) => c?.sql));
  // a tabela do resultado quando o modelo não redigiu (até 15 linhas)
  const tabela = $derived.by(() => {
    const r = meta?.resultado;
    if (!semRedacao || !Array.isArray(r) || !r.length || typeof r[0] !== "object") return null;
    const colunas = Object.keys(r[0]);
    return { colunas, linhas: r.slice(0, 15), total: r.length };
  });
  const fmt = (v) => (typeof v === "number" ? v.toLocaleString("pt-BR") : (v ?? "—"));
  const grafico = $derived(isUser ? null : graficoDoChat(meta?.chart));

  const hora = $derived.by(() => {
    if (!meta.timestamp) return "";
    const d = new Date(meta.timestamp);
    if (Number.isNaN(d.getTime())) return "";
    return d.toLocaleTimeString("pt-BR", {
      hour: "2-digit",
      minute: "2-digit",
      second: "2-digit",
    });
  });
</script>

<div class="flex gap-3 mb-4 {isUser ? 'flex-row-reverse' : ''}">
  <div class="flex items-center gap-2 w-10 shrink-0" aria-hidden="true">
    <div
      class="w-8 h-8 rounded-full flex items-center justify-center text-xs font-medium text-white
        {isUser ? 'bg-blue-600' : 'bg-emerald-600'}"
    >
      {isUser ? 'U' : 'A'}
    </div>
  </div>

  <div
    class="max-w-[70%] min-w-0 rounded-2xl px-4 py-3 {grafico ? 'w-full' : ''}
      {isUser
        ? 'bg-blue-600 text-white rounded-br-none shadow-sm'
        : 'bg-gray-100 text-gray-900 rounded-bl-none shadow-sm'}"
  >
    {#if isUser}
      <div class="text-sm whitespace-pre-wrap break-words">
        {content}
      </div>
    {:else if semRedacao}
      <div class="text-sm space-y-2" data-testid="chat-sem-redacao">
        <p>O modelo não redigiu a resposta. Os números que a consulta trouxe estão abaixo.</p>
        {#if tabela}
          <div class="overflow-x-auto">
            <table class="text-xs border-collapse" data-testid="chat-tabela-resultado">
              <thead>
                <tr>{#each tabela.colunas as c (c)}<th class="px-2 py-1 text-left font-semibold border-b border-gray-300">{c}</th>{/each}</tr>
              </thead>
              <tbody>
                {#each tabela.linhas as l, i (i)}
                  <tr>{#each tabela.colunas as c (c)}<td class="px-2 py-1 border-b border-gray-200 tabular-nums">{fmt(l[c])}</td>{/each}</tr>
                {/each}
              </tbody>
            </table>
            {#if tabela.total > tabela.linhas.length}
              <p class="mt-1 text-xs text-gray-600">Mostrando {tabela.linhas.length} de {tabela.total} linhas.</p>
            {/if}
          </div>
        {/if}
      </div>
    {:else}
      <div class="text-sm break-words space-y-2" data-testid="chat-resposta">
        <TextoMarkdown texto={content} />
      </div>
      {#if meta.redacao === "resumo"}
        <p class="mt-1 text-xs text-gray-600" data-testid="chat-redacao-resumo">
          O modelo não redigiu; este texto resume o resultado da consulta.
        </p>
      {/if}
    {/if}

    {#if soltos.length}
      <div class="mt-3 rounded-md border border-amber-300 bg-amber-50 px-3 py-2 text-xs text-amber-900" role="note" data-testid="chat-numeros-sem-fonte">
        {soltos.length === 1 ? "Este número não aparece" : "Estes números não aparecem"} nos resultados das consultas:
        <strong>{soltos.join("; ")}</strong>. Confira no painel antes de usar.
      </div>
    {/if}

    {#if grafico}
      <ChatGrafico spec={grafico} />
    {/if}

    {#if consultas.length > 1}
      <details class="mt-3 text-xs" data-testid="chat-consultas">
        <summary class="cursor-pointer opacity-70 hover:opacity-100">
          Ver as {consultas.length} consultas executadas
        </summary>
        <ol class="mt-2 space-y-2 list-decimal pl-5">
          {#each consultas as c, i (i)}
            <li>
              <span class="opacity-70">{c.linhas ?? 0} linha{c.linhas === 1 ? '' : 's'}</span>
              <pre class="mt-1 p-2 bg-gray-800 text-green-300 rounded overflow-x-auto whitespace-pre-wrap">{c.sql}</pre>
            </li>
          {/each}
        </ol>
      </details>
    {:else if meta.sql}
      <details class="mt-3 text-xs">
        <summary class="cursor-pointer opacity-70 hover:opacity-100">
          Ver SQL executado
        </summary>
        <pre class="mt-2 p-2 bg-gray-800 text-green-300 rounded overflow-x-auto whitespace-pre-wrap">{meta.sql}</pre>
      </details>
    {/if}

    {#if meta.resultado}
      <details class="mt-3 text-xs">
        <summary class="cursor-pointer opacity-70 hover:opacity-100">
          Ver resultado ({meta.linhas ?? 0} linha{meta.linhas === 1 ? '' : 's'})
        </summary>
        <pre class="mt-2 p-2 bg-gray-800 text-green-300 rounded overflow-x-auto whitespace-pre-wrap text-xs">{JSON.stringify(meta.resultado, null, 2)}</pre>
      </details>
    {/if}

    {#if meta.origem && meta.origem.length}
      <div class="mt-2 text-xs opacity-60">
        Tabelas: {meta.origem.join(", ")}
      </div>
    {/if}

    {#if !isUser && meta.llm}
      <!-- #818 (DW-01): quem respondeu e a referência para conferir -->
      <div class="mt-1 text-xs opacity-60" data-testid="chat-llm">
        Respondido por {meta.llm.model} ({meta.llm.local ? "modelo local" : "modelo remoto"})
      </div>
      <p class="mt-1 text-xs text-gray-600" data-testid="chat-nota-painel">
        A resposta é gerada por um modelo de linguagem e pode errar. Os números do painel
        {#if meta.cod_inep}<a class="underline" href={`/escola/panel?inep=${meta.cod_inep}`}>da escola</a>{:else}da escola{/if}
        e do painel da rede são a referência: confira lá.
      </p>
    {/if}

    {#if hora}
      <div class="mt-2 text-[10px] opacity-50">{hora}</div>
    {/if}
  </div>
</div>
