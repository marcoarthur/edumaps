<!-- src/features/rede/components/RedeAdesoes.svelte -->
<script>
  // #869 (épico #854): as janelas de adesão aos programas do PDDE. Não há
  // fonte oficial estruturada do calendário: a rede informa a janela (com o
  // link do aviso oficial), e o assessor avisa as escolas compatíveis pelos
  // critérios de elegibilidade, com o prazo no fim da janela. As nacionais
  // (informadas pela administração do EduMaps) aparecem só para ver.
  // No modo "admin" (/config/adesoes), a mesma tela informa e remove as
  // nacionais, sem rede.
  import { onMount } from "svelte";
  import { getRedeAdesoes, postRedeAdesao, deleteRedeAdesao } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";

  let {
    modo = "rede",
    api = { listar: getRedeAdesoes, criar: postRedeAdesao, remover: deleteRedeAdesao },
  } = $props();
  const admin = modo === "admin";

  let programas = $state([]);
  let redes = $state([]);
  let janelas = $state([]);
  let erro = $state(null);
  let ok = $state(null);
  let salvando = $state(false);
  let nova = $state({ rede: "", programa: "", inicio: "", fim: "", aviso_url: "", observacao: "" });

  const data = (d) => d.split("-").reverse().join("/");
  const nomeRede = (j) => {
    const r = redes.find((x) => x.tp_dependencia === j.tp_dependencia && x.co_municipio === j.co_municipio);
    return r ? `${r.municipio ?? r.co_municipio} — rede ${r.dependencia ?? r.tp_dependencia}` : "";
  };

  async function carregar() {
    try {
      const r = await api.listar();
      programas = r.programas;
      redes = r.redes ?? [];
      janelas = r.janelas;
      if (!nova.rede && redes.length) nova.rede = `${redes[0].tp_dependencia}-${redes[0].co_municipio}`;
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível carregar as janelas de adesão.";
    }
  }

  async function salvar(e) {
    e.preventDefault();
    salvando = true;
    erro = null;
    ok = null;
    const [dep, mun] = nova.rede.split("-").map(Number);
    const corpo = { programa: nova.programa, inicio: nova.inicio, fim: nova.fim, aviso_url: nova.aviso_url.trim(),
      observacao: nova.observacao.trim() || null };
    try {
      const r = await api.criar(admin ? corpo : { tp_dependencia: dep, co_municipio: mun, ...corpo });
      janelas = r.janelas;
      ok = admin
        ? "Janela nacional informada. As escolas compatíveis de todas as redes recebem o aviso do assessor."
        : "Janela informada. As escolas compatíveis recebem o aviso do assessor.";
      nova = { ...nova, programa: "", inicio: "", fim: "", aviso_url: "", observacao: "" };
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível salvar a janela.";
    } finally {
      salvando = false;
    }
  }

  async function remover(j) {
    erro = null;
    ok = null;
    try {
      janelas = (await api.remover(j.id)).janelas;
      ok = "Janela removida.";
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível remover a janela.";
    }
  }

  onMount(carregar);
</script>

<section class="space-y-3" aria-labelledby="rede-adesoes">
  <div>
    <h2 id="rede-adesoes" class="text-lg font-semibold text-gray-900">{admin ? "Janelas de adesão nacionais" : "Janelas de adesão aos programas do PDDE"}</h2>
    <p class="text-sm text-gray-600">
      Não há calendário oficial estruturado das adesões: informe aqui a janela que o MEC ou o FNDE abriu, com o link do aviso.
      {#if admin}
        A janela nacional vale para as escolas de todas as redes: o assessor avisa as que atendem aos critérios do programa
        (ou dependem da adesão da rede), até o fim da janela. As redes informam as suas na visão da rede.
      {:else}
        O assessor avisa as escolas da rede que atendem aos critérios do programa (ou dependem da adesão da rede), até o fim da janela.
      {/if}
    </p>
  </div>

  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}
  {#if ok}<p class="text-sm text-emerald-700" role="status">{ok}</p>{/if}

  {#if janelas.length}
    <ul class="space-y-1 text-sm" aria-label="Janelas de adesão informadas">
      {#each janelas as j (j.id)}
        <li class="flex flex-wrap items-center gap-2 bg-white border border-gray-200 rounded-card px-3 py-2">
          <span class="font-medium text-gray-900">{j.nome}</span>
          <span>de {data(j.inicio)} a {data(j.fim)}</span>
          <span class="text-gray-600">{j.escopo === "nacional" ? "nacional (administração do EduMaps)" : nomeRede(j)}</span>
          <a class="underline text-emerald-800" href={j.aviso_url} target="_blank" rel="noopener noreferrer">aviso oficial</a>
          {#if j.observacao}<span class="text-gray-600">· {j.observacao}</span>{/if}
          {#if j.escopo === (admin ? "nacional" : "rede")}
            <button type="button" class="ml-auto text-xs text-red-700 underline" onclick={() => remover(j)}
              aria-label={`Remover a janela de ${j.nome}`}>Remover</button>
          {/if}
        </li>
      {/each}
    </ul>
  {:else}
    <p class="text-sm text-gray-600">Nenhuma janela aberta ou futura informada. Sem janela informada, o assessor não diz nada.</p>
  {/if}

  {#if admin || redes.length}
    <form class="flex flex-wrap items-end gap-2 bg-white border border-gray-200 rounded-card p-3" onsubmit={salvar} aria-label="Informar janela de adesão">
      {#if !admin && redes.length > 1}
        <label class="text-xs text-gray-600"><span class="block">Rede</span>
          <select bind:value={nova.rede} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
            {#each redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
              <option value={`${r.tp_dependencia}-${r.co_municipio}`}>{r.municipio ?? r.co_municipio} — rede {r.dependencia ?? r.tp_dependencia}</option>
            {/each}
          </select></label>
      {/if}
      <label class="text-xs text-gray-600"><span class="block">Programa</span>
        <select bind:value={nova.programa} required class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white">
          <option value="" disabled>Escolha</option>
          {#each programas as p (p.id)}<option value={p.id}>{p.nome}</option>{/each}
        </select></label>
      <label class="text-xs text-gray-600"><span class="block">Início</span>
        <input type="date" bind:value={nova.inicio} required class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Fim</span>
        <input type="date" bind:value={nova.fim} required class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600 grow"><span class="block">Link do aviso oficial</span>
        <input type="url" bind:value={nova.aviso_url} required placeholder="https://www.gov.br/..." class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600 w-full"><span class="block">Observação (opcional)</span>
        <input type="text" bind:value={nova.observacao} maxlength="300" class="mt-1 h-8 w-full px-2 rounded-md border border-gray-300 text-sm" /></label>
      <button type="submit" disabled={salvando} class="h-8 px-3 rounded-md bg-emerald-600 text-white text-sm disabled:opacity-50">Informar janela</button>
    </form>
  {/if}
</section>
