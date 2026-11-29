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
  import MercadoMap from "../components/mercado/MercadoMap.svelte";
  import { linhasDemandaOferta, textoDemanda, textoSetores, textoConcorrentes, raioTxt, REDE_ROTULO } from "../utils/mercado.js";

  let inep = $state(null);
  let raio = $state(1000);
  let m = $state(null);
  let loading = $state(true);
  let error = $state(null);
  let ordem = $state({ campo: "distancia_m", sobe: true });

  const ETAPAS = [["creche", "Creche"], ["pre_escola", "Pré-escola"], ["anos_iniciais", "Anos iniciais"], ["anos_finais", "Anos finais"], ["medio", "Médio"]];
  const linhas = $derived(linhasDemandaOferta(m));
  const concorrentes = $derived.by(() => {
    const { campo, sobe } = ordem;
    return [...(m?.concorrentes ?? [])].sort((a, b) => {
      const x = valorOrdem(a, campo) ?? "", y = valorOrdem(b, campo) ?? "";
      const c = typeof x === "number" && typeof y === "number" ? x - y : String(x).localeCompare(String(y), "pt-BR");
      return sobe ? c : -c;
    });
  });
  const escolasMapa = $derived((m?.concorrentes ?? []).map((c) => ({ ...c, rede: "privada" }))
    .concat((m?.mesma_mantenedora ?? []).map((c) => ({ ...c, rede: "privada", mesma_mantenedora: true })))   // #636
    .concat((m?.publicas ?? [])));
  const fmt = (v) => Math.round(Number(v) || 0).toLocaleString("pt-BR");
  // #637 (QM-01 da P3): os índices do EduMaps na lista, contra esta escola
  const INDICES = [["infraestrutura", "Infraestrutura"], ["capacitacao_docente", "Formação docente"],
    ["capacidade_gestora", "Gestão"], ["capacidade_atendimento", "Atendimento"]];
  let vista = $state("matriculas");
  const dec = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 }));
  // acima/abaixo desta escola (±0,1 é "igual"); seta neutra, sem cor de bom ou ruim
  const marca = (v, ref) => (v == null || ref == null ? "" : v > ref + 0.1 ? " ▲" : v < ref - 0.1 ? " ▼" : " =");
  const valorOrdem = (c, campo) => (campo.startsWith("idx:") ? c.indices?.[campo.slice(4)] ?? null : c[campo]);
  function ordenar(campo) { ordem = ordem.campo === campo ? { campo, sobe: !ordem.sobe } : { campo, sobe: campo === "distancia_m" || campo === "escola" }; }
  const seta = (c) => (ordem.campo === c ? (ordem.sobe ? " ↑" : " ↓") : "");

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
      <a href={`/escola/perfil?inep=${inep}`} class="px-3 py-2 text-sm font-medium rounded-md border border-gray-300 text-gray-700 hover:bg-gray-100">← Perfil da escola</a>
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
    <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded-md p-4" data-testid="sem-coordenada">
      Esta escola não tem coordenada no Censo Escolar: sem o ponto, não há como medir o entorno.
    </p>
  {:else if m}
    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-demanda">
      <h2 class="text-base font-bold text-gray-900 mb-1">Quem mora em volta</h2>
      <p class="text-sm text-gray-800" data-testid="texto-demanda">{textoDemanda(m)}</p>
      <div class="overflow-x-auto mt-3">
        <table class="w-full text-sm" data-testid="demanda-oferta">
          <thead><tr class="text-left text-xs text-gray-500 border-b">
            <th class="py-1 pr-2">Idade (Censo 2022)</th><th class="py-1 pr-2 text-right">Crianças e jovens no raio</th>
            <th class="py-1 pr-2">Etapa mais próxima</th><th class="py-1 pr-2 text-right">Matrículas no raio</th><th class="py-1 text-right">Delas, nas privadas</th>
          </tr></thead>
          <tbody>
            {#each linhas as l (l.faixa)}
              <tr class="border-b border-gray-100"><td class="py-1 pr-2">{l.rotulo}</td><td class="py-1 pr-2 text-right">{l.criancas == null ? "—" : fmt(l.criancas)}</td>
                <td class="py-1 pr-2">{l.etapa}</td><td class="py-1 pr-2 text-right">{fmt(l.matriculas)}</td><td class="py-1 text-right">{fmt(l.privadas)}</td></tr>
            {/each}
          </tbody>
        </table>
      </div>
      <p class="text-xs text-gray-500 mt-2">
        {textoSetores(m.demanda)} As faixas do Censo não batem com as idades das etapas (a creche vai de 0 a 3 anos, a pré-escola
        de 4 a 5) e os alunos atravessam o raio: crianças e matrículas lado a lado não são uma taxa de atendimento. O raio ignora
        barreiras (rio, rodovia). Matrículas do Censo Escolar {m.ano_matriculas}.
      </p>
    </section>

    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-oferta">
      <h2 class="text-base font-bold text-gray-900 mb-1">Quem atende no raio</h2>
      <p class="text-xs text-gray-500 mb-2">{m.escolas_no_raio} {m.escolas_no_raio === 1 ? "escola em funcionamento" : "escolas em funcionamento"} num raio de {raioTxt(m.raio_m)}, contando esta.</p>
      <div class="overflow-x-auto">
        <table class="w-full text-sm">
          <thead><tr class="text-left text-xs text-gray-500 border-b"><th class="py-1 pr-2">Rede</th><th class="py-1 pr-2 text-right">Escolas</th>
            {#each ETAPAS as [, r] (r)}<th class="py-1 pr-2 text-right">{r}</th>{/each}</tr></thead>
          <tbody>
            {#each m.oferta as o (o.rede)}
              <tr class="border-b border-gray-100" data-testid="oferta-{o.rede}"><td class="py-1 pr-2">{REDE_ROTULO[o.rede] ?? o.rede}</td><td class="py-1 pr-2 text-right">{o.escolas}</td>
                {#each ETAPAS as [k] (k)}<td class="py-1 pr-2 text-right">{fmt(o[k])}</td>{/each}</tr>
            {/each}
          </tbody>
        </table>
      </div>
    </section>

    <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-concorrentes">
      <h2 class="text-base font-bold text-gray-900 mb-1">Os concorrentes privados</h2>
      <p class="text-sm text-gray-800 mb-3" data-testid="texto-concorrentes">{textoConcorrentes(m)}</p>
      <MercadoMap escola={m.escola} raio={m.raio_m} escolas={escolasMapa} />
      {#if concorrentes.length}
        <div class="flex gap-2 mt-3 text-sm" role="group" aria-label="O que comparar">
          <button type="button" aria-pressed={vista === "matriculas"} onclick={() => (vista = "matriculas")} data-testid="vista-matriculas"
            class="px-3 py-1 rounded-md border {vista === 'matriculas' ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">Matrículas por etapa</button>
          <button type="button" aria-pressed={vista === "indices"} onclick={() => (vista = "indices")} data-testid="vista-indices"
            class="px-3 py-1 rounded-md border {vista === 'indices' ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">Índices do EduMaps</button>
        </div>
        <div class="overflow-x-auto mt-2">
          <table class="w-full text-sm">
            <thead><tr class="text-left text-xs text-gray-500 border-b">
              <th class="py-1 pr-2"><button type="button" onclick={() => ordenar("escola")}>Escola{seta("escola")}</button></th>
              <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("distancia_m")}>Distância{seta("distancia_m")}</button></th>
              {#if vista === "matriculas"}
                {#each ETAPAS as [k, r] (k)}<th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar(k)}>{r}{seta(k)}</button></th>{/each}
                <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("outras")}>Outras modalidades{seta("outras")}</button></th>
                <th class="py-1 text-right"><button type="button" onclick={() => ordenar("total")}>Total{seta("total")}</button></th>
              {:else}
                {#each INDICES as [k, r] (k)}<th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar(`idx:${k}`)}>{r}{seta(`idx:${k}`)}</button></th>{/each}
              {/if}
            </tr></thead>
            <tbody>
              {#if vista === "indices"}
                <!-- #637: a linha de referência, esta escola -->
                <tr class="border-b border-gray-200 bg-gray-50 font-medium" data-testid="referencia">
                  <td class="py-1 pr-2">Esta escola</td><td class="py-1 pr-2 text-right">—</td>
                  {#each INDICES as [k] (k)}<td class="py-1 pr-2 text-right">{dec(m.indices_escola?.[k])}</td>{/each}
                </tr>
              {/if}
              {#each concorrentes as c (c.cod_inep)}
                <tr class="border-b border-gray-100" data-testid="concorrente">
                  <td class="py-1 pr-2"><a class="text-blue-700 underline" href={`/escola/perfil?inep=${c.cod_inep}`}>{c.escola}</a>
                    {#if c.conveniada}<span class="ml-1 text-xs text-teal-800 bg-teal-50 border border-teal-200 rounded px-1">conveniada</span>{/if}
                    {#if c.categoria}<span class="ml-1 text-xs text-gray-500">{c.categoria}</span>{/if}</td>
                  <td class="py-1 pr-2 text-right">{fmt(c.distancia_m)} m</td>
                  {#if vista === "matriculas"}
                    {#each ETAPAS as [k] (k)}<td class="py-1 pr-2 text-right">{fmt(c[k])}</td>{/each}
                    <td class="py-1 pr-2 text-right">{fmt(c.outras)}</td>
                    <td class="py-1 text-right">{fmt(c.total)}</td>
                  {:else}
                    {#each INDICES as [k] (k)}<td class="py-1 pr-2 text-right" data-testid="idx-{k}">{dec(c.indices?.[k])}{marca(c.indices?.[k], m.indices_escola?.[k])}</td>{/each}
                  {/if}
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
        {#if vista === "indices"}
          <p class="text-xs text-gray-500 mt-1" data-testid="nota-indices">
            Índices do EduMaps ({m.indices_versao}), de 0 a 10, calculados do Censo Escolar: ▲ acima e ▼ abaixo desta escola
            (= até 0,1 de diferença). Medem a escola pelo que ela declara ao Censo, não a qualidade percebida pelas famílias;
            escola sem o índice aparece com "—". O método está em <a class="underline" href="/fontes">Fontes e metodologia</a>.
          </p>
        {/if}
      {/if}
      {#if (m.mesma_mantenedora ?? []).length}
        <div class="mt-3" data-testid="mesma-mantenedora">
          <p class="text-sm font-semibold text-gray-800">Da mesma mantenedora (fora dos concorrentes)</p>
          <ul class="text-sm text-gray-700 mt-1">
            {#each m.mesma_mantenedora as c (c.cod_inep)}
              <li><a class="text-blue-700 underline" href={`/escola/perfil?inep=${c.cod_inep}`}>{c.escola}</a> · {fmt(c.distancia_m)} m · {fmt(c.total)} matrículas</li>
            {/each}
          </ul>
          <p class="text-xs text-gray-500 mt-1">O vínculo é pelo CNPJ da mantenedora declarado ao Censo: unidades da mesma marca com outro CNPJ não são ligadas.</p>
        </div>
      {/if}
      <p class="text-xs text-gray-500 mt-2">Conveniada: escola privada com parceria ou convênio com o poder público, como declarado ao Censo (o Censo marca a escola, não a vaga).</p>
    </section>
  {/if}
  <FonteDado tela="mercado" class="pt-2" />
</div>
