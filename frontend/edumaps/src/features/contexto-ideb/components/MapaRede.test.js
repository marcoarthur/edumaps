// src/features/contexto-ideb/components/MapaRede.test.js
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import MapaRede from "./MapaRede.svelte";
import { TERRITORIO_SJC } from "../mocks/fixtures.js";

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("./__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

describe("MapaRede (#693)", () => {
  it("as legendas dos setores (quintis e sem dado) e das escolas (com as contagens)", () => {
    render(MapaRede, { mapa: { ...TERRITORIO_SJC, resumo: { ...TERRITORIO_SJC.resumo, sem_setor: 3 } } });
    const s = screen.getByTestId("legenda-setores");
    expect(s).toHaveTextContent("Renda média do responsável no setor");
    expect(s).toHaveTextContent("até R$ 2.134");
    expect(s).toHaveTextContent("acima de R$ 5.910");
    expect(s).toHaveTextContent("sem dado");
    const e = screen.getByTestId("legenda-escolas");
    expect(e).toHaveTextContent("IDEB na média da rede ou acima (1)");
    expect(e).toHaveTextContent("IDEB abaixo da média da rede (1)");
    expect(e).toHaveTextContent("Média do IDEB das escolas da rede: 6,86 (2023)");
    expect(screen.getByTestId("sem-setor")).toHaveTextContent("3 escolas ficam fora do mapa");
  });
});
