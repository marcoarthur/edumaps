import { render, screen, fireEvent } from "@testing-library/svelte";
import { describe, it, expect, beforeEach } from "vitest";
import FontesPage from "./FontesPage.svelte";
import { _resetFontes } from "../api/fontesApi.js";

describe("FontesPage (#428)", () => {
  beforeEach(() => _resetFontes());

  it("um cartão por base, com ano, carga, licença e arquivos", async () => {
    render(FontesPage);
    const censo = await screen.findByTestId("fonte-censo");
    expect(censo).toHaveTextContent("Dado de 2025");
    expect(censo).toHaveTextContent("Última carga: 14/10/2026");
    expect(censo).toHaveTextContent("Licença: consulte os termos do órgão");
    expect(censo).toHaveTextContent(/Usada em: comparação de redes, perfil da escola/);

    const ideb = screen.getByTestId("fonte-ideb");
    expect(ideb).toHaveTextContent("Última carga: não registrada");

    const siope = screen.getByTestId("fonte-siope");
    expect(siope).toHaveTextContent("Licença: Domínio público");
    expect(siope).toHaveTextContent("ab12cd34ef56");
    expect(screen.getByText("Como ler os números")).toBeInTheDocument();
  });

  it("#1091: a versão e o commit do eduBR que gera os relatórios", async () => {
    render(FontesPage);
    const linha = await screen.findByTestId("motor-edubr");
    expect(linha).toHaveTextContent("eduBR 0.1.0 (commit ea9b2c1)");
    expect(linha).not.toHaveTextContent("diferente do fixado");
  });

  it("#1091: sem o serviço analítico, a página segue sem a linha do eduBR", async () => {
    const { server } = await import("../../../mocks/server.js");
    const { http, HttpResponse } = await import("msw");
    server.use(http.get("*/api/fontes/motor", () => HttpResponse.json({ error: "x" }, { status: 503 })));
    render(FontesPage);
    await screen.findByTestId("fonte-censo");
    expect(screen.queryByTestId("motor-edubr")).toBeNull();
  });

  it("#1072: de que anos são os arquivos, e os anos sem o registro", async () => {
    const { server } = await import("../../../mocks/server.js");
    const { http, HttpResponse } = await import("msw");
    const { FONTES_FIXTURE } = await import("../mocks/fixtures.js");
    const cgu = { id: "cgu_transferencias", nome: "Transferências da União (CGU)", orgao: "CGU", descricao: "x", telas: [],
      periodo: { inicio: "2023", fim: "2025", texto: "2023–2025" }, licenca: "CC-BY-4.0 (CGU)",
      carga: { data: "2026-12-02", anos_arquivos: [2025], anos_sem_arquivo: [2023, 2024],
        arquivos: [{ url: "https://exemplo.test/202501_Transferencias.zip", sha256: "aa11", bytes: 10 }] } };
    server.use(http.get("*/api/fontes", () => HttpResponse.json([...FONTES_FIXTURE.filter((f) => f.id !== cgu.id), cgu])));
    render(FontesPage);
    const card = await screen.findByTestId("fonte-cgu_transferencias");
    expect(card).toHaveTextContent("Arquivos baixados de 2025 (1), com SHA-256");
    expect(screen.getByTestId("anos-sem-arquivo")).toHaveTextContent("Os anos 2023 e 2024 estão na base, mas a carga foi antes do registro dos arquivos");
    // as outras bases seguem com "da última carga"
    expect(screen.getByTestId("fonte-siope")).toHaveTextContent("Arquivos da última carga");
  });

  it("#1166: dois arquivos com o mesmo conteúdo (o mesmo SHA) não derrubam a página", async () => {
    const { server } = await import("../../../mocks/server.js");
    const { http, HttpResponse } = await import("msw");
    const { FONTES_FIXTURE } = await import("../mocks/fixtures.js");
    const pdde = { id: "pdde_info", nome: "PDDE Info", orgao: "FNDE", descricao: "x", telas: [],
      periodo: { inicio: "2023", fim: "2025", texto: "2023–2025" }, licenca: "x",
      carga: { data: "2026-12-25", arquivos: [
        { url: "https://exemplo.test/excel?programas=0A", sha256: "9193ab", bytes: 586 },
        { url: "https://exemplo.test/excel?programas=0B", sha256: "9193ab", bytes: 586 },
        { url: "https://exemplo.test/excel?programas=0B", sha256: "9193ab", bytes: 586 }] } };
    server.use(http.get("*/api/fontes", () => HttpResponse.json([...FONTES_FIXTURE.filter((f) => f.id !== pdde.id), pdde])));
    render(FontesPage);
    const card = await screen.findByTestId("fonte-pdde_info");
    expect(card).toHaveTextContent("Arquivos da última carga (3), com SHA-256");
    expect(screen.queryByText(/Carregando as fontes/)).toBeNull();
  });

  it("SIOPE: a lista dos municípios com folha, com os anos (#512)", async () => {
    render(FontesPage);
    const lista = await screen.findByTestId("cobertura-siope");
    expect(lista).toHaveTextContent("Municípios com a folha carregada (2)");
    expect(lista).toHaveTextContent("Cuiabá/MT: 2026 (por escola só em janeiro e fevereiro; de março a agosto, só o total da Secretaria; 168 escolas; carga em 23/11/2026); 2025 (12 meses (setembro e outubro incompletos), 167 escolas; carga não registrada)");
    expect(lista).toHaveTextContent("Taubaté/SP: 2026 (só o total da Secretaria; julho incompleto; carga não registrada)");
    expect(screen.queryByTestId("cobertura-censo")).toBeNull();
  });

  it("índices do EduMaps: versão, histórico e sem licença de órgão (#462)", async () => {
    render(FontesPage);
    const ind = await screen.findByTestId("fonte-indices_edumaps");
    expect(screen.getByTestId("versao-indices_edumaps")).toHaveTextContent("indices-v2");
    expect(ind).toHaveTextContent("Versão da fórmula: indices-v2, de 16/11/2026");
    expect(ind).toHaveTextContent("Último cálculo: 16/11/2026");
    expect(ind).not.toHaveTextContent("Licença");
    const hist = screen.getByTestId("historico-indices_edumaps");
    expect(hist).toHaveTextContent("indices-v1 (04/06/2026): Fórmula original");
    expect(ind).toHaveTextContent("O que cada índice mede");
    expect(screen.getByTestId("fonte-censo")).not.toHaveTextContent("Versão da fórmula");
  });

  it("#771: as fontes e os métodos do dinheiro da educação, com os rótulos dos links", async () => {
    render(FontesPage);
    const cgu = await screen.findByTestId("fonte-cgu_transferencias");
    expect(cgu).toHaveTextContent("Dado de 2023–2025");
    expect(cgu).toHaveTextContent(/Usada em: o dinheiro da educação no município, o dinheiro da rede, comparação de redes/);
    const m = screen.getByTestId("fonte-metodo_minimos");
    expect(m).toHaveTextContent("minimos-v2");
    expect(screen.getByTestId("historico-metodo_minimos")).toHaveTextContent("minimos-v1 (02/12/2026)");
    expect(m.querySelector('a[href$="dinheiro-da-educacao.md"]')).toHaveTextContent("Como ler");
    expect(m.querySelector('a[href$="minimos-fontes.md"]')).toHaveTextContent("As fontes dos mínimos");
  });

  it("IVET do EduMaps: versão citável e histórico (#489)", async () => {
    render(FontesPage);
    const ivet = await screen.findByTestId("fonte-ivet_edumaps");
    expect(ivet).toHaveTextContent("Versão da fórmula: ivet-v1.8, de 17/11/2026");
    expect(ivet).toHaveTextContent("Usada em: painel da escola");
    expect(screen.getByTestId("historico-ivet_edumaps")).toHaveTextContent("ivet-v1.3 (10/11/2026): Bloco C");
  });

  it("#1013: a busca filtra as fontes e a lista dos municípios tem a sua", async () => {
    render(FontesPage);
    await screen.findByTestId("fonte-censo");
    // métodos e bases em grupos, cada fonte fechada numa linha
    expect(screen.getByTestId("secao-metodos")).toContainElement(screen.getByTestId("fonte-indices_edumaps"));
    expect(screen.getByTestId("secao-bases")).toContainElement(screen.getByTestId("fonte-censo"));
    expect(screen.getByTestId("fonte-censo").querySelector("details").open).toBe(false);
    await fireEvent.input(screen.getByTestId("busca-fontes"), { target: { value: "siope" } });
    expect(screen.queryByTestId("fonte-censo")).toBeNull();
    const siope = screen.getByTestId("fonte-siope");
    expect(siope.querySelector("details").open).toBe(true);
    expect(screen.getByTestId("busca-vazia-metodos")).toHaveTextContent("Nenhuma fórmula com “siope”.");
    await fireEvent.input(screen.getByTestId("busca-municipio-siope"), { target: { value: "taubate" } });
    const lista = screen.getByTestId("cobertura-siope");
    expect(lista).toHaveTextContent("Taubaté/SP");
    expect(lista).not.toHaveTextContent("Cuiabá/MT");
  });
});
