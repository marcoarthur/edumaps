// #800 (DU-04 da P3): a série do raio por etapa.
import { describe, it, expect } from "vitest";
import { quadroEtapas, textoEtapasSerie, linhaNaEtapa, vistaEtapa, textoTotaisSerie } from "./mercado.js";
import { MERCADO, PUBLICAS, concorrenteEtapas } from "./mercadoEtapas.fixture.js";

const m = () => ({ raio_m: 2000, edicoes_serie: [2023, 2024, 2025], demanda: { idade_0_4: 1500, idade_5_9: 1700, idade_10_14: 1800, idade_15_19: 1900 },
  concorrentes: [concorrenteEtapas], mesma_mantenedora: [],
  totais_serie: { concorrentes: MERCADO, mercado: MERCADO, entraram: 0,
    fecharam: { escolas: 2, matriculas: 46, etapas: { creche: 29, pre_escola: 17, anos_iniciais: 0, anos_finais: 0, medio: 0 },
      escolas_etapas: { creche: 2, pre_escola: 1, anos_iniciais: 0, anos_finais: 0, medio: 0 } }, publicas: PUBLICAS } });

describe("a série do raio por etapa (#800)", () => {
  it("o quadro: privadas, públicas e as crianças da faixa por etapa", () => {
    const q = quadroEtapas(m());
    expect(q.map((x) => x.etapa)).toEqual(["creche", "pre_escola", "anos_iniciais", "anos_finais", "medio"]);
    const pre = q[1];
    expect(pre.privadas).toEqual({ de: 1134, ate: 978, variacao: { de: 2023, ate: 2025, n: -156, pct: -13.8 } });
    expect(pre.publicas.variacao.pct).toBe(5.1);
    expect([pre.criancas, pre.faixa_rotulo]).toEqual([1500, "0 a 4 anos"]);
    expect(q[4].criancas).toBe(1900);
  });

  it("sem públicas no raio, o quadro não tem a coluna delas", () => {
    const x = m();
    x.totais_serie.publicas = { serie: [], redes: [], variacao: null };
    expect(quadroEtapas(x).every((r) => r.publicas === null)).toBe(true);
  });

  it("a frase destaca a etapa que vai contra o total", () => {
    expect(textoEtapasSerie(m())).toBe(
      "O mercado privado do raio cresceu 5% (820 alunos) de 2023 a 2025, mas a pré-escola privada encolheu 13,8% (156 alunos); "
      + "cresceram a creche (+0,4%), os anos iniciais (+1,7%), os anos finais (+14%) e o ensino médio (+8,3%).");
  });

  it("sem divergência, só lista as etapas", () => {
    const x = m();
    x.totais_serie.mercado = { ...MERCADO, variacao_etapas: { ...MERCADO.variacao_etapas, pre_escola: { de: 2023, ate: 2025, n: 10, pct: 0.9 } } };
    expect(textoEtapasSerie(x)).toBe("O mercado privado do raio cresceu 5% (820 alunos) de 2023 a 2025. Por etapa: "
      + "a creche (+0,4%), a pré-escola (+0,9%), os anos iniciais (+1,7%), os anos finais (+14%) e o ensino médio (+8,3%).");
  });

  it("uma linha numa etapa: o total, a variação e o motivo da falta", () => {
    const c = linhaNaEtapa(concorrenteEtapas, "medio");
    expect(c.matriculas_serie.map((e) => e.total)).toEqual([100, 110, 120]);
    expect(c.variacao.pct).toBe(20);
    expect(linhaNaEtapa(concorrenteEtapas, "creche")).toMatchObject({ variacao: null, variacao_motivo: "sem_etapa" });
    expect(linhaNaEtapa(concorrenteEtapas, "total")).toBe(concorrenteEtapas);
  });

  it("a leitura inteira numa etapa: os totais, as públicas por rede e as fechadas", () => {
    const v = vistaEtapa(m(), "pre_escola");
    expect(v.totais_serie.mercado.serie.map((e) => e.total)).toEqual([1134, 1050, 978]);
    expect(v.totais_serie.publicas.redes[0].variacao.pct).toBe(5.1);
    expect(v.totais_serie.publicas.fecharam.matriculas).toBe(17);
    expect(textoTotaisSerie(v)).toContain("O mercado privado do raio encolheu 13,8% (156 alunos) de 2023 a 2025");
    expect(textoTotaisSerie(v)).toContain("1 escola parou ou fechou (17 alunos em 2023, fora da soma)");
    expect(textoTotaisSerie(vistaEtapa(m(), "medio"))).toContain("Nenhuma escola entrou nem fechou");
  });
});
