<!-- src/features/schools/pages/MercadoPontoPage.svelte -->
<script>
  // #634 (fase 2 da #429): "vale abrir uma unidade aqui?". Público.
  // /mercado?lat=&lon=&raio= (o ponto e o raio no endereço). O município
  // (autocomplete) enquadra o mapa; a camada guia mostra os setores do Censo
  // 2022 pela faixa de idade escolhida ou pela renda; um clique escolhe o
  // ponto e a leitura (a mesma do mercado em volta da escola) aparece abaixo.
  import { onMount } from "svelte";
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import InputAutocomplete from "@/shared/ui/components/InputAutocomplete.svelte";
  import { fetchMunicipioSuggestions } from "../api/autocompleteApi.js";
  import { getMercadoPonto, getMercadoMunicipio, getMercadoLonge } from "../api/schoolApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import MercadoPontoMap from "../components/mercado/MercadoPontoMap.svelte";
  import MercadoLeitura from "../components/mercado/MercadoLeitura.svelte";
  import { raioTxt, CAMADAS, RAMPA, SEM_DADO, rotulosClasses, OFERTA_CAMADA, textoLonge, textoLongeSemCoordenada } from "../utils/mercado.js";

  let municipioTexto = $state("");
  let caixa = $state(null);
  let centro = $state(null);
  let ponto = $state(null);
  let raio = $state(1000);
  let camada = $state("idade_0_4");
  let m = $state(null);
  let loading = $state(false);
  let error = $state(null);
  let legenda = $state({ limites: [], camada: "idade_0_4" });
  // #646 (QV-04 da P6): o município e a vista no endereço
  let ibge = $state(null);
  let zoom = $state(null);
  let vista = null;
  // #645 (QV-03 da P6): as crianças do município longe de uma escola com a etapa
  let longe = $state(null);
  let carregandoLonge = $state(false);
  let destacar = $state(true);
  // #1088 (MV-02): a escola sem coordenada no Censo cujo lugar o mantenedor
  // marca no mapa (vem do mercado da escola, ?inep=)
  let inepEscola = $state(null);
  const destaque = $derived(destacar && longe?.camada === camada ? new Set(longe.setores_longe) : null);

  async function carregarLonge() {
    longe = null;
    if (!ibge || camada === "renda") return;
    carregandoLonge = true;
    try { longe = await getMercadoLonge(ibge, camada); } catch { longe = null; } finally { carregandoLonge = false; }
  }

  const escolasMapa = $derived((m?.concorrentes ?? []).map((c) => ({ ...c, rede: "privada" })).concat(m?.publicas ?? []));
  const rotulos = $derived(rotulosClasses(legenda.limites, legenda.camada));

  function poeNoEndereco() {
    const u = new URL(window.location.href);
    if (ponto) { u.searchParams.set("lat", String(ponto.latitude)); u.searchParams.set("lon", String(ponto.longitude)); }
    if (ibge) u.searchParams.set("ibge", ibge);
    if (inepEscola) u.searchParams.set("inep", inepEscola);
    if (vista) { u.searchParams.set("c", `${vista[0][0]},${vista[0][1]}`); u.searchParams.set("z", String(vista[1])); }
    u.searchParams.set("raio", String(raio));
    u.searchParams.set("camada", camada);
    window.history.replaceState(window.history.state, "", u.pathname + u.search);
  }

  async function carregar() {
    if (!ponto) return;
    loading = true; error = null;
    try {
      m = await getMercadoPonto(ponto.latitude, ponto.longitude, raio, ...(inepEscola ? [inepEscola] : []));
      if (m?.municipio?.codigo_ibge && m.municipio.codigo_ibge !== ibge) { ibge = m.municipio.codigo_ibge; carregarLonge(); }
      poeNoEndereco();
    } catch (err) {
      m = null;
      error = err instanceof ApiError ? err.message : "Erro ao carregar o mercado em volta do ponto.";
    } finally { loading = false; }
  }

  async function escolherMunicipio(city) {
    try {
      const r = await getMercadoMunicipio(city.codigo_ibge);
      caixa = r.bbox;
      ibge = String(city.codigo_ibge);
      poeNoEndereco();
      carregarLonge();
    } catch { error = "Não foi possível abrir o mapa deste município."; }
  }

  function escolherPonto(lat, lon) { ponto = { latitude: lat, longitude: lon }; carregar(); }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    const lat = Number(p.get("lat")), lon = Number(p.get("lon")), r = Number(p.get("raio"));
    if ([500, 1000, 2000].includes(r)) raio = r;
    if (CAMADAS.some((c) => c.id === p.get("camada"))) camada = p.get("camada");
    if (/^\d{8}$/.test(p.get("inep") ?? "")) inepEscola = p.get("inep");
    // #646: o município e a vista do link
    const c = (p.get("c") ?? "").split(",").map(Number), z = Number(p.get("z"));
    if (c.length === 2 && c.every(Number.isFinite)) { centro = c; if (Number.isFinite(z) && z > 0) zoom = z; }
    if (/^\d{7}$/.test(p.get("ibge") ?? "")) {
      ibge = p.get("ibge");
      if (!centro && p.get("lat") == null) getMercadoMunicipio(ibge).then((r) => { caixa = r.bbox; municipioTexto = r.nome; }).catch(() => {});
      carregarLonge();
    }
    if (p.get("lat") != null && Number.isFinite(lat) && Number.isFinite(lon)) {
      ponto = { latitude: lat, longitude: lon };
      centro = [lat, lon];
      carregar();
    }
  });
</script>

<div class="space-y-6">
  <header>
    <h1 class="text-2xl font-bold text-gray-900">Vale abrir aqui? O mercado em volta de um ponto</h1>
    {#if inepEscola}
      <div class="mt-2 text-sm text-blue-900 bg-blue-50 border border-blue-200 rounded-md p-3 space-y-1" data-testid="marcar-escola">
        <p>
          <strong>{m?.escola?.escola ?? `A escola ${inepEscola}`}</strong> não tem coordenada no Censo Escolar.
          Aproxime o mapa e clique onde ela fica: a leitura abaixo vira o mercado em volta dela, sem ela entre os concorrentes
          e com as unidades da mesma mantenedora à parte.
        </p>
        {#if m?.escola && m.escola.mesmo_municipio === false}
          <p class="text-amber-800" data-testid="outro-municipio">O ponto marcado fica em outro município que o da escola no Censo: confira o lugar.</p>
        {/if}
        <p class="text-xs text-gray-600">O ponto fica só no endereço desta página: o EduMaps não grava nem corrige o Censo.</p>
      </div>
    {:else}
      <p class="text-sm text-gray-600 mt-1">Escolha o município, aproxime o mapa e clique onde pensa em abrir uma unidade.</p>
    {/if}
  </header>

  <div class="flex flex-wrap items-end gap-4">
    <div class="min-w-64">
      <InputAutocomplete id="municipio-mercado" label="Município" placeholder="Digite o nome do município"
        bind:value={municipioTexto} fetchSuggestions={fetchMunicipioSuggestions}
        getOptionLabel={(c) => c.nome} getOptionKey={(c) => c.codigo_ibge}
        noResultsText="Nenhum município encontrado" onSelect={escolherMunicipio}>
        {#snippet option(c)}<span>{c.nome}</span><span class="text-gray-400">{" · "}{c.uf}</span>{/snippet}
      </InputAutocomplete>
    </div>
    <label class="text-sm text-gray-600">Camada do mapa
      <select class="block h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={camada}
        onchange={() => { poeNoEndereco(); carregarLonge(); }} data-testid="camada">
        {#each CAMADAS as c (c.id)}<option value={c.id}>{c.rotulo}</option>{/each}
      </select>
    </label>
    <div class="flex items-center gap-2 text-sm" role="group" aria-label="Raio">
      <span class="text-gray-600">Raio:</span>
      {#each [500, 1000, 2000] as r (r)}
        <button type="button" onclick={() => { raio = r; carregar(); }} aria-pressed={raio === r} data-testid="raio-{r}"
          class="px-3 py-1 rounded-md border {raio === r ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700 hover:bg-gray-100'}">{raioTxt(r)}</button>
      {/each}
    </div>
  </div>

  <section class="bg-white border border-gray-200 rounded-card shadow-card p-3">
    <MercadoPontoMap {centro} {zoom} {caixa} {camada} {ponto} {raio} {destaque} escolas={escolasMapa} onPick={escolherPonto}
      onLegenda={(l) => (legenda = l)} onVista={(c, z) => { vista = [c, z]; poeNoEndereco(); }} />
    <div class="flex flex-wrap items-center gap-3 mt-2 text-xs text-gray-700" data-testid="legenda-camada">
      <span class="font-medium">{CAMADAS.find((c) => c.id === camada)?.rotulo}:</span>
      {#each rotulos as r, i (r)}
        <span class="inline-flex items-center gap-1"><span class="inline-block w-4 h-3 rounded-sm" style={`background:${RAMPA[i]}`}></span>{r}</span>
      {/each}
      <span class="inline-flex items-center gap-1"><span class="inline-block w-4 h-3 rounded-sm" style={`background:${SEM_DADO}`}></span>sem dado</span>
      <span class="text-gray-500">(classes pelos setores visíveis; setores do Censo 2022)</span>
    </div>
    {#if legenda.escolas != null}
      <!-- #641 (QM-03 da P3): o que os pontos do mapa são -->
      <div class="flex flex-wrap items-center gap-3 mt-1 text-xs text-gray-700" data-testid="legenda-oferta">
        <span class="font-medium">Pontos: {legenda.escolas} {legenda.escolas === 1 ? "escola" : "escolas"} com {OFERTA_CAMADA[legenda.camada]} na área (tamanho pelas matrículas):</span>
        {#if legenda.camada !== "renda"}<span class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#2a78d6"></span>pública</span>{/if}
        <span class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#eb6834"></span>privada</span>
        <span class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#1baf7a"></span>conveniada</span>
      </div>
    {/if}
  </section>

  {#if ibge && camada !== "renda"}
    <!-- #645 (QV-03 da P6): as crianças longe da oferta da etapa -->
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-4" data-testid="longe">
      {#if carregandoLonge}
        <p class="text-sm text-gray-500">Calculando as crianças longe da oferta… (em cidades grandes, alguns segundos)</p>
      {:else if longe}
        <p class="text-sm text-gray-800" data-testid="texto-longe">{textoLonge(longe)}</p>
        {#if longe.escolas_sem_coordenada > 0}
          <!-- #1087 (MV-01): as escolas sem coordenada, fora da conta -->
          <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded-md px-3 py-2 mt-2" data-testid="longe-sem-coordenada">
            {textoLongeSemCoordenada(longe)}
          </p>
        {/if}
        <label class="inline-flex items-center gap-2 text-xs text-gray-700 mt-2">
          <input type="checkbox" bind:checked={destacar} data-testid="destacar-longe" />
          Destacar no mapa os setores a mais de 1 km (contorno tracejado)
        </label>
        <p class="text-xs text-gray-500 mt-1">
          Distância em linha reta do ponto de cada setor do Censo 2022 até a escola mais próxima com {longe.etapa}: as
          {longe.escolas_etapa} do município{longe.escolas_entorno ? ` e ${longe.escolas_entorno} dos municípios vizinhos (a criança atravessa a divisa)` : ""}. Ignora barreiras
          e vagas: perto não é ter vaga. {longe.camada === "idade_0_4" ? "A faixa de 0 a 4 anos inclui a idade da pré-escola." : ""}
        </p>
      {/if}
    </section>
  {/if}

  {#if loading}
    <p class="text-gray-500 text-center py-8">Carregando…</p>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4" role="alert">{error}</div>
  {:else if m}
    <p class="text-sm text-gray-700" data-testid="ponto-municipio">
      Ponto em {m.municipio.nome} ({m.municipio.uf}) · {m.ponto.latitude.toFixed(5)}, {m.ponto.longitude.toFixed(5)} · raio de {raioTxt(m.raio_m)}
    </p>
    <MercadoLeitura {m} comMapa={false} ehPonto={true} />
  {:else}
    <p class="text-sm text-gray-500" data-testid="sem-ponto">Clique no mapa para ver quem mora em volta, quem atende e os concorrentes.</p>
  {/if}
  <FonteDado tela="mercado" class="pt-2" />
</div>
