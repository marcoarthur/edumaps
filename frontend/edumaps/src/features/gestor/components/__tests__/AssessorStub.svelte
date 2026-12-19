<script>
  // Stub do AssessorCard nos testes do painel (#1010): conta 1 aponte.
  let { onestado } = $props();
  $effect(() => onestado?.({ apontes: 1, naoConfirmada: null }));
</script>

<section id="atencao"><h2>O que merece atenção</h2></section>
