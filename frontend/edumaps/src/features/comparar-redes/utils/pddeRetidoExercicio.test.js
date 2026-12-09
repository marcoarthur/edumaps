// #810 (DV-04): o PDDE retido por exercício na comparação de redes: o
// seletor, as prefeituras que saíram da lista e o CSV com o exercício.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import PddeRetidoRedes from "../components/PddeRetidoRedes.svelte";
import { RETIDO } from "./pddeRetido.fixture.js";
import { textoSaiu, tabelaRetido, nomeCsvRetido, textoResumoRetido } from "./pddeRetido.js";

const COM = {
  ...RETIDO, exercicio: 2025, exercicios_disponiveis: [2025, 2024], metodo: "pdde-retido-v2",
  aviso_saiu: "O PDDE Info não publica o pagamento retroativo à parte.",
  resumo: { ...RETIDO.resumo, saiu: { exercicio_anterior: 2024, exercicio: 2025, prefeituras: 1, escolas: 134, devido: 2763904, pago: 69655, sem_pagar: 2694249 } },
  pais: { ...RETIDO.pais, saiu: { exercicio_anterior: 2024, exercicio: 2025, prefeituras: 59, escolas: 742, devido: 8878281, pago: 1283252, sem_pagar: 7595029 } },
};

describe("o PDDE retido por exercício (#810)", () => {
  it("as que saíram da lista: a UF e o país", () => {
    expect(textoSaiu(COM)).toBe(
      "1 prefeitura com pendência da prefeitura em 2024 em AM não tem pendência em 2025; nas escolas dela, R$ 2.694.249 de 2024 seguem sem pagamento no dado do FNDE. "
      + "No país, 59 prefeituras, com R$ 7.595.029 de 2024 sem pagamento.");
    expect(textoSaiu({ ...COM, resumo: { ...COM.resumo, saiu: { ...COM.resumo.saiu, prefeituras: 0 } }, pais: null }))
      .toBe("Nenhuma prefeitura de AM com pendência em 2024 saiu da lista em 2025.");
    expect(textoSaiu(RETIDO)).toBe("");
  });

  it("a frase da UF diz o exercício; o CSV traz o exercício e o ano no nome", () => {
    expect(textoResumoRetido(COM)).toMatch(/no exercício de 2025\.$/);
    const t = tabelaRetido(COM);
    expect(t.cabecalho[0]).toBe("Exercício");
    expect(t.linhas[0][0]).toBe(2025);
    expect(t.linhas.some((l) => String(l[0]).startsWith("1 prefeitura com pendência"))).toBe(true);
    expect(nomeCsvRetido(COM)).toBe("pdde-retido-AM-2025.csv");
  });

  it("o seletor recarrega o bloco no exercício escolhido", async () => {
    const carregar = vi.fn().mockResolvedValueOnce(COM).mockResolvedValueOnce({ ...COM, exercicio: 2024, resumo: { ...COM.resumo, saiu: null }, pais: { ...COM.pais, saiu: null } });
    render(PddeRetidoRedes, { carregar });
    expect(await screen.findByTestId("retido-saiu")).toHaveTextContent("seguem sem pagamento no dado do FNDE");
    expect(screen.getByTestId("retido-saiu-aviso")).toHaveTextContent("retroativo");
    expect(carregar).toHaveBeenLastCalledWith(null);
    await userEvent.selectOptions(screen.getByTestId("retido-exercicio"), "2024");
    expect(carregar).toHaveBeenLastCalledWith(2024);
    expect(await screen.findByTestId("retido-resumo")).toHaveTextContent("no exercício de 2024");
    expect(screen.queryByTestId("retido-saiu")).toBeNull();
  });

  it("com um exercício só, sem seletor", async () => {
    render(PddeRetidoRedes, { carregar: vi.fn().mockResolvedValue({ ...COM, exercicios_disponiveis: [2025] }) });
    await screen.findByTestId("retido-resumo");
    expect(screen.queryByTestId("retido-exercicio")).toBeNull();
  });
});
