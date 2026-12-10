<script>
  // src/features/contexto-ideb/components/MapaRede.svelte
  // #693 (épico #689): o mapa da rede no território, como nos mapas do TGI.
  // Duas camadas de fundo:
  // - os setores censitários coloridos por um indicador (5 classes pelos
  //   quintis do município, um tom só);
  // - #827: as divisões do IBGE (distrito, subdistrito ou bairro), coloridas
  //   pela parte das escolas abaixo da média da rede, só com o mínimo de
  //   escolas com IDEB.
  // As escolas por cima, no quintil do IDEB da rede (#827); as sem IDEB num
  // filtro à parte. Clicar na escola abre o cartão e desenha o círculo de
  // 1 km (a área de influência).
  import LeafletMap from "@/features/map/components/LeafletMap.svelte";
  import L from "leaflet";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import {
    corClasse, formatarIndicador, legendaQuintis, textoClasseEscola, INDICADORES,
    corQuintil, legendaQuintisIdeb, corArea, LEGENDA_AREAS, textoArea, areasOrdenadas, nivelSingular, tabelaAreas, nomeCsvAreas,
  } from "../utils/contexto.js";

  /** @type {{ mapa: object, height?: string, camada?: "areas" | "setores", onNivel?: (nivel: string) => void }} */
  let { mapa, height = "520px", camada = $bindable(mapa?.divisoes ? "areas" : "setores"), onNivel = () => {} } = $props();

  let mapRef = $state(null);
  let escolhida = $state(null);
  let mostrarSemIdeb = $state(false);
  // camadas desenhadas de forma imperativa (não reativas)
  let camadas = [];
  let circulo = null;

  const rotulo = $derived(INDICADORES.find((i) => i.id === mapa?.indicador)?.label ?? "");
  const legenda = $derived(legendaQuintis(mapa?.cortes, mapa?.indicador));
  const legendaIdeb = $derived(legendaQuintisIdeb(mapa?.cortes_ideb));
  const divisoes = $derived(mapa?.divisoes ?? null);
  const vendoAreas = $derived(camada === "areas" && !!divisoes);
  const nivelAtual = $derived(divisoes?.niveis?.find((n) => n.nivel === divisoes.nivel));
  const ordenadas = $derived(areasOrdenadas(divisoes));
  const porQuintil = $derived.by(() => {
    const c = [0, 0, 0, 0, 0];
    for (const e of mapa?.escolas ?? []) if (e.quintil) c[e.quintil - 1]++;
    return c;
  });

  function limpar() {
    for (const c of camadas) c.remove();
    camadas = [];
    circulo?.remove();
    circulo = null;
  }

  function desenhar() {
    if (!mapRef || !mapa) return;
    limpar();
    const fundo = vendoAreas
      ? L.geoJSON(divisoes.areas, {
          style: (f) => ({ color: "#ffffff", weight: 1.2, fillColor: corArea(f.properties.classe), fillOpacity: 0.8 }),
          onEachFeature: (f, layer) => layer.bindTooltip(textoArea(f.properties, divisoes.minimo), { sticky: true }),
        })
      : L.geoJSON(mapa.setores, {
          style: (f) => ({ color: "#ffffff", weight: 0.5, fillColor: corClasse(f.properties.classe), fillOpacity: 0.75 }),
          onEachFeature: (f, layer) => layer.bindTooltip(`${rotulo}: ${formatarIndicador(mapa.indicador, f.properties.valor)}`, { sticky: true }),
        });
    fundo.addTo(mapRef);
    camadas.push(fundo);
    const pontos = [];
    for (const e of mapa.escolas ?? []) {
      if (e.lat == null || e.lon == null) continue;
      const sem = e.classe === "sem_ideb";
      if (sem && !mostrarSemIdeb) continue;
      // sobre as áreas, pontos menores: a cor da área é a leitura principal
      const m = L.circleMarker([e.lat, e.lon], {
        radius: vendoAreas ? (sem ? 2.5 : 3.5) : (sem ? 4 : 6), weight: vendoAreas ? 0.6 : 1.5, color: sem ? "#6b7280" : "#431407",
        fillColor: corQuintil(e.quintil), fillOpacity: sem ? 0.6 : 1,
      }).addTo(mapRef);
      m.on("click", () => escolher(e));
      camadas.push(m);
      if (!sem) pontos.push([e.lat, e.lon]);
    }
    // enquadra as escolas com IDEB (onde está a rede); sem elas, o fundo
    try {
      mapRef.invalidateSize();
      if (pontos.length >= 2) mapRef.fitBounds(L.latLngBounds(pontos), { padding: [24, 24] });
      else if (fundo.getBounds().isValid()) mapRef.fitBounds(fundo.getBounds(), { padding: [16, 16] });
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

  function baixarAreas() {
    const t = tabelaAreas(mapa);
    baixarCsv(nomeCsvAreas(mapa), csv(t.cabecalho, t.linhas));
  }

  $effect(() => {
    // as dependências: o mapa, a camada e o filtro das escolas sem IDEB
    void camada; void mostrarSemIdeb;
    if (mapRef && mapa) desenhar();
  });
</script>

<div class="space-y-3" data-testid="mapa-rede">
  <div class="flex flex-wrap items-end gap-4 text-sm">
    {#if divisoes}
      <fieldset class="flex items-center gap-3" data-testid="camada">
        <legend class="sr-only">Colorir o fundo por</legend>
        <label class="flex items-center gap-1"><input type="radio" bind:group={camada} value="areas" data-testid="camada-areas" />
          {nivelAtual?.rotulo ?? "Áreas"}: escolas abaixo da média</label>
        <label class="flex items-center gap-1"><input type="radio" bind:group={camada} value="setores" data-testid="camada-setores" />
          Setores: {rotulo.toLowerCase()}</label>
      </fieldset>
      {#if divisoes.niveis.length > 1}
        <label class="text-xs text-gray-700">Divisão do IBGE
          <select value={divisoes.nivel} onchange={(ev) => onNivel(ev.currentTarget.value)}
            class="block h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-nivel">
            {#each divisoes.niveis as n (n.nivel)}
              <option value={n.nivel}>{n.rotulo} ({n.n_areas}; {n.n_coloridas} com cor){n.nivel === divisoes.padrao ? " · padrão" : ""}</option>
            {/each}
          </select>
        </label>
      {/if}
    {/if}
    <label class="flex items-center gap-1 text-xs text-gray-700">
      <input type="checkbox" bind:checked={mostrarSemIdeb} data-testid="filtro-sem-ideb" />
      Mostrar as escolas sem IDEB nesta etapa ({mapa.resumo?.sem_ideb ?? 0})
    </label>
  </div>
  <div class="relative rounded-card overflow-hidden border border-gray-200" style:height>
    <LeafletMap {height} onMapReady={(m) => { mapRef = m; }} />
  </div>
  <div class="flex flex-wrap gap-x-6 gap-y-2 text-xs text-gray-700">
    {#if vendoAreas}
      <div data-testid="legenda-areas">
        <p class="font-semibold mb-1">{nivelAtual?.rotulo}: a parte das escolas com IDEB abaixo da média da rede</p>
        <ul class="space-y-0.5">
          {#each LEGENDA_AREAS as l (l.classe)}
            <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corArea(l.classe)}></span>{l.texto}</li>
          {/each}
          <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corArea(null)}></span>menos de {divisoes.minimo} escolas com IDEB (sem cor)</li>
        </ul>
        {#if nivelAtual && nivelAtual.cobertura < 1}<p class="mt-1 text-gray-600" data-testid="cobertura">O IBGE não dá o {nivelSingular(divisoes.nivel)} de {Math.round((1 - nivelAtual.cobertura) * 100)}% dos setores do município; as escolas nesses setores ficam fora das áreas.</p>{/if}
      </div>
    {:else}
      <div data-testid="legenda-setores">
        <p class="font-semibold mb-1">{rotulo} no setor</p>
        <ul class="space-y-0.5">
          {#each legenda as l (l.classe)}
            <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corClasse(l.classe)}></span>{l.texto}</li>
          {/each}
          <li class="flex items-center gap-2"><span class="inline-block w-4 h-3 rounded-sm border border-gray-300" style:background-color={corClasse(null)}></span>sem dado (suprimido pelo IBGE)</li>
        </ul>
      </div>
    {/if}
    <div data-testid="legenda-escolas">
      <p class="font-semibold mb-1">Escolas da {mapa?.rede === "estadual" ? "rede estadual" : "rede municipal"}: o IDEB em quintis da rede</p>
      <ul class="space-y-0.5">
        {#each legendaIdeb as l (l.quintil)}
          <li class="flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full border border-orange-950" style:background-color={corQuintil(l.quintil)}></span>{l.texto} ({porQuintil[l.quintil - 1]})</li>
        {/each}
        {#if mostrarSemIdeb}
          <li class="flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full border border-gray-500 bg-gray-300"></span>{textoClasseEscola("sem_ideb")} ({mapa.resumo?.sem_ideb ?? 0})</li>
        {/if}
      </ul>
      {#if mapa.media_ideb != null}<p class="mt-1 text-gray-600">Média do IDEB das escolas da rede: {mapa.media_ideb.toLocaleString("pt-BR")} ({mapa.edicao_ideb}); {mapa.resumo?.media_ou_acima ?? 0} escolas na média ou acima, {mapa.resumo?.abaixo ?? 0} abaixo.</p>{/if}
      {#if mapa.resumo?.sem_setor}<p class="text-gray-600" data-testid="sem-setor">{mapa.resumo.sem_setor} {mapa.resumo.sem_setor === 1 ? "escola fica" : "escolas ficam"} fora do mapa: sem coordenada ou fora do município.</p>{/if}
    </div>
  </div>
  {#if escolhida}
    <div class="bg-white border border-gray-200 rounded-card shadow-card p-4 text-sm" data-testid="cartao-escola">
      <p class="font-semibold text-gray-900">{escolhida.escola}</p>
      <p class="text-gray-700">IDEB {escolhida.ideb != null ? escolhida.ideb.toLocaleString("pt-BR") : "—"} · {textoClasseEscola(escolhida.classe)}{escolhida.quintil ? ` · ${escolhida.quintil}º quinto da rede` : ""}</p>
      {#if escolhida.area}<p class="text-xs text-gray-600" data-testid="area-da-escola">{nivelAtual?.rotulo?.replace(/s$/, "") ?? "Área"}: {escolhida.area}</p>{/if}
      <ul class="text-xs text-gray-600 mt-1">
        {#each INDICADORES as i (i.id)}<li>{i.label} no setor: {formatarIndicador(i.id, escolhida[i.id])}</li>{/each}
      </ul>
      <p class="text-xs text-gray-600 mt-1" data-testid="area-escola">
        {escolhida.area_1km ? "O círculo tracejado é a área de influência de 1 km da escola." : "Área de influência não calculada para esta escola."}
      </p>
      <a href={`/escola/panel?inep=${escolhida.co_entidade}`} class="text-xs text-blue-700 underline">Abrir o painel da escola →</a>
    </div>
  {/if}
  {#if divisoes}
    <div class="space-y-2" data-testid="areas">
      <div class="flex flex-wrap items-center justify-between gap-2">
        <p class="text-sm font-semibold text-gray-900">Onde se concentram as escolas abaixo da média</p>
        <button type="button" class="text-xs text-blue-700 underline" onclick={baixarAreas} data-testid="baixar-areas">Baixar as áreas (CSV)</button>
      </div>
      {#if ordenadas.length}
        <div class="max-h-72 overflow-y-auto">
          <table class="w-full text-xs" data-testid="tabela-areas">
            <thead class="text-left text-gray-600 sticky top-0 bg-white"><tr>
              <th class="py-1 px-2">{nivelAtual?.rotulo?.replace(/s$/, "")}</th><th class="py-1 px-2 text-right">Abaixo da média</th>
              <th class="py-1 px-2 text-right">Escolas com IDEB</th><th class="py-1 px-2 text-right">Parte</th></tr></thead>
            <tbody>
              {#each ordenadas as a (a.codigo)}
                <tr class="border-t border-gray-100"><td class="py-1 px-2">{a.nome}</td><td class="py-1 px-2 text-right">{a.abaixo}</td>
                  <td class="py-1 px-2 text-right">{a.n_ideb}</td><td class="py-1 px-2 text-right">{Math.round(a.prop_abaixo * 100)}%</td></tr>
              {/each}
            </tbody>
          </table>
        </div>
        <p class="text-xs text-gray-600">{ordenadas.length} de {nivelAtual?.n_areas} áreas têm {divisoes.minimo} escolas com IDEB ou mais; as outras ficam sem cor.</p>
      {:else}
        <p class="text-xs text-gray-600" data-testid="sem-areas-coloridas">Nenhuma área deste nível tem {divisoes.minimo} escolas com IDEB: a parte abaixo da média seria instável. Tente outra divisão.</p>
      {/if}
    </div>
  {/if}
</div>
