import { describe, it, expect } from "vitest";
import { textoResumoEfetivos, tabelaEfetivos, nomeCsvEfetivos, itemEfetivosRede, pctEfetivo } from "./efetivos.js";

const linha = (o) => ({ codigo_ibge: "1", municipio: "A", porte: "ate5mil", mes: 12, mes_nome: "dezembro", magisterio: 10, magisterio_efetivos: 5,
  pct_magisterio: 50, nao_docentes: 4, nao_docentes_efetivos: 3, pct_nao_docentes: 75, pct_sem_vinculo: 0, vinculo_incerto: false, ...o });
const R = { uf: "MT", ano: 2025, metodo: "efetivos-v1", meta_pct_magisterio: 90, meta_pct_nao_docentes: 50,
  redes: [linha({}), linha({ codigo_ibge: "2", municipio: "B", vinculo_incerto: true, pct_magisterio: null })],
  redes_meta_magisterio: 0, redes_meta_nao_docentes: 1, redes_vinculo_incerto: 1, totais: { pct_magisterio: 50 } };

describe("efetivos (#1121)", () => {
  it("a frase da UF, com a meta como referência", () => {
    expect(textoResumoEfetivos(R)).toBe("Em 2025, 0 redes de 1 têm 90% ou mais do magistério efetivo na folha declarada ao SIOPE, a referência do PNE; no conjunto, 50%. Nos não docentes, 1 rede chega a 50%. 1 rede declarou a maior parte da folha sem vínculo e fica de fora.");
    expect(textoResumoEfetivos(R)).not.toMatch(/cumpre/);
  });
  it("sem redes", () => expect(textoResumoEfetivos({ uf: "MT", redes: [] })).toMatch(/Nenhuma rede/));
  it("a tabela e o CSV", () => {
    const t = tabelaEfetivos(R);
    expect(t.linhas[1][12]).toBe("não");
    expect(nomeCsvEfetivos(R)).toBe("efetivos-pne-mt-2025.csv");
  });
  it("o item da rede", () => {
    expect(itemEfetivosRede({ pct_magisterio: 56.3, pct_nao_docentes: 60, meta_pct_magisterio: 90, meta_pct_nao_docentes: 50 }).texto)
      .toBe("56,3% do magistério é efetivo na folha (a referência do PNE é 90%); nos não docentes, 60% (referência de 50%).");
    expect(itemEfetivosRede({ vinculo_incerto: true, pct_sem_vinculo: 100 }).nivel).toBe("acao");
    expect(itemEfetivosRede(null)).toBe(null);
  });
  it("pct", () => expect(pctEfetivo(null)).toBe("—"));
});
