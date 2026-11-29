<script>
  // Stub do MercadoPontoMap nos testes (o Leaflet não roda no jsdom): um botão
  // que "clica" num ponto e outro que devolve a legenda de 5 classes.
  let { onPick, onLegenda, onVista, camada, destaque } = $props();
</script>
<button type="button" data-testid="clique-mapa" onclick={() => onPick(-22.925, -45.46)}>clicar no mapa</button>
<button type="button" data-testid="legenda-mapa" onclick={() => onLegenda?.({ limites: [10, 20, 40, 80], camada, escolas: 23 })}>legenda</button>
<button type="button" data-testid="vista-mapa" onclick={() => onVista?.([-22.9, -45.4], 13)}>vista</button>
<span data-testid="destaque-n">{destaque ? destaque.size : 0}</span>
