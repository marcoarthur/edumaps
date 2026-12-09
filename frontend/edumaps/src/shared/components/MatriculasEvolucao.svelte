<!-- src/shared/components/MatriculasEvolucao.svelte -->
<script>
  // #780 (DS-03 da P1/P2): a evolução das matrículas da escola ou da rede nas
  // edições do Censo Escolar, por etapa, com a variação da primeira à última
  // edição. Na rede, as escolas que mais ganharam e mais perderam alunos.
  // Carrega à parte: um erro não derruba a página que o mostra.
  // #789 (DT-02): na escola, a variação da rede dela no município, por etapa;
  // na rede, as outras redes do município.
  // #798 (DU-02): na escola, as escolas públicas vizinhas na mesma etapa.
  import { onMount } from "svelte";
  import MatriculasOutrasRedes from "./MatriculasOutrasRedes.svelte";   // #789
  import MatriculasVizinhas from "./MatriculasVizinhas.svelte";   // #798
  import { variacaoCurta, etapaDa, geracaoDaEscola, textoGeracaoEscola } from "@/shared/utils/matriculasRedes.js";
  // #809 (DV-03): na escola, as crianças da idade do município (creche e pré)

  /** @type {{ carregar: () => Promise<object>, titulo: string, rede?: boolean, vizinhas?: (raio: number) => Promise<object> }} */
  let { carregar, titulo, rede = false, vizinhas = null } = $props();
  let d = $state(null);
  let erro = $state(false);

  const fmt = (v) => (v == null ? "—" : Math.round(Number(v)).toLocaleString("pt-BR"));
  const cap = (s) => (s ? s[0].toUpperCase() + s.slice(1) : "");
  const sinal = (n) => (n > 0 ? `+${fmt(n)}` : n < 0 ? `−${fmt(-n)}` : "0");
  function textoVariacao(e) {
    const v = e.variacao;
    if (!v) return e.variacao_motivo === "sem_edicao_atual" ? "sem a edição atual" : "sem a edição anterior";
    const seta = v.n > 0 ? "▲" : v.n < 0 ? "▼" : "=";
    const pct = v.pct == null ? "" : ` (${v.pct > 0 ? "+" : ""}${Number(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%)`;
    return `${seta} ${sinal(v.n)}${pct}`;
  }

  onMount(async () => {
    try { d = await carregar(); } catch { erro = true; }
  });
</script>

<section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="matriculas-evolucao" data-testid="matriculas-evolucao">
  <h2 id="matriculas-evolucao" class="text-base font-bold text-gray-900">{titulo}{d?.edicoes?.length ? `, ${d.edicoes[0]} a ${d.edicoes[d.edicoes.length - 1]}` : ""}</h2>
  {#if erro}
    <p class="text-sm text-red-700" role="alert">Não foi possível carregar a evolução das matrículas.</p>
  {:else if !d}
    <p class="text-sm text-gray-500">Carregando…</p>
  {:else if !d.edicoes.length || !d.etapas.length}
    <p class="text-sm text-gray-600">Sem a série das matrículas do Censo Escolar.</p>
  {:else}
    {@const tot = d.etapas.find((e) => e.etapa === "total")}
    {#if tot?.variacao}
      <p class="text-sm text-gray-800" data-testid="matriculas-resumo">
        {tot.variacao.n < 0 ? "Perdeu" : tot.variacao.n > 0 ? "Ganhou" : "Manteve"}
        {tot.variacao.n === 0 ? "as matrículas" : `${fmt(Math.abs(tot.variacao.n))} aluno(s)`} de {tot.variacao.de} a {tot.variacao.ate}{tot.variacao.pct == null ? "" : ` (${tot.variacao.pct > 0 ? "+" : ""}${Number(tot.variacao.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%)`}{rede ? `, somando as ${d.n_escolas} escolas da rede` : ""}.{#if d.rede}{@const rt = etapaDa(d.rede, "total")}{#if rt}{" "}<span data-testid="matriculas-resumo-rede">{cap(d.rede.rotulo)} no mesmo período: {variacaoCurta(rt.variacao, rt.variacao_motivo)}.</span>{/if}{/if}
      </p>
    {/if}
    <div class="overflow-x-auto">
      <table class="w-full text-sm" aria-label="Matrículas por etapa e edição">
        <thead><tr class="text-left text-xs text-gray-500 border-b">
          <th class="py-1 pr-2">Etapa</th>
          {#each d.edicoes as a (a)}<th class="py-1 pr-2 text-right">{a}</th>{/each}
          <th class="py-1 text-right">Variação</th>
          {#if d.rede}<th class="py-1 pl-2 text-right" data-testid="col-rede">{cap(d.rede.rotulo)}</th>{/if}
          {#if !rede && d.geracao}<th class="py-1 pl-2 text-right" data-testid="col-geracao">Crianças da idade{d.geracao.municipio?.nome ? ` em ${d.geracao.municipio.nome}` : ""}</th>{/if}
        </tr></thead>
        <tbody>
          {#each d.etapas as e (e.etapa)}
            <tr class="border-b border-gray-100 {e.etapa === 'total' ? 'font-semibold' : ''}" data-testid="etapa-{e.etapa}">
              <th scope="row" class="py-1 pr-2 text-left font-normal {e.etapa === 'total' ? 'font-semibold' : ''}">{e.rotulo}</th>
              {#each e.anos as a (a.ano)}<td class="py-1 pr-2 text-right tabular-nums">{fmt(a.total)}</td>{/each}
              <td class="py-1 text-right">{textoVariacao(e)}</td>
              {#if d.rede}
                {@const er = etapaDa(d.rede, e.etapa)}
                <td class="py-1 pl-2 text-right text-gray-600" data-testid="rede-var-{e.etapa}">{er ? variacaoCurta(er.variacao, er.variacao_motivo) : "—"}</td>
              {/if}
              {#if !rede && d.geracao}
                {@const g = geracaoDaEscola(d, e.etapa)}
                <td class="py-1 pl-2 text-right text-gray-600" data-testid="geracao-var-{e.etapa}">{g && (g.variacao || g.variacao_motivo) ? variacaoCurta(g.variacao, g.variacao_motivo) : "—"}</td>
              {/if}
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    {#if !rede && d.geracao}
      {#each ["creche", "pre_escola"] as et (et)}
        {#if textoGeracaoEscola(d, et)}<p class="text-sm text-gray-800" data-testid="matriculas-geracao-{et}">{textoGeracaoEscola(d, et)}</p>{/if}
      {/each}
      {#if textoGeracaoEscola(d, "creche") || textoGeracaoEscola(d, "pre_escola")}
        <p class="text-xs text-gray-600" role="note" data-testid="matriculas-geracao-aviso">
          ⚠️ As crianças da idade são as nascidas no município inteiro{d.geracao.municipio?.nome ? ` (${d.geracao.municipio.nome})` : ""}, na
          idade da etapa em 31 de março de cada edição, e não as do bairro da escola. {d.geracao.aviso} O Censo também não segue o
          aluno: a escola que perde mais que a geração pode ter perdido alunos para outras escolas ou para fora da cidade, sem que a
          tela saiba qual. Fonte: {d.geracao.fonte}.
        </p>
      {/if}
    {/if}
    {#if rede && (d.ganharam?.length || d.perderam?.length)}
      <div class="grid gap-3 sm:grid-cols-2 text-sm">
        {#each [["ganharam", "As escolas que mais ganharam alunos"], ["perderam", "As escolas que mais perderam alunos"]] as [k, rot] (k)}
          <div data-testid="destaque-{k}">
            <h3 class="text-xs font-semibold text-gray-700 mb-1">{rot}</h3>
            {#if d[k].length}
              <ul class="space-y-0.5">
                {#each d[k] as e (e.cod_inep)}
                  <li><a class="text-blue-700 underline" href={`/escola/panel?inep=${e.cod_inep}`}>{e.nome}</a>
                    <span class="text-gray-600">{fmt(e.de)} → {fmt(e.ate)} ({textoVariacao(e)})</span></li>
                {/each}
              </ul>
            {:else}<p class="text-gray-500">Nenhuma.</p>{/if}
          </div>
        {/each}
      </div>
    {/if}
    {#if rede && d.outras_redes}<MatriculasOutrasRedes dados={d.outras_redes} />{/if}
    {#if !rede && vizinhas}<MatriculasVizinhas carregar={vizinhas} />{/if}
    <p class="text-xs text-gray-500">
      Fonte: {d.fonte}, edições {d.edicoes.join(", ")}. ▲ ganhou e ▼ perdeu alunos da primeira à última edição. Sem a edição anterior, a
      variação não é calculada (nunca +100%); com menos de {d.base_min ?? 30} alunos na primeira edição, só a diferença em alunos. É a
      matrícula declarada ao Censo; o PDDE e o Fundeb seguem a matrícula.{#if d.rede}{" "}A coluna da rede soma todas as escolas dela no município, inclusive esta.{/if}
    </p>
  {/if}
</section>
