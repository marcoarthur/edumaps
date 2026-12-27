<script>
  // src/features/gestor/pages/DinheiroPage.svelte
  //
  // #715 (épico #712): "O dinheiro da minha escola". Os repasses do PDDE à UEx
  // da escola, por ano e mês, com o calendário usual, a inconstância entre os
  // anos e o repasse por aluno frente às escolas semelhantes. No topo, o
  // cartão da UEx (#714): sem UEx ligada não há linha do tempo.
  import { onMount } from "svelte";
  import { getLinhaDoTempo } from "../api/gestorPddeApi.js";
  import { fetchMe, logoutGestor } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken, clearSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import UexEscolaCard from "../components/UexEscolaCard.svelte";
  import RepassesAno from "../components/dinheiro/RepassesAno.svelte";
  import ExecucaoPdde from "../components/dinheiro/ExecucaoPdde.svelte";
  import PrestacaoPdde from "../components/dinheiro/PrestacaoPdde.svelte";

  let inep = $state(null);
  let gestor = $state(null);
  let carregando = $state(true);
  let precisaLogin = $state(false);
  let error = $state(null);
  let dados = $state(null);

  const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
  const ROTULO = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];
  // #1077 (GP-01): o ano que a carga ainda não fechou
  const MESES_NOME = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
  const ateMes = (ab) => (ab ? `até ${MESES_NOME[ab.ate_mes - 1]}${ab.mes_parcial ? ", parcial" : ""}` : "");
  const POSICAO = {
    acima: "acima da mediana das escolas semelhantes",
    abaixo: "abaixo da mediana das escolas semelhantes",
    proximo: "perto da mediana das escolas semelhantes",
  };

  const escala = $derived.by(() => {
    const vals = (dados?.anos ?? []).flatMap((a) => a.meses);
    return { max: Math.max(0, ...vals), min: Math.min(0, ...vals) };
  });

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    try {
      const me = await fetchMe();
      gestor = me;
      inep = me.cod_inep;
      dados = await getLinhaDoTempo(me.cod_inep);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar os repasses.";
    } finally {
      carregando = false;
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  async function sair() {
    try {
      await logoutGestor();
    } finally {
      clearSessaoToken();
      gestor = null;
      precisaLogin = true;
    }
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-6 max-w-4xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">O dinheiro da escola</h1>
      <p class="text-sm text-gray-600 mt-1">
        Os repasses do PDDE (Programa Dinheiro Direto na Escola) à associação da escola, mês a mês.
      </p>
    </div>
    <div class="flex items-center gap-2">
      {#if gestor}
        <button type="button" onclick={sair} class="px-3 py-1.5 rounded-md bg-gray-200 text-gray-700 text-xs font-medium hover:bg-gray-300 transition-colors">Sair</button>
      {/if}
      {#if inep}
        <a href={`/gestor/painel?inep=${inep}`} class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300 transition-colors">← Painel</a>
      {/if}
    </div>
  </header>

  {#if carregando}
    <p class="text-gray-500 text-center py-12">Carregando os repasses…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre para ver o dinheiro da escola." />
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4" role="alert">{error}</div>
  {:else if dados}
    <UexEscolaCard {inep} />

    {#if !dados.ligada}
      <div class="rounded-md bg-gray-50 border border-gray-200 text-gray-700 text-sm p-4">
        Nenhuma UEx está ligada a esta escola, então ainda não há repasses para mostrar. Confirme ou escolha a UEx no cartão acima.
      </div>
    {:else}
      <section class="space-y-3">
        <h2 class="text-lg font-bold text-gray-900">Os repasses por ano</h2>
        {#if dados.inconstancia}
          <p class="text-sm text-gray-700">{dados.inconstancia.frase}</p>
        {/if}
        <p class="text-xs text-gray-500">
          Barras na mesma escala em todos os anos. A comparação entre anos usa só os anos completos; na tabela, "·" é mês ainda não carregado. A barra mais escura é a primeira parcela do ano; a linha tracejada,
          o mês em que metade das UEx do país recebeu a primeira parcela. Barras abaixo da linha são estornos.
        </p>
        {#each dados.anos as a (a.ano)}
          <div class="bg-white border border-gray-200 rounded-lg p-4 space-y-1">
            <div class="flex items-baseline justify-between gap-3">
              <h3 class="font-semibold text-gray-900">{a.ano}{#if a.aberto}<span class="ml-2 text-sm font-normal text-amber-800" data-testid="pdde-escola-ate">{ateMes(a.aberto)}: o ano ainda não acabou na base</span>{/if}</h3>
              <span class="text-sm text-gray-800">Total: <strong>{brl.format(a.total)}</strong></span>
            </div>
            <RepassesAno ano={a.ano} meses={a.meses} {escala} mesUsual={a.calendario?.mes_mediano} primeira={a.primeira_parcela} />
            <p class="text-sm text-gray-700">{a.frase_calendario}</p>
          </div>
        {/each}

        <details class="text-sm">
          <summary class="cursor-pointer text-gray-700">Ver os valores em tabela</summary>
          <div class="overflow-x-auto mt-2">
            <table class="min-w-full text-xs">
              <thead>
                <tr class="text-left text-gray-600">
                  <th class="pr-2 py-1">Ano</th>
                  {#each ROTULO as r (r)}<th class="px-1 py-1 text-right">{r}</th>{/each}
                  <th class="pl-2 py-1 text-right">Total</th>
                </tr>
              </thead>
              <tbody>
                {#each dados.anos as a (a.ano)}
                  <tr class="border-t border-gray-100">
                    <td class="pr-2 py-1 font-medium">{a.ano}</td>
                    {#each a.meses as v, i (i)}<td class="px-1 py-1 text-right tabular-nums">{#if a.aberto && i + 1 > a.aberto.ate_mes}<span class="text-gray-400" title="Ainda não carregado" data-testid="mes-nao-carregado">·</span>{:else}{v === 0 ? "—" : brl.format(v)}{/if}</td>{/each}
                    <td class="pl-2 py-1 text-right tabular-nums font-medium">{brl.format(a.total)}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
        </details>
      </section>

      {#if dados.por_aluno}
        {@const p = dados.por_aluno}
        <section class="bg-white border border-gray-200 rounded-lg p-4 space-y-1">
          <h2 class="text-lg font-bold text-gray-900">Por aluno, em {p.ano}{#if p.aberto}{" "}({ateMes(p.aberto)}){/if}</h2>
          {#if p.aberto}<p class="text-xs text-amber-900" data-testid="por-aluno-aberto">O ano ainda não acabou na base: o valor é o recebido até agora, e as escolas semelhantes estão no mesmo corte.</p>{/if}
          {#if p.valor == null}
            <p class="text-sm text-gray-700">Sem matrículas da escola no Censo para calcular o repasse por aluno.</p>
          {:else}
            <p class="text-sm text-gray-800">
              <strong>{brl.format(p.valor)}</strong> por aluno ({p.matriculas} matrículas no Censo {p.ano_censo}).
            </p>
            {#if p.semelhantes.n >= 3}
              <p class="text-sm text-gray-700">
                A mediana de {p.semelhantes.n} escolas semelhantes
                ({p.semelhantes.escopo === "estado" ? "no estado" : "no município"}) foi de {brl.format(p.semelhantes.mediana)} por aluno:
                a escola ficou {POSICAO[p.semelhantes.posicao] ?? "sem comparação"}.
              </p>
            {:else}
              <p class="text-sm text-gray-600">
                Poucas escolas semelhantes têm o repasse ligado ({p.semelhantes.n}), então não há comparação.
              </p>
            {/if}
          {/if}
        </section>
      {/if}
    {/if}

    <ExecucaoPdde {inep} />

    <PrestacaoPdde {inep} />

    <p class="text-xs text-gray-500">
      Fonte: <a class="underline" href={dados.fonte.url} target="_blank" rel="noopener">{dados.fonte.nome}</a>{dados.fonte.data_carga ? `, carregada em ${dados.fonte.data_carga}` : ""}.
      Métodos {dados.versoes.ligacao} e {dados.versoes.calendario}.
    </p>
  {/if}
</div>
