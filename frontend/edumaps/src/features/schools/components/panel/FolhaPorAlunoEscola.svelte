<script>
  // src/features/schools/components/panel/FolhaPorAlunoEscola.svelte
  // #622 (P1-FA-01 da P1): "minha escola recebe menos por aluno que a rede,
  // e por quê?". A folha por aluno da escola contra as da mesma etapa (e do
  // mesmo INSE), a posição e os profissionais por 100 alunos.
  import { textoEscolaPorAluno, textoNivelEscola, textoProfissionaisEscola, textoIndisponivelEscola, textoIdebEscola } from "../../utils/porAluno.js";
  import FolhaIdeb from "./FolhaIdeb.svelte";   // #631

  /** @type {{ x: object|null, ano?: number|null, linkRede?: string|null, inep?: string|null }} */
  let { x = null, ano = null, linkRede = null, inep = null } = $props();
</script>

{#if x?.indisponivel}
  <p class="text-xs text-gray-500" data-testid="por-aluno-escola-indisponivel">{textoIndisponivelEscola(x, ano)}</p>
{:else if x}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="folha-por-aluno-escola">
    <h2 class="text-base font-bold text-gray-900 mb-2">A folha por aluno desta escola e a da rede</h2>
    <p class="text-sm text-gray-800" data-testid="por-aluno-escola">{textoEscolaPorAluno(x, ano)}</p>
    <p class="text-sm text-gray-700 mt-1" data-testid="por-aluno-escola-nivel">{textoNivelEscola(x)}</p>
    {#if textoProfissionaisEscola(x)}
      <p class="text-sm text-gray-700 mt-1" data-testid="por-aluno-escola-prof">{textoProfissionaisEscola(x)}</p>
    {/if}
    <!-- #631 (P1-FA-02): o resultado ao lado do dinheiro -->
    {#each x.ideb ?? [] as i (i.etapa)}
      <p class="text-sm text-gray-700 mt-1" data-testid="ideb-escola-{i.etapa}">{textoIdebEscola(i, x.nivel)}</p>
    {/each}
    {#if !(x.ideb ?? []).length && x.etapa === "outras"}
      <p class="text-xs text-gray-500 mt-1" data-testid="ideb-escola-sem">A escola não tem IDEB na edição mais recente (sem SAEB ou sem nota divulgada): o resultado não entra na comparação.</p>
    {/if}
    <p class="text-xs text-gray-500 mt-2">
      A mesma conta do painel da rede: os meses declarados por escola e completos, levados a 12 meses, divididos
      pelas matrículas do Censo; a folha da Secretaria sem escola fica de fora. Não é a avaliação legal da equidade.
      {#if linkRede}<a class="underline text-blue-700" href={linkRede}>Ver todas as escolas no painel da rede</a>.{/if}
    </p>
  </section>
  {#if (x.ideb ?? []).length}
    <FolhaIdeb ideb={x.ideb.map((i) => i.grupo)} {ano} destaque={inep} titulo="A folha por aluno e o IDEB: esta escola na rede" />
  {/if}
{/if}
