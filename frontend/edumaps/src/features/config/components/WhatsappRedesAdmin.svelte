<!--
  O WhatsApp das redes no Painel de Configuração (#1032, fase 2), exibido ao
  selecionar uma folha canais.whatsapp_rede.*: as redes que cadastraram a
  conta da Meta, se estão ligadas, e Suspender (motivo obrigatório) /
  Reativar. A conta e o pagamento são da rede; o admin só segura o envio.
-->
<script>
  import { onMount } from "svelte";
  import { getWhatsappRedesAdmin, suspenderWhatsappRede, reativarWhatsappRede } from "../api/configApi.js";
  import ConfirmDialog from "@/shared/ui/components/ConfirmDialog.svelte";

  const MOTIVO_MAX = 500;
  const DEP = { 1: "federal", 2: "estadual", 3: "municipal", 4: "privada" };

  let dados = $state(null);
  let carregando = $state(true);
  let erro = $state(null);
  let mensagem = $state(null);
  let dialogo = $state(null); // { acao, rede }
  let motivo = $state("");
  let ocupado = $state(false);
  let erroDialogo = $state(null);

  const nome = (r) => `Rede ${DEP[r.tp_dependencia] ?? r.tp_dependencia} de ${r.municipio ?? r.co_municipio}${r.uf ? `/${r.uf}` : ""}`;

  async function carregar() {
    erro = null;
    try {
      dados = await getWhatsappRedesAdmin();
    } catch (err) {
      erro = err?.message ?? "Não foi possível carregar as redes.";
    } finally {
      carregando = false;
    }
  }

  function abrir(acao, rede) {
    dialogo = { acao, rede };
    motivo = "";
    erroDialogo = null;
    mensagem = null;
  }

  async function confirmar() {
    const { acao, rede } = dialogo;
    if (acao === "suspender" && !motivo.trim()) {
      erroDialogo = "Informe o motivo da suspensão.";
      return;
    }
    ocupado = true;
    try {
      if (acao === "suspender") await suspenderWhatsappRede(rede.tp_dependencia, rede.co_municipio, motivo.trim());
      else await reativarWhatsappRede(rede.tp_dependencia, rede.co_municipio);
      mensagem = acao === "suspender"
        ? `O WhatsApp da ${nome(rede)} foi suspenso. As escolas param de enviar por ele.`
        : `O WhatsApp da ${nome(rede)} foi reativado. A rede precisa ligar de novo.`;
      dialogo = null;
      await carregar();
    } catch (err) {
      erroDialogo = err?.message ?? "Não foi possível concluir.";
    } finally {
      ocupado = false;
    }
  }

  onMount(carregar);
</script>

<section class="mt-6 pt-4 border-t border-gray-100" aria-labelledby="wa-redes-admin" data-testid="wa-redes-admin">
  <h3 id="wa-redes-admin" class="font-semibold text-gray-800">O WhatsApp das redes</h3>
  {#if carregando}
    <p class="text-sm text-gray-500 mt-2">Carregando…</p>
  {:else if erro}
    <p class="text-sm text-red-600 mt-2" role="alert">{erro}</p>
  {:else if dados}
    {#if mensagem}<p class="text-sm text-green-800 mt-2" role="status">{mensagem}</p>{/if}
    {#if !dados.redes.length}
      <p class="text-sm text-gray-600 mt-2">Nenhuma rede cadastrou a conta do WhatsApp.</p>
    {:else}
      <ul class="mt-2 divide-y divide-gray-100 text-sm">
        {#each dados.redes as r (`${r.tp_dependencia}:${r.co_municipio}`)}
          <li class="py-2 flex flex-wrap items-center gap-x-3 gap-y-1" data-testid="wa-rede">
            <span class="font-medium text-gray-800">{nome(r)}</span>
            <span class="text-gray-600">{r.numero_exibicao ?? "número ainda não testado"}</span>
            <span class="text-gray-700">
              {#if r.suspenso_em}suspensa: {r.suspenso_motivo}{:else if r.ligado}ligada{:else}desligada pela rede{/if}
            </span>
            <span class="grow"></span>
            {#if r.suspenso_em}
              <button type="button" class="text-xs text-indigo-700 hover:underline" onclick={() => abrir("reativar", r)}>Reativar</button>
            {:else}
              <button type="button" class="text-xs text-red-700 hover:underline" onclick={() => abrir("suspender", r)}>Suspender</button>
            {/if}
          </li>
        {/each}
      </ul>
    {/if}
  {/if}
</section>

{#if dialogo?.acao === "suspender"}
  <ConfirmDialog
    titulo="Suspender o WhatsApp da rede"
    descricao={`As escolas da ${nome(dialogo.rede)} param de enviar pelo WhatsApp, e os envios em andamento esperam a reativação.`}
    confirmarRotulo="Suspender"
    perigo
    {ocupado}
    erro={erroDialogo}
    onConfirmar={confirmar}
    onCancelar={() => (dialogo = null)}
    testid="suspender-wa-rede-dialog"
  >
    <label class="block text-sm text-gray-700">
      Motivo (obrigatório)
      <textarea bind:value={motivo} rows="3" maxlength={MOTIVO_MAX} required aria-required="true"
                class="mt-1 w-full px-3 py-2 rounded-md border border-gray-300 text-sm"></textarea>
    </label>
  </ConfirmDialog>
{:else if dialogo?.acao === "reativar"}
  <ConfirmDialog
    titulo="Reativar o WhatsApp da rede"
    descricao={`A ${nome(dialogo.rede)} volta a poder ligar o WhatsApp para as escolas.`}
    confirmarRotulo="Reativar"
    {ocupado}
    erro={erroDialogo}
    onConfirmar={confirmar}
    onCancelar={() => (dialogo = null)}
    testid="reativar-wa-rede-dialog"
  />
{/if}
