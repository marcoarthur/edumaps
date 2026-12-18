<script>
  // src/features/gestor/components/mural/MuralContadorCard.svelte
  //
  // #955 (épico #962): o contador do Mural Público no painel do gestor:
  // quantos itens a escola publicou e quantos poderia publicar. Só para o
  // gestor da própria escola (401/403 ou erro: o cartão não aparece).
  // #957 (MP-07): as contestações das parcerias. O gestor lê o texto e
  // responde; a resposta é pública (passa pelo filtro de dados pessoais).
  import { onMount } from "svelte";
  import { getMuralPainel, getContestacoes, responderContestacao } from "../../api/gestorMuralApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let c = $state(null);
  let pendentes = $state(0);
  let lista = $state(null);
  let respostas = $state({});
  let ocupado = $state(false);
  // #961: suspenso pela secretaria ou no período eleitoral
  let foraDoAr = $state(null);
  // #984 (PE-02): as imagens fora do ar e os pedidos na fila de imagens revisadas
  let imagens = $state({ fora_do_ar: 0, na_fila: 0 });
  const irPara = (id) => document.querySelector(`[data-testid="${id}"]`)?.scrollIntoView({ behavior: "smooth", block: "start" });

  const fmtData = (v) => (v ? v.split("-").reverse().join("/") : "");

  async function carregar() {
    try {
      const r = await getMuralPainel(inep);
      c = r.contador;
      pendentes = r.contestacoes_pendentes ?? 0;
      foraDoAr = r.fora_do_ar ?? null;
      imagens = r.imagens_pendentes ?? { fora_do_ar: 0, na_fila: 0 };
    } catch {
      c = null;
    }
  }
  onMount(carregar);

  async function abrirContestacoes() {
    try {
      lista = (await getContestacoes(inep)).contestacoes ?? [];
    } catch {
      addToast("Não foi possível abrir as contestações.", "error");
    }
  }

  async function responder(ct) {
    ocupado = true;
    try {
      await responderContestacao(inep, ct.id, respostas[ct.id] ?? "");
      addToast("Resposta publicada no Mural.", "success");
      await Promise.all([abrirContestacoes(), carregar()]);
    } catch (e) {
      addToast(e instanceof ApiError ? e.data?.error ?? "Não foi possível responder." : "Não foi possível responder.", "error");
    } finally {
      ocupado = false;
    }
  }
</script>

{#if c}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" data-testid="mural-contador">
    <div class="flex flex-wrap items-center justify-between gap-2">
      <div>
        <h2 class="text-sm font-semibold text-gray-900">Mural Público da escola</h2>
        <p class="text-sm text-gray-700">
          <strong>{c.publicados}</strong> publicado(s) de <strong>{c.publicaveis}</strong> que a escola poderia publicar.
        </p>
        <p class="text-xs text-gray-500">Publicar é voluntário. Publique pela tela de cada plano, documento ou relação.</p>
      </div>
      <div class="flex gap-2">
        <a href={`/mural/${inep}`} class="px-3 py-1.5 rounded-md bg-gray-100 text-gray-800 text-xs font-semibold hover:bg-gray-200">Ver o Mural</a>
        <a href="/gestor/planos" class="px-3 py-1.5 rounded-md bg-emerald-600 text-white text-xs font-semibold hover:bg-emerald-700">Ver os planos</a>
      </div>
    </div>

    {#if foraDoAr}
      <p class="text-xs rounded-md bg-amber-50 border border-amber-200 text-amber-900 p-2" role="status" data-testid="mural-fora-do-ar">
        {foraDoAr.texto} Você pode continuar preparando as publicações: elas voltam ao ar quando a secretaria liberar.
      </p>
    {/if}

    {#if imagens.fora_do_ar || imagens.na_fila}
      <div class="rounded-md border border-amber-200 bg-amber-50 p-3 text-sm text-amber-900 space-y-1" role="status" data-testid="mural-imagens-pendentes">
        {#if imagens.fora_do_ar}
          <p><strong>{imagens.fora_do_ar}</strong> {imagens.fora_do_ar === 1 ? "imagem está fora do ar" : "imagens estão fora do ar"} por pedido de retirada ou pela secretaria. Revise: reponha ou apague.</p>
        {/if}
        {#if imagens.na_fila}
          <p><strong>{imagens.na_fila}</strong> {imagens.na_fila === 1 ? "imagem já revisada recebeu um pedido novo. Ela segue" : "imagens já revisadas receberam um pedido novo. Elas seguem"} no ar; confira o motivo e mantenha ou apague.</p>
        {/if}
        <div class="flex gap-3 text-xs">
          <button type="button" class="underline" onclick={() => irPara("mural-identidade")}>Ver a foto da escola</button>
          <button type="button" class="underline" onclick={() => irPara("mural-galeria")}>Ver a galeria</button>
        </div>
      </div>
    {/if}

    {#if pendentes > 0 || lista}
      <div class="rounded-md border border-amber-200 bg-amber-50 p-3 space-y-2" data-testid="mural-contestacoes">
        <div class="flex items-center justify-between gap-2">
          <p class="text-sm text-amber-900"><strong>{pendentes}</strong> contestação(ões) sem resposta.</p>
          {#if !lista}<button type="button" onclick={abrirContestacoes} class="px-2.5 py-1 rounded-md bg-white border border-amber-300 text-amber-900 text-xs font-semibold hover:bg-amber-100">Ver e responder</button>{/if}
        </div>
        {#if lista}
          <ul class="space-y-2">
            {#each lista as ct (ct.id)}
              <li class="rounded-md bg-white border border-amber-100 p-2 text-xs space-y-1">
                <p class="text-gray-500">{ct.titulo} · {fmtData(ct.em)}{#if !ct.resposta} · responder até {fmtData(ct.prazo)}{/if}</p>
                <p class="text-gray-800">"{ct.texto}"</p>
                {#if ct.resposta}
                  <p class="text-emerald-800">Sua resposta ({fmtData(ct.respondida_em)}): {ct.resposta}</p>
                {:else}
                  <label class="block text-gray-600"><span class="block">Resposta (pública, sem dado pessoal)</span>
                    <textarea bind:value={respostas[ct.id]} maxlength="1000" rows="2" class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
                  <button type="button" disabled={ocupado} onclick={() => responder(ct)} class="px-2.5 py-1 rounded-md bg-emerald-600 text-white font-semibold hover:bg-emerald-700 disabled:opacity-50">Publicar a resposta</button>
                {/if}
              </li>
            {/each}
          </ul>
        {/if}
      </div>
    {/if}
  </section>
{/if}
