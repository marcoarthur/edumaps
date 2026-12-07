<!-- src/features/rede/components/RedePddePrestacao.svelte -->
<script>
  // #717 (épico #712): a prestação de contas do PDDE na visão da rede.
  // O FNDE delegou à EEx (a rede) o prazo da prestação de contas da UEx
  // (Comunicado 72/2021): aqui a secretaria informa os prazos, que as escolas
  // veem e que disparam os alertas. Abaixo, a situação das escolas no FNDE.
  import { onMount } from "svelte";
  import { getRedePddePrazos, putRedePddePrazos, getRedePddeAdimplencia } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { textoPendencia, textoRetido, textoValorEscola } from "@/shared/utils/pendenciaFnde.js";
  import PddeRetido from "@/shared/components/PddeRetido.svelte";   // #788

  const anoAtual = new Date().getFullYear();
  let ano = $state(anoAtual);          // os prazos: o exercício em curso
  let anoFnde = $state(null);          // #758: a situação no FNDE: o último exercício com dado (padrão do servidor)
  let redes = $state([]);
  let adim = $state(null);
  let erro = $state(null);
  let ok = $state(null);
  let salvando = $state(false);
  // #762: "todas" | "uex" (a pendência é da escola) | "eex" (é da rede)
  let mostrar = $state("todas");
  let escolasFnde = $derived(
    (adim?.escolas ?? []).filter((e) => mostrar === "todas" || (mostrar === "uex" ? e.pendencia_uex : e.pendencia_eex)),
  );

  async function carregar() {
    erro = null;
    try {
      const [p, a] = await Promise.all([getRedePddePrazos(ano), getRedePddeAdimplencia(anoFnde ?? undefined)]);
      redes = p.redes.map((r) => ({ ...r, prazo_execucao: r.prazo_execucao ?? "", prazo_prestacao: r.prazo_prestacao ?? "" }));
      adim = a;
      anoFnde = a.ano;
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível carregar a prestação de contas do PDDE.";
    }
  }

  async function salvar(r) {
    salvando = true;
    erro = null;
    ok = null;
    try {
      await putRedePddePrazos({ tp_dependencia: r.tp_dependencia, co_municipio: r.co_municipio, ano,
        prazo_execucao: r.prazo_execucao || null, prazo_prestacao: r.prazo_prestacao || null });
      ok = `Prazos de ${r.municipio ?? r.co_municipio} salvos.`;
      await carregar();
    } catch (err) {
      erro = err instanceof ApiError ? err.message : "Não foi possível salvar os prazos.";
    } finally {
      salvando = false;
    }
  }

  onMount(carregar);
</script>

<section class="space-y-3" aria-labelledby="rede-pdde-prestacao">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="rede-pdde-prestacao" class="text-lg font-semibold text-gray-900">Prestação de contas do PDDE</h2>
      <p class="text-sm text-gray-600">
        O FNDE deixa com a rede o prazo da prestação de contas das UEx. Os prazos informados aqui aparecem para as escolas e
        entram nos alertas de prazo dos gestores.
      </p>
    </div>
    <label class="text-xs text-gray-600"><span class="block">Exercício dos prazos</span>
      <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={ano} onchange={carregar}>
        {#each [anoAtual, anoAtual - 1, anoAtual - 2, anoAtual - 3] as a (a)}<option value={a}>{a}</option>{/each}
      </select>
    </label>
  </div>

  {#if erro}<p class="text-sm text-red-700" role="alert">{erro}</p>{/if}
  {#if ok}<p class="text-sm text-emerald-700" role="status">{ok}</p>{/if}

  {#each redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
    <form class="flex flex-wrap items-end gap-2 bg-white border border-gray-200 rounded-card p-3"
      onsubmit={(e) => { e.preventDefault(); salvar(r); }}>
      <p class="text-sm font-medium text-gray-900 w-full">{r.municipio ?? r.co_municipio} — rede {r.dependencia ?? r.tp_dependencia}</p>
      <label class="text-xs text-gray-600"><span class="block">Execução até</span>
        <input type="date" bind:value={r.prazo_execucao} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
      <label class="text-xs text-gray-600"><span class="block">Prestação de contas da UEx até</span>
        <input type="date" bind:value={r.prazo_prestacao} class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm" /></label>
      <button type="submit" disabled={salvando} class="h-8 px-3 rounded-md bg-emerald-600 text-white text-sm disabled:opacity-50">Salvar prazos</button>
      {#if r.definido_em}<span class="text-xs text-gray-500">informados em {r.definido_em.split("-").reverse().join("/")}</span>{/if}
    </form>
  {/each}

  {#if adim}
    <div class="space-y-1">
      <div class="flex flex-wrap items-end justify-between gap-2">
        <h3 class="font-semibold text-gray-900 text-sm">Situação das escolas no FNDE ({adim.ano})</h3>
        {#if (adim.anos ?? []).length > 1}
          <label class="text-xs text-gray-600"><span class="block">Exercício no FNDE</span>
            <select class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={anoFnde} onchange={carregar}>
              {#each adim.anos as a (a)}<option value={a}>{a}</option>{/each}
            </select></label>
        {/if}
      </div>
      {#if adim.com_pendencia_eex}
        <!-- #762: a pendência da EEx é da própria rede, não da escola -->
        <div role="alert" class="rounded-md border border-red-300 bg-red-50 px-3 py-2 text-sm text-red-900" data-testid="alerta-eex">
          <strong>{adim.com_pendencia_eex} escola(s) com pendência da EEx/EM</strong> (a prefeitura ou secretaria){#if (adim.exercicios_pendencia_eex ?? []).length}{" "}no exercício {adim.exercicios_pendencia_eex.join(", ")}{/if}.
          A prestação de contas é da rede, não da escola.
          {#if textoRetido(adim.retido)}<span class="block mt-1" data-testid="alerta-eex-valor">{textoRetido(adim.retido)}</span>{/if}
        </div>
      {/if}
      <p class="text-sm text-gray-700">
        {adim.inadimplentes} inadimplente(s), {adim.suspensas} com pagamento suspenso e {adim.com_pendencia} com pendência atual
        ({adim.com_pendencia_uex ?? 0} da escola, a UEx; {adim.com_pendencia_eex ?? 0} da rede, a EEx/EM),
        de {adim.n_escolas} escolas da rede ({adim.sem_dado} sem dado do FNDE).
      </p>
      <PddeRetido retido={adim.retido} />
      {#if adim.escolas.length}
        <label class="text-xs text-gray-600"><span class="mr-1">Mostrar</span>
          <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" bind:value={mostrar} aria-label="Mostrar escolas">
            <option value="todas">todas com algum problema</option>
            <option value="uex">só com pendência da escola (UEx)</option>
            <option value="eex">só com pendência da rede (EEx/EM)</option>
          </select></label>
        <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
          <table class="w-full text-sm" aria-label="Escolas com pendência no PDDE">
            <thead class="bg-gray-50 text-xs text-gray-600">
              <tr><th class="px-3 py-2 text-left" scope="col">Escola</th><th class="px-3 py-2 text-left" scope="col">Situação no exercício</th>
                <th class="px-3 py-2 text-left" scope="col">Pendência atual</th>
                <th class="px-3 py-2 text-left" scope="col">PDDE devido e pago</th></tr>
            </thead>
            <tbody>
              {#each escolasFnde as e (e.cod_inep)}
                <tr class="border-t border-gray-100">
                  <th scope="row" class="px-3 py-2 text-left font-medium text-gray-900">{e.nome}</th>
                  <td class="px-3 py-2">{e.situacoes ?? "—"}{e.suspensao ? " · pagamento suspenso" : ""}</td>
                  <td class="px-3 py-2">{textoPendencia(e)}</td>
                  <td class="px-3 py-2">{textoValorEscola(e) || "—"}</td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
      <p class="text-xs text-gray-500">Fonte: PDDE Info (FNDE). O EduMaps não envia nada ao FNDE.</p>
    </div>
  {/if}
</section>
