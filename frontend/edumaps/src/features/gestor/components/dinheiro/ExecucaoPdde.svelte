<script>
  // src/features/gestor/components/dinheiro/ExecucaoPdde.svelte
  //
  // #716 (épico #712): recebido × planejado × executado por fonte e o saldo
  // parado. Só o PDDE tem o recebido conhecido (é o único repasse que chega à
  // escola); as outras fontes do plano mostram "sem fonte", nunca R$ 0. O
  // executado sem valor também não é zero: as ações sem valor são contadas.
  import { onMount } from "svelte";
  import { urlRegistrarPdde, TEXTO_SEM_PLANO } from "../../utils/registrarPdde.js";   // #759
  import { getExecucao } from "../../api/gestorPddeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import MuralControle from "../mural/MuralControle.svelte";        // #960
  import { getMuralPainel } from "../../api/gestorMuralApi.js";
  import { fmtMoeda, FONTE_RECURSO_LABEL } from "../../constants/planos.js";

  /** @type {{ inep: string|number }} */
  let { inep } = $props();

  let dados = $state(null);
  let error = $state(null);
  let carregando = $state(true);

  const TH = "px-3 py-2 text-left";
  const rotulo = (f) => (f === "nao_informada" ? "Fonte não informada" : (FONTE_RECURSO_LABEL[f] ?? f));
  const mes = (am) => (am && am.length === 6 ? `${am.slice(4)}/${am.slice(0, 4)}` : "");

  async function carregar(ano = null) {
    carregando = true;
    error = null;
    try {
      dados = await getExecucao(inep, ano);
      atualizarMural();
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar o recebido e o executado.";
    } finally {
      carregando = false;
    }
  }

  // #960: o demonstrativo do exercício está no Mural?
  let noMural = $state(false);
  function atualizarMural() {
    const ano = Number(dados?.ano);
    if (!ano) return;
    getMuralPainel(inep)
      .then((r) => (noMural = (r.entradas ?? []).some((e) => e.tipo === "pdde" && e.origem_id === ano && e.estado === "publicado")))
      .catch(() => (noMural = false));
  }

  onMount(() => carregar());
</script>

<section class="space-y-3" aria-labelledby="execucao-pdde">
  <div class="flex flex-wrap items-end justify-between gap-3">
    <div>
      <h2 id="execucao-pdde" class="text-lg font-bold text-gray-900">Recebido, planejado e executado</h2>
      <p class="text-sm text-gray-600">
        O recebido vem do Portal da Transparência; o planejado e o executado, das ações do plano de gestão com cada fonte.
      </p>
    </div>
    {#if dados?.anos?.length}
      <label class="text-xs text-gray-600"><span class="block">Ano</span>
        <select
          class="mt-1 h-8 px-2 rounded-md border border-gray-300 text-sm bg-white"
          value={dados.ano ?? ""}
          onchange={(e) => carregar(Number(e.currentTarget.value))}
        >
          {#each [...dados.anos].reverse() as a (a)}<option value={a}>{a}</option>{/each}
        </select>
      </label>
    {/if}
  </div>

  {#if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-3" role="alert">{error}</div>
  {:else if carregando && !dados}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else if dados}
    {#if dados.saldo_parado}
      <div class="rounded-md border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900" role="status">
        <strong>Saldo parado:</strong> {fmtMoeda(dados.saldo_parado.valor)} do PDDE recebidos desde {mes(dados.saldo_parado.desde)}
        sem execução registrada no plano há {dados.saldo_parado.dias} dias (o prazo é de {dados.saldo_parado_dias} dias).
        Registre a execução nas ações com a fonte PDDE.
      </div>
    {/if}
    <!-- #743 (DM-01): falta de registro não é dinheiro parado -->
    {#if !dados.saldo_parado && dados.acompanha_pdde === false && (dados.fontes ?? []).some((f) => f.fonte === "pdde" && f.recebido)}
      <div class="rounded-md border border-blue-200 bg-blue-50 p-3 text-sm text-blue-900" role="note" data-testid="convite-registrar">
        O plano de gestão não tem nenhuma ação com a fonte PDDE, então o EduMaps não acompanha o saldo do PDDE da escola.
        Para acompanhar, registre as ações pagas com o PDDE no plano (custo e execução).
        <!-- #759 (DE-02): o caminho até o formulário, com a fonte PDDE -->
        <a href={urlRegistrarPdde(dados.plano_vigente_id)} class="mt-2 inline-block px-3 py-1.5 rounded-md bg-blue-700 text-white text-xs font-semibold hover:bg-blue-800" data-testid="registrar-pdde">Registrar uma ação paga com o PDDE</a>
        {#if !dados.plano_vigente_id}<span class="block text-xs mt-1">{TEXTO_SEM_PLANO}</span>{/if}
      </div>
    {/if}
    {#if (dados.anos_fnde_em_dia ?? []).includes(Number(dados.ano))}
      <p class="text-sm text-gray-700" data-testid="fnde-em-dia">
        O FNDE registra a prestação de contas de {dados.ano} em dia (adimplente). O que falta no plano é registro do EduMaps,
        não pendência no FNDE: os repasses desse ano não entram no saldo parado.
      </p>
    {/if}

    {#if !dados.fontes.length}
      <p class="text-sm text-gray-600">Nenhum repasse nem ação com custo em {dados.ano ?? "nenhum ano"}.</p>
    {:else}
      <div class="overflow-x-auto rounded-lg border border-gray-200 bg-white">
        <table class="w-full text-sm" aria-label={`Recebido, planejado e executado em ${dados.ano}`}>
          <thead class="bg-gray-50 text-xs text-gray-600">
            <tr>
              <th class={TH} scope="col">Fonte</th>
              <th class={`${TH} text-right`} scope="col">Recebido</th>
              <th class={`${TH} text-right`} scope="col">Planejado</th>
              <th class={`${TH} text-right`} scope="col">Executado</th>
              <th class={`${TH} text-right`} scope="col">Saldo estimado</th>
            </tr>
          </thead>
          <tbody>
            {#each dados.fontes as f (f.fonte)}
              <tr class="border-t border-gray-100">
                <th class="px-3 py-2 text-left font-medium text-gray-900" scope="row">{rotulo(f.fonte)}</th>
                <td class="px-3 py-2 text-right tabular-nums">{f.recebido_fonte ? fmtMoeda(f.recebido) : "sem fonte"}</td>
                <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(f.previsto)}</td>
                <td class="px-3 py-2 text-right tabular-nums">{fmtMoeda(f.executado)}</td>
                <td class="px-3 py-2 text-right tabular-nums">{f.saldo == null ? "—" : fmtMoeda(f.saldo)}</td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
      <ul class="text-xs text-gray-600 list-disc pl-5 space-y-0.5">
        <li>O saldo estimado é o recebido menos o executado registrado no plano; não é o saldo da conta bancária.</li>
        <li>Só o PDDE chega à escola com o valor conhecido; as outras fontes mostram "sem fonte", não zero.</li>
        {#if dados.n_acoes_sem_custo}<li>{dados.n_acoes_sem_custo} {dados.n_acoes_sem_custo === 1 ? "ação" : "ações"} do ano sem o custo planejado.</li>{/if}
        {#if dados.n_acoes_sem_executado}<li>{dados.n_acoes_sem_executado} {dados.n_acoes_sem_executado === 1 ? "ação" : "ações"} do ano sem o valor executado (não contam como zero).</li>{/if}
        {#if dados.n_executado_sem_data}<li>{dados.n_executado_sem_data} com o executado sem a data da execução, fora do ano.</li>{/if}
      </ul>
    {/if}
    {#if dados.ano}
      <div class="space-y-1" data-testid="pdde-mural">
        <p class="text-[11px] text-gray-500">
          No Mural Público vai o demonstrativo de {dados.ano}: o recebido do FNDE (dado oficial) e o total gasto declarado no plano. Nunca a lista do que foi comprado.
        </p>
        {#key dados.ano}
          <MuralControle {inep} tipo="pdde" origemId={Number(dados.ano)} titulo={`PDDE ${dados.ano}`}
            publicado={noMural} onMudou={(pub) => (noMural = pub)} />
        {/key}
      </div>
    {/if}
  {/if}
</section>
