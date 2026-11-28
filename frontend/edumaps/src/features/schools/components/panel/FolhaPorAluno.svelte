<script>
  // src/features/schools/components/panel/FolhaPorAluno.svelte
  // #619 (QG-02 da P5): a folha por aluno nas escolas da rede, pelo nível
  // socioeconômico (INSE) da escola, com as só de educação infantil à
  // parte. Responde "o recurso chegou às escolas que mais precisam?".
  import { textoIntroPorAluno, textoComparaNiveis, linhaNivel, textoExtremos, textoForaPorAluno, textoIndisponivelPorAluno } from "../../utils/porAluno.js";

  /** @type {{ porAluno: object|null, ano?: number|null }} */
  let { porAluno = null, ano = null } = $props();

  const ROTULO = { outras: "Escolas com ensino fundamental ou outras etapas", infantil: "Escolas só de educação infantil (creche e pré-escola)" };
  const compara = $derived(textoComparaNiveis(porAluno));
</script>

{#if porAluno?.indisponivel}
  <p class="text-xs text-gray-500" data-testid="por-aluno-indisponivel">{textoIndisponivelPorAluno(porAluno, ano)}</p>
{:else if porAluno?.grupos?.length}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="folha-por-aluno">
    <h2 class="text-base font-bold text-gray-900 mb-1">A folha por aluno nas escolas da rede</h2>
    <p class="text-xs text-gray-500 mb-3">{textoIntroPorAluno(porAluno, ano)}</p>
    {#if compara}
      <p class="text-sm text-gray-800 mb-3" data-testid="por-aluno-compara">{compara}</p>
    {/if}
    {#each porAluno.grupos as g (g.etapa)}
      <div class="mb-3" data-testid="por-aluno-{g.etapa}">
        <p class="text-sm font-semibold text-gray-800">{ROTULO[g.etapa]}: {g.escolas} {g.escolas === 1 ? "escola" : "escolas"}</p>
        <ul class="text-sm text-gray-700 mt-1 space-y-0.5">
          {#each g.niveis as y (y.nivel)}<li>{linhaNivel(y)}</li>{/each}
        </ul>
        {#if textoExtremos(g)}<p class="text-xs text-gray-600 mt-1">{textoExtremos(g)}</p>{/if}
      </div>
    {/each}
    <p class="text-xs text-gray-500" data-testid="por-aluno-fora">{textoForaPorAluno(porAluno)}</p>
    <p class="text-xs text-gray-500 mt-1" data-testid="por-aluno-aviso">
      A etapa pesa: creche e tempo integral custam mais por aluno, e escolas pequenas variam mais. O nível
      socioeconômico é o INSE do INEP (escolas sem SAEB ficam sem nível). A folha é a que o município declara ao
      SIOPE; não é a avaliação legal da equidade (VAAR).
    </p>
  </section>
{/if}
