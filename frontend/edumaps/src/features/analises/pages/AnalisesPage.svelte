<!-- src/features/analises/pages/AnalisesPage.svelte -->
<script>
  // #829: a porta de entrada das análises. Um bloco por tema e um card por
  // análise, com a pergunta que ela responde e para quem. O catálogo fica em
  // utils/catalogo.js: a análise nova entra lá.
  import { TEMAS } from "../utils/catalogo.js";
  import IlustracaoAnalise from "../components/IlustracaoAnalise.svelte";
</script>

<div class="space-y-8">
  <header>
    <h1 class="text-2xl font-bold text-gray-900">Análises</h1>
    <p class="text-sm text-gray-600 mt-1 max-w-3xl">
      As análises do EduMaps por tema. Cada card diz a pergunta que a análise responde; dentro dela, você escolhe a UF, o município
      ou a escola. Todas são abertas, sem login.
    </p>
  </header>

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
