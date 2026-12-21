<script>
  // src/features/gestor/pages/AutoavaliacaoPage.svelte
  //
  // #1033 (rodada OP, OP-07): "como a nossa comunidade avalia a escola, e o
  // que vamos fazer primeiro?". O painel da autoavaliação pelo Indique: a cor
  // que o coletivo deu a cada indicador, ano a ano, para expor na escola. O
  // registro fica numa página própria. Sem nota e sem comparação com outras
  // escolas: o Indique não é ranking.
  import { onMount } from "svelte";
  import { getAutoavaliacoes } from "../api/gestorAutoavaliacaoApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Resposta, Secao } from "@/shared/ui";
  import CorMarca from "@/features/autoavaliacao/components/CorMarca.svelte";
  import { COR, CORES, chave, anoDe, respostaEscola } from "@/features/autoavaliacao/utils/autoavaliacao.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let dados = $state(null);
  let comoFazerAberta = $state(false);

  const resposta = $derived(dados ? respostaEscola(dados) : null);
  const atual = $derived(dados ? anoDe(dados, dados.ano_atual) : null);
  // o painel mostra até os três anos mais recentes, lado a lado
  const anos = $derived(dados?.anos?.slice(0, 3) ?? []);

  async function carregar() {
    carregando = !dados;
    error = null;
    precisaLogin = semAcesso = false;
    try {
      const me = await fetchMe();
      dados = await getAutoavaliacoes(me.cod_inep);
      // sem nenhum ano registrado, o "como fazer" já vem aberto
      comoFazerAberta = !dados.anos?.length;
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar a autoavaliação.";
    } finally {
      carregando = false;
    }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => {
    restaurarSessao();
    carregar();
  });
</script>

<div class="mx-auto max-w-5xl space-y-2" data-testid="gestor-autoavaliacao">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <p class="text-sm text-gray-600">A escola</p>
      <h1 class="text-pagina font-semibold text-tinta">A autoavaliação da escola</h1>
    </div>
    <a href="/gestor/painel" class="text-sm text-acao underline underline-offset-2 hover:no-underline print:hidden">Voltar ao painel</a>
  </header>

  {#if carregando}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <p class="text-gray-700" role="note">Esta página é da conta da escola.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if dados}
    <Resposta frase={resposta.frase} itens={resposta.itens} />

    <p class="flex flex-wrap gap-x-4 gap-y-1 print:hidden">
      <a class="rounded bg-acao px-3 py-1.5 text-sm font-medium text-white hover:opacity-90"
        href="/gestor/autoavaliacao/{dados.ano_atual}/editar" data-testid="autoavaliacao-registrar">
        {atual ? (atual.situacao === "concluida" ? `Ver o registro de ${dados.ano_atual}` : `Continuar o registro de ${dados.ano_atual}`) : `Registrar a autoavaliação de ${dados.ano_atual}`}
      </a>
      {#if anos.length}
        <button type="button" class="text-sm text-acao underline underline-offset-2 hover:no-underline" onclick={() => window.print()}
          data-testid="autoavaliacao-imprimir">Imprimir o painel para expor na escola</button>
      {/if}
    </p>

    {#if anos.length}
      <Secao id="autoavaliacao-painel" titulo="O painel da escola">
        <p class="text-sm text-gray-700 max-w-prose">
          A cor que a comunidade deu a cada dimensão e indicador. Se o plano de ação funciona, as cores melhoram de um ano
          para o outro.
        </p>
        <p class="mt-2 flex flex-wrap gap-x-4 text-sm" data-testid="autoavaliacao-legenda">
          {#each CORES as c (c)}<span><CorMarca cor={c} />: {COR[c].sentido}</span>{/each}
        </p>
        <div class="mt-3 overflow-x-auto">
          <table class="w-full text-sm" data-testid="autoavaliacao-painel">
            <thead>
              <tr class="text-left text-gray-600">
                <th class="py-1 pr-3 font-medium">Dimensão e indicador</th>
                {#each anos as a (a.ano)}<th class="py-1 px-2 font-medium whitespace-nowrap">{a.ano}{a.situacao === "concluida" ? "" : " (em registro)"}</th>{/each}
              </tr>
            </thead>
            <tbody>
              {#each dados.catalogo.dimensoes as d (d.numero)}
                <tr class="border-t border-regua bg-gray-50 print:bg-white" data-testid="painel-dimensao">
                  <th scope="row" class="py-1.5 pr-3 text-left font-semibold text-tinta">{d.numero}. {d.nome}</th>
                  {#each anos as a (a.ano)}<td class="py-1.5 px-2"><CorMarca cor={a.cores[chave(d.numero, 0)]} /></td>{/each}
                </tr>
                {#each d.indicadores as i (i.numero)}
                  <tr class="border-t border-regua/60">
                    <th scope="row" class="py-1 pr-3 pl-4 text-left font-normal text-gray-800">{d.numero}.{i.numero} {i.nome}</th>
                    {#each anos as a (a.ano)}<td class="py-1 px-2"><CorMarca cor={a.cores[chave(d.numero, i.numero)]} rotulo={false} /></td>{/each}
                  </tr>
                {/each}
              {/each}
            </tbody>
          </table>
        </div>
      </Secao>
    {/if}

    <Secao id="autoavaliacao-como" titulo="Como fazer a autoavaliação" recolhivel bind:aberta={comoFazerAberta}
      resumo="A comunidade discute em grupos, dá as cores e decide as prioridades; a escola registra aqui.">
      <ol class="list-decimal space-y-1 pl-5 text-gray-800 max-w-prose" data-testid="autoavaliacao-passos">
        <li>Baixe o caderno oficial e escolha quem coordena (o Conselho Escolar, por exemplo).</li>
        <li>Forme grupos com todos os segmentos: professores, funcionários, famílias, estudantes e comunidade.</li>
        <li>Cada grupo discute as perguntas do caderno e decide a cor de cada indicador e da dimensão. Não é uma média: é o que o grupo decide, e a divergência também se registra.</li>
        <li>Na plenária, os grupos apresentam as cores e a escola define as prioridades.</li>
        <li>Registre aqui as cores, o porquê e as prioridades, e leve as prioridades ao plano de gestão.</li>
        <li>O que não depende só da escola pode ir à secretaria: marque "encaminhar à secretaria" no indicador.</li>
      </ol>
      <p class="mt-2 text-sm text-gray-700">
        Antes do dia, a escola pode ouvir a comunidade com uma <a class="text-acao underline underline-offset-2 hover:no-underline" href="/gestor/pesquisas">pesquisa</a>.
        A pesquisa ajuda a discussão, mas não dá a cor.
      </p>
    </Secao>

    <p class="border-t border-regua pt-4 text-sm text-gray-700 max-w-prose" data-testid="autoavaliacao-fonte">
      {dados.catalogo.fonte}
      <a class="text-acao underline underline-offset-2 hover:no-underline print:hidden" href={dados.catalogo.link} target="_blank" rel="noopener noreferrer">O caderno no site do Unicef</a>.
      {dados.catalogo.licenca} A secretaria vê só o retrato da rede, sem o nome da escola, e o que a escola encaminhar a ela.
    </p>
  {/if}
</div>
