<script>
  // src/features/pedidos/components/PedidoResponder.svelte
  //
  // #1031: a resposta da escola a um pedido da rede: um texto e, quando a
  // rede pede, um documento da escola (um que já está em Documentos ou um
  // arquivo novo, que entra em Documentos).
  import { responderPedido } from "@/features/gestor/api/gestorPedidosApi.js";
  import { uploadDocumento } from "@/features/gestor/api/gestorDocumentosApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { untrack } from "svelte";

  /** @type {{ inep: number|string, pedido: any, documentos: Array<{id:number, nome:string}>, onRespondido: () => void }} */
  let { inep, pedido, documentos = [], onRespondido } = $props();

  // o formulário parte da resposta já dada (e não acompanha mudanças do pedido)
  let resposta = $state(untrack(() => pedido.resposta ?? ""));
  let documentoId = $state(untrack(() => (pedido.documento?.id ? String(pedido.documento.id) : "")));
  let arquivo = $state(null);
  let enviando = $state(false);
  let erro = $state("");
  const exigeDoc = $derived(pedido.espera === "documento");

  async function enviar(ev) {
    ev.preventDefault();
    erro = "";
    if (!resposta.trim()) { erro = "Escreva a resposta."; return; }
    if (exigeDoc && !documentoId && !arquivo) { erro = "A rede pediu um documento: escolha um ou envie um arquivo."; return; }
    enviando = true;
    try {
      let doc = documentoId ? Number(documentoId) : null;
      if (arquivo) doc = (await uploadDocumento(inep, { file: arquivo, tags: ["pedido da rede"] })).documento_id;
      await responderPedido(inep, pedido.id, { resposta: resposta.trim(), documento_id: doc });
      onRespondido?.();
    } catch (e) {
      erro = e instanceof ApiError ? e.message : "Não foi possível enviar a resposta agora.";
    } finally {
      enviando = false;
    }
  }
</script>

<form class="mt-3 space-y-3 max-w-xl print:hidden" onsubmit={enviar} data-testid="pedido-form">
  <label class="block text-sm">
    <span class="font-medium text-tinta">A resposta</span>
    <textarea class="mt-1 w-full rounded border border-gray-300 p-2" rows="3" maxlength="1000" bind:value={resposta} data-testid="pedido-resposta"></textarea>
  </label>
  <fieldset class="space-y-2 text-sm">
    <legend class="font-medium text-tinta">{exigeDoc ? "O documento (pedido pela rede)" : "Um documento (se quiser)"}</legend>
    <label class="block">
      <span class="sr-only">Escolher um documento da escola</span>
      <select class="w-full rounded border border-gray-300 p-2" bind:value={documentoId} disabled={!!arquivo} data-testid="pedido-documento">
        <option value="">Nenhum dos documentos da escola</option>
        {#each documentos as d (d.id)}<option value={String(d.id)}>{d.nome}</option>{/each}
      </select>
    </label>
    <label class="block">
      <span class="text-gray-700">ou enviar um arquivo novo (entra em Documentos):</span>
      <input type="file" class="mt-1 block" accept=".pdf,.docx,.xlsx,.png,.jpg,.jpeg,.txt"
        onchange={(e) => (arquivo = e.currentTarget.files?.[0] ?? null)} data-testid="pedido-arquivo" />
    </label>
  </fieldset>
  {#if erro}<p class="text-sm text-gray-800" role="alert">{erro}</p>{/if}
  <button type="submit" class="rounded bg-acao px-3 py-1.5 text-sm font-medium text-white disabled:opacity-60" disabled={enviando} data-testid="pedido-enviar">
    {enviando ? "Enviando…" : pedido.resposta ? "Responder de novo" : "Enviar a resposta"}
  </button>
</form>
