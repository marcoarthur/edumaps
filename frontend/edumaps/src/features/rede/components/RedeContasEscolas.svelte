<!-- src/features/rede/components/RedeContasEscolas.svelte -->
<script>
  // #897 (PL-01) e #898 (PL-02): quais escolas da rede já entraram e quem é a
  // conta de cada uma. A secretaria confirma (ou recusa) a conta que alguém
  // criou pelo INEP, ou convida a diretora por um link de uso único. Até a
  // confirmação, a conta da escola não vê a faixa do IDEB esperado nem os
  // apontes do assessor.
  import { onMount } from "svelte";
  import {
    getRedeContasEscolas,
    putRedeContaEscola,
    postRedeContaEscolaConvite,
    postRedeEscolaConvite,
    postRedeContaEscolaConviteEmail,
    postRedeReenviarConvitesVencidos,
  } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import RedeConviteLote from "./RedeConviteLote.svelte";

  let dados = $state(null);
  let erro = $state(null);
  let filtro = $state("");
  let ocupado = $state(null);
  let convidando = $state(null); // cod_inep com o formulário aberto
  let form = $state({ nome: "", email: "", cargo: "" });
  let link = $state(null); // { cod_inep, url }
  let copiado = $state(false);

  const FILTROS = [
    ["", "Todas"],
    ["a_confirmar", "A confirmar"],
    ["sem_conta", "Sem conta"],
    ["convite_pendente", "Convidadas"],
    ["confirmada", "Confirmadas"],
  ];
  const COR = {
    confirmada: "text-green-800",
    a_confirmar: "text-amber-800 font-semibold",
    convite_pendente: "text-blue-800",
    sem_conta: "text-gray-600",
    recusada: "text-red-800",
  };
  const dataHora = (iso) => (iso ? new Date(iso).toLocaleString("pt-BR", { dateStyle: "short", timeStyle: "short" }) : "");
  const escolas = $derived((dados?.escolas ?? []).filter((e) => !filtro || e.situacao === filtro));

  async function carregar() {
    erro = null;
    try {
      dados = await getRedeContasEscolas();
    } catch {
      erro = "Não foi possível carregar as contas das escolas.";
    }
  }

  async function decidir(conta, situacao) {
    ocupado = conta.id;
    erro = null;
    try {
      await putRedeContaEscola(conta.id, situacao);
      await carregar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível salvar.";
    } finally {
      ocupado = null;
    }
  }

  const urlDo = (token) => `${location.origin}/rede/convite/${token}`;

  async function novoLink(e, conta) {
    ocupado = conta.id;
    erro = null;
    try {
      const c = await postRedeContaEscolaConvite(conta.id);
      link = { cod_inep: e.cod_inep, url: urlDo(c.token) };
      copiado = false;
      await carregar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível gerar o link.";
    } finally {
      ocupado = null;
    }
  }

  function abrirConvite(e) {
    convidando = convidando === e.cod_inep ? null : e.cod_inep;
    form = { nome: "", email: "", cargo: "Diretora" };
    link = null;
  }

  async function convidar(e) {
    ocupado = e.cod_inep;
    erro = null;
    try {
      const r = await postRedeEscolaConvite(String(e.cod_inep).padStart(8, "0"), { ...form });
      link = { cod_inep: e.cod_inep, url: urlDo(r.convite.token) };
      copiado = false;
      convidando = null;
      await carregar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível convidar.";
    } finally {
      ocupado = null;
    }
  }

  // #1042: o convite por e-mail da plataforma (a conta convidada)
  let reenviado = $state(null);
  async function reenviarEmail(conta) {
    ocupado = conta.id;
    erro = null;
    try {
      await postRedeContaEscolaConviteEmail(conta.id);
      reenviado = conta.id;
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível reenviar o convite.";
    } finally {
      ocupado = null;
    }
  }

  // #1048 (CV-01): o reenvio a todas as convidadas com o link vencido
  let reenvioLote = $state(null); // { n } depois do reenvio
  const dia = (iso) => (iso ? new Date(iso).toLocaleDateString("pt-BR") : "");
  async function reenviarVencidos() {
    ocupado = "vencidos";
    erro = null;
    try {
      const r = await postRedeReenviarConvitesVencidos();
      reenvioLote = { n: r.enfileirados };
      await carregar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível reenviar os convites.";
    } finally {
      ocupado = null;
    }
  }

  async function copiar() {
    try {
      await navigator.clipboard.writeText(link.url);
      copiado = true;
    } catch {
      copiado = false;
    }
  }

  onMount(carregar);
</script>

<section class="space-y-2" aria-labelledby="rede-contas-escolas" data-testid="rede-contas-escolas">
  <div>
    <h2 id="rede-contas-escolas" class="text-lg font-semibold text-gray-900">As contas das escolas</h2>
    <p class="text-sm text-gray-600">
      Quais escolas já entraram e quem é a conta de cada uma. Qualquer pessoa cria a conta de uma escola pelo código INEP:
      confirme as que são da escola. Até a confirmação, a conta não vê a faixa do IDEB esperado nem os apontes do assessor.
    </p>
  </div>

  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}

  {#if dados}
    <div class="grid gap-3 grid-cols-2 sm:grid-cols-5" data-testid="contas-totais">
      {#each [
        ["Confirmadas", dados.totais.confirmada],
        ["A confirmar", dados.totais.a_confirmar],
        ["Convidadas", dados.totais.convite_pendente],
        ["Sem conta", dados.totais.sem_conta],
        ["Entraram nos últimos 7 dias", dados.totais.entraram_7d],
      ] as [rotulo, valor] (rotulo)}
        <div class="rounded-card bg-white border border-gray-200 shadow-card p-3">
          <p class="text-xs text-gray-500">{rotulo}</p>
          <p class="text-2xl font-bold text-gray-900">{valor}</p>
        </div>
      {/each}
    </div>

    {#if link}
      <div class="text-sm bg-blue-50 border border-blue-200 rounded p-3 space-y-1" data-testid="contas-link">
        <p class="text-blue-900">Envie este link à diretora. Ele vale uma vez e por 7 dias; por ele ela define a senha.</p>
        <div class="flex flex-wrap items-center gap-2">
          <input readonly value={link.url} class="flex-1 min-w-0 h-8 px-2 rounded-md border border-gray-300 text-xs bg-white" aria-label="Link do convite" />
          <button type="button" class="h-8 px-3 rounded-md bg-blue-600 text-white text-xs" onclick={copiar}>{copiado ? "Copiado" : "Copiar"}</button>
        </div>
      </div>
    {/if}

    <RedeConviteLote onconvidou={carregar} />

    {#if dados.totais.convites_vencidos > 0 || reenvioLote}
      <div class="text-sm bg-amber-50 border border-amber-200 rounded p-3 flex flex-wrap items-center gap-3" data-testid="contas-vencidos">
        <!-- o link novo nasce no job: a recarga logo depois do reenvio ainda
             pode contar o convite como vencido, e a confirmação vale (#1048) -->
        {#if dados.totais.convites_vencidos > 0 && !reenvioLote}
          <p class="text-amber-900 flex-1 min-w-0">
            {dados.totais.convites_vencidos === 1 ? "1 convite com o link vencido" : `${dados.totais.convites_vencidos} convites com o link vencido`}:
            a diretora não entrou em 7 dias. Reenvie para mandar um link novo por e-mail.
          </p>
          <button type="button" class="h-8 px-3 rounded-md bg-amber-700 text-white text-xs disabled:opacity-50"
            disabled={ocupado === "vencidos" || !dados.email_pronto} onclick={reenviarVencidos}>
            Reenviar a {dados.totais.convites_vencidos === 1 ? "esta convidada" : `todas as ${dados.totais.convites_vencidos}`}
          </button>
          {#if !dados.email_pronto}
            <p class="w-full text-xs text-amber-900">O e-mail da plataforma não está configurado: use "Gerar novo link" em cada escola.</p>
          {/if}
        {:else}
          <p class="text-green-800" role="status">
            {reenvioLote.n === 1 ? "1 convite reenviado" : `${reenvioLote.n} convites reenviados`}: os e-mails estão na fila, com um link novo de 7 dias.
          </p>
        {/if}
      </div>
    {/if}

    <div class="flex flex-wrap items-end gap-3">
      <label class="text-xs text-gray-600"><span class="block">Mostrar</span>
        <select bind:value={filtro} class="mt-1 h-9 px-2 rounded-md border border-gray-300 text-sm bg-white">
          {#each FILTROS as [v, r] (v)}<option value={v}>{r}</option>{/each}
        </select></label>
      <p class="text-xs text-gray-500 ml-auto">Mostrando {escolas.length} de {dados.totais.escolas} escola(s)</p>
    </div>

    <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
      <table class="w-full text-sm" aria-label="Contas das escolas da rede">
        <thead class="bg-gray-50 text-xs text-gray-600">
          <tr>
            <th class="text-left px-3 py-2" scope="col">Escola</th>
            <th class="text-left px-3 py-2" scope="col">Situação</th>
            <th class="text-left px-3 py-2" scope="col">Contas</th>
            <th class="text-left px-3 py-2" scope="col">Último acesso</th>
            <th class="px-3 py-2" scope="col"><span class="sr-only">Convidar</span></th>
          </tr>
        </thead>
        <tbody>
          {#each escolas as e (e.cod_inep)}
            <tr class="border-t border-gray-100 align-top">
              <td class="px-3 py-2">
                <p class="font-medium text-gray-900">{e.nome}</p>
                <p class="text-xs text-gray-500">INEP {e.cod_inep}</p>
              </td>
              <td class={`px-3 py-2 ${COR[e.situacao] ?? ""}`}>{e.rotulo}</td>
              <td class="px-3 py-2">
                <ul class="space-y-1">
                  {#each e.contas as c (c.id)}
                    <li class="text-xs" data-testid="conta-escola">
                      <span class="text-gray-900">{c.nome}</span>{#if c.cargo}<span class="text-gray-500"> · {c.cargo}</span>{/if}
                      {#if c.email}<span class="text-gray-500"> · {c.email}</span>{/if}
                      <span class={`block ${COR[c.situacao] ?? ""}`}>{c.rotulo}</span>
                      {#if c.situacao === "convite_pendente"}
                        <span class="block text-gray-600" data-testid="conta-convite-email">
                          {#if reenviado === c.id || (reenvioLote && c.convite_vencido)}E-mail do convite na fila.
                          {:else if c.convite_email_falhou}<span class="text-red-800">O e-mail do convite falhou.</span>
                          {:else if c.convite_email_em}Convite enviado por e-mail em {dataHora(c.convite_email_em)}.
                          {/if}
                          {#if c.convite_vencido && reenviado !== c.id && !reenvioLote}
                            <span class="block text-amber-800 font-semibold" data-testid="conta-convite-vencido">
                              {c.convite_expira_em ? `O link venceu em ${dia(c.convite_expira_em)}.` : "Sem link válido."}
                            </span>
                          {/if}
                        </span>
                      {/if}
                      <span class="flex flex-wrap gap-2">
                        {#if c.situacao === "a_confirmar" || c.situacao === "recusada"}
                          <button type="button" class="underline text-green-800 disabled:opacity-50" disabled={ocupado === c.id}
                            onclick={() => decidir(c, "confirmada")}>Confirmar</button>
                        {/if}
                        {#if c.situacao === "a_confirmar" || c.situacao === "confirmada"}
                          <button type="button" class="underline text-red-800 disabled:opacity-50" disabled={ocupado === c.id}
                            onclick={() => decidir(c, "recusada")}>{c.situacao === "confirmada" ? "Retirar a confirmação" : "Recusar"}</button>
                        {/if}
                        {#if c.situacao === "convite_pendente"}
                          <button type="button" class="underline text-blue-800 disabled:opacity-50" disabled={ocupado === c.id}
                            onclick={() => reenviarEmail(c)}>Reenviar por e-mail</button>
                          <button type="button" class="underline text-blue-800 disabled:opacity-50" disabled={ocupado === c.id}
                            onclick={() => novoLink(e, c)}>Gerar novo link</button>
                        {/if}
                      </span>
                    </li>
                  {:else}
                    <li class="text-xs text-gray-500">Nenhuma conta.</li>
                  {/each}
                </ul>
              </td>
              <td class="px-3 py-2 text-xs text-gray-600">{dataHora(e.ultimo_acesso_em) || "—"}</td>
              <td class="px-3 py-2 text-right">
                <button type="button" class="text-xs underline text-blue-700" aria-expanded={convidando === e.cod_inep}
                  onclick={() => abrirConvite(e)}>Convidar a diretora</button>
              </td>
            </tr>
            {#if convidando === e.cod_inep}
              <tr class="bg-gray-50"><td colspan="5" class="px-3 py-3">
                <form class="flex flex-wrap items-end gap-2" onsubmit={(ev) => { ev.preventDefault(); convidar(e); }}
                  aria-label={`Convidar a diretora de ${e.nome}`}>
                  <label class="text-xs text-gray-600"><span class="block">Nome</span>
                    <input bind:value={form.nome} required minlength="3" maxlength="120" class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <label class="text-xs text-gray-600"><span class="block">E-mail</span>
                    <input type="email" bind:value={form.email} required class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <label class="text-xs text-gray-600"><span class="block">Cargo</span>
                    <input bind:value={form.cargo} maxlength="80" class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
                  <button type="submit" disabled={ocupado === e.cod_inep}
                    class="h-8 px-3 rounded-md bg-blue-600 text-white text-xs disabled:opacity-50">Gerar o convite</button>
                </form>
              </td></tr>
            {/if}
          {:else}
            <tr><td colspan="5" class="px-3 py-4 text-center text-gray-500">Nenhuma escola neste filtro.</td></tr>
          {/each}
        </tbody>
      </table>
    </div>
  {:else if !erro}
    <p class="text-sm text-gray-500" role="status">Carregando as contas das escolas…</p>
  {/if}
</section>
