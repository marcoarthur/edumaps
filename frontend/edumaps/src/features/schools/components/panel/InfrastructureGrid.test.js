import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import InfrastructureGrid from "./InfrastructureGrid.svelte";

// #865: "Biblioteca / sala de leitura" tem quando a escola declara uma das duas,
// e o detalhe diz qual.
describe("InfrastructureGrid", () => {
  it("só a sala de leitura: tem, com o detalhe", () => {
    render(InfrastructureGrid, { infrastructure: { biblioteca: 1 }, detail: { biblioteca: "sala_leitura" } });
    const grid = screen.getByLabelText("Infraestrutura da escola");
    expect(grid.innerHTML).toMatch(/title="Biblioteca \/ sala de leitura · sala de leitura"/);
    expect(grid.innerHTML).not.toMatch(/Biblioteca \/ sala de leitura[^<]*não tem/);
  });

  it("sem nenhuma das duas: não tem", () => {
    render(InfrastructureGrid, { infrastructure: { biblioteca: 0 }, detail: {} });
    const html = screen.getByLabelText("Infraestrutura da escola").innerHTML;
    expect(html).toMatch(/title="Biblioteca \/ sala de leitura · não tem"/);
    expect(html).toMatch(/opacity-50" style="[^"]*" title="Biblioteca/);
  });
});
