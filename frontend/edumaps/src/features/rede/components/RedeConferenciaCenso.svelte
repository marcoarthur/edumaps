<script>
  // src/features/rede/components/RedeConferenciaCenso.svelte
  //
  // #1030 (rodada OP, OP-04): "quais escolas da rede mudaram muito no
  // Censo?". As escolas com mudança forte de uma edição para a outra, com o
  // motivo. Só o que o INEP publicou: a rede não corrige nada aqui; quem
  // declara é a escola, no Educacenso.
  import { onMount } from "svelte";
  import { getRedeConferenciaCenso } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import { respostaRede } from "@/features/censo/utils/conferencia.js";

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);

  const resposta = $derived(dados ? respostaRede(dados) : null);

  onMount(async () => {
    try {
      dados = await getRedeConferenciaCenso();
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar a conferência do Censo.";
    } finally {
      carregando = false;
    }
  });
</script>

{#if carregando}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if dados}
  <Resposta frase={resposta.frase} itens={resposta.itens} />

  {#if dados.escolas.length}
    <Secao id="cc-rede-escolas" titulo="As escolas com mudança forte">
      <ul class="space-y-3" data-testid="cc-rede-lista">
        {#each dados.escolas as e (e.cod_inep)}
          <li data-testid="cc-rede-escola">
            <p class="font-medium text-tinta">{e.nome} <span class="text-sm font-normal text-gray-600">INEP {e.cod_inep}</span></p>
            <ul class="mt-1 ml-4 list-disc text-gray-700">
              {#each e.avisos as a, i (i)}<li>{a}</li>{/each}
            </ul>
          </li>
        {/each}
      </ul>
    </Secao>
  {/if}

  <p class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose" data-testid="cc-rede-nota">
    Mudança forte é a matrícula total que caiu {dados.regra.queda_pct}% ou mais (e ao menos {dados.regra.queda_minima}
    alunos), a etapa que deixou de ter matrícula e o item essencial de infraestrutura que a escola deixou de ter. A
    mudança pode ser real: a lista serve para a escola conferir antes do Educacenso. O EduMaps mostra o que o INEP
    publicou e não recebe correção; quem declara é a escola. Cada escola vê a sua folha em "A conferência do Censo".
  </p>
{/if}
