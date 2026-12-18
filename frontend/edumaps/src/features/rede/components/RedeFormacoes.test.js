// #993 (rodada PD): a rede cadastra as formações dela; as nacionais, só para ver.
import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeFormacoes from "./RedeFormacoes.svelte";

describe("RedeFormacoes (#993)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("a nacional sem botões; a rede cadastra a sua com a rede do vínculo", async () => {
    render(RedeFormacoes);
    const [nac] = await screen.findAllByTestId("formacao-item");
    expect(nac).toHaveTextContent("nacional");
    expect(within(nac).queryByRole("button", { name: /Editar|Remover/ })).toBeNull();

    const form = screen.getByRole("form", { name: "Cadastrar formação" });
    await fireEvent.input(within(form).getByLabelText("Nome da formação"), { target: { value: "Formação da rede" } });
    await fireEvent.input(within(form).getByLabelText("Quem oferece"), { target: { value: "Secretaria" } });
    await fireEvent.input(within(form).getByLabelText("Link oficial da oferta"), { target: { value: "https://exemplo.test/r" } });
    await fireEvent.input(within(form).getByLabelText("Carga horária declarada (h)"), { target: { value: "90" } });
    await fireEvent.input(within(form).getByLabelText("Fonte (onde foi conferida)"), { target: { value: "Edital" } });
    expect(within(form).queryByLabelText("Abrangência")).toBeNull();
    await fireEvent.submit(form);
    expect(await screen.findByRole("status")).toHaveTextContent("as escolas da rede veem");
    const [item] = screen.getAllByTestId("formacao-item");
    expect(item).toHaveTextContent("Formação da rede");
    expect(item).toHaveTextContent("da sua rede");
    expect(within(item).getByRole("button", { name: "Editar Formação da rede" })).toBeInTheDocument();
  });

  it("a rede indica a nacional às escolas, e deixa de indicar (#1003, GM-06)", async () => {
    render(RedeFormacoes);
    const caixa = await screen.findByRole("checkbox", { name: "A rede indica Curso nacional de gestão escolar" });
    expect(caixa).not.toBeChecked();
    await fireEvent.click(caixa);
    expect(await screen.findByRole("status")).toHaveTextContent("as escolas da rede veem");
    expect(screen.getByTestId("formacao-indicar")).toHaveTextContent("desde 18/12/2026");
    expect(screen.getByRole("checkbox", { name: "A rede indica Curso nacional de gestão escolar" })).toBeChecked();
  });

  it("no modo admin, a abrangência (nacional ou a UF) e a edição da nacional", async () => {
    const f = { id: 1, nome: "Nacional", ofertante: "MEC", url: "https://exemplo.test/n", carga_horaria: 80, modalidade: "online",
      modalidade_rotulo: "a distância (on-line)", gratuito: true, escopo: "nacional", fonte: "x", conferido_em: "2026-12-01", antiga: false };
    const api = {
      listar: vi.fn().mockResolvedValue({ aviso: "", ufs: ["AC", "SP"], formacoes: [f] }),
      criar: vi.fn(),
      editar: vi.fn().mockResolvedValue({ aviso: "", formacoes: [{ ...f, carga_horaria: 120 }] }),
      remover: vi.fn(),
    };
    render(RedeFormacoes, { props: { modo: "admin", api } });
    await fireEvent.click(await screen.findByRole("button", { name: "Editar Nacional" }));
    const form = screen.getByRole("form", { name: "Editar formação" });
    expect(within(form).getByLabelText("Abrangência")).toBeInTheDocument();
    expect(screen.queryByTestId("formacao-indicar")).toBeNull();
    await fireEvent.input(within(form).getByLabelText("Carga horária declarada (h)"), { target: { value: "120" } });
    await fireEvent.submit(form);
    expect(api.editar).toHaveBeenCalledWith(1, expect.objectContaining({ carga_horaria: 120, sg_uf: null }));
    expect(await screen.findByRole("status")).toHaveTextContent("Formação atualizada");
  });
});
