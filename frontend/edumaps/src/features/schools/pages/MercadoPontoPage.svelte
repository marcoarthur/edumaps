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
  import { getMercadoPonto, getMercadoMunicipio } from "../api/schoolApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import MercadoPontoMap from "../components/mercado/MercadoPontoMap.svelte";
  import MercadoLeitura from "../components/mercado/MercadoLeitura.svelte";
  import { raioTxt, CAMADAS, RAMPA, SEM_DADO, rotulosClasses, OFERTA_CAMADA } from "../utils/mercado.js";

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

  const escolasMapa = $derived((m?.concorrentes ?? []).map((c) => ({ ...c, rede: "privada" })).concat(m?.publicas ?? []));
  const rotulos = $derived(rotulosClasses(legenda.limites, legenda.camada));

  function poeNoEndereco() {
    const u = new URL(window.location.href);
    if (ponto) { u.searchParams.set("lat", String(ponto.latitude)); u.searchParams.set("lon", String(ponto.longitude)); }
    u.searchParams.set("raio", String(raio));
    u.searchParams.set("camada", camada);
    window.history.replaceState(window.history.state, "", u.pathname + u.search);
  }

  async function carregar() {
    if (!ponto) return;
    loading = true; error = null;
    try {
      m = await getMercadoPonto(ponto.latitude, ponto.longitude, raio);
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
    } catch { error = "Não foi possível abrir o mapa deste município."; }
  }

  function escolherPonto(lat, lon) { ponto = { latitude: lat, longitude: lon }; carregar(); }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    const lat = Number(p.get("lat")), lon = Number(p.get("lon")), r = Number(p.get("raio"));
    if ([500, 1000, 2000].includes(r)) raio = r;
    if (CAMADAS.some((c) => c.id === p.get("camada"))) camada = p.get("camada");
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
    <p class="text-sm text-gray-600 mt-1">Escolha o município, aproxime o mapa e clique onde pensa em abrir uma unidade.</p>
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
        onchange={() => ponto && poeNoEndereco()} data-testid="camada">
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
    <MercadoPontoMap {centro} {caixa} {camada} {ponto} {raio} escolas={escolasMapa} onPick={escolherPonto} onLegenda={(l) => (legenda = l)} />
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
