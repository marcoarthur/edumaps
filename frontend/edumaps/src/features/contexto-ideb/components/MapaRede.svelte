<script>
  // src/features/contexto-ideb/components/MapaRede.svelte
  // #693 (épico #689): o mapa da rede no território, como nos mapas do TGI.
  // Os setores censitários coloridos por um indicador (5 classes pelos
  // quintis do município, um tom só) e as escolas da rede por cima: cheia na
  // média do IDEB da rede ou acima, vazada abaixo, cinza sem IDEB. Clicar na
  // escola abre o cartão e desenha o círculo de 1 km (a área de influência).
  import LeafletMap from "@/features/map/components/LeafletMap.svelte";
  import L from "leaflet";
  import { corClasse, formatarIndicador, legendaQuintis, textoClasseEscola, INDICADORES } from "../utils/contexto.js";

  /** @type {{ mapa: object, height?: string }} */
  let { mapa, height = "520px" } = $props();

  const COR_ESCOLA = "#c2410c";
  let mapRef = $state(null);
  let escolhida = $state(null);
  // camadas desenhadas de forma imperativa (não reativas)
  let camadas = [];
  let circulo = null;

  const rotulo = $derived(INDICADORES.find((i) => i.id === mapa?.indicador)?.label ?? "");
  const legenda = $derived(legendaQuintis(mapa?.cortes, mapa?.indicador));

  function limpar() {
    for (const c of camadas) c.remove();
    camadas = [];
    circulo?.remove();
    circulo = null;
  }

  function desenhar() {
    if (!mapRef || !mapa) return;
    limpar();
    const setores = L.geoJSON(mapa.setores, {
      style: (f) => ({ color: "#ffffff", weight: 0.5, fillColor: corClasse(f.properties.classe), fillOpacity: 0.75 }),
      onEachFeature: (f, layer) => layer.bindTooltip(`${rotulo}: ${formatarIndicador(mapa.indicador, f.properties.valor)}`, { sticky: true }),
    }).addTo(mapRef);
    camadas.push(setores);
    const pontos = [];
    for (const e of mapa.escolas ?? []) {
      if (e.lat == null || e.lon == null) continue;
      const sem = e.classe === "sem_ideb";
      const m = L.circleMarker([e.lat, e.lon], {
        radius: 6, weight: 2, color: sem ? "#6b7280" : COR_ESCOLA,
        fillColor: e.classe === "media_ou_acima" ? COR_ESCOLA : "#ffffff", fillOpacity: sem ? 0.6 : 1,
      }).addTo(mapRef);
      m.on("click", () => escolher(e));
      camadas.push(m);
      pontos.push([e.lat, e.lon]);
    }
    // enquadra as escolas (onde está a rede); sem escolas, o município
    try {
      mapRef.invalidateSize();
      if (pontos.length >= 2) mapRef.fitBounds(L.latLngBounds(pontos), { padding: [24, 24] });
      else if (setores.getBounds().isValid()) mapRef.fitBounds(setores.getBounds(), { padding: [16, 16] });
    } catch { /* sem limites */ }
  }

  function escolher(e) {
    escolhida = e;
    circulo?.remove();
    circulo = null;
    if (e.area_1km && mapRef) {
      circulo = L.circle([e.lat, e.lon], { radius: 1000, color: "#111827", weight: 1.5, dashArray: "4 4", fill: false }).addTo(mapRef);
    }
  }

  $effect(() => {
    if (mapRef && mapa) desenhar();
  });
</script>

<div class="space-y-3" data-testid="mapa-rede">
  <div class="relative rounded-card overflow-hidden border border-gray-200" style:height>
    <LeafletMap {height} onMapReady={(m) => { mapRef = m; }} />
  </div>
  <div class="flex flex-wrap gap-x-6 gap-y-2 text-xs text-gray-700">
    <div data-testid="legenda-setores">
      <p class="font-semibold mb-1">{rotulo} no setor</p>
      <ul class="space-y-0.5">
        {#each legenda as l (l.classe)}
          <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corClasse(l.classe)}></span>{l.texto}</li>
        {/each}
        <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corClasse(null)}></span>sem dado (suprimido pelo IBGE)</li>
      </ul>
    </div>
    <div data-testid="legenda-escolas">
      <p class="font-semibold mb-1">Escolas da {mapa?.rede === "estadual" ? "rede estadual" : "rede municipal"}</p>
      <ul class="space-y-0.5">
        <li class="flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full border-2" style:background-color={COR_ESCOLA} style:border-color={COR_ESCOLA}></span>{textoClasseEscola("media_ou_acima")} ({mapa.resumo?.media_ou_acima ?? 0})</li>
        <li class="flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full border-2 bg-white" style:border-color={COR_ESCOLA}></span>{textoClasseEscola("abaixo")} ({mapa.resumo?.abaixo ?? 0})</li>
        <li class="flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full border-2 border-gray-500 bg-gray-300"></span>{textoClasseEscola("sem_ideb")} ({mapa.resumo?.sem_ideb ?? 0})</li>
      </ul>
      {#if mapa.media_ideb != null}<p class="mt-1 text-gray-600">Média do IDEB das escolas da rede: {mapa.media_ideb.toLocaleString("pt-BR")} ({mapa.edicao_ideb})</p>{/if}
      {#if mapa.resumo?.sem_setor}<p class="text-gray-600" data-testid="sem-setor">{mapa.resumo.sem_setor} {mapa.resumo.sem_setor === 1 ? "escola fica" : "escolas ficam"} fora do mapa: sem coordenada ou fora do município.</p>{/if}
    </div>
  </div>
  {#if escolhida}
    <div class="bg-white border border-gray-200 rounded-card shadow-card p-4 text-sm" data-testid="cartao-escola">
      <p class="font-semibold text-gray-900">{escolhida.escola}</p>
      <p class="text-gray-700">IDEB {escolhida.ideb != null ? escolhida.ideb.toLocaleString("pt-BR") : "—"} · {textoClasseEscola(escolhida.classe)}</p>
      <ul class="text-xs text-gray-600 mt-1">
        {#each INDICADORES as i (i.id)}<li>{i.label} no setor: {formatarIndicador(i.id, escolhida[i.id])}</li>{/each}
      </ul>
      <p class="text-xs text-gray-600 mt-1" data-testid="area-escola">
        {escolhida.area_1km ? "O círculo tracejado é a área de influência de 1 km da escola." : "Área de influência não calculada para esta escola."}
      </p>
      <a href={`/escola/panel?inep=${escolhida.co_entidade}`} class="text-xs text-blue-700 underline">Abrir o painel da escola →</a>
    </div>
  {/if}
</div>
