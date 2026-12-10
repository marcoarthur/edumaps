<!-- src/features/gestor/components/planos/DiretrizesPainel.svelte -->
<script>
  // #840 (épico #837): "O que as normas dizem" sobre a ação paga com o PDDE.
  // Lista só as destinações que a escola recebeu no exercício (DN-02), pede a
  // consulta (o job roda na fila analytics) e acompanha até a resposta. Mostra
  // o estado, os trechos citados com o link oficial e nenhum número de
  // similaridade. A decisão (confirmar, ou seguir apesar da vedação com o
  // motivo, e a reunião) sobe para a página, que a grava depois de salvar a
  // ação (onDecisao).
  import { onDestroy } from "svelte";
  import { getDestinacoes, criarConsulta, getConsulta } from "../../api/gestorDiretrizesApi.js";
  import { ESTADO_DIRETRIZ } from "../../constants/diretrizes.js";
  import { fmtData } from "../../constants/planos.js";

  /**
   * @type {{ inep: string|number, acao: string, exercicio: number, reunioes?: Array,
   *          anterior?: object|null, onDecisao: (d: object|null) => void,
   *          intervalo?: number, tentativas?: number }}
   */
  let { inep, acao, exercicio, reunioes = [], anterior = null, onDecisao, intervalo = 2000, tentativas = 60 } = $props();

  let carregando = $state(true);
  let erroDest = $state(null);
  let dados = $state(null);
  let destinacao = $state("");
  let consulta = $state(null);
  let consultando = $state(false);
  let erroConsulta = $state(null);
  let escolha = $state("");
  let motivo = $state("");
  let reuniaoId = $state("");
  let timer = null;
  let vivo = true;

  onDestroy(() => {
    vivo = false;
    clearTimeout(timer);
  });

  let destinacoes = $derived(dados?.destinacoes ?? []);
  let atual = $derived(destinacoes.find((d) => d.destinacao === destinacao) ?? null);
  let textoMudou = $derived(!!consulta && consulta.situacao === "pronta" && consulta.acao !== acao.trim());

  // recarrega as destinações quando o exercício muda
  $effect(() => {
    const ex = exercicio;
    carregando = true;
    erroDest = null;
    getDestinacoes(inep, ex)
      .then((r) => {
        if (!vivo || ex !== exercicio) return;
        dados = r;
        const nomes = r.destinacoes.map((d) => d.destinacao);
        if (!nomes.includes(destinacao)) {
          destinacao = (anterior && nomes.includes(anterior.destinacao) ? anterior.destinacao : null)
            ?? nomes.find((n) => /b[aá]sico/i.test(n)) ?? nomes[0] ?? "";
        }
      })
      .catch(() => { if (vivo) erroDest = "Não foi possível carregar as destinações do PDDE."; })
      .finally(() => { if (vivo) carregando = false; });
  });

  // a decisão sobe para a página a cada mudança. Sem escolha, a consulta
  // pronta sobe mesmo assim (decisao null), para a página a ligar à ação:
  // a rede vê a vedação ainda não decidida (#842).
  $effect(() => {
    const c = consulta;
    if (!c || c.situacao !== "pronta" || textoMudou) { onDecisao?.(null); return; }
    onDecisao?.({
      consulta_id: c.id,
      decisao: escolha || null,
      motivo: escolha === "seguir_apesar" ? motivo.trim() : null,
      reuniao_id: escolha && reuniaoId !== "" ? Number(reuniaoId) : null,
    });
  });

  async function consultar() {
    if (!acao.trim() || !destinacao || consultando) return;
    clearTimeout(timer);
    consultando = true;
    erroConsulta = null;
    escolha = "";
    motivo = "";
    try {
      consulta = await criarConsulta(inep, { acao: acao.trim(), destinacao, exercicio });
      acompanhar(consulta.id, 0);
    } catch (err) {
      consultando = false;
      erroConsulta = err?.message || "Não foi possível consultar as normas agora.";
    }
  }

  function acompanhar(id, n) {
    timer = setTimeout(async () => {
      if (!vivo) return;
      try {
        const c = await getConsulta(inep, id);
        if (!vivo) return;
        consulta = c;
        if (c.situacao === "pendente" && n + 1 < tentativas) return acompanhar(id, n + 1);
        consultando = false;
        if (c.situacao === "pendente") erroConsulta = "A resposta está demorando. Tente de novo em instantes.";
        else if (c.situacao === "erro") erroConsulta = "O serviço das normas não respondeu. Tente de novo em instantes.";
      } catch {
        consultando = false;
        erroConsulta = "Não foi possível acompanhar a consulta.";
      }
    }, intervalo);
  }
</script>

<section class="border border-indigo-200 bg-indigo-50/40 rounded-md p-3 space-y-2" data-testid="painel-diretrizes" aria-labelledby="titulo-diretrizes">
  <h4 id="titulo-diretrizes" class="text-sm font-semibold text-gray-800">O que as normas do PDDE dizem</h4>

  {#if anterior && !consulta}
    <p class="text-xs text-gray-600" data-testid="diretriz-anterior">
      Última consulta: <strong>{ESTADO_DIRETRIZ[anterior.estado]?.rotulo}</strong>
      ({anterior.destinacao}, {anterior.exercicio}){#if anterior.decisao === "seguir_apesar"}; segue apesar da vedação: {anterior.motivo}{/if}.
      {#if anterior.texto_mudou}<span class="text-amber-800">A descrição mudou desde então: consulte de novo.</span>{/if}
    </p>
  {/if}

  {#if carregando}
    <p class="text-xs text-gray-500">Carregando as destinações…</p>
  {:else if erroDest}
    <p class="text-xs text-red-700">{erroDest}</p>
  {:else if destinacoes.length === 0}
    <p class="text-xs text-gray-700" data-testid="sem-destinacao">
      A escola não recebeu repasse do PDDE em {dados?.ano_pdde ?? exercicio}, segundo o PDDE Info: não há norma de destinação a consultar.
    </p>
  {:else}
    {#if dados?.aviso}<p class="text-xs text-amber-800">{dados.aviso}</p>{/if}
    <div class="flex flex-wrap items-end gap-2">
      <label class="text-xs text-gray-600 grow"><span class="block">Destinação (o que a escola recebeu em {dados?.ano_pdde})</span>
        <select bind:value={destinacao} class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
          {#each destinacoes as d (d.destinacao)}<option value={d.destinacao}>{d.destinacao}</option>{/each}
        </select></label>
      <button type="button" disabled={consultando || !acao.trim()} onclick={consultar}
        class="h-9 px-3 rounded-md bg-indigo-600 text-white text-xs font-semibold hover:bg-indigo-700 disabled:opacity-50 disabled:cursor-not-allowed">
        {consultando ? "Consultando…" : consulta ? "Consultar de novo" : "Consultar as normas"}</button>
    </div>
    {#if atual}
      <p class="text-xs text-gray-500">
        Normas vigentes em {exercicio}:
        {#each atual.normas as n, i (n.id)}{i ? "; " : ""}<a href={n.url_oficial} target="_blank" rel="noopener noreferrer" class="text-blue-700 hover:underline">{n.nome}</a>{/each}.
        {#if !atual.propria}<span class="text-amber-800">Sem a resolução própria desta destinação no acervo: só as regras gerais.</span>{/if}
      </p>
    {/if}
  {/if}

  {#if consultando}<p class="text-xs text-gray-600" role="status">Lendo as normas… leva alguns segundos.</p>{/if}
  {#if erroConsulta}<p class="text-xs text-red-700" role="alert">{erroConsulta}</p>{/if}

  {#if consulta?.situacao === "pronta"}
    <div class="space-y-2" data-testid="resultado-diretrizes">
      <p class={`inline-block px-2 py-0.5 rounded border text-xs font-semibold ${ESTADO_DIRETRIZ[consulta.estado]?.classe}`}>{ESTADO_DIRETRIZ[consulta.estado]?.rotulo}</p>
      {#if consulta.motivo_sem_norma}
        <p class="text-xs text-gray-700">Não há norma vigente para esta destinação em {consulta.exercicio}.</p>
      {:else if consulta.estado === "nao_encontrei"}
        <p class="text-xs text-gray-700">As normas consultadas não tratam disso com clareza. Não é uma proibição: confira com a secretaria ou o FNDE.</p>
      {/if}
      {#if consulta.justificativa}<p class="text-xs text-gray-700">{consulta.justificativa}</p>{/if}
      {#each consulta.citados as c (`${c.norma_id}|${c.dispositivo}`)}
        <blockquote class="border-l-2 border-gray-300 pl-2 text-xs text-gray-700">
          <p class="font-medium">{c.norma} — {c.dispositivo}{#if c.vedacao}<span class="ml-1 text-red-700">(vedação)</span>{/if}</p>
          <p class="whitespace-pre-line">{c.texto}</p>
          {#if c.url_oficial}<a href={c.url_oficial} target="_blank" rel="noopener noreferrer" class="text-blue-700 hover:underline">Ler na norma oficial</a>{/if}
        </blockquote>
      {/each}
      <p class="text-[11px] text-gray-500">Resposta automática ({consulta.versao}): confira sempre no texto oficial. Não substitui a orientação da secretaria ou do FNDE.</p>

      {#if textoMudou}
        <p class="text-xs text-amber-800">A descrição da ação mudou depois da consulta: consulte de novo para registrar a decisão.</p>
      {:else}
        <fieldset class="space-y-1 text-xs text-gray-700">
          <legend class="font-medium">Sua decisão (fica registrada com a ação)</legend>
          {#if consulta.estado === "ha_vedacao"}
            <label class="flex items-center gap-1"><input type="radio" bind:group={escolha} value="" /> Vou mudar a ação (edite a descrição e consulte de novo)</label>
            <label class="flex items-center gap-1"><input type="radio" bind:group={escolha} value="seguir_apesar" /> Seguir apesar da vedação</label>
            {#if escolha === "seguir_apesar"}
              <label class="block"><span class="block">Por quê? (obrigatório)</span>
                <input bind:value={motivo} maxlength="300" placeholder="Ex.: o conselho aprovou pagar com recurso próprio"
                  class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm" /></label>
            {/if}
          {:else}
            <label class="flex items-center gap-1"><input type="checkbox" checked={escolha === "confirmada"}
              onchange={(e) => (escolha = e.currentTarget.checked ? "confirmada" : "")} /> Li o que as normas dizem e confirmo a ação</label>
          {/if}
          {#if escolha && reunioes.length}
            <label class="block"><span class="block">Decidido em reunião (opcional)</span>
              <select bind:value={reuniaoId} class="mt-1 w-full h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
                <option value="">—</option>
                {#each reunioes as r (r.id)}<option value={String(r.id)}>{r.titulo} ({fmtData(r.quando)})</option>{/each}
              </select></label>
          {/if}
        </fieldset>
      {/if}
    </div>
  {/if}
</section>
