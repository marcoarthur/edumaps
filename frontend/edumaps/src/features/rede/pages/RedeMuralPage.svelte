<script>
  // src/features/rede/pages/RedeMuralPage.svelte
  //
  // #1011: saiu do painel da rede para a sua própria página; o painel aponta
  // o que pede ação na frase-resposta.
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeMural from "../components/RedeMural.svelte";
</script>

<RedeSubpagina titulo="O Mural das escolas" intro="O que as escolas da rede publicam, a fila das fotos fora do ar ou com pedido de retirada, e a suspensão do Mural." testid="rede-pagina-mural">
  <RedeMural />
</RedeSubpagina>
