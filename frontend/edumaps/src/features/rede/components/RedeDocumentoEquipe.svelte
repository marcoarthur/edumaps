<!-- src/features/rede/components/RedeDocumentoEquipe.svelte -->
<script>
  // #1141 (rodada DC, DC-01 da P5/P2): a equipe na folha no documento para o
  // conselho. Só contagens (D-DC-1): a lista e a busca pelo nome ficam na
  // página "A equipe". O ano do conselho, se a folha o tiver; senão, o mais
  // recente, dito no texto. Carrega à parte: um erro não derruba o documento.
  import { getRedeEquipe } from "../api/redeApi.js";
  import { textosDocumentoEquipe } from "../utils/equipe.js";

  let { ano = null } = $props();
  let dados = $state(null);
  let falhou = $state(false);

  $effect(() => {
    const a = ano;
    falhou = false;
    getRedeEquipe({ ano: a }).then((x) => { if (a === ano) dados = x; }).catch(() => { if (a === ano) falhou = true; });
  });
</script>

{#if falhou}
  <section aria-labelledby="doc-equipe" class="space-y-2" data-testid="doc-equipe">
    <h2 id="doc-equipe" class="text-base font-semibold">A equipe na folha</h2>
    <p class="text-sm text-gray-600">Não foi possível ler a folha da rede.</p>
  </section>
{:else if dados && dados.redes.length}
  {#each dados.redes as rede (rede.co_municipio)}
    {@const t = textosDocumentoEquipe(rede, ano)}
    <section aria-labelledby="doc-equipe-{rede.co_municipio}" class="space-y-2" data-testid="doc-equipe">
      <h2 id="doc-equipe-{rede.co_municipio}" class="text-base font-semibold">{t.titulo}</h2>
      {#if t.aviso}<p class="text-sm text-gray-700" data-testid="doc-equipe-aviso">{t.aviso}</p>{/if}
      {#if t.linhas.length}
        <ul class="text-sm list-disc pl-5 space-y-1">
          {#each t.linhas as l, i (i)}<li>{l}</li>{/each}
        </ul>
        <p class="text-xs text-gray-600">Fonte: a folha que a rede declarou ao SIOPE, em contagens, sem nomes. Cedidos e comissionados contam como não efetivos.</p>
      {/if}
    </section>
  {/each}
{/if}
