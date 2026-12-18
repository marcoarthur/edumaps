<script>
  // src/features/gestor/components/FormacoesLista.svelte
  //
  // #993 (rodada PD, PD-06): a lista da trilha de formação em gestão, a mesma
  // para a diretora, a rede e a administração. A ordem vem do servidor (a
  // rede, a UF, o nacional, e o nome): sem "recomendado" nem nota. Cada item
  // aponta o site oficial, com a carga declarada, a fonte e a data da
  // conferência; com mais de 6 meses, o aviso "confira se ainda há turmas".
  // `acoes` (opcional) é um snippet com os botões do item (editar, remover).

  /** @type {{ formacoes: any[], acoes?: import("svelte").Snippet<[any]> }} */
  let { formacoes, acoes } = $props();

  const data = (d) => d.split("-").reverse().join("/");
  const ESCOPO = { rede: "da sua rede", uf: "da UF", nacional: "nacional" };
  const escopo = (f) => (f.escopo === "uf" ? `da UF (${f.sg_uf})` : ESCOPO[f.escopo]);
</script>

<ul class="space-y-2" aria-label="Formações em gestão escolar">
  {#each formacoes as f (f.id)}
    <li class="rounded-card bg-white border border-gray-200 p-3 space-y-1" data-testid="formacao-item">
      <div class="flex flex-wrap items-baseline gap-x-2 gap-y-1">
        <a class="text-base font-semibold text-blue-800 underline" href={f.url} target="_blank" rel="noopener noreferrer">{f.nome}</a>
        <span class="text-xs px-2 py-0.5 rounded-full bg-gray-100 text-gray-700">{escopo(f)}</span>
        {#if f.indicada_pela_rede}
          <!-- #1003 (GM-06): o que a rede declarou, com a data; sem efeito de carreira. -->
          <span class="text-xs px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-800 border border-emerald-200" data-testid="formacao-indicada">
            a sua rede indica (desde {data(f.indicada_pela_rede)})</span>
        {/if}
      </div>
      <p class="text-sm text-gray-700">
        {f.ofertante} · {f.carga_horaria} h declaradas{f.oitenta_ou_mais ? " (80 h ou mais)" : ""} · {f.modalidade_rotulo} ·
        {f.gratuito ? "gratuita" : "paga"}
      </p>
      {#if f.observacao}<p class="text-sm text-gray-600">{f.observacao}</p>{/if}
      <p class="text-xs text-gray-500">Fonte: {f.fonte}. Conferida em {data(f.conferido_em)}.</p>
      {#if f.antiga}
        <p class="text-xs text-amber-800" data-testid="formacao-antiga">Conferida há mais de 6 meses: confira se ainda há turmas.</p>
      {/if}
      {#if acoes}<div class="pt-1">{@render acoes(f)}</div>{/if}
    </li>
  {/each}
</ul>
