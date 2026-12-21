<script>
  // src/features/autoavaliacao/components/CorMarca.svelte
  //
  // #1033: a cor do Indique sempre com a forma (círculo, triângulo, quadrado)
  // e o nome, como o caderno recomenda para quem é daltônico.
  import { COR } from "../utils/autoavaliacao.js";

  /** @type {{ cor: string|null, rotulo?: boolean }} */
  let { cor, rotulo = true } = $props();

  const CLASSE = { verde: "text-green-700", amarelo: "text-amber-600", vermelho: "text-red-700" };
</script>

{#if cor && COR[cor]}
  <span class="inline-flex items-center gap-1 whitespace-nowrap" data-testid="cor-marca" data-cor={cor}>
    <span class="{CLASSE[cor]} print:text-black" aria-hidden="true">{COR[cor].forma}</span>
    {#if rotulo}<span class="text-gray-800">{COR[cor].rotulo}</span>{:else}<span class="sr-only">{COR[cor].rotulo}</span>{/if}
  </span>
{:else}
  <span class="text-gray-500" data-testid="cor-marca" data-cor="">{rotulo ? "Sem cor" : "—"}<span class="sr-only">{rotulo ? "" : "Sem cor"}</span></span>
{/if}
