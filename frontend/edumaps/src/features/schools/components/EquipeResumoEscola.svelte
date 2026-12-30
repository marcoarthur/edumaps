<!-- src/features/schools/components/EquipeResumoEscola.svelte -->
<script>
  // #1122 (rodada EQ, EQ-02 da P4/P1/P6): "que parte da equipe desta escola é
  // temporária, por função, e quantos estão também em outra escola?". Em
  // público, só contagens; os nomes ficam nas contas da escola e da rede.
  // Carrega à parte: sem folha ou com erro, não aparece.
  import { onMount } from "svelte";
  import { getEquipePublica } from "../api/schoolApi.js";
  import { resumoEquipePublica, nDe } from "@/features/rede/utils/equipe.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();
  let d = $state(null);
  onMount(async () => {
    try { d = await getEquipePublica(inep); } catch { d = null; }
  });
  const r = $derived(d?.tem_folha ? resumoEquipePublica(d) : null);
</script>

{#if r}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-4 space-y-2" aria-label="A equipe da escola na folha" data-testid="equipe-publica">
    <h2 class="text-base font-semibold text-tinta">A equipe da escola</h2>
    <p class="text-sm text-gray-800" data-testid="equipe-publica-frase">{r.frase}</p>
    <ul class="text-sm text-gray-700 list-disc pl-5">
      {#each r.linhas as l, i (i)}<li>{l}</li>{/each}
    </ul>
    <p class="text-xs text-gray-600" data-testid="equipe-publica-vinculos">
      Vínculos: {nDe(d.escola, "efetivo")} efetivos, {nDe(d.escola, "temporario")} temporários e {nDe(d.escola, "outro")} com outro vínculo.
      Método {d.metodo}: {d.como}
    </p>
  </section>
{/if}
