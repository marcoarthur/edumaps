<script>
  // src/features/rede/components/RedeCalendario.svelte
  //
  // #1029 (rodada OP, OP-03): "o que vence na rede este mês?". Os prazos que a
  // rede informou (o PDDE, as janelas de adesão, o período eleitoral do Mural)
  // e, por dia, quantas ações dos planos das escolas vencem, com as escolas.
  // Não traz cada ação de cada escola (decisão do developer, 20/12): o plano
  // da escola abre pela lista das escolas.
  import { onMount } from "svelte";
  import { getRedeCalendario, baixarRedeCalendarioIcs } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import CalendarioLista from "@/features/calendario/components/CalendarioLista.svelte";
  import CalendarioControles from "@/features/calendario/components/CalendarioControles.svelte";
  import { periodoMeses, rotuloPeriodo, respostaRede, dataLonga, dataCurta } from "@/features/calendario/utils/calendario.js";

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);
  let desloc = $state(0);
  let baixando = $state(false);
  let erroIcs = $state("");

  const periodo = $derived(periodoMeses(desloc));
  const resposta = $derived(dados ? respostaRede(dados) : null);

  async function carregar() {
    carregando = !dados;
    error = null;
    try {
      dados = await getRedeCalendario(periodo);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar o calendário da rede.";
    } finally {
      carregando = false;
    }
  }

  function mudar(d) {
    desloc = d;
    carregar();
  }

  async function baixar() {
    baixando = true;
    erroIcs = "";
    try {
      await baixarRedeCalendarioIcs();
    } catch {
      erroIcs = "Não foi possível preparar o arquivo agora. Tente de novo.";
    } finally {
      baixando = false;
    }
  }

  onMount(carregar);
</script>

{#if carregando}
  <p class="text-gray-600">Carregando…</p>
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
    onBaixar={baixar}
    {baixando}
    erro={erroIcs}
  />

  <Secao id="cal-rede-prazos" titulo="Os prazos da rede">
    <CalendarioLista atrasados={dados.atrasados} itens={dados.itens}
      vazio="A rede não informou prazo para estes meses. Os prazos do PDDE e as janelas de adesão se informam na página do dinheiro da rede." />
  </Secao>

  <Secao id="cal-rede-acoes" titulo="As ações dos planos das escolas, por dia"
    resumo={dados.acoes_por_dia.length ? `${dados.resumo.acoes_no_periodo} ações em ${dados.acoes_por_dia.length} dias.` : "Nenhuma ação vence no período."}
    recolhivel aberta={dados.acoes_por_dia.length <= 12}>
    {#if dados.acoes_por_dia.length}
      <ul data-testid="cal-rede-dias">
        {#each dados.acoes_por_dia as d (d.data)}
          <li class="grid grid-cols-[10rem_1fr] gap-x-3 py-2 border-b border-regua last:border-b-0" data-testid="cal-rede-dia">
            <span class="text-sm text-gray-700">{dataLonga(d.data)}</span>
            <span>
              <span class="font-medium text-tinta">{d.acoes} {d.acoes === 1 ? "ação" : "ações"}:</span>
              <span class="text-gray-700">{d.escolas.map((e) => `${e.nome} (${e.acoes})`).join("; ")}</span>
            </span>
          </li>
        {/each}
      </ul>
    {:else}
      <p class="text-gray-700">Nenhuma ação dos planos vigentes das escolas vence nestes meses.</p>
    {/if}
  </Secao>

  <Secao id="cal-rede-atrasos" titulo="As escolas com ações atrasadas"
    resumo={dados.escolas_com_atrasos.length ? `${dados.escolas_com_atrasos.length} escolas.` : "Nenhuma."}>
    {#if dados.escolas_com_atrasos.length}
      <ul data-testid="cal-rede-atrasos">
        {#each dados.escolas_com_atrasos as e (e.cod_inep)}
          <li class="py-1.5 border-b border-regua last:border-b-0">
            <span class="font-medium text-tinta">{e.nome}</span>:
            {e.acoes} {e.acoes === 1 ? "ação atrasada" : "ações atrasadas"}, a mais antiga de {dataCurta(e.desde)}.
          </li>
        {/each}
      </ul>
      <p class="mt-2 text-sm print:hidden"><a class="text-acao underline underline-offset-2 hover:no-underline" href="/rede/escolas">Ver as escolas e os planos</a></p>
    {:else}
      <p class="text-gray-700">Nenhuma escola da rede tem ação do plano atrasada.</p>
    {/if}
  </Secao>

  <p class="text-sm text-gray-600" data-testid="calendario-nota">
    O calendário da rede junta os prazos que a rede informou e as ações dos planos vigentes das escolas. Cada ação é
    vista no plano da escola. O arquivo da agenda leva um evento por dia com as ações das escolas.
  </p>
{/if}
