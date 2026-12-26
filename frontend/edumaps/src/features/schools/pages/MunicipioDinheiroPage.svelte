<!-- src/features/schools/pages/MunicipioDinheiroPage.svelte -->
<script>
  // #722 (épico #712): "o dinheiro da educação no município", página pública
  // (/municipio/dinheiro?codigo_ibge=XXXXXXX[&ano_execucao=AAAA]). A mesma
  // estrutura para todo município, só com dado público e agregado (D7): os
  // repasses federais, o PDDE por rede, a execução orçamentária da educação,
  // os mínimos legais (#721) e o resumo da folha. Cada seção diz a fonte e a
  // data; seção sem dado diz que não há, nunca zero. Imprime em PDF e baixa CSV.
  import { onMount } from "svelte";
  import { getCityDinheiro, baixarCityDinheiroCsv } from "../api/schoolApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";
  import { lacunas, TEXTO_LACUNA } from "@/shared/utils/lacunaPrograma.js";   // #749
  import { textoPendencia, textoRetido, textoValorEscola } from "@/shared/utils/pendenciaFnde.js";   // #779, #788
  import PddeRetido from "@/shared/components/PddeRetido.svelte";   // #788
  import ExecucaoEducacaoTabela from "@/features/rede/components/ExecucaoEducacaoTabela.svelte";
  import MinimosLegais from "@/features/rede/components/MinimosLegais.svelte";   // #721
  import { coberturaRepasse } from "@/features/rede/utils/anosDinheiro.js";   // #1071

  const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];

  let ibge = $state(null);
  let anoExec = $state("");
  let exPdde = $state("");   // #810: o exercício do PDDE retido ("" = o mais recente)
  let d = $state(null);
  let carregando = $state(true);
  let erro = $state(null);
  let erroCsv = $state(null);
  let baixando = $state(false);

  const titulo = $derived(d ? `${d.municipio.nome}${d.municipio.uf ? ` (${d.municipio.uf})` : ""}` : "");
  const x = $derived(d?.execucao?.execucao ?? null);

  // repasses: tabela programa × ano
  const rep = $derived.by(() => {
    const l = d?.repasses?.linhas ?? [];
    const anos = [...new Set(l.map((r) => r.ano))].sort();
    const programas = [...new Set(l.map((r) => r.programa))];
    const rot = (p) => l.find((r) => r.programa === p) ?? {};   // #744
    return { anos, programas, v: (a, p) => l.find((r) => r.ano === a && r.programa === p)?.valor, rot, lacuna: lacunas(d?.repasses?.lacunas) };
  });
  const redeValor = (a, rede) => a.redes.find((r) => r.rede === rede);
  const outrasRedes = (a) => a.redes.filter((r) => r.rede !== "municipal" && r.rede !== "estadual");
  const pctBr = (v) => `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`;
  const escolas = (n) => `${n} ${n === 1 ? "escola" : "escolas"}`;
  const dataBr = (s) => (s ? s.slice(0, 10).split("-").reverse().join("/") : "data não registrada");

  function poeNoEndereco() {
    const u = new URL(window.location.href);
    if (anoExec) u.searchParams.set("ano_execucao", anoExec); else u.searchParams.delete("ano_execucao");
    if (exPdde) u.searchParams.set("exercicio_pdde", exPdde); else u.searchParams.delete("exercicio_pdde");
    window.history.replaceState(window.history.state, "", u.pathname + u.search);
  }

  async function carregar() {
    erro = null;
    try {
      d = await getCityDinheiro(ibge, anoExec || null, exPdde || null);
      poeNoEndereco();
    } catch (err) {
      d = null;
      erro = err instanceof ApiError && err.status === 404
        ? "Município não encontrado."
        : "Não foi possível carregar o dinheiro da educação deste município.";
    } finally {
      carregando = false;
    }
  }

  async function csv() {
    baixando = true;
    erroCsv = null;
    try {
      await baixarCityDinheiroCsv(ibge, anoExec || null, exPdde || null);
    } catch {
      erroCsv = "Não foi possível baixar o CSV.";
    } finally {
      baixando = false;
    }
  }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    ibge = p.get("codigo_ibge") ?? p.get("ibge");
    if (!ibge || !/^\d{7}$/.test(ibge)) {
      carregando = false;
      erro = "Código IBGE do município não informado (?codigo_ibge=XXXXXXX).";
      return;
    }
    const a = p.get("ano_execucao");
    if (a && /^\d{4}$/.test(a)) anoExec = a;
    const ep = p.get("exercicio_pdde");
    if (ep && /^\d{4}$/.test(ep)) exPdde = ep;
    carregar();
  });
</script>

<div class="space-y-6 max-w-5xl mx-auto">
  {#if carregando}
    <p class="text-gray-500 text-center py-12">Carregando…</p>
  {:else if erro}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4" role="alert">{erro}</div>
  {:else if d}
    <header class="flex flex-wrap items-start justify-between gap-3">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">O dinheiro da educação em {titulo}</h1>
        {#if d.amazonia_legal?.dentro}
          <!-- #723: a marca da Amazônia Legal (lista do IBGE) -->
          <p class="mt-1"><span class="inline-flex items-center gap-1 text-xs font-medium rounded-full border border-emerald-300 bg-emerald-50 text-emerald-900 px-2 py-0.5"
            title="Município da Amazônia Legal pela lista oficial do IBGE">🌳 Amazônia Legal{d.amazonia_legal.edicao ? ` (IBGE ${d.amazonia_legal.edicao})` : ""}</span></p>
        {/if}
        <p class="text-sm text-gray-600 mt-1">
          Os repasses federais, o PDDE das escolas, a execução do orçamento da educação, os mínimos legais e a folha da rede
          municipal — só com dados públicos, com a fonte e a data de cada número.
        </p>
      </div>
      <div class="flex flex-wrap gap-2 print:hidden">
        <button type="button" onclick={() => window.print()} class="px-4 py-2 rounded-md bg-blue-600 text-white text-sm font-semibold hover:bg-blue-700">Imprimir / salvar PDF</button>
        <button type="button" disabled={baixando} onclick={csv} class="px-4 py-2 rounded-md bg-gray-200 text-gray-800 text-sm font-medium hover:bg-gray-300 disabled:opacity-50">Baixar CSV</button>
      </div>
    </header>
    {#if erroCsv}<p class="text-sm text-red-700" role="alert">{erroCsv}</p>{/if}
    <p class="text-xs text-gray-600">{d.aviso}</p>

    <!-- 1. repasses federais -->
    <section class="space-y-2 print:break-inside-avoid" aria-labelledby="mun-repasses">
      <h2 id="mun-repasses" class="text-lg font-semibold text-gray-900">1. Os repasses federais da educação ao município</h2>
      {#if rep.anos.length === 0}
        <p class="text-sm text-gray-700">Sem repasse federal da educação carregado para este município.</p>
      {:else}
        <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
          <table class="w-full text-sm" aria-label="Repasses federais por programa e ano">
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr><th class="px-3 py-2 text-left" scope="col">Programa</th>
                {#each rep.anos as a (a)}<th class="px-3 py-2 text-right" scope="col">{a}{#if coberturaRepasse(d.repasses, a)}<span class="block font-normal text-amber-800" data-testid="repasse-ate">{coberturaRepasse(d.repasses, a)}</span>{/if}</th>{/each}</tr>
            </thead>
            <tbody>
              {#each rep.programas as p (p)}
                <tr class="border-t border-gray-100">
                  <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900" title={rep.rot(p).acao ? `Ação orçamentária ${rep.rot(p).acao}` : ""}>{rep.rot(p).rotulo ?? p}</th>
                  {#each rep.anos as a (a)}<td class="px-3 py-2 text-right tabular-nums">{#if rep.lacuna(a, p)}<span class="text-amber-800 text-xs" title={TEXTO_LACUNA} data-testid="lacuna">⚠️ sem registro</span>{:else}{fmtMoeda(rep.v(a, p))}{/if}</td>{/each}
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
      {#if d.repasse_por_aluno}
        {@const p = d.repasse_por_aluno}
        <!-- #723: o repasse por aluno contra a mediana das redes do mesmo porte na UF -->
        <p class="text-sm text-gray-800" data-testid="repasse-por-aluno">
          Em {p.ano}, a União repassou <strong>{fmtMoeda(p.repasse_por_aluno)}</strong> por aluno da rede municipal
          ({fmtMoeda(p.complementacao_fundeb_por_aluno)} de complementação do Fundeb){#if p.mediana_porte != null};
            a mediana das {p.redes_porte} redes do mesmo porte em {d.municipio.uf} é {fmtMoeda(p.mediana_porte)}
            ({p.vs_mediana_porte > 0 ? "+" : ""}{pctBr(p.vs_mediana_porte)}){/if}.
          <a class="text-blue-700 hover:underline print:hidden" href={`/municipio/comparar-redes?uf=${d.municipio.uf}`}>Comparar com as redes de {d.municipio.uf} →</a>
        </p>
      {/if}
      {#if d.repasses.nota_pdde && rep.programas.includes("PDDE")}<p class="text-xs text-gray-600" data-testid="nota-pdde">{d.repasses.nota_pdde}</p>{/if}
      {#if rep.anos.some((a) => rep.programas.some((p) => rep.lacuna(a, p)))}<p class="text-xs text-amber-900">⚠️ {TEXTO_LACUNA}</p>{/if}
      <p class="text-xs text-gray-500">Fonte: {d.repasses.fonte.nome}. Carga de {dataBr(d.repasses.fonte.data_carga)}.{#if d.repasse_por_aluno} Por aluno: matrículas da rede municipal no Censo {d.repasse_por_aluno.ano_censo}.{/if}</p>
    </section>

    <!-- 2. PDDE -->
    <section class="space-y-2 print:break-inside-avoid" aria-labelledby="mun-pdde">
      <h2 id="mun-pdde" class="text-lg font-semibold text-gray-900">2. O PDDE das escolas do município</h2>
      <p class="text-sm text-gray-600">O Programa Dinheiro Direto na Escola é pago às unidades executoras (UEx: APM, caixa escolar) das escolas, por rede.</p>
      {#if d.pdde.anos.length === 0}
        <p class="text-sm text-gray-700">Sem repasse do PDDE carregado para este município.</p>
      {:else}
        <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
          <table class="w-full text-sm" aria-label="PDDE por rede e ano">
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr>
                <th class="px-3 py-2 text-left" scope="col">Ano</th>
                <th class="px-3 py-2 text-right" scope="col">Todas as UEx</th>
                <th class="px-3 py-2 text-right" scope="col">Escolas municipais</th>
                <th class="px-3 py-2 text-right" scope="col">Escolas estaduais</th>
                <th class="px-3 py-2 text-right" scope="col">Outras escolas</th>
                <th class="px-3 py-2 text-right" scope="col">UEx sem escola ligada</th>
                <th class="px-3 py-2 text-left" scope="col">1ª parcela (mês usual)</th>
              </tr>
            </thead>
            <tbody>
              {#each d.pdde.anos as a (a.ano)}
                {@const mun = redeValor(a, "municipal")}
                {@const est = redeValor(a, "estadual")}
                {@const outras = outrasRedes(a)}
                <tr class="border-t border-gray-100 align-top">
                  <!-- #1075 (PU-01): o ano aberto, com o mês dos repasses (os mesmos arquivos da CGU) -->
                  <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{a.ano}{#if coberturaRepasse(d.repasses, a.ano)}<span class="block text-xs font-normal text-amber-800" data-testid="pdde-ate">{coberturaRepasse(d.repasses, a.ano)}</span>{/if}</th>
                  <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(a.total_uex)}<span class="block text-xs text-gray-500">{a.n_uex} UEx</span></td>
                  <td class="px-3 py-2 text-right tabular-nums">{mun ? fmtMoeda(mun.valor) : "—"}<span class="block text-xs text-gray-500">{mun ? escolas(mun.n_escolas) : ""}</span></td>
                  <td class="px-3 py-2 text-right tabular-nums">{est ? fmtMoeda(est.valor) : "—"}<span class="block text-xs text-gray-500">{est ? escolas(est.n_escolas) : ""}</span></td>
                  <td class="px-3 py-2 text-right tabular-nums">{outras.length ? fmtMoeda(outras.reduce((s, r) => s + r.valor, 0)) : "—"}</td>
                  <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(a.sem_escola_ligada)}</td>
                  <td class="px-3 py-2">
                    {a.mes_usual_municipio_nome ?? "—"}
                    {#if a.mes_usual_pais}<span class="block text-xs text-gray-500">no país: {MESES[a.mes_usual_pais - 1]}{a.mes_p75_pais ? ` (3/4 até ${MESES[a.mes_p75_pais - 1]})` : ""}</span>{/if}
                  </td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
      <p class="text-xs text-gray-500">
        Fonte: {d.pdde.fonte.nome}, carga de {dataBr(d.pdde.fonte.data_carga)}, e o PDDE Info do FNDE. A divisão por rede depende da
        ligação de cada UEx à sua escola ({d.pdde.metodo}); o que não foi ligado com segurança aparece em "UEx sem escola ligada".
      </p>
      {#if d.pdde.fnde}
        {@const f = d.pdde.fnde}
        <!-- #779 (DS-02): a situação das escolas municipais no FNDE, pública -->
        <div class="space-y-2 pt-2" data-testid="fnde-publico">
          <div class="flex flex-wrap items-end justify-between gap-2">
            <h3 class="text-sm font-semibold text-gray-900">A prestação de contas do PDDE das escolas municipais no FNDE{f.exercicio ? `, exercício ${f.exercicio}` : ""}</h3>
            {#if (f.exercicios_disponiveis ?? []).length > 1}
              <!-- #810 (DV-04): a pendência e o retido de cada exercício (pdde-retido-v2) -->
              <label class="text-xs text-gray-600">Exercício
                <select class="ml-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="fnde-exercicio"
                  value={String(f.exercicio)} onchange={(e) => { exPdde = e.currentTarget.value; carregar(); }}>
                  {#each f.exercicios_disponiveis as a (a)}<option value={String(a)}>{a}</option>{/each}
                </select></label>
            {/if}
          </div>
          {#if !f.com_dado}
            <p class="text-sm text-gray-700">Sem dado do PDDE Info para as escolas municipais deste município.</p>
          {:else}
            {#if f.com_pendencia_eex}
              <p role="alert" class="rounded-md border border-red-300 bg-red-50 px-3 py-2 text-sm text-red-900" data-testid="fnde-eex">
                <strong>{f.com_pendencia_eex} escola(s) municipal(is) com pendência de prestação de contas da prefeitura (EEx/EM)</strong>
                no FNDE{f.exercicios.length ? `, exercício ${f.exercicios.join(", ")}` : ""}. A prestação de contas dessas escolas é da prefeitura, não da escola.
                {#if textoRetido(f.retido)}<span class="block mt-1" data-testid="fnde-eex-valor">{textoRetido(f.retido)}</span>{/if}
              </p>
            {/if}
            <p class="text-sm text-gray-800" data-testid="fnde-resumo">
              De {f.com_dado} escola(s) municipal(is) com dado do FNDE: {f.com_pendencia_eex} com pendência da prefeitura (EEx/EM) e
              {f.com_pendencia_uex} com pendência da própria escola (UEx, a associação que recebe o PDDE).
            </p>
            <PddeRetido retido={f.retido} />
            {#if f.escolas_com_pendencia.length}
              <details class="text-sm">
                <summary class="cursor-pointer text-blue-700">As {f.escolas_com_pendencia.length} escola(s) com pendência</summary>
                <ul class="mt-1 space-y-0.5 text-gray-800">
                  {#each f.escolas_com_pendencia as e (e.cod_inep)}
                    <li>{e.nome} <span class="text-xs text-gray-500">(INEP {e.cod_inep})</span>: {textoPendencia({ ...e, pendencia_atual: true })}{#if textoValorEscola(e)}; {textoValorEscola(e)}{/if}</li>
                  {/each}
                </ul>
              </details>
            {/if}
          {/if}
          <p class="text-xs text-gray-500">Fonte: {f.fonte.nome}, carga de {dataBr(f.fonte.data_carga)}. O exercício é o consultado pelo FNDE.</p>
        </div>
      {/if}
    </section>

    <!-- 3. execução -->
    <section class="space-y-2" aria-labelledby="mun-execucao">
      <div class="flex flex-wrap items-end justify-between gap-3">
        <h2 id="mun-execucao" class="text-lg font-semibold text-gray-900">
          3. A execução do orçamento da educação{x ? ` — ${x.fechado ? `exercício ${x.exercicio}, fechado` : `${x.exercicio}, até o ${x.bimestre}º bimestre`}` : ""}
        </h2>
        {#if d.execucao.anos.length > 1}
          <label class="text-xs text-gray-600 print:hidden"><span class="block">Exercício</span>
            <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={anoExec} onchange={carregar} title="O exercício da execução e dos mínimos legais">
              <option value="">O último fechado</option>
              {#each d.execucao.anos as a (a.exercicio)}<option value={String(a.exercicio)}>{a.exercicio}</option>{/each}
            </select></label>
        {/if}
      </div>
      {#if x}
        <ExecucaoEducacaoTabela {x} nome={titulo} />
        <p class="text-xs text-gray-600 font-medium">{x.aviso}</p>
      {:else}
        <p class="text-sm text-gray-700">Sem a execução do orçamento da educação carregada para este município ({d.execucao.fonte.nome}).</p>
      {/if}
    </section>

    <!-- 4. mínimos legais -->
    <section class="space-y-2 print:break-inside-avoid" aria-labelledby="mun-minimos">
      <h2 id="mun-minimos" class="text-lg font-semibold text-gray-900">4. Os mínimos legais da educação</h2>
      {#if d.minimos.minimos}
        <MinimosLegais m={d.minimos.minimos} nome={titulo} fundebFolha={d.minimos.fundeb_folha} />
      {:else}
      <p class="text-sm text-gray-700">{d.minimos.texto}</p>
      {#if d.minimos.fundeb_folha}
        {@const f = d.minimos.fundeb_folha}
        <p class="text-sm text-gray-700">
          Enquanto isso, pela folha da rede municipal: a remuneração paga com o Fundeb equivale a <strong>{pctBr(f.parte_70)}</strong>
          da receita do Fundeb de {f.ano_receita}{f.estimada ? " (estimativa)" : ""} — o mínimo legal é 70%. É um cálculo do EduMaps,
          não a verificação legal; vale o julgamento do tribunal de contas.
        </p>
      {/if}
      {/if}
    </section>

    <!-- 5. folha -->
    <section class="space-y-2 print:break-inside-avoid" aria-labelledby="mun-folha">
      <h2 id="mun-folha" class="text-lg font-semibold text-gray-900">5. A folha da rede municipal</h2>
      {#if d.folha}
        <p class="text-sm text-gray-700">
          Em {d.folha.ano} ({d.folha.meses} {d.folha.meses === 1 ? "mês" : "meses"} com folha): <strong>{fmtMoeda(d.folha.total)}</strong> pagos a
          {d.folha.profissionais?.toLocaleString("pt-BR") ?? "—"} profissionais da educação, dos quais {fmtMoeda(d.folha.fundeb_70)} com o Fundeb 70%.
        </p>
        <p class="text-sm print:hidden">
          <a class="text-blue-700 hover:underline" href={`/municipio/financeiro?codigo_ibge=${d.municipio.codigo_ibge}`}>Ver a folha da rede em detalhe →</a>
        </p>
        <p class="text-xs text-gray-500">Fonte: {d.folha.fonte.nome}. Carga de {dataBr(d.folha.data_carga)}.</p>
      {:else}
        <p class="text-sm text-gray-700">Sem a folha da rede municipal carregada para este município (SIOPE).</p>
      {/if}
    </section>
  {/if}
</div>
