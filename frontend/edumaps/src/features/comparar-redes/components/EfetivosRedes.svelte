<!-- src/features/comparar-redes/components/EfetivosRedes.svelte -->
<script>
  // #1121 (rodada EQ, EQ-01 da P2/P5): "quanto do magistério de cada rede é
  // efetivo, perto da referência do PNE?". Só as contagens da folha declarada
  // ao SIOPE; a meta ao lado, sem veredito (D-EQ-2). Carrega à parte: o erro
  // não derruba a comparação.
  import { onMount } from "svelte";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { textoResumoEfetivos, tabelaEfetivos, nomeCsvEfetivos, pctEfetivo } from "../utils/efetivos.js";

  /** @type {{ carregar: (ano?: number|null) => Promise<object> }} */
  let { carregar } = $props();
  const PRIMEIRAS = 15;
  let r = $state(null);
  let erro = $state(false);
  let trocando = $state(false);
  let todas = $state(false);

  async function ler(ano = null) {
    trocando = true;
    try { r = await carregar(ano); erro = false; } catch { erro = true; } finally { trocando = false; }
  }
  onMount(() => ler());

  const lista = $derived(r?.redes ?? []);
  const visiveis = $derived(todas ? lista : lista.slice(0, PRIMEIRAS));

  function exportar() {
    const t = tabelaEfetivos(r);
    baixarCsv(nomeCsvEfetivos(r), csv(t.cabecalho, t.linhas));
  }
</script>

<div class="space-y-3" data-testid="efetivos-redes">
  <div class="flex flex-wrap items-end justify-end gap-3">
    {#if lista.length}
      <button type="button" onclick={exportar} data-testid="baixar-csv-efetivos"
        class="h-8 px-3 rounded-md border border-gray-300 text-sm text-gray-700 bg-white hover:bg-gray-50">Baixar CSV</button>
    {/if}
  </div>
  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar os efetivos das redes.</p>
  {:else if !r}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else}
    {#if (r.anos ?? []).length > 1}
      <label class="text-xs text-gray-600 flex items-center gap-2">Ano da folha
        <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="efetivos-ano" disabled={trocando}
          value={String(r.ano)} onchange={(e) => ler(Number(e.currentTarget.value))}>
          {#each r.anos as a (a)}<option value={String(a)}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <p class="text-sm text-gray-800" data-testid="efetivos-resumo">{textoResumoEfetivos(r)}</p>
    {#if lista.length}
      <div class="overflow-x-auto">
        <table class="w-full text-sm" aria-label="Efetivos na folha de cada rede, no magistério e nos não docentes">
          <thead><tr class="text-left text-xs text-gray-500 border-b">
            <th class="py-1 pr-2">Município</th>
            <th class="py-1 pr-2">Porte</th>
            <th class="py-1 pr-2">Mês</th>
            <th class="py-1 pr-2 text-right">Magistério</th>
            <th class="py-1 pr-2 text-right">Efetivo (ref. {r.meta_pct_magisterio}%)</th>
            <th class="py-1 pr-2 text-right">Não docentes</th>
            <th class="py-1 text-right">Efetivos (ref. {r.meta_pct_nao_docentes}%)</th>
          </tr></thead>
          <tbody>
            {#each visiveis as x (x.codigo_ibge)}
              <tr class="border-b border-gray-100" data-testid="efetivos-{x.codigo_ibge}">
                <th scope="row" class="py-1 pr-2 text-left font-normal">{x.municipio}</th>
                <td class="py-1 pr-2 text-gray-600">{rotuloPorte(x.porte)}</td>
                <td class="py-1 pr-2 text-gray-600">{x.mes_nome}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{x.magisterio.toLocaleString("pt-BR")}</td>
                {#if x.vinculo_incerto}
                  <td class="py-1 text-gray-600 text-right" colspan="3" data-testid="efetivos-incerto">vínculo não declarado ({pctEfetivo(x.pct_sem_vinculo)} da folha)</td>
                {:else}
                  <td class="py-1 pr-2 text-right tabular-nums" class:font-semibold={x.meta_magisterio}>{pctEfetivo(x.pct_magisterio)}</td>
                  <td class="py-1 pr-2 text-right tabular-nums">{x.nao_docentes.toLocaleString("pt-BR")}</td>
                  <td class="py-1 text-right tabular-nums" class:font-semibold={x.meta_nao_docentes}>{pctEfetivo(x.pct_nao_docentes)}</td>
                {/if}
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
      <p class="text-xs text-gray-600">Das redes com menos efetivos no magistério para as com mais. Em negrito, a parte que chega à referência do PNE.</p>
      {#if lista.length > PRIMEIRAS}
        <button type="button" class="text-sm text-acao underline underline-offset-2" data-testid="efetivos-todas" onclick={() => (todas = !todas)}>
          {todas ? `Mostrar só as ${PRIMEIRAS} primeiras` : `Mostrar as ${lista.length} redes`}
        </button>
      {/if}
    {/if}
    <p class="text-xs text-gray-600" role="note" data-testid="efetivos-aviso">⚠️ {r.aviso}</p>
    <p class="text-xs text-gray-600" data-testid="efetivos-como">Método {r.metodo}: {r.como} A referência é a estratégia 18.1 do PNE (Lei 13.005/2014, meta 18).</p>
  {/if}
</div>
