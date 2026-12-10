<script>
  // src/features/gestor/pages/PrestacaoRelatorioPage.svelte
  //
  // #717 (épico #712): o relatório da prestação de contas do PDDE para
  // imprimir ou salvar em PDF, no formato mais próximo do demonstrativo do
  // FNDE (sem prometer que é o oficial): o demonstrativo da receita e da
  // despesa e a relação de pagamentos. O que o EduMaps não tem sai "a preencher".
  // #841: as normas indicadas por ação (o estado apontado, os trechos com a
  // procedência e a decisão do gestor). "Trecho indicado", nunca "base que
  // autoriza": a seção não é parecer.
  import { onMount } from "svelte";
  import { getPrestacaoRelatorio } from "../api/gestorPddeApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { fmtMoeda } from "../constants/planos.js";

  let rel = $state(null);
  let error = $state(null);

  const dinheiro = (v) => (v === null || v === undefined ? "a preencher" : fmtMoeda(v));
  const txt = (v) => (v === null || v === undefined || v === "" ? "a preencher" : v);
  const data = (iso) => (iso ? iso.split("-").reverse().join("/") : "a preencher");
  const ESTADO = { ha_base: "o sistema apontou trecho de base", ha_vedacao: "o sistema apontou vedação",
                  nao_encontrei: "o sistema não encontrou trecho claro" };
  const DECISAO = { confirmada: "confirmou a ação", seguir_apesar: "seguiu apesar da vedação" };
  const apontado = (n) =>
    n.situacao === "nao_consultada" ? "não consultada"
      : n.situacao === "sem_norma" ? "sem norma vigente para a destinação no exercício" : ESTADO[n.estado] ?? n.estado;
  const cnpj = (c) =>
    c && c.length === 14 ? `${c.slice(0, 2)}.${c.slice(2, 5)}.${c.slice(5, 8)}/${c.slice(8, 12)}-${c.slice(12)}` : "a preencher";

  onMount(async () => {
    restaurarSessao();
    try {
      const me = await fetchMe();
      const ano = Number(new URLSearchParams(window.location.search).get("ano")) || new Date().getFullYear() - 1;
      rel = await getPrestacaoRelatorio(me.cod_inep, ano);
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível gerar o relatório.";
    }
  });
</script>

<div class="max-w-4xl mx-auto space-y-4 print:max-w-none">
  <div class="flex justify-between items-center print:hidden">
    <a href="/gestor/dinheiro" class="px-3 py-1.5 rounded-md bg-gray-200 text-gray-700 text-sm">← O dinheiro da escola</a>
    {#if rel}<button type="button" onclick={() => window.print()} class="px-3 py-1.5 rounded-md bg-emerald-600 text-white text-sm">Imprimir ou salvar em PDF</button>{/if}
  </div>

  {#if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-3" role="alert">{error}</div>
  {:else if !rel}
    <p class="text-gray-500 text-center py-12">Gerando o relatório…</p>
  {:else}
    <header class="space-y-1">
      <h1 class="text-xl font-bold text-gray-900">Prestação de contas do PDDE — exercício {rel.ano}</h1>
      <p class="text-sm text-gray-700">{rel.escola} (INEP {rel.codigo_inep})</p>
      <p class="text-xs text-gray-600">Apoio do EduMaps, no formato mais próximo do demonstrativo do FNDE. Não é o documento oficial. {rel.aviso}</p>
    </header>

    <section>
      <h2 class="font-semibold text-gray-900 mb-1">Demonstrativo da receita e da despesa</h2>
      <table class="w-full text-sm border border-gray-300" aria-label="Demonstrativo da receita e da despesa">
        <tbody>
          <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Saldo do exercício anterior</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.saldo_anterior)}</td></tr>
          <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Valor recebido no exercício</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.recebido)}</td></tr>
          <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Rendimentos de aplicação financeira</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.rendimentos)}</td></tr>
          <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Despesa de custeio</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.despesa_custeio)}</td></tr>
          <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Despesa de capital</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.despesa_capital)}</td></tr>
          {#if rel.demonstrativo.despesa_sem_natureza}
            <tr class="border-t"><th scope="row" class="text-left px-2 py-1 font-normal">Despesa sem natureza informada</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.despesa_sem_natureza)}</td></tr>
          {/if}
          <tr class="border-t font-semibold"><th scope="row" class="text-left px-2 py-1">Saldo estimado a reprogramar ou devolver</th><td class="text-right px-2">{dinheiro(rel.demonstrativo.saldo_estimado)}</td></tr>
        </tbody>
      </table>
      <p class="text-xs text-gray-600 mt-1">O saldo estimado é o recebido menos o executado registrado no plano; não é o saldo bancário. Quem decide entre reprogramar e devolver é a EEx ou o FNDE.</p>
    </section>

    <section>
      <h2 class="font-semibold text-gray-900 mb-1">Relação de pagamentos</h2>
      {#if rel.pagamentos.length === 0}
        <p class="text-sm text-gray-700">Nenhuma ação com a fonte PDDE executada neste exercício.</p>
      {:else}
        <table class="w-full text-xs border border-gray-300" aria-label="Relação de pagamentos">
          <thead class="bg-gray-50">
            <tr><th class="text-left px-1 py-1">Data</th><th class="text-left px-1">Documento fiscal</th><th class="text-left px-1">CNPJ do fornecedor</th>
              <th class="text-left px-1">Fornecedor</th><th class="text-left px-1">Descrição</th><th class="text-left px-1">Natureza</th><th class="text-right px-1">Valor</th></tr>
          </thead>
          <tbody>
            {#each rel.pagamentos as p, i (i)}
              <tr class="border-t">
                <td class="px-1 py-1">{data(p.data)}</td><td class="px-1">{txt(p.documento_fiscal)}</td><td class="px-1">{cnpj(p.fornecedor_cnpj)}</td>
                <td class="px-1">{txt(p.fornecedor_nome)}</td><td class="px-1">{p.descricao}</td><td class="px-1">{txt(p.natureza)}</td>
                <td class="px-1 text-right">{fmtMoeda(p.valor)}</td>
              </tr>
            {/each}
          </tbody>
        </table>
      {/if}
    </section>

    {#if rel.normas}
      <section aria-labelledby="titulo-normas" data-testid="normas-indicadas">
        <h2 id="titulo-normas" class="font-semibold text-gray-900 mb-1">Normas indicadas</h2>
        <p class="text-xs text-gray-800 border border-gray-300 rounded p-2 mb-2">{rel.normas.aviso}</p>
        {#if rel.normas.acoes.length === 0}
          <p class="text-sm text-gray-700">Nenhuma ação com a fonte PDDE neste exercício.</p>
        {/if}
        <ol class="space-y-2 text-xs">
          {#each rel.normas.acoes as n (n.acao_id)}
            <li class="border border-gray-200 rounded p-2 break-inside-avoid">
              <p class="font-medium text-gray-900">{n.acao}</p>
              <p class="text-gray-700">
                {apontado(n)}{#if n.texto_mudou} (a descrição mudou depois da consulta){/if}
                {#if n.situacao !== "nao_consultada"}
                  · {n.decisao ? DECISAO[n.decisao] : "sem decisão"}{#if n.motivo}: {n.motivo}{/if}
                  {#if n.reuniao} · reunião: {n.reuniao.titulo} ({data(n.reuniao.em)}){/if}
                  · consulta em {data(n.consultada_em)} ({n.versao})
                {/if}
              </p>
              {#each n.citados as c (`${c.norma_id}|${c.dispositivo}`)}
                <div class="mt-1 pl-2 border-l-2 border-gray-300">
                  <p class="text-gray-800">Trecho indicado: {c.norma_nome ?? c.norma}, de {data(c.data_ato)} — {c.dispositivo}
                    {#if c.norma_situacao && c.norma_situacao !== "vigente"}<strong> (norma {c.norma_situacao})</strong>{/if}</p>
                  <p class="text-gray-600 whitespace-pre-line">{c.texto}</p>
                  <p class="text-gray-500">
                    <a href={c.url_oficial} class="text-blue-700 underline">{c.url_oficial}</a>
                    · lida em {data(c.lida_em)} · sha256 do trecho {c.texto_sha256?.slice(0, 12)}…
                    {#if c.procedencia === "acervo_atual"} · procedência do acervo atual (consulta anterior à procedência){/if}
                  </p>
                </div>
              {/each}
            </li>
          {/each}
        </ol>
      </section>
    {/if}

    <section class="text-xs text-gray-700">
      <h2 class="font-semibold text-gray-900 text-sm mb-1">Checklist</h2>
      <ul class="list-disc pl-5">
        {#each rel.checklist as c (c.item)}<li>{c.ok ? "Feito" : "Falta"}: {c.rotulo}. {c.detalhe}</li>{/each}
      </ul>
    </section>
  {/if}
</div>
