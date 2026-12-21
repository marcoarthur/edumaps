<script>
  // src/features/rede/pages/RedeAutoavaliacaoPage.svelte
  //
  // #1033: a autoavaliação das escolas da rede, na sua própria página (molde do #1011).
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeAutoavaliacao from "../components/RedeAutoavaliacao.svelte";
</script>

<RedeSubpagina titulo="A autoavaliação das escolas" intro="O retrato da rede pelo Indique, sem nota nem ordem de escolas, e o que as escolas encaminharam à secretaria." testid="rede-pagina-autoavaliacao">
  <RedeAutoavaliacao />
</RedeSubpagina>
