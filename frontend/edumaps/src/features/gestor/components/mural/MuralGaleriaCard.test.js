import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import MuralGaleriaCard from "./MuralGaleriaCard.svelte";
import { resetIdentidadeMock } from "../../mocks/muralHandlers.js";
import { SESSION_TOKEN } from "../../mocks/fixtures.js";
import { setApiToken } from "@/shared/api/client.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));
vi.mock("./reduzirImagem.js", async (orig) => ({
  ...(await orig()),
  reduzirImagem: vi.fn(async () => ({ blob: new Blob(["x".repeat(150000)], { type: "image/jpeg" }), largura: 1600, altura: 1200 })),
}));
globalThis.URL.createObjectURL ??= () => "blob:teste";
globalThis.URL.revokeObjectURL ??= () => {};

const ALT = "Canteiros da horta, com as mudas de alface.";
const img = (id, extra = {}) => ({
  id, papel: "galeria", largura: 1600, altura: 1200, texto_alt: `Imagem ${id} da galeria da escola`, enviada_em: "2026-12-15",
  retirada: null, pedidos: [], ordem: id, entrada_id: null, data_foto: null, ...extra,
});

async function escolherEPreencher({ entrada } = {}) {
  await fireEvent.change(screen.getByTestId("mural-galeria-arquivo"), { target: { files: [new File(["f"], "f.jpg", { type: "image/jpeg" })] } });
  await screen.findByText(/Reduzida para 1600×1200/);
  await fireEvent.input(screen.getByTestId("mural-galeria-alt"), { target: { value: ALT } });
  if (entrada) await fireEvent.change(screen.getByTestId("mural-galeria-entrada"), { target: { value: entrada } });
}

// #981 (rodada PZ): a galeria no painel do gestor.
describe("MuralGaleriaCard", () => {
  beforeEach(() => {
    resetIdentidadeMock();
    setApiToken(SESSION_TOKEN);
  });

  it("a regra; publicar ligada a uma ação, com a declaração", async () => {
    render(MuralGaleriaCard, { inep: "60981001" });
    expect(await screen.findByTestId("mural-galeria-regra")).toHaveTextContent("Sem pessoas identificáveis");
    const publicar = screen.getByTestId("mural-galeria-publicar");
    await escolherEPreencher({ entrada: "501" });
    expect(publicar).toBeDisabled();
    await fireEvent.click(screen.getByTestId("mural-galeria-declaracao"));
    await fireEvent.click(publicar);
    const item = await screen.findByTestId("mural-galeria-item");
    expect(within(item).getByTestId("mural-galeria-ligacao")).toHaveTextContent('Aparece em: Ação do plano, "Horta da escola"');
  });

  it("o PDDE mostra o aviso de não expor equipamentos", async () => {
    render(MuralGaleriaCard, { inep: "60981001" });
    await screen.findByTestId("mural-galeria-regra");
    expect(screen.queryByTestId("mural-galeria-aviso-pdde")).toBeNull();
    await fireEvent.change(screen.getByTestId("mural-galeria-entrada"), { target: { value: "502" } });
    expect(await screen.findByTestId("mural-galeria-aviso-pdde")).toHaveTextContent("não mostre marca");
  });

  it("a ordem: subir a segunda imagem", async () => {
    resetIdentidadeMock({ galeria: [img(1), img(2)] });
    render(MuralGaleriaCard, { inep: "60981001" });
    await screen.findAllByTestId("mural-galeria-item");
    await fireEvent.click(screen.getByRole("button", { name: 'Subir "Imagem 2 da galeria da escola"' }));
    await vi.waitFor(() => expect(screen.getAllByTestId("mural-galeria-item")[0]).toHaveTextContent("Imagem 2"));
  });

  it("a retirada por pedido: o motivo e repor", async () => {
    resetIdentidadeMock({ galeria: [img(1, { retirada: { em: "2026-12-16", por: "pedido" },
      pedidos: [{ id: 9, motivo: "Mostra uma criança de rosto.", em: "2026-12-16", aberto: true }] })] });
    render(MuralGaleriaCard, { inep: "60981001" });
    const r = await screen.findByTestId("mural-galeria-retirada");
    expect(r).toHaveTextContent('"Mostra uma criança de rosto."');
    await fireEvent.click(within(r).getByRole("button", { name: "Repor a imagem" }));
    await vi.waitFor(() => expect(screen.queryByTestId("mural-galeria-retirada")).toBeNull());
  });

  it("cheia: sem o formulário; desligada pela secretaria: o aviso", async () => {
    resetIdentidadeMock({ galeria: [img(1), img(2)], limite: 2 });
    const { unmount } = render(MuralGaleriaCard, { inep: "60981001" });
    expect(await screen.findByTestId("mural-galeria-cheia")).toHaveTextContent("o máximo");
    expect(screen.queryByTestId("mural-galeria-publicar")).toBeNull();
    unmount();
    resetIdentidadeMock({ galeria: [img(1)], galeriaPermitida: false });
    render(MuralGaleriaCard, { inep: "60981001" });
    expect(await screen.findByTestId("mural-galeria-desligada")).toHaveTextContent("não permite a galeria");
    expect(screen.queryByTestId("mural-galeria-publicar")).toBeNull();
  });
});
