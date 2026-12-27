<script>
  // #1081 (BU-01): o perfil da escola paralisada ou extinta. O perfil
  // analítico compara com as escolas em funcionamento; aqui, a situação
  // dela no Censo, o último Censo em atividade e o último IDEB.
  /**
   * @typedef {Object} Situacao
   * @property {string} codigo_inep
   * @property {string} escola
   * @property {string} municipio
   * @property {string} uf
   * @property {number} ano_censo
   * @property {string} situacao
   * @property {string} rotulo
   * @property {number|null} ultimo_censo_em_atividade
   * @property {{ano:number, rotulo_etapa:string, valor:number}|null} ultimo_ideb
   * @property {string} frase
   */
  /** @type {{ situacao: Situacao }} */
  let { situacao } = $props();

  const decimal = (v) => v.toLocaleString('pt-BR', { minimumFractionDigits: 1, maximumFractionDigits: 1 });
</script>

<section class="bg-white border border-amber-300 rounded-card shadow-card p-5 space-y-4" data-testid="escola-fora-de-funcionamento">
  <div>
    <h2 class="text-lg font-semibold text-gray-900">{situacao.escola}</h2>
    <p class="text-sm text-gray-600">{situacao.municipio} ({situacao.uf}) · INEP {situacao.codigo_inep}</p>
  </div>

  <p class="text-base text-gray-900" data-testid="situacao-frase">
    Esta escola está <strong>{situacao.rotulo}</strong> no Censo Escolar de {situacao.ano_censo}.
  </p>

  <dl class="grid grid-cols-1 sm:grid-cols-2 gap-3 text-sm">
    <div>
      <dt class="text-gray-500">Último Censo em que funcionou</dt>
      <dd class="text-gray-900" data-testid="situacao-ultimo-censo">
        {situacao.ultimo_censo_em_atividade ?? 'Nenhum dos Censos da base'}
      </dd>
    </div>
    <div>
      <dt class="text-gray-500">Último IDEB</dt>
      <dd class="text-gray-900" data-testid="situacao-ultimo-ideb">
        {#if situacao.ultimo_ideb}
          {decimal(situacao.ultimo_ideb.valor)} em {situacao.ultimo_ideb.ano} ({situacao.ultimo_ideb.rotulo_etapa})
        {:else}
          Sem IDEB
        {/if}
      </dd>
    </div>
  </dl>

  <p class="text-sm text-gray-600">
    O perfil compara a escola com as escolas em funcionamento; por isso, esta página não tem as comparações.
    O histórico da escola continua no painel.
  </p>
  <a
    href={`/escola/panel?inep=${situacao.codigo_inep}`}
    class="inline-block px-4 py-2 border border-brand-600 text-brand-700 text-sm font-medium rounded-md hover:bg-brand-50"
  >
    Abrir o painel da escola
  </a>
</section>
