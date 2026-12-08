// #801 (DU-05): as crianças da idade da etapa nascidas no município (SINASC)
// ao lado das matrículas de todas as redes.
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import { textoNascidos, nascidosDa } from "./matriculasRedes.js";
import { OUTRAS, v } from "./matriculasRedes.fixture.js";
import MatriculasOutrasRedes from "../components/MatriculasOutrasRedes.svelte";

const anos = (a, b, c, extra = {}) => [{ ano: 2023, total: a, ...extra }, { ano: 2024, total: b }, { ano: 2025, total: c }];
const COM = {
  ...OUTRAS,
  redes: OUTRAS.redes.map((r) => (r.rede === "total"
    ? { ...r, etapas: [...r.etapas, { etapa: "pre_escola", rotulo: "Pré-escola", anos: [], variacao: v(-492, -6.3) }] }
    : r)),
  nascidos: {
    fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.",
    etapas: {
      pre_escola: { anos: anos(7912, 7600, 7300), variacao: v(-612, -7.7), preliminar: false },
      creche: { anos: anos(15000, 14800, null), variacao: null, variacao_motivo: "sem_edicao_atual", preliminar: true },
    },
  },
};

describe("nascidos do SINASC (#801)", () => {
  it("a frase da pré-escola, com as matrículas de todas as redes", () => {
    expect(textoNascidos(COM, "pre_escola")).toBe(
      "Crianças da idade da pré-escola (4 e 5 anos) nascidas em Taubaté: 7.912 na edição de 2023 e 7.300 na de 2025 (-7,7%). "
      + "As matrículas de todas as redes do município na etapa: -6,3%.");
  });

  it("sem a coorte inteira, diz; fora da creche e da pré, nada", () => {
    expect(textoNascidos(COM, "creche")).toBe("Crianças da idade da creche (0 a 3 anos) nascidas em Taubaté: a série do SINASC ainda não cobre todas as idades da coorte.");
    expect(textoNascidos(COM, "anos_iniciais")).toBe("");
    expect(nascidosDa(OUTRAS, "pre_escola")).toBeUndefined();
  });

  it("no bloco das outras redes, só na etapa com a série, com o aviso", async () => {
    render(MatriculasOutrasRedes, { dados: COM });
    expect(screen.queryByTestId("outras-redes-nascidos")).toBeNull();
    await userEvent.selectOptions(screen.getByTestId("outras-redes-etapa"), "pre_escola");
    expect(screen.getByTestId("outras-redes-nascidos")).toHaveTextContent("7.912 na edição de 2023");
    expect(screen.getByTestId("outras-redes-nascidos-aviso")).toHaveTextContent("os nascidos de abril de 2017 a março de 2019");
  });
});
