<script>
  // src/features/gestor/pages/EquipePage.svelte
  //
  // #1116 (rodada BP, BP-01 da P1): "quem está na equipe da escola segundo a
  // folha, por função e vínculo, e quem da equipe trabalha também em outra
  // escola da rede?". Só a conta da escola (D-BP-1); sem CPF e sem contato
  // (D-BP-2).
  import { onMount } from "svelte";
  import { getEquipeEscola } from "../api/gestorEquipeApi.js";
  import { fetchMe } from "../api/gestorPesquisasApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "../utils/gestorAuth.js";
  import { setSessaoToken } from "../utils/gestorSession.js";
  import GestorLoginCard from "../components/survey/GestorLoginCard.svelte";
  import { Resposta, Secao } from "@/shared/ui";
  import { respostaEscolaEquipe, ondeEquipe, porcento } from "@/features/rede/utils/equipe.js";

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semAcesso = $state(false);
  let error = $state(null);
  let dados = $state(null);
  let inep = $state(null);

  const resposta = $derived(dados?.tem_folha ? respostaEscolaEquipe(dados) : null);

  async function carregar(ano = null) {
    carregando = true;
    error = null;
    precisaLogin = false;
    semAcesso = false;
    try {
      if (!inep) inep = (await fetchMe()).cod_inep;
      dados = await getEquipeEscola(inep, ano);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semAcesso = true;
      else error = err instanceof ApiError ? err.message : "Não foi possível carregar a equipe.";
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

<div class="mx-auto max-w-4xl space-y-2" data-testid="gestor-equipe">
  <header class="flex flex-wrap items-start justify-between gap-3">
    <div>
      <h1 class="text-pagina font-semibold text-tinta">A equipe da escola</h1>
      <p class="mt-1 text-gray-700">Quem está na folha da escola, como a rede declarou ao SIOPE.</p>
    </div>
    <a href="/gestor/painel" class="text-sm text-acao underline underline-offset-2 hover:no-underline">Voltar ao painel</a>
  </header>

  {#if carregando && !dados}
    <p class="text-gray-600">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da escola." />
  {:else if semAcesso}
    <p class="text-gray-700" role="note">Esta página é da conta da escola.</p>
  {:else if error}
    <p class="text-gray-700" role="alert">{error}</p>
  {:else if dados && !dados.tem_folha}
    <p class="text-gray-700" role="note" data-testid="equipe-sem-folha">A folha do SIOPE não traz esta escola. A rede pode ter declarado a equipe só no total da Secretaria, ou a escola não é da rede municipal.</p>
  {:else if dados}
    {#if (dados.anos ?? []).length > 1}
      <label class="text-sm text-gray-700 flex items-center gap-2">Ano da folha
        <select class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="equipe-ano" disabled={carregando}
          value={String(dados.ano)} onchange={(e) => carregar(Number(e.currentTarget.value))}>
          {#each dados.anos as a (a)}<option value={String(a)}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <Resposta frase={resposta.frase} itens={resposta.itens} />

    <div class="overflow-x-auto">
      <table class="text-sm" aria-label="A equipe da escola por função e por vínculo" data-testid="equipe-composicao">
        <thead><tr class="text-left text-xs text-gray-500 border-b">
          <th class="py-1 pr-6">Função</th><th class="py-1 pr-10 text-right">Pessoas</th>
          <th class="py-1 pr-6">Vínculo</th><th class="py-1 text-right">Pessoas</th>
        </tr></thead>
        <tbody>
          {#each [0, 1, 2] as i (i)}
            <tr class="border-b border-gray-100">
              <td class="py-1 pr-6">{dados.escola.funcoes[i].rotulo}</td>
              <td class="py-1 pr-10 text-right tabular-nums">{dados.escola.funcoes[i].n}</td>
              <td class="py-1 pr-6">{dados.escola.vinculos[i].rotulo}</td>
              <td class="py-1 text-right tabular-nums">{dados.escola.vinculos[i].n}</td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-sm text-gray-700">Temporários: {porcento(dados.escola.pct_temporarios)} na escola, {porcento(dados.rede?.pct_temporarios)} nas {dados.rede?.escolas} escolas da rede.</p>

    {#if dados.tambem_em_outra.length}
      <Secao id="equipe-outra" titulo="Quem está também em outra escola" resumo="Para combinar horários e substituições com a outra escola.">
        <ul class="text-sm space-y-1" data-testid="equipe-outra">
          {#each dados.tambem_em_outra as p, i (i)}
            <li data-testid="equipe-outra-pessoa"><span class="font-medium text-tinta">{p.nome}</span>
              <span class="text-gray-700">({p.funcoes.join(", ")}): também em {ondeEquipe({ escolas: p.outras, secretaria: false })}</span></li>
          {/each}
        </ul>
      </Secao>
    {/if}

    <div class="border-t border-regua pt-4 space-y-2 text-sm text-gray-700 max-w-prose">
      <p role="note" data-testid="equipe-aviso">{dados.aviso}</p>
      <p data-testid="equipe-como">Método {dados.metodo}: {dados.como} O CPF não é mostrado, e os nomes ficam só na conta da escola e na da rede.</p>
    </div>
  {/if}
</div>
