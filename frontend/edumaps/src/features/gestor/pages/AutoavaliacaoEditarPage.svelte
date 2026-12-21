<script>
  // src/features/gestor/pages/AutoavaliacaoEditarPage.svelte
  //
  // #1033 (rodada OP, OP-07): o registro da autoavaliação de um ano, em página
  // própria (molde do #1012: ver e editar separados). A escola registra o que
  // o coletivo decidiu: a cor de cada indicador e da dimensão, o porquê, a
  // divergência e o que vai à secretaria; depois as prioridades, que viram
  // objetivos do plano de gestão. O EduMaps não calcula cor.
  import { onMount } from "svelte";
  import {
    getAutoavaliacao, salvarAutoavaliacao, concluirAutoavaliacao, reabrirAutoavaliacao, levarAoPlano,
  } from "../api/gestorAutoavaliacaoApi.js";
  import { listPlanos } from "../api/gestorPlanosApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Secao } from "@/shared/ui";
  import CorMarca from "@/features/autoavaliacao/components/CorMarca.svelte";
  import {
    COR, CORES, chave, linhasDoRegistro, coloridosNaDimensao, nomeDimensao, nomeIndicador,
  } from "@/features/autoavaliacao/utils/autoavaliacao.js";

  const ano = Number(new URL(location.href).pathname.match(/\/autoavaliacao\/(\d{4})/)?.[1]);

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let inep = $state(null);
  let reg = $state(null);
  let catalogo = $state(null);
  let linhas = $state({});
  let cab = $state({ realizada_em: "", coordenacao: "", observacao: "", participantes: {} });
  let prioridades = $state([]);
  let planos = $state([]);
  let destino = $state("novo");
  let abertas = $state({});
  let salvando = $state(false);
  let mensagem = $state("");
  let erroAcao = $state("");

  const somenteLeitura = $derived(reg?.situacao === "concluida");
  const pendentesPlano = $derived(prioridades.filter((p) => p.id && !p.no_plano));
  const planosEditaveis = $derived(planos.filter((p) => p.situacao !== "encerrado"));

  function aplicar(r) {
    reg = r;
    if (r.catalogo) catalogo = r.catalogo;
    // as dimensões abrem recolhidas na primeira carga (cada uma tem o resumo)
    if (!Object.keys(abertas).length) abertas = Object.fromEntries(catalogo.dimensoes.map((d) => [d.numero, false]));
    linhas = linhasDoRegistro(catalogo, r.cores);
    cab = {
      realizada_em: r.realizada_em ?? "", coordenacao: r.coordenacao ?? "", observacao: r.observacao ?? "",
      participantes: { ...(r.participantes ?? {}) },
    };
    prioridades = (r.prioridades ?? []).map((p) => ({ ...p, indicador: p.indicador ?? "" }));
  }

  async function carregar() {
    error = null;
    precisaLogin = semAcesso = false;
    try {
      if (!inep) inep = (await fetchMe()).cod_inep;
      aplicar(await getAutoavaliacao(inep, ano));
      try { planos = (await listPlanos(inep)).planos ?? []; } catch { planos = []; }
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar o registro.";
    } finally {
      carregando = false;
    }
  }

  function corpo() {
    return {
      realizada_em: cab.realizada_em || null,
      coordenacao: cab.coordenacao,
      observacao: cab.observacao,
      participantes: cab.participantes,
      cores: Object.values(linhas).map((l) => ({
        dimensao: l.dimensao, indicador: l.indicador, cor: l.cor || null, divergencia: l.divergencia ? 1 : 0,
        justificativa: l.justificativa, encaminhar: l.encaminhar ? 1 : 0, problema: l.encaminhar ? l.problema : "",
      })),
      prioridades: prioridades.map((p) => ({
        id: p.id ?? null, dimensao: Number(p.dimensao), indicador: p.indicador === "" ? null : Number(p.indicador), problema: p.problema,
      })),
    };
  }

  async function acao(fn, ok) {
    erroAcao = mensagem = "";
    salvando = true;
    try {
      await fn();
      mensagem = ok;
    } catch (e) {
      erroAcao = e instanceof ApiError ? e.message : "Não foi possível fazer isso agora.";
    } finally {
      salvando = false;
    }
  }

  const salvar = () => acao(async () => aplicar(await salvarAutoavaliacao(inep, ano, corpo())), "Registro salvo.");
  const concluir = () => acao(async () => {
    aplicar(await salvarAutoavaliacao(inep, ano, corpo()));
    aplicar(await concluirAutoavaliacao(inep, ano));
  }, "Autoavaliação concluída. Para mudar, reabra.");
  const reabrir = () => acao(async () => aplicar(await reabrirAutoavaliacao(inep, ano)), "Registro reaberto.");
  const levar = () => acao(async () => {
    aplicar(await salvarAutoavaliacao(inep, ano, corpo()));
    const r = await levarAoPlano(inep, ano, destino === "novo" ? { novo: 1 } : { plano_id: Number(destino) });
    aplicar(await getAutoavaliacao(inep, ano));
    planos = (await listPlanos(inep)).planos ?? planos;
    mensagem = `${r.levadas} ${r.levadas === 1 ? "prioridade foi" : "prioridades foram"} para o plano.`;
  }, "");

  function novaPrioridade() {
    prioridades = [...prioridades, { id: null, dimensao: 1, indicador: "", problema: "", no_plano: null }];
  }
  function mover(idx, delta) {
    const j = idx + delta;
    if (j < 0 || j >= prioridades.length) return;
    const nova = [...prioridades];
    [nova[idx], nova[j]] = [nova[j], nova[idx]];
    prioridades = nova;
  }
  const remover = (idx) => (prioridades = prioridades.filter((_, k) => k !== idx));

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

{#snippet escolhaCor(l, rotulo)}
  <fieldset class="mt-1" disabled={somenteLeitura}>
    <legend class="sr-only">{rotulo}</legend>
    <div class="flex flex-wrap gap-x-3 gap-y-1 text-sm">
      {#each CORES as c (c)}
        <label class="inline-flex items-center gap-1">
          <input type="radio" name="cor-{l.dimensao}-{l.indicador}" value={c} checked={l.cor === c}
            onchange={() => (l.cor = c)} data-testid="cor-{l.dimensao}-{l.indicador}-{c}" />
          <CorMarca cor={c} />
        </label>
      {/each}
      <label class="inline-flex items-center gap-1 text-gray-600">
        <input type="radio" name="cor-{l.dimensao}-{l.indicador}" value="" checked={!l.cor} onchange={() => (l.cor = null)} /> Sem cor
      </label>
    </div>
  </fieldset>
{/snippet}

{#snippet detalhes(l)}
  <div class="mt-1 grid gap-1 text-sm">
    <label class="block">
      <span class="text-gray-600">Por que esta cor (o que o grupo discutiu)</span>
      <textarea class="mt-0.5 w-full rounded border border-gray-300 px-2 py-1" rows="2" maxlength="2000"
        bind:value={l.justificativa} disabled={somenteLeitura} data-testid="just-{l.dimensao}-{l.indicador}"></textarea>
    </label>
    <label class="inline-flex items-center gap-2">
      <input type="checkbox" bind:checked={l.divergencia} disabled={somenteLeitura} /> O grupo não chegou a um consenso
    </label>
    {#if l.indicador}
      <label class="inline-flex items-center gap-2">
        <input type="checkbox" bind:checked={l.encaminhar} disabled={somenteLeitura} data-testid="enc-{l.dimensao}-{l.indicador}" />
        Encaminhar à secretaria (não depende só da escola)
      </label>
      {#if l.encaminhar}
        <label class="block">
          <span class="text-gray-600">O problema, como a secretaria vai ler</span>
          <textarea class="mt-0.5 w-full rounded border border-gray-300 px-2 py-1" rows="2" maxlength="1000"
            bind:value={l.problema} disabled={somenteLeitura} data-testid="prob-{l.dimensao}-{l.indicador}"></textarea>
        </label>
      {/if}
    {/if}
  </div>
{/snippet}

<div class="mx-auto max-w-4xl space-y-2" data-testid="gestor-autoavaliacao-editar">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">A autoavaliação da escola</p>
      <h1 class="text-pagina font-semibold text-tinta">O registro de {ano}</h1>
    </div>
    <a href="/gestor/autoavaliacao" class="text-sm text-acao underline underline-offset-2 hover:no-underline">Voltar ao painel da autoavaliação</a>
  </header>

  {#if carregando}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <p class="text-gray-700" role="note">Esta página é da conta da escola.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if reg && catalogo}
    {#if somenteLeitura}
      <p class="rounded border border-regua bg-gray-50 px-3 py-2 text-sm text-gray-800" data-testid="autoavaliacao-concluida">
        Concluída em {reg.concluida_em?.split("-").reverse().join("/")}. Para mudar, reabra o registro.
        <button type="button" class="ml-2 text-acao underline underline-offset-2 hover:no-underline" onclick={reabrir}
          disabled={salvando} data-testid="autoavaliacao-reabrir">Reabrir</button>
      </p>
    {/if}

    <Secao id="aa-dia" titulo="O dia da avaliação" nivel={2}>
      <div class="grid gap-3 sm:grid-cols-2 text-sm">
        <label class="block"><span class="text-gray-600">Data</span>
          <input type="date" class="mt-0.5 block rounded border border-gray-300 px-2 py-1" bind:value={cab.realizada_em}
            disabled={somenteLeitura} data-testid="aa-data" /></label>
        <label class="block"><span class="text-gray-600">Quem coordenou</span>
          <input type="text" class="mt-0.5 block w-full rounded border border-gray-300 px-2 py-1" maxlength="200"
            placeholder="Ex.: o Conselho Escolar" bind:value={cab.coordenacao} disabled={somenteLeitura} data-testid="aa-coordenacao" /></label>
      </div>
      <fieldset class="mt-3 text-sm" disabled={somenteLeitura}>
        <legend class="text-gray-600">Quantas pessoas participaram, por segmento (só o número)</legend>
        <div class="mt-1 grid grid-cols-2 gap-2 sm:grid-cols-3">
          {#each catalogo.segmentos as s (s.codigo)}
            <label class="block"><span class="text-gray-700">{s.rotulo}</span>
              <input type="number" min="0" max="9999" class="mt-0.5 block w-24 rounded border border-gray-300 px-2 py-1"
                bind:value={cab.participantes[s.codigo]} data-testid="aa-part-{s.codigo}" /></label>
          {/each}
        </div>
      </fieldset>
    </Secao>

    {#each catalogo.dimensoes as d (d.numero)}
      {@const dl = linhas[chave(d.numero, 0)]}
      <Secao id="aa-dim-{d.numero}" titulo="{d.numero}. {d.nome}" recolhivel bind:aberta={abertas[d.numero]}
        resumo={`${coloridosNaDimensao(linhas, d)} de ${d.indicadores.length} indicadores com cor; a dimensão: ${dl.cor ? COR[dl.cor].rotulo.toLowerCase() : "sem cor"}.`}>
        <ul class="space-y-3">
          {#each d.indicadores as i (i.numero)}
            {@const l = linhas[chave(d.numero, i.numero)]}
            <li class="border-t border-regua pt-2" data-testid="aa-indicador">
              <p class="font-medium text-gray-900">{d.numero}.{i.numero} {i.nome}</p>
              {@render escolhaCor(l, `A cor do indicador ${i.nome}`)}
              {@render detalhes(l)}
            </li>
          {/each}
          <li class="border-t-2 border-regua pt-2">
            <p class="font-semibold text-tinta">A cor da dimensão</p>
            <p class="text-sm text-gray-600">O grupo decide olhando as cores dos indicadores; não é uma média.</p>
            {@render escolhaCor(dl, `A cor da dimensão ${d.nome}`)}
            {@render detalhes(dl)}
          </li>
        </ul>
      </Secao>
    {/each}

    <Secao id="aa-prioridades" titulo="As prioridades da plenária">
      <p class="text-sm text-gray-700 max-w-prose">Na ordem que a plenária decidiu. Cada prioridade vira um objetivo do plano de gestão.</p>
      {#if prioridades.length}
        <ol class="mt-2 space-y-3" data-testid="aa-prioridades">
          {#each prioridades as p, idx (p.id ?? `nova-${idx}`)}
            <li class="border-t border-regua pt-2 text-sm" data-testid="aa-prioridade">
              {#if p.no_plano}
                <p class="font-medium text-gray-900">{idx + 1}. {p.problema}</p>
                <p class="text-gray-700">{nomeDimensao(catalogo, p.dimensao)}{p.indicador ? `: ${nomeIndicador(catalogo, p.dimensao, Number(p.indicador))}` : ""}.</p>
                <p class="text-gray-700" data-testid="aa-prioridade-no-plano">
                  No plano{#if p.no_plano.plano_id}: <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/planos/{p.no_plano.plano_id}">{p.no_plano.plano_titulo}</a>{:else} (o plano foi arquivado){/if}.
                </p>
              {:else}
                <label class="block"><span class="text-gray-600">{idx + 1}. O problema</span>
                  <input type="text" class="mt-0.5 block w-full rounded border border-gray-300 px-2 py-1" maxlength="300"
                    bind:value={p.problema} disabled={somenteLeitura} data-testid="aa-prioridade-problema" /></label>
                <div class="mt-1 flex flex-wrap gap-2">
                  <label><span class="sr-only">Dimensão</span>
                    <select class="rounded border border-gray-300 px-2 py-1" bind:value={p.dimensao} disabled={somenteLeitura}
                      onchange={() => (p.indicador = "")} data-testid="aa-prioridade-dimensao">
                      {#each catalogo.dimensoes as d (d.numero)}<option value={d.numero}>{d.numero}. {d.nome}</option>{/each}
                    </select></label>
                  <label><span class="sr-only">Indicador</span>
                    <select class="max-w-xs rounded border border-gray-300 px-2 py-1" bind:value={p.indicador} disabled={somenteLeitura}>
                      <option value="">A dimensão inteira</option>
                      {#each catalogo.dimensoes.find((x) => x.numero === Number(p.dimensao))?.indicadores ?? [] as i (i.numero)}
                        <option value={i.numero}>{i.numero}. {i.nome}</option>
                      {/each}
                    </select></label>
                </div>
              {/if}
              {#if !somenteLeitura}
                <p class="mt-1 flex gap-3 text-acao">
                  <button type="button" class="underline underline-offset-2 hover:no-underline disabled:opacity-40" onclick={() => mover(idx, -1)} disabled={idx === 0}>Subir</button>
                  <button type="button" class="underline underline-offset-2 hover:no-underline disabled:opacity-40" onclick={() => mover(idx, 1)} disabled={idx === prioridades.length - 1}>Descer</button>
                  {#if !p.no_plano}<button type="button" class="underline underline-offset-2 hover:no-underline" onclick={() => remover(idx)}>Tirar</button>{/if}
                </p>
              {/if}
            </li>
          {/each}
        </ol>
      {:else}
        <p class="mt-2 text-sm text-gray-600">Nenhuma prioridade ainda.</p>
      {/if}
      {#if !somenteLeitura && prioridades.length < 20}
        <button type="button" class="mt-2 text-sm text-acao underline underline-offset-2 hover:no-underline" onclick={novaPrioridade}
          data-testid="aa-prioridade-nova">Acrescentar uma prioridade</button>
      {/if}

      {#if pendentesPlano.length}
        <div class="mt-4 rounded border border-regua p-3 text-sm" data-testid="aa-levar">
          <p class="font-medium text-gray-900">
            {pendentesPlano.length} {pendentesPlano.length === 1 ? "prioridade ainda não foi" : "prioridades ainda não foram"} ao plano de gestão.
          </p>
          <label class="mt-1 block"><span class="text-gray-600">Levar para</span>
            <select class="mt-0.5 block rounded border border-gray-300 px-2 py-1" bind:value={destino} data-testid="aa-levar-destino">
              <option value="novo">Um plano de ação novo ("Plano de ação da autoavaliação {ano}")</option>
              {#each planosEditaveis as pl (pl.id)}<option value={String(pl.id)}>{pl.titulo} ({pl.situacao})</option>{/each}
            </select></label>
          <button type="button" class="mt-2 rounded bg-acao px-3 py-1.5 font-medium text-white hover:opacity-90 disabled:opacity-50"
            onclick={levar} disabled={salvando} data-testid="aa-levar-botao">Levar ao plano</button>
          <p class="mt-1 text-gray-600">Salva o registro e cria um objetivo por prioridade, com a dimensão e o indicador de origem.</p>
        </div>
      {/if}
    </Secao>

    {#if !somenteLeitura}
      <Secao id="aa-obs" titulo="Observação" nivel={2}>
        <label class="block text-sm"><span class="sr-only">Observação</span>
          <textarea class="w-full rounded border border-gray-300 px-2 py-1" rows="2" maxlength="2000" bind:value={cab.observacao}></textarea></label>
      </Secao>
      <div class="flex flex-wrap items-center gap-3 border-t border-regua pt-3">
        <button type="button" class="rounded bg-acao px-3 py-1.5 text-sm font-medium text-white hover:opacity-90 disabled:opacity-50"
          onclick={salvar} disabled={salvando} data-testid="aa-salvar">Salvar o registro</button>
        <button type="button" class="text-sm text-acao underline underline-offset-2 hover:no-underline disabled:opacity-50"
          onclick={concluir} disabled={salvando} data-testid="aa-concluir">Concluir a autoavaliação de {ano}</button>
      </div>
    {/if}
    {#if mensagem}<p class="text-sm text-gray-800" role="status" data-testid="aa-mensagem">{mensagem}</p>{/if}
    {#if erroAcao}<p class="text-sm text-atencao" role="alert" data-testid="aa-erro">{erroAcao}</p>{/if}
  {/if}
</div>
