<script>
  // src/features/gestor/components/InfluenciaPanel.svelte
  //
  // Área de influência da escola (metodologia `influencia-v1`, #255/#137):
  // exibe a geometria já materializada em clean.escola_influencia — um buffer
  // por raio documentado — com legenda que liga/desliga cada raio. Somente
  // leitura: a materialização é feita pelo job `refresh_influencia`.
  //
  // Acesso restrito ao gestor da própria escola (a geometria por escola não é
  // dado público — guarda LGPD da metodologia). Ausência ≠ zero (#154): sem
  // linha na camada, mostramos "ainda não calculada", nunca um buffer vazio.
  import { onMount } from "svelte";
  import { getInfluencia } from "../api/gestorApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import InfoHint from "@/shared/ui/components/InfoHint.svelte";
  import InfluenciaMap from "./InfluenciaMap.svelte";
  import {
    radiusColor,
    radiusLabel,
    radiusPurpose,
    entornoLabel,
    formatAreaKm2,
    formatComputedAt,
    leiturasEntorno,
    fraseEntorno,
    avisoSigilo,
  } from "../constants/influencia.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let loading = $state(true);
  let canView = $state(true);
  let missing = $state(false);
  let error = $state(null);
  let status = $state(null);
  // Raio -> oculto. Objeto (não Set) para casar com o toggle do mapa.
  let hidden = $state({});

  const features = $derived(status?.geojson?.features ?? []);
  const hasMap = $derived(
    !!status && (status.escola?.latitude != null || features.length > 0),
  );
  const computedLabel = $derived(formatComputedAt(status?.computado_em));

  // #1179 (D-AI-1): a leitura do entorno começa no raio de 1 km, o bairro
  let raioLeitura = $state(1000);
  const raiosComLeitura = $derived(features.map((f) => f.properties.raio_m));
  const raioAtivo = $derived(
    raiosComLeitura.includes(raioLeitura) ? raioLeitura : (raiosComLeitura[0] ?? null),
  );
  const entornoAtivo = $derived(
    features.find((f) => f.properties.raio_m === raioAtivo)?.properties.entorno ?? null,
  );
  const frase = $derived(fraseEntorno(raioAtivo, entornoAtivo));
  const aviso = $derived(avisoSigilo(entornoAtivo));
  const leituras = $derived(leiturasEntorno(entornoAtivo));

  function toggleRadius(raio) {
    hidden = { ...hidden, [raio]: !hidden[raio] };
  }

  async function load() {
    loading = true;
    error = null;
    missing = false;
    try {
      status = await getInfluencia(inep);
      canView = true;
    } catch (err) {
      status = null;
      if (err instanceof ApiError && (err.status === 401 || err.status === 403)) {
        canView = false;
      } else if (err instanceof ApiError && err.status === 404) {
        missing = true;
      } else {
        error =
          err instanceof ApiError
            ? err.message
            : "Erro ao carregar a área de influência.";
      }
    } finally {
      loading = false;
    }
  }

  onMount(() => {
    restaurarSessao();
    load();
  });
</script>

<section id="influencia" class="space-y-4 scroll-mt-4" data-tour="gestor-influencia">
  <div class="flex items-center gap-2">
    <h2 class="text-lg font-bold text-gray-900">Área de influência</h2>
    <!-- #1179 (AI-03): o "?" em palavras de quem usa -->
    <InfoHint
      title="O que é a área de influência"
      text="É o entorno da escola que o EduMaps usa para ler o território: três círculos em volta da escola, de 500 m, 1 km e 2 km. Não é a zona de matrícula."
      items={[
        'Os números do entorno vêm do Censo 2022 do IBGE, estimados para a parte de cada setor censitário que fica dentro do círculo. Onde não há dado, aparece "—" (nunca zero).',
        'Os mesmos números entram no índice de vulnerabilidade do território da escola (IVET).',
        'A área é calculada uma vez, no servidor; abrir a página não a recalcula.',
        'A área por escola só aparece para o gestor da própria escola.',
      ]}
    />
  </div>

  {#if loading}
    <p class="text-sm text-gray-500">Carregando a área de influência…</p>
  {:else if !canView}
    <p class="text-sm text-gray-600 bg-gray-50 border border-gray-200 rounded-md p-3">
      Entre como gestor desta escola para ver a área de influência.
    </p>
  {:else if missing}
    <p class="text-sm text-gray-600 bg-gray-50 border border-gray-200 rounded-md p-3">
      A área de influência desta escola ainda não foi calculada. Ela aparece
      aqui quando o EduMaps processar o território da sua escola; o resto do
      painel funciona sem ela.
    </p>
  {:else if error}
    <p class="text-sm text-red-700 bg-red-50 border border-red-200 rounded-md p-3">
      {error}
    </p>
  {:else}
    <!-- #1179 (AI-01, AI-02): quem mora em volta da escola, no raio escolhido -->
    <div class="rounded-md border border-gray-200 bg-white p-3 space-y-3" data-testid="influencia-entorno">
      <div class="flex flex-wrap items-center gap-2">
        <span class="text-sm font-semibold text-gray-900">Quem mora em volta da escola</span>
        <div class="flex gap-1" role="group" aria-label="Raio da leitura">
          {#each raiosComLeitura as r (r)}
            <button
              type="button"
              class={`h-7 px-2 rounded border text-xs ${r === raioAtivo ? "bg-gray-900 text-white border-gray-900" : "bg-white text-gray-700 border-gray-300 hover:bg-gray-50"}`}
              aria-pressed={r === raioAtivo}
              data-testid={`influencia-raio-${r}`}
              onclick={() => (raioLeitura = r)}
            >até {radiusLabel(r)}</button>
          {/each}
        </div>
      </div>
      {#if frase}
        <p class="text-sm text-gray-800" data-testid="influencia-frase">{frase}</p>
      {:else}
        <p class="text-sm text-gray-600" data-testid="influencia-frase">Não há leitura do Censo 2022 para este raio.</p>
      {/if}
      {#if aviso}
        <p class="text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded px-2 py-1" data-testid="influencia-sigilo">{aviso}</p>
      {/if}
      {#if entornoAtivo}
        <dl class="grid grid-cols-1 sm:grid-cols-2 gap-x-4 gap-y-1 text-sm" data-testid="influencia-leituras">
          {#each leituras as l (l.id)}
            <div class="flex items-baseline justify-between gap-2 border-b border-gray-100 py-1">
              <dt class="text-gray-600">{l.rotulo}</dt>
              <dd class="font-semibold text-gray-900 whitespace-nowrap">{l.valor}</dd>
            </div>
          {/each}
        </dl>
      {/if}
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">
      <div class="flex flex-col gap-3">
        <p class="text-sm text-gray-600">
          Os três círculos no mapa, com a população e a densidade de cada um.
          Ligue ou desligue um círculo na legenda.
        </p>

        <ul class="flex flex-col gap-2">
          {#each features as feature (feature.properties.raio_m)}
            {@const raio = feature.properties.raio_m}
            <li>
              <label class="flex items-start justify-between gap-2 text-sm cursor-pointer select-none">
                <span class="flex items-start gap-2 min-w-0">
                  <input
                    type="checkbox"
                    class="rounded border-gray-300 mt-0.5"
                    checked={!hidden[raio]}
                    onchange={() => toggleRadius(raio)}
                  />
                  <span
                    class="w-3 h-3 rounded-full inline-block shrink-0 mt-1"
                    style:background-color={radiusColor(raio)}
                  ></span>
                  <span class="min-w-0">
                    <span class="text-gray-900 font-medium">{radiusLabel(raio)}</span>
                    <span class="block text-xs text-gray-500">{radiusPurpose(raio)}</span>
                    <span class="block text-xs text-gray-700">
                      {entornoLabel(feature.properties.entorno)}
                    </span>
                  </span>
                </span>
                <span class="font-mono text-gray-700 whitespace-nowrap">
                  {formatAreaKm2(feature.properties.area_km2)}
                </span>
              </label>
            </li>
          {/each}
        </ul>

        <p class="text-xs text-gray-500" data-testid="influencia-proveniencia">
          {#if computedLabel}Calculada em {computedLabel}, com{:else}Com{/if} a posição da escola
          no Censo Escolar {status.nu_ano_censo} e a população do Censo 2022 do IBGE.
          Método {status.versao}.
        </p>
      </div>

      <div>
        {#if hasMap}
          <InfluenciaMap escola={status.escola} {features} {hidden} height="340px" />
        {:else}
          <p class="text-sm text-gray-500">Sem geometria para desenhar.</p>
        {/if}
      </div>
    </div>
  {/if}
</section>
