<script>
  // src/features/rede/pages/RedeEquipePage.svelte
  //
  // #1116 (BP-01): a equipe das escolas da rede pela folha, na sua própria página.
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeEquipe from "../components/RedeEquipe.svelte";
</script>

<RedeSubpagina titulo="A equipe das escolas" intro="Quem a folha do SIOPE põe em cada escola da rede, quem está em mais de uma e onde está cada pessoa." testid="rede-pagina-equipe">
  <RedeEquipe />
</RedeSubpagina>
