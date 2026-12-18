<script>
  // #961 (épico #962, MP-05): o Mural das escolas da rede. A secretaria vê o
  // que cada escola publicou (e o feed do território), suspende uma escola ou
  // a rede inteira (tira do ar, não apaga) e liga o modo período eleitoral
  // com as datas. O produto lembra quando o período se aproxima; não liga
  // sozinho.
  import { onMount } from "svelte";
  import { ApiError } from "@/shared/api/client.js";
  import {
    getRedeMural, getRedeMuralFeed, suspenderRedeMural, retomarRedeMural,
    putRedeMuralPeriodo, cancelarRedeMuralPeriodo,
    putRedeMuralRedesSociais, putRedeMuralGaleria, retirarRedeMuralImagem, reporRedeMuralImagem, baixarRedeMuralImagem, getRedeMuralEscolaImagens,
  } from "../api/redeApi.js";

  let dados = $state(null);
  let feed = $state(null);
  let erro = $state(null);
  let ocupado = $state(false);
  // o formulário aberto: { alvo: "rede"|inep, motivo } e o período: { inicio, fim }
  let suspensao = $state(null);
  let periodo = $state({ inicio: "", fim: "" });

  const fmt = (d) => (d && /^\d{4}-\d{2}-\d{2}/.test(d) ? d.slice(0, 10).split("-").reverse().join("/") : d ?? "");
  const ESTADO = {
    suspensa: "suspenso (esta escola)",
    rede_suspensa: "suspenso (a rede inteira)",
    eleitoral: "fora do ar (período eleitoral)",
  };

  async function carregar() {
    erro = null;
    try {
      [dados, feed] = await Promise.all([getRedeMural(), getRedeMuralFeed()]);
      const r = dados.redes[0];
      if (r && !periodo.inicio && r.proxima_eleicao) periodo = { inicio: r.proxima_eleicao.inicio, fim: r.proxima_eleicao.fim };
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível carregar o Mural das escolas.";
    }
  }

  async function agir(fn, body) {
    ocupado = true;
    erro = null;
    try {
      dados = await fn(body);
      suspensao = null;
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível salvar.";
    } finally {
      ocupado = false;
    }
  }

  const chave = (r) => ({ tp_dependencia: r.tp_dependencia, co_municipio: r.co_municipio });
  const suspender = () =>
    agir(suspenderRedeMural, { ...suspensao.chave, ...(suspensao.alvo === "rede" ? {} : { cod_inep: suspensao.alvo }), motivo: suspensao.motivo });

  // #980 (PZ-05, PZ-02, PZ-08): as redes sociais permitidas, as fotos das
  // escolas, os pedidos de retirada; a rede retira (com o motivo) e repõe.
  let retirada = $state(null);   // { imagem, escola, motivo }
  let vistas = $state({});       // id da imagem → URL do blob
  // #985 (PE-03): a fila primeiro (fora do ar ou com pedido aberto); as fotos
  // de cada escola, só quando a secretaria abre a escola.
  const fila = $derived(dados?.fila ?? []);
  const comImagens = $derived(dados?.escolas?.filter((e) => e.imagens?.imagens) ?? []);
  const escolaDe = (inep) => dados.escolas.find((e) => e.cod_inep === inep);
  let abertas = $state({});      // cod_inep → imagens da escola
  async function abrirEscola(e) {
    if (abertas[e.cod_inep]) { const { [e.cod_inep]: _, ...resto } = abertas; abertas = resto; return; }
    try {
      abertas = { ...abertas, [e.cod_inep]: (await getRedeMuralEscolaImagens(e.cod_inep)).imagens };
    } catch (x) {
      erro = x instanceof ApiError ? x.message : "Não foi possível abrir as fotos da escola.";
    }
  }
  async function recarregarAbertas() {
    const ineps = Object.keys(abertas);
    if (!ineps.length) return;
    const r = await Promise.all(ineps.map((i) => getRedeMuralEscolaImagens(i).catch(() => null)));
    abertas = Object.fromEntries(ineps.map((i, k) => [i, r[k]?.imagens ?? []]));
  }
  const permitida = (r, rede) => r.redes_sociais?.includes(rede);
  function alternarRede(r, rede) {
    const lista = permitida(r, rede) ? r.redes_sociais.filter((x) => x !== rede) : [...(r.redes_sociais ?? []), rede];
    agir(putRedeMuralRedesSociais, { ...chave(r), redes: lista });
  }
  async function ver(img) {
    try {
      vistas = { ...vistas, [img.id]: URL.createObjectURL((await baixarRedeMuralImagem(img.id)).blob) };
    } catch {
      erro = "Não foi possível abrir a foto.";
    }
  }
  const retirar = () =>
    agir((b) => retirarRedeMuralImagem(retirada.imagem.id, b), { ...chave(retirada.escola), cod_inep: retirada.escola.cod_inep, motivo: retirada.motivo })
      .then(() => { if (!erro) retirada = null; }).then(recarregarAbertas);
  const repor = (e, img) => agir((b) => reporRedeMuralImagem(img.id, b), { ...chave(e), cod_inep: e.cod_inep }).then(recarregarAbertas);

  onMount(carregar);
</script>

<section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" aria-labelledby="rede-mural">
  <div>
    <h2 id="rede-mural" class="text-sm font-semibold text-gray-900">Mural Público das escolas</h2>
    <p class="text-xs text-gray-600">
      O que cada escola publicou para as famílias. Suspender tira o Mural do ar na hora e não apaga nada; retomar devolve.
    </p>
  </div>

  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}

  {#if dados}
    <p class="text-xs text-gray-700" data-testid="mural-totais">
      {dados.totais.com_mural} de {dados.totais.escolas} escolas com o Mural · {dados.totais.publicados} publicações
      {#if dados.totais.fora_do_ar} · <strong>{dados.totais.fora_do_ar} fora do ar</strong>{/if}
      {#if dados.totais.pedidos_retirada} · <strong class="text-amber-800" data-testid="mural-pedidos-total">{dados.totais.pedidos_retirada} pedido(s) de retirada de foto</strong>{/if}
    </p>

    {#each dados.redes as r (`${r.tp_dependencia}:${r.co_municipio}`)}
      <div class="space-y-2 border-t border-gray-100 pt-2" data-testid="mural-rede">
        <p class="text-xs font-medium text-gray-800">Rede {r.dependencia?.toLowerCase()} de {r.municipio}/{r.uf}</p>

        {#if r.lembrete}
          <p class="text-xs rounded-md bg-amber-50 border border-amber-200 text-amber-900 p-2" data-testid="mural-lembrete">{r.lembrete}</p>
        {/if}

        {#if r.suspensa}
          <div class="text-xs rounded-md bg-red-50 border border-red-200 p-2 flex flex-wrap items-center gap-2" data-testid="mural-rede-suspensa">
            <span>O Mural da rede está <strong>suspenso</strong> desde {fmt(r.suspensa.em)} ({r.suspensa.por}): {r.suspensa.motivo}</span>
            <button type="button" disabled={ocupado} onclick={() => agir(retomarRedeMural, chave(r))}
              class="px-2 py-0.5 rounded-md bg-white border border-gray-300 hover:bg-gray-50">Retomar o Mural da rede</button>
          </div>
        {:else if suspensao?.alvo !== "rede"}
          <button type="button" class="text-xs text-red-700 underline" onclick={() => (suspensao = { alvo: "rede", motivo: "", chave: chave(r) })}>
            Suspender o Mural da rede inteira
          </button>
        {/if}

        <fieldset class="text-xs space-y-1 rounded-md border border-gray-200 p-2">
          <legend class="px-1 font-medium text-gray-700">Modo período eleitoral</legend>
          <p class="text-gray-600">
            Ligado, o Mural das escolas da rede sai do ar entre as datas, inclusive o que já estava publicado (Lei 9.504/1997, art. 73, VI, "b").
            Se o Mural é publicidade institucional, confirme com o jurídico da rede.
            {#if r.proxima_eleicao}Próxima eleição {r.proxima_eleicao.esfera}: {fmt(r.proxima_eleicao.primeiro_turno)} (1º turno).{/if}
          </p>
          {#each r.periodos as p (p.id)}
            <p data-testid="mural-periodo">
              {p.vigente ? "Ligado agora" : "Agendado"}: de {fmt(p.inicio)} a {fmt(p.fim)}{p.definido_por ? ` (${p.definido_por})` : ""}.
              <button type="button" disabled={ocupado} onclick={() => agir(cancelarRedeMuralPeriodo, chave(r))} class="underline text-red-700">Desligar</button>
            </p>
          {/each}
          <div class="flex flex-wrap items-end gap-2">
            <label>De <input type="date" bind:value={periodo.inicio} class="h-7 px-1 rounded border border-gray-300" /></label>
            <label>até <input type="date" bind:value={periodo.fim} class="h-7 px-1 rounded border border-gray-300" /></label>
            <button type="button" disabled={ocupado || !periodo.inicio || !periodo.fim}
              onclick={() => agir(putRedeMuralPeriodo, { ...chave(r), inicio: periodo.inicio, fim: periodo.fim })}
              class="px-2 py-1 rounded-md bg-gray-800 text-white disabled:opacity-40">{r.periodos.length ? "Trocar as datas" : "Ligar o modo período eleitoral"}</button>
          </div>
        </fieldset>

        <fieldset class="text-xs space-y-1 rounded-md border border-gray-200 p-2" data-testid="mural-redes-sociais">
          <legend class="px-1 font-medium text-gray-700">Redes sociais que as escolas podem ligar no Mural</legend>
          <p class="text-gray-600">Só o link para o perfil oficial da escola, nunca o feed. Desmarque as que a prefeitura não permite às escolas.</p>
          <div class="flex flex-wrap gap-3">
            {#each dados.redes_sociais_def ?? [] as s (s.rede)}
              <label class="flex items-center gap-1"><input type="checkbox" disabled={ocupado} checked={permitida(r, s.rede)}
                onchange={() => alternarRede(r, s.rede)} />{s.rotulo}</label>
            {/each}
          </div>
          <!-- #981 (PZ-05): a galeria de imagens -->
          <label class="flex items-center gap-1 pt-1 border-t border-gray-100" data-testid="mural-galeria-permitida">
            <input type="checkbox" disabled={ocupado} checked={r.galeria_permitida !== false}
              onchange={() => agir(putRedeMuralGaleria, { ...chave(r), permitida: r.galeria_permitida === false })} />
            As escolas podem ter a galeria de imagens no Mural (até 12 fotos, sem pessoas; desligada, sai do ar e nada é apagado)
          </label>
        </fieldset>

        {#if suspensao && suspensao.chave.tp_dependencia === r.tp_dependencia && suspensao.chave.co_municipio === r.co_municipio}
          <div class="text-xs rounded-md border border-red-200 p-2 space-y-1" data-testid="mural-suspender-form">
            <label class="block"><span class="block text-gray-700">
              Motivo da suspensão {suspensao.alvo === "rede" ? "da rede inteira" : `de ${dados.escolas.find((e) => e.cod_inep === suspensao.alvo)?.nome}`} (interno, 10 a 500 caracteres)
            </span>
              <textarea bind:value={suspensao.motivo} rows="2" maxlength="500" class="mt-0.5 w-full px-2 py-1 rounded border border-gray-300"></textarea></label>
            <button type="button" disabled={ocupado} onclick={suspender} class="px-2 py-1 rounded-md bg-red-700 text-white disabled:opacity-40">Suspender</button>
            <button type="button" onclick={() => (suspensao = null)} class="px-2 py-1 rounded-md border border-gray-300">Cancelar</button>
          </div>
        {/if}
      </div>
    {/each}

    <div class="overflow-x-auto">
      <table class="w-full text-xs" aria-label="Mural das escolas da rede">
        <thead class="text-gray-500"><tr><th class="text-left py-1">Escola</th><th class="text-right">Publicações</th><th class="text-left px-2">Situação</th><th></th></tr></thead>
        <tbody>
          {#each dados.escolas as e (e.cod_inep)}
            <tr class="border-t border-gray-100">
              <td class="py-1"><a href={`/mural/${e.cod_inep}`} target="_blank" rel="noopener" class="text-blue-700 underline">{e.nome}</a></td>
              <td class="text-right">{e.publicados}</td>
              <td class="px-2">{e.fora_do_ar ? ESTADO[e.fora_do_ar] : "no ar"}{e.suspensa ? `: ${e.suspensa.motivo}` : ""}</td>
              <td class="text-right">
                {#if e.suspensa}
                  <button type="button" disabled={ocupado} onclick={() => agir(retomarRedeMural, { ...chave(e), cod_inep: e.cod_inep })}
                    class="underline">Retomar</button>
                {:else}
                  <button type="button" onclick={() => (suspensao = { alvo: e.cod_inep, motivo: "", chave: chave(e) })} class="underline text-red-700"
                    aria-label={`Suspender o Mural de ${e.nome}`}>Suspender</button>
                {/if}
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>

    {#snippet foto(e, img, comEscola)}
    <li class="text-xs rounded-md border p-2 space-y-1 {img.pedidos.length ? 'border-amber-300 bg-amber-50' : 'border-gray-200'}" data-testid="mural-foto">
      <div class="flex flex-wrap items-center gap-2">
        {#if comEscola}<strong>{e.nome}</strong>{/if}
        <span class="text-gray-500">{img.papel === "galeria" ? "galeria" : "foto da escola"}</span>
        <span class="text-gray-600">"{img.texto_alt}"</span>
        <span>{img.retirada ? (img.retirada.por === "rede" ? "retirada pela secretaria" : "fora do ar (pedido de retirada)") : img.pedidos.length ? "no ar (já revisada; pedido na fila)" : "no ar"}</span>
        {#if vistas[img.id]}<img src={vistas[img.id]} alt={img.texto_alt} class="w-40 h-24 object-cover rounded border" />
        {:else}<button type="button" class="underline" onclick={() => ver(img)}>Ver a foto</button>{/if}
      </div>
      {#each img.pedidos as pd (pd.id)}<p class="text-amber-900">Pedido de retirada em {fmt(pd.em)}: "{pd.motivo}"</p>{/each}
      <div class="flex flex-wrap items-center gap-3">
        {#if img.retirada}
          <button type="button" disabled={ocupado} onclick={() => repor(e, img)} class="underline">Repor a foto</button>
        {:else if img.pedidos.length}
          <!-- #984 (PE-01): a revisada segue no ar; a rede mantém (resolve o pedido) ou retira -->
          <button type="button" disabled={ocupado} onclick={() => repor(e, img)} class="underline">Manter a foto</button>
        {/if}
        {#if img.retirada?.por !== "rede"}
          {#if retirada?.imagem.id === img.id}
            <label class="block w-full"><span class="block text-gray-700">Motivo da retirada (a escola vê; 10 a 500 caracteres)</span>
              <textarea bind:value={retirada.motivo} rows="2" maxlength="500" class="mt-0.5 w-full px-2 py-1 rounded border border-gray-300"></textarea></label>
            <button type="button" disabled={ocupado} onclick={retirar} class="px-2 py-1 rounded-md bg-red-700 text-white disabled:opacity-40">Retirar a foto</button>
            <button type="button" onclick={() => (retirada = null)} class="px-2 py-1 rounded-md border border-gray-300">Cancelar</button>
          {:else}
            <button type="button" class="underline text-red-700" onclick={() => (retirada = { imagem: img, escola: e, motivo: "" })}>Retirar pela secretaria</button>
          {/if}
        {/if}
      </div>
    </li>
    {/snippet}

    {#if fila.length || comImagens.length}
      <div class="space-y-2 border-t border-gray-100 pt-2" data-testid="mural-fotos">
        <p class="text-xs font-medium text-gray-800">As fotos das escolas no Mural</p>
        <p class="text-xs text-gray-600">
          Nenhuma pessoa identificável, nem nomes, símbolos ou slogans de gestão (promoção pessoal: Constituição, art. 37, §1º).
          A foto com pedido de retirada já está fora do ar; a escola revisa, e a secretaria pode retirar ou repor qualquer foto.
        </p>
        <!-- #985 (PE-03): a fila primeiro, o pedido mais antigo no alto -->
        <p class="text-xs font-medium text-gray-800">Na fila: fora do ar ou com pedido de retirada ({fila.length})</p>
        {#if fila.length}
          <ul class="space-y-2" data-testid="mural-fila">
            {#each fila as img (img.id)}{@render foto(escolaDe(img.cod_inep) ?? { cod_inep: img.cod_inep, nome: img.escola }, img, true)}{/each}
          </ul>
        {:else}
          <p class="text-xs text-gray-500" data-testid="mural-fila-vazia">Nenhuma foto fora do ar nem com pedido de retirada.</p>
        {/if}
        {#if comImagens.length}
          <p class="text-xs font-medium text-gray-800 pt-1">As fotos de cada escola</p>
          <ul class="space-y-1">
            {#each comImagens as e (e.cod_inep)}
              <li class="text-xs" data-testid="mural-fotos-escola">
                <span class="font-medium">{e.nome}</span> · {e.imagens.imagens} foto(s){#if e.imagens.na_fila}, {e.imagens.na_fila} na fila{/if}
                <button type="button" class="underline ml-1" aria-expanded={!!abertas[e.cod_inep]} onclick={() => abrirEscola(e)}>
                  {abertas[e.cod_inep] ? "Fechar" : "Ver as fotos desta escola"}</button>
                {#if abertas[e.cod_inep]}
                  <ul class="mt-1 space-y-2">
                    {#each abertas[e.cod_inep] as img (img.id)}{@render foto(e, img, false)}{/each}
                  </ul>
                {/if}
              </li>
            {/each}
          </ul>
        {/if}
      </div>
    {/if}

    {#if feed?.entradas?.length}
      <details class="text-xs">
        <summary class="cursor-pointer text-gray-700">O que as escolas publicaram por último ({feed.total})</summary>
        <ul class="mt-1 space-y-0.5" data-testid="mural-territorio">
          {#each feed.entradas as x, i (i)}<li>{fmt(x.publicado_em)} · {x.escola} · {x.rotulo}: {x.titulo}</li>{/each}
        </ul>
      </details>
    {/if}
  {:else if !erro}
    <p class="text-xs text-gray-500">Carregando…</p>
  {/if}
</section>
