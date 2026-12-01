// src/features/contexto-ideb/utils/contexto.test.js
import { describe, it, expect } from "vitest";
import { textoRho, textoIc, rotuloTipo, textoConfirma, textoEsperado, temIntervalo, escalaIntervalo, gruposComFatores, textoAnos, endereco, filtrarMunicipios, formatarIndicador, corClasse, CORES_CLASSE, COR_SEM_DADO, legendaQuintis, textoClasseEscola, textoRecorte } from "./contexto.js";
import { CONTEXTO_SJC } from "../mocks/fixtures.js";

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
    expect(g.map((x) => [x.id, x.fatores.length])).toEqual([["territorio", 2], ["alunos", 1], ["gestao", 2]]);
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
});
