<!-- src/features/schools/pages/MercadoPage.svelte -->
<script>
  // #429 (AN-10 da P3): "quantas crianças em idade escolar há em volta da
  // unidade, e quem as atende?". Público. /escola/mercado?inep=X&raio=1000
  // (o raio fica no endereço). A demanda (Censo 2022 por setor, ponderado
  // pela área), a oferta por rede e os concorrentes privados, com o mapa.
  import { onMount } from "svelte";
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { getSchoolMercado } from "../api/schoolApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import MercadoLeitura from "../components/mercado/MercadoLeitura.svelte";
  import { raioTxt, REDE_ROTULO } from "../utils/mercado.js";

  let inep = $state(null);
  let raio = $state(1000);
  let m = $state(null);
  let loading = $state(true);
  let error = $state(null);


  async function carregar() {
    loading = true; error = null;
    try {
      m = await getSchoolMercado(inep, raio);
      const u = new URL(window.location.href);
      u.searchParams.set("raio", String(raio));
      window.history.replaceState(window.history.state, "", u.pathname + u.search);
    } catch (err) {
      m = null;
      error = err instanceof ApiError ? err.message : "Erro ao carregar o mercado em volta da escola.";
    } finally { loading = false; }
  }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    inep = p.get("inep");
    const r = Number(p.get("raio"));
    if ([500, 1000, 2000].includes(r)) raio = r;
    if (!inep) { loading = false; error = "Código INEP não informado (?inep=XXXXXXXX)."; return; }
    carregar();
  });
</script>

<div class="space-y-6">
  <header class="flex items-center justify-between flex-wrap gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">O mercado em volta da escola</h1>
      {#if m?.escola}
        <p class="text-sm text-gray-600 mt-1" data-testid="mercado-escola">
          {m.escola.escola} · {REDE_ROTULO[m.escola.rede] ?? m.escola.rede}{m.escola.bairro ? ` · ${m.escola.bairro}` : ""} · INEP {inep}
        </p>
      {/if}
    </div>
    {#if inep}
      <div class="flex gap-2">
        {#if m?.escola?.latitude != null}
          <!-- #634: a fase 2, um ponto livre a partir desta escola -->
          <a href={`/mercado?lat=${m.escola.latitude.toFixed(5)}&lon=${m.escola.longitude.toFixed(5)}&raio=${raio}`} data-testid="link-explorar"
            class="px-3 py-2 text-sm font-medium rounded-md border border-blue-300 text-blue-800 bg-blue-50 hover:bg-blue-100">Explorar outro ponto →</a>
        {/if}
        <a href={`/escola/perfil?inep=${inep}`} class="px-3 py-2 text-sm font-medium rounded-md border border-gray-300 text-gray-700 hover:bg-gray-100">← Perfil da escola</a>
      </div>
    {/if}
  </header>

  <div class="flex items-center gap-2 text-sm" role="group" aria-label="Raio">
    <span class="text-gray-600">Raio em volta da escola:</span>
    {#each [500, 1000, 2000] as r (r)}
      <button type="button" onclick={() => { raio = r; carregar(); }} aria-pressed={raio === r} data-testid="raio-{r}"
        class="px-3 py-1 rounded-md border {raio === r ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700 hover:bg-gray-100'}">{raioTxt(r)}</button>
    {/each}
  </div>

  {#if loading}
    <p class="text-gray-500 text-center py-12">Carregando…</p>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4" role="alert">{error}</div>
  {:else if m?.erro === "sem_coordenada"}
    <!-- #1088 (MV-02): um terço das privadas não tem o ponto no Censo; o
         mercado do ponto responde, com o lugar que o mantenedor marca -->
    <div class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded-md p-4 space-y-3" data-testid="sem-coordenada">
      <p>
        Esta escola não tem coordenada no Censo Escolar, então o EduMaps não sabe onde ela fica. Isso acontece com
        cerca de uma em cada três escolas privadas.
      </p>
      <p>
        Você pode marcar no mapa{m.escola?.municipio ? ` de ${m.escola.municipio}` : ""} onde a escola fica: a leitura do
        entorno é a mesma, e as unidades da mesma mantenedora ficam à parte.
      </p>
      {#if m.escola?.co_municipio}
        <a href={`/mercado?ibge=${m.escola.co_municipio}&inep=${inep}&raio=${raio}`} data-testid="link-marcar-escola"
          class="inline-block px-3 py-2 text-sm font-medium rounded-md bg-blue-700 text-white hover:bg-blue-800">
          Marcar no mapa onde a escola fica
        </a>
      {/if}
    </div>
  {:else if m}
    <MercadoLeitura {m} />
  {/if}
  <FonteDado tela="mercado" class="pt-2" />
</div>
