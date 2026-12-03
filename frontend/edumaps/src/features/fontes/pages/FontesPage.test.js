import { render, screen } from "@testing-library/svelte";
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
});
