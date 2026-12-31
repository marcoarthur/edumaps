// src/features/mapa-uf/utils/mapaUf.test.js
// #825 (GE-01): as cores, os textos, a concentração e as exportações do mapa da UF.
import { describe, it, expect } from "vitest";
import { textoReta, textoEsperado, corClasse, COR_SEM_DADO, formatarValor, textoValor, textoPeriodo, tituloMapa, textoConcentracao, textoRegraConcentracao,
  criticos, tabelaMapa, nomeArquivo, geojsonComValores, endereco, enderecoContexto } from "./mapaUf.js";
import { DADOS, MALHA } from "./mapaUf.fixture.js";

describe("mapaUf (#825)", () => {
  it("a classe 1 é vermelha e o sem dado é cinza", () => {
    expect(corClasse(1)).toBe("#ca0020");
    expect(corClasse(5)).toBe("#0571b0");
    expect(corClasse(null)).toBe(COR_SEM_DADO);
    expect(corClasse(5, "pdde")).toBe("#92c5de");
  });

  it("os valores pela unidade", () => {
    expect(formatarValor(-11.8, "pct")).toBe("−11,8%");
    expect(formatarValor(3, "pct")).toBe("+3,0%");
    expect(formatarValor(2.4, "pp")).toBe("+2,4 pp");
    expect(formatarValor(5.6, "ideb")).toBe("5,6");
    expect(formatarValor(null, "pct")).toBe("sem dado");
    expect(textoValor({ escala: "pdde", unidade: "pct" }, { classe: 5, valor: null })).toBe("sem pendência da prefeitura");
    expect(textoValor({ escala: "pdde", unidade: "pct" }, { classe: 1, valor: 100 })).toBe("100%");
  });

  it("o período e o título", () => {
    expect(textoPeriodo(DADOS)).toBe("2025 a 2029");
    expect(textoPeriodo({ periodo: { edicao: 2023 } })).toBe("IDEB 2023");
    expect(textoPeriodo({ periodo: { exercicio: 2025 } })).toBe("exercício 2025");
    expect(tituloMapa(DADOS)).toBe("As crianças da pré-escola até o último ano nascido (2025 a 2029)");
    expect(tituloMapa({ ...DADOS, indicador: "matriculas", rotulo: "A matrícula", rotulo_etapa: "Creche" })).toBe("A matrícula, creche (2025 a 2029)");
  });

  it("a frase da concentração: o destaque, espalhada e nenhuma", () => {
    expect(textoConcentracao(DADOS)).toBe(
      "A classe crítica (queda de 15% ou mais) se concentra na região de São Paulo: 2 dos 3 municípios da região (66,7%), contra 40% na UF (1,7 vezes).");
    const esp = { ...DADOS, concentracao: { ...DADOS.concentracao, destaque: null, espalhada: true } };
    expect(textoConcentracao(esp)).toBe(
      "A classe crítica (queda de 15% ou mais, 2 municípios) está espalhada pela UF: nenhuma região intermediária chega a 1,5 vez a parte da UF (40%).");
    expect(textoConcentracao({ ...DADOS, concentracao: { ...DADOS.concentracao, n_critica: 0, destaque: null } }))
      .toBe("Nenhum município na classe crítica (queda de 15% ou mais).");
    expect(textoConcentracao({ ...DADOS, concentracao: null })).toBe("");
    expect(textoRegraConcentracao(DADOS)).toContain("1,5 vez a parte da UF, com ao menos 3 municípios");
  });

  it("os críticos do pior ao menos pior (no PDDE, a maior parte retida primeiro)", () => {
    expect(criticos(DADOS).map((m) => m.municipio)).toEqual(["Diadema", "Santo André"]);
    const pdde = { escala: "pdde", municipios: [{ municipio: "A", valor: 80, classe: 1 }, { municipio: "B", valor: 100, classe: 1 }, { municipio: "C", classe: 5 }] };
    expect(criticos(pdde).map((m) => m.municipio)).toEqual(["B", "A"]);
  });

  it("o CSV, o GeoJSON e o endereço", () => {
    const t = tabelaMapa(DADOS);
    expect(t.cabecalho).toContain("regiao_intermediaria");
    expect(t.linhas[0]).toEqual(["3513801", "Diadema", "São Paulo", "municipal", "geracao_futura", "pre_escola", "2025 a 2029", -21.2, 1, "queda de 15% ou mais", "mapa-uf-v1"]);
    expect(t.linhas.at(-1)[7]).toBeNull();
    expect(t.linhas.at(-1)[9]).toBe("sem dado");
    expect(nomeArquivo(DADOS)).toBe("mapa-uf-sp-geracao_futura-pre_escola");
    const g = geojsonComValores(MALHA, DADOS);
    expect(g.features[0].properties).toMatchObject({ codigo_ibge: "3513801", valor: -21.2, classe: 1, indicador: "geracao_futura" });
    expect(g.features[0].geometry).toEqual(MALHA.features[0].geometry);
    expect(endereco({ uf: "SP", indicador: "ideb", etapa: "anos_finais" })).toBe("/uf/mapa?uf=SP&indicador=ideb&etapa=anos_finais");
    expect(endereco({})).toBe("/uf/mapa");
  });

  it("#826: o endereço do contexto do IDEB na rede e na etapa do mapa", () => {
    expect(enderecoContexto({ rede: "estadual", etapa: "medio" }, "3549904")).toBe("/municipio/contexto-ideb?codigo_ibge=3549904&rede=estadual&etapa=medio");
    expect(enderecoContexto({ rede: "municipal", etapa: "anos_finais" }, 3549904)).toBe("/municipio/contexto-ideb?codigo_ibge=3549904&etapa=anos_finais");
    expect(enderecoContexto({ rede: "municipal", etapa: "pre_escola" }, "1")).toBe("/municipio/contexto-ideb?codigo_ibge=1");
    expect(enderecoContexto({ rede: "municipal", etapa: "medio" }, "1")).toBe("/municipio/contexto-ideb?codigo_ibge=1");
  });

  it("a rede estadual (#826) no CSV, no nome do arquivo, no GeoJSON e no endereço", () => {
    const est = { ...DADOS, rede: "estadual", indicador: "ideb", etapa: "medio" };
    expect(tabelaMapa(est).linhas[0][3]).toBe("estadual");
    expect(nomeArquivo(est)).toBe("mapa-uf-sp-estadual-ideb-medio");
    expect(nomeArquivo({ ...DADOS, rede: "municipal" })).toBe("mapa-uf-sp-geracao_futura-pre_escola");
    expect(geojsonComValores(MALHA, est).features[0].properties.rede).toBe("estadual");
    expect(endereco({ uf: "SP", rede: "estadual", indicador: "ideb", etapa: "medio" })).toBe("/uf/mapa?uf=SP&rede=estadual&indicador=ideb&etapa=medio");
    expect(endereco({ uf: "SP", rede: "municipal", indicador: "ideb" })).toBe("/uf/mapa?uf=SP&indicador=ideb");
  });

  it("#825: o IDEB contra o INSE: o resíduo, a reta, o cartão e as colunas do CSV", () => {
    const d = { ...DADOS, indicador: "ideb_inse", unidade: "ideb", etapa: "anos_iniciais",
      reta: { versao: "ideb-inse-uf-v1", n: 334, r2: 0.18, min_escolas: 3 },
      municipios: [{ codigo_ibge: "3509502", municipio: "Campinas", nm_rgint: "Campinas", valor: -0.85, classe: 1, ideb: 5.7, inse: 5.44, esperado: 6.55, escolas: 39 }] };
    expect(textoValor(d, { valor: -0.85 })).toBe("−0,85 ponto do IDEB");
    expect(textoValor(d, { valor: 1.08 })).toBe("+1,08 ponto do IDEB");
    expect(textoValor(d, { valor: null })).toBe("sem dado");
    expect(textoReta(d)).toContain("R² 0,18");
    expect(textoReta({ ...d, reta: { ...d.reta, r2: null } })).toBe("");
    expect(textoReta(DADOS)).toBe("");
    expect(textoEsperado({ ideb: 5.7, inse: 5.44, esperado: 6.55, escolas: 1 })).toBe("IDEB 5,70; o esperado pelo INSE 5,44 seria 6,55 (1 escola)");
    // #921: a origem do IDEB da rede
    expect(textoEsperado({ ideb: 5.6, inse: 5.44, esperado: 6.55, escolas: 39, origem: "inep" })).toBe("IDEB 5,60 (oficial do INEP); o esperado pelo INSE 5,44 seria 6,55 (39 escolas)");
    expect(textoEsperado({ ideb: 5.7, inse: 5.44, esperado: 6.55, escolas: 3, origem: "media_escolas" })).toContain("IDEB 5,70 (média das escolas);");
    const t = tabelaMapa(d);
    expect(t.cabecalho.slice(-6)).toEqual(["ideb", "ideb_origem", "inse", "ideb_esperado", "escolas", "versao_metodo"]);
    expect(t.linhas[0].slice(-6)).toEqual([5.7, null, 5.44, 6.55, 39, "ideb-inse-uf-v1"]);
    expect(tabelaMapa(DADOS).cabecalho).not.toContain("ideb_esperado");
  });
});

// #1133 (MF-01): o magistério efetivo no mapa
describe("o magistério efetivo (#1133)", () => {
  const dados = {
    indicador: "magisterio_efetivo", escala: "pne", unidade: "pct", rede: "municipal", versao: "mapa-uf-v5",
    rotulo: "O magistério efetivo da rede municipal", periodo: { ano: 2025, mes: "dezembro", metodo: "efetivos-v1" },
    classes: [1, 2, 3, 4, 5].map((c) => ({ classe: c, texto: `c${c}` })),
    municipios: [
      { codigo_ibge: "5100102", municipio: "A", valor: 22.5, classe: 1, magisterio: 40, magisterio_efetivos: 9, mes: 12, vinculo_incerto: false },
      { codigo_ibge: "5100201", municipio: "B", valor: null, classe: null, magisterio: 30, magisterio_efetivos: 2, mes: 12, vinculo_incerto: true },
    ],
  };
  it("cores sequenciais, do vermelho ao azul, e o cinza sem dado", () => {
    expect(corClasse(1, "pne")).toBe("#b2182b");
    expect(corClasse(5, "pne")).toBe("#2166ac");
    expect(corClasse(null, "pne")).toBe(COR_SEM_DADO);
  });
  it("o valor sem sinal, e o vínculo incerto dito", () => {
    expect(textoValor(dados, dados.municipios[0])).toBe("22,5% efetivo");
    expect(textoValor(dados, dados.municipios[1])).toMatch(/vínculo incerto/);
  });
  it("o período é o mês da folha", () => {
    expect(textoPeriodo(dados)).toBe("folha de dezembro de 2025");
    expect(tituloMapa(dados)).toBe("O magistério efetivo da rede municipal (folha de dezembro de 2025)");
  });
  it("o CSV leva as contagens, o mês, o vínculo incerto e o método", () => {
    const { cabecalho, linhas } = tabelaMapa(dados);
    expect(cabecalho.slice(-5)).toEqual(["magisterio", "magisterio_efetivos", "mes", "vinculo_incerto", "versao_metodo"]);
    expect(linhas[0].slice(-5)).toEqual([40, 9, 12, "não", "efetivos-v1"]);
    expect(linhas[1].slice(-5)).toEqual([30, 2, 12, "sim", "efetivos-v1"]);
  });
});

