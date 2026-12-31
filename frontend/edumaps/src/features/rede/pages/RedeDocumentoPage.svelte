<!-- src/features/rede/pages/RedeDocumentoPage.svelte -->
<script>
  // Documento consolidado da rede para imprimir (#405, P2-RD-02): o que o
  // conselho municipal pede numa folha só. Monta-se dos MESMOS endpoints do
  // painel, das metas comparáveis e dos custos, então os números são os mesmos
  // por construção. Emissão com a data (Brasília) e o cargo da conta de rede,
  // sem o nome. Ausência em texto ("Sem metas medidas", "—"), nunca 0% nem R$ 0.
  import { onMount } from "svelte";
  import { getRedeMe, getRedePainel, getRedeIndicadores, getRedeCustos, getRedeMatriculas } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import { pct, fmtData } from "@/features/gestor/constants/planos.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";
  import RedeCustos from "../components/RedeCustos.svelte";
  import RedeDocumentoDinheiro from "../components/RedeDocumentoDinheiro.svelte";   // #763
  import RedeDocumentoMural from "../components/RedeDocumentoMural.svelte";         // #1004
  import RedeDocumentoPedidos from "../components/RedeDocumentoPedidos.svelte";     // #1031
  import RedeDocumentoAutoavaliacao from "../components/RedeDocumentoAutoavaliacao.svelte";   // #1043
  import RedeDocumentoEquipe from "../components/RedeDocumentoEquipe.svelte";   // #1141
  import { textoAnosDinheiro } from "../utils/anosDinheiro.js";   // #1056
  import MatriculasEvolucao from "@/shared/components/MatriculasEvolucao.svelte";   // #903

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);
  let conta = $state(null);
  let painel = $state(null);
  let indicadores = $state(null);
  let custos = $state(null);
  let emitidoEm = $state("");
  // #902 (CS-02): o modo "para o conselho" abre pelo dinheiro e pelas
  // matrículas; os planos vêm depois, só as escolas com plano vigente (as sem
  // plano numa linha). O modo "planos" é o de sempre. ?para=conselho na URL.
  const modoInicial = () => (new URLSearchParams(window.location.search).get("para") === "conselho" ? "conselho" : "planos");
  let modo = $state(modoInicial());
  // #1050 (CV-02): o ano de referência do conselho (o Mural, os pedidos e a
  // autoavaliação). O conselho analisa o ano que passou no primeiro
  // trimestre: de janeiro a março o padrão é o ano anterior. ?ano= na URL.
  const hoje = new Date();
  const anoAtual = hoje.getFullYear();
  const anosReferencia = [0, 1, 2, 3, 4].map((d) => anoAtual - d);
  const anoInicial = () => {
    const a = Number(new URLSearchParams(window.location.search).get("ano"));
    if (anosReferencia.includes(a)) return a;
    return hoje.getMonth() < 3 ? anoAtual - 1 : anoAtual;
  };
  let anoRef = $state(anoInicial());
  let anosDoDinheiro = $state(null);   // #1056 (AR-03)
  let fraseDinheiro = $derived(textoAnosDinheiro(anosDoDinheiro));
  function trocarAno(a) {
    anoRef = Number(a);
    const u = new URL(window.location.href);
    u.searchParams.set("ano", String(anoRef));
    window.history.replaceState(window.history.state, "", u);
  }

  function trocarModo(m) {
    modo = m;
    const u = new URL(window.location.href);
    if (m === "conselho") u.searchParams.set("para", "conselho"); else u.searchParams.delete("para");
    window.history.replaceState(window.history.state, "", u);
  }

  const TH = "text-left font-semibold border-b border-gray-300 px-2 py-1";
  const TD = "border-b border-gray-100 px-2 py-1 align-top";
  const andamento = (p) => p?.progresso?.valor;
  const temAndamento = (p) => andamento(p) !== null && andamento(p) !== undefined;

  let escolas = $derived(painel ? [...painel.escolas].sort((a, b) => a.nome.localeCompare(b.nome, "pt-BR")) : []);
  // #902: sem plano vigente nenhum, a lista é uma linha; no modo do conselho, só as escolas com plano
  let semPlanoNenhum = $derived(painel ? !painel.totais.com_plano_vigente : false);
  let escolasLista = $derived(semPlanoNenhum ? [] : modo === "conselho" ? escolas.filter((e) => e.plano) : escolas);

  // data e hora de Brasília, como o relatório da escola
  function agoraBrasilia() {
    const f = new Intl.DateTimeFormat("pt-BR", {
      timeZone: "America/Sao_Paulo", day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit",
    });
    return f.format(new Date()).replace(", ", " às ");
  }

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semPermissao = false;
    try {
      conta = await getRedeMe();
      [painel, indicadores, custos] = await Promise.all([getRedePainel(), getRedeIndicadores(), getRedeCustos()]);
      emitidoEm = agoraBrasilia();
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível montar o documento da rede.";
    } finally {
      carregando = false;
    }
  }

  async function trocarExercicio(ano) {
    try {
      custos = await getRedeCustos(ano);
      emitidoEm = agoraBrasilia();
    } catch {
      error = "Não foi possível filtrar os custos pelo exercício.";
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

{#snippet blocoPlanos()}
      <section aria-labelledby="doc-escolas" class="space-y-2">
        <h2 id="doc-escolas" class="text-base font-semibold">Escolas e planos</h2>
        {#if semPlanoNenhum}
          <p data-testid="doc-sem-plano">{painel.totais.com_plano_vigente} de {painel.totais.escolas} escolas com plano vigente.</p>
        {:else}
        {#if modo === "conselho" && painel.totais.sem_plano_vigente}
          <p data-testid="doc-sem-plano">{painel.totais.sem_plano_vigente} de {painel.totais.escolas} escolas sem plano vigente (fora da lista).</p>
        {/if}
        <div class="overflow-x-auto print:overflow-visible">
        <table class="w-full border-collapse text-xs" aria-label="Escolas e planos">
          <thead>
            <tr>
              <th class={TH} scope="col">Escola</th>
              <th class={TH} scope="col">Plano vigente</th>
              <th class={TH} scope="col">Andamento</th>
              <th class={`${TH} text-right`} scope="col">Atrasadas</th>
              <th class={`${TH} text-right`} scope="col">Vencem em 7 dias</th>
              <th class={`${TH} text-right`} scope="col">Evidências</th>
              <th class={TH} scope="col">Atualizado</th>
            </tr>
          </thead>
          <tbody>
            {#each escolasLista as e (e.cod_inep)}
              <tr class="print:break-inside-avoid">
                <td class={TD}>{e.nome}<span class="block text-gray-500">INEP {e.cod_inep}</span></td>
                {#if e.plano}
                  <td class={TD}>{e.plano.titulo}</td>
                  <td class={TD}>
                    {temAndamento(e.plano) ? pct(andamento(e.plano)) : "Sem metas medidas"}
                    <span class="block text-gray-500">{e.plano.progresso.n_medidas} de {e.plano.progresso.n_metas} meta(s) medida(s)</span>
                  </td>
                  <td class={`${TD} text-right`}>{e.plano.n_atrasadas}</td>
                  <td class={`${TD} text-right`}>{e.plano.n_vencem_7d}</td>
                  <td class={`${TD} text-right`}>{e.plano.n_evidencias}</td>
                  <td class={TD}>{fmtData(e.plano.atualizado_em)}</td>
                {:else}
                  <td class={TD} colspan="6">Sem plano vigente{#if e.n_planos}{` (${e.n_planos} plano(s) em rascunho ou encerrado)`}{/if}</td>
                {/if}
              </tr>
            {/each}
          </tbody>
        </table>
        </div>
        {/if}
      </section>

      {#if custos}
        <div class="print:break-inside-avoid">
          <RedeCustos {custos} onExercicio={trocarExercicio} sempreAberto />
        </div>
      {/if}
{/snippet}

{#snippet blocoMetas()}
      {#if indicadores}
        <section aria-labelledby="doc-metas" class="space-y-2 print:break-inside-avoid">
          <h2 id="doc-metas" class="text-base font-semibold">Metas comparáveis por indicador oficial</h2>
          {#if indicadores.indicadores.length}
            <table class="w-full border-collapse text-xs" aria-label="Metas comparáveis">
              <thead>
                <tr>
                  <th class={TH} scope="col">Indicador</th>
                  <th class={`${TH} text-right`} scope="col">Escolas com meta</th>
                  <th class={`${TH} text-right`} scope="col">Metas medidas</th>
                  <th class={TH} scope="col">Andamento médio</th>
                  <th class={`${TH} text-right`} scope="col">Base ajustada</th>
                </tr>
              </thead>
              <tbody>
                {#each indicadores.indicadores as ind (ind.codigo)}
                  <tr>
                    <td class={TD}>{ind.rotulo}<span class="block text-gray-500">{ind.fonte}</span></td>
                    <td class={`${TD} text-right`}>{ind.n_escolas}</td>
                    <td class={`${TD} text-right`}>{ind.n_medidas} de {ind.n_metas}</td>
                    <td class={TD}>{ind.andamento_medio !== null && ind.andamento_medio !== undefined ? pct(ind.andamento_medio) : "Sem metas medidas"}</td>
                    <td class={`${TD} text-right`}>{ind.n_base_ajustada}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          {:else}
            <p class="text-gray-500">Nenhuma escola da rede tem meta ligada a indicador oficial no plano vigente.</p>
          {/if}
          {#if indicadores.manuais.n_metas}
            <p class="text-xs text-gray-500">
              {indicadores.manuais.n_metas} meta(s) manual(is) em {indicadores.manuais.n_escolas} escola(s) não entram na
              comparação (o valor é informado pela escola, sem um indicador comum).
            </p>
          {/if}
        </section>
      {/if}
{/snippet}

{#snippet blocoMatriculas()}
      <div class="print:break-inside-avoid" data-testid="doc-matriculas">
        <MatriculasEvolucao carregar={getRedeMatriculas} titulo="As matrículas da rede" rede />
      </div>
{/snippet}

<div class="space-y-4 max-w-5xl mx-auto">
  <div class="flex flex-wrap items-center justify-between gap-2 print:hidden">
    <a href="/rede" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Rede</a>
    {#if painel}
      <div class="flex gap-1" role="group" aria-label="Para quem é o documento">
        {#each [["planos", "Para acompanhar os planos"], ["conselho", "Para o conselho"]] as [m, rot] (m)}
          <button type="button" onclick={() => trocarModo(m)} aria-pressed={modo === m} data-testid={`doc-modo-${m}`}
            class="px-3 py-2 rounded-md text-sm font-medium {modo === m ? 'bg-gray-800 text-white' : 'bg-gray-100 text-gray-700 hover:bg-gray-200'}">{rot}</button>
        {/each}
      </div>
      {#if modo === "conselho"}
        <label class="flex items-center gap-2 text-sm text-gray-700">
          Ano de referência
          <select class="h-9 rounded-md border border-gray-300 px-2 text-sm" value={anoRef}
            onchange={(e) => trocarAno(e.currentTarget.value)} data-testid="doc-ano">
            {#each anosReferencia as a (a)}<option value={a}>{a}</option>{/each}
          </select>
        </label>
      {/if}
      <button type="button" onclick={() => window.print()} class="px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-semibold hover:bg-blue-700">Imprimir / salvar PDF</button>
    {/if}
  </div>

  {#if carregando}
    <div class="text-center py-12"><p class="text-gray-500">Montando o documento…</p></div>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da rede." />
  {:else if semPermissao}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">
      Esta página é das contas de rede (secretarias).
    </div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else if conta && painel}
    <article class="bg-white border border-gray-200 rounded-card shadow-card p-6 space-y-6 text-sm text-gray-900 print:border-0 print:shadow-none print:p-0" aria-label="Documento da rede">
      <header class="space-y-1 border-b border-gray-300 pb-3">
        <h1 class="text-xl font-bold">{modo === "conselho" ? "A educação da rede: documento para o conselho" : "Acompanhamento dos planos de gestão da rede"}</h1>
        <ul class="text-sm text-gray-700">
          {#each conta.vinculos as v (v.id)}
            <li>Rede {v.dependencia.toLowerCase()} · {v.municipio}/{v.uf}</li>
          {/each}
        </ul>
        {#if modo === "conselho"}
          <p class="text-sm text-gray-700" data-testid="doc-ano-referencia">
            Ano de referência: <strong>{anoRef}</strong> (as fotos do Mural, os pedidos às escolas e a autoavaliação)
          </p>
          {#if fraseDinheiro}
            <p class="text-sm text-gray-700" data-testid="doc-ano-dinheiro">{fraseDinheiro}</p>
          {/if}
        {/if}
        <p class="text-xs text-gray-600">Emitido em {emitidoEm}{#if conta.cargo}{" · por: "}{conta.cargo}{/if}</p>
      </header>

      <section aria-labelledby="doc-resumo" class="space-y-2 print:break-inside-avoid">
        <h2 id="doc-resumo" class="text-base font-semibold">Resumo</h2>
        <dl class="grid grid-cols-2 sm:grid-cols-4 gap-2">
          {#each [
            ["Escolas em atividade", painel.totais.escolas],
            ["Com plano vigente", painel.totais.com_plano_vigente],
            ["Sem plano vigente", painel.totais.sem_plano_vigente],
            ["Ações atrasadas", painel.totais.acoes_atrasadas],
          ] as [rotulo, valor] (rotulo)}
            <div class="border border-gray-200 rounded p-2">
              <dt class="text-xs text-gray-500">{rotulo}</dt>
              <dd class="text-lg font-bold">{valor}</dd>
            </div>
          {/each}
        </dl>
      </section>

      {#if modo === "conselho"}
        <RedeDocumentoDinheiro ano={anoRef} onAnos={(a) => (anosDoDinheiro = a)} />
        <RedeDocumentoEquipe ano={anoRef} />
        {@render blocoMatriculas()}
        {@render blocoPlanos()}
        {@render blocoMetas()}
        <RedeDocumentoMural ano={anoRef} />
        <RedeDocumentoPedidos ano={anoRef} />
        <RedeDocumentoAutoavaliacao ano={anoRef} />
      {:else}
        {@render blocoPlanos()}
        <RedeDocumentoDinheiro />
        {@render blocoMatriculas()}
        {@render blocoMetas()}
      {/if}

      <footer class="border-t border-gray-300 pt-2 text-[11px] text-gray-500 space-y-1">
        <p>
          Escolas em atividade pelo Censo Escolar mais recente. Só os planos vigentes entram no andamento, nas metas
          comparáveis e no total dos custos. O andamento é a média das metas já medidas, sempre com "N de M"; meta sem
          medição não conta como 0%.
        </p>
        <p>
          Custos: ações canceladas ficam fora; ação sem valor não conta como R$ 0. Os valores oficiais novos entram
          todo dia de manhã, nos planos vigentes. Fonte: EduMaps, com os dados cadastrados pelas escolas.
        </p>
        <p>
          O dinheiro da educação: os repasses federais (CGU, Portal da Transparência), a execução e os mínimos que o ente
          declarou ao Tesouro (SICONFI) e a situação das escolas no FNDE (PDDE Info), os mesmos números de "O dinheiro da
          rede". Cada bloco traz a sua fonte; "—" ou "sem registro" é ausência de dado, nunca R$ 0.
        </p>
        <p>As matrículas: Censo Escolar (INEP), as mesmas de "As matrículas da rede" no painel.</p>
        {#if modo === "conselho"}
          <p>As fotos do Mural: os pedidos de retirada que chegaram no ano, nas escolas da rede, e o que foi decidido. Fonte: EduMaps.</p>
          <p>Os pedidos às escolas: os pedidos da secretaria com prazo no ano e as respostas das escolas, só em totais. Fonte: EduMaps.</p>
        {/if}
      </footer>
    </article>
  {/if}
</div>
