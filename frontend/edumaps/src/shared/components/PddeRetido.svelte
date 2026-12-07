<script>
  // #788 (DT-01): o PDDE devido e o pago no exercício da pendência, pelo dono
  // da pendência (sem, só da escola/UEx, da prefeitura/EEx/EM), com o aviso
  // de que a coincidência não é causa. Usado na página pública do município,
  // na prestação de contas da rede e no documento do dinheiro da rede.
  import { fmtMoeda } from "@/features/gestor/constants/planos.js";
  let { retido = null } = $props();
  const linhas = $derived((retido?.linhas ?? []).filter((l) => l.escolas > 0));
</script>

{#if linhas.length}
  <div class="space-y-1" data-testid="pdde-retido">
    <div class="overflow-x-auto rounded-card border border-gray-200 bg-white">
      <table class="w-full text-sm" aria-label="PDDE devido e pago pelo dono da pendência">
        <caption class="px-3 pt-2 text-left text-xs text-gray-600">
          O PDDE devido e o pago{retido.exercicios?.length ? ` no exercício ${retido.exercicios.join(", ")}` : ""}, pelo dono da pendência
        </caption>
        <thead class="bg-gray-50 text-xs text-gray-600">
          <tr>
            <th class="px-3 py-2 text-left" scope="col">Escolas com</th>
            <th class="px-3 py-2 text-right" scope="col">Escolas</th>
            <th class="px-3 py-2 text-right" scope="col">Devido</th>
            <th class="px-3 py-2 text-right" scope="col">Pago</th>
            <th class="px-3 py-2 text-right" scope="col">Sem pagar</th>
          </tr>
        </thead>
        <tbody>
          {#each linhas as l (l.dono)}
            <tr class="border-t border-gray-100" data-testid="retido-{l.dono}">
              <td class="px-3 py-1.5">{l.rotulo}</td>
              <td class="px-3 py-1.5 text-right">{l.escolas}</td>
              <td class="px-3 py-1.5 text-right">{fmtMoeda(l.devido)}</td>
              <td class="px-3 py-1.5 text-right">{fmtMoeda(l.pago)}</td>
              <td class="px-3 py-1.5 text-right" class:font-semibold={l.sem_pagar > 0}>{fmtMoeda(l.sem_pagar)}</td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-600" data-testid="retido-aviso">{retido.aviso} Método {retido.metodo}.</p>
  </div>
{/if}
