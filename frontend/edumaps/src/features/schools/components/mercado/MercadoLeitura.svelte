<script>
  // src/features/schools/components/mercado/MercadoLeitura.svelte
  // #429/#634: a leitura do mercado em volta (de uma escola ou de um ponto do
  // mapa): quem mora em volta, quem atende no raio e os concorrentes privados.
  import MercadoMap from "./MercadoMap.svelte";
  import { linhasDemandaOferta, textoDemanda, textoSetores, textoConcorrentes, textoTotaisSerie, textoPublicasSerie, ROTULO_REDE_PUBLICA, raioTxt, REDE_ROTULO,
    ETAPAS_SERIE, PREFIXO_ETAPA, vistaEtapa, quadroEtapas, textoEtapasSerie } from "../../utils/mercado.js";
  import GeracaoSerie from "@/shared/components/GeracaoSerie.svelte";   // #807
  import { textoGeracao, textoProximas } from "@/shared/utils/matriculasRedes.js";

  /** @type {{ m: object, comMapa?: boolean, ehPonto?: boolean }} */
  let { m, comMapa = true, ehPonto = false } = $props();
  let ordem = $state({ campo: "distancia_m", sobe: true });

  const ETAPAS = [["creche", "Creche"], ["pre_escola", "Pré-escola"], ["anos_iniciais", "Anos iniciais"], ["anos_finais", "Anos finais"], ["medio", "Médio"]];
  const linhas = $derived(linhasDemandaOferta(m));
  // #800 (DU-04 da P3): a etapa da vista Evolução; "total" é a educação básica
  let etapaSerie = $state("total");
  const mv = $derived(vistaEtapa(m, etapaSerie));
  const quadro = $derived(quadroEtapas(m));
  // a frase da vista numa etapa: "Na pré-escola, o mercado privado…"
  const naEtapa = (frase) => (etapaSerie === "total" || !frase ? frase : `${PREFIXO_ETAPA[etapaSerie]}, ${frase[0].toLowerCase()}${frase.slice(1)}`);
  const concorrentes = $derived.by(() => {
    const { campo, sobe } = ordem;
    return [...((vista === "evolucao" ? mv : m)?.concorrentes ?? [])].sort((a, b) => {
      const x = valorOrdem(a, campo) ?? "", y = valorOrdem(b, campo) ?? "";
      const c = typeof x === "number" && typeof y === "number" ? x - y : String(x).localeCompare(String(y), "pt-BR");
      return sobe ? c : -c;
    });
  });
  const escolasMapa = $derived((m?.concorrentes ?? []).map((c) => ({ ...c, rede: "privada" }))
    .concat((m?.mesma_mantenedora ?? []).map((c) => ({ ...c, rede: "privada", mesma_mantenedora: true })))   // #636
    .concat((m?.publicas ?? [])));
  const fmt = (v) => Math.round(Number(v) || 0).toLocaleString("pt-BR");
  // #637 (QM-01 da P3): os índices do EduMaps na lista, contra esta escola
  const INDICES = [["infraestrutura", "Infraestrutura"], ["capacitacao_docente", "Formação docente"],
    ["capacidade_gestora", "Gestão"], ["capacidade_atendimento", "Atendimento"]];
  let vista = $state("matriculas");
  const dec = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 }));
  // acima/abaixo desta escola (±0,1 é "igual"); seta neutra, sem cor de bom ou ruim
  const marca = (v, ref) => (v == null || ref == null ? "" : v > ref + 0.1 ? " ▲" : v < ref - 0.1 ? " ▼" : " =");
  const valorOrdem = (c, campo) => (campo.startsWith("idx:") ? c.indices?.[campo.slice(4)] ?? null
    : campo.startsWith("ed:") ? c.matriculas_serie?.find((e) => e.ano === Number(campo.slice(3)))?.total ?? null
    : campo === "var" ? c.variacao?.n ?? null
    : c[campo]);
  // #773 (DR-04 da P3): a evolução das matrículas de cada concorrente
  const edicoes = $derived(m?.edicoes_serie ?? []);
  const sinal = (n) => (n > 0 ? `+${fmt(n)}` : n < 0 ? `−${fmt(-n)}` : "0");
  function textoVariacao(c) {
    const v = c.variacao;
    if (!v) return c.variacao_motivo === "sem_edicao_atual" ? "sem a edição atual"
      : c.variacao_motivo === "sem_etapa" ? "—" : c.variacao_motivo === "abriu_etapa" ? "sem a etapa na 1ª edição" : "sem a edição anterior";
    const seta = v.n > 0 ? "▲" : v.n < 0 ? "▼" : "=";
    const pct = v.pct == null ? "" : ` (${v.pct > 0 ? "+" : ""}${Number(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%)`;
    return `${seta} ${sinal(v.n)} aluno(s)${pct}`;
  }
  function ordenar(campo) { ordem = ordem.campo === campo ? { campo, sobe: !ordem.sobe } : { campo, sobe: campo === "distancia_m" || campo === "escola" }; }
  const seta = (c) => (ordem.campo === c ? (ordem.sobe ? " ↑" : " ↓") : "");
</script>

  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-demanda">
    <h2 class="text-base font-bold text-gray-900 mb-1">Quem mora em volta</h2>
    <p class="text-sm text-gray-800" data-testid="texto-demanda">{textoDemanda(m)}</p>
    <div class="overflow-x-auto mt-3">
      <table class="w-full text-sm" data-testid="demanda-oferta">
        <thead><tr class="text-left text-xs text-gray-500 border-b">
          <th class="py-1 pr-2">Idade (Censo 2022)</th><th class="py-1 pr-2 text-right">Crianças e jovens no raio</th>
          <th class="py-1 pr-2">Etapa mais próxima</th><th class="py-1 pr-2 text-right">Matrículas no raio</th><th class="py-1 text-right">Delas, nas privadas</th>
        </tr></thead>
        <tbody>
          {#each linhas as l (l.faixa)}
            <tr class="border-b border-gray-100"><td class="py-1 pr-2">{l.rotulo}</td><td class="py-1 pr-2 text-right">{l.criancas == null ? "—" : fmt(l.criancas)}</td>
              <td class="py-1 pr-2">{l.etapa}</td><td class="py-1 pr-2 text-right">{fmt(l.matriculas)}</td><td class="py-1 text-right">{fmt(l.privadas)}</td></tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500 mt-2">
      {textoSetores(m.demanda)} As faixas do Censo não batem com as idades das etapas (a creche vai de 0 a 3 anos, a pré-escola
      de 4 a 5) e os alunos atravessam o raio: crianças e matrículas lado a lado não são uma taxa de atendimento. O raio ignora
      barreiras (rio, rodovia). Matrículas do Censo Escolar {m.ano_matriculas}.
    </p>
    {#if m.geracao?.anos?.length}
      <!-- #807 (DV-01 da P3): a geração da cidade, das edições do Censo às que já nasceram -->
      <div class="mt-4 space-y-2 border-t border-gray-100 pt-3" data-testid="mercado-geracao">
        <h3 class="text-sm font-semibold text-gray-900">A geração da pré-escola na cidade</h3>
        <p class="text-sm text-gray-800" data-testid="texto-geracao">{textoGeracao(m.geracao)}</p>
        {#if textoProximas(m.geracao, "pre_escola", m.geracao.municipio?.nome)}
          <p class="text-sm text-gray-800" data-testid="texto-geracao-proximas">{textoProximas(m.geracao, "pre_escola", m.geracao.municipio?.nome)}</p>
        {/if}
        <GeracaoSerie dados={m.geracao} />
        <p class="text-xs text-gray-600" role="note" data-testid="nota-geracao">
          ⚠️ {m.geracao.aviso} É o município inteiro, não o raio. A coorte de cada edição é a idade em 31 de março: na pré-escola
          de {m.geracao.anos[0].ano}, os nascidos de abril de {m.geracao.anos[0].ano - 6} a março de {m.geracao.anos[0].ano - 4}. Fonte: {m.geracao.fonte}.
        </p>
      </div>
    {/if}
  </section>

  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-oferta">
    <h2 class="text-base font-bold text-gray-900 mb-1">Quem atende no raio</h2>
    <p class="text-xs text-gray-500 mb-2">{m.escolas_no_raio} {m.escolas_no_raio === 1 ? "escola em funcionamento" : "escolas em funcionamento"} num raio de {raioTxt(m.raio_m)}{ehPonto ? " do ponto" : ", contando esta"}.</p>
    <div class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead><tr class="text-left text-xs text-gray-500 border-b"><th class="py-1 pr-2">Rede</th><th class="py-1 pr-2 text-right">Escolas</th>
          {#each ETAPAS as [, r] (r)}<th class="py-1 pr-2 text-right">{r}</th>{/each}</tr></thead>
        <tbody>
          {#each m.oferta as o (o.rede)}
            <tr class="border-b border-gray-100" data-testid="oferta-{o.rede}"><td class="py-1 pr-2">{REDE_ROTULO[o.rede] ?? o.rede}</td><td class="py-1 pr-2 text-right">{o.escolas}</td>
              {#each ETAPAS as [k] (k)}<td class="py-1 pr-2 text-right">{fmt(o[k])}</td>{/each}</tr>
          {/each}
        </tbody>
      </table>
    </div>
  </section>

  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5" data-testid="mercado-concorrentes">
    <h2 class="text-base font-bold text-gray-900 mb-1">Os concorrentes privados</h2>
    <p class="text-sm text-gray-800 mb-3" data-testid="texto-concorrentes">{textoConcorrentes(m)}</p>
    {#if comMapa && m.escola}
      <MercadoMap escola={m.escola} raio={m.raio_m} escolas={escolasMapa} />
    {/if}
    {#if concorrentes.length}
      <div class="flex gap-2 mt-3 text-sm" role="group" aria-label="O que comparar">
        <button type="button" aria-pressed={vista === "matriculas"} onclick={() => (vista = "matriculas")} data-testid="vista-matriculas"
          class="px-3 py-1 rounded-md border {vista === 'matriculas' ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">Matrículas por etapa</button>
        <button type="button" aria-pressed={vista === "indices"} onclick={() => (vista = "indices")} data-testid="vista-indices"
          class="px-3 py-1 rounded-md border {vista === 'indices' ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">Índices do EduMaps</button>
        {#if edicoes.length > 1}
          <button type="button" aria-pressed={vista === "evolucao"} onclick={() => (vista = "evolucao")} data-testid="vista-evolucao"
            class="px-3 py-1 rounded-md border {vista === 'evolucao' ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">Evolução das matrículas</button>
        {/if}
      </div>
      {#if vista === "evolucao" && m.totais_serie}
        <!-- #800: em que etapa o raio cresce -->
        <div class="mt-3" data-testid="mercado-etapas">
          <h3 class="text-sm font-semibold text-gray-900">Em que etapa o raio cresce</h3>
          <p class="text-sm text-gray-800 mt-1" data-testid="texto-etapas-serie">{textoEtapasSerie(m)}</p>
          <div class="overflow-x-auto mt-2">
            <table class="w-full text-sm">
              <thead><tr class="text-left text-xs text-gray-500 border-b">
                <th class="py-1 pr-2">Etapa</th>
                <th class="py-1 pr-2 text-right">Privadas {edicoes[0]}</th><th class="py-1 pr-2 text-right">Privadas {edicoes[edicoes.length - 1]}</th><th class="py-1 pr-2 text-right">Variação</th>
                {#if quadro.some((q) => q.publicas)}<th class="py-1 pr-2 text-right">Públicas {edicoes[0]}</th><th class="py-1 pr-2 text-right">Públicas {edicoes[edicoes.length - 1]}</th><th class="py-1 pr-2 text-right">Variação</th>{/if}
                <th class="py-1 text-right">Crianças no raio (2022)</th>
              </tr></thead>
              <tbody>
                {#each quadro as q (q.etapa)}
                  <tr class="border-b border-gray-100" data-testid="etapa-{q.etapa}">
                    <td class="py-1 pr-2">{q.rotulo}</td>
                    <td class="py-1 pr-2 text-right">{q.privadas?.de == null ? "—" : fmt(q.privadas.de)}</td>
                    <td class="py-1 pr-2 text-right">{q.privadas?.ate == null ? "—" : fmt(q.privadas.ate)}</td>
                    <td class="py-1 pr-2 text-right">{q.privadas?.variacao ? textoVariacao(q.privadas) : "—"}</td>
                    {#if quadro.some((x) => x.publicas)}
                      <td class="py-1 pr-2 text-right">{q.publicas?.de == null ? "—" : fmt(q.publicas.de)}</td>
                      <td class="py-1 pr-2 text-right">{q.publicas?.ate == null ? "—" : fmt(q.publicas.ate)}</td>
                      <td class="py-1 pr-2 text-right">{q.publicas?.variacao ? textoVariacao(q.publicas) : "—"}</td>
                    {/if}
                    <td class="py-1 text-right text-gray-700">{q.criancas == null ? "—" : `${fmt(q.criancas)} (${q.faixa_rotulo})`}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
        </div>
        <div class="flex flex-wrap items-center gap-2 mt-3 text-sm" role="group" aria-label="Etapa da evolução" data-testid="etapa-serie">
          <span class="text-gray-600">Etapa:</span>
          {#each [{ etapa: "total", rotulo: "Total" }, ...ETAPAS_SERIE] as e (e.etapa)}
            <button type="button" aria-pressed={etapaSerie === e.etapa} onclick={() => (etapaSerie = e.etapa)} data-testid="etapa-serie-{e.etapa}"
              class="px-2 py-0.5 rounded-md border {etapaSerie === e.etapa ? 'bg-blue-700 text-white border-blue-700' : 'border-gray-300 text-gray-700'}">{e.rotulo}</button>
          {/each}
        </div>
        <p class="text-sm text-gray-800 mt-2" data-testid="texto-totais-serie">{naEtapa(textoTotaisSerie(mv))}</p>
        {#if m.totais_serie.publicas}<p class="text-sm text-gray-800 mt-1" data-testid="texto-publicas-serie">{naEtapa(textoPublicasSerie(mv))}</p>{/if}
      {/if}
      <div class="overflow-x-auto mt-2">
        <table class="w-full text-sm">
          <thead><tr class="text-left text-xs text-gray-500 border-b">
            <th class="py-1 pr-2"><button type="button" onclick={() => ordenar("escola")}>Escola{seta("escola")}</button></th>
            <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("distancia_m")}>Distância{seta("distancia_m")}</button></th>
            {#if vista === "matriculas"}
              {#each ETAPAS as [k, r] (k)}<th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar(k)}>{r}{seta(k)}</button></th>{/each}
              <th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar("outras")}>Outras modalidades{seta("outras")}</button></th>
              <th class="py-1 text-right"><button type="button" onclick={() => ordenar("total")}>Total{seta("total")}</button></th>
            {:else if vista === "evolucao"}
              {#each edicoes as a (a)}<th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar(`ed:${a}`)}>{a}{seta(`ed:${a}`)}</button></th>{/each}
              <th class="py-1 text-right"><button type="button" onclick={() => ordenar("var")}>Variação {edicoes[0]}–{edicoes[edicoes.length - 1]}{seta("var")}</button></th>
            {:else}
              {#each INDICES as [k, r] (k)}<th class="py-1 pr-2 text-right"><button type="button" onclick={() => ordenar(`idx:${k}`)}>{r}{seta(`idx:${k}`)}</button></th>{/each}
            {/if}
          </tr></thead>
          <tbody>
            {#if vista === "indices" && m.indices_escola}
              <!-- #637: a linha de referência, esta escola -->
              <tr class="border-b border-gray-200 bg-gray-50 font-medium" data-testid="referencia">
                <td class="py-1 pr-2">Esta escola</td><td class="py-1 pr-2 text-right">—</td>
                {#each INDICES as [k] (k)}<td class="py-1 pr-2 text-right">{dec(m.indices_escola?.[k])}</td>{/each}
              </tr>
            {/if}
            {#each concorrentes as c (c.cod_inep)}
              <tr class="border-b border-gray-100" data-testid="concorrente">
                <td class="py-1 pr-2"><a class="text-blue-700 underline" href={`/escola/perfil?inep=${c.cod_inep}`}>{c.escola}</a>
                  {#if c.conveniada}<span class="ml-1 text-xs text-teal-800 bg-teal-50 border border-teal-200 rounded px-1">conveniada</span>{/if}
                  {#if c.categoria}<span class="ml-1 text-xs text-gray-500">{c.categoria}</span>{/if}</td>
                <td class="py-1 pr-2 text-right">{fmt(c.distancia_m)} m</td>
                {#if vista === "matriculas"}
                  {#each ETAPAS as [k] (k)}<td class="py-1 pr-2 text-right">{fmt(c[k])}</td>{/each}
                  <td class="py-1 pr-2 text-right">{fmt(c.outras)}</td>
                  <td class="py-1 text-right">{fmt(c.total)}</td>
                {:else if vista === "evolucao"}
                  {#each edicoes as a (a)}{@const e = c.matriculas_serie?.find((x) => x.ano === a)}<td class="py-1 pr-2 text-right">{e?.total == null ? "—" : fmt(e.total)}</td>{/each}
                  <td class="py-1 text-right {c.variacao ? 'text-gray-900' : 'text-gray-500'}" data-testid="variacao">{textoVariacao(c)}</td>
                {:else}
                  {#each INDICES as [k] (k)}<td class="py-1 pr-2 text-right" data-testid="idx-{k}">{dec(c.indices?.[k])}{marca(c.indices?.[k], m.indices_escola?.[k])}</td>{/each}
                {/if}
              </tr>
            {/each}
          </tbody>
          {#if vista === "evolucao" && m.totais_serie}
            <!-- #781: o total por edição, os concorrentes e o mercado privado inteiro -->
            <tfoot>
              {#each [["concorrentes", "Total dos concorrentes"], ...((m.mesma_mantenedora ?? []).length ? [["mercado", "Mercado privado do raio (com a mesma mantenedora)"]] : [])] as [k, r] (k)}
                {@const linha = mv.totais_serie[k]}
                <tr class="border-t border-gray-300 bg-gray-50 font-medium" data-testid="total-{k}">
                  <td class="py-1 pr-2">{r}</td><td class="py-1 pr-2 text-right">—</td>
                  {#each edicoes as a (a)}{@const e = linha?.serie?.find((x) => x.ano === a)}<td class="py-1 pr-2 text-right">{fmt(e?.total)}</td>{/each}
                  <td class="py-1 text-right">{textoVariacao(linha ?? {})}</td>
                </tr>
              {/each}
              {#if mv.totais_serie.publicas?.redes?.length}
                <!-- #791: as públicas do raio, o total e uma linha por rede -->
                {#each [["total", "Públicas do raio", mv.totais_serie.publicas], ...mv.totais_serie.publicas.redes.map((r) => [r.rede, `  ${ROTULO_REDE_PUBLICA[r.rede] ?? r.rede}`, r])] as [k, r, linha] (k)}
                  <tr class="border-t border-gray-200 {k === 'total' ? 'bg-blue-50 font-medium' : 'text-gray-700'}" data-testid="publicas-{k}">
                    <td class="py-1 pr-2 {k === 'total' ? '' : 'pl-4'}">{r.trim()}</td><td class="py-1 pr-2 text-right">—</td>
                    {#each edicoes as a (a)}{@const e = linha?.serie?.find((x) => x.ano === a)}<td class="py-1 pr-2 text-right">{fmt(e?.total)}</td>{/each}
                    <td class="py-1 text-right">{textoVariacao(linha ?? {})}</td>
                  </tr>
                {/each}
              {/if}
            </tfoot>
          {/if}
        </table>
      </div>
      {#if vista === "evolucao"}
        <p class="text-xs text-gray-500 mt-1" data-testid="nota-evolucao">
          Matrículas da educação básica de cada escola no Censo Escolar (INEP), edições {edicoes.join(", ")}. ▲ ganhou e ▼ perdeu alunos da
          primeira à última edição. Escola sem a edição anterior (nova, ou fora do Censo naquele ano) aparece como "sem a edição anterior",
          nunca como +100%; com menos de 30 alunos na primeira edição, só a diferença em alunos, sem o percentual. É a matrícula declarada,
          não a captação de cada ano.{#if m.totais_serie?.publicas}{" "}As públicas do raio seguem as mesmas regras: só as em
          funcionamento, sem esta escola; as que pararam ou fecharam ficam fora da soma.{/if}{#if m.totais_serie}{" "}O quadro por etapa
          soma as privadas do raio (com a mesma mantenedora) e as públicas; a faixa de idade é do Censo 2022, não tem série e só se aproxima
          da etapa (a creche vai de 0 a 3 anos e a pré-escola de 4 a 5; as duas ficam ao lado da faixa de 0 a 4).{/if}
        </p>
        {#if m.totais_serie?.publicas?.redes?.length}
          <p class="text-xs text-gray-600 mt-1" role="note" data-testid="nota-publicas">
            ⚠️ O Censo conta as matrículas de cada escola e não segue o aluno: a pública que perde ao lado da privada que ganha é uma
            coincidência no período, não a prova de que os alunos mudaram de escola. O número de crianças do raio vem do Censo 2022 e não
            tem série, então não dá para dizer se o ganho veio das públicas ou de mais crianças.
          </p>
        {/if}
      {/if}
      {#if vista === "indices"}
        <p class="text-xs text-gray-500 mt-1" data-testid="nota-indices">
          Índices do EduMaps ({m.indices_versao}), de 0 a 10, calculados do Censo Escolar{#if m.indices_escola}: ▲ acima e ▼ abaixo desta escola
          (= até 0,1 de diferença){/if}. Medem a escola pelo que ela declara ao Censo, não a qualidade percebida pelas famílias;
          escola sem o índice aparece com "—". O método está em <a class="underline" href="/fontes">Fontes e metodologia</a>.
        </p>
      {/if}
    {/if}
    {#if (m.mesma_mantenedora ?? []).length}
      <div class="mt-3" data-testid="mesma-mantenedora">
        <p class="text-sm font-semibold text-gray-800">Da mesma mantenedora (fora dos concorrentes)</p>
        <ul class="text-sm text-gray-700 mt-1">
          {#each m.mesma_mantenedora as c (c.cod_inep)}
            <li><a class="text-blue-700 underline" href={`/escola/perfil?inep=${c.cod_inep}`}>{c.escola}</a> · {fmt(c.distancia_m)} m · {fmt(c.total)} matrículas</li>
          {/each}
        </ul>
        <p class="text-xs text-gray-500 mt-1">O vínculo é pelo CNPJ da mantenedora declarado ao Censo: unidades da mesma marca com outro CNPJ não são ligadas. CNPJ não informado ou inválido (o Censo traz 99999999999999 para milhares de escolas) não liga unidades: a escola fica entre os concorrentes.</p>
      </div>
    {/if}
    <p class="text-xs text-gray-500 mt-2">Conveniada: escola privada com parceria ou convênio com o poder público, como declarado ao Censo (o Censo marca a escola, não a vaga).</p>
  </section>
