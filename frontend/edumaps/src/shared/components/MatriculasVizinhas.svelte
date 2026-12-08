<!-- src/shared/components/MatriculasVizinhas.svelte -->
<script>
  // #798 (DU-02 da P1/P2): as escolas públicas vizinhas da escola na mesma
  // etapa, para a pergunta "as vizinhas ganharam os alunos que a escola
  // perdeu?". Raio de 500 m, 1 km (padrão) ou 2 km; etapa de partida: a que a
  // escola mais perdeu. Com o aviso de que o Censo não segue o aluno.
  import { etapaPadrao, resumoVizinhas, textoVizinha, textoDistancia, vizinhasNaEtapa, REDE_VIZINHA } from "@/shared/utils/matriculasVizinhas.js";

  /** @type {{ carregar: (raio: number) => Promise<object> }} */
  let { carregar } = $props();
  let raio = $state(1000);
  let r = $state(null);
  let erro = $state(false);
  let etapa = $state(null);
  const fmt = (v) => (v == null ? "—" : Math.round(Number(v)).toLocaleString("pt-BR"));

  $effect(() => {
    const rr = raio;
    let vivo = true;
    erro = false;
    carregar(rr).then((x) => {
      if (!vivo) return;
      r = x;
      if (!etapa || !(x.etapas || []).some((e) => e.etapa === etapa)) etapa = etapaPadrao(x);
    }).catch(() => { if (vivo) erro = true; });
    return () => { vivo = false; };
  });

  const lista = $derived(r && etapa ? vizinhasNaEtapa(r, etapa) : []);
</script>

<div class="space-y-2 border-t border-gray-100 pt-3" data-testid="matriculas-vizinhas">
  <h3 class="text-sm font-semibold text-gray-900">As escolas públicas vizinhas</h3>
  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar as escolas vizinhas.</p>
  {:else if !r}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else if !r.disponivel}
    <p class="text-sm text-gray-600" data-testid="vizinhas-indisponivel">
      {r.motivo === "sem_localizacao" ? "A escola não tem a localização no Censo Escolar." : "Sem a série das matrículas do Censo Escolar."}
    </p>
  {:else}
    <div class="flex flex-wrap gap-3 text-xs text-gray-700">
      <label class="flex items-center gap-2">
        Raio
        <select class="border border-gray-300 rounded px-2 py-1 text-sm" bind:value={raio} data-testid="vizinhas-raio">
          {#each r.raios || [500, 1000, 2000] as m (m)}<option value={m}>{textoDistancia(m)}</option>{/each}
        </select>
      </label>
      {#if r.etapas.length}
        <label class="flex items-center gap-2">
          Etapa
          <select class="border border-gray-300 rounded px-2 py-1 text-sm" bind:value={etapa} data-testid="vizinhas-etapa">
            {#each r.etapas as e (e.etapa)}<option value={e.etapa}>{e.rotulo}</option>{/each}
          </select>
        </label>
      {/if}
    </div>
    {#if !r.etapas.length}
      <p class="text-sm text-gray-600">Nenhuma escola pública a até {textoDistancia(r.raio_m)} com matrículas na série.</p>
    {:else}
      <p class="text-sm text-gray-800" data-testid="vizinhas-resumo">{resumoVizinhas(r, etapa)}</p>
      {#if lista.length}
        <div class="overflow-x-auto">
          <table class="w-full text-sm" aria-label="Escolas públicas vizinhas na etapa">
            <thead><tr class="text-left text-xs text-gray-500 border-b">
              <th class="py-1 pr-2">Escola</th>
              <th class="py-1 pr-2">Rede</th>
              <th class="py-1 pr-2 text-right">Distância</th>
              <th class="py-1 pr-2 text-right">{r.edicoes[0]}</th>
              <th class="py-1 pr-2 text-right">{r.edicoes[r.edicoes.length - 1]}</th>
              <th class="py-1 text-right">Variação</th>
            </tr></thead>
            <tbody>
              {#each lista as x (x.cod_inep)}
                {@const e = x.etapas[etapa]}
                <tr class="border-b border-gray-100" data-testid="vizinha-{x.cod_inep}">
                  <th scope="row" class="py-1 pr-2 text-left font-normal">
                    <a class="text-blue-700 underline" href={`/escola/panel?inep=${x.cod_inep}`}>{x.nome}</a>
                  </th>
                  <td class="py-1 pr-2 text-gray-600">{REDE_VIZINHA[x.rede] || x.rede}</td>
                  <td class="py-1 pr-2 text-right tabular-nums">{textoDistancia(x.distancia_m)}</td>
                  <td class="py-1 pr-2 text-right tabular-nums">{fmt(e.de)}</td>
                  <td class="py-1 pr-2 text-right tabular-nums">{fmt(e.ate)}</td>
                  <td class="py-1 text-right">{textoVizinha(e)}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
    {/if}
    <p class="text-xs text-gray-600" role="note" data-testid="vizinhas-aviso">
      ⚠️ {r.aviso} A escola que fechou conta como perda de todos os alunos da etapa; a que abriu, como ganho (nunca +100%). Só as escolas
      municipais, estaduais e federais; as privadas estão no mercado em volta da escola.
    </p>
  {/if}
</div>
