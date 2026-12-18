<script>
  // src/features/gestor/components/mural/MuralGaleriaCard.svelte
  //
  // #981 (rodada PZ): a galeria de imagens da escola no Mural, no painel do
  // gestor. Até 12 imagens, sem pessoa identificável (PZ-01, PZ-02), com a
  // declaração a cada envio e o texto alternativo (PZ-10). Cada imagem pode
  // ser ligada a uma ação, meta, parceria ou PDDE publicados e aparece nela,
  // com a data da foto (PZ-06): a imagem como evidência, não vitrine. A ordem é
  // da escola. O pedido de retirada funciona como na foto da escola (#980).
  // A secretaria pode desligar a galeria (PZ-05): sai do ar, nada é apagado.
  // Só para o gestor da própria escola (erro: o cartão não aparece).
  import { onMount, onDestroy } from "svelte";
  import {
    getMuralIdentidade, enviarMuralGaleria, editarMuralImagem, ordenarMuralGaleria,
    baixarMuralImagem, reporMuralImagem, apagarMuralImagem,
  } from "../../api/gestorMuralApi.js";
  import { reduzirImagem } from "./reduzirImagem.js";
  import { ApiError } from "@/shared/api/client.js";
  import { addToast } from "@/shared/stores/toastStore.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let d = $state(null);
  let ocupado = $state(false);
  let urls = $state({});        // id da imagem → URL do blob (a miniatura)
  let novo = $state(null);      // a foto escolhida, já reduzida
  let alt = $state("");
  let dataFoto = $state("");
  let entrada = $state("");
  let declaracao = $state(false);
  let erroFoto = $state(null);
  let editando = $state(null);  // { id, entrada, data }
  let formAberto = $state(null); // null: aberto só com a galeria vazia

  const fmtData = (v) => (v ? v.split("-").reverse().join("/") : "");
  const kb = (n) => `${Math.round(n / 1024)} KB`;
  const msg = (e, padrao) => (e instanceof ApiError ? e.data?.error ?? e.message ?? padrao : e?.message ?? padrao);
  const hoje = new Date().toISOString().slice(0, 10);

  function revogarTodas() {
    Object.values(urls).forEach((u) => URL.revokeObjectURL(u));
    if (novo?.url) URL.revokeObjectURL(novo.url);
  }
  onDestroy(revogarTodas);

  async function aplicar(r) {
    d = r;
    const ids = new Set((r.galeria ?? []).map((g) => g.id));
    const nova = {};
    for (const [id, u] of Object.entries(urls)) {
      if (ids.has(Number(id))) nova[id] = u;
      else URL.revokeObjectURL(u);
    }
    for (const g of r.galeria ?? []) {
      if (nova[g.id]) continue;
      try {
        nova[g.id] = URL.createObjectURL((await baixarMuralImagem(inep, g.id)).blob);
      } catch {
        /* sem miniatura */
      }
    }
    urls = nova;
  }

  async function carregar() {
    try {
      await aplicar(await getMuralIdentidade(inep));
    } catch {
      d = null;
    }
  }
  onMount(carregar);

  const galeria = $derived(d?.galeria ?? []);
  const cheia = $derived(d && galeria.length >= d.limite_galeria);
  const entradas = $derived(d?.entradas_ligaveis ?? []);
  const entradaDe = (id) => entradas.find((e) => e.id === id);
  const ehPdde = (id) => entradaDe(Number(id))?.tipo === "pdde";
  const altOk = $derived(d && alt.trim().length >= d.regras.alt_min && alt.trim().length <= d.regras.alt_max);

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

  async function publicar() {
    ocupado = true;
    try {
      const r = await enviarMuralGaleria(inep, {
        blob: novo.blob, nome: "galeria.jpg", texto_alt: alt.trim(), declaracao,
        entrada_id: entrada ? Number(entrada) : null, data_foto: dataFoto || null,
      });
      URL.revokeObjectURL(novo.url);
      novo = null;
      alt = "";
      dataFoto = "";
      entrada = "";
      declaracao = false;
      formAberto = false;
      await aplicar(r);
      addToast("A imagem está na galeria do Mural.", "success");
    } catch (e) {
      erroFoto = msg(e, "Não foi possível publicar a imagem.");
    } finally {
      ocupado = false;
    }
  }

  async function agir(fn, ok) {
    ocupado = true;
    try {
      await aplicar(await fn());
      if (ok) addToast(ok, "success");
      return true;
    } catch (e) {
      addToast(msg(e, "Não foi possível salvar."), "error");
      return false;
    } finally {
      ocupado = false;
    }
  }

  function mover(i, delta) {
    const ids = galeria.map((g) => g.id);
    const j = i + delta;
    if (j < 0 || j >= ids.length) return;
    [ids[i], ids[j]] = [ids[j], ids[i]];
    agir(() => ordenarMuralGaleria(inep, ids));
  }

  async function salvarEdicao() {
    const e = editando;
    const ok = await agir(
      () => editarMuralImagem(inep, e.id, { entrada_id: e.entrada ? Number(e.entrada) : null, data_foto: e.data || "" }),
      "Imagem atualizada.",
    );
    if (ok) editando = null;
  }
</script>

{#if d}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" data-testid="mural-galeria">
    <div>
      <h2 class="text-sm font-semibold text-gray-900">A galeria da escola no Mural</h2>
      <p class="text-xs text-gray-500">
        Até {d.limite_galeria} imagens dos espaços, das obras, da horta. Ligue a imagem a uma ação, meta, parceria ou ao PDDE publicados:
        ela aparece junto, como registro do que foi feito.
      </p>
    </div>

    {#if !d.galeria_permitida}
      <p class="text-xs rounded-md bg-gray-50 border border-gray-200 text-gray-700 p-2" role="status" data-testid="mural-galeria-desligada">
        A secretaria de educação não permite a galeria no Mural das escolas da rede. As imagens ficam guardadas, fora do ar.
      </p>
    {/if}

    {#if galeria.length}
      <ol class="space-y-2" data-testid="mural-galeria-lista">
        {#each galeria as g, i (g.id)}
          <li class="text-xs rounded-md border p-2 flex flex-wrap gap-3 items-start {g.retirada ? 'border-amber-300 bg-amber-50' : 'border-gray-200'}"
            data-testid="mural-galeria-item">
            {#if urls[g.id]}<img src={urls[g.id]} alt={g.texto_alt} class="w-28 h-20 object-cover rounded border border-gray-200" />{/if}
            <div class="flex-1 min-w-48 space-y-1">
              <p class="text-gray-800">"{g.texto_alt}"{g.data_foto ? ` · foto de ${fmtData(g.data_foto)}` : ""}</p>
              <p class="text-gray-600" data-testid="mural-galeria-ligacao">
                {#if g.entrada_id && entradaDe(g.entrada_id)}
                  Aparece em: {entradaDe(g.entrada_id).rotulo}, "{entradaDe(g.entrada_id).titulo}"
                {:else if g.entrada_id}
                  Ligada a uma publicação que saiu do Mural: a imagem está fora do ar até a publicação voltar.
                {:else}
                  Na galeria da página.
                {/if}
              </p>
              {#if !g.retirada && (g.pedidos ?? []).some((p) => p.aberto)}
                <!-- #984 (PE-01): a revisada fica no ar; o pedido novo vai à fila -->
                <div class="text-amber-900 space-y-1" role="status" data-testid="mural-galeria-fila">
                  <p>Você já revisou esta imagem, e ela segue no ar. Pedido novo de retirada:</p>
                  <ul class="list-disc pl-4">
                    {#each g.pedidos.filter((p) => p.aberto) as p (p.id)}<li>"{p.motivo}"</li>{/each}
                  </ul>
                  <button type="button" disabled={ocupado} onclick={() => agir(() => reporMuralImagem(inep, g.id), "A imagem segue no ar.")}
                    class="px-2 py-0.5 rounded-md bg-white border border-amber-300 font-semibold">Manter a imagem</button>
                </div>
              {/if}
              {#if g.retirada?.por === "rede"}
                <p class="text-red-900" role="status">A secretaria retirou esta imagem em {fmtData(g.retirada.em)}: {g.retirada.motivo}. Só ela pode repor.</p>
              {:else if g.retirada}
                <div class="text-amber-900 space-y-1" role="status" data-testid="mural-galeria-retirada">
                  <p>Alguém pediu a retirada em {fmtData(g.retirada.em)}, e a imagem saiu do ar:</p>
                  <ul class="list-disc pl-4">
                    {#each (g.pedidos ?? []).filter((p) => p.aberto) as p (p.id)}<li>"{p.motivo}"</li>{/each}
                  </ul>
                  <button type="button" disabled={ocupado} onclick={() => agir(() => reporMuralImagem(inep, g.id), "A imagem voltou ao ar.")}
                    class="px-2 py-0.5 rounded-md bg-white border border-amber-300 font-semibold">Repor a imagem</button>
                </div>
              {/if}

              {#if editando?.id === g.id}
                <div class="flex flex-wrap gap-2 items-end" data-testid="mural-galeria-editar">
                  <label><span class="block text-gray-700">Publicação</span>
                    <select bind:value={editando.entrada} class="h-7 px-1 rounded border border-gray-300">
                      <option value="">Nenhuma (galeria da página)</option>
                      {#each entradas as e (e.id)}<option value={String(e.id)}>{e.rotulo}: {e.titulo}</option>{/each}
                    </select></label>
                  <label><span class="block text-gray-700">Data da foto</span>
                    <input type="date" bind:value={editando.data} max={hoje} class="h-7 px-1 rounded border border-gray-300" /></label>
                  <button type="button" disabled={ocupado} onclick={salvarEdicao} class="px-2 py-1 rounded-md bg-gray-800 text-white">Salvar</button>
                  <button type="button" onclick={() => (editando = null)} class="px-2 py-1 rounded-md border border-gray-300">Cancelar</button>
                </div>
                {#if ehPdde(editando.entrada)}<p class="text-amber-800">{d.aviso_pdde}</p>{/if}
              {/if}

              <div class="flex flex-wrap gap-3">
                <button type="button" class="underline" disabled={ocupado || i === 0} onclick={() => mover(i, -1)}
                  aria-label={`Subir "${g.texto_alt}"`}>↑ Subir</button>
                <button type="button" class="underline" disabled={ocupado || i === galeria.length - 1} onclick={() => mover(i, 1)}
                  aria-label={`Descer "${g.texto_alt}"`}>↓ Descer</button>
                <button type="button" class="underline" onclick={() => (editando = { id: g.id, entrada: g.entrada_id ? String(g.entrada_id) : "", data: g.data_foto ?? "" })}
                  data-testid="mural-galeria-ligar">Ligar a uma publicação / data</button>
                <button type="button" class="underline text-red-700" disabled={ocupado}
                  onclick={() => agir(() => apagarMuralImagem(inep, g.id), "A imagem foi apagada.")}>Apagar</button>
              </div>
            </div>
          </li>
        {/each}
      </ol>
    {/if}

    {#if d.galeria_permitida}
      {#if cheia}
        <p class="text-xs text-gray-600" data-testid="mural-galeria-cheia">A galeria tem {d.limite_galeria} imagens, o máximo. Apague uma para enviar outra.</p>
      {:else}
        <details class="text-xs rounded-md border border-gray-200 p-2" open={formAberto ?? !galeria.length}
          ontoggle={(ev) => (formAberto = ev.currentTarget.open)} data-testid="mural-galeria-form">
          <summary class="cursor-pointer font-medium text-gray-800">Pôr uma imagem na galeria ({galeria.length} de {d.limite_galeria})</summary>
          <div class="mt-2 space-y-2">
            <p class="rounded-md bg-blue-50 border border-blue-200 text-blue-900 p-2" data-testid="mural-galeria-regra">
              <strong>Sem pessoas identificáveis</strong> (alunos, professores, a direção, autoridades), nem nomes, símbolos ou slogans de gestão.
              Mostre os espaços, a obra pronta, a horta, o mural pintado. Foto com alunos fica nas redes sociais da escola.
            </p>
            <label class="inline-flex items-center gap-2 cursor-pointer" data-testid="mural-galeria-escolher">
              <span class="px-3 py-1.5 rounded-md bg-white border border-gray-300 font-semibold text-gray-800 hover:bg-gray-50">Escolher a imagem</span>
              <span class="text-gray-500">{novo ? "Imagem escolhida" : "Nenhuma imagem escolhida"}</span>
              <input type="file" accept="image/*" onchange={escolher} data-testid="mural-galeria-arquivo" class="sr-only" />
            </label>
            {#if novo}
              <div class="flex gap-2 items-center">
                <img src={novo.url} alt="Prévia da imagem reduzida" class="w-32 h-20 object-cover rounded border border-gray-200" />
                <p class="text-gray-600">Reduzida para {novo.largura}×{novo.altura}, {kb(novo.blob.size)} (era {kb(novo.original)}), sem a localização do celular.</p>
              </div>
            {/if}
            {#if erroFoto}<p class="text-red-700" role="alert">{erroFoto}</p>{/if}
            <label class="block"><span class="block text-gray-700">
              Descreva a imagem para quem não a vê ({d.regras.alt_min} a {d.regras.alt_max} caracteres, sem nomes nem autoridades)</span>
              <textarea bind:value={alt} rows="2" maxlength={d.regras.alt_max} data-testid="mural-galeria-alt"
                placeholder="Ex.: Canteiros da horta, com as mudas de alface e a cerca de bambu."
                class="mt-0.5 w-full px-2 py-1 rounded-md border border-gray-300 text-sm"></textarea></label>
            <div class="flex flex-wrap gap-3">
              <label><span class="block text-gray-700">Ligar a uma publicação (opcional)</span>
                <select bind:value={entrada} data-testid="mural-galeria-entrada" class="h-8 px-1 rounded border border-gray-300 text-sm">
                  <option value="">Nenhuma (galeria da página)</option>
                  {#each entradas as e (e.id)}<option value={String(e.id)}>{e.rotulo}: {e.titulo}</option>{/each}
                </select></label>
              <label><span class="block text-gray-700">Data da foto (opcional)</span>
                <input type="date" bind:value={dataFoto} max={hoje} data-testid="mural-galeria-data" class="h-8 px-1 rounded border border-gray-300 text-sm" /></label>
            </div>
            {#if !entradas.length}<p class="text-gray-500">Para ligar a imagem, publique antes uma ação, meta, parceria ou o PDDE no Mural.</p>{/if}
            {#if ehPdde(entrada)}<p class="text-amber-800" data-testid="mural-galeria-aviso-pdde">{d.aviso_pdde}</p>{/if}
            <label class="flex items-start gap-2">
              <input type="checkbox" bind:checked={declaracao} data-testid="mural-galeria-declaracao" class="mt-0.5" />
              <span class="text-gray-800">{d.regras.declaracao}</span>
            </label>
            <button type="button" disabled={ocupado || !novo || !altOk || !declaracao} onclick={publicar} data-testid="mural-galeria-publicar"
              class="px-3 py-1.5 rounded-md bg-emerald-600 text-white font-semibold hover:bg-emerald-700 disabled:opacity-40">Publicar na galeria</button>
          </div>
        </details>
      {/if}
    {/if}
  </section>
{/if}
