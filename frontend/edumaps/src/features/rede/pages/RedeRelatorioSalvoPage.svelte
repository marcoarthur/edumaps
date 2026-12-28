<!-- src/features/rede/pages/RedeRelatorioSalvoPage.svelte -->
<script>
  // #1092: um relatório salvo pela conta da rede (a rota passa o :id).
  import RelatorioSalvoPage from "@/features/gestor/pages/RelatorioSalvoPage.svelte";

  /** @type {{id?: string|number}} */
  let { id = undefined } = $props();
</script>

<RelatorioSalvoPage {id} conta="rede" />
