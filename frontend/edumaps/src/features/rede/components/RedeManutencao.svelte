<!-- src/features/rede/components/RedeManutencao.svelte -->
<script>
  // #718 (épico #712): a manutenção das escolas da rede — as necessidades
  // abertas (essenciais e desejáveis), o custo informado pelas escolas, o
  // repasse do PDDE por aluno e o saldo estimado. Sem nota composta: a tabela
  // ordena por qualquer coluna e a rede decide o peso.
  import { onMount } from "svelte";
  import { getRedeManutencao } from "../api/redeApi.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";

  const anoAtual = new Date().getFullYear();
  let ano = $state(anoAtual);
  let dados = $state(null);
  let erro = $state(false);
  let ordem = $state({ col: null, desc: true });

  const COLS = [
    { col: "essenciais", rotulo: "Essenciais abertas" },
    { col: "desejaveis", rotulo: "Desejáveis abertas" },
    { col: "custo_informado", rotulo: "Custo informado" },
    { col: "sem_custo", rotulo: "Sem custo" },
    { col: "repasse_por_aluno", rotulo: "PDDE por aluno" },
    { col: "saldo_estimado", rotulo: "Saldo estimado" },
  ];

  const linhas = $derived.by(() => {
    const l = [...(dados?.escolas ?? [])];
    if (!ordem.col) return l;   // a ordem padrão do servidor
    const c = ordem.col;
    return l.sort((a, b) => {
      if (a[c] == null && b[c] == null) return 0;
      if (a[c] == null) return 1;
      if (b[c] == null) return -1;
      return ordem.desc ? b[c] - a[c] : a[c] - b[c];
    });
  });

  function ordenar(col) {
    ordem = ordem.col === col ? { col, desc: !ordem.desc } : { col, desc: true };
  }

  async function carregar() {
    erro = false;
    try {
      dados = await getRedeManutencao(ano);
    } catch {
      erro = true;
    }
  }
  onMount(carregar);
</script>

<section class="space-y-2" aria-labelledby="rede-manutencao">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="rede-manutencao" class="text-lg font-semibold text-gray-900">Manutenção das escolas</h2>
      <p class="text-sm text-gray-600">
        Necessidades do plano de manutenção de cada escola e o recurso do PDDE. A ordem padrão põe primeiro as escolas com mais
        necessidades essenciais e menos repasse por aluno; clique numa coluna para ordenar por ela.
      </p>
    </div>
    <label class="text-xs text-gray-600"><span class="block">Ano do repasse</span>
      <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={ano} onchange={carregar}>
        {#each [anoAtual, anoAtual - 1, anoAtual - 2, anoAtual - 3] as a (a)}<option value={a}>{a}</option>{/each}
      </select></label>
  </div>
  {#if erro}
    <p class="text-sm text-red-700">Não foi possível carregar a manutenção das escolas.</p>
  {:else if dados}
    <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
      <table class="w-full text-sm" aria-label="Manutenção das escolas da rede">
        <thead class="bg-gray-50 text-xs text-gray-600">
          <tr>
            <th class="px-3 py-2 text-left" scope="col">Escola</th>
            {#each COLS as c (c.col)}
              <th class="px-3 py-2 text-right" scope="col" aria-sort={ordem.col === c.col ? (ordem.desc ? "descending" : "ascending") : "none"}>
                <button type="button" class="underline-offset-2 hover:underline" onclick={() => ordenar(c.col)}>{c.rotulo}</button>
              </th>
            {/each}
          </tr>
        </thead>
        <tbody>
          {#each linhas as e (e.cod_inep)}
            <tr class="border-t border-gray-100">
              <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{e.nome}</th>
              <td class="px-3 py-2 text-right tabular-nums">{e.essenciais}</td>
              <td class="px-3 py-2 text-right tabular-nums">{e.desejaveis}</td>
              <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(e.custo_informado)}</td>
              <td class="px-3 py-2 text-right tabular-nums">{e.sem_custo}</td>
              <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(e.repasse_por_aluno)}</td>
              <td class="px-3 py-2 text-right tabular-nums">{#if e.acompanha_pdde === false}<span class="text-gray-500" title="A escola não registra a execução do PDDE no plano.">não acompanhado</span>{:else}{fmtMoeda(e.saldo_estimado)}{/if}</td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500">"—" é sem dado (sem custo informado ou sem UEx ligada), não zero. Lista do Censo: {dados.versao}.</p>
  {/if}
</section>
