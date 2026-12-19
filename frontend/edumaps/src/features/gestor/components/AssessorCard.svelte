<script>
  // src/features/gestor/components/AssessorCard.svelte
  //
  // #856 (épico #854): "O que merece atenção". O assessor lê o perfil da
  // escola e aponta, com o dado, a fonte e o ano (regras assessor-vN, sem
  // nota). No máximo três, pelo prazo, e o resto em "ver todos" (AS-01). Cada
  // aponte vira ação do plano, vira necessidade de manutenção ou é dispensado
  // com o motivo (não volta enquanto o dado não mudar). Aponta, não
  // prescreve: o aponte não é fundamento de despesa (AS-08).
  //
  // #893 (AE-01, AE-03): a ordem vem do servidor (o prazo; sem prazo, a
  // pendência no FNDE, o que a escola resolve e, por último, os convites). O
  // aponte com cartao = 0 (os programas que só dependem da rede) não ocupa
  // um dos três lugares: fica em "ver todos".
  //
  // Só para o gestor da própria escola (401/403: o cartão não aparece).
  import AponteNormas from "./AponteNormas.svelte";
  import AponteConsequencias from "./AponteConsequencias.svelte";
  import AponteElegibilidade from "./AponteElegibilidade.svelte";
  import AponteOficina from "./AponteOficina.svelte";
  import { onMount } from "svelte";
  import {
    getAssessor,
    dispensarAponte,
    aponteVirarAcao,
    aponteVirarNecessidade,
  } from "../api/gestorAssessorApi.js";
  import { listPlanos } from "../api/gestorPlanosApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { addToast } from "@/shared/stores/toastStore.js";
  import { FONTES_RECURSO } from "../constants/planos.js";

  /** #1010: `onestado` conta à frase-resposta do painel o que o assessor
   *  achou ({ apontes, naoConfirmada }), sem uma segunda leitura.
   *  @type {{ inep: string|number, onestado?: (e: { apontes: number, naoConfirmada: string|null }) => void }} */
  let { inep, onestado } = $props();

  const LIMITE = 3;
  let loading = $state(true);
  let canView = $state(false);
  // #897 (PL-01): a conta ainda não confirmada pela rede (403 com o motivo)
  let naoConfirmada = $state(null);
  let dados = $state(null);
  let error = $state(null);
  let todos = $state(false);
  let planos = $state(null);
  let salvando = $state(false);
  // { id, tipo: 'acao' | 'necessidade' | 'dispensar', ... campos do formulário }
  let aberto = $state(null);

  const apontes = $derived(dados?.apontes ?? []);
  const doCartao = $derived(apontes.filter((a) => a.cartao !== 0 && a.cartao !== false));
  const visiveis = $derived(todos ? apontes : doCartao.slice(0, LIMITE));
  const foraDoCartao = $derived(apontes.length - doCartao.length);
  const planosEditaveis = $derived((planos ?? []).filter((p) => p.situacao !== "encerrado" && !p.arquivado_em));

  const fmtData = (iso) => (iso ? iso.split("-").reverse().join("/") : "");

  $effect(() => {
    if (loading) return;
    onestado?.({ apontes: canView ? doCartao.length : 0, naoConfirmada: naoConfirmada?.error ?? null });
  });

  async function load() {
    loading = true;
    error = null;
    try {
      dados = await getAssessor(inep);
      canView = true;
    } catch (err) {
      dados = null;
      if (err instanceof ApiError && err.status === 403 && err.data?.motivo === "conta_nao_confirmada") {
        naoConfirmada = err.data;
        canView = false;
      } else if (err instanceof ApiError && (err.status === 401 || err.status === 403)) canView = false;
      else {
        canView = true;
        error = err instanceof ApiError ? err.message : "Não foi possível ler o perfil da escola.";
      }
    } finally {
      loading = false;
    }
  }

  async function abrir(a, tipo) {
    error = null;
    if (tipo === "acao") {
      if (planos === null) {
        try {
          planos = (await listPlanos(inep)).planos ?? [];
        } catch {
          planos = [];
        }
      }
      const s = a.sugestao?.acao ?? {};
      aberto = {
        id: a.id,
        tipo,
        plano_id: planosEditaveis[0]?.id ?? "",
        descricao: s.descricao ?? "",
        prazo: s.prazo ?? "",
        fonte_recurso: s.fonte_recurso ?? "",
        natureza: s.natureza ?? "",
      };
    } else if (tipo === "necessidade") {
      aberto = { id: a.id, tipo, descricao: a.sugestao?.necessidade?.descricao ?? "", categoria: "essencial" };
    } else {
      aberto = { id: a.id, tipo, motivo: "" };
    }
  }

  function tirar(id) {
    dados = { ...dados, apontes: apontes.filter((x) => x.id !== id) };
    aberto = null;
  }

  async function confirmar() {
    if (!aberto) return;
    salvando = true;
    error = null;
    try {
      if (aberto.tipo === "dispensar") {
        await dispensarAponte(inep, aberto.id, aberto.motivo.trim());
        addToast("Aponte dispensado. Ele volta só se o dado mudar.", "success");
      } else if (aberto.tipo === "acao") {
        const body = {
          plano_id: Number(aberto.plano_id),
          descricao: aberto.descricao.trim(),
          prazo: aberto.prazo || null,
          fonte_recurso: aberto.fonte_recurso || null,
          natureza: aberto.fonte_recurso === "pdde" && aberto.natureza ? aberto.natureza : null,
        };
        await aponteVirarAcao(inep, aberto.id, body);
        addToast("Ação criada no plano.", "success");
      } else {
        await aponteVirarNecessidade(inep, aberto.id, {
          descricao: aberto.descricao.trim(),
          categoria: aberto.categoria,
        });
        addToast("Necessidade criada no plano de manutenção.", "success");
      }
      tirar(aberto.id);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível salvar.";
    } finally {
      salvando = false;
    }
  }

  onMount(() => {
    if (restaurarSessao()) load();
    else loading = false;
  });
</script>

{#if naoConfirmada && !loading}
  <section id="atencao" class="space-y-2 scroll-mt-4" data-testid="assessor-conta-nao-confirmada">
    <h2 class="text-lg font-bold text-gray-900">O que merece atenção</h2>
    <p class="max-w-prose text-sm text-gray-600" role="status">
      {naoConfirmada.error} O resto do painel segue disponível.
    </p>
  </section>
{/if}

{#if canView && !loading}
  <section id="atencao" class="space-y-3 scroll-mt-4" data-tour="gestor-atencao">
    <div class="flex flex-wrap items-baseline justify-between gap-2">
      <h2 class="text-lg font-bold text-gray-900">O que merece atenção</h2>
      {#if dados?.versao}
        <a href="/fontes#fonte-metodo_assessor" class="text-xs text-gray-500 underline">regras {dados.versao}</a>
      {/if}
    </div>
    <p class="text-sm text-gray-600">
      O EduMaps lê os dados da escola e aponta; quem escolhe é você. O aponte não é justificativa de despesa.
    </p>

    {#if error}
      <p class="text-sm text-red-700" role="alert">{error}</p>
    {/if}

    {#if apontes.length === 0}
      <p class="text-sm text-gray-700 bg-white border border-gray-200 rounded-lg p-4">
        Nada a apontar agora pelos dados da escola.
      </p>
    {:else}
      <ul class="space-y-3">
        {#each visiveis as a (a.id)}
          <li class="bg-white border border-amber-200 rounded-lg p-4 space-y-2" data-testid="aponte">
            <p class="text-sm text-gray-900">{a.frase}</p>
            <p class="text-xs text-gray-500">
              {#if a.prazo}Prazo {fmtData(a.prazo)} · {/if}Fonte: {a.fonte}
              {#if a.link}· <a class="underline" href={a.link}>abrir</a>{/if}
            </p>
            {#if a.normas}<AponteNormas normas={a.normas} />{/if}
            {#if a.consequencias}<AponteConsequencias consequencias={a.consequencias} />{/if}
            {#if a.sinal === "programa_elegivel" && a.dados?.programas}<AponteElegibilidade dados={a.dados} />{/if}
            {#if a.sinal === "oficina_proec" && a.dados}<AponteOficina dados={a.dados} {inep} />{/if}
            {#if a.sinal === "adesao_aberta" && a.dados?.aviso_url}<p class="text-xs"><a class="underline text-emerald-800" href={a.dados.aviso_url} target="_blank" rel="noopener noreferrer" data-testid="aviso-adesao">Aviso oficial da adesão</a>{#if a.dados.observacao}<span class="text-gray-600"> · {a.dados.observacao}</span>{/if}</p>{/if}
            <div class="flex flex-wrap gap-2">
              <button type="button" class="px-2 py-1 bg-emerald-600 text-white text-xs rounded-md" onclick={() => abrir(a, "acao")}>
                Virar ação
              </button>
              {#if a.sugestao?.necessidade}
                <button type="button" class="px-2 py-1 bg-gray-200 text-gray-800 text-xs rounded-md" onclick={() => abrir(a, "necessidade")}>
                  Virar necessidade
                </button>
              {/if}
              <button type="button" class="px-2 py-1 bg-gray-200 text-gray-800 text-xs rounded-md" onclick={() => abrir(a, "dispensar")}>
                Dispensar
              </button>
            </div>

            {#if aberto?.id === a.id && aberto.tipo === "acao"}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); confirmar(); }}>
                {#if planosEditaveis.length === 0}
                  <p class="text-sm text-gray-700">
                    Crie um plano de gestão antes. <a class="underline" href="/gestor/planos">Planos de gestão</a>
                  </p>
                {:else}
                  <label class="text-xs text-gray-600"><span class="block">Plano</span>
                    <select bind:value={aberto.plano_id} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                      {#each planosEditaveis as p (p.id)}<option value={p.id}>{p.titulo}</option>{/each}
                    </select></label>
                  <label class="text-xs text-gray-600 flex-1 min-w-64"><span class="block">Ação</span>
                    <input bind:value={aberto.descricao} maxlength="500" class="mt-1 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <label class="text-xs text-gray-600"><span class="block">Prazo (opcional)</span>
                    <input type="date" bind:value={aberto.prazo} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <label class="text-xs text-gray-600"><span class="block">Fonte</span>
                    <select bind:value={aberto.fonte_recurso} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                      <option value="">—</option>
                      {#each FONTES_RECURSO as f (f.valor)}<option value={f.valor}>{f.rotulo}</option>{/each}
                    </select></label>
                  {#if aberto.fonte_recurso === "pdde"}
                    <label class="text-xs text-gray-600"><span class="block">Natureza</span>
                      <select bind:value={aberto.natureza} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                        <option value="">—</option><option value="custeio">Custeio</option><option value="capital">Capital</option>
                      </select></label>
                  {/if}
                  <button type="submit" disabled={salvando} class="h-8 px-3 bg-emerald-600 text-white text-sm rounded-md">Criar a ação</button>
                  <span class="text-xs text-gray-500">Entra no objetivo "O que o assessor apontou".</span>
                {/if}
              </form>
            {:else if aberto?.id === a.id && aberto.tipo === "necessidade"}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); confirmar(); }}>
                <label class="text-xs text-gray-600 flex-1 min-w-64"><span class="block">Necessidade</span>
                  <input bind:value={aberto.descricao} maxlength="300" class="mt-1 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                <label class="text-xs text-gray-600"><span class="block">Categoria</span>
                  <select bind:value={aberto.categoria} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                    <option value="essencial">Essencial</option><option value="desejavel">Desejável</option>
                  </select></label>
                <button type="submit" disabled={salvando} class="h-8 px-3 bg-emerald-600 text-white text-sm rounded-md">Criar a necessidade</button>
              </form>
            {:else if aberto?.id === a.id && aberto.tipo === "dispensar"}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); confirmar(); }}>
                <label class="text-xs text-gray-600 flex-1 min-w-64"><span class="block">Por que dispensar?</span>
                  <input bind:value={aberto.motivo} maxlength="300" required class="mt-1 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                <button type="submit" disabled={salvando || !aberto.motivo.trim()} class="h-8 px-3 bg-gray-700 text-white text-sm rounded-md">Confirmar</button>
              </form>
            {/if}
          </li>
        {/each}
      </ul>
      {#if !todos && foraDoCartao > 0}
        <p class="text-xs text-gray-600" data-testid="assessor-fora-do-cartao">
          {foraDoCartao === 1 ? "1 aponte depende da rede" : `${foraDoCartao} apontes dependem da rede`}: pergunte à secretaria (em "Ver todos").
        </p>
      {/if}
      {#if apontes.length > visiveis.length || todos}
        <button type="button" class="text-sm underline text-gray-700" onclick={() => (todos = !todos)}>
          {todos ? "Ver só os três primeiros" : `Ver todos (${apontes.length})`}
        </button>
      {/if}
    {/if}
  </section>
{/if}
