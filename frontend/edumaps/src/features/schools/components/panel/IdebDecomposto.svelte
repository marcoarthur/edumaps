<script>
  // src/features/schools/components/panel/IdebDecomposto.svelte
  // #871 (épico #689): onde o IDEB perde. IDEB = N × P: a nota padronizada
  // do SAEB (aprendizado) pelo indicador de rendimento (fluxo: a reprovação e
  // o abandono). Por etapa, a frase do caso, os números e a comparação com a
  // mediana do município e com as escolas semelhantes. Sem SAEB, diz que falta.
  import SerieDecomposta from "@/features/contexto-ideb/components/SerieDecomposta.svelte";   // #881
  let { dados } = $props();

  const num = (v, casas = 2) => (v == null ? "—" : v.toLocaleString("pt-BR", { minimumFractionDigits: casas, maximumFractionDigits: casas }));
  const CASO = { aprendizado: "o aprendizado", fluxo: "o fluxo (reprovação ou abandono)", os_dois: "o aprendizado e o fluxo" };
</script>

<div class="flex flex-col gap-3 mt-2" data-testid="ideb-decomposto">
  <h3 class="text-sm font-bold text-gray-900">Onde o IDEB perde</h3>
  {#each dados.etapas as e (e.etapa)}
    <div class="border border-gray-200 rounded-md p-3 flex flex-col gap-2" data-testid="ideb-etapa">
      <p class="text-sm text-gray-800">{e.frase}</p>
      {#if e.n != null}
        <table class="text-xs w-full max-w-xl" aria-label={`IDEB decomposto, ${e.rotulo}, ${e.ano}`}>
          <thead class="text-gray-600">
            <tr><th class="text-left font-medium py-1" scope="col"></th>
              <th class="text-right font-medium" scope="col">Aprendizado (N)</th>
              <th class="text-right font-medium" scope="col">Rendimento (P)</th>
              <th class="text-right font-medium" scope="col">IDEB</th></tr>
          </thead>
          <tbody>
            <tr class="border-t border-gray-100 font-semibold"><th scope="row" class="text-left py-1">Esta escola</th>
              <td class="text-right">{num(e.n)}</td><td class="text-right">{num(e.p)}</td><td class="text-right">{num(e.ideb, 1)}</td></tr>
            {#if e.municipio}
              <tr class="border-t border-gray-100"><th scope="row" class="text-left py-1 font-normal">Mediana do município ({e.municipio.escolas} escolas)</th>
                <td class="text-right">{num(e.municipio.n)}</td><td class="text-right">{num(e.municipio.p)}</td><td class="text-right">—</td></tr>
            {/if}
            {#each e.semelhantes ?? [] as s (s.id_escola)}
              <tr class="border-t border-gray-100"><th scope="row" class="text-left py-1 font-normal">{s.nome} (semelhante)</th>
                <td class="text-right">{num(s.n)}</td><td class="text-right">{num(s.p)}</td><td class="text-right">{num(s.ideb, 1)}</td></tr>
            {/each}
          </tbody>
        </table>
        <p class="text-xs text-gray-600">O que pesa: <strong>{CASO[e.caso]}</strong>. Sem reprovação nem abandono, o IDEB seria {num(e.sem_fluxo, 1)}.</p>
      {/if}
      {#if e.serie?.length > 1}
        <SerieDecomposta edicoes={e.serie} frase={e.frase_serie} rotulo={`Série da nota e do rendimento, ${e.rotulo}`} />
      {/if}
      {#if e.sem_saeb}<p class="text-xs text-amber-800">{e.sem_saeb.frase}</p>{/if}
    </div>
  {/each}
  <p class="text-xs text-gray-500">
    Fonte: {dados.fonte}. IDEB = N × P: a nota padronizada do SAEB (0 a 10) vezes o indicador de rendimento (0 a 1), que cai com a
    reprovação e o abandono. Método {dados.versao}.
  </p>
</div>
