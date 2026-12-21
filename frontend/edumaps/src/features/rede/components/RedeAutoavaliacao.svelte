<script>
  // src/features/rede/components/RedeAutoavaliacao.svelte
  //
  // #1033 (rodada OP, OP-07): "em que dimensões a rede está pior, e o que as
  // escolas me pedem?". O retrato da rede pela autoavaliação (Indique): por
  // dimensão e indicador, quantas escolas ficaram em cada cor, sem nome de
  // escola, sem média e sem ordem de escolas (o Indique não é ranking). Só
  // com o piso de escolas concluídas. E os problemas que as escolas
  // decidiram encaminhar à secretaria.
  import { onMount } from "svelte";
  import { getRedeAutoavaliacao } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import CorMarca from "@/features/autoavaliacao/components/CorMarca.svelte";
  import { CORES, respostaRede, nomeDimensao, nomeIndicador } from "@/features/autoavaliacao/utils/autoavaliacao.js";

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);
  let ano = $state(null);
  let abertas = $state({});

  const resposta = $derived(dados ? respostaRede(dados) : null);
  const anosOpcoes = $derived.by(() => {
    const s = new Set((dados?.anos ?? []).map((a) => a.ano));
    if (dados?.ano) s.add(dados.ano);
    return [...s].sort((a, b) => b - a);
  });

  async function carregar() {
    error = null;
    try {
      const r = await getRedeAutoavaliacao(ano);
      // as dimensões abrem recolhidas (o resumo já diz a cor da dimensão)
      abertas = { ...Object.fromEntries((r.agregado ?? []).map((d) => [d.dimensao, false])), ...abertas };
      dados = r;
      ano = r.ano;
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar a autoavaliação das escolas.";
    } finally {
      carregando = false;
    }
  }

  onMount(carregar);
</script>

{#snippet contagem(cores)}
  <span class="flex flex-wrap gap-x-3">
    {#each CORES as c (c)}<span class="whitespace-nowrap"><CorMarca cor={c} rotulo={false} /> {cores[c]}</span>{/each}
  </span>
{/snippet}

{#if carregando}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if dados}
  <div class="space-y-2" data-testid="rede-autoavaliacao">
    <Resposta frase={resposta.frase} itens={resposta.itens} />

    {#if anosOpcoes.length > 1}
      <label class="block text-sm print:hidden"><span class="text-gray-600">Ano</span>
        <select class="ml-2 rounded border border-gray-300 px-2 py-1" bind:value={ano} onchange={carregar} data-testid="rede-aa-ano">
          {#each anosOpcoes as a (a)}<option value={a}>{a}</option>{/each}
        </select></label>
    {/if}

    {#if dados.agregado}
      <Secao id="rede-aa-retrato" titulo="O retrato da rede">
        <p class="text-sm text-gray-700 max-w-prose">
          Quantas escolas deram cada cor, entre as {dados.concluidas} que concluíram. Cada escola decide a sua cor com a
          comunidade; aqui não há nota, média nem ordem de escolas.
        </p>
        <div class="mt-2 space-y-1">
          {#each dados.agregado as d (d.dimensao)}
            <Secao id="rede-aa-dim-{d.dimensao}" titulo="{d.dimensao}. {nomeDimensao(dados.catalogo, d.dimensao)}" nivel={3}
              recolhivel bind:aberta={abertas[d.dimensao]}
              resumo={`A dimensão: ${d.cores.verde} verde, ${d.cores.amarelo} amarelo, ${d.cores.vermelho} vermelho.`}>
              <table class="w-full text-sm" data-testid="rede-aa-dimensao">
                <thead><tr class="text-left text-gray-600"><th class="py-1 pr-3 font-medium">Indicador</th><th class="py-1 font-medium">Escolas por cor</th></tr></thead>
                <tbody>
                  {#each d.indicadores as i (i.indicador)}
                    <tr class="border-t border-regua/60" data-testid="rede-aa-indicador">
                      <th scope="row" class="py-1 pr-3 text-left font-normal text-gray-800">{d.dimensao}.{i.indicador} {nomeIndicador(dados.catalogo, d.dimensao, i.indicador)}</th>
                      <td class="py-1">{@render contagem(i.cores)}</td>
                    </tr>
                  {/each}
                </tbody>
              </table>
            </Secao>
          {/each}
        </div>
      </Secao>
    {/if}

    <Secao id="rede-aa-encaminhados" titulo="O que as escolas encaminharam à secretaria">
      {#if dados.encaminhados.length}
        <p class="text-sm text-gray-700 max-w-prose">
          Problemas que a comunidade da escola viu e que não dependem só dela. A escola decidiu mandar, por isso aparecem com o nome.
        </p>
        <ul class="mt-2" data-testid="rede-aa-encaminhados">
          {#each dados.encaminhados as e, k (k)}
            <li class="border-t border-regua py-2 text-sm" data-testid="rede-aa-encaminhado">
              <p class="font-medium text-gray-900">{e.problema}</p>
              <p class="text-gray-700">
                {e.escola} · {nomeDimensao(dados.catalogo, e.dimensao)}: {nomeIndicador(dados.catalogo, e.dimensao, e.indicador)}
                {#if e.cor}(<CorMarca cor={e.cor} />){/if}
              </p>
            </li>
          {/each}
        </ul>
      {:else}
        <p class="text-sm text-gray-700" data-testid="rede-aa-sem-encaminhados">Nenhuma escola encaminhou um problema neste ano.</p>
      {/if}
    </Secao>

    <p class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose" data-testid="rede-aa-nota">
      Pelos Indicadores da Qualidade na Educação (Ação Educativa, Unicef, Pnud, Inep e MEC, 2013). Só entram as escolas com a
      conta confirmada pela rede e a autoavaliação concluída. O retrato aparece com {dados.piso} escolas ou mais.
    </p>
  </div>
{/if}
