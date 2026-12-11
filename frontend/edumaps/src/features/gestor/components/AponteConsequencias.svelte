<!-- src/features/gestor/components/AponteConsequencias.svelte -->
<script>
  // #868 (épico #854): o que a norma prevê nos apontes de pendência e de
  // prazo da prestação de contas. Os trechos de consequência (marca curada
  // no manifesto das normas) das normas que valem no exercício, com o link
  // oficial. Não é parecer nem ameaça: o trecho, para conferir.
  let { consequencias } = $props();
</script>

<details class="text-xs text-gray-700" data-testid="aponte-consequencias">
  <summary class="cursor-pointer text-gray-800 font-medium">O que a norma prevê</summary>
  <div class="mt-2 space-y-2">
    <p class="text-gray-600">
      O que as normas do PDDE dizem que acontece quando a prestação de contas falta ou tem pendência, no exercício de {consequencias.exercicio}:
    </p>
    {#each consequencias.normas ?? [] as n (n.id)}
      <div class="border-l-2 border-gray-300 pl-2 space-y-1">
        <p class="text-gray-900">
          A <a class="underline" href={n.url_oficial} target="_blank" rel="noopener">{n.nome}</a>{n.propria ? ` (norma de ${n.destinacoes.join("; ")})` : " (regra geral do PDDE)"}:
        </p>
        {#each n.trechos as t (t.dispositivo)}
          <p><span class="font-medium">{t.dispositivo}:</span>{" "}{t.texto}</p>
        {/each}
      </div>
    {/each}
    <p class="text-gray-500">Não é parecer: confira no texto da norma e com a secretaria. <a class="underline" href="/fontes#fonte-metodo_assessor">Como é feito</a></p>
  </div>
</details>
