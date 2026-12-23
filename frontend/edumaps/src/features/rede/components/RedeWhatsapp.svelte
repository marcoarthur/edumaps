<script>
  // src/features/rede/components/RedeWhatsapp.svelte
  //
  // #1032 (rodada OP, OP-06), fase 2: o WhatsApp da rede. A rede cadastra a
  // própria conta da Meta (o token fica cifrado e nunca volta), informa os
  // modelos aprovados, testa a conexão e liga. As escolas da rede passam a
  // enviar por modelo; a rede vê o gasto estimado por mês e por escola.
  import { onMount } from "svelte";
  import { getRedeWhatsapp, salvarRedeWhatsapp, testarRedeWhatsapp, ligarRedeWhatsapp, removerRedeWhatsapp, getRedeMe } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import { respostaWhatsapp, gastoTexto, mesExtenso, reais, SITUACAO_MODELO, CATEGORIA } from "../utils/whatsapp.js";

  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);
  let escolha = $state(null);       // redes, quando a conta tem mais de uma
  let vinculos = $state([]);
  let rede = $state(null);
  let ocupado = $state(false);
  let aviso = $state(null);         // { tipo: "ok" | "erro", texto }
  let removendo = $state(false);
  let form = $state({ waba_id: "", phone_number_id: "", token: "", app_secret: "", modelos: {} });
  let contaAberta = $state(true);
  let primeiraCarga = true;          // só a 1ª carga decide se a conta abre recolhida

  const hoje = new Date().toISOString().slice(0, 7);
  const resposta = $derived(dados ? respostaWhatsapp(dados, hoje) : null);
  const webhook = $derived(dados?.webhook_caminho ? `${window.location.origin}${dados.webhook_caminho}` : "");
  const podeLigar = $derived(dados?.configurada && !dados.suspenso && dados.verificado_em && dados.modelos.some((m) => m.usavel));

  // só a primeira letra ("Dezembro de 2026"; o capitalize do CSS dava "De")
  const inicialMaiuscula = (t) => t.charAt(0).toUpperCase() + t.slice(1);
  const nomeRede = (r) => {
    const v = vinculos.find((x) => x.tp_dependencia === r.tp_dependencia && x.co_municipio === r.co_municipio);
    return v ? `Rede ${String(v.dependencia).toLowerCase()} de ${v.municipio}` : `Rede ${r.tp_dependencia}/${r.co_municipio}`;
  };

  function preencher(d) {
    form = {
      waba_id: d.waba_id ?? "",
      phone_number_id: d.phone_number_id ?? "",
      token: "",
      app_secret: "",
      modelos: Object.fromEntries((d.modelos ?? []).map((m) => [m.tipo, { nome: m.nome ?? "", idioma: m.idioma ?? "pt_BR" }])),
    };
    if (primeiraCarga) contaAberta = !d.configurada;
    primeiraCarga = false;
  }

  async function carregar() {
    error = null;
    try {
      const r = await getRedeWhatsapp(rede);
      if (r.escolha) { escolha = r.escolha; dados = null; return; }
      dados = r;
      preencher(r);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar o WhatsApp da rede.";
    } finally {
      carregando = false;
    }
  }

  async function acao(fn, ok) {
    ocupado = true;
    aviso = null;
    try {
      const r = await fn();
      if (r && r.configurada !== undefined) { dados = { ...dados, ...r }; preencher(dados); }
      aviso = ok ? { tipo: "ok", texto: ok } : null;
      await carregar();
    } catch (err) {
      aviso = { tipo: "erro", texto: err instanceof ApiError ? err.message : "Não foi possível fazer isso agora." };
    } finally {
      ocupado = false;
    }
  }

  function salvar(e) {
    e.preventDefault();
    const corpo = {
      waba_id: form.waba_id.trim(),
      phone_number_id: form.phone_number_id.trim(),
      modelos: Object.fromEntries(Object.entries(form.modelos).map(([t, m]) => [t, { nome: m.nome.trim(), idioma: m.idioma || "pt_BR" }])),
    };
    if (form.token.trim()) corpo.token = form.token.trim();
    if (form.app_secret.trim()) corpo.app_secret = form.app_secret.trim();
    acao(() => salvarRedeWhatsapp(corpo, rede), "Conta guardada. Teste a conexão para ligar.");
  }

  const testar = () => acao(() => testarRedeWhatsapp(rede), "Conexão testada: o número e os modelos foram lidos na Meta.");
  const ligar = (v) => acao(() => ligarRedeWhatsapp(v, rede), v ? "WhatsApp ligado para as escolas da rede." : "WhatsApp desligado.");
  const remover = () => acao(async () => { await removerRedeWhatsapp(rede); removendo = false; }, "A conta foi removida.");

  function escolher(i) {
    rede = escolha[Number(i)];
    escolha = null;
    carregando = true;
    carregar();
  }

  onMount(async () => {
    await carregar();
    try { vinculos = (await getRedeMe()).vinculos ?? []; } catch { /* nomes genéricos */ }
  });
</script>

{#if carregando}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if escolha}
  <label class="block text-sm">
    <span class="text-gray-700">De qual rede é o WhatsApp?</span>
    <select class="mt-1 block border border-gray-300 rounded-md h-10 px-2" data-testid="wa-escolha-rede"
            onchange={(e) => escolher(e.currentTarget.value)}>
      <option value="">Escolha a rede</option>
      {#each escolha as r, i (i)}<option value={String(i)}>{nomeRede(r)}</option>{/each}
    </select>
  </label>
{:else if dados}
  <Resposta frase={resposta.frase} itens={resposta.itens} />

  {#if aviso}
    <p class="text-sm {aviso.tipo === 'erro' ? 'text-red-700' : 'text-green-800'}" role={aviso.tipo === "erro" ? "alert" : "status"} data-testid="wa-aviso">{aviso.texto}</p>
  {/if}

  {#if dados.configurada}
    <div class="flex flex-wrap gap-2" data-testid="wa-acoes">
      <button type="button" class="px-4 h-10 rounded-md border border-gray-300 text-sm font-medium" disabled={ocupado} onclick={testar}>Testar a conexão</button>
      {#if dados.ligado}
        <button type="button" class="px-4 h-10 rounded-md border border-gray-300 text-sm font-medium" disabled={ocupado} onclick={() => ligar(false)}>Desligar</button>
      {:else}
        <button type="button" class="px-4 h-10 rounded-md bg-acao text-white text-sm font-medium disabled:opacity-50" disabled={ocupado || !podeLigar} onclick={() => ligar(true)}>Ligar para as escolas</button>
      {/if}
    </div>
    {#if dados.numero_exibicao}
      <p class="text-sm text-gray-700" data-testid="wa-numero">As mensagens saem do número <strong>{dados.numero_exibicao}</strong>.</p>
    {/if}
  {/if}

  <Secao id="wa-conta" titulo="A conta da Meta" resumo={dados.configurada ? "Cadastrada. O token fica guardado e não aparece aqui." : "A conta WhatsApp Business da rede, o número e o token."} recolhivel bind:aberta={contaAberta}>
    <form class="space-y-4 max-w-2xl" onsubmit={salvar} data-testid="wa-form">
      <p class="text-sm text-gray-700">
        A conta e o pagamento são da rede, direto com a Meta. O EduMaps guarda o token cifrado e usa a conta só
        para as mensagens que as escolas da rede enviam às listas.
      </p>
      <div class="grid sm:grid-cols-2 gap-3">
        <label class="block text-sm"><span class="text-gray-700">Conta WhatsApp Business (WABA ID)</span>
          <input class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" inputmode="numeric" bind:value={form.waba_id} data-testid="wa-waba" /></label>
        <label class="block text-sm"><span class="text-gray-700">Identificador do número (phone number ID)</span>
          <input class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" inputmode="numeric" bind:value={form.phone_number_id} data-testid="wa-pnid" /></label>
        <label class="block text-sm"><span class="text-gray-700">Token de acesso permanente</span>
          <input type="password" autocomplete="off" class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" bind:value={form.token}
                 placeholder={dados.configurada ? "Guardado. Deixe vazio para manter." : ""} data-testid="wa-token" /></label>
        <label class="block text-sm"><span class="text-gray-700">Segredo do app (App Secret)</span>
          <input type="password" autocomplete="off" class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" bind:value={form.app_secret}
                 placeholder={dados.configurada ? "Guardado. Deixe vazio para manter." : ""} data-testid="wa-segredo" /></label>
      </div>

      <fieldset class="space-y-3">
        <legend class="text-sm font-semibold text-gray-800">Os modelos aprovados na Meta</legend>
        <p class="text-sm text-gray-600">
          Fora da conversa iniciada pela pessoa, a Meta só aceita modelo aprovado. Em cada modelo, o primeiro campo
          (<code>{"{{1}}"}</code>) é o nome da escola, o último é o link para sair da lista, e os do meio a escola preenche.
        </p>
        {#each dados.modelos as m (m.tipo)}
          <div class="border-t border-regua pt-3" data-testid="wa-modelo" data-tipo={m.tipo}>
            <div class="grid sm:grid-cols-[1fr_8rem] gap-3">
              <label class="block text-sm"><span class="text-gray-700">{m.rotulo}: nome do modelo</span>
                <input class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" bind:value={form.modelos[m.tipo].nome} placeholder="ex.: convite_reuniao" /></label>
              <label class="block text-sm"><span class="text-gray-700">Idioma</span>
                <input class="mt-1 block w-full border border-gray-300 rounded-md h-10 px-2" bind:value={form.modelos[m.tipo].idioma} /></label>
            </div>
            {#if m.nome && m.situacao}
              <p class="text-sm mt-1 {m.usavel ? 'text-green-800' : 'text-gray-700'}" data-testid="wa-modelo-situacao">
                {SITUACAO_MODELO[m.situacao] ?? m.situacao}{#if m.categoria}{` · categoria ${CATEGORIA[m.categoria] ?? m.categoria}`}{/if}{#if m.usavel}{` · a escola preenche ${m.parametros - 2} campo(s)`}{:else if m.situacao === "APPROVED"}{" · precisa de ao menos 2 campos: a escola e o link de saída"}{/if}
              </p>
              {#if m.corpo}<p class="text-sm text-gray-600 mt-1 whitespace-pre-line">{m.corpo}</p>{/if}
            {:else if m.nome}
              <p class="text-sm text-gray-600 mt-1">Ainda não lido na Meta: teste a conexão.</p>
            {/if}
          </div>
        {/each}
      </fieldset>

      <div class="flex flex-wrap gap-2">
        <button type="submit" class="px-4 h-10 rounded-md bg-acao text-white text-sm font-medium disabled:opacity-50" disabled={ocupado}>Guardar a conta</button>
        {#if dados.configurada}
          {#if removendo}
            <span class="text-sm text-gray-800 self-center">Remover a conta? As escolas param de enviar pelo WhatsApp.</span>
            <button type="button" class="px-4 h-10 rounded-md border border-red-300 text-red-800 text-sm" disabled={ocupado} onclick={remover}>Remover</button>
            <button type="button" class="px-4 h-10 rounded-md border border-gray-300 text-sm" onclick={() => (removendo = false)}>Manter</button>
          {:else}
            <button type="button" class="px-4 h-10 rounded-md border border-gray-300 text-sm" onclick={() => (removendo = true)}>Remover a conta…</button>
          {/if}
        {/if}
      </div>
    </form>
  </Secao>

  {#if dados.configurada}
    <Secao id="wa-webhook" titulo="O aviso de entrega da Meta" resumo="Sem ele, a rede não vê o gasto." recolhivel aberta={!dados.gasto?.meses?.length}>
      <p class="text-sm text-gray-700 max-w-2xl">
        No app da Meta, em WhatsApp › Configuração, cadastre este endereço de retorno (callback) e o token de verificação,
        e assine o campo <em>messages</em>. É por ele que a Meta diz se cada mensagem foi entregue e cobrada.
      </p>
      <dl class="mt-2 grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm" data-testid="wa-webhook">
        <dt class="text-gray-600">Endereço</dt><dd class="break-all"><code>{webhook}</code></dd>
        <dt class="text-gray-600">Token de verificação</dt><dd class="break-all"><code>{dados.verify_token}</code></dd>
      </dl>
    </Secao>

    <Secao id="wa-gasto" titulo="O gasto" resumo="Estimado: as mensagens cobradas vezes o preço da tabela da Meta. A fatura é a da Meta.">
      {#if !dados.gasto?.meses?.length}
        <p class="text-sm text-gray-700">Nenhuma mensagem cobrada nos últimos seis meses.</p>
      {:else}
        <ul class="space-y-3" data-testid="wa-gasto">
          {#each dados.gasto.meses as m (m.mes)}
            <li class="border-t border-regua pt-2">
              <details>
                <summary class="cursor-pointer text-sm"><strong>{inicialMaiuscula(mesExtenso(m.mes))}</strong>: {gastoTexto(m)}</summary>
                <ul class="mt-2 text-sm text-gray-700 space-y-1">
                  {#each m.escolas as e (e.cod_inep)}<li>{e.escola}: {gastoTexto(e)}</li>{/each}
                </ul>
              </details>
            </li>
          {/each}
        </ul>
      {/if}
      {#if !Object.keys(dados.gasto?.precos ?? {}).length}
        <p class="text-sm text-gray-600 mt-2">A administração ainda não registrou o preço por mensagem; por isso aparece só a contagem.</p>
      {:else}
        <p class="text-sm text-gray-600 mt-2">Preço usado: {Object.entries(dados.gasto.precos).map(([c, v]) => `${CATEGORIA[c.toUpperCase()] ?? c} ${reais(v)}`).join("; ")} por mensagem.</p>
      {/if}
    </Secao>
  {/if}
{/if}
