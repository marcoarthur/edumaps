// #992 (rodada PD): a gestão no Censo na visão da rede, só o agregado.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeGestaoCenso from "./RedeGestaoCenso.svelte";

describe("RedeGestaoCenso (#992)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("o agregado de cada rede, com a UF ao lado; a rede pequena sem o número", async () => {
    render(RedeGestaoCenso);
    const s = await screen.findByTestId("rede-gestao-censo");
    expect(s).toHaveTextContent("nunca de uma escola");
    const [mun, est] = within(s).getAllByTestId("rede-gestao-censo-rede");
    expect(mun).toHaveTextContent("48 gestores em 46 escolas");
    expect(mun).toHaveTextContent(/gestão escolar \(80 h ou mais\)\s*31,3%\s*27%/);
    expect(mun).toHaveTextContent("Indicação ou escolha da gestão");
    expect(mun).not.toHaveTextContent("Outro critério");
    expect(est).toHaveTextContent("2 escolas da rede com gestor no Censo");
    expect(est).toHaveTextContent("a proporção da rede não aparece");
    // #999 (GM-07): a rede pequena fica com a UF como referência, sem a coluna da rede.
    expect(est).toHaveTextContent(/gestão escolar \(80 h ou mais\)\s*22,4%/);
    expect(within(est).queryByText("A rede")).toBeNull();
    expect(est).not.toHaveTextContent("gestores em");
    expect(s).not.toHaveTextContent(/EMEF|INEP/);
  });
});
