<script>
  // src/features/gestor/components/GestaoCensoCard.svelte
  //
  // #992 (rodada PD, PD-02 e PD-05): o que o Censo registrou sobre a gestão
  // da escola (a formação em gestão de 80 h ou mais, nenhum curso de 80 h, a
  // pós-graduação e a via de acesso), ao lado da mesma rede no município e na
  // UF. Descritivo: sem nota, sem cor de alerta, sem "você não tem". O dado é
  // da escola em maio e pode ser de quem dirigia a escola antes.
  //
  // Só para o gestor da própria escola (401/403: o cartão não aparece).
  import { onMount } from "svelte";
  import { getGestaoCenso } from "../api/gestorGestaoCensoApi.js";
  import { ApiError } from "@/shared/api/client.js";

  /** #1010: `embutido` (dentro de uma Secao do painel): sem o cartão e sem
   *  o título, que a seção já mostra.
   *  @type {{ inep: string|number, embutido?: boolean }} */
  let { inep, embutido = false } = $props();
  let lido = $state(false);

  let canView = $state(false);
  let dados = $state(null);
  let error = $state(null);

  const pct = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);
  const total = $derived(dados?.escola?.gestores ?? 0);
  const daEscola = (n) => (n == null ? "sem informação" : `${n} de ${total}`);
  const recorte = (r) => (r?.suprimido ? "menos de 5 gestores: o número não aparece" : r?.gestores ? `${r.gestores} gestores, ${r.escolas} escolas` : "sem registro");

  onMount(async () => {
    try {
      dados = await getGestaoCenso(inep);
      canView = true;
    } catch (err) {
      if (err instanceof ApiError && (err.status === 401 || err.status === 403)) canView = false;
      else {
        canView = true;
        error = "Não foi possível ler o que o Censo registrou sobre a gestão da escola.";
      }
    } finally {
      lido = true;
    }
  });
</script>

{#snippet tabela(titulo, linhas, testid)}
  <div class="overflow-x-auto">
    <table class="w-full text-sm table-fixed" data-testid={testid}>
      <caption class="text-left font-semibold text-gray-900 pb-1">{titulo}</caption>
      <thead>
        <tr class="text-xs text-gray-500 text-left">
          <th class="py-1 pr-3 font-medium w-[46%]">No Censo</th>
          <th class="py-1 pr-3 font-medium w-[14%]">A escola (gestores)</th>
          <th class="py-1 pr-3 font-medium w-[20%]">{dados.rede.nome}</th>
          <th class="py-1 font-medium w-[20%]">{dados.uf.nome}</th>
        </tr>
      </thead>
      <tbody>
        {#each linhas as l (l.chave)}
          <tr class="border-t border-gray-100" data-testid="gestao-censo-linha">
            <th scope="row" class="py-1.5 pr-3 font-normal text-gray-800 text-left">{l.rotulo}</th>
            <td class="py-1.5 pr-3 text-gray-900">{daEscola(l.escola)}</td>
            <td class="py-1.5 pr-3 text-gray-900">{pct(l.rede)}</td>
            <td class="py-1.5 text-gray-900">{pct(l.uf)}</td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
{/snippet}

{#if embutido && lido && !(canView && (error || dados))}
  <p class="text-sm text-gray-600" data-testid="gestao-censo-indisponivel">A gestão da escola no Censo aparece só para a conta da própria escola.</p>
{/if}
{#if canView && (error || dados)}
  <section class="{embutido ? '' : 'rounded-card bg-white border border-gray-200 shadow-card p-4'} space-y-3" data-testid="gestao-censo"
           aria-label="A gestão da escola no Censo">
    <div>
      {#if !embutido}
        <h2 class="text-lg font-bold text-gray-900">A gestão da escola no Censo{dados?.ano ? ` ${dados.ano}` : ""}</h2>
      {/if}
      <p class="max-w-prose text-sm text-gray-600 mt-1">
        O que o Censo Escolar registrou sobre os gestores da escola, ao lado da mesma rede. Só você vê a escola;
        a secretaria vê só o número da rede.
      </p>
    </div>
    {#if error}
      <p class="text-sm text-red-700">{error}</p>
    {:else if dados.sem_registro}
      <p class="text-sm text-gray-700" data-testid="gestao-censo-sem-registro">{dados.aviso}</p>
    {:else}
      <p class="rounded-md bg-gray-50 border border-gray-200 text-gray-700 text-sm p-3" data-testid="gestao-censo-aviso">{dados.aviso}</p>
      <p class="text-xs text-gray-500">
        A escola: {total} {total === 1 ? "gestor" : "gestores"} no Censo. A rede: {recorte(dados.rede)}. A UF: {recorte(dados.uf)}.
      </p>
      {@render tabela("A formação dos gestores", dados.itens, "gestao-censo-itens")}
      {#if dados.acesso?.length}
        {@render tabela("Como os gestores chegaram ao cargo", dados.acesso, "gestao-censo-acesso")}
        <p class="text-xs text-gray-500">As vias de acesso são as do Censo. Nenhuma é melhor que outra nesta leitura.</p>
      {/if}
      <p class="text-xs text-gray-500">
        O Censo pergunta à escola pela formação continuada de 80 horas ou mais, por tema; a gestão escolar é um dos temas.
      </p>
      <!-- #999 (GM-04): a trilha só é apontada quando há oferta para a escola. -->
      {#if dados.formacoes > 0}
        <a href="/gestor/formacao" class="inline-block text-sm text-blue-800 underline" data-testid="gestao-censo-trilha">
          Onde fazer a formação em gestão: {dados.formacoes} {dados.formacoes === 1 ? "oferta" : "ofertas"} →</a>
      {/if}
    {/if}
  </section>
{/if}
