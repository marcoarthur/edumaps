<script>
  // src/features/calendario/components/CalendarioControles.svelte
  //
  // #1029: os controles do calendário: os meses mostrados, o filtro por tipo,
  // baixar o .ics para a agenda do celular e imprimir. Somem na impressão.
  import { TIPOS } from "../utils/calendario.js";

  /** @type {{ rotulo: string, onAnterior: () => void, onProximo: () => void, onHoje?: () => void, deslocado?: boolean,
   *           grupos?: string[], filtro?: Set<string>, onFiltro?: (id: string) => void,
   *           onBaixar: () => void, baixando?: boolean, erro?: string }} */
  let { rotulo, onAnterior, onProximo, onHoje, deslocado = false, grupos = [], filtro = new Set(), onFiltro,
        onBaixar, baixando = false, erro = "" } = $props();

  const visiveis = $derived(TIPOS.filter((t) => grupos.includes(t.id)));
  const botao = "px-3 py-1.5 rounded-md border border-regua text-sm text-tinta hover:bg-gray-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao";
</script>

<div class="space-y-3 print:hidden" data-testid="calendario-controles">
  <div class="flex flex-wrap items-center gap-2">
    <button type="button" class={botao} onclick={onAnterior} data-testid="calendario-anterior">← Meses anteriores</button>
    <p class="px-1 font-semibold text-tinta" aria-live="polite" data-testid="calendario-periodo">{rotulo}</p>
    <button type="button" class={botao} onclick={onProximo} data-testid="calendario-proximo">Próximos meses →</button>
    {#if deslocado && onHoje}
      <button type="button" class="text-sm text-acao underline underline-offset-2 hover:no-underline" onclick={onHoje}>Voltar a este mês</button>
    {/if}
    <span class="grow"></span>
    <button type="button" class={botao} onclick={onBaixar} disabled={baixando} data-testid="calendario-ics">
      {baixando ? "Preparando…" : "Baixar para a agenda (.ics)"}
    </button>
    <button type="button" class={botao} onclick={() => window.print()} data-testid="calendario-imprimir">Imprimir</button>
  </div>
  {#if erro}<p class="text-sm text-gray-700" role="alert">{erro}</p>{/if}
  {#if visiveis.length > 1}
    <fieldset class="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm" data-testid="calendario-filtro">
      <legend class="sr-only">Mostrar</legend>
      <span class="text-gray-600" aria-hidden="true">Mostrar:</span>
      {#each visiveis as t (t.id)}
        <label class="inline-flex items-center gap-1.5">
          <input type="checkbox" checked={filtro.has(t.id)} onchange={() => onFiltro?.(t.id)} />
          {t.rotulo}
        </label>
      {/each}
    </fieldset>
  {/if}
</div>
