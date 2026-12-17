<!-- src/features/rede/components/RedeAssessor.svelte -->
<script>
  // #859 (épico #854, AS-05, AS-06): os apontes do assessor nas escolas da
  // rede, por escola e por sinal, com o desfecho que a escola deu: virou ação,
  // virou necessidade, dispensado (com o motivo), sem resposta, a escola ainda
  // não viu, resolvido. Sem nota composta. A rede só lê: o desfecho é da
  // escola. O aviso de prazo não informado leva à seção dos prazos.
  // #895 (AE-04): o resumo por sinal (quantas escolas; clicar filtra), os
  // totais que acompanham o filtro e, na pendência no FNDE, de quem ela é.
  // #898 (PL-02): "a escola não tem conta confirmada" separado de "não viu".
  // #899 (PL-03): a leitura gravada, de quando é, e "atualizar agora" (o job
  // em segundo plano; a seção acompanha até terminar).
  // #937 (OF-05): o Escola e Comunidade das escolas e as associações perto.
  import { onMount, onDestroy } from "svelte";
  import { getRedeAssessor, baixarRedeAssessorCsv, postRedeAssessorAtualizar } from "../api/redeApi.js";
  import RedeEscolaComunidade from "./RedeEscolaComunidade.svelte";

  let dados = $state(null);
  let erro = $state(false);
  let soPendentes = $state(false);
  let sinal = $state("");
  let aberta = $state(null);
  let baixando = $state(false);
  let pedindo = $state(false);
  let timer = null;
  const ESPERA_MS = 5000;
  const MAX_TENTATIVAS = 60;
  let tentativas = 0;

  const ESTADO = {
    virou_acao: "virou ação",
    virou_necessidade: "virou necessidade",
    dispensado: "dispensado",
    sem_resposta: "sem resposta",
    nao_vista: "a escola ainda não viu",
    sem_conta: "a escola não tem conta confirmada",
    resolvido: "resolvido (o sinal deixou de valer)",
  };
  const data = (iso) => (iso ? iso.split("-").reverse().join("/") : "");
  const dataHora = (iso) => {
    const m = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}:\d{2})/.exec(iso ?? "");
    return m ? `${m[3]}/${m[2]}/${m[1]} ${m[4]}` : "";
  };
  const leitura = $derived(dados?.leitura ?? null);
  const chave = (l) => `${l.cod_inep}|${l.sinal}`;

  const sinais = $derived(
    [...new Map((dados?.linhas ?? []).map((l) => [l.sinal, l.rotulo])).entries()].sort((a, b) => a[1].localeCompare(b[1])),
  );
  const linhas = $derived(
    (dados?.linhas ?? []).filter((l) => (!soPendentes || l.pendente) && (!sinal || l.sinal === sinal)),
  );
  // os totais das linhas filtradas (sem filtro, os mesmos do servidor)
  const totais = $derived.by(() => {
    const t = { apontes: 0, escolas: new Set() };
    for (const k of Object.keys(ESTADO)) t[k] = 0;
    for (const l of linhas) {
      t.apontes += l.apontes;
      t.escolas.add(l.cod_inep);
      for (const k of Object.keys(ESTADO)) t[k] += l[k] ?? 0;
    }
    return { ...t, escolas: t.escolas.size };
  });
  const filtrado = $derived(Boolean(sinal) || soPendentes);
  const pendencia = $derived((dados?.por_sinal ?? []).find((x) => x.sinal === "pendencia_fnde"));
  const apontesDe = (l) => (dados?.apontes ?? []).filter((a) => a.cod_inep === l.cod_inep && a.sinal === l.sinal);
  const nomeVinculo = (v) => [v.dependencia, v.municipio].filter(Boolean).join(" de ") || `município ${v.co_municipio}`;

  function parar() {
    if (timer) clearTimeout(timer);
    timer = null;
  }
  // Enquanto o job roda, relê a cada 5 s (no máximo 5 minutos).
  function acompanhar() {
    parar();
    if (!dados?.leitura?.atualizando || tentativas >= MAX_TENTATIVAS) return;
    tentativas += 1;
    timer = setTimeout(() => carregar({ manterAberta: true }), ESPERA_MS);
  }
  async function carregar({ manterAberta = false } = {}) {
    erro = false;
    if (!manterAberta) aberta = null;
    try {
      dados = await getRedeAssessor();
      acompanhar();
    } catch {
      erro = true;
    }
  }
  async function atualizarAgora() {
    pedindo = true;
    try {
      await postRedeAssessorAtualizar();
      tentativas = 0;
      dados = { ...dados, leitura: { ...(dados?.leitura ?? {}), atualizando: true } };
      acompanhar();
    } catch {
      erro = true;
    } finally {
      pedindo = false;
    }
  }
  onDestroy(parar);
  async function csv() {
    baixando = true;
    try { await baixarRedeAssessorCsv(); } catch { erro = true; } finally { baixando = false; }
  }
  onMount(carregar);
</script>

<section class="space-y-2" aria-labelledby="rede-assessor" data-testid="rede-assessor">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="rede-assessor" class="text-lg font-semibold text-gray-900">O que o assessor apontou nas escolas</h2>
      <p class="text-sm text-gray-600">
        Os apontes do painel de cada escola (o PDDE sem gasto registrado, as necessidades sem fonte, a prestação de contas
        chegando, a pendência no FNDE) e o que a escola fez com eles.
      </p>
    </div>
    <div class="flex flex-wrap items-end gap-2">
      <label class="text-xs text-gray-600"><span class="block">Sinal</span>
        <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={sinal}>
          <option value="">Todos</option>
          {#each sinais as [s, rotulo] (s)}<option value={s}>{rotulo}</option>{/each}
        </select></label>
      <label class="flex items-center gap-1 text-xs text-gray-700 h-8"><input type="checkbox" bind:checked={soPendentes} /> Só sem resposta, não vistos ou sem conta</label>
      <button type="button" disabled={baixando || !dados} onclick={csv}
        class="h-8 px-3 bg-gray-200 text-gray-800 text-sm rounded-md hover:bg-gray-300 disabled:opacity-50">Baixar CSV</button>
    </div>
  </div>

  {#if erro}
    <p class="text-sm text-red-700">Não foi possível carregar os apontes das escolas.</p>
  {:else if dados}
    {#each dados.sem_prazo ?? [] as v (`${v.tp_dependencia}:${v.co_municipio}`)}
      <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded p-2" data-testid="assessor-sem-prazo">
        Sem prazo da prestação de contas de {dados.ano} informado para a rede {nomeVinculo(v)}: o aviso às escolas usa o fim do
        exercício. <a class="underline" href="#rede-pdde-prestacao">Informar o prazo</a>
      </p>
    {/each}
    <p class="text-xs text-gray-700 border border-gray-200 rounded p-2 bg-white">{dados.aviso}</p>
    {#if leitura}
      <div class="flex flex-wrap items-center gap-2 text-xs text-gray-700" data-testid="assessor-leitura">
        {#if leitura.atualizando}
          <span role="status" class="text-blue-800" data-testid="assessor-atualizando">
            Atualizando a leitura das escolas em segundo plano. Esta seção se atualiza sozinha quando terminar.
          </span>
        {:else}
          <span>
            {#if leitura.mais_recente}Leitura das regras nas escolas: de {dataHora(leitura.mais_antiga)} a {dataHora(leitura.mais_recente)}.{/if}
            {#if leitura.escolas_sem_leitura}{leitura.escolas_sem_leitura} escola(s) ainda sem leitura.{/if}
          </span>
          <button type="button" class="h-7 px-2 rounded-md border border-gray-300 bg-white hover:bg-gray-50 disabled:opacity-50"
            disabled={pedindo} onclick={atualizarAgora} data-testid="assessor-atualizar">
            {pedindo ? "Pedindo…" : "Atualizar agora"}</button>
        {/if}
      </div>
    {/if}
    {#if pendencia?.frase}
      <p class="text-sm text-red-900 bg-red-50 border border-red-200 rounded p-2" data-testid="assessor-pendencia-rede">
        {pendencia.frase} A pendência pode suspender o repasse; a da rede (EEx/EM) é da prefeitura ou da secretaria.
      </p>
    {/if}
    {#if (dados.por_sinal ?? []).length}
      <div class="overflow-x-auto">
        <table class="text-sm bg-white border border-gray-200" aria-label="Resumo por sinal" data-testid="assessor-por-sinal">
          <thead class="bg-gray-50 text-xs text-gray-600">
            <tr><th class="text-left px-3 py-2">Sinal</th><th class="text-right px-3">Escolas</th>
              <th class="text-right px-3">Sem resposta ou não viram</th><th></th></tr>
          </thead>
          <tbody>
            {#each dados.por_sinal as x (x.sinal)}
              <tr class={`border-t ${sinal === x.sinal ? "bg-blue-50" : ""}`}>
                <th scope="row" class="text-left font-normal px-3 py-1">{x.rotulo}</th>
                <td class="px-3 text-right tabular-nums">{x.escolas}</td>
                <td class="px-3 text-right tabular-nums">{x.escolas_pendentes}</td>
                <td class="px-3 text-right">
                  <button type="button" class="text-xs underline" aria-pressed={sinal === x.sinal}
                    onclick={() => (sinal = sinal === x.sinal ? "" : x.sinal)}>{sinal === x.sinal ? "Ver todos" : "Filtrar"}</button>
                </td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
    <p class="text-sm text-gray-700" data-testid="assessor-totais">
      {filtrado ? "No filtro: " : ""}{totais.apontes} aponte(s) em {filtrado ? totais.escolas : dados.n_escolas} escola(s):
      {totais.nao_vista} que a escola ainda não viu, {totais.sem_conta} em escola sem conta confirmada, {totais.sem_resposta} sem resposta, {totais.virou_acao} viraram ação,
      {totais.virou_necessidade} viraram necessidade, {totais.dispensado} dispensado(s) e {totais.resolvido} resolvido(s).
    </p>
    {#if linhas.length === 0}
      <p class="text-sm text-gray-700">{soPendentes ? "Nenhum aponte sem resposta." : "Nenhum aponte nas escolas da rede."}</p>
    {:else}
      <div class="overflow-x-auto">
        <table class="w-full text-sm bg-white border border-gray-200" aria-label="Apontes do assessor nas escolas da rede">
          <thead class="bg-gray-50 text-xs text-gray-600">
            <tr>
              <th class="text-left px-3 py-2">Escola</th><th class="text-left px-3">Sinal</th>
              <th class="text-right px-3">Não viu</th><th class="text-right px-3">Sem conta</th><th class="text-right px-3">Sem resposta</th>
              <th class="text-right px-3">Virou ação</th><th class="text-right px-3">Virou necessidade</th>
              <th class="text-right px-3">Dispensado</th><th class="text-right px-3">Resolvido</th><th></th>
            </tr>
          </thead>
          <tbody>
            {#each linhas as l (chave(l))}
              <tr class="border-t">
                <th scope="row" class="text-left font-normal px-3 py-2">{l.escola}</th>
                <td class="px-3">{l.rotulo}</td>
                <td class={`px-3 text-right tabular-nums ${l.nao_vista ? "text-amber-800 font-semibold" : ""}`}>{l.nao_vista}</td>
                <td class={`px-3 text-right tabular-nums ${l.sem_conta ? "text-amber-800 font-semibold" : ""}`}>{l.sem_conta ?? 0}</td>
                <td class={`px-3 text-right tabular-nums ${l.sem_resposta ? "text-amber-800 font-semibold" : ""}`}>{l.sem_resposta}</td>
                <td class="px-3 text-right tabular-nums">{l.virou_acao}</td>
                <td class="px-3 text-right tabular-nums">{l.virou_necessidade}</td>
                <td class="px-3 text-right tabular-nums">{l.dispensado}</td>
                <td class="px-3 text-right tabular-nums">{l.resolvido}</td>
                <td class="px-3 text-right">
                  <button type="button" class="text-xs underline" aria-expanded={aberta === chave(l)}
                    onclick={() => (aberta = aberta === chave(l) ? null : chave(l))}>Ver apontes</button>
                </td>
              </tr>
              {#if aberta === chave(l)}
                <tr><td colspan="10" class="px-3 pb-3">
                  <ul class="space-y-2 text-xs" aria-label={`Apontes de ${l.escola}`}>
                    {#each apontesDe(l) as a (a.id)}
                      <li class="border-l-2 border-gray-300 pl-2">
                        <p class="text-gray-900">{a.frase}</p>
                        <p class="text-gray-700">
                          {ESTADO[a.estado]}{#if a.motivo}: “{a.motivo}”{/if}
                          · desde {data(a.desde)}{#if a.desfecho_em} · em {data(a.desfecho_em)}{/if} ({a.versao})
                        </p>
                        {#if a.plano_id}
                          <a class="text-blue-700 underline" href={`/rede/escolas/${a.cod_inep}/planos/${a.plano_id}/relatorio`}>Ver a ação no plano</a>
                        {/if}
                      </li>
                    {/each}
                  </ul>
                </td></tr>
              {/if}
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
    <RedeEscolaComunidade ec={dados.escola_comunidade} />
  {/if}
</section>
