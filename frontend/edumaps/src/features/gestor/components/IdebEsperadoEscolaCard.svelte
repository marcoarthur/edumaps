<script>
  // src/features/gestor/components/IdebEsperadoEscolaCard.svelte
  //
  // #891 (IE-03, D5 revista em 2026-12-14): a própria escola vê o seu IDEB
  // contra o esperado pelo contexto (o INSE dos alunos e a localização), com
  // a faixa nas edições anteriores (IE-02) e onde perde (IE-01). Nada das
  // outras escolas; a página não é pública.
  //
  // Só para o gestor da própria escola (401/403: o cartão não aparece).
  import { onMount } from "svelte";
  import { getIdebEsperadoEscola } from "../api/gestorIdebEsperadoApi.js";
  import { ApiError } from "@/shared/api/client.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  const COR = { acima: "bg-sky-100 text-sky-900", dentro: "bg-gray-100 text-gray-800", abaixo: "bg-amber-100 text-amber-900" };
  const num = (v, c = 1) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: c, maximumFractionDigits: c }));
  const sinal = (v) => (v == null ? "—" : `${v > 0 ? "+" : v < 0 ? "−" : ""}${num(Math.abs(v))}`);

  let canView = $state(false);
  let dados = $state(null);
  let error = $state(null);

  const etapas = $derived((dados?.etapas ?? []).filter((e) => e.escola || e.sem_modelo));

  onMount(async () => {
    try {
      dados = await getIdebEsperadoEscola(inep);
      canView = true;
    } catch (err) {
      if (err instanceof ApiError && (err.status === 401 || err.status === 403)) canView = false;
      else {
        canView = true;
        error = "Não foi possível ler o IDEB esperado da escola.";
      }
    }
  });
</script>

{#if canView && (error || etapas.length)}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" data-testid="ideb-esperado-escola"
           aria-label="O IDEB da escola e o esperado pelo contexto">
    <div>
      <h2 class="text-lg font-bold text-gray-900">O IDEB da escola e o esperado pelo contexto</h2>
      <p class="text-sm text-gray-600 mt-1">
        O IDEB que escolas com alunos de nível socioeconômico parecido e na mesma localização costumam ter na UF.
        Só a escola e a secretaria veem esta leitura.
      </p>
    </div>
    {#if error}
      <p class="text-sm text-red-700">{error}</p>
    {:else}
      <p class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-3" data-testid="aviso-esperado-escola">{dados.aviso}</p>
      {#each etapas as e (e.etapa)}
        <div class="space-y-1" data-testid="esperado-escola-etapa">
          <h3 class="text-base font-semibold text-gray-900 capitalize">{e.rotulo} · IDEB {e.ano}</h3>
          {#if e.sem_modelo}
            <p class="text-sm text-gray-700">{e.sem_modelo}</p>
          {:else if e.escola.faixa}
            <p class="text-sm text-gray-800">
              IDEB {num(e.escola.ideb)}, esperado {num(e.escola.esperado)} (diferença {sinal(e.escola.diferenca)}):
              <span class={`px-1.5 py-0.5 rounded text-xs ${COR[e.escola.faixa]}`}>{dados.faixas[e.escola.faixa]}</span>
            </p>
            {#if e.escola.persistencia}
              <p class="text-sm text-gray-800" data-testid="persistencia-escola">
                Nas edições: <strong>{e.escola.persistencia.rotulo}</strong>
                ({[...(e.escola.edicoes ?? [])].reverse().map((h) => `${h.ano}: ${h.faixa}`).join("; ")}; {e.ano}: {e.escola.faixa}).
              </p>
            {/if}
            {#if e.escola.caso}
              <p class="text-sm text-gray-800" data-testid="onde-perde-escola">Onde a escola perde o IDEB: {dados.casos[e.escola.caso]}.</p>
            {/if}
            {#if e.aviso_fraco}<p class="text-xs text-amber-900">{e.aviso_fraco}</p>{/if}
            {#if e.aviso_edicoes}<p class="text-xs text-gray-600">{e.aviso_edicoes}</p>{/if}
            <p class="text-xs text-gray-500">
              Modelo com {e.modelo.escolas} escolas de {e.modelo.uf}; R² {num(e.modelo.r2, 2)}, erro de {num(e.modelo.erro, 2)} ponto.
              Uma edição só diz pouco: leia a faixa pelas edições. Método {dados.versao}.
            </p>
          {:else}
            <p class="text-sm text-gray-700">IDEB {num(e.escola.ideb)}; {e.escola.motivo}: sem faixa.</p>
          {/if}
        </div>
      {/each}
    {/if}
  </section>
{/if}
