<script>
  // src/features/rede/pages/RedeFormacoesPage.svelte
  //
  // #1011: saiu do painel da rede para a sua própria página; o painel aponta
  // o que pede ação na frase-resposta.
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeFormacoes from "../components/RedeFormacoes.svelte";
</script>

<RedeSubpagina titulo="As formações em gestão" intro="As formações que a rede oferece às diretoras e as nacionais ou da UF que a rede indica." testid="rede-pagina-formacoes">
  <RedeFormacoes />
</RedeSubpagina>
