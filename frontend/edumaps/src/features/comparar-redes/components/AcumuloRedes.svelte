<!-- src/features/comparar-redes/components/AcumuloRedes.svelte -->
<script>
  // #1117 (rodada BP, BP-02 da P5/P2): "quantos profissionais desta rede têm
  // a carga somada acima de 60 h, ou estão na folha de outro município?".
  // Só as contagens de cada rede da UF (D-BP-1): os nomes ficam na conta da
  // própria rede. Carrega à parte: o erro não derruba a comparação.
  import { onMount } from "svelte";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { textoResumoUf, redesComIndicio, tabelaAcumuloUf, nomeCsvAcumulo, nomeMes, pctAcumulo } from "../utils/acumulo.js";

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

  const lista = $derived(redesComIndicio(r));
  const visiveis = $derived(todas ? lista : lista.slice(0, PRIMEIRAS));

  function exportar() {
    const t = tabelaAcumuloUf(r);
    baixarCsv(nomeCsvAcumulo(r), csv(t.cabecalho, t.linhas));
  }
</script>

<div class="space-y-3" data-testid="acumulo-redes">
  <div class="flex flex-wrap items-end justify-end gap-3">
    {#if lista.length}
      <button type="button" onclick={exportar} data-testid="baixar-csv-acumulo"
        class="h-8 px-3 rounded-md border border-gray-300 text-sm text-gray-700 bg-white hover:bg-gray-50">Baixar CSV</button>
    {/if}
  </div>
  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar o indício de acúmulo das redes.</p>
  {:else if !r}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else}
    {#if (r.anos ?? []).length > 1}
      <label class="text-xs text-gray-600 flex items-center gap-2">Ano da folha
        <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="acumulo-ano" disabled={trocando}
          value={String(r.ano)} onchange={(e) => ler(Number(e.currentTarget.value))}>
          {#each r.anos as a (a)}<option value={String(a)}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <p class="text-sm text-gray-800" data-testid="acumulo-resumo">{textoResumoUf(r)}</p>
    {#if lista.length}
      <div class="overflow-x-auto">
        <table class="w-full text-sm" aria-label="Redes com profissionais com indício de acúmulo na folha">
          <thead><tr class="text-left text-xs text-gray-500 border-b">
            <th class="py-1 pr-2">Município</th>
            <th class="py-1 pr-2">Porte</th>
            <th class="py-1 pr-2">Mês</th>
            <th class="py-1 pr-2 text-right">Na folha</th>
            <th class="py-1 pr-2 text-right">Acima de {r.limite_horas} h</th>
            <th class="py-1 pr-2 text-right">Em outro município</th>
            <th class="py-1 text-right">Com algum indício</th>
          </tr></thead>
          <tbody>
            {#each visiveis as x (x.codigo_ibge)}
              <tr class="border-b border-gray-100" data-testid="acumulo-{x.codigo_ibge}">
                <th scope="row" class="py-1 pr-2 text-left font-normal">{x.municipio}</th>
                <td class="py-1 pr-2 text-gray-600">{rotuloPorte(x.porte)}</td>
                <td class="py-1 pr-2 text-gray-600">{nomeMes(x.mes)}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{x.pessoas.toLocaleString("pt-BR")}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{x.acima_60.toLocaleString("pt-BR")}{x.acima_80 ? ` (${x.acima_80} acima de 80 h)` : ""}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{x.outro_municipio.toLocaleString("pt-BR")}</td>
                <td class="py-1 text-right tabular-nums font-semibold">{x.algum.toLocaleString("pt-BR")} ({pctAcumulo(x.pct_algum)})</td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
      {#if lista.length > PRIMEIRAS}
        <button type="button" class="text-sm text-acao underline underline-offset-2" data-testid="acumulo-todas" onclick={() => (todas = !todas)}>
          {todas ? `Mostrar só as ${PRIMEIRAS} primeiras` : `Mostrar as ${lista.length} redes com indício`}
        </button>
      {/if}
    {/if}
    <p class="text-xs text-gray-600" role="note" data-testid="acumulo-aviso">⚠️ {r.aviso}</p>
    <p class="text-xs text-gray-600" data-testid="acumulo-como">Método {r.metodo}: {r.como} Em público, só as contagens; a secretaria vê os nomes da própria rede, pela conta da rede, para conferir. O CPF nunca é mostrado.</p>
  {/if}
</div>
