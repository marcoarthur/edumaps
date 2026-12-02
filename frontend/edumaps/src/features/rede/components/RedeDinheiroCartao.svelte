<!-- src/features/rede/components/RedeDinheiroCartao.svelte -->
<script>
  // #719: o resumo do dinheiro da rede no painel, com o link para a página.
  // #720: e os alertas da execução orçamentária da educação.
  import { onMount } from "svelte";
  import { getRedeDinheiro } from "../api/redeApi.js";
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";

  let d = $state(null);
  const pdde = $derived(d ? d.escolas.reduce((s, e) => s + (e.recebido ?? 0), 0) : 0);
  const semEscola = $derived(d ? d.nao_ligadas.reduce((s, m) => s + m.nao_ligadas, 0) : 0);

  onMount(async () => {
    try { d = await getRedeDinheiro(); } catch { d = null; }
  });
</script>

{#if d}
  <section class="rounded-card bg-white border border-gray-200 shadow-card p-4 flex flex-wrap items-center justify-between gap-3" aria-label="O dinheiro da rede">
    <div>
      <h2 class="text-lg font-semibold text-gray-900">💰 O dinheiro da rede</h2>
      <p class="text-sm text-gray-700">
        PDDE recebido pelas escolas em {d.ano ?? "—"}: <strong>{fmtMoeda(pdde)}</strong> ·
        {d.n_com_alerta} de {d.n_escolas} escolas com alerta · {semEscola} UEx sem escola ligada
        {#if d.n_alertas_execucao}· {d.n_alertas_execucao} alerta(s) na execução orçamentária da educação{/if}
        {#if d.n_alertas_minimos}· {d.n_alertas_minimos} mínimo(s) legal(is) declarado(s) abaixo do legal{/if}
      </p>
    </div>
    <a href="/rede/dinheiro" class="px-4 py-2 rounded-md bg-emerald-600 text-white text-sm font-medium hover:bg-emerald-700">Ver o dinheiro da rede</a>
  </section>
{/if}
