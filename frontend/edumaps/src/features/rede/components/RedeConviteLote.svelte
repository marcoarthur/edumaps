<!-- src/features/rede/components/RedeConviteLote.svelte -->
<script>
  // #1042 (OE-01): convidar várias escolas de uma vez. A secretaria cola as
  // linhas da planilha (INEP, nome, e-mail e, opcional, cargo); a prévia diz,
  // por linha, o que convida e por que fica de fora; o convite cria as contas
  // confirmadas e manda o e-mail com o link. A lista não fica guardada.
  import { postRedeConvitesPrevia, postRedeConvites } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";

  /** @type {{ onconvidou?: () => void }} */
  let { onconvidou } = $props();

  let aberta = $state(false);
  let texto = $state("");
  let previa = $state(null);
  let resultado = $state(null);
  let erro = $state(null);
  let ocupado = $state(false);

  const tabela = $derived(resultado ?? previa);
  const ROTULO = { convidar: "Convida", convidada: "Convidada: e-mail na fila", fora: "Fica de fora" };
  const COR = { convidar: "text-green-800", convidada: "text-green-800", fora: "text-amber-800" };

  async function conferir() {
    ocupado = true;
    erro = null;
    resultado = null;
    try {
      previa = await postRedeConvitesPrevia(texto);
    } catch (err) {
      previa = null;
      erro = err instanceof ApiError ? err.message : "Não foi possível conferir a lista.";
    } finally {
      ocupado = false;
    }
  }

  async function convidar() {
    ocupado = true;
    erro = null;
    try {
      resultado = await postRedeConvites(texto);
      previa = null;
      texto = "";
      onconvidou?.();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível convidar.";
    } finally {
      ocupado = false;
    }
  }
</script>

<div class="rounded-card border border-gray-200 bg-white" data-testid="rede-convite-lote">
  <button type="button" class="w-full text-left px-3 py-2 text-sm font-semibold text-blue-800" aria-expanded={aberta}
    onclick={() => (aberta = !aberta)}>
    {aberta ? "▾" : "▸"} Convidar várias escolas de uma vez
  </button>
  {#if aberta}
    <div class="px-3 pb-3 space-y-2">
      <p class="text-sm text-gray-700">
        Cole as linhas da sua planilha: <strong>INEP, nome e e-mail</strong> da diretora e, se quiser, o cargo, uma escola por linha
        (copiadas da planilha ou separadas por ponto e vírgula). Cada diretora recebe por e-mail um link para criar a senha, e a conta
        já nasce confirmada pela rede. A lista não fica guardada no EduMaps.
      </p>
      <label class="block text-xs text-gray-600" for="convite-lote-texto">As escolas (até 500 linhas)</label>
      <textarea id="convite-lote-texto" bind:value={texto} rows="6" data-testid="convite-lote-texto"
        placeholder={"12345678;Maria da Silva;maria@exemplo.gov.br;Diretora"}
        class="w-full px-2 py-1 rounded-md border border-gray-300 text-sm font-mono"></textarea>
      <div class="flex flex-wrap gap-2">
        <button type="button" class="h-8 px-3 rounded-md border border-blue-600 text-blue-700 text-xs disabled:opacity-50"
          disabled={ocupado || !texto.trim()} onclick={conferir}>Conferir a lista</button>
        {#if previa && previa.totais.convidar > 0}
          <button type="button" class="h-8 px-3 rounded-md bg-blue-600 text-white text-xs disabled:opacity-50" data-testid="convite-lote-convidar"
            disabled={ocupado || !previa.email_pronto} onclick={convidar}>
            Convidar {previa.totais.convidar} {previa.totais.convidar === 1 ? "escola" : "escolas"}
          </button>
        {/if}
      </div>
      {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}
      {#if previa && !previa.email_pronto}
        <p class="text-sm text-amber-900 bg-amber-50 border border-amber-200 rounded px-3 py-2" role="note" data-testid="convite-lote-sem-email">
          O e-mail da plataforma não está configurado, então os convites não teriam como chegar. Peça à administração do EduMaps;
          enquanto isso, use "Convidar a diretora" em cada escola, que gera o link para você enviar.
        </p>
      {/if}
      {#if tabela}
        <p class="text-sm text-gray-800" data-testid="convite-lote-resumo">
          {#if resultado}
            {resultado.totais.convidadas} {resultado.totais.convidadas === 1 ? "escola convidada" : "escolas convidadas"}: os e-mails estão na fila e a
            lista abaixo mostra quando saírem. {resultado.totais.fora} {resultado.totais.fora === 1 ? "linha ficou" : "linhas ficaram"} de fora.
          {:else}
            {previa.totais.convidar} de {previa.totais.linhas} {previa.totais.linhas === 1 ? "linha será convidada" : "linhas serão convidadas"};
            {previa.totais.fora} {previa.totais.fora === 1 ? "fica" : "ficam"} de fora.{#if previa.cabecalho_ignorado} A primeira linha parecia um cabeçalho e foi ignorada.{/if}
          {/if}
        </p>
        <div class="overflow-x-auto">
          <table class="w-full text-xs" aria-label="As linhas da lista">
            <thead class="bg-gray-50 text-gray-600">
              <tr><th class="text-left px-2 py-1" scope="col">Linha</th><th class="text-left px-2 py-1" scope="col">Escola</th>
                <th class="text-left px-2 py-1" scope="col">Nome e e-mail</th><th class="text-left px-2 py-1" scope="col">Situação</th></tr>
            </thead>
            <tbody>
              {#each tabela.linhas as l (l.linha)}
                <tr class="border-t border-gray-100 align-top" data-testid="convite-lote-linha">
                  <td class="px-2 py-1 text-gray-500">{l.linha}</td>
                  <td class="px-2 py-1">{l.escola ?? "—"}<span class="block text-gray-500">INEP {l.cod_inep || "—"}</span></td>
                  <td class="px-2 py-1">{l.nome || "—"}<span class="block text-gray-500">{l.email || "—"}</span></td>
                  <td class={`px-2 py-1 ${COR[l.situacao] ?? ""}`}>{ROTULO[l.situacao]}{#if l.rotulo}<span class="block text-gray-700">{l.rotulo}</span>{/if}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
    </div>
  {/if}
</div>
