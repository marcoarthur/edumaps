<!-- src/features/comparar-redes/components/FundebRedes.svelte -->
<script>
  // #906 (FU-01): o Fundeb de TODAS as redes municipais da UF no exercício
  // dos mínimos, para a pauta "quem depende mais da União". O Fundeb vem do
  // DCA (o inteiro) ou, sem ele, é a base dos 70% declarada no RREO, que pode
  // não incluir toda a complementação: por isso a parte da União no Fundeb
  // só sai com o DCA, e a comparação entre todas as redes é pela
  // complementação por matrícula. Ausência é "—", nunca zero.
  import { normalizar } from "../utils/comparar.js";
  import { rotuloPorte } from "@/features/ranking-recorte/constants.js";
  import { csv, baixarCsv } from "@/features/ranking-recorte/utils/formato.js";

  /** @type {{ minimos: object, uf: string }} */
  let { minimos, uf } = $props();

  let busca = $state("");
  let coluna = $state("complementacao_por_matricula");
  let sentido = $state("desc");

  const f = $derived(minimos?.fundeb);
  const reais = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { style: "currency", currency: "BRL", maximumFractionDigits: 0 }));
  const pctBr = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);
  const ORIGEM = { dca: "receita (DCA)", base_declarada: "base dos 70% declarada" };

  const linhas = $derived.by(() => {
    const l = (minimos?.redes ?? []).filter((r) => !busca.trim() || normalizar(r.municipio).includes(normalizar(busca.trim())));
    const c = coluna;
    return [...l].sort((a, b) => {
      if (c === "municipio") return sentido === "asc" ? a.municipio.localeCompare(b.municipio) : b.municipio.localeCompare(a.municipio);
      const va = a.fundeb?.[c], vb = b.fundeb?.[c];
      if (va == null && vb == null) return a.municipio.localeCompare(b.municipio);
      if (va == null) return 1;   // sem dado sempre por último
      if (vb == null) return -1;
      return sentido === "asc" ? va - vb : vb - va;
    });
  });

  function ordenarPor(id) {
    if (coluna === id) sentido = sentido === "asc" ? "desc" : "asc";
    else { coluna = id; sentido = id === "municipio" ? "asc" : "desc"; }
  }

  const COLS = [
    ["municipio", "Município", false],
    ["valor", "Fundeb", true],
    ["fundeb_por_matricula", "Fundeb por matrícula", true],
    ["complementacao", "Complementação da União", true],
    ["complementacao_por_matricula", "Complementação por matrícula", true],
    ["parte_uniao_pct", "Parte da União no Fundeb", true],
  ];

  function exportar() {
    const cab = ["Código IBGE", "Município", "Porte", "Fundeb (R$)", "Origem do Fundeb", "Matrículas que o Fundeb do município paga",
      "Delas, da rede municipal", "Delas, das conveniadas com o município", "Fundeb por matrícula (R$)",
      "Complementação da União (R$)", "Fonte da complementação", "Complementação por matrícula (R$)", "Parte da União no Fundeb (%)"];
    const ls = linhas.map((r) => {
      const x = r.fundeb ?? {};
      return [r.codigo_ibge, r.municipio, rotuloPorte(r.porte), x.valor, ORIGEM[x.origem] ?? "", x.matriculas, x.matriculas_rede,
        x.matriculas_conveniadas, x.fundeb_por_matricula,
        x.complementacao, x.fonte_complementacao ?? "", x.complementacao_por_matricula, x.parte_uniao_pct];
    });
    ls.push([], [`Fonte: ${f.fonte} Exercício ${f.exercicio}. Método ${f.metodo}.`],
      ["A base dos 70% declarada pode não incluir toda a complementação da União: a parte da União no Fundeb só com a receita do DCA."],
      ["Por matrícula: as matrículas que o Fundeb do município paga (a rede municipal e as conveniadas com o município), no Censo mais recente, sem os fatores de ponderação do Fundeb (uma aproximação)."]);
    if (f.precisao) ls.push([f.precisao.texto]);
    baixarCsv(`fundeb-${uf}-${f.exercicio}.csv`, csv(cab, ls));
  }
</script>

{#if f}
  <section class="bg-white border border-gray-200 rounded-card shadow-card p-5 space-y-3" aria-labelledby="fundeb-redes" data-testid="fundeb-redes">
    <div class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <h2 id="fundeb-redes" class="text-base font-bold text-gray-900">O Fundeb das redes municipais ({f.exercicio})</h2>
        <p class="text-sm text-gray-700" data-testid="fundeb-cobertura">
          De {f.n_redes} redes municipais de {uf}: {f.n_dca} com a receita do Fundeb (DCA), {f.n_base_declarada} com a base dos 70% declarada e
          {f.n_sem} sem dado. {f.n_com_complementacao} receberam complementação da União.
        </p>
      </div>
      <div class="flex flex-wrap items-end gap-2">
        <label class="text-xs text-gray-600 flex flex-col gap-1">Buscar município
          <input type="search" bind:value={busca} class="h-8 px-2 rounded-md border border-gray-300 text-sm bg-white w-44" /></label>
        <button type="button" onclick={exportar} class="h-8 px-3 rounded-md bg-gray-200 text-gray-800 text-sm hover:bg-gray-300">Baixar CSV</button>
      </div>
    </div>
    <div class="overflow-x-auto max-h-[28rem] overflow-y-auto">
      <table class="w-full text-sm" aria-label="O Fundeb das redes municipais">
        <thead class="sticky top-0 bg-white">
          <tr class="text-left text-gray-500 text-xs">
            {#each COLS as [id, label, num] (id)}
              <th class={num ? "text-right" : ""} aria-sort={coluna === id ? (sentido === "asc" ? "ascending" : "descending") : "none"}>
                <button type="button" class="hover:text-gray-900" onclick={() => ordenarPor(id)}>{label}{coluna === id ? (sentido === "asc" ? " ▲" : " ▼") : ""}</button>
              </th>
            {/each}
          </tr>
        </thead>
        <tbody>
          {#each linhas as r (r.codigo_ibge)}
            {@const x = r.fundeb ?? {}}
            <tr class="border-t border-gray-100" data-testid="linha-fundeb">
              <th scope="row" class="py-1.5 text-left font-normal">
                <a class="text-brand-700 underline" href={`/municipio/dinheiro?codigo_ibge=${r.codigo_ibge}`}>{r.municipio}</a>
                <span class="block text-xs text-gray-500">{rotuloPorte(r.porte)}</span>
              </th>
              <td class="text-right tabular-nums">{reais(x.valor)}{#if x.origem}<span class="block text-xs text-gray-500">{ORIGEM[x.origem]}</span>{/if}</td>
              <td class="text-right tabular-nums">{reais(x.fundeb_por_matricula)}{#if x.matriculas_conveniadas}<span class="block text-xs text-gray-500" data-testid="fundeb-conveniadas">com {x.matriculas_conveniadas.toLocaleString("pt-BR")} em conveniadas</span>{/if}</td>
              <td class="text-right tabular-nums">{reais(x.complementacao)}{#if x.fonte_complementacao}<span class="block text-xs text-gray-500">{x.fonte_complementacao}</span>{/if}</td>
              <td class="text-right tabular-nums">{reais(x.complementacao_por_matricula)}</td>
              <td class="text-right tabular-nums">{pctBr(x.parte_uniao_pct)}</td>
            </tr>
          {:else}
            <tr><td colspan="6" class="py-2 text-gray-500">Nenhuma rede com o filtro.</td></tr>
          {/each}
        </tbody>
      </table>
    </div>
    <p class="text-xs text-gray-500">
      O Fundeb é a receita realizada que o município informou ao Tesouro (DCA) ou, sem ela, a base dos 70% que ele declarou no RREO (o valor aplicado
      na remuneração sobre o percentual). A base declarada pode não incluir toda a complementação da União; por isso a parte da União no Fundeb só
      aparece com o DCA, e a comparação entre todas as redes é pela complementação por matrícula. Por matrícula: as matrículas que o Fundeb do
      município paga, a rede municipal e as conveniadas com o município, no Censo Escolar mais recente, sem os fatores de ponderação do Fundeb
      (uma aproximação). "—" é ausência de dado, nunca zero. Fonte: {f.fonte} Método {f.metodo}.
    </p>
    {#if f.precisao}<p class="text-xs text-gray-500" data-testid="fundeb-precisao">{f.precisao.texto}</p>{/if}
  </section>
{/if}
