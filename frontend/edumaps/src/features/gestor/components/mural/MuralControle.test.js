import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import MuralControle from "./MuralControle.svelte";
import MuralContadorCard from "./MuralContadorCard.svelte";
import { resetMuralMock } from "../../mocks/muralHandlers.js";
import { SESSION_TOKEN } from "../../mocks/fixtures.js";
import { setApiToken } from "@/shared/api/client.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));

// #955 (épico #962): o controle de publicação no Mural e o contador.
describe("MuralControle", () => {
  beforeEach(() => {
    resetMuralMock();
    setApiToken(SESSION_TOKEN);
  });

  it("abre a prévia, pede confirmação e publica", async () => {
    const onMudou = vi.fn();
    render(MuralControle, { inep: "60955001", tipo: "acao", origemId: 7, titulo: "Cantinho de leitura", onMudou });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: Cantinho de leitura" }));
    expect(await screen.findByTestId("mural-previa")).toHaveTextContent("Ação 7");
    expect(screen.getByText("Dado autodeclarado pela gestão da escola")).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Publicar no Mural" }));
    await fireEvent.click(screen.getByRole("button", { name: "Confirmar" }));
    await waitFor(() => expect(onMudou).toHaveBeenCalledWith(true));
    expect(await screen.findByRole("button", { name: "Tirar do Mural" })).toBeInTheDocument();
  });

  it("o cargo vai no lugar do nome; o nome só com a escolha", async () => {
    render(MuralControle, { inep: "60955001", tipo: "acao", origemId: 8, titulo: "Horta" });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: Horta" }));
    const cargo = await screen.findByLabelText(/Cargo ou função/);
    await fireEvent.input(cargo, { target: { value: "Direção" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("Direção"));
    expect(screen.getByTestId("mural-previa")).not.toHaveTextContent("Maria");
    await fireEvent.click(screen.getByLabelText(/Mostrar também o nome/));
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("Maria (Direção)"));
  });

  it("tirar do Mural pede confirmação", async () => {
    const onMudou = vi.fn();
    render(MuralControle, { inep: "60955001", tipo: "meta", origemId: 3, titulo: "Fluência", onMudou });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: Fluência" }));
    await fireEvent.click(await screen.findByRole("button", { name: "Publicar no Mural" }));
    await fireEvent.click(screen.getByRole("button", { name: "Confirmar" }));
    const tirar = await screen.findByRole("button", { name: "Tirar do Mural" });
    const conf = vi.spyOn(window, "confirm").mockReturnValueOnce(false).mockReturnValueOnce(true);
    await fireEvent.click(tirar);
    expect(onMudou).toHaveBeenCalledTimes(1);
    await fireEvent.click(tirar);
    await waitFor(() => expect(onMudou).toHaveBeenLastCalledWith(false));
    conf.mockRestore();
  });
});

describe("MuralContadorCard", () => {
  beforeEach(() => resetMuralMock());

  it("mostra publicados de publicáveis", async () => {
    setApiToken(SESSION_TOKEN);
    render(MuralContadorCard, { inep: "60955001" });
    expect(await screen.findByTestId("mural-contador")).toHaveTextContent("0 publicado(s) de 4");
  });

  it("avisa quando a secretaria suspendeu o Mural (#961)", async () => {
    resetMuralMock({ suspenso: true });
    setApiToken(SESSION_TOKEN);
    render(MuralContadorCard, { inep: "60955001" });
    expect(await screen.findByTestId("mural-fora-do-ar")).toHaveTextContent("suspenso pela secretaria");
  });

  it("avisa as imagens fora do ar e os pedidos na fila (#984)", async () => {
    resetMuralMock({ imagens: { fora_do_ar: 1, na_fila: 2 } });
    setApiToken(SESSION_TOKEN);
    render(MuralContadorCard, { inep: "60955001" });
    const av = await screen.findByTestId("mural-imagens-pendentes");
    expect(av).toHaveTextContent("1 imagem está fora do ar");
    expect(av).toHaveTextContent("2 imagens já revisadas receberam um pedido novo");
  });

  it("sem sessão o cartão não aparece", async () => {
    setApiToken(null);
    render(MuralContadorCard, { inep: "60955001" });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("mural-contador")).toBeNull();
  });
});

describe("MuralControle (documento)", () => {
  beforeEach(() => {
    resetMuralMock();
    setApiToken(SESSION_TOKEN);
  });

  it("sem o tipo não publica; o arquivo pede a confirmação", async () => {
    render(MuralControle, { inep: "60956001", tipo: "documento", origemId: 4, titulo: "ppp.pdf" });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: ppp.pdf" }));
    expect(await screen.findByTestId("mural-bloqueio")).toHaveTextContent("tipo do documento");
    expect(screen.getByRole("button", { name: "Publicar no Mural" })).toBeDisabled();
    await fireEvent.change(screen.getByLabelText("Tipo do documento"), { target: { value: "ppp" } });
    await fireEvent.click(screen.getByLabelText(/Publicar também o arquivo/));
    expect(screen.getByLabelText(/Conferi o arquivo/)).not.toBeChecked();
    await fireEvent.click(screen.getByLabelText(/Conferi o arquivo/));
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("qualquer pessoa pode baixar"));
    expect(screen.getByRole("button", { name: "Publicar no Mural" })).toBeEnabled();
  });
});

describe("MuralContadorCard (contestações)", () => {
  beforeEach(() => {
    resetMuralMock({ comContestacao: true });
    setApiToken(SESSION_TOKEN);
  });

  it("mostra as pendentes e publica a resposta", async () => {
    render(MuralContadorCard, { inep: "60957001" });
    expect(await screen.findByTestId("mural-contestacoes")).toHaveTextContent("1 contestação(ões) sem resposta");
    await fireEvent.click(screen.getByRole("button", { name: "Ver e responder" }));
    expect(await screen.findByText(/A parceria terminou em agosto/)).toBeInTheDocument();
    await fireEvent.input(screen.getByLabelText(/Resposta \(pública/), { target: { value: "O termo foi prorrogado." } });
    await fireEvent.click(screen.getByRole("button", { name: "Publicar a resposta" }));
    expect(await screen.findByText(/Sua resposta .*O termo foi prorrogado/)).toBeInTheDocument();
    await waitFor(() => expect(screen.getByTestId("mural-contestacoes")).toHaveTextContent("0 contestação(ões) sem resposta"));
  });
});

describe("MuralControle (reunião)", () => {
  beforeEach(() => {
    resetMuralMock();
    setApiToken(SESSION_TOKEN);
  });

  it("publica as deliberações escritas para o Mural, com o conselho", async () => {
    render(MuralControle, { inep: "60958001", tipo: "reuniao", origemId: 9, titulo: "Conselho de março" });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: Conselho de março" }));
    expect(await screen.findByTestId("mural-bloqueio")).toHaveTextContent("a ata nunca é publicada");
    await fireEvent.input(screen.getByLabelText(/Deliberações para o Mural/), { target: { value: "1. Aprovado o calendário." } });
    await fireEvent.input(screen.getByLabelText(/Aprovadas pelo conselho/), { target: { value: "2026-12-10" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("Aprovado o calendário"));
    expect(screen.getByTestId("mural-previa")).toHaveTextContent("Aprovada pelo conselho escolar em 10/12/2026");
    expect(screen.getByRole("button", { name: "Publicar no Mural" })).toBeEnabled();
  });
});

describe("MuralControle (consulta)", () => {
  beforeEach(() => {
    resetMuralMock();
    setApiToken(SESSION_TOKEN);
  });

  it("mostra o agregado na prévia e grava a metodologia", async () => {
    render(MuralControle, { inep: "60959001", tipo: "consulta", origemId: 5, titulo: "esta pesquisa" });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: esta pesquisa" }));
    const previa = await screen.findByTestId("mural-previa");
    expect(previa).toHaveTextContent("Sim: 7 (58,3%)");
    expect(previa).toHaveTextContent("Outras opções: menos de 3 respostas");
    await fireEvent.input(screen.getByLabelText(/Metodologia breve/), { target: { value: "Questionário enviado pelo grupo da turma." } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("Questionário enviado pelo grupo da turma."));
  });
});

describe("MuralControle (PDDE)", () => {
  beforeEach(() => {
    resetMuralMock();
    setApiToken(SESSION_TOKEN);
  });

  it("mostra o recebido oficial e o gasto declarado, e grava a nota", async () => {
    render(MuralControle, { inep: "60960001", tipo: "pdde", origemId: 2026, titulo: "PDDE 2026" });
    await fireEvent.click(screen.getByRole("button", { name: "Mural: PDDE 2026" }));
    const pdde = await screen.findByTestId("mural-previa-pdde");
    expect(pdde.textContent.replace(/\s/g, " ")).toMatch(/Recebido do FNDE: R\$ 3\.705,00 \(Dado oficial do FNDE\)/);
    expect(pdde).toHaveTextContent("Dado autodeclarado pela gestão da escola");
    expect(pdde.textContent.replace(/\s/g, " ")).toMatch(/Saldo estimado: R\$ 1\.504,75/);
    await fireEvent.input(screen.getByLabelText(/Nota da escola/), { target: { value: "O saldo vai para a reforma do pátio." } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar e ver a prévia" }));
    await waitFor(() => expect(screen.getByTestId("mural-previa")).toHaveTextContent("reforma do pátio"));
  });
});
