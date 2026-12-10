<script>
  // src/features/gestor/pages/ManutencaoPage.svelte
  //
  // #718 (épico #712): o plano de manutenção da escola. As necessidades vêm do
  // Censo (a lista curada manutencao-v1), do inventário (bem com conservação
  // ruim ou inservível) e do gestor. O custo é sempre do gestor: sem custo é
  // "sem custo informado", nunca R$ 0. Uma necessidade vira ação do plano de
  // gestão no objetivo "Manutenção e infraestrutura".
  import { onMount } from "svelte";
  import { getManutencao, criarNecessidade, atualizarNecessidade, virarAcao } from "../api/gestorManutencaoApi.js";
  import { listPlanos, getEvidenciaOrigens } from "../api/gestorPlanosApi.js";
  import { decidirConsulta } from "../api/gestorDiretrizesApi.js";
  import { resumoDiretriz } from "../constants/diretrizes.js";
  import DiretrizesPainel from "../components/planos/DiretrizesPainel.svelte";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import { addToast } from "@/shared/stores/toastStore.js";
  import { fmtMoeda, FONTES_RECURSO } from "../constants/planos.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";

  let inep = $state(null);
  let dados = $state(null);
  let planos = $state([]);
  let carregando = $state(true);
  let precisaLogin = $state(false);
  let error = $state(null);
  let editando = $state(null);     // { id, custo, fonte, natureza, descricao, diretrizes }
  // #840: a decisão do painel das normas (gravada depois de salvar) e as reuniões para a ata
  let decisaoDz = $state(null);
  let reunioes = $state(null);
  const EXERCICIO = new Date().getFullYear();
  let descartando = $state(null);  // { id, motivo }
  let virando = $state(null);      // { id, plano_id, prazo }
  let nova = $state(null);         // { descricao, categoria, custo }

  const ORIGEM = (n) =>
    n.origem === "censo" ? `pelo Censo ${dados?.censo ?? ""}`.trim()
      : n.origem === "inventario" ? "pelo inventário" : "informada por você";
  const SITUACAO = { aberta: "aberta", no_plano: "no plano de gestão", resolvida: "resolvida", descartada: "não se aplica" };
  const RESOLVIDA = { censo: "pelo Censo", inventario: "pelo inventário", acao: "ação concluída" };

  const ativas = $derived((dados?.necessidades ?? []).filter((n) => n.situacao === "aberta" || n.situacao === "no_plano"));
  const encerradas = $derived((dados?.necessidades ?? []).filter((n) => n.situacao === "resolvida" || n.situacao === "descartada"));
  const planosEditaveis = $derived(planos.filter((p) => p.situacao !== "encerrado"));

  async function carregar() {
    carregando = true;
    error = null;
    precisaLogin = false;
    try {
      const me = await fetchMe();
      inep = me.cod_inep;
      dados = await getManutencao(inep);
      planos = (await listPlanos(inep)).planos ?? [];
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar o plano de manutenção.";
    } finally {
      carregando = false;
    }
  }

  async function acao(fn, okMsg) {
    try {
      await fn();
      addToast(okMsg, "success");
      editando = descartando = virando = nova = null;
      dados = await getManutencao(inep);
    } catch (err) {
      addToast(err instanceof ApiError ? err.message : "Não foi possível salvar.", "error");
    }
  }

  function editar(n) {
    decisaoDz = null;
    editando = { id: n.id, custo: n.custo_estimado ?? "", fonte: n.fonte_recurso ?? "", natureza: n.natureza ?? "",
                 descricao: n.descricao, diretrizes: n.diretrizes ?? null };
  }

  // as reuniões (para ligar a ata à decisão) quando o painel das normas abre
  $effect(() => {
    if (editando?.fonte !== "pdde" || reunioes || !inep) return;
    reunioes = [];
    getEvidenciaOrigens(inep).then((o) => (reunioes = o.reunioes ?? [])).catch(() => {});
  });

  const salvarCusto = () => {
    const pdde = editando.fonte === "pdde";
    const dz = pdde ? decisaoDz : null;
    if (dz?.decisao === "seguir_apesar" && !dz.motivo) return addToast("Diga por que a necessidade segue apesar da vedação.", "warning");
    const id = editando.id;
    return acao(async () => {
      await atualizarNecessidade(inep, id, { custo_estimado: editando.custo === "" ? null : editando.custo,
        fonte_recurso: editando.fonte || null, natureza: pdde ? editando.natureza || null : null });
      if (dz) await decidirConsulta(inep, dz.consulta_id, { decisao: dz.decisao, motivo: dz.motivo, reuniao_id: dz.reuniao_id, necessidade_id: id });
    }, "Custo e fonte salvos.");
  };
  const salvarDescarte = () => {
    if (!descartando.motivo.trim()) return addToast("Diga por que não se aplica.", "warning");
    return acao(() => atualizarNecessidade(inep, descartando.id, { descartar: true, motivo_descarte: descartando.motivo.trim() }),
      "Marcada como não se aplica.");
  };
  const reabrir = (n) => acao(() => atualizarNecessidade(inep, n.id, { descartar: false }), "Necessidade reaberta.");
  const salvarAcao = () => {
    if (!virando.plano_id) return addToast("Escolha o plano.", "warning");
    return acao(() => virarAcao(inep, virando.id, { plano_id: Number(virando.plano_id), prazo: virando.prazo || null }),
      "A necessidade virou ação do plano.");
  };
  const salvarNova = () => {
    if (!nova.descricao.trim()) return addToast("Descreva a necessidade.", "warning");
    return acao(() => criarNecessidade(inep, { descricao: nova.descricao.trim(), categoria: nova.categoria,
      custo_estimado: nova.custo === "" ? null : nova.custo }), "Necessidade adicionada.");
  };

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="space-y-6 max-w-4xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">Plano de manutenção</h1>
      <p class="text-sm text-gray-600 mt-1">
        O que falta na escola pelo Censo, o que está estragado no inventário e o que você informar, com custo e fonte.
      </p>
    </div>
    {#if inep}<a href={`/gestor/painel?inep=${inep}`} class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Painel</a>{/if}
  </header>

  {#if carregando}
    <p class="text-gray-500 text-center py-12">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre para ver o plano de manutenção da escola." />
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4" role="alert">{error}</div>
  {:else if dados}
    <section class="grid gap-3 grid-cols-2 sm:grid-cols-4" aria-label="Totais">
      <div class="bg-white border border-gray-200 rounded-lg p-3"><p class="text-xs text-gray-600">Essenciais abertas</p><p class="text-xl font-bold">{dados.totais.abertas_essenciais}</p></div>
      <div class="bg-white border border-gray-200 rounded-lg p-3"><p class="text-xs text-gray-600">Desejáveis abertas</p><p class="text-xl font-bold">{dados.totais.abertas_desejaveis}</p></div>
      <div class="bg-white border border-gray-200 rounded-lg p-3"><p class="text-xs text-gray-600">Custo informado</p><p class="text-xl font-bold">{fmtMoeda(dados.totais.custo_informado)}</p></div>
      <div class="bg-white border border-gray-200 rounded-lg p-3"><p class="text-xs text-gray-600">Sem custo informado</p><p class="text-xl font-bold">{dados.totais.sem_custo}</p></div>
    </section>
    <p class="text-xs text-gray-600">O EduMaps não estima preço: o custo é o que você informar. Necessidade sem custo é contada à parte, não como R$ 0.</p>

    <section class="space-y-2" aria-labelledby="nec-ativas">
      <div class="flex items-center justify-between">
        <h2 id="nec-ativas" class="text-lg font-bold text-gray-900">Necessidades</h2>
        <button type="button" class="px-3 py-1.5 bg-gray-200 text-gray-800 text-sm rounded-md" onclick={() => (nova = { descricao: "", categoria: "essencial", custo: "" })}>Nova necessidade</button>
      </div>

      {#if nova}
        <form class="bg-white border border-gray-200 rounded-lg p-3 grid gap-2 sm:grid-cols-4" onsubmit={(e) => { e.preventDefault(); salvarNova(); }}>
          <label class="text-xs text-gray-600 sm:col-span-2"><span class="block">Descrição</span>
            <input bind:value={nova.descricao} maxlength="300" class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm" /></label>
          <label class="text-xs text-gray-600"><span class="block">Categoria</span>
            <select bind:value={nova.categoria} class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
              <option value="essencial">Essencial</option><option value="desejavel">Desejável</option></select></label>
          <label class="text-xs text-gray-600"><span class="block">Custo estimado (R$)</span>
            <input bind:value={nova.custo} inputmode="decimal" class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm" /></label>
          <div class="sm:col-span-4 flex justify-end gap-2">
            <button type="button" class="px-3 py-1.5 bg-gray-200 text-sm rounded-md" onclick={() => (nova = null)}>Cancelar</button>
            <button type="submit" class="px-3 py-1.5 bg-emerald-600 text-white text-sm rounded-md">Salvar</button>
          </div>
        </form>
      {/if}

      {#if ativas.length === 0}
        <p class="text-sm text-gray-700">Nenhuma necessidade aberta.</p>
      {/if}
      <ul class="space-y-2">
        {#each ativas as n (n.id)}
          <li class="bg-white border border-gray-200 rounded-lg p-3 space-y-2">
            <div class="flex flex-wrap items-start justify-between gap-2">
              <div>
                <p class="font-medium text-gray-900">{n.descricao}</p>
                <p class="text-xs text-gray-600">
                  {n.categoria === "essencial" ? "Essencial" : "Desejável"} · {ORIGEM(n)} · {SITUACAO[n.situacao]}
                  · {n.custo_estimado == null ? "sem custo informado" : fmtMoeda(n.custo_estimado)}
                  {#if n.fonte_recurso} · {FONTES_RECURSO.find((f) => f.valor === n.fonte_recurso)?.rotulo ?? n.fonte_recurso}{/if}
                  {#if n.natureza} · {n.natureza === "capital" ? "capital" : "custeio"}{/if}
                </p>
                {#if n.diretrizes}
                  <p class={`text-xs ${n.diretrizes.estado === "ha_vedacao" ? "text-red-700" : "text-gray-600"}`} data-testid="necessidade-diretriz">
                    {resumoDiretriz(n.diretrizes)}{#if n.diretrizes.texto_mudou}<span class="text-amber-800">{" · a descrição mudou: consulte de novo"}</span>{/if}
                  </p>
                {/if}
              </div>
              <div class="flex flex-wrap gap-2">
                {#if n.situacao === "aberta"}
                  <button type="button" class="px-2 py-1 bg-emerald-600 text-white text-xs rounded-md" onclick={() => (virando = { id: n.id, plano_id: planosEditaveis[0]?.id ?? "", prazo: "" })}>Virar ação do plano</button>
                {:else if n.acao_plano_id}
                  <a class="px-2 py-1 bg-gray-100 text-gray-800 text-xs rounded-md" href={`/gestor/planos/${n.acao_plano_id}`}>Ver no plano</a>
                {/if}
                <button type="button" class="px-2 py-1 bg-gray-200 text-gray-800 text-xs rounded-md" onclick={() => editar(n)}>Custo e fonte</button>
                {#if n.situacao === "aberta"}
                  <button type="button" class="px-2 py-1 bg-gray-200 text-gray-800 text-xs rounded-md" onclick={() => (descartando = { id: n.id, motivo: "" })}>Não se aplica</button>
                {/if}
              </div>
            </div>

            {#if editando?.id === n.id}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); salvarCusto(); }}>
                <label class="text-xs text-gray-600"><span class="block">Custo estimado (R$)</span>
                  <input bind:value={editando.custo} inputmode="decimal" class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                <label class="text-xs text-gray-600"><span class="block">Fonte</span>
                  <select bind:value={editando.fonte} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                    <option value="">—</option>{#each FONTES_RECURSO as f (f.valor)}<option value={f.valor}>{f.rotulo}</option>{/each}</select></label>
                {#if editando.fonte === "pdde"}
                  <label class="text-xs text-gray-600"><span class="block">Natureza</span>
                    <select bind:value={editando.natureza} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                      <option value="">—</option><option value="custeio">Custeio</option><option value="capital">Capital</option></select></label>
                {/if}
                <button type="submit" class="h-8 px-3 bg-emerald-600 text-white text-sm rounded-md">Salvar</button>
              </form>
              {#if editando.fonte === "pdde"}
                <DiretrizesPainel {inep} acao={editando.descricao} exercicio={EXERCICIO} reunioes={reunioes ?? []}
                  anterior={editando.diretrizes} onDecisao={(d) => (decisaoDz = d)} />
              {/if}
            {/if}
            {#if descartando?.id === n.id}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); salvarDescarte(); }}>
                <label class="text-xs text-gray-600 flex-1"><span class="block">Por que não se aplica?</span>
                  <input bind:value={descartando.motivo} maxlength="300" class="mt-1 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                <button type="submit" class="h-8 px-3 bg-gray-700 text-white text-sm rounded-md">Confirmar</button>
              </form>
            {/if}
            {#if virando?.id === n.id}
              <form class="flex flex-wrap items-end gap-2" onsubmit={(e) => { e.preventDefault(); salvarAcao(); }}>
                {#if planosEditaveis.length === 0}
                  <p class="text-sm text-gray-700">Crie um plano de gestão antes. <a class="underline" href="/gestor/planos">Planos de gestão</a></p>
                {:else}
                  <label class="text-xs text-gray-600"><span class="block">Plano</span>
                    <select bind:value={virando.plano_id} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
                      {#each planosEditaveis as p (p.id)}<option value={p.id}>{p.titulo}</option>{/each}</select></label>
                  <label class="text-xs text-gray-600"><span class="block">Prazo (opcional)</span>
                    <input type="date" bind:value={virando.prazo} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <button type="submit" class="h-8 px-3 bg-emerald-600 text-white text-sm rounded-md">Criar a ação</button>
                  <span class="text-xs text-gray-500">Entra no objetivo "Manutenção e infraestrutura", com o custo e a fonte.</span>
                {/if}
              </form>
            {/if}
          </li>
        {/each}
      </ul>
    </section>

    {#if encerradas.length}
      <details class="text-sm">
        <summary class="cursor-pointer text-gray-700">Resolvidas e que não se aplicam ({encerradas.length})</summary>
        <ul class="mt-2 space-y-1">
          {#each encerradas as n (n.id)}
            <li class="text-gray-700">
              {n.descricao} — {n.situacao === "resolvida" ? `resolvida ${RESOLVIDA[n.resolvida_por] ?? ""}` : `não se aplica: ${n.motivo_descarte}`}
              {#if n.situacao === "descartada"}<button type="button" class="ml-2 text-xs underline" onclick={() => reabrir(n)}>Reabrir</button>{/if}
            </li>
          {/each}
        </ul>
      </details>
    {/if}
    <p class="text-xs text-gray-500">Lista do Censo: {dados.versao} (itens essenciais e desejáveis; o que depende do prédio ou da etapa fica fora). Item sem dado no Censo não vira necessidade.</p>
  {/if}
</div>
