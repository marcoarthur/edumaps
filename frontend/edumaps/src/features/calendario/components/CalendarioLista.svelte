<script>
  // src/features/calendario/components/CalendarioLista.svelte
  //
  // #1029: a lista do calendário, por semana. Os atrasados vêm à parte, no
  // alto (qualquer que seja a data). Cada item diz a situação em palavras e
  // leva à tela onde se age; a cor nunca é a única pista.
  import { ROTULO_SITUACAO, agruparPorSemana, quando } from "../utils/calendario.js";

  /** @type {{ atrasados?: any[], itens?: any[], vazio?: string }} */
  let { atrasados = [], itens = [], vazio = "Nada no período." } = $props();

  const semanas = $derived(agruparPorSemana(itens));

  const COR = {
    atrasado: "text-atencao",
    vence_em_breve: "text-atencao",
    feito: "text-emdia",
  };
</script>

{#snippet linha(i)}
  <li class="grid grid-cols-[6.5rem_1fr] gap-x-3 py-2 border-b border-regua last:border-b-0 sm:grid-cols-[7.5rem_1fr_auto]" data-testid="calendario-item" data-situacao={i.situacao} data-tipo={i.tipo}>
    <span class="text-sm tabular-nums text-gray-700">{quando(i)}</span>
    <span class="min-w-0">
      {#if i.link}
        <a href={i.link} class="text-tinta font-medium underline-offset-2 hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao rounded-sm">{i.titulo}</a>
      {:else}
        <span class="text-tinta font-medium">{i.titulo}</span>
      {/if}
      {#if i.detalhe}<span class="block text-sm text-gray-600">{i.detalhe}</span>{/if}
    </span>
    <span class="col-start-2 text-sm font-medium sm:col-start-auto sm:text-right {COR[i.situacao] ?? 'text-gray-600'}" data-testid="calendario-situacao">
      {ROTULO_SITUACAO[i.situacao] ?? i.situacao}
    </span>
  </li>
{/snippet}

{#if atrasados.length}
  <section aria-labelledby="cal-atrasados" class="mb-6" data-testid="calendario-atrasados">
    <h2 id="cal-atrasados" class="text-secao font-semibold text-tinta">Atrasados</h2>
    <ul class="mt-2">
      {#each atrasados as i (i.id)}{@render linha(i)}{/each}
    </ul>
  </section>
{/if}

{#if semanas.length}
  {#each semanas as s (s.segunda)}
    <section aria-labelledby="cal-{s.segunda}" class="mb-5 break-inside-avoid" data-testid="calendario-semana">
      <h3 id="cal-{s.segunda}" class="text-base font-semibold text-tinta border-b border-regua pb-1">{s.rotulo}</h3>
      <ul>
        {#each s.itens as i (i.id)}{@render linha(i)}{/each}
      </ul>
    </section>
  {/each}
{:else}
  <p class="text-gray-700" data-testid="calendario-vazio">{vazio}</p>
{/if}
