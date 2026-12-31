<script>
  // src/features/fontes/pages/FontesPage.svelte
  //
  // "Fontes e metodologia" (#428, AN-08): página pública com cada base das
  // análises — órgão, ano/período do dado, data da carga, arquivos com
  // SHA-256 — e as regras de leitura que valem para todas as telas.
  import { onMount } from "svelte";
  import { getFontes, getMotor } from "../api/fontesApi.js";
  import { dataBR, textoAnoFolha } from "../utils.js";
  import { IndiceSecoes, Secao } from "@/shared/ui";

  let fontes = $state([]);
  let loading = $state(true);
  let error = $state(null);

  const TELAS = {
    comparacao_redes: "comparação de redes",
    perfil_escola: "perfil da escola",
    ranking: "ranking",
    ranking_atendimento: "ranking da educação infantil",
    agrupamento: "agrupamento de escolas",
    busca: "busca",
    financeiro: "financeiro da escola e da rede",
    mercado: "mercado em volta da escola",
    folha: "folha de pagamento",
    painel_escola: "painel da escola",
    base_analise: "base para análise",
    contexto_ideb: "contexto do IDEB da rede",   // #696
    dinheiro_municipio: "o dinheiro da educação no município",   // #771
    dinheiro_rede: "o dinheiro da rede",
    dinheiro_escola: "o dinheiro da escola",
    matriculas_rede: "as matrículas da rede e das outras redes do município",   // #801
  };

  // #1013: a página tinha 150 telas (a lista dos municípios da folha aberta
  // e cada fonte num cartão aberto). Agora: busca, índice, uma linha por
  // fonte que abre, e a lista dos municípios com a sua própria busca.
  let q = $state("");
  const norm = (t) => (t ?? "").toString().normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
  const casa = (f) => {
    const termo = norm(q.trim());
    if (!termo) return true;
    return norm([f.nome, f.orgao, f.descricao, f.versao, ...(f.telas ?? []).map((t) => TELAS[t] ?? t)].join(" ")).includes(termo);
  };
  const metodos = $derived(fontes.filter((f) => f.proprio && casa(f)));
  const bases = $derived(fontes.filter((f) => !f.proprio && casa(f)));
  const SECOES = [
    { id: "regras", rotulo: "Como ler" },
    { id: "metodos", rotulo: "Os métodos do EduMaps" },
    { id: "bases", rotulo: "As bases oficiais" },
  ];
  let qMun = $state({});
  const LIMITE_MUN = 30;
  const municipios = (f) => {
    const termo = norm((qMun[f.id] ?? "").trim());
    return termo ? f.cobertura.filter((m) => norm(`${m.municipio} ${m.uf}`).includes(termo)) : f.cobertura;
  };

  const tamanho = (b) =>
    b == null ? "" : b >= 1048576 ? `${(b / 1048576).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} MB` : `${Math.round(b / 1024)} KB`;

  // #1091: o eduBR que gera os relatórios (versão e commit), do serviço analítico.
  let motor = $state(null);

  onMount(async () => {
    getMotor().then((m) => (motor = m));
    try {
      fontes = await getFontes();
    } catch {
      error = "Não foi possível carregar as fontes agora. Tente de novo em instantes.";
    } finally {
      loading = false;
    }
  });
  // #1072: "2023", "2023 e 2024", "2022, 2023 e 2024"
  const lista = (xs) => (xs.length <= 1 ? xs.join("") : `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}`);
</script>

<div class="mx-auto max-w-5xl space-y-3">
  <header class="space-y-1">
    <h1 class="text-pagina font-semibold text-tinta">Fontes e metodologia</h1>
    <p class="max-w-prose text-gray-700">
      De onde vêm os números das análises públicas do EduMaps, de que ano são e quando foram carregados.
      Os anos e as datas abaixo são lidos da própria base, no momento em que você abre esta página.
    </p>
  </header>

  <label class="block max-w-md text-sm text-gray-700">Buscar uma fonte ou um método
    <input type="search" bind:value={q} placeholder="ex.: SIOPE, IDEB, IVET, PDDE" data-testid="busca-fontes"
      class="mt-1 h-10 w-full rounded-md border border-regua bg-white px-3 text-base" />
  </label>

  <IndiceSecoes secoes={SECOES} />

  <div class="[&>section:first-child]:border-t-0">
  <Secao id="regras" titulo="Como ler os números">
    <ul class="max-w-prose text-gray-700 list-disc pl-5 space-y-1">
      <li><strong>Ausência não é zero.</strong> "–" ou "n/d" quer dizer que a fonte não tem o dado; nunca é contado como zero.</li>
      <li><strong>Cada tela diz o ano.</strong> O selo "Fonte" no pé de cada análise diz a base, o ano do dado e a data da carga.</li>
      <li><strong>Perfil da escola:</strong> a escola é comparada com o seu grupo de escolas parecidas; um sinal de atenção só aparece quando ela está pior que a mediana do grupo, no sentido de cada indicador. O IDEB é o da etapa de maior nota da edição mais recente.</li>
      <li><strong>Agrupamento de escolas:</strong> cada resultado diz o seu universo (quantas escolas entraram e por que as outras ficaram de fora), tem link que o reabre por 90 dias e exportação em CSV com os parâmetros guardados.</li>
      <li><strong>Base de análise:</strong> a <a href="/base-analise" class="text-blue-700 hover:underline">base de análise</a> exporta os indicadores por escola de uma UF, com a versão dos dados em cada linha e um dicionário com a fonte de cada coluna.</li>
      <li><strong>Índices do EduMaps:</strong> os seis índices de 0 a 10 do ranking de escolas são calculados por nós, a partir do Censo Escolar. Cada mudança de fórmula ganha uma versão nova (ex.: <code>indices-v2</code>), que vai no CSV do ranking; notas de versões diferentes não são comparáveis.</li>
      <li><strong>Folha de pagamento:</strong> cobre só os municípios já carregados e só a rede municipal; a tela diz quais são.</li>
    </ul>
  </Secao>

  {#if loading}
    <p class="text-sm text-gray-500">Carregando as fontes…</p>
  {:else if error}
    <p class="text-sm text-red-700" role="alert">{error}</p>
  {:else}
    {#each [{ id: "metodos", titulo: "Os métodos do EduMaps", resumo: "As fórmulas que o EduMaps calcula, cada uma com a versão para citar.", lista: metodos },
            { id: "bases", titulo: "As bases oficiais", resumo: "Os dados públicos que o EduMaps carrega, com o ano, a data da carga e os arquivos.", lista: bases }] as grupo (grupo.id)}
    <Secao id={grupo.id} titulo={grupo.titulo} resumo={grupo.resumo}>
    {#if !grupo.lista.length}
      <p class="text-gray-600" data-testid="busca-vazia-{grupo.id}">Nenhuma {grupo.id === "metodos" ? "fórmula" : "base"} com “{q.trim()}”.</p>
    {/if}
    <div class="divide-y divide-regua border-y border-regua">
      {#each grupo.lista as f (f.id)}
        <article aria-labelledby="fonte-{f.id}" data-testid="fonte-{f.id}">
          <details class="group" open={!!q.trim()}>
          <summary class="cursor-pointer list-none py-3 pl-6 relative hover:bg-white">
            <span aria-hidden="true" class="absolute left-1 top-3.5 text-xs text-gray-500 transition-transform group-open:rotate-90 motion-reduce:transition-none">▸</span>
            <span class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
              <h3 id="fonte-{f.id}" class="font-semibold text-tinta">{f.nome}{#if !f.proprio}<span class="font-normal text-gray-600">, {f.orgao}</span>{/if}</h3>
              {#if f.proprio && f.versao}
                <span class="text-sm text-gray-700">Versão <strong>{f.versao}</strong></span>
              {:else if f.periodo?.texto}
                <span class="text-sm text-gray-700">Dado de <strong>{f.periodo.texto}</strong></span>
              {/if}
            </span>
          </summary>
          <div class="pb-4 pl-6">
          <p class="max-w-prose text-sm text-gray-700">{f.descricao}</p>
          <dl class="mt-3 grid grid-cols-1 sm:grid-cols-2 gap-x-6 gap-y-1 text-sm">
            {#if f.proprio && f.versao}
              <div class="sm:col-span-2">
                <dt class="inline text-gray-500">Versão da fórmula:</dt>
                <dd class="inline text-gray-800"><strong data-testid="versao-{f.id}">{f.versao}</strong>, de {dataBR(f.data)}</dd>
              </div>
            {/if}
            <div>
              <dt class="inline text-gray-500">{f.proprio ? "Último cálculo:" : "Última carga:"}</dt>
              <dd class="inline text-gray-800">{f.carga?.data ? dataBR(f.carga.data) : "não registrada"}</dd>
            </div>
            {#if !f.proprio}
              <div>
                <dt class="inline text-gray-500">Licença:</dt>
                <dd class="inline text-gray-800">{f.licenca ?? "consulte os termos do órgão"}</dd>
              </div>
            {/if}
            {#if f.telas?.length}
              <div class="sm:col-span-2">
                <dt class="inline text-gray-500">Usada em:</dt>
                <dd class="inline text-gray-800">{f.telas.map((t) => TELAS[t] ?? t).join(", ")}</dd>
              </div>
            {/if}
          </dl>
          <p class="mt-2 text-sm flex flex-wrap gap-x-4">
            <a href={f.url} target="_blank" rel="noopener noreferrer" class="text-blue-700 hover:underline">{f.rotulo_url ?? (f.proprio ? "O que cada índice mede" : "Página oficial")}</a>
            {#if f.metodologia && f.metodologia !== f.url}
              <a href={f.metodologia} target="_blank" rel="noopener noreferrer" class="text-blue-700 hover:underline">{f.rotulo_metodologia ?? (f.proprio ? "Fórmula completa" : "Metodologia do órgão")}</a>
            {/if}
          </p>
          {#if f.proprio && f.historico?.length}
            <details class="mt-2 text-xs text-gray-600" data-testid="historico-{f.id}">
              <summary class="cursor-pointer">Histórico das versões ({f.historico.length}). Para citar, informe a versão.</summary>
              <ul class="mt-1 space-y-1">
                {#each f.historico as h (h.versao)}
                  <li><strong class="text-gray-800">{h.versao}</strong> ({dataBR(h.data)}): {h.mudou}</li>
                {/each}
              </ul>
            </details>
          {/if}
          {#if f.cobertura?.length}
            <!-- #512 (QZ-01): a folha do SIOPE cobre poucos municípios: a lista, com os anos -->
            <details class="mt-2 text-xs text-gray-600" data-testid="cobertura-{f.id}">
              <summary class="cursor-pointer">Municípios com a folha carregada ({f.cobertura.length})</summary>
              <label class="mt-2 block max-w-xs text-xs text-gray-700">Buscar município
                <input type="search" value={qMun[f.id] ?? ""} oninput={(e) => (qMun = { ...qMun, [f.id]: e.currentTarget.value })}
                  placeholder="ex.: Cuiabá" data-testid="busca-municipio-{f.id}"
                  class="mt-1 h-9 w-full rounded-md border border-regua bg-white px-2 text-sm" />
              </label>
              {#if municipios(f).length > LIMITE_MUN}
                <p class="mt-1" data-testid="cobertura-limite-{f.id}">Os primeiros {LIMITE_MUN} de {municipios(f).length.toLocaleString("pt-BR")}; busque o município para ver o dele.</p>
              {:else if !municipios(f).length}
                <p class="mt-1">Nenhum município com esse nome tem a folha carregada.</p>
              {/if}
              <ul class="mt-1 space-y-1">
                {#each municipios(f).slice(0, LIMITE_MUN) as m (m.codigo_ibge)}
                  <li>
                    <strong class="text-gray-800">{m.municipio}/{m.uf}</strong>:
                    {m.anos.map((a) => `${a.ano} (${textoAnoFolha(a)})`).join("; ")}
                  </li>
                {/each}
              </ul>
            </details>
          {/if}
          {#if f.carga?.arquivos?.length}
            <details class="mt-2 text-xs text-gray-600">
              <summary class="cursor-pointer">{#if f.carga.anos_arquivos?.length}Arquivos baixados de {lista(f.carga.anos_arquivos)}{:else}Arquivos da última carga{/if} ({f.carga.arquivos.length}), com SHA-256</summary>
              {#if f.carga.anos_sem_arquivo?.length}
                <!-- #1072 (MD-02): anos do período sem o registro dos arquivos -->
                <p class="mt-1 text-amber-900" data-testid="anos-sem-arquivo">
                  {f.carga.anos_sem_arquivo.length === 1 ? "O ano" : "Os anos"} {lista(f.carga.anos_sem_arquivo)} {f.carga.anos_sem_arquivo.length === 1 ? "está" : "estão"} na base, mas a carga foi antes do registro dos arquivos: eles não aparecem aqui.
                </p>
              {/if}
              <ul class="mt-1 space-y-1">
                <!-- #1166: o SHA (conteúdo igual) e até a URL podem repetir; a lista é estática, a chave é a posição -->
                {#each f.carga.arquivos as a, i (i)}
                  <li class="break-all">
                    <a href={a.url} target="_blank" rel="noopener noreferrer" class="text-blue-700 hover:underline">{a.url.split("/").pop()}</a>
                    {tamanho(a.bytes)} · <code class="text-gray-800">{a.sha256}</code>
                  </li>
                {/each}
              </ul>
            </details>
          {/if}
          </div>
          </details>
        </article>
      {/each}
    </div>
    </Secao>
    {/each}
  {/if}
  {#if motor?.edubr?.versao}
    <p class="text-xs text-gray-600" data-testid="motor-edubr">
      Os relatórios do território são gerados pelo pacote eduBR {motor.edubr.versao}{#if motor.edubr.commit}{` (commit ${motor.edubr.commit.slice(0, 7)})`}{/if}.
      {#if motor.edubr.confere === false}
        <span class="text-amber-900">O serviço roda um commit diferente do fixado ({motor.edubr.tag_fixada}).</span>
      {/if}
    </p>
  {/if}
  </div>
</div>
