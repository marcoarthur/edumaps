// #1121 (EQ-01): os efetivos da folha das redes da UF, só contagens.
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import EfetivosRedes from "./EfetivosRedes.svelte";

const linha = (o) => ({ codigo_ibge: "1", municipio: "Vila A", porte: "ate5mil", mes: 12, mes_nome: "dezembro", magisterio: 10, magisterio_efetivos: 5,
  pct_magisterio: 50, nao_docentes: 4, nao_docentes_efetivos: 3, pct_nao_docentes: 75, pct_sem_vinculo: 0, vinculo_incerto: false,
  meta_magisterio: false, meta_nao_docentes: true, ...o });
const R = { uf: "MT", ano: 2025, anos: [2025, 2024], metodo: "efetivos-v1", meta_pct_magisterio: 90, meta_pct_nao_docentes: 50,
  aviso: "É a folha declarada ao SIOPE.", como: "A pessoa conta uma vez na rede.",
  redes: [linha({}), linha({ codigo_ibge: "2", municipio: "Vila B", vinculo_incerto: true, pct_magisterio: null, pct_sem_vinculo: 100 })],
  redes_meta_magisterio: 0, redes_meta_nao_docentes: 1, redes_vinculo_incerto: 1, totais: { pct_magisterio: 50 } };

describe("EfetivosRedes (#1121)", () => {
  it("a frase, a tabela, a rede de vínculo incerto e o aviso", async () => {
    render(EfetivosRedes, { carregar: async () => R });
    expect(await screen.findByTestId("efetivos-resumo")).toHaveTextContent("0 redes de 1 têm 90% ou mais do magistério efetivo");
    expect(screen.getByTestId("efetivos-1")).toHaveTextContent("50%");
    expect(screen.getByTestId("efetivos-incerto")).toHaveTextContent("vínculo não declarado (100% da folha)");
    expect(screen.getByTestId("efetivos-ano")).toBeInTheDocument();
    expect(screen.getByTestId("efetivos-como")).toHaveTextContent("estratégia 18.1 do PNE");
  });
  it("o erro não derruba a página", async () => {
    render(EfetivosRedes, { carregar: async () => { throw new Error("x"); } });
    expect(await screen.findByRole("alert")).toHaveTextContent("Não foi possível carregar os efetivos");
  });
});
