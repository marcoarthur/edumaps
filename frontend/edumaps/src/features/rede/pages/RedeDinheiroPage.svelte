<script>
  // src/features/rede/pages/RedeDinheiroPage.svelte
  //
  // #719 (épico #712): "O dinheiro da rede", na visão da secretaria. Reúne o
  // que antes ficava solto no painel da rede: os totais por programa e ano, as
  // escolas com os indicadores e alertas (filtros e CSV), os prazos e a
  // situação do PDDE, a manutenção e as UEx não ligadas. #720: a execução
  // orçamentária da educação por subfunção (SICONFI).
  import { textoPendencia } from "@/shared/utils/pendenciaFnde.js";   // #762
  import { onMount } from "svelte";
  import { getRedeDinheiro, baixarRedeDinheiroCsv } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";
  import { lacunas, TEXTO_LACUNA } from "@/shared/utils/lacunaPrograma.js";   // #749
  import { coberturaRepasse } from "../utils/anosDinheiro.js";   // #1067
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";
  import RedePddePrestacao from "../components/RedePddePrestacao.svelte";
  import RedeAdesoes from "../components/RedeAdesoes.svelte";   // #869
  import RedePoliticas from "../components/RedePoliticas.svelte";   // #894
  import RedeManutencao from "../components/RedeManutencao.svelte";
  import RedeDiretrizes from "../components/RedeDiretrizes.svelte";   // #842
  import RedeAssessor from "../components/RedeAssessor.svelte";   // #859
  import RedeExecucao from "../components/RedeExecucao.svelte";

  let dados = $state(null);
  let carregando = $state(true);
  let precisaLogin = $state(false);
  let erro = $state(null);
  let filtros = $state({ alerta: false, vinculo: "", q: "" });
  let baixando = $state(false);

  const ALERTA = {
    depois_do_calendario: "parcela depois do calendário",
    saldo_parado: "saldo parado",
    inadimplente: "inadimplente",
    suspensao: "pagamento suspenso",
    pendencia: "pendência no FNDE",
    sem_uex: "sem UEx ligada",
  };
  const MESES = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];

  const params = () => {
    const p = {};
    if (filtros.alerta) p.alerta = 1;
    if (filtros.q.trim()) p.q = filtros.q.trim();
    if (filtros.vinculo) {
      const [dep, mun] = filtros.vinculo.split(":");
      p.dep = dep;
      p.mun = mun;
    }
    return p;
  };

  // os anos e programas dos totais, para a tabela ano × programa
  const tabelaTotais = (t) => {
    const anos = [...new Set(t.linhas.map((l) => l.ano))].sort();
    const programas = [...new Set(t.linhas.map((l) => l.programa))];
    const v = (a, p) => t.linhas.find((l) => l.ano === a && l.programa === p)?.valor;
    // #744: o rótulo legível do programa; a ação orçamentária na dica
    const rot = (p) => t.linhas.find((l) => l.programa === p) ?? {};
    return { anos, programas, v, rot, lacuna: lacunas(t.lacunas) };
  };

  async function carregar() {
    erro = null;
    precisaLogin = false;
    try {
      dados = await getRedeDinheiro(params());
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else erro = err instanceof ApiError ? err.message : "Não foi possível carregar o dinheiro da rede.";
    } finally {
      carregando = false;
    }
  }

  let espera;
  function filtrar() {
    clearTimeout(espera);
    espera = setTimeout(carregar, 250);
  }

  async function csv() {
    baixando = true;
    try {
      await baixarRedeDinheiroCsv(params());
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível baixar o CSV.";
    } finally {
      baixando = false;
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    carregando = true;
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-6 max-w-6xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">O dinheiro da rede</h1>
      <p class="text-sm text-gray-600 mt-1">Repasses, execução orçamentária da educação, alertas do PDDE e manutenção das escolas das redes da sua conta.</p>
    </div>
    <a href="/rede" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Painel da rede</a>
  </header>

  {#if carregando}
    <p class="text-gray-500 text-center py-12">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da rede para ver o dinheiro da rede." />
  {:else if erro && !dados}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4" role="alert">{erro}</div>
  {:else if dados}
    <section class="space-y-3" aria-labelledby="totais-rede">
      <h2 id="totais-rede" class="text-lg font-semibold text-gray-900">Repasses por programa e ano</h2>
      {#each dados.totais as t (`${t.tp_dependencia}-${t.co_municipio}`)}
        {@const tab = tabelaTotais(t)}
        <div class="space-y-1">
          <h3 class="text-sm font-semibold text-gray-800">{t.municipio ?? t.co_municipio} — rede {t.dependencia}</h3>
          {#if tab.anos.length === 0}
            <p class="text-sm text-gray-600">Sem repasse carregado para esta rede.</p>
          {:else}
            <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
              <table class="w-full text-sm" aria-label={`Repasses da rede ${t.dependencia} de ${t.municipio ?? t.co_municipio}`}>
                <thead class="bg-gray-50 text-xs text-gray-600">
                  <tr><th class="px-3 py-2 text-left" scope="col">Programa</th>
                    {#each tab.anos as a (a)}<th class="px-3 py-2 text-right" scope="col">{a}{#if coberturaRepasse(t, a)}<span class="block font-normal text-amber-800" data-testid="repasse-ate">{coberturaRepasse(t, a)}</span>{/if}</th>{/each}</tr>
                </thead>
                <tbody>
                  {#each tab.programas as p (p)}
                    <tr class="border-t border-gray-100">
                      <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900" title={tab.rot(p).acao ? `Ação orçamentária ${tab.rot(p).acao}` : ""}>{tab.rot(p).rotulo ?? p}</th>
                      {#each tab.anos as a (a)}<td class="px-3 py-2 text-right tabular-nums">{#if tab.lacuna(a, p)}<span class="text-amber-800 text-xs" title={TEXTO_LACUNA} data-testid="lacuna">⚠️ sem registro</span>{:else}{fmtMoeda(tab.v(a, p))}{/if}</td>{/each}
                    </tr>
                  {/each}
                </tbody>
              </table>
            </div>
          {/if}
          <p class="text-xs text-gray-500">{t.nota}</p>
          {#if t.tp_dependencia === 3}
            <p class="text-xs"><a class="text-blue-700 hover:underline" href={`/municipio/dinheiro?codigo_ibge=${t.co_municipio}`}>A página pública do dinheiro da educação no município →</a></p>
          {/if}
        </div>
      {/each}
    </section>

    <RedeExecucao />

    <section class="space-y-3" aria-labelledby="escolas-rede">
      <div class="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h2 id="escolas-rede" class="text-lg font-semibold text-gray-900">As escolas ({dados.ano ?? "sem ano"})</h2>
          <p class="text-sm text-gray-600">
            {dados.n_com_alerta} de {dados.n_escolas} escolas com algum alerta. Indicadores do último ano com repasse ({dados.ano ?? "—"}).
          </p>
          <!-- #761: o saldo só soma quem acompanha o PDDE no plano -->
          <p class="text-sm text-gray-600" data-testid="resumo-saldo">
            {#if dados.n_acompanham}
              Saldo estimado das {dados.n_acompanham} escola(s) que acompanham o PDDE no plano: <strong>{fmtMoeda(dados.saldo_estimado_acompanhadas ?? 0)}</strong>
              · {dados.n_sem_acompanhamento} escola(s) sem acompanhamento.
            {:else}
              Nenhuma escola acompanha o PDDE no plano: não há saldo estimado da rede.
              {dados.n_sem_acompanhamento} escola(s) sem acompanhamento.
            {/if}
          </p>
        </div>
        <button type="button" disabled={baixando} onclick={csv} class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50">Baixar CSV</button>
      </div>

      <div class="flex flex-wrap items-end gap-3">
        <label class="inline-flex items-center gap-2 text-sm text-gray-700">
          <input type="checkbox" bind:checked={filtros.alerta} onchange={filtrar} /> Só com alerta
        </label>
        {#if dados.vinculos.length > 1}
          <label class="text-xs text-gray-600"><span class="block">Rede</span>
            <select bind:value={filtros.vinculo} onchange={filtrar} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
              <option value="">Todas</option>
              {#each dados.vinculos as v (v.id)}
                <option value={`${v.tp_dependencia}:${v.co_municipio}`}>{v.municipio ?? v.co_municipio} — {v.dependencia}</option>
              {/each}
            </select></label>
        {/if}
        <label class="text-xs text-gray-600"><span class="block">Escola ou INEP</span>
          <input bind:value={filtros.q} oninput={filtrar} placeholder="Buscar" class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
      </div>
      {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}

      {#if dados.escolas.length === 0}
        <p class="text-sm text-gray-700">Nenhuma escola com esses filtros.</p>
      {:else}
        <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
          <table class="w-full text-sm" aria-label="Escolas da rede">
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr>
                <th class="px-3 py-2 text-left" scope="col">Escola</th>
                <th class="px-3 py-2 text-left" scope="col">UEx</th>
                <th class="px-3 py-2 text-right" scope="col">PDDE recebido</th>
                <th class="px-3 py-2 text-right" scope="col">Por aluno</th>
                <th class="px-3 py-2 text-right" scope="col">1ª parcela</th>
                <th class="px-3 py-2 text-right" scope="col">Saldo estimado</th>
                <th class="px-3 py-2 text-left" scope="col">FNDE</th>
                <th class="px-3 py-2 text-right" scope="col">Essenciais</th>
                <th class="px-3 py-2 text-left" scope="col">Alertas</th>
              </tr>
            </thead>
            <tbody>
              {#each dados.escolas as e (e.cod_inep)}
                <tr class="border-t border-gray-100 align-top">
                  <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{e.nome}<span class="block text-xs font-normal text-gray-500">{e.cod_inep} · {e.dependencia}</span></th>
                  <td class="px-3 py-2">{e.ligacao_rotulo}</td>
                  <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(e.recebido)}</td>
                  <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(e.por_aluno)}</td>
                  <td class="px-3 py-2 text-right">{e.primeira_parcela ? MESES[e.primeira_parcela - 1] : "—"}</td>
                  <td class="px-3 py-2 text-right tabular-nums">{#if e.acompanha_execucao}{fmtMoeda(e.saldo_estimado)}{e.saldo_parado_dias ? ` · parado há ${e.saldo_parado_dias} d` : ""}{:else}<span class="text-gray-500" title="A escola não registra a execução do PDDE no plano: sem o que foi gasto, não há saldo a estimar.">não acompanhado</span>{/if}</td>
                  <td class="px-3 py-2">{e.situacao_fnde ?? "—"}{e.pendencia_atual ? ` · ${textoPendencia(e)}` : ""}</td>
                  <td class="px-3 py-2 text-right">{e.essenciais_abertas}</td>
                  <td class="px-3 py-2 text-xs">{e.alertas.length ? e.alertas.map((a) => ALERTA[a] ?? a).join(", ") : "—"}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
      <p class="text-xs text-gray-500">
        "—" é sem dado, não zero. Saldo parado: repasse há mais de {dados.saldo_parado_dias} dias sem execução registrada no
        plano da escola — só para as escolas que acompanham o PDDE no plano de gestão.
        {dados.n_sem_acompanhamento} escola(s) não registram ações do PDDE no plano: sem o que foi gasto, o saldo delas fica "não acompanhado" (não é o recebido inteiro).
      </p>
    </section>

    <RedePddePrestacao />

    <RedeAdesoes />

    <RedePoliticas />

    <RedeDiretrizes />

    <RedeAssessor />

    <RedeManutencao />

    <section class="space-y-2" aria-labelledby="uex-nao-ligadas">
      <h2 id="uex-nao-ligadas" class="text-lg font-semibold text-gray-900">UEx sem escola ligada</h2>
      <p class="text-sm text-gray-600">UEx que receberam PDDE nos municípios da sua conta e não estão ligadas a nenhuma escola (nem pelo FNDE, nem pelo nome, nem pelo gestor).</p>
      {#each dados.nao_ligadas as m (m.codigo_ibge)}
        <details class="bg-white border border-gray-200 rounded-card p-3 text-sm">
          <summary class="cursor-pointer">{m.nao_ligadas} UEx sem escola · {fmtMoeda(m.valor_nao_ligado)} ({m.ligadas} ligadas)</summary>
          {#if m.uex.length}
            <ul class="mt-2 space-y-1">
              {#each m.uex as u (u.cnpj_uex)}<li>{u.nome_uex} — {fmtMoeda(u.total)}</li>{/each}
            </ul>
          {/if}
        </details>
      {/each}
    </section>
  {/if}
</div>
