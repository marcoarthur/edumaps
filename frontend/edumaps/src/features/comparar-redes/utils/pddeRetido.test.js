// #797 (DU-01): os textos e o CSV do PDDE retido das redes.
import { describe, it, expect } from "vitest";
import { listaAnos, textoResumoRetido, textoUex, textoPais, temUexNaLista, tabelaRetido, nomeCsvRetido } from "./pddeRetido.js";
import { RETIDO } from "./pddeRetido.fixture.js";

describe("pddeRetido (#797)", () => {
  it("a frase da UF, a do país e a da UEx", () => {
    expect(textoResumoRetido(RETIDO)).toBe("Em AM, 3 prefeituras têm 207 escolas municipais com pendência da prefeitura (EEx/EM) no PDDE Info: "
      + "R$ 1.233.411 devidos e nada pago, no exercício da pendência (2025).");
    expect(textoPais(RETIDO)).toBe("No país: 73 prefeituras, 646 escolas e R$ 5.108.232 sem pagar.");
    expect(textoUex(RETIDO)).toBe("À parte, 12 escolas com pendência só da escola (UEx), em 5 redes, têm R$ 88.000 sem pagar: essa pendência é da associação da escola, não da prefeitura.");
  });

  it("com pagamento, com porte e sem nenhuma", () => {
    const r = { ...RETIDO, porte: "ate_5mil", exercicios: [2025, 2024, 2023],
      resumo: { ...RETIDO.resumo, prefeituras: 1, escolas: 1, devido: 1500, pago: 500, sem_pagar: 1000 } };
    expect(textoResumoRetido(r)).toBe("Em AM (até 5 mil hab.), 1 prefeitura tem 1 escola municipal com pendência da prefeitura (EEx/EM) no PDDE Info: "
      + "R$ 1.500 devidos e R$ 500 pagos (R$ 1.000 sem pagar), no exercício da pendência (2025, 2024 e 2023).");
    expect(textoResumoRetido({ ...RETIDO, resumo: { prefeituras: 0 } })).toMatch(/^Em AM, nenhuma prefeitura/);
    expect(textoUex({ resumo: { uex: { escolas: 0 } } })).toBe("");
    expect(listaAnos([2025, 2024])).toBe("2025 e 2024");
  });

  it("a coluna da UEx e o CSV", () => {
    expect(temUexNaLista(RETIDO)).toBe(true);
    expect(temUexNaLista({ redes: [RETIDO.redes[0]] })).toBe(false);
    const t = tabelaRetido(RETIDO);
    expect(t.cabecalho).toHaveLength(12);   // #810: o exercício na primeira coluna
    expect(t.linhas[1]).toEqual(["", "1300805", "Borba", "20 a 50 mil hab.", 134, 140, 134, 529413, 0, 529413, 2, 4000]);
    expect(t.linhas.at(-2)[0]).toMatch(/pdde-retido-v1/);
    expect(nomeCsvRetido(RETIDO)).toBe("pdde-retido-AM.csv");
    expect(nomeCsvRetido({ uf: "SP", porte: "ate_5mil" })).toBe("pdde-retido-SP-ate_5mil.csv");
  });
});
