<!-- src/features/comparar-redes/pages/CompararRedesPage.svelte -->
<script>
  // #648 (QG-04 da P5): "quanto cada rede da UF gasta por aluno, quanto do
  // Fundeb vai para a folha e que resultado tem?". As redes municipais da UF
  // lado a lado, com filtro de porte, numa tabela ordenável e num gráfico de
  // dispersão; cada rede abre o painel de folha e Fundeb dela. Os filtros
  // ficam no endereço (/municipio/comparar-redes?uf=MT&ano=2025&porte=…).
  import { onMount } from "svelte";
  import FonteDado from "@/features/fontes/components/FonteDado.svelte";
  import { ApiError } from "@/shared/api/client.js";
  import { UFS, PORTES, rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { getCompararRedes } from "../api/compararRedesApi.js";
  import RedesDispersao from "../components/RedesDispersao.svelte";
  import { ETAPAS, brl, pct, dec, int, idebDa, avisos, ordenar, resumo, endereco } from "../utils/comparar.js";

  let uf = $state("");
  let ano = $state(null);
  let porte = $state("");
  let etapa = $state("anos_iniciais");
  let dados = $state(null);
  let loading = $state(false);
  let error = $state(null);
  let coluna = $state("folha_por_aluno");
  let sentido = $state("desc");

  const linhas = $derived(ordenar(dados?.redes ?? [], coluna, sentido));
  const frase = $derived(resumo(dados));
  const cob = $derived(dados?.cobertura ?? null);

  const COLUNAS = [
    { id: "municipio", label: "Município", num: false },
    { id: "matriculas", label: "Matrículas", num: true },
    { id: "folha_por_aluno", label: "Folha por aluno", num: true },
    { id: "fundeb_parte_70", label: "Fundeb na folha (70%)", num: true },
    { id: "abaixo_piso", label: "Abaixo do piso", num: true },
    { id: "anos_iniciais", label: "IDEB anos iniciais", num: true },
    { id: "anos_finais", label: "IDEB anos finais", num: true },
  ];

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = id === "municipio" ? "asc" : "desc"; }
  }

  function atualizaEndereco() {
    window.history.replaceState(window.history.state, "", endereco({ uf, ano, porte, etapa }));
  }

  async function carregar() {
    if (!uf) { dados = null; atualizaEndereco(); return; }
    loading = true;
    error = null;
    try {
      dados = await getCompararRedes({ uf, ano, porte: porte || null });
      ano = dados.ano;
      atualizaEndereco();
    } catch (err) {
      dados = null;
      error = err instanceof ApiError ? err.message : "Erro ao carregar as redes.";
    } finally {
      loading = false;
    }
  }

  onMount(() => {
    const p = new URLSearchParams(window.location.search);
    const u = (p.get("uf") ?? "").toUpperCase();
    uf = UFS.includes(u) ? u : "";
    const a = p.get("ano");
    ano = a && /^\d{4}$/.test(a) ? Number(a) : null;
    const pt = p.get("porte");
    porte = PORTES.some((x) => x.id === pt) ? pt : "";
    const e = p.get("etapa");
    etapa = ETAPAS.some((x) => x.id === e) ? e : "anos_iniciais";
    carregar();
  });
</script>

<div class="space-y-6">
  <header>
    <h1 class="text-2xl font-bold text-gray-900">Comparar as redes municipais</h1>
    <p class="text-sm text-gray-600 mt-1">
      Quanto cada rede municipal da UF gasta com a folha por aluno, quanto do Fundeb vai para a folha e qual o IDEB da rede,
      lado a lado. A folha é a declarada pelo município ao SIOPE; só entram as redes com folha carregada no ano.
    </p>
  </header>

  <div class="flex flex-wrap items-end gap-3" data-testid="filtros">
    <label class="text-sm text-gray-600 flex flex-col gap-1">UF
      <select bind:value={uf} onchange={() => { ano = null; carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-uf">
        <option value="">Escolha a UF</option>
        {#each UFS as u (u)}<option value={u}>{u}</option>{/each}
      </select>
    </label>
    {#if (dados?.anos ?? []).length}
      <label class="text-sm text-gray-600 flex flex-col gap-1">Ano da folha
        <select value={ano} onchange={(e) => { ano = Number(e.currentTarget.value); carregar(); }} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-ano">
          {#each dados.anos as a (a)}<option value={a}>{a}</option>{/each}
        </select>
      </label>
    {/if}
    <label class="text-sm text-gray-600 flex flex-col gap-1">Porte do município
      <select bind:value={porte} onchange={carregar} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-porte">
        <option value="">Todos os portes</option>
        {#each PORTES as p (p.id)}<option value={p.id}>{p.label}</option>{/each}
      </select>
    </label>
    <label class="text-sm text-gray-600 flex flex-col gap-1">Etapa do IDEB no gráfico
      <select bind:value={etapa} onchange={atualizaEndereco} class="h-9 px-2 rounded-md border border-gray-300 text-sm bg-white" data-testid="filtro-etapa">
        {#each ETAPAS as e (e.id)}<option value={e.id}>{e.label}</option>{/each}
      </select>
    </label>
  </div>

  {#if !uf}
    <p class="text-sm text-gray-600" data-testid="escolha-uf">Escolha a UF para comparar as redes municipais dela.</p>
  {:else if loading}
    <div class="text-center py-12"><p class="text-gray-500">Carregando as redes…</p></div>
  {:else if error}
    <div class="bg-red-50 border border-red-200 text-red-700 text-sm rounded-md p-4" role="alert">{error}</div>
  {:else if dados}
    {#if cob}
      <p class="text-sm text-gray-800" data-testid="cobertura">
        {cob.com_folha} de {cob.redes_municipais} redes municipais{porte ? ` (${rotuloPorte(porte)})` : ""} de {dados.uf} têm a folha de {dados.ano} na base
        ({int(cob.matriculas_com_folha)} de {int(cob.matriculas)} matrículas municipais).
        {#if cob.com_folha < cob.redes_municipais}As demais ainda não foram carregadas, não estão sem folha.{/if}
      </p>
    {/if}
    {#if frase}<p class="text-sm text-gray-800" data-testid="resumo">{frase}</p>{/if}

    {#if linhas.length}
      <RedesDispersao redes={dados.redes} {etapa} ano={dados.ano} edicao={dados.ideb_edicao?.[etapa] ?? null} />

      <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 overflow-x-auto">
        <h2 class="text-base font-bold text-gray-900 mb-2">As redes, uma por linha</h2>
        <table class="w-full text-sm" data-testid="tabela-redes">
          <thead>
            <tr class="text-left text-gray-500 text-xs">
              {#each COLUNAS as c (c.id)}
                <th class={c.num ? "text-right" : ""} aria-sort={coluna === c.id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
                  <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(c.id)}>
                    {c.label}{coluna === c.id ? (sentido === "asc" ? " ▲" : " ▼") : ""}
                  </button>
                </th>
              {/each}
              <th class="pl-4">Avisos</th>
            </tr>
          </thead>
          <tbody>
            {#each linhas as r (r.codigo_ibge)}
              {@const av = avisos(r)}
              <tr class="border-t border-gray-100 align-top" data-testid="linha-rede">
                <td class="py-1.5">
                  <a class="text-brand-700 underline" href={`/municipio/financeiro?codigo_ibge=${r.codigo_ibge}&ano=${dados.ano}`}>{r.municipio}</a>
                  <span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>
                </td>
                <td class="text-right">{int(r.matriculas)}</td>
                <td class="text-right font-medium">{brl(r.folha_por_aluno)}</td>
                <td class="text-right">{pct(r.fundeb_parte_70)}</td>
                <td class="text-right">{int(r.abaixo_piso)}</td>
                <td class="text-right">{dec(idebDa(r, "anos_iniciais"))}</td>
                <td class="text-right">{dec(idebDa(r, "anos_finais"))}</td>
                <td class="pl-4 text-xs text-amber-900">{av.join("; ")}</td>
              </tr>
            {/each}
          </tbody>
        </table>
        <div class="text-xs text-gray-500 mt-3 space-y-1" data-testid="notas-tabela">
          <p><strong>Folha por aluno</strong>: a folha inteira declarada ao SIOPE no ano (escolas, Secretaria e apoio) dividida pelas
            matrículas da rede municipal no Censo {dados.ano_censo ?? ""}. É a conta do município, não o custo de uma vaga: rede com mais creche custa mais por aluno.</p>
          <p><strong>Fundeb na folha</strong>: a parte da receita do Fundeb do ano (DCA, com a complementação da União) paga na remuneração pela parcela de 70%,
            como o município declara ao SIOPE. Não é a verificação legal do mínimo.</p>
          {#if dados.criterio_parcial?.limite}
            <!-- #650 (QG-05 da P5) -->
            <p data-testid="nota-parcial"><strong>Declaração parcial provável</strong>: a rede com mais de
              {dados.criterio_parcial.base === "uf"
                ? `${dec(dados.criterio_parcial.limite)} alunos por profissional do magistério pago no ano (2,5 vezes a mediana das ${dados.criterio_parcial.n} redes de ${dados.uf} com folha, ${dec(dados.criterio_parcial.mediana)})`
                : "30 alunos por profissional do magistério pago no ano (o corte usado quando a UF tem menos de 10 redes com folha)"}.
              A folha declarada tem poucos profissionais para o tamanho da rede: os números dela devem estar abaixo dos reais, e ela fica fora da frase da faixa.</p>
          {/if}
          <p><strong>Abaixo do piso</strong>: profissionais do magistério com o salário base para 40 horas abaixo do piso no mês típico. Não é a verificação legal do piso.</p>
          <p><strong>IDEB</strong>: média das escolas municipais com nota na edição mais recente da etapa
            {#if dados.ideb_edicao?.anos_iniciais}({dados.ideb_edicao.anos_iniciais}){/if}.</p>
        </div>
      </section>
    {:else}
      <p class="text-sm text-gray-600" data-testid="sem-redes">Nenhuma rede municipal{porte ? " desse porte" : ""} de {dados.uf} tem folha de {dados.ano ?? "algum ano"} na base.</p>
    {/if}

    {#if (dados.sem_folha ?? []).length}
      <details class="text-sm" data-testid="sem-folha">
        <summary class="text-blue-700 cursor-pointer">As {dados.sem_folha.length} redes sem a folha na base</summary>
        <p class="text-xs text-gray-500 mt-1">Da maior para a menor matrícula. A folha é carregada do SIOPE município a município.</p>
        <ul class="mt-1 columns-2 md:columns-3 text-xs text-gray-700">
          {#each dados.sem_folha as s (s.codigo_ibge)}<li>{s.municipio} ({int(s.matriculas)})</li>{/each}
        </ul>
      </details>
    {/if}
  {/if}
  <FonteDado tela="financeiro" class="pt-2" />
</div>
