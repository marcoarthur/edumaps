<script>
  // src/features/gestor/pages/CalendarioPage.svelte
  //
  // #1029 (rodada OP, OP-03): "o que vence este mês?". O calendário junta os
  // prazos que já estão no EduMaps (o plano de gestão, o PDDE e as adesões
  // que a rede informa, o período eleitoral do Mural, o assessor, as
  // reuniões e as relações), sem criar prazo novo. Os atrasados no alto.
  import { onMount } from "svelte";
  import { getCalendario, baixarCalendarioIcs } from "../api/gestorCalendarioApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Resposta } from "@/shared/ui";
  import CalendarioLista from "@/features/calendario/components/CalendarioLista.svelte";
  import CalendarioControles from "@/features/calendario/components/CalendarioControles.svelte";
  import { periodoMeses, rotuloPeriodo, respostaEscola, grupoDoTipo } from "@/features/calendario/utils/calendario.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let inep = $state(null);
  let dados = $state(null);
  let desloc = $state(0);
  let ocultos = $state(new Set());
  let baixando = $state(false);
  let erroIcs = $state("");

  const periodo = $derived(periodoMeses(desloc));
  const resposta = $derived(dados ? respostaEscola(dados) : null);
  const todos = $derived(dados ? [...dados.atrasados, ...dados.itens] : []);
  const grupos = $derived([...new Set(todos.map((i) => grupoDoTipo(i.tipo)))]);
  const filtro = $derived(new Set(grupos.filter((g) => !ocultos.has(g))));
  const visivel = (i) => !ocultos.has(grupoDoTipo(i.tipo));

  async function carregar() {
    carregando = !dados;
    error = null;
    precisaLogin = false;
    semAcesso = false;
    try {
      if (!inep) inep = (await fetchMe()).cod_inep;
      dados = await getCalendario(inep, periodo);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar o calendário.";
    } finally {
      carregando = false;
    }
  }

  function mudar(d) {
    desloc = d;
    carregar();
  }

  function alternar(id) {
    const s = new Set(ocultos);
    s.has(id) ? s.delete(id) : s.add(id);
    ocultos = s;
  }

  async function baixar() {
    baixando = true;
    erroIcs = "";
    try {
      await baixarCalendarioIcs(inep);
    } catch {
      erroIcs = "Não foi possível preparar o arquivo agora. Tente de novo.";
    } finally {
      baixando = false;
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

<div class="mx-auto max-w-4xl space-y-4" data-testid="gestor-calendario">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">{dados?.escola?.nome ?? "A escola"}</p>
      <h1 class="text-pagina font-semibold text-tinta">O calendário da escola</h1>
    </div>
    <a href="/gestor/painel" class="text-sm text-acao underline underline-offset-2 hover:no-underline print:hidden">Voltar ao painel</a>
  </header>

  {#if carregando}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <p class="text-gray-700" role="note">Esta página é da conta da escola.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if dados}
    <Resposta frase={resposta.frase} itens={resposta.itens} />

    <CalendarioControles
      rotulo={rotuloPeriodo(periodo.de, periodo.ate)}
      onAnterior={() => mudar(desloc - 1)}
      onProximo={() => mudar(desloc + 1)}
      onHoje={() => mudar(0)}
      deslocado={desloc !== 0}
      {grupos}
      {filtro}
      onFiltro={alternar}
      onBaixar={baixar}
      {baixando}
      erro={erroIcs}
    />

    <p class="hidden print:block font-semibold">Prazos de {rotuloPeriodo(periodo.de, periodo.ate)}</p>
    <CalendarioLista atrasados={dados.atrasados.filter(visivel)} itens={dados.itens.filter(visivel)}
      vazio="Nada vence nem acontece nestes meses." />

    <p class="text-sm text-gray-600 print:text-xs" data-testid="calendario-nota">
      O calendário junta os prazos que já estão no EduMaps: o plano de gestão, os prazos do PDDE e as adesões que a
      rede informa, o período eleitoral do Mural, o assessor, as reuniões e as relações institucionais. Para mudar um
      prazo, abra o item. O arquivo da agenda leva de 30 dias atrás a um ano adiante; baixe de novo quando mudar algo.
    </p>
  {/if}
</div>
