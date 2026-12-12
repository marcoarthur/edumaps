<script>
  // src/features/contexto-ideb/pages/ContextoIdebPage.svelte
  // #692 (épico #689): "O que pesa no IDEB da rede". A síntese de correlações
  // da #691 para qualquer rede municipal: território, alunos e gestão e
  // estrutura contra o IDEB das escolas da rede, com o intervalo de 95%, o
  // tipo e a direção esperada. A ideia vem do TGI de Epifânio (2025, São José
  // dos Campos). Rota: /municipio/contexto-ideb?codigo_ibge=…&etapa=…
  // #826 (GE-02): a rede estadual do município (&rede=estadual), com o ensino
  // médio; a comparação entre as redes segue a das redes municipais.
  import { onMount } from "svelte";
  import { ApiError } from "@/shared/api/client.js";
  import { UFS, UF_POR_CODIGO, ufDoMunicipio } from "@/features/ranking-recorte/constants.js";
  import { getMunicipalities } from "@/features/cluster-geotag/api/clusterApi.js";
  import { getContextoIdeb } from "../api/contextoIdebApi.js";
  import IntervalosFatores from "../components/IntervalosFatores.svelte";
  import MapaRede from "../components/MapaRede.svelte";
  import QuadroExtremos from "../components/QuadroExtremos.svelte";
  import FaixaRedes from "../components/FaixaRedes.svelte";
  import { getEntreRedes } from "../api/entreRedesApi.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { comFontes } from "@/features/ranking-recorte/utils/exportar.js";
  import { getFontes } from "@/features/fontes/api/fontesApi.js";
  import { getTerritorioRede } from "../api/territorioApi.js";
  import { getIdebDecompostoRede } from "../api/idebDecompostoApi.js";
  import EscolasPorCaso from "../components/EscolasPorCaso.svelte";
  import { tabelaEscolasRede, nomeCsvEscolasRede } from "../utils/idebDecomposto.js";
  import { ETAPAS, REDES, etapasDaRede, textoEscolasRede, gruposComFatores, textoRho, textoIc, rotuloTipo, textoConfirma, textoEsperado, textoAnos, endereco, filtrarMunicipios, INDICADORES, textoRecorte, fraseExtremos, tabelaExtremos, nomeCsvExtremos, fraseFatorRedes, textoPosicao, tabelaSintese, nomeCsvSintese, fontesContexto, textoParcial, rotuloTipoParcial } from "../utils/contexto.js";

  const CODIGO_UF = Object.fromEntries(Object.entries(UF_POR_CODIGO).map(([c, s]) => [s, c]));

  let uf = $state("");
  let codigoIbge = $state("");
  let nomeMunicipio = $state("");
  let etapa = $state("anos_iniciais");
  let rede = $state("municipal");
  const etapas = $derived(etapasDaRede(rede));
  const escolasRede = $derived(REDES.find((r) => r.id === rede)?.escolas[1] ?? "escolas municipais");
  let municipios = $state([]);
  let termo = $state("");
  let dados = $state(null);
  let carregando = $state(false);
  let erro = $state("");
  // #693: o mapa da rede no território
  let indicador = $state("renda_media");
  let mapa = $state(null);
  // #827: a divisão do IBGE (sem ela, a padrão) e a camada de fundo
  let nivel = $state(null);
  let camada = $state("areas");
  let erroMapa = $state("");

  // #694: o CSV dos extremos, com as fontes do IDEB, do Censo Escolar, do INSE e dos setores
  async function fontesTela() {
    try { return fontesContexto(await getFontes()); } catch { return null; }
  }

  async function baixarExtremos() {
    const t = comFontes(tabelaExtremos(dados), await fontesTela());
    baixarCsv(nomeCsvExtremos(dados), csv(t.cabecalho, t.linhas));
  }

  // #696: o CSV da síntese da rede
  async function baixarSintese() {
    const t = comFontes(tabelaSintese(dados), await fontesTela());
    baixarCsv(nomeCsvSintese(dados), csv(t.cabecalho, t.linhas));
  }

  // #880/#881: onde o IDEB perde, escola a escola, e a série da rede
  let decomposto = $state(null);
  async function carregarDecomposto() {
    decomposto = null;
    try { decomposto = await getIdebDecompostoRede(codigoIbge, etapa, rede); }
    catch (e) { decomposto = { erro: e instanceof ApiError && e.status === 404 ? "sem" : "falha" }; }
  }
  async function baixarDecomposto() {
    const t = comFontes(tabelaEscolasRede(decomposto), await fontesTela());
    baixarCsv(nomeCsvEscolasRede(decomposto, codigoIbge), csv(t.cabecalho, t.linhas));
  }

  // #695: a rede entre as redes da UF
  let porteFiltro = $state("todos");
  let entre = $state(null);
  async function carregarEntre() {
    if (!codigoIbge) return;
    entre = null;
    if (rede !== "municipal") return;   // #826: só as redes municipais
    try { entre = await getEntreRedes(codigoIbge, etapa, porteFiltro); } catch { entre = { erro: true }; }
  }
  const fatoresEntre = $derived((entre?.fatores ?? []).filter((f) => f.n_redes > 0));

  function imprimirExtremos() {
    document.body.classList.add("imprimindo-extremos");
    window.print();
  }

  async function carregarMapa() {
    if (!codigoIbge) return;
    erroMapa = ""; mapa = null;
    try { mapa = await getTerritorioRede(codigoIbge, etapa, indicador, rede, nivel); }
    catch { erroMapa = "Não foi possível carregar o mapa desta rede."; }
  }

  const sugestoes = $derived(filtrarMunicipios(municipios, termo));
  const grupos = $derived(gruposComFatores(dados));

  async function carregarMunicipios() {
    municipios = [];
    if (!uf) return;
    try { municipios = (await getMunicipalities(CODIGO_UF[uf])) ?? []; } catch { municipios = []; }
    const m = municipios.find((x) => String(x.co_municipio) === String(codigoIbge));
    if (m) nomeMunicipio = m.no_municipio;
  }

  async function carregar() {
    if (!codigoIbge) return;
    window.history.replaceState(window.history.state, "", endereco({ codigoIbge, etapa, rede }));
    carregando = true; erro = ""; dados = null;
    carregarMapa();
    carregarEntre();
    carregarDecomposto();
    try {
      dados = await getContextoIdeb(codigoIbge, etapa, rede);
    } catch (e) {
      erro = e instanceof ApiError && e.status === 404
        ? `Esta rede não tem ${escolasRede} com IDEB nesta etapa.`
        : "Não foi possível carregar a síntese desta rede.";
    } finally {
      carregando = false;
    }
  }

  function escolher(m) {
    codigoIbge = String(m.co_municipio);
    nomeMunicipio = m.no_municipio;
    nivel = null;
    termo = "";
    carregar();
  }

  onMount(async () => {
    const p = new URLSearchParams(window.location.search);
    const c = p.get("codigo_ibge");
    const e = p.get("etapa");
    if (p.get("rede") === "estadual") rede = "estadual";
    if (e && etapasDaRede(rede).some((x) => x.id === e)) etapa = e;
    if (c && /^\d{7}$/.test(c)) {
      codigoIbge = c;
      uf = ufDoMunicipio(c) ?? "";
      await Promise.all([carregarMunicipios(), carregar()]);
    }
  });
</script>

<svelte:head><title>O contexto do IDEB · EduMaps</title></svelte:head>

<!-- #694: "Imprimir o quadro" imprime só o quadro dos extremos -->
<svelte:window onafterprint={() => document.body.classList.remove("imprimindo-extremos")} />

<div class="max-w-5xl mx-auto px-4 py-6 space-y-5">
  <header>
    <h1 class="text-2xl font-bold text-gray-900">O que pesa no IDEB da rede</h1>
    <p class="text-sm text-gray-600 mt-1">
      Quanto o IDEB das escolas de uma rede, municipal ou estadual, acompanha o território em volta delas, o perfil dos alunos e a gestão e a
      estrutura da escola. A conta é feita entre as escolas da própria rede.
    </p>
  </header>

  <section class="bg-white border border-gray-200 rounded-card shadow-card p-4 flex flex-wrap items-end gap-3" data-testid="filtros">
    <label class="text-sm text-gray-700">UF
      <select bind:value={uf} onchange={() => { codigoIbge = ""; nomeMunicipio = ""; dados = null; carregarMunicipios(); }}
        class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-uf">
        <option value="">Escolha</option>
        {#each UFS as u (u)}<option value={u}>{u}</option>{/each}
      </select>
    </label>
    <div class="relative grow min-w-[14rem]">
      <label class="text-sm text-gray-700" for="busca-municipio">Município</label>
      <input id="busca-municipio" type="search" bind:value={termo} disabled={!uf} autocomplete="off"
        placeholder={nomeMunicipio || (uf ? "Digite o nome" : "Escolha a UF primeiro")}
        class="block w-full h-9 px-2 rounded-md border border-gray-300 text-sm" data-testid="busca-municipio" />
      {#if sugestoes.length}
        <ul class="absolute z-10 mt-1 w-full bg-white border border-gray-200 rounded-md shadow-card max-h-64 overflow-auto" data-testid="sugestoes">
          {#each sugestoes as m (m.co_municipio)}
            <li><button type="button" class="w-full text-left px-3 py-1.5 text-sm hover:bg-gray-50" onclick={() => escolher(m)}>{m.no_municipio}</button></li>
          {/each}
        </ul>
      {/if}
    </div>
    <label class="text-sm text-gray-700">Rede
      <select bind:value={rede} onchange={() => { if (!etapasDaRede(rede).some((e) => e.id === etapa)) etapa = "anos_iniciais"; carregar(); }}
        class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-rede">
        {#each REDES as r (r.id)}<option value={r.id}>{r.label}</option>{/each}
      </select>
    </label>
    <label class="text-sm text-gray-700">Etapa
      <select bind:value={etapa} onchange={carregar} class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-etapa">
        {#each etapas as e (e.id)}<option value={e.id}>{e.label}</option>{/each}
      </select>
    </label>
  </section>

  {#if !codigoIbge}
    <p class="text-sm text-gray-600" data-testid="sem-rede">Escolha a UF e o município para ver o que pesa no IDEB da rede municipal ou da estadual.</p>
  {:else if carregando}
    <p class="text-sm text-gray-500">Calculando a síntese da rede…</p>
  {:else if erro}
    <p class="text-sm text-gray-700" data-testid="erro">{erro}</p>
  {:else if dados}
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" data-testid="sintese">
      <h2 class="text-lg font-bold text-gray-900">
        {nomeMunicipio || `Rede ${dados.codigo_ibge}`}{dados.rede === "estadual" ? " · rede estadual" : ""} · {ETAPAS.find((e) => e.id === dados.etapa)?.label.toLowerCase()}
      </h2>
      <p class="text-base text-gray-900" data-testid="leitura">{dados.leitura}</p>
      <!-- #706 (CX-01 da P2): o que a variável racial mede, quando a cor entra na frase -->
      {#if dados.aviso_cor}
        <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded-md p-3 flex gap-2" role="note" data-testid="aviso-cor">
          <span aria-hidden="true">⚠</span>
          <span><strong>Sobre a cor:</strong> {dados.aviso_cor}
            <a href="https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/contexto-do-ideb.md#como-ler-a-cor" target="_blank" rel="noopener noreferrer" class="underline">Como ler a cor</a></span>
        </p>
      {/if}
      <p class="text-xs text-gray-600" data-testid="contagem">
        {textoEscolasRede(dados.n_escolas, dados.rede ?? "municipal")} com IDEB nesta etapa · {textoAnos(dados.anos)} · versão {dados.versao}
      </p>
      <ul class="text-xs text-gray-600 list-disc pl-5" data-testid="avisos">
        {#each dados.avisos ?? [] as a (a)}<li>{a}</li>{/each}
      </ul>
      {#if !dados.rede_pequena}
        <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={baixarSintese} data-testid="baixar-sintese">Baixar CSV da síntese</button>
      {/if}
    </section>

    {#if !dados.rede_pequena}
      {#each grupos as g (g.id)}
        <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="grupo-{g.id}">
          <h3 class="text-base font-bold text-gray-900 mb-3">{g.rotulo}</h3>
          <IntervalosFatores fatores={g.fatores} />
          <div class="overflow-x-auto mt-4">
            <table class="w-full text-xs text-gray-800" data-testid="tabela-{g.id}">
              <caption class="sr-only">{g.rotulo}: os fatores, o coeficiente e o intervalo</caption>
              <thead>
                <tr class="text-gray-600 border-b border-gray-200 text-left">
                  <th class="py-1 pr-3 font-medium">Fator</th>
                  <th class="py-1 px-2 font-medium text-right">ρ</th>
                  <th class="py-1 px-2 font-medium">Intervalo de 95%</th>
                  <th class="py-1 px-2 font-medium text-right">Escolas</th>
                  <th class="py-1 px-2 font-medium">Relação</th>
                  <th class="py-1 px-2 font-medium">Literatura</th>
                  <th class="py-1 px-2 font-medium text-right">ρ além do INSE</th>
                  <th class="py-1 px-2 font-medium">Além do INSE</th>
                  <th class="py-1 pl-2 font-medium text-right">Ano</th>
                </tr>
              </thead>
              <tbody>
                {#each g.fatores as f (f.id)}
                  <tr class="border-b border-gray-100 {f.tipo === 'a_carregar' ? 'text-gray-400' : ''}">
                    <td class="py-1 pr-3">{f.rotulo}</td>
                    <td class="py-1 px-2 text-right">{textoRho(f.rho)}</td>
                    <td class="py-1 px-2 whitespace-nowrap">{textoIc(f.ic95)}</td>
                    <td class="py-1 px-2 text-right">{f.n || "—"}</td>
                    <td class="py-1 px-2">{f.tipo === "a_carregar" ? "dado a carregar (indicador do INEP ainda não carregado)" : rotuloTipo(f)}{f.no_limite ? " · no limite" : ""}</td>
                    <td class="py-1 px-2">{textoConfirma(f) || (textoEsperado(f) ? `esperado: ${textoEsperado(f)}` : "")}</td>
                    <td class="py-1 px-2 text-right whitespace-nowrap">{f.parcial ? `${textoRho(f.parcial.rho)} (${textoIc(f.parcial.ic95)})` : ""}</td>
                    <td class="py-1 px-2" data-testid="tabela-parcial-{f.id}">{rotuloTipoParcial(f)}</td>
                    <td class="py-1 pl-2 text-right">{f.ano ?? "—"}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
        </section>
      {/each}
    {/if}

    <!-- #693 (épico #689): o mapa da rede no território -->
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" data-testid="secao-mapa">
      <div class="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h3 class="text-base font-bold text-gray-900">O mapa da rede</h3>
          <p class="text-xs text-gray-600">As escolas da rede no quintil do IDEB da rede nesta etapa (mais escuro, IDEB maior). Por baixo,
            nos municípios que o IBGE divide, os distritos, subdistritos ou bairros pela parte das escolas abaixo da média; ou os setores
            censitários pelo indicador escolhido. Clique numa escola para ver o cartão e a área de influência de 1 km.</p>
        </div>
        <label class="text-sm text-gray-700">Colorir os setores por
          <select bind:value={indicador} onchange={() => { camada = "setores"; carregarMapa(); }} class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-indicador">
            {#each INDICADORES as i (i.id)}<option value={i.id}>{i.label}</option>{/each}
          </select>
        </label>
      </div>
      {#if textoRecorte(mapa) && (camada === "setores" || !mapa?.divisoes)}<p class="text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded-md p-2" data-testid="aviso-recorte">{textoRecorte(mapa)}</p>{/if}
      {#if erroMapa}
        <p class="text-sm text-gray-700">{erroMapa}</p>
      {:else if mapa}
        <MapaRede {mapa} bind:camada onNivel={(n) => { nivel = n; camada = "areas"; carregarMapa(); }} />
      {:else}
        <p class="text-sm text-gray-500">Carregando o mapa…</p>
      {/if}
      <p class="text-xs text-gray-500">Para guardar o mapa como imagem, use a captura de tela do navegador.</p>
    </section>

    <!-- #880/#881 (épico #689): onde o IDEB perde, escola a escola -->
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" data-testid="secao-ideb-decomposto">
      <div>
        <h3 class="text-base font-bold text-gray-900">Onde o IDEB perde: o aprendizado ou o fluxo</h3>
        <p class="text-xs text-gray-600">Cada escola da rede com o IDEB separado em duas partes: a nota do SAEB (o aprendizado) e o rendimento (a
          aprovação, que cai com a reprovação e o abandono). Pela série, se o IDEB da rede mudou por ensinar mais ou por aprovar mais.
          <a class="text-blue-700 underline" href="/ideb/fluxo-redes">As redes em que o fluxo mais tira →</a></p>
      </div>
      {#if decomposto === null}
        <p class="text-sm text-gray-500">Carregando…</p>
      {:else if decomposto.erro === "sem"}
        <p class="text-sm text-gray-700" data-testid="sem-decomposto">Esta rede não tem {escolasRede} com o IDEB decomposto nesta etapa.</p>
      {:else if decomposto.erro}
        <p class="text-sm text-red-700">Não foi possível carregar a decomposição do IDEB desta rede.</p>
      {:else}
        <EscolasPorCaso dados={decomposto} onBaixar={baixarDecomposto} />
      {/if}
    </section>

    <!-- #694 (épico #689): as escolas nas pontas da rede -->
    {#if dados.extremos}
      <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3 quadro-imprimir" data-testid="secao-extremos">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h3 class="text-base font-bold text-gray-900">As escolas nas pontas da rede</h3>
            <p class="text-xs text-gray-600">As escolas de maior e de menor IDEB da rede nesta etapa, lado a lado, com o território, os alunos e a
              gestão de cada uma. É uma descrição, não uma causa: as escolas também diferem no que a base não mede.</p>
          </div>
          {#if dados.extremos.n_por_lado}
            <div class="flex gap-2 nao-imprimir">
              <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={baixarExtremos} data-testid="baixar-extremos">Baixar CSV</button>
              <button type="button" class="h-8 px-3 text-xs rounded-md border border-gray-300 bg-white hover:bg-gray-50" onclick={imprimirExtremos} data-testid="imprimir-extremos">Imprimir o quadro</button>
            </div>
          {/if}
        </div>
        {#if dados.extremos.n_por_lado}
          <p class="text-sm text-gray-900" data-testid="frase-extremos">{fraseExtremos(dados.extremos)}</p>
          <QuadroExtremos extremos={dados.extremos} grupos={dados.grupos} />
          {#if dados.aviso_cor}<p class="text-xs text-amber-900" data-testid="aviso-cor-extremos"><strong>Sobre a cor:</strong> {dados.aviso_cor}</p>{/if}
          <p class="text-xs text-gray-500">"Maiores vs. menores": a renda pela razão entre as médias dos dois grupos; os percentuais pela diferença em
            pontos percentuais; o INSE pela diferença em pontos. Escola sem o dado fica fora da média daquele fator.</p>
        {:else}
          <p class="text-sm text-gray-700" data-testid="sem-extremos">{dados.extremos.motivo}</p>
        {/if}
      </section>
    {/if}

    <!-- #695 (épico #689): a rede entre as redes da UF -->
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" data-testid="secao-entre-redes">
      <div class="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h3 class="text-base font-bold text-gray-900">A rede entre as redes{entre?.uf ? ` de ${entre.uf}` : ""}</h3>
          {#if rede === "municipal"}
          <p class="text-xs text-gray-600">Cada ponto é uma rede municipal com 15 escolas ou mais com IDEB nesta etapa, no seu ρ; o ponto
            grande e escuro é esta rede; a linha tracejada é a mediana. Ponto vazado: relação nula (o intervalo cruza o zero).</p>
          {/if}
        </div>
        {#if rede === "municipal"}
        <label class="text-sm text-gray-700">Comparar com
          <select bind:value={porteFiltro} onchange={carregarEntre} class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-porte">
            <option value="todos">todas as redes da UF</option>
            <option value="mesmo">só as do mesmo porte</option>
          </select>
        </label>
        {/if}
      </div>
      {#if rede !== "municipal"}
        <p class="text-sm text-gray-700" data-testid="entre-so-municipal">A comparação entre as redes é a das redes municipais da UF.
          Para ver esta rede entre as outras redes estaduais, use o <a class="text-blue-700 underline" href={`/uf/mapa?uf=${uf}&rede=estadual&indicador=ideb${etapa !== "anos_iniciais" ? `&etapa=${etapa}` : ""}`}>mapa da UF</a>.</p>
      {:else if !entre}
        <p class="text-sm text-gray-500">Carregando a comparação…</p>
      {:else if entre.erro}
        <p class="text-sm text-gray-700">Não foi possível carregar a comparação entre as redes.</p>
      {:else if !entre.calculado}
        <p class="text-sm text-gray-700" data-testid="entre-nao-calculado">{entre.motivo}</p>
      {:else}
        <p class="text-xs text-gray-600" data-testid="entre-contagem">{entre.n_redes} redes no grupo · calculado em {String(entre.calculado_em).slice(0, 10)}</p>
        <ul class="space-y-4">
          {#each fatoresEntre as f (f.id)}
            <li class="grid grid-cols-1 sm:grid-cols-[minmax(0,1fr)_360px] gap-x-4 items-center" data-testid="entre-{f.id}">
              <div class="text-sm">
                <span class="text-gray-900">{f.rotulo}</span>
                <span class="block text-xs text-gray-600">{fraseFatorRedes(f, entre.uf)}</span>
                <span class="block text-xs text-gray-800">Esta rede: {textoPosicao(f)}</span>
                {#if f.fogem?.length}
                  <span class="block text-xs text-gray-600" data-testid="fogem-{f.id}">Fogem do padrão:
                    {#each f.fogem as r, i (r.codigo_ibge)}{i ? ", " : ""}<a class="text-blue-700 underline" href={endereco({ codigoIbge: r.codigo_ibge, etapa })}>{r.municipio}</a> ({textoRho(r.rho)}){/each}
                  </span>
                {/if}
              </div>
              <FaixaRedes fator={f} codigoIbge={String(codigoIbge)} nome={nomeMunicipio} />
            </li>
          {/each}
        </ul>
      {/if}
    </section>

    <section class="text-xs text-gray-600 space-y-1" data-testid="metodo">
      <p>
        <strong>Como se lê:</strong> ρ é a correlação de Spearman entre o fator e o IDEB das escolas da rede (de −1 a +1). A barra é o
        intervalo de 95% (1.000 reamostragens das escolas): quando ela cruza o zero, a relação é nula; o ponto vazado marca esses casos.
        "Confirma a literatura" quer dizer que a direção é a esperada pelos estudos; "contraintuitiva", a oposta. A linha cinza mais fina embaixo é o mesmo fator <strong>além do INSE</strong>: a correlação parcial,
        controlando o nível socioeconômico da escola. Se ela cruza o zero, a relação "some com o INSE": o fator acompanha o IDEB porque anda
        junto com o nível socioeconômico. A parcial controla só o INSE, não os outros fatores. <strong>No limite</strong>: uma ponta do intervalo fica a menos de 0,03 do zero, e o
        tipo pode mudar com outra reamostragem (por exemplo, ao refazer a conta no R). Redes com menos de
        {dados.min_escolas} escolas com IDEB não têm a leitura.
      </p>
      <p>
        O território é o do setor censitário de cada escola (Censo 2022). A ideia vem do trabalho de Iago Epifânio, "Mapeamento
        multidimensional das condições territoriais, institucionais e socioeconômicas das notas do IDEB da rede municipal de São José dos
        Campos – SP" (TGI, Geografia, FFLCH-USP, 2025). Detalhes em <a href="/fontes" class="text-blue-700 hover:underline">Fontes e metodologia</a>.
      </p>
    </section>
  {/if}
</div>

<style>
  @media print {
    :global(body.imprimindo-extremos *) { visibility: hidden; }
    :global(body.imprimindo-extremos .quadro-imprimir),
    :global(body.imprimindo-extremos .quadro-imprimir *) { visibility: visible; }
    :global(body.imprimindo-extremos .quadro-imprimir) { position: absolute; left: 0; top: 0; width: 100%; box-shadow: none; border: 0; }
    :global(body.imprimindo-extremos .nao-imprimir) { display: none; }
  }
</style>
