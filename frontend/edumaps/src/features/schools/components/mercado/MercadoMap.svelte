<script>
  // src/features/schools/components/mercado/MercadoMap.svelte
  // #429: o raio em volta da escola e as escolas dele. Cores por rede, numa
  // paleta categórica validada (todos os pares): pública azul, privada
  // laranja, conveniada verde-água; a escola do centro é o marcador escuro.
  // A tabela dos concorrentes, abaixo, é a leitura em texto do mesmo mapa.
  import LeafletMap from "@/features/map/components/LeafletMap.svelte";
  import L from "leaflet";

  /** @type {{ escola: object, raio: number, escolas: Array<object>, height?: string }} */
  let { escola, raio, escolas = [], height = "360px" } = $props();

  const COR = { publica: "#2a78d6", privada: "#eb6834", privada_conveniada: "#1baf7a" };
  const grupo = (e) => (e.rede === "privada" ? (e.conveniada ? "privada_conveniada" : "privada") : "publica");
  // #636: as unidades da mesma mantenedora, em vazado escuro (forma, não só cor)
  let camadas = [];

  function desenhar(map) {
    camadas.forEach((c) => map.removeLayer(c));
    camadas = [];
    const centro = [escola.latitude, escola.longitude];
    const circ = L.circle(centro, { radius: raio, color: "#1f1f1d", weight: 1.5, fill: true, fillOpacity: 0.04, dashArray: "4 4" }).addTo(map);
    camadas.push(circ);
    for (const e of escolas) {
      if (e.latitude == null || e.cod_inep === escola.cod_inep) continue;
      const estilo = e.mesma_mantenedora
        ? { radius: 6, color: "#1f1f1d", weight: 2.5, fillColor: "#fcfcfb", fillOpacity: 1 }
        : { radius: 6, color: "#fcfcfb", weight: 2, fillColor: COR[grupo(e)], fillOpacity: 1 };
      camadas.push(L.circleMarker([e.latitude, e.longitude], estilo)
        .bindTooltip(`${e.escola}${e.distancia_m != null ? ` · ${e.distancia_m.toLocaleString("pt-BR")} m` : ""}`).addTo(map));
    }
    camadas.push(L.circleMarker(centro, { radius: 8, color: "#fcfcfb", weight: 2, fillColor: "#1f1f1d", fillOpacity: 1 })
      .bindTooltip(`${escola.escola} (esta escola)`).addTo(map));
    // o contêiner pode ainda não ter o tamanho final: mede de novo e enquadra o raio
    map.invalidateSize();
    map.fitBounds(circ.getBounds(), { padding: [20, 20] });
    setTimeout(() => { map.invalidateSize(); map.fitBounds(circ.getBounds(), { padding: [20, 20] }); }, 150);
  }

  let mapa = $state(null);
  $effect(() => { if (mapa && escola && raio && escolas) desenhar(mapa); });
</script>

<div data-testid="mercado-mapa">
  <LeafletMap center={[escola.latitude, escola.longitude]} zoom={14} {height} onMapReady={(m) => (mapa = m)} />
  <ul class="flex flex-wrap gap-3 text-xs text-gray-700 mt-2">
    <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#1f1f1d"></span>Esta escola</li>
    <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#2a78d6"></span>Pública</li>
    <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#eb6834"></span>Privada</li>
    <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full" style="background:#1baf7a"></span>Privada conveniada</li>
    {#if escolas.some((e) => e.mesma_mantenedora)}
      <li class="inline-flex items-center gap-1"><span class="inline-block w-3 h-3 rounded-full border-2" style="border-color:#1f1f1d;background:#fcfcfb"></span>Mesma mantenedora</li>
    {/if}
  </ul>
</div>
