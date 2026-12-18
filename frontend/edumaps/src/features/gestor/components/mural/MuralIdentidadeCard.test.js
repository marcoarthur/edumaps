import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import MuralIdentidadeCard from "./MuralIdentidadeCard.svelte";
import { resetIdentidadeMock } from "../../mocks/muralHandlers.js";
import { SESSION_TOKEN } from "../../mocks/fixtures.js";
import { setApiToken } from "@/shared/api/client.js";
import { caber } from "./reduzirImagem.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));
// O jsdom não tem canvas nem createImageBitmap: a redução é testada à parte (caber).
vi.mock("./reduzirImagem.js", async (orig) => ({
  ...(await orig()),
  reduzirImagem: vi.fn(async () => ({ blob: new Blob(["x".repeat(200000)], { type: "image/jpeg" }), largura: 1600, altura: 900 })),
}));
globalThis.URL.createObjectURL ??= () => "blob:teste";
globalThis.URL.revokeObjectURL ??= () => {};

const ALT = "Fachada da escola, com o portão azul e o jardim.";

// #980 (rodada PZ): a foto da escola, os links e a retirada, no painel do gestor.
describe("MuralIdentidadeCard", () => {
  beforeEach(() => {
    resetIdentidadeMock();
    setApiToken(SESSION_TOKEN);
  });

  it("a regra na tela; publicar só com a foto, a descrição e a declaração", async () => {
    render(MuralIdentidadeCard, { inep: "60980001" });
    expect(await screen.findByTestId("mural-capa-regra")).toHaveTextContent("não pode mostrar pessoas identificáveis");
    const publicar = screen.getByTestId("mural-capa-publicar");
    expect(publicar).toBeDisabled();
    const arq = new File(["foto"], "celular.jpg", { type: "image/jpeg" });
    await fireEvent.change(screen.getByTestId("mural-capa-arquivo"), { target: { files: [arq] } });
    expect(await screen.findByText(/Reduzida para 1600×900/)).toHaveTextContent("sem a localização do celular");
    await fireEvent.input(screen.getByTestId("mural-capa-alt"), { target: { value: ALT } });
    expect(publicar).toBeDisabled();
    await fireEvent.click(screen.getByTestId("mural-capa-declaracao"));
    expect(publicar).toBeEnabled();
    await fireEvent.click(publicar);
    expect(await screen.findByTestId("mural-capa-no-ar")).toHaveTextContent("No ar no Mural");
    expect(screen.getByTestId("mural-capa")).toHaveTextContent(ALT);
  });

  it("a foto retirada por pedido: o motivo e repor", async () => {
    resetIdentidadeMock({ capa: { id: 31, largura: 1600, altura: 900, texto_alt: ALT, enviada_em: "2026-12-15",
      retirada: { em: "2026-12-16", por: "pedido", motivo: null },
      pedidos: [{ id: 1, motivo: "Aparece uma criança na janela.", em: "2026-12-16", aberto: true, decisao: null }] } });
    render(MuralIdentidadeCard, { inep: "60980001" });
    const r = await screen.findByTestId("mural-capa-retirada");
    expect(r).toHaveTextContent("Alguém pediu a retirada em 16/12/2026");
    expect(r).toHaveTextContent('"Aparece uma criança na janela."');
    await fireEvent.click(within(r).getByRole("button", { name: "Repor a foto" }));
    expect(await screen.findByTestId("mural-capa-no-ar")).toBeInTheDocument();
  });

  it("a foto retirada pela secretaria: sem repor", async () => {
    resetIdentidadeMock({ capa: { id: 31, largura: 1600, altura: 900, texto_alt: ALT, enviada_em: "2026-12-15",
      retirada: { em: "2026-12-16", por: "rede", motivo: "Foto com o prefeito." }, pedidos: [] } });
    render(MuralIdentidadeCard, { inep: "60980001" });
    const r = await screen.findByTestId("mural-capa-retirada");
    expect(r).toHaveTextContent("A secretaria de educação retirou esta foto em 16/12/2026: Foto com o prefeito.");
    expect(within(r).queryByRole("button", { name: "Repor a foto" })).not.toBeInTheDocument();
  });

  it("os links das redes permitidas; o erro do servidor aparece", async () => {
    resetIdentidadeMock({ permitidas: ["instagram", "site"] });
    render(MuralIdentidadeCard, { inep: "60980001" });
    await screen.findByTestId("mural-links");
    expect(screen.queryByTestId("mural-link-tiktok")).not.toBeInTheDocument();
    await fireEvent.input(screen.getByTestId("mural-link-instagram"), { target: { value: "https://www.instagram.com/escola" } });
    await fireEvent.click(screen.getByTestId("mural-links-salvar"));
    await waitFor(() => expect(screen.getByTestId("mural-link-instagram")).toHaveValue("https://www.instagram.com/escola"));
  });

  it("sem rede permitida, o aviso da secretaria", async () => {
    resetIdentidadeMock({ permitidas: [] });
    render(MuralIdentidadeCard, { inep: "60980001" });
    expect(await screen.findByTestId("mural-links")).toHaveTextContent("não permite links de redes sociais");
  });
});

describe("reduzirImagem: caber", () => {
  it("mantém a proporção e não aumenta", () => {
    expect(caber(4000, 3000)).toEqual({ largura: 1600, altura: 1200 });
    expect(caber(3000, 4000)).toEqual({ largura: 1200, altura: 1600 });
    expect(caber(800, 600)).toEqual({ largura: 800, altura: 600 });
    expect(caber(4000, 3000, 1024)).toEqual({ largura: 1024, altura: 768 });
  });

  it("revisada com pedido novo: segue no ar, o motivo e manter (#984)", async () => {
    resetIdentidadeMock({ capa: { id: 31, largura: 1600, altura: 900, texto_alt: ALT, enviada_em: "2026-12-15", retirada: null,
      revisada: { em: "2026-12-16", pela: "escola" },
      pedidos: [{ id: 2, motivo: "Pedido de novo sobre a foto.", em: "2026-12-17", aberto: true, decisao: null }] } });
    render(MuralIdentidadeCard, { inep: "60980001" });
    expect(await screen.findByTestId("mural-capa-no-ar")).toHaveTextContent("Revisada em 16/12/2026");
    const f = screen.getByTestId("mural-capa-fila");
    expect(f).toHaveTextContent('"Pedido de novo sobre a foto."');
    await fireEvent.click(within(f).getByRole("button", { name: "Manter a foto" }));
    await waitFor(() => expect(screen.queryByTestId("mural-capa-fila")).toBeNull());
  });
});
