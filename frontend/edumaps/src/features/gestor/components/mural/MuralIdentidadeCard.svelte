<script>
  // src/features/gestor/components/mural/MuralIdentidadeCard.svelte
  //
  // #980 (rodada PZ): a identidade da escola no Mural, no painel do gestor.
  //   * a foto da escola (a capa): sem pessoa identificável, sem nomes nem
  //     símbolos de gestão (PZ-01, PZ-02), com a declaração a cada envio e o
  //     texto alternativo (PZ-10). O navegador reduz a foto (PZ-04), o que já
  //     apaga o GPS; o servidor confere de novo;
  //   * o pedido de retirada (PZ-08): a escola vê o motivo e repõe ou apaga;
  //     a imagem retirada pela secretaria só a secretaria repõe;
  //   * os links das redes sociais (PZ-03): só links, das redes que a
  //     secretaria permite (PZ-05).
  // Só para o gestor da própria escola (erro: o cartão não aparece).
  import { onMount, onDestroy } from "svelte";
  import {
    getMuralIdentidade, salvarMuralLinks, enviarMuralCapa, baixarMuralImagem,
    reporMuralImagem, apagarMuralImagem,
  } from "../../api/gestorMuralApi.js";
  import { reduzirImagem } from "./reduzirImagem.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let d = $state(null);
  let ocupado = $state(false);
  let urlCapa = $state(null);
  // o envio: a foto reduzida, a prévia, o texto alternativo e a declaração
  let novo = $state(null);
  let alt = $state("");
  let declaracao = $state(false);
  let erroFoto = $state(null);
  let links = $state({});

  const fmtData = (v) => (v ? v.split("-").reverse().join("/") : "");
  const kb = (n) => `${Math.round(n / 1024)} KB`;
  const msg = (e, padrao) => (e instanceof ApiError ? e.data?.error ?? e.message ?? padrao : e?.message ?? padrao);

  function revogar() {
    if (urlCapa) URL.revokeObjectURL(urlCapa);
    if (novo?.url) URL.revokeObjectURL(novo.url);
  }
  onDestroy(revogar);

  async function aplicar(r) {
    d = r;
    links = Object.fromEntries((r.links ?? []).map((l) => [l.rede, l.url]));
    if (urlCapa) URL.revokeObjectURL(urlCapa);
    urlCapa = null;
    if (r.capa) {
      try {
        urlCapa = URL.createObjectURL((await baixarMuralImagem(inep, r.capa.id)).blob);
      } catch {
        urlCapa = null;
      }
    }
  }

  async function carregar() {
    try {
      await aplicar(await getMuralIdentidade(inep));
    } catch {
      d = null;
    }
  }
  onMount(carregar);

  async function escolher(ev) {
    erroFoto = null;
    const arq = ev.currentTarget.files?.[0];
    if (novo?.url) URL.revokeObjectURL(novo.url);
    novo = null;
    if (!arq) return;
    try {
      const r = await reduzirImagem(arq);
      novo = { ...r, url: URL.createObjectURL(r.blob), original: arq.size };
    } catch (e) {
      erroFoto = e.message;
    }
  }

  const altOk = $derived(d && alt.trim().length >= d.regras.alt_min && alt.trim().length <= d.regras.alt_max);

  async function publicarFoto() {
    ocupado = true;
    try {
      const r = await enviarMuralCapa(inep, { blob: novo.blob, nome: "capa.jpg", texto_alt: alt.trim(), declaracao });
      URL.revokeObjectURL(novo.url);
      novo = null;
      alt = "";
      declaracao = false;
      await aplicar(r);
      addToast("A foto da escola está no Mural.", "success");
    } catch (e) {
      erroFoto = msg(e, "Não foi possível publicar a foto.");
    } finally {
      ocupado = false;
    }
  }

  async function agir(fn, ok) {
    ocupado = true;
    try {
      await aplicar(await fn());
      addToast(ok, "success");
    } catch (e) {
      addToast(msg(e, "Não foi possível salvar."), "error");
    } finally {
      ocupado = false;
    }
  }

  const salvarLinks = () =>
    agir(() => salvarMuralLinks(inep, d.redes_permitidas.map((rede) => ({ rede, url: links[rede] ?? "" }))), "Links salvos no Mural.");
  const rotulo = (rede) => d?.redes.find((r) => r.rede === rede)?.rotulo ?? rede;
  const exemplo = (rede) => d?.redes.find((r) => r.rede === rede)?.exemplo ?? "";
</script>

{#if d}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-4" data-testid="mural-identidade">
    <div>
      <h2 class="text-sm font-semibold text-gray-900">A escola no Mural: a foto e as redes sociais</h2>
      <p class="text-xs text-gray-500">A foto aparece no alto do Mural e na prévia do link quando alguém o compartilha no WhatsApp.</p>
    </div>

    <!-- A foto da escola -->
    <div class="space-y-2" data-testid="mural-capa">
      {#if d.capa}
        <div class="flex flex-wrap gap-3 items-start">
          {#if urlCapa}
            <img src={urlCapa} alt={d.capa.texto_alt} class="w-48 h-28 object-cover rounded-md border border-gray-200" />
          {/if}
          <div class="text-xs space-y-1 flex-1 min-w-48">
            <p class="text-gray-700">"{d.capa.texto_alt}" · enviada em {fmtData(d.capa.enviada_em)} · {d.capa.largura}×{d.capa.altura}</p>
            {#if !d.capa.retirada}
              <p class="text-emerald-700 font-medium" data-testid="mural-capa-no-ar">No ar no Mural.{#if d.capa.revisada}{" "}<span class="text-gray-500 font-normal">Revisada em {fmtData(d.capa.revisada.em)}.</span>{/if}</p>
              {#if (d.capa.pedidos ?? []).some((p) => p.aberto)}
                <!-- #984 (PE-01): a revisada fica no ar; o pedido novo vai à fila -->
                <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 p-2 space-y-1" role="status" data-testid="mural-capa-fila">
                  <p>Você já revisou esta foto, e ela segue no ar. Chegou um pedido novo de retirada:</p>
                  <ul class="list-disc pl-4">
                    {#each d.capa.pedidos.filter((p) => p.aberto) as p (p.id)}<li>"{p.motivo}"</li>{/each}
                  </ul>
                  <p>Se a foto mostra uma pessoa identificável, apague. Se não, mantenha.</p>
                  <button type="button" disabled={ocupado} onclick={() => agir(() => reporMuralImagem(inep, d.capa.id), "A foto segue no ar.")}
                    class="px-2.5 py-1 rounded-md bg-white border border-amber-300 font-semibold hover:bg-amber-100">Manter a foto</button>
                </div>
              {/if}
            {:else if d.capa.retirada.por === "rede"}
              <p class="rounded-md bg-red-50 border border-red-200 text-red-900 p-2" role="status" data-testid="mural-capa-retirada">
                A secretaria de educação retirou esta foto em {fmtData(d.capa.retirada.em)}: {d.capa.retirada.motivo}. Só ela pode repor; você pode apagar e enviar outra.
              </p>
            {:else}
              <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 p-2 space-y-1" role="status" data-testid="mural-capa-retirada">
                <p>Alguém pediu a retirada em {fmtData(d.capa.retirada.em)}, e a foto saiu do ar. Confira o motivo:</p>
                <ul class="list-disc pl-4">
                  {#each (d.capa.pedidos ?? []).filter((p) => p.aberto) as p (p.id)}<li>"{p.motivo}"</li>{/each}
                </ul>
                <p>Se a foto mostra uma pessoa identificável, apague. Se não, reponha.</p>
                <button type="button" disabled={ocupado} onclick={() => agir(() => reporMuralImagem(inep, d.capa.id), "A foto voltou ao ar.")}
                  class="px-2.5 py-1 rounded-md bg-white border border-amber-300 font-semibold hover:bg-amber-100">Repor a foto</button>
              </div>
            {/if}
            <button type="button" disabled={ocupado} onclick={() => agir(() => apagarMuralImagem(inep, d.capa.id), "A foto foi apagada.")}
              class="text-red-700 underline">Apagar a foto</button>
          </div>
        </div>
      {/if}

      <details class="text-xs rounded-md border border-gray-200 p-2" open={!d.capa}>
        <summary class="cursor-pointer font-medium text-gray-800">{d.capa ? "Trocar a foto da escola" : "Pôr uma foto da escola"}</summary>
        <div class="mt-2 space-y-2">
          <p class="rounded-md bg-blue-50 border border-blue-200 text-blue-900 p-2" data-testid="mural-capa-regra">
            <strong>A foto não pode mostrar pessoas identificáveis</strong> (alunos, professores, a direção, autoridades), nem nomes, símbolos
            ou slogans de gestão. Mostre a fachada, os espaços, a horta, a obra. Foto com alunos fica nas redes sociais da escola, onde a
            escola colhe a autorização das famílias.
          </p>
          <!-- O botão próprio: o do navegador sai no idioma do sistema ("Choose File"). -->
          <label class="inline-flex items-center gap-2 cursor-pointer" data-testid="mural-capa-escolher">
            <span class="px-3 py-1.5 rounded-md bg-white border border-gray-300 font-semibold text-gray-800 hover:bg-gray-50">Escolher a foto</span>
            <span class="text-gray-500">{novo ? "Foto escolhida" : "Nenhuma foto escolhida"}</span>
            <input type="file" accept="image/*" onchange={escolher} data-testid="mural-capa-arquivo" class="sr-only" />
          </label>
          {#if novo}
            <div class="flex gap-2 items-center">
              <img src={novo.url} alt="Prévia da foto reduzida" class="w-32 h-20 object-cover rounded border border-gray-200" />
              <p class="text-gray-600">Reduzida para {novo.largura}×{novo.altura}, {kb(novo.blob.size)} (era {kb(novo.original)}), sem a localização do celular.</p>
            </div>
          {/if}
          {#if erroFoto}<p class="text-red-700" role="alert">{erroFoto}</p>{/if}
          <label class="block"><span class="block text-gray-700">
            Descreva a foto para quem não a vê ({d.regras.alt_min} a {d.regras.alt_max} caracteres, sem nomes nem autoridades)</span>
            <textarea bind:value={alt} rows="2" maxlength={d.regras.alt_max} data-testid="mural-capa-alt"
              placeholder="Ex.: Fachada da escola, com o portão azul e o jardim da entrada."
              class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
          <label class="flex items-start gap-2">
            <input type="checkbox" bind:checked={declaracao} data-testid="mural-capa-declaracao" class="mt-0.5" />
            <span class="text-gray-800">{d.regras.declaracao}</span>
          </label>
          <button type="button" disabled={ocupado || !novo || !altOk || !declaracao} onclick={publicarFoto} data-testid="mural-capa-publicar"
            class="px-3 py-1.5 rounded-md bg-emerald-600 text-white font-semibold hover:bg-emerald-700 disabled:opacity-40">Publicar a foto no Mural</button>
          <p class="text-gray-500">Qualquer pessoa pode pedir a retirada da foto na página do Mural; ela sai do ar na hora, até você revisar.</p>
        </div>
      </details>
    </div>

    <!-- Os links das redes sociais -->
    <div class="space-y-2" data-testid="mural-links">
      <h3 class="text-xs font-semibold text-gray-800">As redes sociais da escola</h3>
      {#if d.redes_permitidas.length}
        <div class="grid sm:grid-cols-2 gap-2">
          {#each d.redes_permitidas as rede (rede)}
            <label class="block text-xs"><span class="block text-gray-700">{rotulo(rede)}</span>
              <input type="url" bind:value={links[rede]} placeholder={exemplo(rede)} data-testid={`mural-link-${rede}`}
                class="mt-0.5 w-full h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
          {/each}
        </div>
        <p class="text-xs text-gray-500">Só o perfil oficial da escola, nunca um perfil pessoal. O Mural mostra o link, sem o feed. Na página: "{d.aviso_links}"</p>
        <button type="button" disabled={ocupado} onclick={salvarLinks} data-testid="mural-links-salvar"
          class="px-3 py-1.5 rounded-md bg-gray-800 text-white text-xs font-semibold hover:bg-gray-900 disabled:opacity-40">Salvar os links</button>
      {:else}
        <p class="text-xs text-gray-600">A secretaria de educação não permite links de redes sociais no Mural das escolas da rede.</p>
      {/if}
    </div>
  </section>
{/if}
