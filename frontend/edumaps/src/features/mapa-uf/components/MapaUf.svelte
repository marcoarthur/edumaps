<script>
  // src/features/mapa-uf/components/MapaUf.svelte
  // #825 (GE-01): o mapa coroplético da UF. Os municípios coloridos pela
  // classe do indicador (a 1, crítica, em vermelho), o contorno branco, o
  // valor no tooltip; o clique escolhe o município.
  import LeafletMap from "@/features/map/components/LeafletMap.svelte";
  import L from "leaflet";
  import { corClasse, textoValor } from "../utils/mapaUf.js";

  /** @type {{ malha: object, dados: object, escolhido?: string|null, onEscolher?: (m: object) => void, height?: string }} */
  let { malha, dados, escolhido = null, onEscolher = () => {}, height = "560px" } = $props();

  let mapRef = $state(null);
  let camada = null;
  let enquadrada = null;   // a UF já enquadrada (não reenquadra ao trocar o indicador)

  function desenhar() {
    if (!mapRef || !malha || !dados) return;
    camada?.remove();
    const por = new Map((dados.municipios ?? []).map((m) => [m.codigo_ibge, m]));
    camada = L.geoJSON(malha, {
      style: (f) => {
        const m = por.get(f.properties.codigo_ibge);
        const sel = f.properties.codigo_ibge === escolhido;
        return { color: sel ? "#111827" : "#ffffff", weight: sel ? 2.5 : 0.6, fillColor: corClasse(m?.classe, dados.escala), fillOpacity: 0.85 };
      },
      onEachFeature: (f, layer) => {
        const m = por.get(f.properties.codigo_ibge);
        layer.bindTooltip(`${f.properties.municipio}: ${textoValor(dados, m)}`, { sticky: true });
        layer.on("click", () => m && onEscolher(m));
      },
    }).addTo(mapRef);
    if (enquadrada !== dados.uf) {
      enquadrada = dados.uf;
      // depois do layout: com o painel ainda sem o tamanho final, o
      // enquadramento ficava um zoom acima (metade do país na tela)
      const c = camada;
      requestAnimationFrame(() => {
        try {
          mapRef.invalidateSize();
          if (c.getBounds().isValid()) mapRef.fitBounds(c.getBounds(), { padding: [12, 12] });
        } catch { /* sem limites */ }
      });
    }
  }

  // o mapa de fundo esmaecido: as cores das classes são a informação;
  function pronto(m) {
    // zoom fracionado: a UF ocupa o painel (em zoom inteiro, SP ficava com metade dele)
    m.options.zoomSnap = 0.25;
    m.eachLayer((l) => { if (l instanceof L.TileLayer) l.setOpacity(0.45); });
    mapRef = m;
  }

  $effect(() => {
    // redesenha com a malha, os dados ou o escolhido
    void escolhido;
    if (mapRef && malha && dados) desenhar();
  });
</script>

<div class="relative rounded-card overflow-hidden border border-gray-200" style:height data-testid="mapa-uf">
  <LeafletMap {height} onMapReady={pronto} />
</div>
