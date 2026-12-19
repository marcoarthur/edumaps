<script>
  // src/features/rede/pages/RedeEscolasPage.svelte
  //
  // #1011: saiu do painel da rede para a sua própria página; o painel aponta
  // o que pede ação na frase-resposta.
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeContasEscolas from "../components/RedeContasEscolas.svelte";
</script>

<RedeSubpagina titulo="As contas das escolas" intro="Quais escolas já entraram e quem é a conta de cada uma. Qualquer pessoa cria a conta de uma escola pelo código INEP: confirme as que são da escola." testid="rede-pagina-escolas">
  <RedeContasEscolas />
</RedeSubpagina>
