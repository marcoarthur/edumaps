<!-- src/features/rede/components/RedeDocumentoAutoavaliacao.svelte -->
<script>
  // #1043 (rodada OE, OE-02): a autoavaliação participativa das escolas (PNE,
  // estratégia 7.4) no documento para o conselho. Só os totais da rede no
  // ano: nunca o nome da escola, a cor ou o texto dos problemas. Carrega à
  // parte: um erro não derruba o documento.
  import { getRedeAutoavaliacaoConselho } from "../api/redeApi.js";

  // #1050 (CV-02): o ano de referência vem do documento; sem ele, o atual.
  let { ano = null } = $props();
  let r = $state(null);
  let falhou = $state(false);

  $effect(() => {
    const a = ano;
    falhou = false;
    getRedeAutoavaliacaoConselho(a).then((x) => { if (a === ano) r = x; }).catch(() => { if (a === ano) falhou = true; });
  });

  const n = (v, um, varios) => `${v} ${v === 1 ? um : varios}`;
  const linhas = (x) => [
    ["Escolas que concluíram a autoavaliação", `${x.concluidas} de ${n(x.escolas_confirmadas, "escola com conta confirmada", "escolas com conta confirmada")}`],
    ["Ainda registrando", n(x.em_registro, "escola", "escolas")],
    ["Problemas encaminhados à secretaria", `${n(x.problemas_encaminhados, "problema", "problemas")}, de ${n(x.escolas_que_encaminharam, "escola", "escolas")}`],
  ];
</script>

<section aria-labelledby="doc-autoavaliacao" class="space-y-2" data-testid="doc-autoavaliacao">
  <h2 id="doc-autoavaliacao" class="text-base font-semibold">A autoavaliação das escolas{r ? ` em ${r.ano}` : ""}</h2>
  {#if falhou}
    <p class="text-sm text-gray-600">Não foi possível ler a autoavaliação das escolas.</p>
  {:else if r}
    {#if r.escolas_confirmadas === 0}
      <p class="text-sm" data-testid="doc-autoavaliacao-vazio">
        Nenhuma das {n(r.escolas_rede, "escola", "escolas")} da rede tem conta confirmada no EduMaps: a autoavaliação não tem como ser registrada aqui.
      </p>
    {:else}
      <table class="w-full text-sm" aria-label="A autoavaliação participativa das escolas">
        <tbody>
          {#each linhas(r) as [rotulo, valor] (rotulo)}
            <tr>
              <th scope="row" class="text-left font-normal border-b border-gray-100 px-2 py-1">{rotulo}</th>
              <td class="border-b border-gray-100 px-2 py-1 font-semibold">{valor}</td>
            </tr>
          {/each}
        </tbody>
      </table>
      <p class="text-xs text-gray-600">
        A autoavaliação participativa (PNE, estratégia 7.4), pelos Indicadores da Qualidade na Educação: cada escola registra o que a
        comunidade decidiu. {r.escolas_rede - r.escolas_confirmadas > 0 ? `${n(r.escolas_rede - r.escolas_confirmadas, "escola da rede ainda não tem", "escolas da rede ainda não têm")} conta confirmada.` : ""}
      </p>
    {/if}
  {/if}
</section>
