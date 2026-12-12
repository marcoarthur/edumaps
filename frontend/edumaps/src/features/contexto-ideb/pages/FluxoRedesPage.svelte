<script>
  // src/features/contexto-ideb/pages/FluxoRedesPage.svelte
  // #882 (épico #689): onde a reprovação e o abandono mais tiram do IDEB,
  // entre as redes municipais da UF ou do país. Público.
  import { onMount } from "svelte";
  import { UFS } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { comFontes } from "@/features/ranking-recorte/utils/exportar.js";
  import { getFontes } from "@/features/fontes/api/fontesApi.js";
  import { getFluxoEntreRedes } from "../api/idebDecompostoApi.js";
  import { num, tabelaRedes, nomeCsvRedes } from "../utils/idebDecomposto.js";
  import { endereco } from "../utils/contexto.js";

  const ETAPAS = [{ id: "anos_iniciais", rotulo: "Anos iniciais" }, { id: "anos_finais", rotulo: "Anos finais" }];
  const MAX = 50;
  let uf = $state("");
  let etapa = $state("anos_finais");
  let dados = $state(null);
  let erro = $state("");
  let carregando = $state(false);
  let todas = $state(false);
  const lista = $derived(dados ? (todas ? dados.redes : dados.redes.slice(0, MAX)) : []);

  async function carregar() {
    const q = new URLSearchParams();
    if (uf) q.set("uf", uf);
    if (etapa !== "anos_finais") q.set("etapa", etapa);
    window.history.replaceState(window.history.state, "", `/ideb/fluxo-redes${q.size ? `?${q}` : ""}`);
    carregando = true; erro = ""; dados = null; todas = false;
    try { dados = await getFluxoEntreRedes(etapa, uf); }
    catch { erro = "Não foi possível carregar as redes."; }
    finally { carregando = false; }
  }

  async function baixar() {
    let fontes = null;
    try { fontes = (await getFontes()).filter((f) => f.id === "ideb"); } catch { fontes = null; }
    const t = comFontes(tabelaRedes(dados), fontes);
    baixarCsv(nomeCsvRedes(dados), csv(t.cabecalho, t.linhas));
  }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    if (UFS.includes(p.get("uf"))) uf = p.get("uf");
    if (ETAPAS.some((e) => e.id === p.get("etapa"))) etapa = p.get("etapa");
    carregar();
  });
</script>

<svelte:head><title>Onde o fluxo mais tira do IDEB · EduMaps</title></svelte:head>

<div class="max-w-5xl mx-auto p-4 flex flex-col gap-4">
  <header>
    <h1 class="text-xl font-bold text-gray-900">Onde a reprovação e o abandono mais tiram do IDEB</h1>
    <p class="text-sm text-gray-600">O IDEB é a nota do SAEB (o aprendizado) vezes o rendimento (a aprovação). Aqui, as redes municipais pelo quanto o
      fluxo tira do IDEB da escola mediana: o IDEB que a escola teria sem reprovação nem abandono, menos o observado.</p>
  </header>

  <div class="flex flex-wrap gap-3 items-end">
    <label class="text-sm">UF
      <select class="block border border-gray-300 rounded-md h-9 px-2" bind:value={uf} onchange={carregar} data-testid="uf-fluxo">
        <option value="">Todo o país</option>
        {#each UFS as u (u)}<option value={u}>{u}</option>{/each}
      </select>
    </label>
    <label class="text-sm">Etapa
      <select class="block border border-gray-300 rounded-md h-9 px-2" bind:value={etapa} onchange={carregar} data-testid="etapa-fluxo">
        {#each ETAPAS as e (e.id)}<option value={e.id}>{e.rotulo}</option>{/each}
      </select>
    </label>
  </div>

  {#if carregando}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else if erro}
    <p class="text-sm text-red-700">{erro}</p>
  {:else if dados}
    <p class="text-sm text-gray-900" data-testid="frase-fluxo-redes">{dados.frase}</p>
    <p class="text-xs text-amber-900" data-testid="aviso-fluxo-redes">{dados.aviso}</p>
    {#if dados.redes.length}
      <table class="text-xs w-full" aria-label={`Redes municipais pelo quanto o fluxo tira do IDEB, ${dados.ano}`}>
        <thead class="text-gray-600">
          <tr><th scope="col" class="text-left font-medium py-1">Rede municipal</th>
            <th scope="col" class="text-right font-medium">Escolas</th>
            <th scope="col" class="text-right font-medium">O fluxo tira (mediana)</th>
            <th scope="col" class="text-right font-medium">Escolas onde pesa</th>
            <th scope="col" class="text-right font-medium">Nota (N)</th>
            <th scope="col" class="text-right font-medium">Rendimento (P)</th>
            <th scope="col" class="text-right font-medium">IDEB</th></tr>
        </thead>
        <tbody>
          {#each lista as r (r.codigo_ibge)}
            <tr class={`border-t border-gray-100 ${r.perda >= dados.limiar ? "bg-amber-50" : ""}`}>
              <th scope="row" class="text-left font-normal py-0.5">
                <a class="text-blue-700 hover:underline" href={endereco({ codigoIbge: r.codigo_ibge, etapa: dados.etapa })}>{r.municipio} ({r.uf})</a></th>
              <td class="text-right">{r.escolas}</td><td class="text-right font-semibold">{num(r.perda)}</td>
              <td class="text-right">{r.escolas_fluxo}</td><td class="text-right">{num(r.n)}</td><td class="text-right">{num(r.p)}</td>
              <td class="text-right">{num(r.ideb, 1)}</td>
            </tr>
          {/each}
        </tbody>
      </table>
      <div class="flex gap-2">
        {#if dados.redes.length > MAX}
          <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={() => (todas = !todas)} data-testid="ver-todas-redes">
            {todas ? "Ver menos" : `Ver as ${dados.redes.length} redes`}</button>
        {/if}
        <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={baixar} data-testid="baixar-fluxo-redes">Baixar CSV</button>
      </div>
    {/if}
    <p class="text-xs text-gray-500">Só as redes com {dados.min_escolas} escolas ou mais com IDEB na edição. Na escola, o fluxo "pesa" a partir de
      {num(dados.limiar_escola, 1)} ponto; a linha marcada é a rede em que ele tira {num(dados.limiar, 1)} ponto ou mais da escola mediana. Fonte:
      {dados.fonte}, edição {dados.ano}. Método {dados.versao}.</p>
  {/if}
</div>
