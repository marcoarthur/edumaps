// src/features/contexto-ideb/utils/contexto.test.js
import { describe, it, expect } from "vitest";
import { corQuintil, legendaQuintisIdeb, corArea, textoArea, areasOrdenadas, tabelaAreas, nomeCsvAreas, etapasDaRede, textoEscolasRede, textoRho, textoIc, rotuloTipo, textoConfirma, textoEsperado, temIntervalo, escalaIntervalo, gruposComFatores, textoAnos, endereco, filtrarMunicipios, formatarIndicador, corClasse, CORES_CLASSE, COR_SEM_DADO, legendaQuintis, textoClasseEscola, textoRecorte, textoComparacao, valorFator, fraseExtremos, tabelaExtremos, nomeCsvExtremos, fraseFatorRedes, textoPosicao, tabelaSintese, nomeCsvSintese, fontesContexto, temParcial, textoParcial, rotuloTipoParcial } from "./contexto.js";
import { TERRITORIO_SJC, CONTEXTO_SJC, ENTRE_SJC } from "../mocks/fixtures.js";

describe("contexto do IDEB (#692)", () => {
  it("o coeficiente e o intervalo em texto", () => {
    expect(textoRho(0.63)).toBe("+0,63");
    expect(textoRho(-0.5)).toBe("−0,50");
    expect(textoRho(0)).toBe("0,00");
    expect(textoRho(null)).toBe("—");
    expect(textoIc([-0.72, -0.15])).toBe("−0,72 a −0,15");
    expect(textoIc([null, null])).toBe("—");
  });

  it("o tipo, a força e a literatura", () => {
    expect(rotuloTipo({ tipo: "positiva", forca: "forte" })).toBe("Positiva, forte");
    expect(rotuloTipo({ tipo: "nula" })).toBe("Nula");
    expect(rotuloTipo({ tipo: "a_carregar" })).toBe("Dado a carregar");
    expect(textoConfirma({ confirma: true })).toBe("confirma a literatura");
    expect(textoConfirma({ confirma: false })).toBe("contraintuitiva");
    expect(textoConfirma({ confirma: null })).toBe("");
    expect(textoEsperado({ esperado: -1 })).toBe("desce com o IDEB");
  });

  it("o gráfico: só com coeficiente e intervalo, na escala de −1 a 1", () => {
    expect(temIntervalo({ rho: 0.1, ic95: [-0.1, 0.3] })).toBe(true);
    expect(temIntervalo({ rho: null, ic95: [null, null] })).toBe(false);
    const X = escalaIntervalo(0, 200);
    expect([X(-1), X(0), X(1), X(2)]).toEqual([0, 100, 200, 200]);
  });

  it("os grupos com os fatores, os anos e o endereço", () => {
    const g = gruposComFatores(CONTEXTO_SJC);
    expect(g.map((x) => [x.id, x.fatores.length])).toEqual([["territorio", 3], ["alunos", 1], ["gestao", 2]]);
    expect(textoAnos(CONTEXTO_SJC.anos)).toBe("IDEB 2023 · INSE 2023 · distorção idade-série 2023 · Censo Escolar 2025 · Censo Demográfico (setores) 2022");
    expect(endereco({ codigoIbge: "3549904", etapa: "anos_finais" })).toBe("/municipio/contexto-ideb?codigo_ibge=3549904&etapa=anos_finais");
    expect(endereco({ codigoIbge: "3549904", etapa: "anos_iniciais" })).toBe("/municipio/contexto-ideb?codigo_ibge=3549904");
  });

  it("a busca de municípios sem acento nem caixa", () => {
    const l = [{ co_municipio: 3549904, no_municipio: "São José dos Campos" }, { co_municipio: 3550308, no_municipio: "São Paulo" }];
    expect(filtrarMunicipios(l, "sao jose").map((m) => m.co_municipio)).toEqual([3549904]);
    expect(filtrarMunicipios(l, "  ")).toEqual([]);
  });

  it("#693: o indicador, as cores, a legenda e o recorte", () => {
    expect(formatarIndicador("renda_media", 2155.4)).toBe("R$ 2.155");
    expect(formatarIndicador("pct_preta", 0.123)).toBe("12,3%");
    expect(formatarIndicador("pct_preta", null)).toBe("sem dado");
    expect([corClasse(1), corClasse(5), corClasse(null)]).toEqual([CORES_CLASSE[0], CORES_CLASSE[4], COR_SEM_DADO]);
    expect(legendaQuintis([0.1, 0.2, 0.3, 0.4], "pct_preta").map((l) => l.texto)).toEqual(["até 10%", "10% a 20%", "20% a 30%", "30% a 40%", "acima de 40%"]);
    expect(legendaQuintis([null, null, null, null], "pct_preta")).toEqual([]);
    expect(textoClasseEscola("abaixo")).toBe("IDEB abaixo da média da rede");
    expect(textoRecorte({ recorte: "municipio" })).toBe("");
    expect(textoRecorte({ recorte: "setores_das_escolas", n_setores_municipio: 27301, limite_setores: 5000 })).toMatch(/27\.301 setores censitários.*só os setores onde há escola da rede/);
  });

  it("#694: a comparação dos grupos, os valores, a frase e o CSV", () => {
    expect(textoComparacao({ medida: "razao", valor: 2.48 })).toBe("2,5 vezes");
    expect(textoComparacao({ medida: "diferenca", unidade: "p.p.", valor: -11 })).toBe("−11,0 p.p.");
    expect(textoComparacao({ medida: "diferenca", unidade: "pontos", valor: 0.78 })).toBe("+0,8 pontos");
    expect(textoComparacao({ valor: null })).toBe("—");
    expect([valorFator("renda_media", 4106.3), valorFator("pct_preta", 0.035), valorFator("inse", 5.9), valorFator("distorcao", 3.875), valorFator("inse", null)])
      .toEqual(["R$ 4.106", "3,5%", "5,90", "3,9%", "—"]);
    expect(fraseExtremos(CONTEXTO_SJC.extremos))
      .toBe("Entre as 2 escolas de maior e as 2 de menor IDEB da rede: renda média do responsável no setor das escolas de maior IDEB é 2,5 vezes a das de menor; nível socioeconômico (INSE) da escola é 0,8 pontos maior nas de maior IDEB.");
    expect(fraseExtremos({ n_por_lado: 0, comparacao: [] })).toBe("");
    const t = tabelaExtremos({ ...CONTEXTO_SJC, aviso_cor: null });
    expect(t.cabecalho.slice(0, 6)).toEqual(["codigo_ibge", "etapa", "grupo", "co_entidade", "escola", "ideb"]);
    expect(t.linhas.map((l) => l[2])).toEqual(["maiores", "maiores", "menores", "menores", "media_maiores", "media_menores", "comparacao"]);
    expect(t.linhas.at(-1)).toContain("2,5 vezes");
    expect(t.linhas.every((l) => l.length === t.cabecalho.length)).toBe(true);
    expect(nomeCsvExtremos(CONTEXTO_SJC)).toBe("extremos-ideb-3549904-anos_finais.csv");
  });

  it("#695: a frase de cada fator entre as redes e a posição da rede", () => {
    const f = ENTRE_SJC.fatores[0];
    expect(fraseFatorRedes(f, "SP")).toBe("Em 67% das 3 redes de SP, renda média do responsável no setor sobe com o IDEB, como esperado; em 33% a relação é clara (o intervalo não cruza o zero). Das 2 redes com relação clara, em 50% ela resiste ao INSE.");
    expect(fraseFatorRedes(ENTRE_SJC.fatores[1], "SP")).toBe("Nenhuma rede do grupo tem este fator calculado.");
    expect(textoPosicao(f)).toBe("ρ +0,49: maior que o de 67% das redes");
    expect(textoPosicao({ rede: null })).toMatch(/não entra neste fator/);
  });

  it("#696: o CSV da síntese da rede e as fontes da tela", () => {
    const d = { ...CONTEXTO_SJC, aviso_cor: null, itens_infraestrutura: [{ id: "infra_quadra", n: 45, rho: 0.1 }] };
    const t = tabelaSintese(d);
    expect(t.cabecalho[6]).toBe("rho_spearman");
    expect(t.linhas[0].slice(0, 8)).toEqual(["3549904", "anos_finais", "territorio", "renda_media", "Renda média do responsável no setor", 44, 0.63, 0.63]);
    expect(t.linhas.at(-1)[3]).toBe("item:infra_quadra");
    expect(t.linhas.every((l) => l.length === t.cabecalho.length)).toBe(true);
    expect(nomeCsvSintese(d)).toBe("contexto-ideb-3549904-anos_finais.csv");
    expect(fontesContexto([{ id: "a", telas: ["contexto_ideb"] }, { id: "b", telas: ["mercado"] }]).map((f) => f.id)).toEqual(["a"]);
  });

  it("#827: os quintis do IDEB, as áreas, a ordem e o CSV das áreas", () => {
    expect(corQuintil(1)).toBe("#fed7aa");
    expect(corQuintil(null)).toBe("#d1d5db");
    expect(legendaQuintisIdeb([5.3, 5.5, 5.7, 6]).map((l) => l.texto)).toEqual(
      ["até 5,3 (o quinto mais baixo)", "5,3 a 5,5", "5,5 a 5,7", "5,7 a 6,0", "acima de 6,0 (o quinto mais alto)"]);
    expect(legendaQuintisIdeb([])).toEqual([]);
    expect(corArea(5)).toBe("#4c1d95");
    expect(corArea(null)).toBe("#e5e7eb");
    const [norte, sul, leste] = TERRITORIO_SJC.divisoes.areas.features.map((f) => f.properties);
    expect(textoArea(norte, 8)).toBe("Distrito Norte: 5 de 10 escolas com IDEB abaixo da média da rede (50%)");
    expect(textoArea(leste, 8)).toBe("Distrito Leste: 1 escola com IDEB, menos que o mínimo de 8 para a cor");
    expect(areasOrdenadas(TERRITORIO_SJC.divisoes).map((a) => a.nome)).toEqual(["Distrito Norte", "Distrito Sul"]);
    expect(sul.nome).toBe("Distrito Sul");
    const t = tabelaAreas(TERRITORIO_SJC);
    expect(t.cabecalho).toContain("parte_abaixo");
    expect(t.linhas).toHaveLength(3);
    expect(t.linhas[2]).toEqual(["3549904", "municipal", "anos_iniciais", 2023, "distrito", "D3", "Distrito Leste", 3, 1, 1, 1, "não", 8]);
    expect(nomeCsvAreas(TERRITORIO_SJC)).toBe("areas-ideb-3549904-anos_iniciais-distrito.csv");
    expect(nomeCsvAreas({ ...TERRITORIO_SJC, rede: "estadual" })).toBe("areas-ideb-3549904-estadual-anos_iniciais-distrito.csv");
  });

  it("#826: as etapas da rede, as escolas, o endereço, os nomes e a rede no CSV", () => {
    expect(etapasDaRede("municipal").map((e) => e.id)).toEqual(["anos_iniciais", "anos_finais"]);
    expect(etapasDaRede("estadual").map((e) => e.id)).toEqual(["anos_iniciais", "anos_finais", "medio"]);
    expect(textoEscolasRede(16, "estadual")).toBe("16 escolas estaduais");
    expect(textoEscolasRede(1)).toBe("1 escola municipal");
    expect(endereco({ codigoIbge: "3549904", etapa: "medio", rede: "estadual" })).toBe("/municipio/contexto-ideb?codigo_ibge=3549904&rede=estadual&etapa=medio");
    expect(endereco({ codigoIbge: "3549904", rede: "municipal" })).toBe("/municipio/contexto-ideb?codigo_ibge=3549904");
    const est = { ...CONTEXTO_SJC, rede: "estadual", etapa: "medio" };
    expect(nomeCsvSintese(est)).toBe("contexto-ideb-3549904-estadual-medio.csv");
    expect(nomeCsvExtremos(est)).toBe("extremos-ideb-3549904-estadual-medio.csv");
    const t = tabelaSintese(est);
    expect(t.cabecalho.at(-1)).toBe("rede");
    expect(t.linhas.every((l) => l.at(-1) === "estadual" && l.length === t.cabecalho.length)).toBe(true);
    expect(tabelaSintese(CONTEXTO_SJC).linhas[0].at(-1)).toBe("municipal");
  });

  it("#707: além do INSE (a parcial)", () => {
    const r = CONTEXTO_SJC.fatores[0];
    expect(temParcial(r)).toBe(true);
    expect(textoParcial(r)).toBe("além do INSE: ρ +0,19 (−0,12 a +0,49), some com o INSE");
    expect(rotuloTipoParcial({ parcial: { tipo: "resiste" } })).toBe("resiste ao INSE");
    expect(textoParcial({ parcial: { tipo: "sem_dado", rho: null } })).toBe("além do INSE: sem dado de INSE suficiente");
    expect(textoParcial({})).toBe("");
    const t = tabelaSintese(CONTEXTO_SJC);
    const i = t.cabecalho.indexOf("rho_parcial_inse");
    expect([t.linhas[0][i], t.linhas[0][t.cabecalho.indexOf("tipo_parcial")]]).toEqual([0.19, "some"]);
    expect(t.linhas.every((l) => l.length === t.cabecalho.length)).toBe(true);
  });

  it("#706: a nota sobre a cor nos CSVs, só quando há", () => {
    const t = tabelaSintese(CONTEXTO_SJC);
    expect(t.linhas.at(-1)[3]).toBe("nota");
    expect(t.linhas.at(-1)[4]).toMatch(/^A cor mede a desigualdade/);
    expect(t.linhas.every((l) => l.length === t.cabecalho.length)).toBe(true);
    const e = tabelaExtremos(CONTEXTO_SJC);
    expect(e.linhas.at(-1)[2]).toBe("nota");
    expect(e.linhas.every((l) => l.length === e.cabecalho.length)).toBe(true);
    const sem = { ...CONTEXTO_SJC, aviso_cor: null };
    expect(tabelaSintese(sem).linhas.some((l) => l[3] === "nota")).toBe(false);
    expect(tabelaExtremos(sem).linhas.some((l) => l[2] === "nota")).toBe(false);
  });

  it("#708: no limite na parcial e nas colunas do CSV", () => {
    const preta = CONTEXTO_SJC.fatores.find((f) => f.id === "pct_preta");
    expect(textoParcial(preta)).toMatch(/some com o INSE · no limite$/);
    expect(rotuloTipoParcial(preta)).toBe("some com o INSE · no limite");
    const t = tabelaSintese(CONTEXTO_SJC);
    const i = t.cabecalho.indexOf("no_limite");
    const analf = t.linhas.find((l) => l[3] === "pct_analfabeto_15mais");
    expect([analf[i], t.linhas[0][i]]).toEqual(["sim", "não"]);
    expect(t.linhas.every((l) => l.length === t.cabecalho.length)).toBe(true);
  });
});
