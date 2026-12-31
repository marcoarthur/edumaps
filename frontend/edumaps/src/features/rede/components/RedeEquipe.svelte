<script>
  // src/features/rede/components/RedeEquipe.svelte
  //
  // #1116 (rodada BP, BP-01 da P2): "onde a pessoa X está lotada?", "quem
  // está em mais de uma escola?", "quem está só no total da Secretaria?" e
  // a equipe de cada escola. A busca pelo nome fica dentro da rede da conta
  // (D-BP-1); sem CPF e sem contato (D-BP-2).
  import { onMount } from "svelte";
  import { getRedeEquipe } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { Resposta, Secao } from "@/shared/ui";
  import { respostaRedeEquipe, ondeEquipe, porcento, nDe, buscaValida } from "../utils/equipe.js";
  import { itemEfetivosRede } from "@/features/comparar-redes/utils/efetivos.js";   // #1121
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";
  import { csvEquipeEscolas } from "../utils/listasCsv.js";   // #1151

  const MOSTRAR = 15;
  let carregando = $state(true);
  let error = $state(null);
  let dados = $state(null);
  let ano = $state(null);
  let termo = $state("");
  let buscado = $state("");
  let todas = $state({});

  async function ler() {
    carregando = true;
    try {
      dados = await getRedeEquipe({ ano, nome: buscaValida(buscado) ? buscado.trim() : null });
      error = null;
    } catch (err) {
      error = err instanceof ApiError ? err.message : "Não foi possível carregar a equipe da rede.";
    } finally {
      carregando = false;
    }
  }
  function buscar(e) {
    e.preventDefault();
    if (!buscaValida(termo)) return;
    buscado = termo;
    ler();
  }
  function limpar() {
    termo = "";
    buscado = "";
    ler();
  }
  onMount(() => ler());
</script>

{#if carregando && !dados}
  <p class="text-gray-600">Carregando…</p>
{:else if error}
  <p class="text-gray-700" role="alert">{error}</p>
{:else if dados}
  {#if !dados.redes.length}
    <p class="text-gray-700 mt-4" role="note" data-testid="rede-equipe-sem-municipal">A folha do SIOPE é a da rede municipal, e esta conta não tem rede municipal ligada.</p>
  {/if}
  {#each dados.redes as rede (rede.co_municipio)}
    {@const base = respostaRedeEquipe(rede)}
    {@const ef = itemEfetivosRede(rede.efetivos)}
    {@const resp = { frase: base.frase, itens: ef ? [ef, ...base.itens] : base.itens }}
    {@const lista = todas[rede.co_municipio] ? rede.escolas ?? [] : (rede.escolas ?? []).slice(0, MOSTRAR)}
    <div data-testid="rede-equipe-{rede.co_municipio}" class="space-y-2">
      {#if (rede.anos ?? []).length > 1}
        <label class="text-sm text-gray-700 flex items-center gap-2 mt-2">Ano da folha
          <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="rede-equipe-ano" disabled={carregando}
            value={String(rede.ano)} onchange={(e) => { ano = Number(e.currentTarget.value); ler(); }}>
            {#each rede.anos as a (a)}<option value={String(a)}>{a}</option>{/each}
          </select>
        </label>
      {/if}
      <Resposta frase={resp.frase} itens={resp.itens} />

      {#if rede.ano}
        <form class="flex flex-wrap items-end gap-2" onsubmit={buscar} role="search" data-testid="rede-equipe-busca">
          <label class="text-sm text-gray-700 flex flex-col gap-1">Onde a pessoa está na folha
            <input type="search" class="h-9 w-72 max-w-full px-2 rounded-md border border-gray-300 text-sm" bind:value={termo}
              placeholder="Parte do nome, 3 letras ou mais" maxlength="80" data-testid="rede-equipe-termo" />
          </label>
          <button type="submit" class="h-9 px-3 rounded-md bg-acao text-white text-sm disabled:opacity-50" disabled={!buscaValida(termo) || carregando}>Buscar</button>
          {#if buscado}<button type="button" class="h-9 text-sm text-acao underline underline-offset-2" onclick={limpar}>Limpar</button>{/if}
        </form>
        {#if rede.busca}
          <div data-testid="rede-equipe-resultado">
            <p class="text-sm text-gray-700">
              {rede.busca.total === 0 ? `Ninguém na folha de ${rede.municipio} com "${rede.busca.termo}" no nome.`
                : `${rede.busca.total} ${rede.busca.total === 1 ? "pessoa" : "pessoas"} com "${rede.busca.termo}" no nome`
                  + (rede.busca.total > rede.busca.pessoas.length ? ` (as ${rede.busca.pessoas.length} primeiras; escreva mais do nome).` : ".")}
            </p>
            {#if rede.busca.pessoas.length}
              <div class="overflow-x-auto">
                <table class="w-full text-sm" aria-label="Pessoas achadas na folha de {rede.municipio}">
                  <thead><tr class="text-left text-xs text-gray-500 border-b">
                    <th class="py-1 pr-2">Profissional</th><th class="py-1 pr-2">Onde</th>
                    <th class="py-1 pr-2">Função</th><th class="py-1">Vínculo</th>
                  </tr></thead>
                  <tbody>
                    {#each rede.busca.pessoas as p, i (i)}
                      <tr class="border-b border-gray-100 align-top" data-testid="rede-equipe-pessoa">
                        <th scope="row" class="py-1 pr-2 text-left font-normal">{p.nome}</th>
                        <td class="py-1 pr-2 text-gray-700">{ondeEquipe(p)}</td>
                        <td class="py-1 pr-2 text-gray-700">{p.funcoes.join(", ")}</td>
                        <td class="py-1 text-gray-700">{p.vinculos.join(", ")}</td>
                      </tr>
                    {/each}
                  </tbody>
                </table>
              </div>
            {/if}
          </div>
        {/if}

        <Secao id="equipe-escolas-{rede.co_municipio}" titulo="A equipe de cada escola" recolhivel aberta={false}
          resumo="Pessoas por função e a parte de temporários, das escolas com mais temporários para as com menos.">
          <div class="overflow-x-auto">
            <table class="w-full text-sm" aria-label="A equipe das escolas de {rede.municipio}">
              <thead><tr class="text-left text-xs text-gray-500 border-b">
                <th class="py-1 pr-2">Escola</th><th class="py-1 pr-2 text-right">Pessoas</th>
                <th class="py-1 pr-2 text-right">Magistério</th><th class="py-1 pr-2 text-right">Auxiliar</th>
                <th class="py-1 pr-2 text-right">Apoio</th><th class="py-1 pr-2 text-right">Temporários</th>
                <th class="py-1 text-right">Em outra escola</th>
              </tr></thead>
              <tbody>
                {#each lista as e (e.cod_inep)}
                  <tr class="border-b border-gray-100" data-testid="rede-equipe-escola">
                    <th scope="row" class="py-1 pr-2 text-left font-normal">{e.nome}</th>
                    <td class="py-1 pr-2 text-right tabular-nums">{e.pessoas}</td>
                    <td class="py-1 pr-2 text-right tabular-nums">{nDe(e, "magisterio")}</td>
                    <td class="py-1 pr-2 text-right tabular-nums">{nDe(e, "auxiliar")}</td>
                    <td class="py-1 pr-2 text-right tabular-nums">{nDe(e, "apoio")}</td>
                    <td class="py-1 pr-2 text-right tabular-nums">{porcento(e.pct_temporarios)}</td>
                    <td class="py-1 text-right tabular-nums">{e.multi_escola}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
          {#if (rede.escolas ?? []).length > MOSTRAR}
            <button type="button" class="mt-2 text-sm text-acao underline underline-offset-2" data-testid="rede-equipe-todas"
              onclick={() => (todas = { ...todas, [rede.co_municipio]: !todas[rede.co_municipio] })}>
              {todas[rede.co_municipio] ? "Mostrar só as primeiras" : `Mostrar as ${rede.escolas.length} escolas`}
            </button>
          {/if}
          <button type="button" class="mt-2 ml-3 text-sm text-acao underline underline-offset-2" data-testid="rede-equipe-csv"
            onclick={() => { const t = csvEquipeEscolas(rede, dados.metodo); baixarCsv(t.nome, csv(t.cabecalho, t.linhas)); }}>
            Baixar a equipe das escolas (CSV)
          </button>
        </Secao>
      {/if}
    </div>
  {/each}
  {#if dados.estadual_sem_folha}
    <p class="text-sm text-gray-700 mt-3" role="note" data-testid="rede-equipe-estadual">A rede estadual não declara a folha ao SIOPE municipal: fica fora desta página.</p>
  {/if}
  <div class="border-t border-regua pt-4 mt-4 space-y-2 text-sm text-gray-700 max-w-prose">
    <p role="note" data-testid="rede-equipe-aviso">{dados.aviso}</p>
    <p data-testid="rede-equipe-como">Método {dados.metodo}: {dados.como} O CPF não é mostrado e não há contato das pessoas. A busca pelo nome fica dentro da rede desta conta.</p>
  </div>
{/if}
