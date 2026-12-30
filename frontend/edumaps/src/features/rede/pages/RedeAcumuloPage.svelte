<script>
  // src/features/rede/pages/RedeAcumuloPage.svelte
  //
  // #1117 (BP-02): o indício de acúmulo na folha da rede, na sua própria página.
  import RedeSubpagina from "../components/RedeSubpagina.svelte";
  import RedeAcumulo from "../components/RedeAcumulo.svelte";
</script>

<RedeSubpagina titulo="O indício de acúmulo na folha" intro="Quem da folha da rede tem a carga somada acima de 60 h ou está na folha de outro município, para conferir antes do próximo envio ao SIOPE." testid="rede-pagina-acumulo">
  <RedeAcumulo />
</RedeSubpagina>
