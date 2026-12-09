<!-- src/shared/components/MatriculasOutrasRedes.svelte -->
<script>
  // #789 (DT-02): as outras redes do município ao lado da rede, para a
  // pergunta "para onde foram os alunos?". Uma linha por rede e o total do
  // município, na etapa escolhida, com o aviso de que o Censo não segue o
  // aluno (a coincidência não prova migração).
  // #801 (DU-05): na creche e na pré-escola, as crianças da idade nascidas no
  // município (SINASC), para separar "menos crianças" de "troca de escola".
  // #807 (DV-01): e as edições seguintes que já nasceram (a pré até onde os
  // nascidos cobrem; a creche, "ainda nascendo").
  import { variacaoCurta, etapaDa, etapasDoMunicipio, resumoRedes, nascidosDa, textoNascidos, textoProximasRedes } from "@/shared/utils/matriculasRedes.js";
  import GeracaoSerie from "./GeracaoSerie.svelte";   // #807

  /** @type {{ dados: object }} */
  let { dados } = $props();
  const etapas = $derived(etapasDoMunicipio(dados));
  let etapa = $state("total");
  const fmt = (v) => (v == null ? "—" : Math.round(Number(v)).toLocaleString("pt-BR"));
</script>

<div class="space-y-2 border-t border-gray-100 pt-3" data-testid="outras-redes">
  <h3 class="text-sm font-semibold text-gray-900">As outras redes do município</h3>
  {#if !dados?.disponivel}
    <p class="text-sm text-gray-600" data-testid="outras-redes-indisponivel">
      {dados?.motivo === "serie_sem_rede"
        ? "A série das outras redes ainda não está carregada para todas as edições."
        : "Sem a série das outras redes do município."}
    </p>
  {:else}
    <label class="text-xs text-gray-700 flex items-center gap-2">
      Etapa
      <select class="border border-gray-300 rounded px-2 py-1 text-sm" bind:value={etapa} data-testid="outras-redes-etapa">
        {#each etapas as e (e.etapa)}<option value={e.etapa}>{e.rotulo}</option>{/each}
      </select>
    </label>
    <p class="text-sm text-gray-800" data-testid="outras-redes-resumo">{resumoRedes(dados, etapa)}</p>
    {#if nascidosDa(dados, etapa)}
      <!-- #801 (DU-05): menos crianças ou troca de escola? -->
      <p class="text-sm text-gray-800" data-testid="outras-redes-nascidos">{textoNascidos(dados, etapa)}</p>
      {#if textoProximasRedes(dados, etapa)}
        <p class="text-sm text-gray-800" data-testid="outras-redes-proximas">{textoProximasRedes(dados, etapa)}</p>
      {/if}
      <GeracaoSerie dados={nascidosDa(dados, etapa)} />
    {/if}
    <div class="overflow-x-auto">
      <table class="w-full text-sm" aria-label="Matrículas das redes do município por edição">
        <thead><tr class="text-left text-xs text-gray-500 border-b">
          <th class="py-1 pr-2">Rede</th>
          {#each dados.edicoes as a (a)}<th class="py-1 pr-2 text-right">{a}</th>{/each}
          <th class="py-1 text-right">Variação</th>
        </tr></thead>
        <tbody>
          {#each dados.redes as r (r.rede)}
            {@const e = etapaDa(r, etapa)}
            <tr class="border-b border-gray-100 {r.propria || r.rede === 'total' ? 'font-semibold' : ''}" data-testid="outra-rede-{r.rede}">
              <th scope="row" class="py-1 pr-2 text-left font-normal {r.propria || r.rede === 'total' ? 'font-semibold' : ''}">
                {r.rotulo}{r.propria ? " (a sua rede)" : ""}
              </th>
              {#if e}
                {#each e.anos as a (a.ano)}<td class="py-1 pr-2 text-right tabular-nums">{fmt(a.total)}</td>{/each}
                <td class="py-1 text-right">{variacaoCurta(e.variacao, e.variacao_motivo)}</td>
              {:else}
                <td class="py-1 text-gray-500" colspan={dados.edicoes.length + 1}>não oferece esta etapa</td>
              {/if}
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-600" role="note" data-testid="outras-redes-aviso">
      ⚠️ {dados.aviso} Cada escola conta na rede e no município em que estava em cada edição: a que fechou conta enquanto existiu, e a que mudou de rede conta onde estava.
    </p>
    {#if nascidosDa(dados, etapa)}
      <p class="text-xs text-gray-600" role="note" data-testid="outras-redes-nascidos-aviso">
        ⚠️ {dados.nascidos.aviso} A coorte de cada edição é a idade em 31 de março (a da matrícula): na pré-escola de {dados.edicoes[0]},
        os nascidos de abril de {dados.edicoes[0] - 6} a março de {dados.edicoes[0] - 4}. Fonte: {dados.nascidos.fonte}.
      </p>
    {/if}
  {/if}
</div>
