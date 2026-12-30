<!-- src/features/schools/components/panel/EquipeLinhaPainel.svelte -->
<script>
  // #1137 (rodada PE, PE-01): a equipe da escola numa linha do painel público,
  // com o link para a folha do mês (D-PE-1: uma linha, não uma seção). Só
  // contagens (D-PE-2). Carrega à parte: com erro da API, não aparece.
  import { onMount } from "svelte";
  import { getEquipePublica } from "../../api/schoolApi.js";
  import { linhaEquipePainel } from "@/features/rede/utils/equipe.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();
  let linha = $state(null);
  onMount(async () => {
    try { linha = linhaEquipePainel(await getEquipePublica(inep), inep); } catch { linha = null; }
  });
</script>

{#if linha}
  <p class="text-sm text-gray-800" data-testid="painel-equipe" data-tour="escola-equipe">
    <span class="font-medium">A equipe:</span> {linha.texto}
    {#if linha.href}<a class="text-acao underline underline-offset-2 hover:no-underline" href={linha.href} data-testid="painel-equipe-link">Ver a folha da escola</a>{/if}
  </p>
{/if}
