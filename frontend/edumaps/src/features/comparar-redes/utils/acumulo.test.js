import { describe, it, expect } from "vitest";
import { textoResumoUf, tabelaAcumuloUf, redesComIndicio, respostaRedeAcumulo, marcasPessoa, ondePessoa, nomeCsvAcumulo, nomeMes } from "./acumulo.js";

const uf = {
  uf: "MT", ano: 2025, porte: null, limite_horas: 60, metodo: "acumulo-v1",
  totais: { pessoas: 600, acima_60: 6, outro_municipio: 20, algum: 25 },
  redes: [
    { municipio: "Várzea Grande", codigo_ibge: "5108402", porte: "100_500mil", mes: 12, pessoas: 500, acima_60: 5, acima_80: 1, outro_municipio: 18, algum: 22, pct_algum: 4.4 },
    { municipio: "Curvelândia", codigo_ibge: "5103437", porte: "ate_5mil", mes: 11, pessoas: 84, acima_60: 1, acima_80: 0, outro_municipio: 2, algum: 3, pct_algum: 3.57 },
    { municipio: "Sem Nada", codigo_ibge: "5100000", porte: "ate_5mil", mes: 12, pessoas: 16, acima_60: 0, acima_80: 0, outro_municipio: 0, algum: 0, pct_algum: 0 },
  ],
};

describe("indício de acúmulo (#1117)", () => {
  it("a frase da UF conta as redes com indício e as contagens rede a rede", () => {
    expect(textoResumoUf(uf)).toBe("Em 2025, das 3 redes municipais de MT com a folha no SIOPE, 2 têm ao menos um profissional com indício de acúmulo: 6 profissionais com a carga somada acima de 60 h e 20 na folha de outro município, contados rede a rede.");
    expect(textoResumoUf({ ...uf, redes: [uf.redes[2]] })).toMatch(/nenhuma tem profissional com indício/);
    expect(textoResumoUf({ uf: "AC", redes: [] })).toBe("Nenhuma rede municipal de AC tem a folha do SIOPE na base.");
  });
  it("a tabela e o CSV só com as redes com indício, sem nome de pessoa", () => {
    expect(redesComIndicio(uf).map((x) => x.municipio)).toEqual(["Várzea Grande", "Curvelândia"]);
    const t = tabelaAcumuloUf(uf);
    expect(t.cabecalho).toContain("Carga somada acima de 60 h");
    expect(t.linhas[1]).toEqual(["Curvelândia", "5103437", expect.any(String), 2025, "novembro", 84, 1, 0, 2, 3, 3.57, "acumulo-v1"]);
    expect(nomeCsvAcumulo(uf)).toBe("indicio-acumulo-mt-2025.csv");
    expect(nomeMes(12)).toBe("dezembro");
  });
  it("a resposta da rede diz quantos e por quê", () => {
    const r = respostaRedeAcumulo({ municipio: "Cuiabá (MT)", mes: 12, pessoas_folha: 9312, algum: 30, acima_60: 25, acima_80: 2, outro_municipio: 6 }, 60, 2025);
    expect(r.frase).toBe("Em dezembro de 2025, 30 dos 9.312 profissionais da folha de Cuiabá (MT) têm indício de acúmulo, para conferir:");
    expect(r.itens.map((i) => i.texto)).toEqual(["25 com a carga somada acima de 60 h (2 acima de 80 h)", "6 na folha de outro município"]);
    expect(respostaRedeAcumulo({ municipio: "X", mes: 12, pessoas_folha: 10, algum: 0 }, 60, 2025).frase).toMatch(/nenhum dos 10 profissionais/);
    expect(respostaRedeAcumulo({ municipio: "X", mes: null }, 60, 2025).frase).toBe("A folha de X não está na base em 2025.");
  });
  it("as marcas e o onde de cada pessoa", () => {
    expect(marcasPessoa({ acima_60: true, outro_municipio: true })).toBe("acima de 60 h e em outro município");
    expect(ondePessoa({ escolas_rede: 2, outros: [] })).toBe("2 escolas da rede");
    expect(ondePessoa({ escolas_rede: 0, outros: ["Várzea Grande (MT)"] })).toBe("no total da Secretaria, sem escola; também em Várzea Grande (MT)");
  });
});
