<!-- src/features/comparar-redes/components/PddeRetidoRedes.svelte -->
<script>
  // #797 (DU-01 da P5/P6/P2): "quais prefeituras deixaram escolas municipais
  // sem o PDDE por pendência delas?". As redes da UF com escolas com
  // pendência da prefeitura (EEx/EM) no PDDE Info, na ordem do valor sem
  // pagar, com o link para a página do município, a linha do país e o aviso
  // do pdde-retido-v2. Carrega à parte: o erro não derruba a comparação.
  // #810 (DV-04): o seletor de exercício e as que saíram da lista.
  import { onMount } from "svelte";
  import { brl, int } from "../utils/comparar.js";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { textoResumoRetido, textoUex, textoPais, temUexNaLista, tabelaRetido, nomeCsvRetido, textoSaiu } from "../utils/pddeRetido.js";

  /** @type {{ carregar: (exercicio?: number|null) => Promise<object> }} */
  let { carregar } = $props();
  let r = $state(null);
  let erro = $state(false);
  let trocando = $state(false);

  async function ler(exercicio = null) {
    trocando = true;
    try { r = await carregar(exercicio); erro = false; } catch { erro = true; } finally { trocando = false; }
  }
  onMount(() => ler());

  function exportar() {
    const t = tabelaRetido(r);
    baixarCsv(nomeCsvRetido(r), csv(t.cabecalho, t.linhas));
  }
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="pdde-retido-redes" data-testid="pdde-retido-redes">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <h2 id="pdde-retido-redes" class="text-base font-bold text-gray-900">PDDE retido pela pendência da prefeitura</h2>
    {#if r?.redes?.length}
      <button type="button" onclick={exportar} data-testid="baixar-csv-retido"
        class="h-8 px-3 rounded-md border border-gray-300 text-sm text-gray-700 bg-white hover:bg-gray-50">Baixar CSV</button>
    {/if}
  </div>
  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar o PDDE retido das redes.</p>
  {:else if !r}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else}
    {#if (r.exercicios_disponiveis ?? []).length > 1}
      <label class="text-xs text-gray-600 flex items-center gap-2">Exercício
        <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="retido-exercicio" disabled={trocando}
          value={String(r.exercicio)} onchange={(e) => ler(Number(e.currentTarget.value))}>
          {#each r.exercicios_disponiveis as a (a)}<option value={String(a)}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <p class="text-sm text-gray-800" data-testid="retido-resumo">{textoResumoRetido(r)}</p>
    {#if textoPais(r)}<p class="text-sm text-gray-700" data-testid="retido-pais">{textoPais(r)}</p>{/if}
    {#if r.redes.length}
      {@const uex = temUexNaLista(r)}
      <div class="overflow-x-auto">
        <table class="w-full text-sm" aria-label="Redes com PDDE retido pela pendência da prefeitura">
          <thead><tr class="text-left text-xs text-gray-500 border-b">
            <th class="py-1 pr-2">Município</th>
            <th class="py-1 pr-2">Porte</th>
            <th class="py-1 pr-2 text-right">Escolas com pendência</th>
            <th class="py-1 pr-2 text-right">Devido</th>
            <th class="py-1 pr-2 text-right">Pago</th>
            <th class="py-1 pr-2 text-right">Sem pagar</th>
            {#if uex}<th class="py-1 text-right" data-testid="col-uex">Sem pagar, pendência só da escola (UEx)</th>{/if}
          </tr></thead>
          <tbody>
            {#each r.redes as x (x.codigo_ibge)}
              <tr class="border-b border-gray-100" data-testid="retido-{x.codigo_ibge}">
                <th scope="row" class="py-1 pr-2 text-left font-normal">
                  <a class="text-brand-700 underline" href={`/municipio/dinheiro?codigo_ibge=${x.codigo_ibge}`}>{x.municipio}</a>
                </th>
                <td class="py-1 pr-2 text-gray-600">{rotuloPorte(x.porte)}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{int(x.escolas)} de {int(x.escolas_rede)}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{brl(x.devido)}</td>
                <td class="py-1 pr-2 text-right tabular-nums">{brl(x.pago)}</td>
                <td class="py-1 pr-2 text-right tabular-nums font-semibold">{brl(x.sem_pagar)}</td>
                {#if uex}<td class="py-1 text-right tabular-nums text-gray-600">{x.uex_escolas ? `${brl(x.uex_sem_pagar)} (${int(x.uex_escolas)} esc.)` : "—"}</td>{/if}
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
    {#if textoUex(r)}<p class="text-xs text-gray-600" data-testid="retido-uex">{textoUex(r)}</p>{/if}
    {#if textoSaiu(r)}
      <p class="text-sm text-gray-800" data-testid="retido-saiu">{textoSaiu(r)}</p>
      {#if r.aviso_saiu}<p class="text-xs text-gray-600" role="note" data-testid="retido-saiu-aviso">⚠️ {r.aviso_saiu}</p>{/if}
    {/if}
    <p class="text-xs text-gray-600" role="note" data-testid="retido-aviso">
      ⚠️ {r.aviso} Método {r.metodo}: a pendência no registro do exercício escolhido no PDDE Info, com o devido e o pago a cada escola no mesmo exercício; a escola com pendência da
      escola e da prefeitura conta aqui. Escola sem registro no PDDE Info fica fora. A linha do país não usa o filtro de porte.
    </p>
  {/if}
</section>
