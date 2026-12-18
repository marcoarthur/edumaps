<!-- src/features/rede/components/RedeFormacoes.svelte -->
<script>
  // #993 (rodada PD, PD-06): a trilha de formação em gestão. A rede cadastra,
  // edita e remove as formações da própria rede, que só as escolas dela veem;
  // as nacionais e as da UF (da administração do EduMaps) aparecem só para
  // ver. No modo "admin" (/config/formacoes), a mesma tela cuida das
  // nacionais e das de UF.
  import { onMount } from "svelte";
  import { getRedeFormacoes, postRedeFormacao, putRedeFormacao, deleteRedeFormacao, putRedeFormacaoIndicacao } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import FormacoesLista from "@/features/gestor/components/FormacoesLista.svelte";

  let {
    modo = "rede",
    api = { listar: getRedeFormacoes, criar: postRedeFormacao, editar: putRedeFormacao, remover: deleteRedeFormacao,
      indicar: putRedeFormacaoIndicacao },
  } = $props();
  const admin = modo === "admin";

  const hoje = () => {
    const d = new Date();
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
  };
  const vazio = () => ({ nome: "", ofertante: "", url: "", carga_horaria: "", modalidade: "online", gratuito: true,
    fonte: "", conferido_em: hoje(), observacao: "", sg_uf: "" });

  let formacoes = $state([]);
  let aviso = $state("");
  let redes = $state([]);
  let ufs = $state([]);
  let rede = $state("");
  let form = $state(vazio());
  let editando = $state(null);
  let erro = $state(null);
  let ok = $state(null);
  let salvando = $state(false);

  const minha = (f) => (admin ? f.escopo !== "rede" : f.escopo === "rede");

  function aplicar(r) {
    formacoes = r.formacoes;
    aviso = r.aviso ?? aviso;
    if (r.redes) redes = r.redes;
    if (r.ufs) ufs = r.ufs;
    if (!rede && redes.length) rede = `${redes[0].tp_dependencia}-${redes[0].co_municipio}`;
  }

  async function carregar() {
    try { aplicar(await api.listar()); }
    catch (err) { erro = err instanceof ApiError ? err.message : "Não foi possível carregar as formações."; }
  }

  function editar(f) {
    editando = f.id;
    form = { nome: f.nome, ofertante: f.ofertante, url: f.url, carga_horaria: String(f.carga_horaria), modalidade: f.modalidade,
      gratuito: f.gratuito, fonte: f.fonte, conferido_em: f.conferido_em, observacao: f.observacao ?? "", sg_uf: f.sg_uf ?? "" };
    ok = null;
    erro = null;
  }

  function cancelar() {
    editando = null;
    form = vazio();
  }

  async function salvar(e) {
    e.preventDefault();
    salvando = true;
    erro = null;
    ok = null;
    const corpo = { ...form, carga_horaria: Number(form.carga_horaria), observacao: form.observacao.trim() || null,
      sg_uf: admin ? form.sg_uf || null : undefined };
    if (!admin && !editando) {
      const [dep, mun] = rede.split("-").map(Number);
      Object.assign(corpo, { tp_dependencia: dep, co_municipio: mun });
    }
    try {
      aplicar(editando ? await api.editar(editando, corpo) : await api.criar(corpo));
      ok = editando ? "Formação atualizada." : admin ? "Formação cadastrada: as escolas veem." : "Formação cadastrada: as escolas da rede veem.";
      cancelar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível salvar a formação.";
    } finally {
      salvando = false;
    }
  }

  async function remover(f) {
    erro = null;
    ok = null;
    try {
      aplicar(await api.remover(f.id));
      ok = "Formação removida.";
      if (editando === f.id) cancelar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível remover a formação.";
    }
  }

  // #1003 (GM-06): a rede indica às escolas uma oferta nacional ou da UF.
  const indicadaEm = (f, r) =>
    (f.indicacoes ?? []).find((i) => i.tp_dependencia === r.tp_dependencia && i.co_municipio === r.co_municipio)?.indicada_em;
  const rotuloRede = (r) => `${r.municipio ?? r.co_municipio} — rede ${r.dependencia ?? r.tp_dependencia}`;

  async function indicar(f, r, indica) {
    erro = null;
    ok = null;
    try {
      aplicar(await api.indicar(f.id, { tp_dependencia: r.tp_dependencia, co_municipio: r.co_municipio, indica }));
      ok = indica ? "Indicada: as escolas da rede veem \"a sua rede indica\"." : "A rede deixou de indicar a formação.";
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível salvar a indicação.";
    }
  }

  onMount(carregar);
</script>

<section class="space-y-3" aria-labelledby="rede-formacoes" data-testid="rede-formacoes">
  <div>
    <h2 id="rede-formacoes" class="text-lg font-semibold text-gray-900">{admin ? "Formações em gestão: nacionais e da UF" : "Formações em gestão da rede"}</h2>
    <p class="text-sm text-gray-600">
      {#if admin}
        As ofertas oficiais de formação em gestão escolar que todas as escolas veem (ou as da UF). Cadastre só depois de conferir no site
        de quem oferece, com a fonte e a data.
      {:else}
        A formação em gestão que a sua rede oferece às diretoras: só as escolas da rede veem. As nacionais e as da UF são cadastradas pela
        administração do EduMaps; a rede pode indicá-las às escolas, que veem "a sua rede indica". Indicar não diz que o curso conta para
        a carreira.
      {/if}
    </p>
  </div>

  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}
  {#if ok}<p class="text-sm text-emerald-700" role="status">{ok}</p>{/if}

  {#if formacoes.length}
    <FormacoesLista {formacoes}>
      {#snippet acoes(f)}
        {#if minha(f)}
          <span class="flex gap-3 text-xs">
            <button type="button" class="text-blue-800 underline" onclick={() => editar(f)} aria-label={`Editar ${f.nome}`}>Editar</button>
            <button type="button" class="text-red-700 underline" onclick={() => remover(f)} aria-label={`Remover ${f.nome}`}>Remover</button>
          </span>
        {:else if !admin && f.escopo !== "rede"}
          <span class="flex flex-col gap-1 text-xs text-gray-700" data-testid="formacao-indicar">
            {#each redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
              {@const em = indicadaEm(f, r)}
              <label class="flex items-center gap-2">
                <input type="checkbox" checked={!!em} onchange={(e) => indicar(f, r, e.currentTarget.checked)}
                       aria-label={`A rede indica ${f.nome}${redes.length > 1 ? ` (${rotuloRede(r)})` : ""}`} />
                A rede indica às escolas{redes.length > 1 ? ` (${rotuloRede(r)})` : ""}{em ? `, desde ${em.split("-").reverse().join("/")}` : ""}
              </label>
            {/each}
          </span>
        {/if}
      {/snippet}
    </FormacoesLista>
  {:else}
    <p class="text-sm text-gray-600">Nenhuma formação cadastrada ainda.</p>
  {/if}

  {#if admin || redes.length}
    <form class="grid gap-2 sm:grid-cols-2 bg-white border border-gray-200 rounded-card p-3" onsubmit={salvar}
          aria-label={editando ? "Editar formação" : "Cadastrar formação"}>
      <p class="sm:col-span-2 text-sm font-medium text-gray-900">{editando ? "Editar a formação" : "Cadastrar uma formação"}</p>
      {#if !admin && !editando && redes.length > 1}
        <label class="text-xs text-gray-600 sm:col-span-2"><span class="block">Rede</span>
          <select bind:value={rede} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
            {#each redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
              <option value={`${r.tp_dependencia}-${r.co_municipio}`}>{r.municipio ?? r.co_municipio} — rede {r.dependencia ?? r.tp_dependencia}</option>
            {/each}
          </select></label>
      {/if}
      <label class="text-xs text-gray-600"><span class="block">Nome da formação</span>
        <input type="text" bind:value={form.nome} required maxlength="150" class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Quem oferece</span>
        <input type="text" bind:value={form.ofertante} required maxlength="150" class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600 sm:col-span-2"><span class="block">Link oficial da oferta</span>
        <input type="url" bind:value={form.url} required placeholder="https://" class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Carga horária declarada (h)</span>
        <input type="number" min="1" max="2000" bind:value={form.carga_horaria} required class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Modalidade</span>
        <select bind:value={form.modalidade} class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm bg-white">
          <option value="online">a distância (on-line)</option>
          <option value="presencial">presencial</option>
          <option value="hibrida">híbrida</option>
        </select></label>
      <label class="text-xs text-gray-600 flex items-center gap-2"><input type="checkbox" bind:checked={form.gratuito} /> Gratuita</label>
      {#if admin}
        <label class="text-xs text-gray-600"><span class="block">Abrangência</span>
          <select bind:value={form.sg_uf} class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm bg-white">
            <option value="">nacional</option>
            {#each ufs as u (u)}<option value={u}>só a UF {u}</option>{/each}
          </select></label>
      {/if}
      <label class="text-xs text-gray-600"><span class="block">Fonte (onde foi conferida)</span>
        <input type="text" bind:value={form.fonte} required maxlength="300" placeholder="Página do curso no site oficial"
               class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Conferida em</span>
        <input type="date" bind:value={form.conferido_em} required class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600 sm:col-span-2"><span class="block">Observação (opcional: turmas, inscrição)</span>
        <input type="text" bind:value={form.observacao} maxlength="300" class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <div class="sm:col-span-2 flex gap-2">
        <button type="submit" disabled={salvando} class="h-8 px-3 rounded-md bg-emerald-600 text-white text-sm disabled:opacity-50">
          {editando ? "Salvar" : "Cadastrar formação"}</button>
        {#if editando}<button type="button" class="h-8 px-3 rounded-md bg-gray-200 text-gray-700 text-sm" onclick={cancelar}>Cancelar</button>{/if}
      </div>
    </form>
  {/if}
</section>
