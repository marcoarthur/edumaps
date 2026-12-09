<!-- src/features/inscricao/components/TextoMarkdown.svelte -->
<script>
  // Renderiza o "markdown simples" do consentimento (issue #214) com elementos
  // próprios — nunca com {@html}. Usado no termo da inscrição, na página de
  // privacidade e na pré-visualização do admin; também nas respostas do
  // Assistente do Censo e nos relatórios (com as tabelas).
  import { markdownSimples } from "../utils/markdownSimples.js";

  /** @type {{texto?: string|null}} */
  let { texto = "" } = $props();

  const blocos = $derived(markdownSimples(texto));
  const alinhar = (a, padrao) => ({ center: "text-center", right: "text-right", left: "text-left" })[a ?? padrao];
</script>

{#snippet linha(trechos)}
  {#each trechos as t, i (i)}
    {#if t.negrito}<strong>{t.texto}</strong>{:else}{t.texto}{/if}
  {/each}
{/snippet}

{#each blocos as b, i (i)}
  {#if b.tipo === "h"}
    <p class="font-semibold text-gray-900">{@render linha(b.trechos)}</p>
  {:else if b.tipo === "p"}
    <p>{@render linha(b.trechos)}</p>
  {:else if b.tipo === "ul"}
    <ul class="list-disc pl-5 space-y-0.5">
      {#each b.itens as item, j (j)}<li>{@render linha(item)}</li>{/each}
    </ul>
  {:else if b.tipo === "table"}
    <!-- tabelas GFM (o Assistente do Censo responde com elas) -->
    <div class="overflow-x-auto" data-testid="md-tabela">
      <table class="text-sm border-collapse">
        <thead>
          <tr class="border-b border-gray-300">
            {#each b.cabecalho as c, k (k)}
              <th scope="col" class="px-2 py-1 font-semibold text-gray-900 {alinhar(b.alinhamentos[k], 'left')}">{@render linha(c)}</th>
            {/each}
          </tr>
        </thead>
        <tbody>
          {#each b.linhas as l, j (j)}
            <tr class="border-b border-gray-200 last:border-0">
              {#each l as c, k (k)}<td class="px-2 py-1 align-top {alinhar(b.alinhamentos[k], 'left')}">{@render linha(c)}</td>{/each}
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
  {:else}
    <ol class="list-decimal pl-5 space-y-0.5">
      {#each b.itens as item, j (j)}<li>{@render linha(item)}</li>{/each}
    </ol>
  {/if}
{/each}
