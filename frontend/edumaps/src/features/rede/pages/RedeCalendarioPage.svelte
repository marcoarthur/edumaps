<script>
  // src/features/rede/pages/RedeCalendarioPage.svelte
  //
  // #1029: o calendário da rede, na sua própria página (molde do #1011).
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeCalendario from "../components/RedeCalendario.svelte";
</script>

<RedeSubpagina titulo="O calendário da rede" intro="O que vence na rede: os prazos que a rede informou e as ações dos planos das escolas." testid="rede-pagina-calendario">
  <RedeCalendario />
</RedeSubpagina>
