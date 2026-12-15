<!-- src/features/rede/pages/RedeIdebEsperadoPage.svelte -->
<script>
  // #697 (épico #689, RF-006): o IDEB das escolas da rede contra o esperado
  // pelo contexto (o INSE dos alunos e a localização). Só com a conta da rede
  // (D5). A faixa vem do erro do modelo; a lista é alfabética, nunca por
  // resíduo; o aviso diz que a diferença não é efeito da escola.
  // v2 (#889, #890): onde a escola perde (aprendizado ou fluxo) e a faixa nas
  // edições anteriores, com a persistência.
  import { onMount } from "svelte";
  import { getRedeIdebEsperado } from "../api/redeApi.js";
  import { ApiError } from "@/shared/api/client.js";
  import { restaurarSessao } from "@/features/gestor/utils/gestorAuth.js";
  import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
  import GestorLoginCard from "@/features/gestor/components/survey/GestorLoginCard.svelte";

  const COR = { acima: "bg-sky-100 text-sky-900", dentro: "bg-gray-100 text-gray-800", abaixo: "bg-amber-100 text-amber-900" };
  const ROT_VAR = { inse: "pelo INSE dos alunos", rural: "pela localização (rural)" };
  const num = (v, c = 1) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: c, maximumFractionDigits: c }));
  const CASO_CURTO = { aprendizado: "aprendizado", fluxo: "fluxo", os_dois: "os dois" };
  const anteriores = (s) => (s.edicoes ?? []).map((h) => `${h.ano}: ${h.faixa}`).join(" · ");
  const sinal = (v) => (v == null ? "—" : `${v > 0 ? "+" : v < 0 ? "−" : ""}${num(Math.abs(v))}`);

  let carregando = $state(true);
  let precisaLogin = $state(false);
  let semPermissao = $state(false);
  let error = $state(null);
  let dados = $state(null);

  async function carregar() {
    carregando = true; error = null; precisaLogin = false; semPermissao = false;
    try { dados = await getRedeIdebEsperado(); }
    catch (err) {
      if (err instanceof ApiError && err.status === 401) precisaLogin = true;
      else if (err instanceof ApiError && err.status === 403) semPermissao = true;
      else error = "Não foi possível carregar o IDEB esperado da rede.";
    } finally { carregando = false; }
  }

  async function onLogin(sessao) {
    setSessaoToken(sessao.token);
    restaurarSessao();
    await carregar();
  }

  onMount(() => { restaurarSessao(); carregar(); });
</script>

<div class="space-y-6 max-w-5xl mx-auto">
  <header class="flex flex-wrap items-center justify-between gap-3">
    <div>
      <h1 class="text-2xl font-bold text-gray-900">O IDEB das escolas e o esperado pelo contexto</h1>
      <p class="text-sm text-gray-600 mt-1">
        Para cada escola, o IDEB que escolas com alunos de nível socioeconômico parecido e na mesma localização costumam ter na UF, e
        se a escola está dentro, acima ou abaixo disso. Só a conta da rede vê esta página.
      </p>
    </div>
    <a href="/rede" class="px-4 py-2 rounded-md bg-gray-200 text-gray-700 text-sm font-medium hover:bg-gray-300">← Rede</a>
  </header>

  {#if carregando}
    <p class="text-gray-500">Carregando…</p>
  {:else if precisaLogin}
    <GestorLoginCard onLogin={onLogin} mensagem="Entre com a conta da rede." />
  {:else if semPermissao}
    <div class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-4">Esta página é das contas de rede (secretarias).</div>
  {:else if error}
    <div class="rounded-md bg-red-50 border border-red-200 text-red-700 text-sm p-4">{error}</div>
  {:else if dados}
    <p class="rounded-md bg-amber-50 border border-amber-200 text-amber-900 text-sm p-3" data-testid="aviso-esperado">{dados.aviso}</p>
    {#each dados.redes as r (`${r.tp_dependencia}-${r.co_municipio}`)}
      <section class="space-y-4" aria-label={`Rede ${r.rede} de ${r.municipio}`}>
        <h2 class="text-lg font-semibold text-gray-900">Rede {r.rede} de {r.municipio} ({r.uf})</h2>
        {#each r.etapas as e (e.etapa)}
          <div class="rounded-card bg-white border border-gray-200 shadow-card p-4 space-y-3" data-testid="esperado-etapa">
            <h3 class="text-base font-semibold text-gray-900 capitalize">{e.rotulo} · IDEB {e.ano}</h3>
            {#if e.sem_modelo}
              <p class="text-sm text-gray-700" data-testid="sem-modelo">{e.sem_modelo}</p>
            {:else}
              <p class="text-sm text-gray-800" data-testid="frase-esperado">{e.frase}</p>
              {#if e.aviso_fraco}<p class="text-xs text-amber-900" data-testid="aviso-fraco">{e.aviso_fraco}</p>{/if}
              {#if e.frase_abaixo}<p class="text-sm text-gray-800" data-testid="frase-abaixo">{e.frase_abaixo}</p>{/if}
              {#if e.aviso_edicoes}<p class="text-xs text-gray-600" data-testid="aviso-edicoes">{e.aviso_edicoes}</p>{/if}
              <ul class="flex flex-wrap gap-2 text-xs" aria-label="Escolas por faixa">
                {#each ["acima", "dentro", "abaixo"] as f (f)}
                  <li class={`px-2 py-1 rounded ${COR[f]}`}><strong>{e.contagem[f]}</strong> {dados.faixas[f]}</li>
                {/each}
                {#if e.sem_dado}<li class="px-2 py-1 rounded bg-gray-50 text-gray-600"><strong>{e.sem_dado}</strong> sem o INSE (sem faixa)</li>{/if}
              </ul>
              <div class="overflow-x-auto">
                <table class="w-full text-sm" aria-label={`IDEB e esperado, ${e.rotulo}, ${e.ano}`}>
                  <thead class="text-xs text-gray-600 bg-gray-50">
                    <tr><th scope="col" class="text-left px-2 py-1">Escola (ordem alfabética)</th>
                      <th scope="col" class="text-right px-2 py-1">IDEB</th>
                      <th scope="col" class="text-right px-2 py-1">Esperado</th>
                      <th scope="col" class="text-right px-2 py-1">Diferença</th>
                      <th scope="col" class="text-left px-2 py-1">Faixa</th>
                      <th scope="col" class="text-left px-2 py-1" title="Onde o IDEB perde: no aprendizado (a nota do SAEB) ou no fluxo (a reprovação e o abandono)">Onde perde</th>
                      <th scope="col" class="text-left px-2 py-1" title="A faixa nas edições anteriores, cada uma com o modelo da própria edição">Nas edições</th></tr>
                  </thead>
                  <tbody>
                    {#each e.escolas as s (s.id_escola)}
                      <tr class="border-t border-gray-100">
                        <th scope="row" class="text-left font-normal px-2 py-1"><a class="text-blue-700 hover:underline" href={`/escola/panel?inep=${s.id_escola}`}>{s.nome}</a></th>
                        <td class="text-right px-2 py-1">{num(s.ideb)}</td>
                        {#if s.faixa}
                          <td class="text-right px-2 py-1">{num(s.esperado)}</td><td class="text-right px-2 py-1">{sinal(s.diferenca)}</td>
                          <td class="px-2 py-1"><span class={`px-1.5 py-0.5 rounded text-xs ${COR[s.faixa]}`}>{dados.faixas[s.faixa]}</span></td>
                          <td class="px-2 py-1 text-xs" data-testid="onde-perde">{s.caso ? CASO_CURTO[s.caso] : "—"}</td>
                          <td class="px-2 py-1 text-xs" data-testid="persistencia" title={anteriores(s)}>
                            {#if s.persistencia}
                              <span class={s.persistencia.persistente && s.faixa === "abaixo" ? "font-semibold text-amber-900" : "text-gray-700"}>{s.persistencia.rotulo}</span>
                            {:else}<span class="text-gray-500">só esta edição tem modelo</span>{/if}
                          </td>
                        {:else}
                          <td class="text-right px-2 py-1">—</td><td class="text-right px-2 py-1">—</td><td class="px-2 py-1 text-xs text-gray-500" colspan="3">{s.motivo}</td>
                        {/if}
                      </tr>
                    {/each}
                  </tbody>
                </table>
              </div>
              <p class="text-xs text-gray-500" data-testid="modelo-esperado">
                O modelo: regressão linear do IDEB {e.modelo.variaveis.map((v) => ROT_VAR[v] ?? v).join(" e ")}, com {e.modelo.escolas}
                escolas {r.rede === "municipal" ? "municipais" : "estaduais"} de {e.modelo.uf}; R² {num(e.modelo.r2, 2)}, erro de {num(e.modelo.erro, 2)} ponto.
                "Acima" e "abaixo" quando a diferença passa do erro do modelo. "Onde perde" segue a leitura do IDEB em aprendizado e fluxo
                (o fluxo tira 0,3 ponto ou mais: fluxo; com a nota também abaixo da mediana da rede no município: os dois). "Nas edições":
                a faixa em cada edição, com o modelo daquela edição; uma edição só diz pouco. Fonte: {dados.fonte}. Método {dados.versao}.
              </p>
            {/if}
          </div>
        {/each}
      </section>
    {/each}
  {/if}
</div>
