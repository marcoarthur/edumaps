<script>
  // src/features/school/components/panel/InfrastructureGrid.svelte
  import Icon from '../icons/Icon.svelte';
  import { INFRA_ORDER } from '../icons/icon-data.js';

  /**
   * infrastructure: { agua_potavel: bool|null, energia: bool|null, ... } —
   * mesmas chaves de INFRA_ORDER; null/ausente = sem dado (n/d, #510).
   * detail: { esgoto?: 'rede_publica'|'outra_solucao', energia?: ...,
   *           biblioteca?: 'biblioteca'|'sala_leitura'|'biblioteca_e_sala' }.
   */
  let { infrastructure = {}, detail = {} } = $props();

  // #865: a biblioteca diz qual dos dois espaços a escola declara
  // A API manda 1/0; o Icon só reconhece "não tem" com false (esmaecido e
  // "não tem" na dica). Com 0, a falta aparecia só pela cor (#865).
  const ativo = (v) => (v === null || v === undefined ? null : Boolean(v));

  const DETALHE = {
    rede_publica: 'rede pública', outra_solucao: 'outra solução',
    biblioteca: 'biblioteca', sala_leitura: 'sala de leitura', biblioteca_e_sala: 'biblioteca e sala de leitura',
  };
</script>

<section
  class="grid grid-cols-[repeat(auto-fill,minmax(64px,1fr))] gap-3.5 bg-white border border-gray-200 rounded-lg p-4"
  aria-label="Infraestrutura da escola"
>
  {#each INFRA_ORDER as itemId}
    <div class="flex justify-center">
      <Icon name={itemId} size={30} active={ativo(infrastructure[itemId])}
        detail={DETALHE[detail?.[itemId]] ?? null} showLabel />
    </div>
  {/each}
</section>
