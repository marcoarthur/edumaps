<script>
  // src/features/contexto-ideb/components/CartaoContextoIdeb.svelte
  // #692 (épico #689): o resumo no perfil da rede. A frase de leitura dos
  // anos iniciais e o link para a página. Some sem erro quando a rede não tem
  // escolas com IDEB (404) ou a chamada falha.
  import { onMount } from "svelte";
  import { getContextoIdeb } from "../api/contextoIdebApi.js";
  import { endereco } from "../utils/contexto.js";

  /** @type {{ codigoIbge: string }} */
  let { codigoIbge } = $props();
  let dados = $state(null);

  onMount(async () => {
    try { dados = await getContextoIdeb(codigoIbge, "anos_iniciais"); } catch { dados = null; }
  });
</script>

{#if dados}
  <a href={endereco({ codigoIbge })} data-testid="cartao-contexto-ideb"
    class="block rounded-card bg-white border border-gray-200 shadow-card p-4 hover:border-blue-400">
    <span class="text-sm font-semibold text-blue-700">O que pesa no IDEB desta rede →</span>
    <span class="block text-xs text-gray-600 mt-1">{dados.leitura}</span>
  </a>
{/if}
