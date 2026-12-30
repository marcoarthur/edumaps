<!-- src/features/rede/pages/RedePage.svelte -->
<script>
  // Painel da rede (#394, #396): as redes da conta e, por escola, o plano de
  // gestão vigente com o andamento ("N de M metas medidas"; sem medida é texto,
  // nunca 0%), as ações atrasadas, as que vencem em 7 dias e as evidências.
  // Filtro e ordenação para achar quem precisa de apoio. Do painel, abre-se o
  // relatório de cada escola, só leitura. Embaixo, o custo por fonte de
  // recurso, consolidado e por escola (#398). Exige sessão com papel `rede`.
  import { onMount } from "svelte";
  import { getRedeMe, getRedePainel, getRedeCustos, getRedeMatriculas, getRedeContasEscolas, getRedeMural } from "../api/redeApi.js";
  import { logoutGestor } from "@/features/gestor/api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import { pct, fmtData } from "@/features/gestor/constants/planos.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";
  import RedeCustos from "../components/RedeCustos.svelte";
  import RedeDinheiroCartao from "../components/RedeDinheiroCartao.svelte";
  import RedeGestaoCenso from "../components/RedeGestaoCenso.svelte";   // #992
  import { respostaRede } from "../utils/respostaRede.js";
  import { Resposta, IndiceSecoes, Secao } from "@/shared/ui";
  import MatriculasEvolucao from "@/shared/components/MatriculasEvolucao.svelte";   // #780

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);
  let conta = $state(null);
  let painel = $state(null);
  let custos = $state(null);
  let erroCustos = $state(false);

  // Exercício dos custos (#404): recarrega só a seção de custos.
  async function trocarExercicio(ano) {
    try {
      custos = await getRedeCustos(ano);
      erroCustos = false;
    } catch {
      erroCustos = true;
    }
  }
  // #1011: a frase-resposta lê também as contas e a fila do Mural, que
  // agora moram em /rede/escolas e /rede/mural.
  let contasResumo = $state(null);
  let muralResumo = $state(null);
  let lidoExtra = $state(false);
  const resposta = $derived(painel && lidoExtra ? respostaRede(painel, contasResumo, muralResumo, { filtrar }) : null);
  function filtrar(f) {
    filtro = f;
    document.getElementById("escolas")?.scrollIntoView?.({ block: "start" });
  }
  const rotuloRede = $derived(
    conta?.vinculos?.length === 1
      ? `Rede ${conta.vinculos[0].dependencia.toLowerCase()} de ${conta.vinculos[0].municipio} (${conta.vinculos[0].uf})`
      : "Rede",
  );
  const SECOES = [
    { id: "escolas", rotulo: "As escolas e os planos" },
    { id: "dinheiro", rotulo: "Dinheiro" },
    { id: "matriculas", rotulo: "Matrículas" },
    { id: "gestao", rotulo: "Gestão no Censo" },
  ];

  let filtro = $state("todas");
  let ordem = $state("nome");

  const FILTROS = [
    { valor: "todas", rotulo: "Todas as escolas" },
    { valor: "sem_plano", rotulo: "Sem plano vigente" },
    { valor: "atrasadas", rotulo: "Com ações atrasadas" },
    { valor: "sem_andamento", rotulo: "Plano sem metas medidas" },
  ];
  const ORDENS = [
    { valor: "nome", rotulo: "Nome da escola" },
    { valor: "atrasadas", rotulo: "Mais ações atrasadas" },
    { valor: "andamento", rotulo: "Menor andamento" },
  ];

  const andamento = (p) => p?.progresso?.valor;
  const semAndamento = (e) => e.plano && (andamento(e.plano) === null || andamento(e.plano) === undefined);

  let linhas = $derived.by(() => {
    if (!painel) return [];
    let l = painel.escolas.filter((e) =>
      filtro === "sem_plano" ? !e.plano
      : filtro === "atrasadas" ? (e.plano?.n_atrasadas ?? 0) > 0
      : filtro === "sem_andamento" ? semAndamento(e)
      : true);
    const porNome = (a, b) => a.nome.localeCompare(b.nome, "pt-BR");
    if (ordem === "atrasadas") {
      l = [...l].sort((a, b) => (b.plano?.n_atrasadas ?? -1) - (a.plano?.n_atrasadas ?? -1) || porNome(a, b));
    } else if (ordem === "andamento") {
      // sem plano e sem medida vêm primeiro (é quem mais precisa de olhar), depois o menor andamento
      const chave = (e) => (!e.plano ? -2 : semAndamento(e) ? -1 : andamento(e.plano));
      l = [...l].sort((a, b) => chave(a) - chave(b) || porNome(a, b));
    } else {
      l = [...l].sort(porNome);
    }
    return l;
  });

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    semPermissao = false;
    try {
      conta = await getRedeMe();
      painel = await getRedePainel();
      lidoExtra = false;
      [contasResumo, muralResumo] = await Promise.all([
        getRedeContasEscolas().catch(() => null),
        getRedeMural().catch(() => null),
      ]);
      lidoExtra = true;
      // os custos não seguram o painel: se falharem, só a seção avisa
      erroCustos = false;
      custos = await getRedeCustos().catch(() => {
        erroCustos = true;
        return null;
      });
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível carregar a rede.";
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
      conta = null;
      precisaLogin = true;
    }
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-2 max-w-5xl mx-auto">
  <header class="flex flex-wrap items-start justify-between gap-3" data-tour="rede-cabecalho">
    <div>
      <p class="text-sm text-gray-600">Painel da rede</p>
      <h1 class="text-pagina font-semibold text-tinta">{rotuloRede}</h1>
      {#if conta}
        <p class="mt-1 text-gray-700">{conta.nome}{conta.cargo ? `, ${conta.cargo.toLowerCase()}` : ""}. Os planos de gestão das escolas, para acompanhar e apoiar.</p>
      {/if}
    </div>
    {#if conta}
      <button type="button" onclick={sair} class="text-sm text-gray-700 underline underline-offset-2 hover:no-underline">Sair</button>
    {/if}
  </header>
  {#if conta?.vinculos.length}
    <nav aria-label="Páginas da rede" class="flex flex-wrap gap-x-4 gap-y-1 text-sm" data-testid="rede-paginas" data-tour="rede-paginas">
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/calendario" data-testid="link-rede-calendario">O calendário da rede</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/pedidos" data-testid="link-rede-pedidos">Os pedidos às escolas</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/autoavaliacao" data-testid="link-rede-autoavaliacao">A autoavaliação das escolas</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/whatsapp" data-testid="link-rede-whatsapp">O WhatsApp da rede</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/censo" data-testid="link-rede-censo">A conferência do Censo</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/equipe" data-testid="link-rede-equipe">A equipe das escolas</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/acumulo" data-testid="link-rede-acumulo">O indício de acúmulo na folha</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/escolas">As contas das escolas</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/mural">O Mural das escolas</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/formacoes">As formações em gestão</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/indicadores">Metas comparáveis por indicador</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/ideb-esperado">IDEB e o esperado pelo contexto</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/relatorios" data-testid="link-rede-relatorios">Relatórios do território (EDA do município)</a>
      <a class="text-acao underline underline-offset-2 hover:no-underline font-semibold" href="/rede/documento">Documento da rede</a>
    </nav>
  {/if}

  {#if carregando}
    <p class="text-gray-500">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da rede." />
  {:else if semPermissao}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">
      Esta página é das contas de rede (secretarias). A sua conta é de escola: use o menu <strong>Gestor</strong>.
    </div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else if conta}
    {#if !conta.vinculos.length}
      <p class="text-gray-700" role="note">Nenhuma rede ligada a esta conta ainda. Fale com o administrador da plataforma.</p>
    {/if}

    {#if conta.vinculos.length && painel}
      <div class="min-h-16" data-tour="rede-resposta">
        {#if resposta}
          <Resposta frase={resposta.frase} itens={resposta.itens} />
        {:else}
          <p class="py-5 text-gray-600" data-testid="resposta-lendo">Lendo o que pede atenção na rede…</p>
        {/if}
      </div>

      <IndiceSecoes secoes={SECOES} tour="rede-indice" />

      <!-- o índice já traça a linha: a primeira seção não repete a borda -->
      <div class="[&>section:first-child]:border-t-0">
      <Secao id="escolas" titulo="As escolas e os planos">
      <p class="mb-3 text-gray-700" data-testid="rede-totais" data-tour="rede-escolas">
        {painel.totais.escolas} {painel.totais.escolas === 1 ? "escola" : "escolas"} em atividade: {painel.totais.com_plano_vigente} com plano vigente e {painel.totais.sem_plano_vigente} sem; {painel.totais.acoes_atrasadas} {painel.totais.acoes_atrasadas === 1 ? "ação atrasada" : "ações atrasadas"}.
      </p>
      <section class="space-y-2" aria-label="Escolas da rede">
        <div class="flex flex-wrap items-end gap-3">
          <label class="text-xs text-gray-600"><span class="block">Mostrar</span>
            <select bind:value={filtro} class="mt-1 h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
              {#each FILTROS as f (f.valor)}<option value={f.valor}>{f.rotulo}</option>{/each}
            </select></label>
          <label class="text-xs text-gray-600"><span class="block">Ordenar por</span>
            <select bind:value={ordem} class="mt-1 h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
              {#each ORDENS as o (o.valor)}<option value={o.valor}>{o.rotulo}</option>{/each}
            </select></label>
          <p class="text-xs text-gray-500 ml-auto">{linhas.length} de {painel.escolas.length} escola(s)</p>
        </div>
        <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
          <table class="w-full text-sm">
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr>
                <th class="text-left px-3 py-2" scope="col">Escola</th>
                <th class="text-left px-3 py-2" scope="col">Plano vigente</th>
                <th class="text-left px-3 py-2" scope="col">Andamento</th>
                <th class="text-right px-3 py-2" scope="col">Atrasadas</th>
                <th class="text-right px-3 py-2" scope="col">Vencem em 7 dias</th>
                <th class="text-right px-3 py-2" scope="col">Evidências</th>
                <th class="text-left px-3 py-2" scope="col">Atualizado</th>
                <th class="px-3 py-2" scope="col"><span class="sr-only">Relatório</span></th>
              </tr>
            </thead>
            <tbody>
              {#each linhas as e (e.cod_inep)}
                <tr class="border-t border-gray-100 align-top">
                  <td class="px-3 py-2">
                    <p class="font-medium text-gray-900">{e.nome}</p>
                    <p class="text-xs text-gray-500">INEP {e.cod_inep} · {e.municipio}/{e.uf}</p>
                  </td>
                  {#if e.plano}
                    <td class="px-3 py-2">
                      {e.plano.titulo}
                      {#if e.plano.n_vigentes > 1}<span class="block text-xs text-amber-800">{e.plano.n_vigentes} planos vigentes; mostra o mais recente</span>{/if}
                    </td>
                    <td class="px-3 py-2">
                      {#if andamento(e.plano) !== null && andamento(e.plano) !== undefined}
                        <span class="font-semibold">{pct(andamento(e.plano))}</span>
                      {:else}
                        <span class="text-amber-800">Sem metas medidas</span>
                      {/if}
                      <span class="block text-xs text-gray-500">{e.plano.progresso.n_medidas} de {e.plano.progresso.n_metas} meta(s) medida(s)</span>
                    </td>
                    <td class="px-3 py-2 text-right {e.plano.n_atrasadas ? 'text-red-700 font-semibold' : ''}">{e.plano.n_atrasadas}</td>
                    <td class="px-3 py-2 text-right">{e.plano.n_vencem_7d}</td>
                    <td class="px-3 py-2 text-right">{e.plano.n_evidencias}</td>
                    <td class="px-3 py-2 text-xs text-gray-600">{fmtData(e.plano.atualizado_em)}</td>
                    <td class="px-3 py-2"><a href={`/rede/escolas/${e.cod_inep}/planos/${e.plano.id}/relatorio`} class="text-blue-700 hover:underline text-xs" aria-label={`Relatório de ${e.nome}`}>Relatório</a></td>
                  {:else}
                    <td class="px-3 py-2 text-amber-800" colspan="7">
                      Sem plano vigente{#if e.n_planos}{` (${e.n_planos} plano(s) em rascunho ou encerrado)`}{/if}
                    </td>
                  {/if}
                </tr>
              {:else}
                <tr><td colspan="8" class="px-3 py-4 text-center text-gray-500">Nenhuma escola neste filtro.</td></tr>
              {/each}
            </tbody>
          </table>
        </div>
        <p class="text-xs text-gray-500">
          Escolas em atividade pelo Censo Escolar mais recente. O andamento é a média das metas já medidas; os
          valores oficiais novos entram todo dia de manhã, sem a escola precisar abrir o plano.
        </p>
      </section>

      </Secao>

      <Secao id="dinheiro" titulo="O dinheiro da rede" resumo="Os repasses e o custo dos planos por fonte de recurso, consolidado e por escola." recolhivel aberta={false}>
        <div class="space-y-6">
          <RedeDinheiroCartao />
          {#if custos}
            <RedeCustos {custos} onExercicio={trocarExercicio} />
          {:else if erroCustos}
            <p class="text-sm text-red-700">Não foi possível carregar os custos da rede.</p>
          {/if}
        </div>
      </Secao>

      <Secao id="matriculas" titulo="As matrículas da rede" resumo="Como as matrículas mudaram nos últimos anos, por etapa, ao lado das outras redes do município." recolhivel aberta={false}>
        <MatriculasEvolucao carregar={getRedeMatriculas} titulo="As matrículas da rede" rede />
      </Secao>

      <Secao id="gestao" titulo="A gestão das escolas no Censo" resumo="A formação e a via de acesso dos gestores da rede, ao lado da UF." recolhivel aberta={false}>
        <RedeGestaoCenso />
      </Secao>
      </div>
    {/if}
  {/if}
</div>
