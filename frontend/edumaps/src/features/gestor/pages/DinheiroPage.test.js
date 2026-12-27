import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import DinheiroPage from "./DinheiroPage.svelte";

const INEP = 60715001;
const ME = { id: 1, cod_inep: INEP, nome: "Gestor", access_role: "gestor" };
const LINHA = `/api/gestor/${INEP}/pdde/linha-do-tempo`;
const UEX = `/api/gestor/${INEP}/pdde/uex`;

const dados = {
  codigo_inep: INEP,
  ligada: true,
  uex: [{ cnpj_uex: "60715000000101", origem: "automatica", confianca: "alta" }],
  anos: [
    {
      ano: 2091, meses: [0, 0, 0, 1000, 0, 0, 0, 0, 0, 500, 0, 0], total: 1500, primeira_parcela: 4,
      calendario: { mes_mediano: 4, mes_p75: 4, n_uex: 4 }, depois_do_calendario: false,
      frase_calendario: "Em 2091, a primeira parcela chegou em abril, dentro do calendário usual (metade das UEx do país recebeu até abril).",
    },
    {
      ano: 2092, meses: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 300, -50], total: 250, primeira_parcela: 11,
      calendario: { mes_mediano: 4, mes_p75: 4, n_uex: 4 }, depois_do_calendario: true,
      frase_calendario: "Em 2092, a primeira parcela chegou em novembro, depois do calendário usual: metade das UEx do país recebeu até abril.",
    },
  ],
  inconstancia: { ano_menor: 2092, ano_maior: 2091, pct_abaixo: 83, frase: "Em 2092, a escola recebeu 83% menos do que em 2091, o ano de maior repasse." },
  por_aluno: { ano: 2092, matriculas: 100, ano_censo: 2025, valor: 2.5, semelhantes: { n: 3, mediana: 4, posicao: "abaixo", escopo: "municipio" } },
  fonte: { nome: "CGU, Portal da Transparência: transferências mensais (PDDE, ação 0515)", url: "https://portaldatransparencia.gov.br/", data_carga: "2026-12-02" },
  versoes: { ligacao: "uex-escola-v1", calendario: "pdde-calendario-v1" },
};

function logado(linha = dados) {
  localStorage.setItem("edumaps_gestor_token", "tok");
  server.use(
    http.get("/api/gestor/me", () => HttpResponse.json(ME)),
    http.get(LINHA, () => HttpResponse.json(linha)),
    http.get(`/api/gestor/${INEP}/pdde/execucao`, () => HttpResponse.json({ codigo_inep: INEP, ano: 2092, anos: [2092], fontes: [], n_acoes_sem_custo: 0, n_acoes_sem_executado: 0, saldo_parado: null, saldo_parado_dias: 120 })),
    http.get(`/api/gestor/${INEP}/pdde/prestacao`, () => HttpResponse.json({ codigo_inep: INEP, ano: 2092, anos: [2092],
      calendario: { informado: false, situacao: "nao_informado" }, recebido: { total: 250, ligada: 1, meses: [] }, executado: 0,
      checklist: [], completo: false, acoes: [], aviso: "O EduMaps não envia nada ao FNDE.", adimplencia: { fonte: false, situacao: [], pendencia_atual: [] } })),
    http.get(UEX, () => HttpResponse.json({ codigo_inep: INEP, ligacao: null, sem_uex: false, sugestao: null, auditoria: [], versao: "uex-escola-v1", tem_pdde: true })),
  );
}

describe("DinheiroPage", () => {
  beforeEach(() => localStorage.clear());

  it("sem sessão pede o login", async () => {
    server.use(http.get("/api/gestor/me", () => HttpResponse.json({ error: "x" }, { status: 401 })));
    render(DinheiroPage);
    expect(await screen.findByText("Entre para ver o dinheiro da escola.")).toBeInTheDocument();
  });

  it("mostra os anos, o calendário, a inconstância, o por aluno e a fonte", async () => {
    logado();
    render(DinheiroPage);
    expect(await screen.findByText("Os repasses por ano")).toBeInTheDocument();
    expect(screen.getByText(/83% menos do que em 2091/)).toBeInTheDocument();
    expect(screen.getByText(/novembro, depois do calendário usual/)).toBeInTheDocument();
    expect(screen.getByText(/R\$\s*1\.500,00/, { selector: "strong" })).toBeInTheDocument();
    expect(screen.getByRole("img", { name: "Repasses do PDDE em 2092, mês a mês" })).toBeInTheDocument();
    expect(screen.getByText(/A mediana de 3 escolas semelhantes/)).toHaveTextContent(/abaixo da mediana/);
    expect(screen.getByText(/carregada em 2026-12-02/)).toBeInTheDocument();
    expect(screen.getByText(/pdde-calendario-v1/)).toBeInTheDocument();
    // a tabela equivalente, com o estorno
    expect(screen.getByText(/-R\$\s*50,00/)).toBeInTheDocument();
  });

  it("a dica do mês aparece ao focar a barra", async () => {
    logado();
    render(DinheiroPage);
    const barra = await screen.findByLabelText(/^dez\/2092:/);
    await fireEvent.focus(barra);
    expect(await screen.findByText("(estorno)", { exact: false })).toBeInTheDocument();
  });

  it("sem UEx ligada: sem linha do tempo e sem R$ 0", async () => {
    logado({ ...dados, ligada: false, anos: [], inconstancia: null, por_aluno: null });
    render(DinheiroPage);
    expect(await screen.findByText(/Nenhuma UEx está ligada a esta escola, então ainda não há repasses/)).toBeInTheDocument();
    expect(screen.queryByText("Os repasses por ano")).not.toBeInTheDocument();
  });

  it("#1077: o ano aberto diz até que mês vai, e os meses não carregados não são \"sem repasse\"", async () => {
    const aberto = { ano: 2093, meses: [0, 0, 0, 700, 0, 0, 0, 0, 0, 0, 0, 0], total: 700, primeira_parcela: 4,
      calendario: null, depois_do_calendario: null, frase_calendario: "Em 2093, a primeira parcela chegou em abril.",
      aberto: { ate_mes: 7, mes_parcial: false } };
    logado({ ...dados, anos: [...dados.anos, aberto],
      por_aluno: { ...dados.por_aluno, ano: 2093, aberto: { ate_mes: 7, mes_parcial: false } } });
    render(DinheiroPage);
    expect(await screen.findByTestId("pdde-escola-ate")).toHaveTextContent("até julho: o ano ainda não acabou na base");
    expect(screen.getAllByTestId("pdde-escola-ate")).toHaveLength(1);
    expect(screen.getAllByTestId("mes-nao-carregado")).toHaveLength(5);   // agosto a dezembro
    expect(screen.getByRole("heading", { name: /Por aluno, em 2093/ })).toHaveTextContent("Por aluno, em 2093 (até julho)");
    expect(screen.getByTestId("por-aluno-aberto")).toHaveTextContent("o valor é o recebido até agora");
  });

  it("poucas semelhantes: sem comparação", async () => {
    logado({ ...dados, por_aluno: { ...dados.por_aluno, semelhantes: { n: 1, mediana: 4, posicao: null, escopo: "estado" } } });
    render(DinheiroPage);
    expect(await screen.findByText(/Poucas escolas semelhantes têm o repasse ligado \(1\)/)).toBeInTheDocument();
  });
});
