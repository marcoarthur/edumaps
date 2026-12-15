import { describe, it, expect, beforeEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import IdebEsperadoEscolaCard from "./IdebEsperadoEscolaCard.svelte";

// #891 (IE-03, D5 revista): a própria escola vê a sua faixa, com a
// persistência (IE-02) e onde perde (IE-01).
const INEP = "60891001";
const URL = `/api/gestor/${INEP}/ideb-esperado`;

const RESPOSTA = {
  versao: "ideb-esperado-v2",
  aviso: "A diferença não é efeito da escola: o modelo só vê o nível socioeconômico dos alunos e a localização.",
  faixas: { acima: "acima do esperado", dentro: "dentro do esperado", abaixo: "abaixo do esperado" },
  casos: { aprendizado: "no aprendizado", fluxo: "no fluxo (reprovação ou abandono)", os_dois: "no aprendizado e no fluxo" },
  id_escola: 60891001,
  etapas: [
    { etapa: "fundamental_i", rotulo: "anos iniciais", ano: 2023,
      aviso_edicoes: "A edição de 2021 foi a da pandemia: a aprovação foi atípica, e a faixa daquele ano diz menos sobre a escola.",
      modelo: { r2: 0.35, erro: 0.5, escolas: 4528, uf: "SP", variaveis: ["inse", "rural"] },
      escola: { id_escola: 60891001, nome: "EMEF Teste", ideb: 4.5, esperado: 5.3, diferenca: -0.8, faixa: "abaixo", caso: "fluxo", perda_fluxo: 0.5,
                edicoes: [{ ano: 2021, faixa: "abaixo", diferenca: -0.6 }, { ano: 2019, faixa: "dentro", diferenca: -0.3 }],
                persistencia: { vezes: 2, edicoes: 3, persistente: 0, so_agora: 0, rotulo: "abaixo em 2 de 3 edições" } } },
    { etapa: "fundamental_ii", rotulo: "anos finais", ano: 2023, sem_modelo: "O modelo precisa de 30 escolas municipais com IDEB e INSE em SP; há 12." },
  ],
};

describe("IdebEsperadoEscolaCard (#891)", () => {
  beforeEach(() => localStorage.clear());

  it("sem sessão (401) o cartão não aparece", async () => {
    server.use(http.get(URL, () => HttpResponse.json({ error: "x" }, { status: 401 })));
    render(IdebEsperadoEscolaCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.queryByTestId("ideb-esperado-escola")).not.toBeInTheDocument();
  });

  it("a faixa, a persistência, onde perde e os avisos", async () => {
    server.use(http.get(URL, () => HttpResponse.json(RESPOSTA)));
    render(IdebEsperadoEscolaCard, { inep: INEP });
    expect(await screen.findByTestId("aviso-esperado-escola")).toHaveTextContent("não é efeito da escola");
    const [ai, af] = screen.getAllByTestId("esperado-escola-etapa");
    expect(ai).toHaveTextContent("IDEB 4,5, esperado 5,3 (diferença −0,8)");
    expect(ai).toHaveTextContent("abaixo do esperado");
    expect(screen.getByTestId("persistencia-escola")).toHaveTextContent("abaixo em 2 de 3 edições (2019: dentro; 2021: abaixo; 2023: abaixo)");
    expect(screen.getByTestId("onde-perde-escola")).toHaveTextContent("no fluxo (reprovação ou abandono)");
    expect(ai).toHaveTextContent("2021 foi a da pandemia");
    expect(af).toHaveTextContent("precisa de 30 escolas");
  });

  it("escola sem IDEB nas redes com modelo: sem cartão", async () => {
    server.use(http.get(URL, () => HttpResponse.json({ ...RESPOSTA, etapas: [] })));
    render(IdebEsperadoEscolaCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.queryByTestId("ideb-esperado-escola")).not.toBeInTheDocument();
  });
});
