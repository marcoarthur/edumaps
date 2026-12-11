<!-- src/features/gestor/components/AponteElegibilidade.svelte -->
<script>
  // #866 (épico #854): a que programa do PDDE a escola pode aderir. Por
  // programa, o semáforo e os critérios curados das normas, cada um com o
  // dispositivo e o que o confere. "Atende" só com tudo conferível (EL-01);
  // o "depende" diz quem resolve; a prioridade não é avaliada (EL-06).
  let { dados } = $props();

  const ESTADO = { atende: "atende", depende: "depende", nao_atende: "não atende" };
  const CRITERIO = { ok: "cumpre", falha: "não cumpre", depende: "depende" };
  const COR = { ok: "text-green-800", falha: "text-red-800", depende: "text-amber-800" };
  const nome = (n) => n.replace(/^PDDE Equidade, /, "");
</script>

<details class="text-xs text-gray-700" data-testid="aponte-elegibilidade">
  <summary class="cursor-pointer text-gray-800 font-medium">Os critérios de cada programa</summary>
  <div class="mt-2 space-y-2">
    {#each dados.programas ?? [] as p (p.id)}
      <div class="border-l-2 border-gray-300 pl-2 space-y-1" data-testid="programa">
        <p class="text-gray-900"><strong>{nome(p.nome)}</strong>: {ESTADO[p.estado]}. Como aderir: {p.adesao}.</p>
        {#each p.grupos ?? [{ nome: null, criterios: p.criterios }] as g (g.nome ?? "unico")}
          {#if g.nome}<p class="text-gray-600">{g.nome}: {ESTADO[g.estado]}</p>{/if}
          <ul class="list-disc pl-4">
            {#each g.criterios ?? [] as c (c.dispositivo)}
              <li class={COR[c.estado]}>
                {c.texto} ({c.dispositivo}): {CRITERIO[c.estado]}{c.motivo ? ` (${c.motivo})` : ""}
              </li>
            {/each}
          </ul>
        {/each}
      </div>
    {/each}
    {#if dados.nao_atende?.length}
      <p class="text-gray-600">Não atende (um critério conferível não é cumprido): {dados.nao_atende.map((p) => nome(p.nome)).join("; ")}.</p>
    {/if}
    <p class="text-gray-500">
      Pelos critérios que o dado confere (Censo {dados.censo_ano}; critérios {dados.versao}). Não é promessa nem direito, e a prioridade de quem recebe primeiro não é avaliada.
      <a class="underline" href="/fontes#fonte-metodo_assessor">Como é feito</a>
    </p>
  </div>
</details>
