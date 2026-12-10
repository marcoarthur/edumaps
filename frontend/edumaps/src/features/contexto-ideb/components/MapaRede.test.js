// src/features/contexto-ideb/components/MapaRede.test.js
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import MapaRede from "./MapaRede.svelte";
import { TERRITORIO_SJC } from "../mocks/fixtures.js";

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("./__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

describe("MapaRede (#693)", () => {
  it("as legendas dos setores (quintis e sem dado) e das escolas (com as contagens)", () => {
    render(MapaRede, { mapa: { ...TERRITORIO_SJC, divisoes: null, resumo: { ...TERRITORIO_SJC.resumo, sem_setor: 3 } } });
    const s = screen.getByTestId("legenda-setores");
    expect(s).toHaveTextContent("Renda média do responsável no setor");
    expect(s).toHaveTextContent("até R$ 2.134");
    expect(s).toHaveTextContent("acima de R$ 5.910");
    expect(s).toHaveTextContent("sem dado");
    const e = screen.getByTestId("legenda-escolas");
    expect(e).toHaveTextContent("o IDEB em quintis da rede");
    expect(e).toHaveTextContent("até 6,3 (o quinto mais baixo) (1)");
    expect(e).toHaveTextContent("acima de 7,4 (o quinto mais alto) (1)");
    expect(e).toHaveTextContent("Média do IDEB das escolas da rede: 6,86 (2023); 1 escolas na média ou acima, 1 abaixo.");
    expect(screen.queryByTestId("camada")).toBeNull();
    expect(screen.queryByTestId("areas")).toBeNull();
    expect(screen.getByTestId("sem-setor")).toHaveTextContent("3 escolas ficam fora do mapa");
  });

  it("#827: as áreas do IBGE, o nível, a tabela das concentrações e o filtro das escolas sem IDEB", async () => {
    const onNivel = vi.fn();
    render(MapaRede, { mapa: TERRITORIO_SJC, onNivel });
    expect(screen.getByTestId("camada-areas")).toBeChecked();
    const a = screen.getByTestId("legenda-areas");
    expect(a).toHaveTextContent("Distritos: a parte das escolas com IDEB abaixo da média da rede");
    expect(a).toHaveTextContent("menos de 8 escolas com IDEB (sem cor)");
    expect(screen.queryByTestId("legenda-setores")).toBeNull();
    const linhas = [...screen.getByTestId("tabela-areas").querySelectorAll("tbody tr")].map((tr) => tr.textContent);
    expect(linhas).toEqual(["Distrito Norte51050%", "Distrito Sul255446%"]);
    expect(screen.getByTestId("areas")).toHaveTextContent("2 de 3 áreas têm 8 escolas com IDEB ou mais");
    const opcoes = [...screen.getByTestId("filtro-nivel").querySelectorAll("option")].map((o) => o.textContent);
    expect(opcoes).toEqual(["Distritos (3; 2 com cor) · padrão", "Bairros (35; 1 com cor)"]);
    await fireEvent.change(screen.getByTestId("filtro-nivel"), { target: { value: "bairro" } });
    expect(onNivel).toHaveBeenCalledWith("bairro");
    expect(screen.getByTestId("legenda-escolas")).not.toHaveTextContent("Sem IDEB nesta etapa");
    await fireEvent.click(screen.getByTestId("filtro-sem-ideb"));
    expect(screen.getByTestId("legenda-escolas")).toHaveTextContent("Sem IDEB nesta etapa (4)");
    await fireEvent.click(screen.getByTestId("camada-setores"));
    expect(screen.getByTestId("legenda-setores")).toBeInTheDocument();
    expect(screen.queryByTestId("legenda-areas")).toBeNull();
  });

  it("#827: a cobertura parcial do bairro e o nível sem área colorida", () => {
    const d = TERRITORIO_SJC.divisoes;
    render(MapaRede, { mapa: { ...TERRITORIO_SJC, divisoes: { ...d, nivel: "bairro", areas: { type: "FeatureCollection", features: [] } } } });
    expect(screen.getByTestId("cobertura")).toHaveTextContent("O IBGE não dá o bairro de 4% dos setores do município");
    expect(screen.getByTestId("sem-areas-coloridas")).toHaveTextContent("Nenhuma área deste nível tem 8 escolas com IDEB");
  });
});
