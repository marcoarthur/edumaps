// #1117 (BP-02): o indício de acúmulo na conta da rede (os nomes, sem CPF).
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedeAcumulo from "./RedeAcumulo.svelte";

const BASE = { ano: 2025, anos: [2025], limite_horas: 60, metodo: "acumulo-v1", estadual_sem_folha: false,
  aviso: "É indício, não irregularidade.", como: "A pessoa conta uma vez por município, escola, função e carga." };

describe("RedeAcumulo (#1117)", () => {
  it("a frase, as pessoas com o porquê e o onde, e o aviso", async () => {
    server.use(http.get("/api/rede/acumulo", () => HttpResponse.json({ ...BASE, redes: [{
      co_municipio: 6011701, municipio: "Vila Demo (ZZ)", mes: 12, pessoas_folha: 120, acima_60: 1, acima_80: 1, outro_municipio: 1, algum: 2,
      pessoas: [
        { nome: "PESSOA UM", carga_rede: 50, carga_total: 90, escolas_rede: 0, municipios: 2, outros: ["Outra Vila (ZZ)"], acima_60: true, outro_municipio: true },
        { nome: "PESSOA DOIS", carga_rede: 20, carga_total: 40, escolas_rede: 1, municipios: 2, outros: ["Outra Vila (ZZ)"], acima_60: false, outro_municipio: true },
      ] }] })));
    render(RedeAcumulo);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Em dezembro de 2025, 2 dos 120 profissionais da folha de Vila Demo (ZZ) têm indício de acúmulo, para conferir:");
    const p = screen.getAllByTestId("rede-acumulo-pessoa");
    expect(p).toHaveLength(2);
    expect(p[0]).toHaveTextContent("PESSOA UM");
    expect(p[0]).toHaveTextContent("90 h");
    expect(p[0]).toHaveTextContent("no total da Secretaria, sem escola; também em Outra Vila (ZZ)");
    expect(p[0]).toHaveTextContent("acima de 60 h e em outro município");
    expect(screen.getByTestId("rede-acumulo-aviso")).toHaveTextContent("indício, não irregularidade");
    expect(screen.getByTestId("rede-acumulo-como")).toHaveTextContent("O CPF não é mostrado");
  });

  it("sem indício e sem rede municipal", async () => {
    server.use(http.get("/api/rede/acumulo", () => HttpResponse.json({ ...BASE, redes: [{ co_municipio: 1, municipio: "X", mes: 12, pessoas_folha: 10, acima_60: 0, acima_80: 0, outro_municipio: 0, algum: 0, pessoas: [] }] })));
    const { unmount } = render(RedeAcumulo);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("nenhum dos 10 profissionais");
    unmount();
    server.use(http.get("/api/rede/acumulo", () => HttpResponse.json({ ...BASE, redes: [], estadual_sem_folha: true })));
    render(RedeAcumulo);
    expect(await screen.findByTestId("rede-acumulo-sem-municipal")).toBeInTheDocument();
    expect(screen.getByTestId("rede-acumulo-estadual")).toBeInTheDocument();
  });
});

// #1151 (RB-01): o botão do CSV da lista, para o RH
describe("RedeAcumulo — a lista em CSV (#1151)", () => {
  it("há o botão quando há pessoas para conferir", async () => {
    const { http, HttpResponse } = await import("msw");
    const { server } = await import("../../../mocks/server.js");
    server.use(http.get("/api/rede/acumulo", () => HttpResponse.json({ ...BASE, redes: [{
      co_municipio: 6011701, municipio: "Vila Demo (ZZ)", mes: 12, pessoas_folha: 120, acima_60: 1, acima_80: 0, outro_municipio: 0, algum: 1,
      pessoas: [{ nome: "PESSOA UM", carga_rede: 70, carga_total: 70, escolas_rede: 2, municipios: 1, outros: [], acima_60: true, outro_municipio: false }],
    }] })));
    const { render, screen } = await import("@testing-library/svelte");
    const { default: RedeAcumulo } = await import("./RedeAcumulo.svelte");
    render(RedeAcumulo);
    expect(await screen.findByTestId("rede-acumulo-csv")).toHaveTextContent("Baixar a lista (CSV)");
  });
});
