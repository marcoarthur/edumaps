<!-- src/features/gestor/components/AponteNormas.svelte -->
<script>
  // #858 (épico #854, peça 3): o que a norma permite para o aponte de
  // dinheiro do PDDE. Os trechos de base das normas das destinações que a
  // escola recebeu (a própria da destinação; sem ela, a regra geral), com o
  // link oficial. Não é parecer e nunca diz "compre X".
  let { normas } = $props();

  const vazio = $derived(!normas.normas?.length && !normas.necessidades?.length);
</script>

<details class="text-xs text-gray-700" data-testid="aponte-normas">
  <summary class="cursor-pointer text-gray-800 font-medium">O que a norma permite</summary>
  <div class="mt-2 space-y-2">
    {#each normas.necessidades ?? [] as n (n.id)}
      <p class={n.estado === "ha_vedacao" ? "text-red-800" : "text-gray-800"}>
        {#if n.estado === "ha_vedacao"}
          A consulta às normas apontou <strong>vedação</strong> para “{n.descricao}”{n.citados?.length ? ` (${n.citados.map((c) => `${c.norma}, ${c.dispositivo}`).join("; ")})` : ""}:
          não use o PDDE para ela.
        {:else}
          A consulta às normas achou base para “{n.descricao}”{#if n.citados?.length}: {n.citados.map((c) => `${c.norma}, ${c.dispositivo}`).join("; ")}{/if}.
        {/if}
      </p>
    {/each}
    {#if vazio}
      <p>Nenhum trecho de norma para sugerir: confira com a secretaria.</p>
    {:else}
      {#each normas.normas ?? [] as n (n.id)}
        <div class="border-l-2 border-gray-300 pl-2 space-y-1">
          <p class="text-gray-900">
            A <a class="underline" href={n.url_oficial} target="_blank" rel="noopener">{n.nome}</a> permite{n.propria ? "" : " (regra geral do PDDE)"},
            para {n.destinacoes.join("; ")}:
          </p>
          {#each n.trechos as t (t.dispositivo)}
            <p><span class="font-medium">{t.dispositivo}:</span>{" "}{t.texto}</p>
          {/each}
        </div>
      {/each}
      {#if normas.so_geral?.length}
        <p class="text-gray-600">Sem norma própria no acervo para {normas.so_geral.join("; ")}: só a regra geral do PDDE foi lida.</p>
      {/if}
    {/if}
    <p class="text-gray-500">Não é parecer: confira no texto da norma. <a class="underline" href="/fontes#fonte-metodo_assessor">Como é feito</a></p>
  </div>
</details>
