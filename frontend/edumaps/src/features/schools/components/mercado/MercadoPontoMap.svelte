<script>
  // src/features/schools/components/mercado/MercadoPontoMap.svelte
  // #634 (fase 2 da #429): o mapa da cidade para escolher o ponto. A camada
  // guia são os setores do Censo 2022 da área visível (a partir do zoom 9; o
  // servidor recusa mais de 3.000 setores, e aí o mapa pede para aproximar),
  // coloridos pela camada escolhida em 5 classes pelos quantis do que está na
  // tela (rampa sequencial azul; setor sem dado em cinza). Um clique escolhe
  // o ponto; o raio e as escolas da leitura aparecem por cima.
  import LeafletMap from "@/features/map/components/LeafletMap.svelte";
  import L from "leaflet";
  import { getMercadoSetores, getMercadoEscolas } from "../../api/schoolApi.js";
  import { classes, corDaClasse, raioPonto } from "../../utils/mercado.js";

  /** @type {{ centro?: number[]|null, caixa?: number[]|null, camada: string, ponto?: {latitude:number,longitude:number}|null,
   *   raio?: number, escolas?: Array<object>, onPick: (lat:number, lon:number) => void, onLegenda?: (l:object) => void, height?: string }} */
  let { centro = null, zoom = null, caixa = null, camada, ponto = null, raio = 1000, escolas = [], onPick, onLegenda, onVista,
    destaque = null, height = "420px" } = $props();   // #645: destaque = Set dos setores longe; #646: zoom e onVista

  const ZOOM_MIN = 9;
  const COR = { publica: "#2a78d6", privada: "#eb6834", privada_conveniada: "#1baf7a" };
  let mapa = $state(null);
  let setoresLayer = null, ofertaLayer = null, pontoLayers = [], pedido = 0, timer = null;
  let aviso = $state("");

  // #645: os setores longe da oferta ganham o contorno escuro tracejado
  let limitesAtuais = [];
  function estiloSetor(f, lim) {
    limitesAtuais = lim;
    const longe = destaque?.has?.(f.properties.setor);
    return longe
      ? { color: "#1f1f1d", weight: 1.8, dashArray: "3 3", fillColor: corDaClasse(f.properties.valor, lim), fillOpacity: 0.7 }
      : { color: "#fcfcfb", weight: 0.5, fillColor: corDaClasse(f.properties.valor, lim), fillOpacity: 0.55 };
  }

  function grupo(e) { return e.rede === "privada" ? (e.conveniada ? "privada_conveniada" : "privada") : "publica"; }

  async function carregarSetores() {
    if (!mapa) return;
    if (mapa.getZoom() < ZOOM_MIN) {
      if (setoresLayer) { mapa.removeLayer(setoresLayer); setoresLayer = null; }
      if (ofertaLayer) { mapa.removeLayer(ofertaLayer); ofertaLayer = null; }
      aviso = "Aproxime o mapa para ver os setores do Censo 2022.";
      onLegenda?.({ limites: [], camada, escolas: null });
      return;
    }
    const b = mapa.getBounds();
    const meu = ++pedido;
    try {
      const r = await getMercadoSetores([b.getWest(), b.getSouth(), b.getEast(), b.getNorth()].map((x) => x.toFixed(5)), camada);
      if (meu !== pedido) return;
      const lim = classes(r.setores.map((s) => s.valor));
      if (setoresLayer) mapa.removeLayer(setoresLayer);
      setoresLayer = L.geoJSON({ type: "FeatureCollection", features: r.setores.map((s) => ({ type: "Feature", geometry: s.geometria, properties: { valor: s.valor, setor: s.setor } })) }, {
        style: (f) => estiloSetor(f, lim),
        interactive: false,
      }).addTo(mapa);
      setoresLayer.bringToBack();
      aviso = "";
      // #641 (QM-03 da P3): a oferta da etapa na área visível, por cima dos setores
      let nEscolas = null;
      try {
        const o = await getMercadoEscolas([b.getWest(), b.getSouth(), b.getEast(), b.getNorth()].map((x) => x.toFixed(5)), camada);
        if (meu !== pedido) return;
        if (ofertaLayer) mapa.removeLayer(ofertaLayer);
        const max = Math.max(0, ...o.escolas.map((e) => e.matriculas));
        ofertaLayer = L.layerGroup(o.escolas.map((e) => L.circleMarker([e.latitude, e.longitude], {
          radius: raioPonto(e.matriculas, max), color: "#fcfcfb", weight: 1.5, fillColor: COR[grupo(e)], fillOpacity: 0.9,
        }).bindTooltip(`${e.escola} · ${e.matriculas.toLocaleString("pt-BR")} matrículas`))).addTo(mapa);
        nEscolas = o.escolas.length;
      } catch (err) {
        if (ofertaLayer) { mapa.removeLayer(ofertaLayer); ofertaLayer = null; }
        if (err?.status === 400) aviso = "Muitas escolas na área: aproxime o mapa para vê-las.";
      }
      onLegenda?.({ limites: lim, camada, escolas: nEscolas });
    } catch (err) {
      if (meu !== pedido) return;
      aviso = err?.status === 400 ? "Área grande demais: aproxime o mapa." : "Não foi possível carregar os setores.";
    }
  }

  function agendar() { clearTimeout(timer); timer = setTimeout(carregarSetores, 250); }

  function desenharPonto() {
    if (!mapa) return;
    pontoLayers.forEach((l) => mapa.removeLayer(l));
    pontoLayers = [];
    if (!ponto) return;
    const c = [ponto.latitude, ponto.longitude];
    pontoLayers.push(L.circle(c, { radius: raio, color: "#1f1f1d", weight: 1.5, fill: false, dashArray: "4 4", interactive: false }).addTo(mapa));
    for (const e of escolas) {
      if (e.latitude == null) continue;
      pontoLayers.push(L.circleMarker([e.latitude, e.longitude], { radius: 6, color: "#fcfcfb", weight: 2, fillColor: COR[grupo(e)], fillOpacity: 1 })
        .bindTooltip(`${e.escola}${e.distancia_m != null ? ` · ${e.distancia_m.toLocaleString("pt-BR")} m` : ""}`).addTo(mapa));
    }
    pontoLayers.push(L.circleMarker(c, { radius: 8, color: "#fcfcfb", weight: 2, fillColor: "#1f1f1d", fillOpacity: 1 }).bindTooltip("O ponto escolhido").addTo(mapa));
  }

  function pronto(m) {
    mapa = m;
    // a roda do mouse rola a página até o primeiro clique no mapa (o mapa é
    // alto: sem isso, rolar a página por cima dele afasta o zoom e some a camada)
    m.scrollWheelZoom.disable();
    m.on("click", (ev) => {
      m.scrollWheelZoom.enable();
      onPick(Number(ev.latlng.lat.toFixed(5)), Number(ev.latlng.lng.toFixed(5)));
    });
    m.on("moveend", () => {
      agendar();
      const c = m.getCenter();
      onVista?.([Number(c.lat.toFixed(5)), Number(c.lng.toFixed(5))], m.getZoom());   // #646: a vista no endereço
    });
  }

  // enquadra a cidade escolhida, ou o ponto do endereço
  $effect(() => {
    if (!mapa) return;
    if (caixa) mapa.fitBounds([[caixa[1], caixa[0]], [caixa[3], caixa[2]]]);
    else if (centro) mapa.setView(centro, zoom ?? 14);
  });
  $effect(() => { if (mapa && camada) agendar(); });
  $effect(() => { destaque; if (setoresLayer) setoresLayer.setStyle((f) => estiloSetor(f, limitesAtuais)); });
  $effect(() => { if (mapa) { ponto; raio; escolas; desenharPonto(); } });
</script>

<div data-testid="mercado-ponto-mapa" class="relative">
  <LeafletMap center={centro ?? [-15.5, -55]} zoom={centro ? (zoom ?? 14) : 4} {height} onMapReady={pronto} />
  {#if aviso}
    <p class="absolute top-2 left-14 z-[500] bg-white/95 border border-gray-200 rounded px-2 py-1 text-xs text-gray-700" data-testid="aviso-mapa">{aviso}</p>
  {/if}
</div>
