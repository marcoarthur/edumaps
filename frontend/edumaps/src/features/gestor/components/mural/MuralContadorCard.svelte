<script>
  // src/features/gestor/components/mural/MuralContadorCard.svelte
  //
  // #955 (épico #962): o contador do Mural Público no painel do gestor:
  // quantos itens a escola publicou e quantos poderia publicar. Só para o
  // gestor da própria escola (401/403 ou erro: o cartão não aparece).
  import { onMount } from "svelte";
  import { getMuralPainel } from "../../api/gestorMuralApi.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let c = $state(null);

  onMount(async () => {
    try {
      c = (await getMuralPainel(inep)).contador;
    } catch {
      c = null;
    }
  });
</script>

{#if c}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 flex flex-wrap items-center justify-between gap-2" data-testid="mural-contador">
    <div>
      <h2 class="text-sm font-semibold text-gray-900">Mural Público da escola</h2>
      <p class="text-sm text-gray-700">
        <strong>{c.publicados}</strong> publicado(s) de <strong>{c.publicaveis}</strong> que a escola poderia publicar.
      </p>
      <p class="text-xs text-gray-500">Publicar é voluntário. Publique ações e metas pela tela de cada plano.</p>
    </div>
    <a href="/gestor/planos" class="px-3 py-1.5 rounded-md bg-emerald-600 text-white text-xs font-semibold hover:bg-emerald-700">Ver os planos</a>
  </section>
{/if}
