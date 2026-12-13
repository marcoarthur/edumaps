// src/features/rede/pages/RedeIdebEsperadoPage.test.js — #697 (D5: só a rede).
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import RedeIdebEsperadoPage from "./RedeIdebEsperadoPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN } from "@/features/gestor/mocks/fixtures.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";

const entrarCom = (t) => { setSessaoToken(t); setApiToken(t); };

describe("RedeIdebEsperadoPage (#697)", () => {
  beforeEach(() => window.localStorage.clear());
  afterEach(() => { clearSessaoToken(); setApiToken(null); });

  it("as escolas com a faixa, em ordem alfabética, o modelo e os avisos", async () => {
    entrarCom(REDE_TOKEN);
    render(RedeIdebEsperadoPage);
    expect(await screen.findByTestId("aviso-esperado")).toHaveTextContent("não é efeito da escola");
    const [ai, af] = screen.getAllByTestId("esperado-etapa");
    expect(within(ai).getByTestId("frase-esperado")).toHaveTextContent("1 escola da rede está dentro do esperado, 1 acima e 1 abaixo");
    expect(within(ai).getByTestId("aviso-fraco")).toHaveTextContent("o contexto explica pouco");
    const t = within(ai).getByRole("table", { name: "IDEB e esperado, anos iniciais, 2023" });
    const nomes = within(t).getAllByRole("rowheader").map((r) => r.textContent.trim());
    expect(nomes).toEqual([...nomes].sort((a, b) => a.localeCompare(b, "pt-BR")));
    expect(within(t).getByRole("rowheader", { name: "EMEF Rede Um" }).closest("tr")).toHaveTextContent("6,15,2+0,9 acima do esperado");
    expect(within(t).getByRole("rowheader", { name: "EMEF Rede Dois" }).closest("tr")).toHaveTextContent("−0,8 abaixo do esperado");
    expect(within(t).getByRole("rowheader", { name: "EMEF Rio Novo" }).closest("tr")).toHaveTextContent("sem o INSE da escola");
    expect(within(ai).getByTestId("modelo-esperado")).toHaveTextContent("pelo INSE dos alunos e pela localização (rural), com 420 escolas municipais de RO; R² 0,12");
    expect(within(af).getByTestId("sem-modelo")).toHaveTextContent("precisa de 30 escolas");
  });

  it("a conta que não é de rede não vê a página", async () => {
    entrarCom(SESSION_TOKEN);
    render(RedeIdebEsperadoPage);
    expect(await screen.findByText("Esta página é das contas de rede (secretarias).")).toBeInTheDocument();
  });
});
