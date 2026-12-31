<!-- src/features/analises/pages/AnalisesPage.svelte -->
<script>
  // #829: a porta de entrada das análises. Um bloco por tema e um card por
  // análise, com a pergunta que ela responde e para quem. O catálogo fica em
  // utils/catalogo.js: a análise nova entra lá.
  // #1126 (rodada BA, BA-01): a busca pela pergunta, no catálogo das
  // perguntas de cada seção (utils/catalogo.js, PERGUNTAS).
  import { TEMAS, buscarPerguntas } from "../utils/catalogo.js";
  import IlustracaoAnalise from "../components/IlustracaoAnalise.svelte";

  let termo = $state("");
  const achadas = $derived(buscarPerguntas(termo));
  const buscando = $derived(termo.trim().length >= 2);
</script>

<div class="space-y-8">
  <header>
    <h1 class="text-2xl font-bold text-gray-900">Análises</h1>
    <p class="text-sm text-gray-600 mt-1 max-w-3xl">
      As análises do EduMaps por tema. Cada card diz a pergunta que a análise responde; dentro dela, você escolhe a UF, o município
      ou a escola. Todas são abertas, sem login.
    </p>
  </header>

  <section class="space-y-2" aria-label="Busca pela pergunta" data-testid="analises-busca">
    <label class="block text-sm font-medium text-gray-800" for="analises-termo">Que pergunta você quer responder?</label>
    <input id="analises-termo" type="search" bind:value={termo} maxlength="80" autocomplete="off" data-testid="analises-termo"
      placeholder="Ex.: temporários, Fundeb, PDDE, piso, reprovação"
      class="h-10 w-full max-w-xl px-3 rounded-md border border-gray-300 text-sm" />
    {#if buscando}
      <p class="text-sm text-gray-600" role="status" data-testid="analises-contagem">
        {achadas.length === 0 ? "Nenhuma pergunta do catálogo com essas palavras. Tente outra palavra, ou veja os temas abaixo."
          : `${achadas.length} ${achadas.length === 1 ? "pergunta" : "perguntas"} com essas palavras:`}
      </p>
      {#if achadas.length}
        <ul class="divide-y divide-gray-100 max-w-3xl" data-testid="analises-resultados">
          {#each achadas as p (p.rota)}
            <li class="py-2">
              <a href={p.rota} class="group block" data-testid="analises-resultado" data-rota={p.rota}>
                <span class="text-sm text-gray-900 group-hover:underline">{p.texto}</span>
                <span class="block text-xs text-gray-500">{p.titulo}{p.secao ? ", na seção da página" : ""}</span>
              </a>
            </li>
          {/each}
        </ul>
      {/if}
    {/if}
  </section>

  {#each TEMAS as tema (tema.id)}
    <section class="space-y-3" data-testid="tema" data-tema={tema.id} aria-labelledby={`tema-${tema.id}`}>
      <div>
        <h2 id={`tema-${tema.id}`} class="text-lg font-semibold text-gray-900">{tema.titulo}</h2>
        <p class="text-sm text-gray-600">{tema.frase}</p>
      </div>
      <ul class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {#each tema.analises as a (a.id)}
          <li>
            <a href={a.rota} class="group flex flex-col h-full bg-white border border-gray-200 rounded-card shadow-card overflow-hidden hover:border-blue-400 hover:shadow-md transition"
              data-testid="card-analise" data-analise={a.id}>
              <div class="flex items-center justify-center py-3 {tema.fundo ?? 'bg-gray-50'} border-b border-gray-100">
                <IlustracaoAnalise id={a.id} />
              </div>
              <div class="flex flex-col flex-1 p-4">
                <p class="font-semibold text-gray-900">{a.titulo}</p>
                <p class="text-sm text-gray-700 mt-1">{a.pergunta}</p>
                <p class="text-xs text-gray-500 mt-auto pt-2">Para: {a.publico}</p>
                <p class="text-sm text-blue-700 mt-2 group-hover:underline">Abrir →</p>
              </div>
            </a>
          </li>
        {/each}
      </ul>
    </section>
  {/each}
</div>
