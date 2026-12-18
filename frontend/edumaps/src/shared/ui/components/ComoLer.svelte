<script>
  // src/shared/ui/components/ComoLer.svelte
  //
  // A explicação de um dado, recolhida junto dele (#1008): sai do topo da
  // página e fica a um clique de quem quer saber como ler o número.
  // <details> nativo: teclado e leitor de tela sem código extra.
  //
  // Uso:
  //   <ComoLer>O IDEB é a nota do SAEB vezes a aprovação…</ComoLer>
  /** @type {{ titulo?: string, aberto?: boolean, children?: import('svelte').Snippet }} */
  let { titulo = "Como ler este número", aberto = false, children } = $props();
</script>

<details class="group mt-2 text-sm text-gray-700" open={aberto} data-testid="como-ler">
  <summary class="inline-flex cursor-pointer list-none items-baseline gap-1.5 text-acao underline underline-offset-2 hover:no-underline rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-acao [&::-webkit-details-marker]:hidden">
    <span aria-hidden="true" class="inline-block w-3 transition-transform motion-reduce:transition-none group-open:rotate-90">▸</span>
    {titulo}
  </summary>
  <div class="mt-2 ml-4 max-w-prose space-y-2 leading-relaxed">
    {@render children?.()}
  </div>
</details>
