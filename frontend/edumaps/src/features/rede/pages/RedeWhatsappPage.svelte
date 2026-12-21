<script>
  // src/features/rede/pages/RedeWhatsappPage.svelte
  //
  // #1032 (fase 2): o WhatsApp da rede, na sua própria página (molde do #1011).
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeWhatsapp from "../components/RedeWhatsapp.svelte";
</script>

<RedeSubpagina titulo="O WhatsApp da rede" intro="A conta da Meta da rede, que as escolas usam para avisar as listas, e o gasto estimado." testid="rede-pagina-whatsapp">
  <RedeWhatsapp />
</RedeSubpagina>
