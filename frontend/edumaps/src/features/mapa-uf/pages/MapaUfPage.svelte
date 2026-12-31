<!-- src/features/mapa-uf/pages/MapaUfPage.svelte -->
<script>
  // #825 (GE-01, especialista em análise geoespacial): o mapa da UF. Os
  // municípios coloridos por um indicador de demanda, de desempenho ou de
  // dinheiro, para ver o padrão regional que a tabela da comparação de redes
  // não mostra: a legenda com os cortes e o n de cada classe, a frase da
  // concentração por região intermediária do IBGE, a tabela das regiões, a
  // lista da classe crítica (a alternativa ao mapa) e as exportações. Os
  // filtros ficam no endereço (/uf/mapa?uf=SP&indicador=ideb&etapa=…).
  // #826 (GE-02): a rede estadual (?rede=estadual), com o IDEB (e o ensino
  // médio) e a matrícula; o indicador sem pedir é o padrão da rede.
  const REDES = [{ id: "municipal", rotulo: "Rede municipal" }, { id: "estadual", rotulo: "Rede estadual" }];
  import { onMount } from "svelte";
  import { ApiError } from "@/shared/api/client.js";
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { UFS } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { getMapaUf, getMalhaUf } from "../api/mapaUfApi.js";
  import MapaUf from "../components/MapaUf.svelte";
  import { corClasse, COR_SEM_DADO, textoValor, tituloMapa, textoConcentracao, textoRegraConcentracao, criticos, textoClasse,
    tabelaMapa, nomeArquivo, geojsonComValores, endereco, enderecoContexto, textoReta, textoEsperado } from "../utils/mapaUf.js";

  const MOSTRA_CRITICOS = 15;

  let uf = $state("");
  let rede = $state("municipal");
  let indicador = $state("");
  let etapa = $state("");
  let dados = $state(null);
  let malha = $state(null);
  let malhaUf = null;
  let loading = $state(false);
  let error = $state(null);
  let escolhido = $state(null);
  let todosCriticos = $state(false);

  const catalogo = $derived(dados?.indicadores ?? []);
  const etapas = $derived(catalogo.find((i) => i.id === indicador)?.etapas ?? []);
  const lista = $derived(criticos(dados));
  const listaMostrada = $derived(todosCriticos ? lista : lista.slice(0, MOSTRA_CRITICOS));
  const regioes = $derived(dados?.concentracao?.regioes ?? []);
  const frase = $derived(textoConcentracao(dados));

  function atualizaEndereco() {
    window.history.replaceState(window.history.state, "", endereco({ uf, rede, indicador, etapa: etapa || null }));
  }

  async function carregar() {
    if (!uf) { dados = null; malha = null; atualizaEndereco(); return; }
    loading = true;
    error = null;
    try {
      const [d, g] = await Promise.all([
        getMapaUf({ uf, rede, indicador: indicador || null, etapa: etapa || null }),
        malhaUf === uf && malha ? Promise.resolve(malha) : getMalhaUf(uf),
      ]);
      dados = d;
      malha = g;
      rede = d.rede ?? "municipal";
      malhaUf = uf;
      indicador = d.indicador;
      etapa = d.etapa ?? "";
      if (escolhido) escolhido = d.municipios.find((m) => m.codigo_ibge === escolhido.codigo_ibge) ?? null;
      atualizaEndereco();
    } catch (err) {
      dados = null;
      error = err instanceof ApiError ? err.message : "Erro ao carregar o mapa.";
    } finally {
      loading = false;
    }
  }

  function exportarCsv() {
    const t = tabelaMapa(dados);
    baixarCsv(`${nomeArquivo(dados)}.csv`, csv(t.cabecalho, t.linhas));
  }

  function exportarGeojson() {
    const blob = new Blob([JSON.stringify(geojsonComValores(malha, dados))], { type: "application/geo+json" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `${nomeArquivo(dados)}.geojson`;
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  }

  const extra = (m) => {
    if (!m) return "";
    if (dados?.escala === "pdde") {
      return m.devido ? `${(m.sem_pagar ?? 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL", maximumFractionDigits: 0 })} sem pagamento de `
        + `${m.devido.toLocaleString("pt-BR", { style: "currency", currency: "BRL", maximumFractionDigits: 0 })} devidos (${m.escolas} escolas)` : "";
    }
    if (dados?.escala === "pne") {
      if (!m.magisterio) return "";
      // a rede pequena muda de classe com uma pessoa (a especialista geoespacial, rodada MF)
      const base = m.magisterio < 10 ? "; base pequena: uma pessoa muda a parte em mais de 10 pontos" : "";
      return `${m.magisterio_efetivos.toLocaleString("pt-BR")} de ${m.magisterio.toLocaleString("pt-BR")} no magistério${base}`;
    }
    if (dados?.indicador === "ideb_inse") return textoEsperado(m);
    if (dados?.indicador === "ideb") {
      const tipo = dados.rede === "estadual" ? (m.escolas === 1 ? "estadual" : "estaduais") : (m.escolas === 1 ? "municipal" : "municipais");
      return m.escolas ? `média de ${m.escolas} ${m.escolas === 1 ? "escola" : "escolas"} ${tipo} com IDEB` : "";
    }
    if (m.de != null && m.ate != null) return `${m.de.toLocaleString("pt-BR")} → ${m.ate.toLocaleString("pt-BR")}${m.preliminar ? " (último ano preliminar)" : ""}`;
    return "";
  };

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    const u = (p.get("uf") ?? "").toUpperCase();
    uf = UFS.includes(u) ? u : "";
    rede = p.get("rede") === "estadual" ? "estadual" : "municipal";
    const i = p.get("indicador");
    if (i && /^[a-z_]+$/.test(i)) indicador = i;
    const e = p.get("etapa");
    etapa = e && /^[a-z_]+$/.test(e) ? e : "";
    carregar();
  });
</script>

<div class="space-y-6">
  <header data-tour="mapa-cabecalho">
    <h1 class="text-2xl font-bold text-gray-900">O mapa da UF</h1>
    <p class="text-sm text-gray-600 mt-1">
      Os municípios da UF coloridos por um indicador da rede municipal (as crianças da idade, a matrícula, o IDEB, o IDEB contra o esperado pelo INSE, o PDDE retido e o magistério efetivo)
      ou da rede estadual (o IDEB, com o ensino médio, o IDEB contra o INSE e a matrícula).
      O mapa mostra onde o problema se concentra; a frase abaixo dele diz se há uma região que se destaca.
      <a href={uf ? `/municipio/comparar-redes?uf=${uf}` : "/municipio/comparar-redes"} class="text-blue-700 underline">Comparar as redes em tabela →</a>
    </p>
  </header>

  <div class="flex flex-wrap items-end gap-3" data-testid="filtros" data-tour="mapa-filtros">
    <label class="text-sm text-gray-600 flex flex-col gap-1">UF
      <select bind:value={uf} onchange={() => { escolhido = null; todosCriticos = false; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-uf">
        <option value="">Escolha a UF</option>
        {#each UFS as u (u)}<option value={u}>{u}</option>{/each}
      </select>
    </label>
    {#if uf}
      <label class="text-sm text-gray-600 flex flex-col gap-1">Rede
        <select bind:value={rede} onchange={() => { indicador = ""; etapa = ""; escolhido = null; todosCriticos = false; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-rede">
          {#each REDES as r (r.id)}<option value={r.id}>{r.rotulo}</option>{/each}
        </select>
      </label>
    {/if}
    {#if catalogo.length}
      <label class="text-sm text-gray-600 flex flex-col gap-1">Indicador
        <select bind:value={indicador} onchange={() => { etapa = ""; todosCriticos = false; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-indicador">
          {#each catalogo as i (i.id)}<option value={i.id}>{i.rotulo}</option>{/each}
        </select>
      </label>
      {#if etapas.length > 1}
        <label class="text-sm text-gray-600 flex flex-col gap-1">Etapa
          <select bind:value={etapa} onchange={() => { todosCriticos = false; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-etapa">
            {#each etapas as e (e.id)}<option value={e.id}>{e.rotulo}</option>{/each}
          </select>
        </label>
      {/if}
    {/if}
  </div>

  {#if !uf}
    <p class="text-sm text-gray-600" data-testid="escolha-uf">Escolha a UF para ver o mapa dos municípios.</p>
  {:else if error}
    <p class="text-sm text-red-700" data-testid="erro">{error}</p>
  {:else if loading && !dados}
    <p class="text-sm text-gray-600">Carregando o mapa…</p>
  {:else if dados}
    <section class="space-y-3">
      <div>
        <h2 class="text-lg font-semibold text-gray-900" data-testid="mapa-titulo">{tituloMapa(dados)}</h2>
        <p class="text-sm text-gray-600" data-testid="mapa-explica">{dados.explica}</p>
        {#if dados.aviso}<p class="text-sm text-amber-700" data-testid="mapa-aviso">{dados.aviso}</p>{/if}
        {#if textoReta(dados)}<p class="text-sm text-gray-700 bg-gray-50 border border-gray-200 rounded-card px-3 py-2" data-testid="mapa-reta">{textoReta(dados)}</p>{/if}
      </div>

      {#if frase}
        <p class="text-sm font-medium text-gray-900 bg-amber-50 border border-amber-200 rounded-card px-3 py-2" data-testid="mapa-uf-concentracao">{frase}</p>
      {/if}

      <div class="grid gap-4 lg:grid-cols-[1fr_18rem]" data-tour="mapa-mapa">
        <MapaUf {malha} {dados} escolhido={escolhido?.codigo_ibge ?? null} onEscolher={(m) => { escolhido = m; }} />
        <div class="space-y-4">
          <div class="text-xs text-gray-700" data-testid="legenda-mapa-uf">
            <p class="font-semibold mb-1">Classes ({dados.escala === "quintis" ? (dados.rede === "estadual" ? "quintis dos municípios da UF" : "quintis das redes da UF") : dados.escala === "divergente" ? "quebras fixas" : dados.escala === "pne" ? "quebras fixas, pela referência do PNE" : "parte do devido"})</p>
            <ul class="space-y-0.5">
              {#each dados.classes as c (c.classe)}
                <li class="flex items-center gap-2" data-testid="legenda-classe">
                  <span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corClasse(c.classe, dados.escala)}></span>
                  <span class="flex-1">{c.texto}</span><span class="tabular-nums text-gray-500">{c.n}</span>
                </li>
              {/each}
              <li class="flex items-center gap-2">
                <span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={COR_SEM_DADO}></span>
                <span class="flex-1">sem dado</span><span class="tabular-nums text-gray-500" data-testid="legenda-sem-dado">{dados.sem_dado}</span>
              </li>
            </ul>
            <p class="mt-1 text-gray-500">{dados.n_municipios} municípios. Fonte: {dados.fonte}. Versão {dados.versao}.</p>
          </div>

          {#if escolhido}
            <div class="bg-white border border-gray-200 rounded-card shadow-card p-3 text-sm" data-testid="cartao-municipio">
              <p class="font-semibold text-gray-900">{escolhido.municipio}</p>
              {#if escolhido.nm_rgint}<p class="text-xs text-gray-500">Região intermediária de {escolhido.nm_rgint}</p>{/if}
              <p class="text-gray-800 mt-1">{textoValor(dados, escolhido)} · {textoClasse(dados, escolhido.classe)}</p>
              {#if extra(escolhido)}<p class="text-xs text-gray-600">{extra(escolhido)}</p>{/if}
              <div class="flex flex-col gap-0.5 mt-2 text-xs">
                {#if dados.rede !== "estadual"}
                  <a href={`/municipio/comparar-redes?uf=${dados.uf}&destaque=${escolhido.codigo_ibge}`} class="text-blue-700 underline">A rede na comparação da UF →</a>
                  <a href={`/municipio/perfil?codigo_ibge=${escolhido.codigo_ibge}`} class="text-blue-700 underline">O perfil da rede →</a>
                {/if}
                <!-- #826: o que pesa no IDEB da rede no município, na mesma rede e etapa -->
                <a href={enderecoContexto(dados, escolhido.codigo_ibge)} class="text-blue-700 underline" data-testid="link-contexto">O que pesa no IDEB da rede →</a>
              </div>
            </div>
          {:else}
            <p class="text-xs text-gray-500">{dados.rede === "estadual" ? "Clique num município para ver o valor." : "Clique num município para ver o valor e abrir a rede."}</p>
          {/if}

          <div class="flex flex-wrap gap-2">
            <button type="button" onclick={exportarCsv} class="h-8 px-3 rounded-md border border-gray-300 text-xs bg-white hover:bg-gray-50" data-testid="exportar-csv">Baixar CSV</button>
            <button type="button" onclick={exportarGeojson} disabled={!malha} class="h-8 px-3 rounded-md border border-gray-300 text-xs bg-white hover:bg-gray-50" data-testid="exportar-geojson">Baixar GeoJSON</button>
          </div>
        </div>
      </div>
      {#if dados.concentracao}<p class="text-xs text-gray-500" data-testid="mapa-uf-regra">{textoRegraConcentracao(dados)}</p>{/if}
    </section>

    {#if regioes.length}
      <section class="space-y-2" data-testid="mapa-uf-regioes" data-tour="mapa-regioes">
        <h3 class="text-base font-semibold text-gray-900">As regiões intermediárias</h3>
        <div class="overflow-x-auto">
          <table class="min-w-full text-sm">
            <thead><tr class="text-left text-gray-600 border-b">
              <th class="py-1 pr-4">Região</th><th class="py-1 pr-4 text-right">Municípios com dado</th>
              <th class="py-1 pr-4 text-right">Na classe crítica</th><th class="py-1 text-right">Parte</th>
            </tr></thead>
            <tbody>
              {#each regioes as r (r.cd_rgint)}
                <tr class="border-b border-gray-100" class:font-semibold={r.cd_rgint === dados.concentracao?.destaque?.cd_rgint} data-testid="linha-regiao">
                  <td class="py-1 pr-4">{r.regiao}</td><td class="py-1 pr-4 text-right tabular-nums">{r.n}</td>
                  <td class="py-1 pr-4 text-right tabular-nums">{r.n_critica}</td>
                  <td class="py-1 text-right tabular-nums">{r.pct.toLocaleString("pt-BR")}%</td>
                </tr>
              {/each}
              <tr class="text-gray-600"><td class="py-1 pr-4">A UF</td><td class="py-1 pr-4 text-right tabular-nums">{dados.concentracao.n}</td>
                <td class="py-1 pr-4 text-right tabular-nums">{dados.concentracao.n_critica}</td>
                <td class="py-1 text-right tabular-nums">{(dados.concentracao.pct_uf ?? 0).toLocaleString("pt-BR")}%</td></tr>
            </tbody>
          </table>
        </div>
      </section>
    {/if}

    <section class="space-y-2" data-testid="mapa-uf-criticos">
      <h3 class="text-base font-semibold text-gray-900">Os municípios da classe crítica ({dados.classes[0]?.texto}): {lista.length}</h3>
      {#if lista.length}
        <ol class="text-sm text-gray-800 columns-1 sm:columns-2 lg:columns-3 gap-6">
          {#each listaMostrada as m (m.codigo_ibge)}
            <li class="break-inside-avoid" data-testid="critico">
              <button type="button" class="text-left hover:underline" onclick={() => { escolhido = m; }}>{m.municipio}</button>
              <span class="text-gray-600 tabular-nums"> {textoValor(dados, m)}</span>{#if m.nm_rgint}<span class="text-xs text-gray-500"> · {m.nm_rgint}</span>{/if}
            </li>
          {/each}
        </ol>
        {#if lista.length > MOSTRA_CRITICOS}
          <button type="button" class="text-xs text-blue-700 underline" onclick={() => { todosCriticos = !todosCriticos; }} data-testid="ver-todos-criticos">
            {todosCriticos ? "Mostrar menos" : `Ver todos (${lista.length})`}
          </button>
        {/if}
      {:else}
        <p class="text-sm text-gray-600">Nenhum município nesta classe.</p>
      {/if}
    </section>
  {/if}
  <FonteDado tela="mapa_uf" class="pt-2" />
</div>
