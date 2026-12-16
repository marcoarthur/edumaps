// src/features/comparar-redes/utils/comparar.test.js
import { describe, it, expect } from "vitest";
import { leiturasRede, contagemLeituras, textoContagem, ordenarPorLeituras, entregaPersistente, textoPersistencia, colunaPersistencia, textoRegraPersistencia, idebEscolas, idebOrigem, idebVariacao, textoVariacaoIdeb, motivoSemVariacao, fraseVariacaoIdeb, partesVariacao, textoPartesVariacao, tituloPartesVariacao, textoIdebEscolas, textoIdebCelula, fraseIdebUmaEscola, resisteDuas, textoResumoQuadro, textoInseParecido, soComInseParecido, textoRegraInseParecido, textoInse, inseBaixo, textoInseQuadro, fraseInseMarcadas, foraDaAvaliacao, alcance, textoAlcance, textoMotivoFora, cortesPorte, linhasCortes, textoRegraCortes, brlCorte, idebCorte, excluidaPelaEstimativa, excluidasPelaEstimativa, textoExcluida, fragil, textoPeso, textoDependencia, temEstimada, avisos, ordenar, resumo, raio, endereco, anoCompleto, idebDa, textoParcial, quantil, faixaCentral, foraDaFaixa, textoFaixa, vsMediana, normalizar, posicionarNomes, textoPiso, marcada, vsIdeb, textoCriterioGasta, tabelaComparacao, nomeCsvComparacao } from "./comparar.js";

const R = (o) => ({ codigo_ibge: "1", municipio: "X", meses: 12, meses_incompletos: [], fundeb_parte_70: 70, ...o });

describe("comparar redes (#648)", () => {
  it("os avisos de comparação", () => {
    expect(avisos(R({}))).toEqual([]);
    expect(avisos(R({ meses: 5, meses_incompletos: [9, 10], comparavel_ano_anterior: false, fundeb_parte_70: null })))
      .toEqual(["5 de 12 meses por escola", "estimados no mês típico: set, out", "declaração mudou no ano", "sem DCA do Fundeb no ano"]);
  });

  it("ano completo: 12 meses e nenhum pela metade", () => {
    expect(anoCompleto(R({}))).toBe(true);
    expect(anoCompleto(R({ meses_incompletos: [3] }))).toBe(false);
    expect(anoCompleto(R({ meses: 11 }))).toBe(false);
  });

  it("ordena com os vazios no fim, nos dois sentidos", () => {
    const l = [R({ codigo_ibge: "a", folha_por_aluno: 5 }), R({ codigo_ibge: "b", folha_por_aluno: null }), R({ codigo_ibge: "c", folha_por_aluno: 9 })];
    expect(ordenar(l, "folha_por_aluno", "desc").map((r) => r.codigo_ibge)).toEqual(["c", "a", "b"]);
    expect(ordenar(l, "folha_por_aluno", "asc").map((r) => r.codigo_ibge)).toEqual(["a", "c", "b"]);
    const m = [R({ municipio: "Sinop" }), R({ municipio: "Cáceres" }), R({ municipio: "Cuiabá" })];
    expect(ordenar(m, "municipio", "asc").map((r) => r.municipio)).toEqual(["Cáceres", "Cuiabá", "Sinop"]);
    const i = [R({ codigo_ibge: "a", ideb: { anos_iniciais: { ideb: 5.1 } } }), R({ codigo_ibge: "b", ideb: { anos_iniciais: { ideb: 6.5 } } })];
    expect(ordenar(i, "anos_iniciais").map((r) => r.codigo_ibge)).toEqual(["b", "a"]);
    expect(idebDa(i[0], "anos_finais")).toBeNull();
  });

  it("o resumo: a faixa e as redes com o ano pela metade", () => {
    const d = { redes: [
      R({ municipio: "Cuiabá", folha_por_aluno: 8239 }),
      R({ municipio: "Rondonópolis", folha_por_aluno: 5427, meses: 5 }),
      R({ municipio: "Sinop", folha_por_aluno: 8204, meses_incompletos: [2] }),
    ] };
    expect(resumo(d)).toBe("Entre as 3 redes com folha, a folha por aluno vai de R$ 5.427 (Rondonópolis) a R$ 8.239 (Cuiabá), "
      + "1,5 vez a menor. 2 têm mês pela metade ou faltando no ano: nelas, a folha por aluno é estimada, com esses meses no mês típico da rede.");
    expect(resumo({ redes: [R({ folha_por_aluno: 1 })] })).toBe("");
  });

  it("#650: a declaração parcial provável e a nota do Fundeb nos avisos", () => {
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf", n: 141 };
    expect(textoParcial(p)).toBe("declaração parcial provável: 109,1 alunos por profissional do magistério (15 para 1.637 alunos; mediana da UF: 12,6)");
    expect(avisos(R({ declaracao_parcial: p, fundeb_nota: "abaixo_50" }))).toEqual([textoParcial(p),
      "Fundeb na folha abaixo de 50%: confira no painel da rede"]);
    expect(avisos(R({ fundeb_nota: "acima_100" }))).toEqual(["Fundeb na folha acima de 100%: pode ser saldo do ano anterior ou erro de declaração"]);
    expect(textoParcial({ ...p, base: "fixo" })).toContain("corte fixo: 30");
  });

  it("#650: a declaração parcial fica fora da faixa, e a frase diz", () => {
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf" };
    const d = { redes: [
      R({ municipio: "Cuiabá", folha_por_aluno: 8239 }),
      R({ municipio: "Sinop", folha_por_aluno: 8204 }),
      R({ municipio: "Rosário Oeste", folha_por_aluno: 1611, declaracao_parcial: p }),
      R({ municipio: "Jangada", folha_por_aluno: 5087, declaracao_parcial: p }),
    ] };
    expect(resumo(d)).toBe("Entre as 2 redes com folha, a folha por aluno vai de R$ 8.204 (Sinop) a R$ 8.239 (Cuiabá), 1,0 vez a menor."
      + " Rosário Oeste e Jangada ficam fora da faixa: declaração parcial provável (poucos profissionais do magistério para o tamanho da rede).");
  });

  it("#651: quantis, a faixa central e quem fica bem fora dela", () => {
    expect(quantil([1, 2, 3, 4, 5], 0.5)).toBe(3);
    expect(quantil([1, 2, 3, 4], 0.25)).toBe(1.75);
    expect(quantil([], 0.5)).toBeNull();
    const pt = (c, f, i, o = {}) => R({ codigo_ibge: c, municipio: c, folha_por_aluno: f, ideb: { anos_iniciais: { ideb: i } }, ...o });
    const redes = [pt("a", 8000, 5.5), pt("b", 8200, 5.6), pt("c", 8400, 5.8), pt("d", 8600, 6.0), pt("e", 16000, 5.7),
      pt("p", 1600, 4.7, { declaracao_parcial: { razao: 109 } })];
    const f = faixaCentral(redes, "anos_iniciais");
    expect(f.n).toBe(5);   // sem a de declaração parcial
    expect([f.x.p25, f.x.med, f.x.p75]).toEqual([8200, 8400, 8600]);
    expect(foraDaFaixa(redes[4], f, "anos_iniciais")).toBe(true);    // 16.000 > 8.600 + 1,5 × 400
    expect(foraDaFaixa(redes[0], f, "anos_iniciais")).toBe(false);
    expect(foraDaFaixa(redes[5], f, "anos_iniciais")).toBe(false);   // a parcial tem marca própria
    expect(faixaCentral(redes.slice(0, 3), "anos_iniciais")).toBeNull();
    expect(textoFaixa(f, "anos_iniciais")).toBe("A faixa sombreada é a metade central das 5 redes: folha por aluno de R$ 8.200 a R$ 8.600"
      + " (mediana R$ 8.400) e IDEB dos anos iniciais de 5,6 a 5,8 (mediana 5,7)."
      + " Têm o nome as redes bem fora dela (a mais de 1,5 vez a largura da faixa) e as de declaração parcial provável.");
  });

  it("#651: a diferença para a mediana, a busca sem acento e o destaque no endereço", () => {
    expect([vsMediana(73.3), vsMediana(-2.3), vsMediana(0), vsMediana(null)]).toEqual(["+73,3%", "−2,3%", "0%", "—"]);
    expect(normalizar("Poconé")).toBe("pocone");
    expect(endereco({ uf: "MT", ano: 2025, destaque: "5103403" })).toBe("/municipio/comparar-redes?uf=MT&ano=2025&destaque=5103403");
    const l = [R({ codigo_ibge: "a", vs_mediana_porte: -2 }), R({ codigo_ibge: "b", vs_mediana_porte: 70 }), R({ codigo_ibge: "c", vs_mediana_porte: null })];
    expect(ordenar(l, "vs_mediana_porte").map((r) => r.codigo_ibge)).toEqual(["b", "a", "c"]);
  });

  it("#651: os nomes sem sobrepor, dentro da área, com o destaque primeiro", () => {
    const area = { x0: 0, x1: 300, y0: 0, y1: 200 };
    const p = posicionarNomes([
      { id: "a", x: 100, y: 100, r: 4, texto: "Ribeirão Cascalheira" },
      { id: "b", x: 104, y: 101, r: 4, texto: "Nova Santa Helena", prioridade: 2 },
      { id: "c", x: 295, y: 50, r: 4, texto: "Novo Santo Antônio" },
    ], area);
    expect(p.get("b").anchor).toBe("start");            // o destaque escolhe primeiro
    expect(p.get("a").anchor).not.toBe("start");        // o outro vai para outro lado
    expect(p.get("c").anchor).toBe("end");              // na borda direita, à esquerda do ponto
    const cheio = posicionarNomes(Array.from({ length: 30 }, (_, i) => ({ id: String(i), x: 150, y: 100, r: 4, texto: "Município" })), area);
    expect(cheio.size).toBeLessThan(30);                // o que não cabe fica sem nome
  });

  it("#655: a proporção abaixo do piso com o número, e a ordem pela proporção", () => {
    expect(textoPiso(R({ abaixo_piso: 20, piso_base: 23, abaixo_piso_pct: 87 }))).toBe("87% · 20 de 23");
    expect(textoPiso(R({ abaixo_piso: 249, piso_base: 2483, abaixo_piso_pct: 10 }))).toBe("10% · 249 de 2.483");
    expect(textoPiso(R({ abaixo_piso: null }))).toBe("—");
    const l = [R({ codigo_ibge: "grande", abaixo_piso: 249, abaixo_piso_pct: 10 }), R({ codigo_ibge: "pequena", abaixo_piso: 20, abaixo_piso_pct: 87 })];
    expect(ordenar(l, "abaixo_piso").map((r) => r.codigo_ibge)).toEqual(["pequena", "grande"]);
  });

  it("#654: a marca, o IDEB contra o porte e a ordem por ele", () => {
    const g = R({ codigo_ibge: "g", gasta_mais_entrega_menos: { anos_iniciais: true, anos_finais: false }, ideb_vs_mediana_porte: { anos_iniciais: -1.6, anos_finais: null } });
    expect([marcada(g, "anos_iniciais"), marcada(g, "anos_finais"), marcada(R({}), "anos_iniciais")]).toEqual([true, false, false]);
    expect([vsIdeb(0.3), vsIdeb(-1.6), vsIdeb(0), vsIdeb(null)]).toEqual(["+0,3", "−1,6", "0,0", "—"]);
    const a = R({ codigo_ibge: "a", ideb_vs_mediana_porte: { anos_iniciais: 0.4, anos_finais: -0.5 } });
    expect(ordenar([g, a], "ideb_vs_porte", "asc", "anos_iniciais").map((r) => r.codigo_ibge)).toEqual(["g", "a"]);
    expect(ordenar([g, a], "ideb_vs_porte", "asc", "anos_finais").map((r) => r.codigo_ibge)).toEqual(["a", "g"]);
    expect(textoCriterioGasta("anos_finais")).toContain("IDEB dos anos finais abaixo do 1º quartil delas (só em porte com 5 redes ou mais");
  });

  it("#654: a tabela do CSV e o nome do arquivo", () => {
    const g = R({ codigo_ibge: "5107909", municipio: "Santa Terezinha", porte: "5_10mil", matriculas: 900, folha_total: 1e6, folha_por_aluno: 10888,
      vs_mediana_porte: 28.1, mediana_porte: 8499, abaixo_piso: 75, piso_base: 160, abaixo_piso_pct: 46.9,
      ideb: { anos_iniciais: { ideb: 4.9 } }, ideb_vs_mediana_porte: { anos_iniciais: -0.8 }, gasta_mais_entrega_menos: { anos_iniciais: true },
      fundeb_parte_70: 65.6, data_carga: "2026-11-29" });
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [g], "anos_iniciais");
    expect(t.cabecalho).toContain("gasta_mais_entrega_menos_anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.uf, l.ano_folha, l.municipio, l.folha_vs_mediana_porte_pct, l.ideb_vs_mediana_porte_anos_iniciais,
      l.gasta_mais_entrega_menos_anos_iniciais, l.declaracao_parcial_provavel, l.abaixo_piso_pct])
      .toEqual(["MT", 2025, "Santa Terezinha", 28.1, -0.8, "sim", "não", 46.9]);
    expect(nomeCsvComparacao({ uf: "MT", ano: 2025 }, "5_10mil")).toBe("comparar-redes-MT-2025-5_10mil.csv");
  });

  it("#658: os meses estimados nos avisos e a estimada contra a declarada", () => {
    expect(avisos(R({ meses_estimados: [1, 6], meses_incompletos: [1] }))).toEqual(["estimados no mês típico: jan, jun"]);
    expect(anoCompleto(R({ meses_estimados: [6], meses_incompletos: [] }))).toBe(false);
    expect([temEstimada(R({ folha_por_aluno: 9058, folha_por_aluno_declarada: 7661 })), temEstimada(R({ folha_por_aluno: 10, folha_por_aluno_declarada: 10 })), temEstimada(R({ folha_por_aluno: 10 }))])
      .toEqual([true, false, false]);
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [R({ municipio: "Poconé", folha_total: 28e6, folha_total_estimada: 33e6, folha_por_aluno: 9058,
      folha_por_aluno_declarada: 7661, meses_estimados: [11, 12], fundeb_parte_70: 89.2, fundeb_parte_70_declarada: 75.8 })], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.folha_por_aluno_estimada, l.folha_por_aluno_declarada, l.meses_estimados, l.fundeb_parte_70_estimada_pct, l.fundeb_parte_70_declarada_pct, l.folha_total_estimada])
      .toEqual([9058, 7661, "nov, dez", 89.2, 75.8, 33e6]);
  });

  it("#664: a estimativa do Fundeb acima de 100% descartada, no aviso", () => {
    expect(avisos(R({ fundeb_parte_70: 98, fundeb_parte_70_declarada: 98, fundeb_estimada_descartada: 122.4, fundeb_nota: "estimativa_acima_100" })))
      .toEqual(["Fundeb: a estimativa passaria de 100% (122,4%); os meses estimados podem ter sido pagos por outra fonte, vale a declarada"]);
  });

  it("#663: a dependência da estimada e a estimativa frágil", () => {
    const pc = R({ meses_estimados: [11, 12], gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_declarada: { anos_iniciais: false } });
    const sx = R({ meses_estimados: [1, 2, 3, 4, 8], estimativa_fragil: true, peso_estimativa: 12.5,
      gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_declarada: { anos_iniciais: true } });
    expect(textoDependencia(pc, "anos_iniciais")).toBe("só com a estimada (2 meses estimados)");
    expect(textoDependencia(sx, "anos_iniciais")).toBe("também com a folha declarada; estimativa frágil (+12,5% sobre a declarada; 5 meses estimados)");
    expect(textoDependencia(R({}), "anos_iniciais")).toBe("");
    expect([fragil(sx), fragil(pc)]).toEqual([true, false]);
    expect(avisos(sx)).toEqual(["estimativa frágil, estimados no mês típico: jan, fev, mar, abr, ago (+12,5% sobre a declarada)"]);
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [{ ...sx, sha256_planilha: "735af0c365" }], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.marcada_tambem_declarada_anos_iniciais, l.estimativa_fragil, l.sha256_planilha]).toEqual(["sim", "sim", "735af0c365"]);
    expect(l.peso_estimativa_pct).toBe(12.5);
  });

  it("#681: o resumo do quadro e o núcleo que resiste às duas leituras", () => {
    const m = (nome, decl, inse) => R({ municipio: nome, gasta_mais_entrega_menos: { anos_iniciais: true },
      gasta_mais_entrega_menos_declarada: { anos_iniciais: decl }, gasta_mais_entrega_menos_inse: { anos_iniciais: inse } });
    const sx = m("Santa Cruz do Xingu", true, true), st = m("Santa Terezinha", true, true), gc = m("General Carneiro", true, true);
    const pa = m("Porto Alegre do Norte", false, false), pc = m("Poconé", false, true), x = m("X", true, null);
    expect([resisteDuas(sx, "anos_iniciais"), resisteDuas(pc, "anos_iniciais"), resisteDuas(x, "anos_iniciais"), resisteDuas(R({}), "anos_iniciais")]).toEqual([true, false, null, null]);
    const alc = { avaliadas: { n: 130 } };
    // #687: o resumo passou a contar as leituras (aqui, só a declarada e o INSE parecido têm resultado)
    expect(textoResumoQuadro([sx, st, gc, pa, pc], "anos_iniciais", alc, "anos iniciais"))
      .toBe("5 redes marcadas entre as 130 avaliadas nos anos iniciais; resistem a mais leituras: Santa Cruz do Xingu, Santa Terezinha e General Carneiro (2 de 2); nenhuma às quatro.");
    expect(textoResumoQuadro([pa, R({ municipio: "Y", gasta_mais_entrega_menos: { anos_iniciais: true } })], "anos_iniciais", null, "anos iniciais"))
      .toBe("2 redes marcadas; nenhuma resiste às leituras de sensibilidade.");
    expect(textoResumoQuadro([], "anos_iniciais", alc, "anos iniciais")).toBe("");
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [sx, pc, R({})], "anos_iniciais");
    const i = t.cabecalho.indexOf("resiste_declarada_e_inse_anos_iniciais");
    expect(t.linhas.map((l) => l[i])).toEqual(["sim", "não", ""]);
  });

  it("#679: a seleção contra as redes de INSE parecido", () => {
    const pc = R({ municipio: "Poconé", folha_por_aluno: 9058, gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_inse: { anos_iniciais: true, anos_finais: false } });
    const pa = R({ municipio: "Porto Alegre do Norte", gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_inse: { anos_iniciais: false } });
    const di = R({ municipio: "Diamantino", folha_por_aluno: 13587, gasta_mais_entrega_menos: { anos_iniciais: false }, gasta_mais_entrega_menos_inse: { anos_iniciais: true } });
    const ju = R({ municipio: "Juscimeira", folha_por_aluno: 10799, gasta_mais_entrega_menos: { anos_iniciais: false }, gasta_mais_entrega_menos_inse: { anos_iniciais: true } });
    expect([textoInseParecido(pc, "anos_iniciais"), textoInseParecido(pa, "anos_iniciais"), textoInseParecido(R({}), "anos_iniciais")])
      .toEqual(["também entre as de INSE parecido", "não entre as de INSE parecido", "sem comparação com INSE parecido"]);
    expect(soComInseParecido([pc, pa, ju, di], "anos_iniciais").map((r) => r.municipio)).toEqual(["Diamantino", "Juscimeira"]);
    expect(textoRegraInseParecido({ mediana: 5.01, min_redes: 5 })).toContain("até 5,01 ou acima");
    expect(textoRegraInseParecido(null)).toBe("");
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [pc, pa, R({})], "anos_iniciais");
    const i = t.cabecalho.indexOf("marcada_inse_parecido_anos_iniciais");
    expect(t.linhas.map((l) => l[i])).toEqual(["sim", "não", ""]);
  });

  it("#677: o INSE da rede, a marca do 1º quartil e a frase do quadro", () => {
    const crit = { n: 135, p25: 4.88, med: 5.01 };
    const pc = R({ municipio: "Poconé", inse: { media: 4.82, escolas_com: 6, escolas: 15, baixo: true } });
    const sx = R({ municipio: "Santa Cruz do Xingu", inse: { media: 5.01, escolas_com: 1, escolas: 3, baixo: false } });
    const sem = R({ inse: { media: null, escolas_com: 0, escolas: 2 } });
    expect([textoInse(pc), textoInse(sem), textoInse(R({}))]).toEqual(["4,82 · 6 de 15", "sem INSE · 0 de 2", "—"]);
    expect([inseBaixo(pc), inseBaixo(sx), inseBaixo(sem)]).toEqual([true, false, false]);
    expect(textoInseQuadro(pc, crit)).toBe("INSE 4,82, no 1º quartil da UF (até 4,88) (INSE de 6 de 15 escolas)");
    expect(textoInseQuadro(sx, crit)).toBe("INSE 5,01 (INSE de 1 de 3 escolas)");
    expect(textoInseQuadro(sem, crit)).toBe("sem INSE das escolas (0 de 2)");
    expect(fraseInseMarcadas([pc, sx], crit)).toBe("1 das 2 redes marcadas está no 1º quartil do nível socioeconômico (INSE) das redes da UF (até 4,88; mediana 5,01). O INSE pesa no IDEB: confira antes de concluir que a rede gasta mal.");
    expect(fraseInseMarcadas([], crit)).toBe("");
    expect(ordenar([sem, sx, pc], "inse", "asc").map((r) => r.inse.media)).toEqual([4.82, 5.01, null]);
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [pc, sem], "anos_iniciais");
    const col = (c) => t.linhas.map((l) => l[t.cabecalho.indexOf(c)]);
    expect([col("inse_rede"), col("inse_escolas_com"), col("inse_1o_quartil_uf")]).toEqual([[4.82, null], [6, 0], ["sim", ""]]);
  });

  it("#675: o aviso das escolas sem folha e as colunas do CSV", () => {
    const pc = R({ escolas_sem_folha: { n: 9, escolas: 15, matriculas: 1922, pct: 52.4, aviso: true } });
    const st = R({ escolas_sem_folha: { n: 1, escolas: 6, matriculas: 100, pct: 11.7, aviso: false } });
    expect(avisos(pc)).toEqual(["9 escolas municipais sem folha (52,4% das matrículas): a comparação entre as escolas no painel fica distorcida"]);
    expect(avisos(st)).toEqual([]);
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [pc, R({})], "anos_iniciais");
    const col = (c) => t.linhas.map((l) => l[t.cabecalho.indexOf(c)]);
    expect([col("escolas_sem_folha"), col("matriculas_sem_folha_pct")]).toEqual([[9, null], [52.4, null]]);
  });

  it("#672: o alcance da avaliação e o motivo de cada rede fora", () => {
    const crit = { min_redes: 5, portes: {
      "5_10mil": { folha: { n: 6 }, ideb: { anos_iniciais: { n: 5 } } },
      mais_500mil: { folha: { n: 1 }, ideb: { anos_iniciais: { n: 1 } } } } };
    const ai = (v) => ({ anos_iniciais: v == null ? null : { ideb: v } });
    const redes = [
      R({ municipio: "A", porte: "5_10mil", matriculas: 100, folha_total: 1000, ideb: ai(5) }),
      R({ municipio: "B", porte: "5_10mil", matriculas: 100, folha_total: 1000, ideb: ai(null) }),
      R({ municipio: "C", porte: "5_10mil", matriculas: 50, folha_total: 500, ideb: ai(5), declaracao_parcial: { razao: 40 } }),
      R({ municipio: "Cuiabá", porte: "mais_500mil", matriculas: 750, folha_total: 7500, ideb: ai(5.8) }),
    ];
    expect(redes.map((r) => foraDaAvaliacao(r, crit, "anos_iniciais"))).toEqual([null, "sem_ideb", "parcial", "porte"]);
    expect(foraDaAvaliacao(redes[0], null, "anos_iniciais")).toBeNull();
    const a = alcance(redes, crit, "anos_iniciais");
    expect([a.total, a.avaliadas.n, a.avaliadas.pct_matriculas, a.fora.map((f) => [f.motivo, f.n])]).toEqual([4, 1, 10, [["porte", 1], ["parcial", 1], ["sem_ideb", 1]]]);
    expect(textoAlcance(a, "anos iniciais")).toBe("Avaliadas nos anos iniciais: 1 de 4 redes com folha (10% das matrículas e 10% da folha dessas redes). As demais ficam fora do quadro:");
    expect(a.fora.map((f) => textoMotivoFora(f, 5, "anos iniciais"))).toEqual([
      "porte com menos de 5 redes: 1 rede (75% das matrículas): Cuiabá",
      "declaração parcial provável: 1 rede (5% das matrículas)",
      "sem IDEB da rede nos anos iniciais: 1 rede (10% das matrículas)"]);
    expect(textoMotivoFora({ motivo: "parcial", n: 2, pct_matriculas: 0.49, redes: [] }, 5, "anos iniciais")).toBe("declaração parcial provável: 2 redes (menos de 1% das matrículas)");
    const t = tabelaComparacao({ uf: "MT", ano: 2025, criterio_gasta: crit }, redes, "anos_iniciais");
    const i = t.cabecalho.indexOf("fora_da_avaliacao_anos_iniciais");
    expect(t.linhas.map((l) => l[i])).toEqual(["", "sem IDEB da rede nos anos iniciais", "declaração parcial provável", "porte com menos de 5 redes"]);
  });

  it("#671: os cortes de cada porte, na tela e no CSV", () => {
    const crit = { min_redes: 5, portes: {
      "5_10mil": { folha: { n: 30, p75: 9713.5 }, folha_declarada: { n: 30, p75: 9406 }, ideb: { anos_iniciais: { n: 29, p25: 5.2 }, anos_finais: { n: 11, p25: 4.5 } } },
      mais_500mil: { folha: { n: 1, p75: 8885 }, folha_declarada: { n: 1, p75: 8239 }, ideb: { anos_iniciais: { n: 1, p25: 5.8 } } },
      "100_500mil": { folha: { n: 5, p75: 7980 }, folha_declarada: { n: 5, p75: 7980 }, ideb: { anos_iniciais: { n: 5, p25: 5.5 }, anos_finais: { n: 2, p25: 4.58 } } },
    } };
    expect(linhasCortes(crit, "anos_iniciais").map((c) => [c.porte, c.avaliado])).toEqual([["5_10mil", true], ["100_500mil", true], ["mais_500mil", false]]);
    expect(linhasCortes(crit, "anos_finais").map((c) => [c.porte, c.n_ideb, c.avaliado])).toEqual([["5_10mil", 11, true], ["100_500mil", 2, false], ["mais_500mil", 0, false]]);
    expect(cortesPorte(crit, "5_10mil", "anos_iniciais")).toEqual({ porte: "5_10mil", n_folha: 30, n_ideb: 29, folha_p75: 9713.5, folha_p75_declarada: 9406, ideb_p25: 5.2, avaliado: true });
    expect(cortesPorte(crit, "ate_5mil", "anos_iniciais")).toBeNull();
    expect([brlCorte(9713.5), brlCorte(9406), idebCorte(4.58), idebCorte(5.2)]).toEqual(["R$ 9.713,50", "R$ 9.406", "4,58", "5,2"]);
    expect(textoRegraCortes(5)).toContain("interpolação linear");
    const t = tabelaComparacao({ uf: "MT", ano: 2025, criterio_gasta: crit }, [R({ porte: "5_10mil" }), R({ porte: "ate_5mil" })], "anos_iniciais");
    const col = (c) => t.linhas.map((l) => l[t.cabecalho.indexOf(c)]);
    expect(col("corte_folha_p75_estimada")).toEqual([9713.5, null]);
    expect(col("corte_folha_p75_declarada")).toEqual([9406, null]);
    expect(col("corte_ideb_p25_anos_iniciais")).toEqual([5.2, null]);
    expect(col("porte_redes_ideb_anos_iniciais")).toEqual([29, null]);
  });

  it("#668: a excluída pela estimativa das outras", () => {
    const sjx = R({ municipio: "São José do Xingu", porte: "5_10mil", folha_por_aluno: 9442, folha_por_aluno_declarada: 9442,
      gasta_mais_entrega_menos: { anos_iniciais: false }, gasta_mais_entrega_menos_declarada: { anos_iniciais: true } });
    const pc = R({ municipio: "Poconé", gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_declarada: { anos_iniciais: false } });
    expect([excluidaPelaEstimativa(sjx, "anos_iniciais"), excluidaPelaEstimativa(pc, "anos_iniciais"), excluidaPelaEstimativa(sjx, "anos_finais")])
      .toEqual([true, false, false]);
    expect(excluidasPelaEstimativa([pc, sjx], "anos_iniciais").map((r) => r.municipio)).toEqual(["São José do Xingu"]);
    const crit = { portes: { "5_10mil": { folha: { p75: 9713.5 }, folha_declarada: { p75: 9406 } } } };
    expect(textoExcluida(sjx, crit)).toBe("folha por aluno R$ 9.442, acima do corte do porte com a declarada (R$ 9.406) e abaixo com a estimada (R$ 9.713,50): o corte subiu com a estimativa das outras redes do porte");
    expect(textoExcluida({ ...sjx, folha_por_aluno: 9500 }, crit)).toMatch(/^folha por aluno R\$ 9\.442 declarada, R\$ 9\.500 estimada, acima/);
    expect(textoExcluida(sjx, {})).toBe("folha por aluno R$ 9.442; sairia só pela estimativa das outras redes do porte");
    expect(avisos(sjx, "anos_iniciais")).toEqual(["sairia do quadro só pela estimativa das outras redes do porte"]);
    expect(avisos(sjx)).toEqual([]);
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [sjx, pc], "anos_iniciais");
    const i = t.cabecalho.indexOf("excluida_pela_estimativa_anos_iniciais");
    expect(t.linhas.map((l) => l[i])).toEqual(["sim", "não"]);
  });

  it("#667: o peso decide a marca, não os meses", () => {
    const tab = R({ meses_estimados: [7, 8, 9, 10, 11, 12], peso_estimativa: 0, estimativa_fragil: false });
    const pc = R({ meses_estimados: [11, 12], peso_estimativa: 18.2, estimativa_fragil: true,
      gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_declarada: { anos_iniciais: false } });
    expect([fragil(tab), fragil(pc)]).toEqual([false, true]);
    expect(textoPeso(tab)).toBe("+0,0% sobre a declarada");
    expect(textoPeso(R({ peso_estimativa: 0 }))).toBe("");
    expect(textoDependencia(pc, "anos_iniciais")).toBe("só com a estimada (2 meses estimados, +18,2% sobre a declarada); estimativa frágil");
    expect(avisos(tab)).toEqual(["estimados no mês típico: jul, ago, set, out, nov, dez (+0,0% sobre a declarada)"]);
  });

  it("o raio pela matrícula e o endereço", () => {
    expect(raio(100, 100)).toBe(14);
    expect(raio(25, 100)).toBe(9);
    expect(raio(0, 100)).toBe(4);
    expect(endereco({ uf: "MT", ano: 2025, porte: "", etapa: "anos_iniciais" })).toBe("/municipio/comparar-redes?uf=MT&ano=2025");
    expect(endereco({ uf: "MT", ano: null, porte: "100_500mil", etapa: "anos_finais" }))
      .toBe("/municipio/comparar-redes?uf=MT&porte=100_500mil&etapa=anos_finais");
  });

  it("#683: de quantas escolas vem o IDEB da rede", () => {
    const um = R({ municipio: "Santa Cruz do Xingu", ideb: { anos_iniciais: { ideb: 5.1, escolas: 1 } }, gasta_mais_entrega_menos: { anos_iniciais: true } });
    const seis = R({ municipio: "Poconé", ideb: { anos_iniciais: { ideb: 4.1, escolas: 6 }, anos_finais: { ideb: 3.8, escolas: 1 } }, gasta_mais_entrega_menos: { anos_iniciais: true } });
    const sem = R({ ideb: { anos_iniciais: null } });
    expect(idebEscolas(um, "anos_iniciais")).toBe(1);
    expect(idebEscolas(sem, "anos_iniciais")).toBeNull();
    expect(textoIdebEscolas(um, "anos_iniciais")).toBe("IDEB de uma escola: varia muito de uma edição para outra");
    expect(textoIdebEscolas(seis, "anos_iniciais")).toBe("IDEB de 6 escolas");
    expect(textoIdebEscolas(sem, "anos_iniciais")).toBe("");
    expect(textoIdebCelula(um, "anos_iniciais")).toBe("5,1 · 1 esc.");
    expect(textoIdebCelula(sem, "anos_iniciais")).toBe("—");
    expect(textoIdebCelula(R({ ideb: { anos_iniciais: { ideb: 6 } } }), "anos_iniciais")).toBe("6,0");
    expect(fraseIdebUmaEscola([um, seis], "anos_iniciais", "anos iniciais"))
      .toBe("1 das 2 redes marcadas tem o IDEB dos anos iniciais de uma escola só. O IDEB de uma escola varia muito de uma edição para outra: confira as edições anteriores antes de concluir que a rede entrega menos.");
    expect(fraseIdebUmaEscola([um], "anos_iniciais", "anos iniciais")).toMatch(/^A rede marcada tem o IDEB dos anos iniciais de uma escola só\./);
    expect(fraseIdebUmaEscola([seis], "anos_iniciais", "anos iniciais")).toBe("");
    expect(fraseIdebUmaEscola([], "anos_iniciais", "anos iniciais")).toBe("");
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [seis], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.ideb_anos_iniciais, l.ideb_escolas_anos_iniciais, l.ideb_anos_finais, l.ideb_escolas_anos_finais]).toEqual([4.1, 6, 3.8, 1]);
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });

  it("#915: o IDEB oficial da rede; a média das escolas marcada com *", () => {
    const oficial = R({ ideb: { anos_iniciais: { ideb: 5.6, escolas: 244, origem: "inep" } } });
    const media = R({ ideb: { anos_iniciais: { ideb: 4.9, escolas: 3, origem: "media_escolas" } } });
    expect(idebOrigem(oficial, "anos_iniciais")).toBe("inep");
    expect(textoIdebCelula(oficial, "anos_iniciais")).toBe("5,6 · 244 esc.");
    expect(textoIdebCelula(media, "anos_iniciais")).toBe("4,9* · 3 esc.");
    expect(textoIdebCelula(R({ ideb: { anos_iniciais: { ideb: 6, origem: "media_escolas" } } }), "anos_iniciais")).toBe("6,0*");
    const t = tabelaComparacao({ uf: "BA", ano: 2025 }, [oficial, media], "anos_iniciais");
    const col = t.cabecalho.indexOf("ideb_origem_anos_iniciais");
    expect(col).toBeGreaterThan(-1);
    expect(t.linhas.map((l) => l[col])).toEqual(["inep", "media_escolas"]);
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });

  it("#929: de onde veio a variação (a nota ou a aprovação)", () => {
    const partes = (nota, rendimento, mais, nota_caiu) => ({ nota, rendimento, mais, nota_caiu, n: [5.0, 4.9], p: [0.8, 0.95] });
    const aprov = R({ codigo_ibge: "1", ideb: { anos_iniciais: { ideb: 4.7, origem: "inep", anterior: { ano: 2023, ideb: 4.0, origem: "inep" }, variacao: 0.7,
      partes: partes(-0.09, 0.74, "rendimento", true) } } });
    const nota = R({ codigo_ibge: "2", ideb: { anos_iniciais: { ideb: 5.6, origem: "inep", anterior: { ano: 2023, ideb: 5.3, origem: "inep" }, variacao: 0.3,
      partes: partes(0.25, 0.05, "nota", false) } } });
    const semNP = R({ codigo_ibge: "3", ideb: { anos_iniciais: { ideb: 5.6, origem: "inep", anterior: { ano: 2023, ideb: 5.3, origem: "inep" }, variacao: 0.3 } } });
    const cai = R({ codigo_ibge: "4", ideb: { anos_iniciais: { ideb: 4.8, origem: "inep", anterior: { ano: 2023, ideb: 5.0, origem: "inep" }, variacao: -0.2,
      partes: partes(-0.25, 0.05, "nota", true) } } });
    expect([aprov, nota, semNP, cai].map((r) => textoPartesVariacao(r, "anos_iniciais"))).toEqual(["mais pela aprovação; a nota caiu", "mais pela nota", "", "mais pela nota"]);
    expect(partesVariacao(semNP, "anos_iniciais")).toBeNull();
    expect(tituloPartesVariacao(aprov, "anos_iniciais")).toBe("Na conta do IDEB (N × P), a nota do SAEB mudou o índice em −0,09 e o rendimento (a aprovação) em +0,74 (nota padronizada de 5,00 para 4,90; rendimento de 0,80 para 0,95).");
    expect(fraseVariacaoIdeb([aprov, nota, cai], "anos_iniciais", "anos iniciais"))
      .toBe("De 2023 para 2025, nos anos iniciais: 2 redes subiram, 0 ficaram iguais e 1 caiu no IDEB (das 3 com o IDEB nas duas edições). Das que subiram (2), 1 subiu mais pela aprovação que pela nota do SAEB, e 1 com a nota caindo.");
    expect(fraseVariacaoIdeb([aprov, semNP], "anos_iniciais", "anos iniciais")).toMatch(/Das que subiram com a nota e o rendimento do INEP \(1\), 1 subiu mais pela aprovação/);
    const t = tabelaComparacao({ uf: "BA", ano: 2025 }, [aprov, semNP], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.ideb_variacao_parte_nota_anos_iniciais, l.ideb_variacao_parte_rendimento_anos_iniciais]).toEqual([-0.09, 0.74]);
    expect(t.linhas[1][t.cabecalho.indexOf("ideb_variacao_parte_nota_anos_iniciais")]).toBeNull();
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });

  it("#916: a variação do IDEB desde a edição anterior", () => {
    const sobe = R({ codigo_ibge: "1", ideb: { anos_iniciais: { ideb: 5.6, origem: "inep", anterior: { ano: 2023, ideb: 5.3, origem: "inep" }, variacao: 0.3 } } });
    const cai = R({ codigo_ibge: "2", ideb: { anos_iniciais: { ideb: 4.8, origem: "inep", anterior: { ano: 2023, ideb: 5.0, origem: "inep" }, variacao: -0.2 } } });
    const igual = R({ codigo_ibge: "3", ideb: { anos_iniciais: { ideb: 5.0, origem: "inep", anterior: { ano: 2023, ideb: 5.0, origem: "inep" }, variacao: 0 } } });
    const mista = R({ codigo_ibge: "4", ideb: { anos_iniciais: { ideb: 5.0, origem: "inep", anterior: { ano: 2023, ideb: 4.1, origem: "media_escolas" }, variacao: null } } });
    const nova = R({ codigo_ibge: "5", ideb: { anos_iniciais: { ideb: 5.0, origem: "inep" } } });
    expect([sobe, cai, igual, mista, nova].map((r) => textoVariacaoIdeb(r, "anos_iniciais"))).toEqual(["+0,3", "−0,2", "0,0", "—", "—"]);
    expect(motivoSemVariacao(mista, "anos_iniciais")).toMatch(/não se comparam/);
    expect(motivoSemVariacao(nova, "anos_iniciais")).toBe("sem IDEB na edição anterior");
    expect(motivoSemVariacao(sobe, "anos_iniciais")).toBe("");
    expect(fraseVariacaoIdeb([sobe, cai, igual, mista, nova], "anos_iniciais", "anos iniciais"))
      .toBe("De 2023 para 2025, nos anos iniciais: 1 rede subiu, 1 ficou igual e 1 caiu no IDEB (das 3 com o IDEB nas duas edições).");
    expect(fraseVariacaoIdeb([nova], "anos_iniciais", "anos iniciais")).toBe("");
    expect(ordenar([cai, nova, sobe, igual], "variacao_ideb", "desc", "anos_iniciais").map((r) => r.codigo_ibge)).toEqual(["1", "3", "2", "5"]);
    const t = tabelaComparacao({ uf: "BA", ano: 2025 }, [sobe, mista], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.ideb_anterior_ano, l.ideb_anterior_anos_iniciais, l.ideb_variacao_anos_iniciais]).toEqual([2023, 5.3, 0.3]);
    expect(t.linhas[1][t.cabecalho.indexOf("ideb_variacao_anos_iniciais")]).toBeNull();
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });

  it("#684: a entrega menor nas edições anteriores do IDEB", () => {
    const E = (ano, ideb, abaixo) => ({ ano, ideb, escolas: ideb == null ? null : 1, p25: 5.2, n: 30, abaixo });
    const poc = R({ municipio: "Poconé", gasta_mais_entrega_menos: { anos_iniciais: true },
      ideb_anteriores: { anos_iniciais: [E(2017, 4.4, true), E(2019, 4.2, true), E(2021, null, null)] }, entrega_persistente: { anos_iniciais: true } });
    const gc = R({ municipio: "General Carneiro", gasta_mais_entrega_menos: { anos_iniciais: true },
      ideb_anteriores: { anos_iniciais: [E(2017, 5.3, false), E(2019, 5.2, true), E(2021, 5.3, false)] }, entrega_persistente: { anos_iniciais: false } });
    const pouca = R({ ideb_anteriores: { anos_iniciais: [E(2017, null, null), E(2019, 4.0, true), { ano: 2021, ideb: 4.1, escolas: 1, p25: null, n: 3, abaixo: null }] },
      entrega_persistente: { anos_iniciais: null } });
    expect(entregaPersistente(poc, "anos_iniciais")).toBe(true);
    expect(entregaPersistente(gc, "anos_iniciais")).toBe(false);
    expect(entregaPersistente(R({}), "anos_iniciais")).toBeNull();
    expect(textoPersistencia(poc, "anos_iniciais"))
      .toBe("Edições anteriores do IDEB: abaixo do 1º quartil do porte em 2017 e 2019; sem nota em 2021. Entrega menor persistente.");
    expect(textoPersistencia(gc, "anos_iniciais"))
      .toBe("Edições anteriores do IDEB: abaixo do 1º quartil do porte em 2019; acima ou no corte em 2017 e 2021. Entrega menor não persistente.");
    expect(textoPersistencia(pouca, "anos_iniciais"))
      .toBe("Edições anteriores do IDEB: abaixo do 1º quartil do porte em 2019; sem nota em 2017; sem comparação em 2021 (menos de 5 redes do porte com nota). Poucas edições comparáveis para dizer se persiste.");
    expect(textoPersistencia(R({}), "anos_iniciais")).toBe("");
    expect(colunaPersistencia(gc, "anos_iniciais")).toBe("2017 não; 2019 sim; 2021 não");
    expect(colunaPersistencia(pouca, "anos_iniciais")).toBe("2017 sem nota; 2019 sim; 2021 sem comparação");
    const crit = { edicoes: { anos_iniciais: [2017, 2019, 2021] }, min_edicoes: 2, min_redes: 5 };
    expect(textoRegraPersistencia(crit, "anos_iniciais")).toMatch(/^Edições anteriores do IDEB \(2017, 2019 e 2021\): .* com 2 ou mais\. 2021 foi o ano da pandemia/);
    expect(textoRegraPersistencia({ edicoes: { anos_iniciais: [2015, 2017, 2019] } }, "anos_iniciais")).not.toMatch(/pandemia/);
    expect(textoRegraPersistencia(crit, "anos_finais")).toBe("");
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [poc], "anos_iniciais");
    const l = Object.fromEntries(t.cabecalho.map((c, i) => [c, t.linhas[0][i]]));
    expect([l.ideb_anteriores_anos_iniciais, l.entrega_persistente_anos_iniciais]).toEqual(["2017 sim; 2019 sim; 2021 sem nota", "sim"]);
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });

  it("#687: as quatro leituras lado a lado e o resumo pela contagem", () => {
    const m = (nome, folha, decl, inse, pers, esc) => R({ municipio: nome, folha_por_aluno: folha, gasta_mais_entrega_menos: { anos_iniciais: true },
      gasta_mais_entrega_menos_declarada: { anos_iniciais: decl }, gasta_mais_entrega_menos_inse: { anos_iniciais: inse },
      entrega_persistente: { anos_iniciais: pers }, ideb: { anos_iniciais: { ideb: 5, escolas: esc } } });
    const sx = m("Santa Cruz do Xingu", 13438, true, true, false, 1), st = m("Santa Terezinha", 11560, true, true, true, 1);
    const gc = m("General Carneiro", 11234, true, true, false, 1), pa = m("Porto Alegre do Norte", 9905, false, false, true, 4);
    const pc = m("Poconé", 9058, false, true, true, 6);
    expect(leiturasRede(pc, "anos_iniciais").map((l) => [l.id, l.valor])).toEqual([["declarada", false], ["inse", true], ["anteriores", true], ["escolas", true]]);
    expect(contagemLeituras(st, "anos_iniciais")).toEqual({ n: 3, m: 4 });
    const semInse = m("Z", 9000, true, null, null, 3);
    expect(contagemLeituras(semInse, "anos_iniciais")).toEqual({ n: 2, m: 2 });
    expect(textoContagem({ n: 0, m: 0 })).toBe("sem leitura");
    expect(ordenarPorLeituras([sx, st, gc, pa, pc], "anos_iniciais").map((r) => r.municipio))
      .toEqual(["Santa Terezinha", "Poconé", "Santa Cruz do Xingu", "General Carneiro", "Porto Alegre do Norte"]);
    expect(textoResumoQuadro([sx, st, gc, pa, pc], "anos_iniciais", { avaliadas: { n: 130 } }, "anos iniciais"))
      .toBe("5 redes marcadas entre as 130 avaliadas nos anos iniciais; resistem a mais leituras: Santa Terezinha e Poconé (3 de 4); nenhuma às quatro.");
    const todas = m("W", 12000, true, true, true, 2);
    expect(textoResumoQuadro([todas, st], "anos_iniciais", null, "anos iniciais")).toBe("2 redes marcadas; resiste a mais leituras: W (4 de 4); 1 resiste às quatro.");
    expect(textoResumoQuadro([st, semInse], "anos_iniciais", null, "anos iniciais")).toBe("2 redes marcadas; resiste a mais leituras: Z (2 de 2); nenhuma às quatro.");
    expect(textoResumoQuadro([st], "anos_iniciais", null, "anos iniciais")).toBe("1 rede marcada; resiste a 3 de 4 leituras de sensibilidade.");
    const t = tabelaComparacao({ uf: "MT", ano: 2025 }, [st, R({})], "anos_iniciais");
    const i = t.cabecalho.indexOf("leituras_resiste_anos_iniciais");
    expect([t.linhas[0][i], t.linhas[1][i]]).toEqual(["3 de 4", ""]);
    expect(t.cabecalho.length).toBe(t.linhas[0].length);
  });
});
