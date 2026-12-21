// #1033 (rodada OP, OP-07): a autoavaliação das escolas, lado da rede.
import { describe, it, expect } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedeAutoavaliacao from "./RedeAutoavaliacao.svelte";
import { CATALOGO } from "@/features/autoavaliacao/mocks/handlers.js";

const ENC = [{ cod_inep: 60103301, escola: "Escola A", dimensao: 7, indicador: 1, cor: "vermelho", problema: "Os banheiros não bastam." }];

describe("RedeAutoavaliacao (#1033)", () => {
  it("abaixo do piso: sem retrato, mas com os encaminhados", async () => {
    server.use(http.get("/api/rede/autoavaliacao", () => HttpResponse.json({
      ano: 2026, piso: 5, escolas_rede: 6, escolas_confirmadas: 5, concluidas: 2, em_registro: 1, anos: [{ ano: 2026, concluidas: 2 }],
      agregado: null, encaminhados: ENC, catalogo: CATALOGO })));
    render(RedeAutoavaliacao);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("2 de 5 escolas com a conta confirmada concluíram a autoavaliação de 2026.");
    expect(screen.getByTestId("resposta")).toHaveTextContent("O retrato da rede aparece com 5 escolas concluídas");
    expect(screen.queryByTestId("rede-aa-dimensao")).toBeNull();
    const e = screen.getByTestId("rede-aa-encaminhado");
    expect(e).toHaveTextContent("Os banheiros não bastam.");
    expect(e).toHaveTextContent("Escola A · Ambiente físico escolar: Suficiência do ambiente físico escolar");
  });

  it("com o piso: quantas escolas em cada cor, sem nome de escola", async () => {
    server.use(http.get("/api/rede/autoavaliacao", () => HttpResponse.json({
      ano: 2026, piso: 5, escolas_rede: 6, escolas_confirmadas: 5, concluidas: 5, em_registro: 0, anos: [{ ano: 2026, concluidas: 5 }],
      encaminhados: [], catalogo: CATALOGO, agregado: [
        { dimensao: 1, cores: { verde: 0, amarelo: 1, vermelho: 4 }, indicadores: [
          { indicador: 1, cores: { verde: 1, amarelo: 0, vermelho: 0 } }, { indicador: 2, cores: { verde: 0, amarelo: 0, vermelho: 5 } }] },
        { dimensao: 7, cores: { verde: 0, amarelo: 0, vermelho: 0 }, indicadores: [{ indicador: 1, cores: { verde: 0, amarelo: 0, vermelho: 1 } }] },
      ] })));
    render(RedeAutoavaliacao);
    expect(await screen.findByTestId("resposta")).toHaveTextContent("Ambiente educativo tem mais vermelho (4 escolas).");
    expect(screen.getByTestId("secao-rede-aa-dim-1-resumo")).toHaveTextContent("A dimensão: 0 verde, 1 amarelo, 4 vermelho.");
    await fireEvent.click(screen.getByRole("button", { name: /1\. Ambiente educativo/ }));
    const linhas = within(screen.getAllByTestId("rede-aa-dimensao")[0]).getAllByTestId("rede-aa-indicador");
    expect(linhas[1]).toHaveTextContent("1.2 Alegria");
    expect(linhas[1]).toHaveTextContent("Verde 0");
    expect(linhas[1]).toHaveTextContent("Vermelho 5");
    expect(screen.getByTestId("rede-autoavaliacao")).not.toHaveTextContent("Escola A");
    expect(screen.getByTestId("rede-aa-sem-encaminhados")).toHaveTextContent("Nenhuma escola encaminhou");
  });
});
