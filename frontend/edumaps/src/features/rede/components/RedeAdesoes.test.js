import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeAdesoes from "./RedeAdesoes.svelte";

const REDE = { tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal" };
const PROG = [{ id: "equidade-srm", nome: "PDDE Equidade, Sala de Recursos Multifuncionais (SRM)" },
              { id: "diversidades-campo", nome: "PDDE Equidade, Diversidades, Educação do Campo" }];
const NACIONAL = { id: 1, programa: "diversidades-campo", nome: PROG[1].nome, inicio: "2026-12-01", fim: "2026-12-20",
  aviso_url: "https://www.gov.br/mec/aviso", observacao: null, escopo: "nacional", tp_dependencia: null, co_municipio: null };

describe("RedeAdesoes (#869)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("lista as janelas (a nacional só para ver), informa a da rede e remove", async () => {
    let enviado = null;
    let janelas = [NACIONAL];
    server.use(
      http.get("/api/rede/adesoes", () => HttpResponse.json({ programas: PROG, redes: [REDE], janelas })),
      http.post("/api/rede/adesoes", async ({ request }) => {
        enviado = await request.json();
        janelas = [NACIONAL, { ...enviado, id: 2, nome: PROG[0].nome, escopo: "rede" }];
        return HttpResponse.json({ id: 2, janelas }, { status: 201 });
      }),
      http.delete("/api/rede/adesoes/2", () => { janelas = [NACIONAL]; return HttpResponse.json({ janelas }); }),
    );
    render(RedeAdesoes);
    const lista = await screen.findByRole("list", { name: "Janelas de adesão informadas" });
    expect(lista).toHaveTextContent("de 01/12/2026 a 20/12/2026");
    expect(lista).toHaveTextContent("nacional (administração do EduMaps)");
    expect(within(lista).getByRole("link", { name: "aviso oficial" })).toHaveAttribute("href", NACIONAL.aviso_url);
    expect(within(lista).queryByRole("button", { name: /Remover/ })).toBeNull();

    const f = screen.getByRole("form", { name: "Informar janela de adesão" });
    await fireEvent.change(within(f).getByLabelText("Programa"), { target: { value: "equidade-srm" } });
    await fireEvent.input(within(f).getByLabelText("Início"), { target: { value: "2026-12-10" } });
    await fireEvent.input(within(f).getByLabelText("Fim"), { target: { value: "2026-12-31" } });
    await fireEvent.input(within(f).getByLabelText("Link do aviso oficial"), { target: { value: " https://www.gov.br/fnde/srm " } });
    await fireEvent.submit(f);
    expect(await screen.findByRole("status")).toHaveTextContent("As escolas compatíveis recebem o aviso do assessor.");
    expect(enviado).toEqual({ tp_dependencia: 3, co_municipio: 1100015, programa: "equidade-srm", inicio: "2026-12-10", fim: "2026-12-31",
      aviso_url: "https://www.gov.br/fnde/srm", observacao: null });
    const remover = await screen.findByRole("button", { name: "Remover a janela de PDDE Equidade, Sala de Recursos Multifuncionais (SRM)" });
    await fireEvent.click(remover);
    expect(await screen.findByText("Janela removida.")).toBeInTheDocument();
  });

  it("sem janela: diz que o assessor não avisa nada; o erro da API aparece", async () => {
    server.use(
      http.get("/api/rede/adesoes", () => HttpResponse.json({ programas: PROG, redes: [REDE], janelas: [] })),
      http.post("/api/rede/adesoes", () => HttpResponse.json({ error: "O fim da janela não pode ser antes do início." }, { status: 400 })),
    );
    render(RedeAdesoes);
    const f = await screen.findByRole("form", { name: "Informar janela de adesão" });
    expect(screen.getByText(/Sem janela informada, o assessor não diz nada/)).toBeInTheDocument();
    await fireEvent.submit(f);
    expect(await screen.findByRole("alert")).toHaveTextContent("O fim da janela não pode ser antes do início.");
  });
});
