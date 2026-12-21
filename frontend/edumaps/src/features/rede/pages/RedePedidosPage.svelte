<script>
  // src/features/rede/pages/RedePedidosPage.svelte
  //
  // #1031: os pedidos da rede às escolas, na sua própria página (molde do #1011).
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedePedidos from "../components/RedePedidos.svelte";
</script>

<RedeSubpagina titulo="Os pedidos às escolas" intro="O que a rede pediu às escolas, com o prazo e o motivo, e quem já respondeu." testid="rede-pagina-pedidos">
  <RedePedidos />
</RedeSubpagina>
