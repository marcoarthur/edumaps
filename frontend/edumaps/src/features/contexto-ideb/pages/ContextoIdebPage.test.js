// src/features/contexto-ideb/pages/ContextoIdebPage.test.js
import { describe, it, expect, afterEach, vi } from "vitest";
import { fireEvent, waitFor } from "@testing-library/svelte";
import { render, screen, within } from "@testing-library/svelte";
import ContextoIdebPage from "./ContextoIdebPage.svelte";
import CartaoContextoIdeb from "../components/CartaoContextoIdeb.svelte";

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("../components/__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

const abrir = (q) => { window.history.replaceState({}, "", `/municipio/contexto-ideb${q}`); return render(ContextoIdebPage); };

describe("ContextoIdebPage (#692)", () => {
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem rede no endereço, pede a UF e o município", () => {
    abrir("");
    expect(screen.getByTestId("sem-rede")).toHaveTextContent("Escolha a UF e o município");
  });

  it("a síntese: leitura, avisos, grupos, gráfico e tabela", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    expect(await screen.findByTestId("leitura")).toHaveTextContent("acompanha o território e o perfil dos alunos");
    expect(screen.getByTestId("contagem")).toHaveTextContent("45 escolas municipais com IDEB nesta etapa");
    expect(screen.getByTestId("avisos")).toHaveTextContent("falácia ecológica");
    expect(screen.getByTestId("grupo-territorio")).toBeInTheDocument();
    // a nula tem o ponto vazado; a positiva, cheio
    expect(screen.getByTestId("ponto-pct_doc_licenciatura").getAttribute("fill")).toBe("#ffffff");
    expect(screen.getByTestId("ponto-renda_media").getAttribute("fill")).not.toBe("#ffffff");
    expect(screen.getByTestId("tipo-renda_media")).toHaveTextContent("Positiva, forte · ρ +0,63");
    // #707: além do INSE, a linha fina vazada quando some com o INSE, e a coluna da tabela
    expect(screen.getByTestId("parcial-renda_media")).toHaveTextContent("além do INSE: ρ +0,19 (−0,12 a +0,49), some com o INSE");
    expect(screen.getByTestId("ponto-parcial-renda_media").getAttribute("fill")).toBe("#ffffff");
    expect(screen.getByTestId("tabela-parcial-renda_media")).toHaveTextContent("some com o INSE");
    // o indicador a carregar: sem gráfico, em cinza, na tabela
    expect(screen.queryByTestId("ponto-ird")).toBeNull();
    expect(within(screen.getByTestId("tabela-gestao")).getByText(/dado a carregar/)).toBeInTheDocument();
    expect(window.location.search).toBe("?codigo_ibge=3549904&etapa=anos_finais");
    expect(screen.getByTestId("metodo")).toHaveTextContent("Epifânio");
    expect(screen.getByTestId("baixar-sintese")).toHaveTextContent("Baixar CSV da síntese");   // #696
  });

  it("#880: onde o IDEB perde, escola a escola, com o link para as redes", async () => {
    abrir("?codigo_ibge=3549904");
    const sec = await screen.findByTestId("secao-ideb-decomposto");
    expect(await within(sec).findByTestId("frase-rede-caso")).toHaveTextContent("em 2");
    expect(within(sec).getByRole("link", { name: /As redes em que o fluxo mais tira/ })).toHaveAttribute("href", "/ideb/fluxo-redes");
  });

  it("rede pequena: a frase, sem gráfico", async () => {
    abrir("?codigo_ibge=1100015");
    expect(await screen.findByTestId("leitura")).toHaveTextContent("Rede pequena demais para esta leitura");
    expect(screen.queryByTestId("grupo-territorio")).toBeNull();
  });

  it("rede sem IDEB: a mensagem do 404", async () => {
    abrir("?codigo_ibge=9999999");
    expect(await screen.findByTestId("erro")).toHaveTextContent("não tem escolas municipais com IDEB");
  });

  it("o cartão do perfil da rede: a frase e o link", async () => {
    render(CartaoContextoIdeb, { codigoIbge: "3549904" });
    const c = await screen.findByTestId("cartao-contexto-ideb");
    expect(c.getAttribute("href")).toBe("/municipio/contexto-ideb?codigo_ibge=3549904");
    expect(c).toHaveTextContent("O que pesa no IDEB desta rede");
  });

  it("o cartão some quando a rede não tem IDEB", async () => {
    render(CartaoContextoIdeb, { codigoIbge: "9999999" });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("cartao-contexto-ideb")).toBeNull();
  });

  it("#693: a seção do mapa, o seletor do indicador e o aviso do recorte", async () => {
    abrir("?codigo_ibge=3549904");
    expect(await screen.findByTestId("mapa-rede")).toBeInTheDocument();
    expect(screen.queryByTestId("aviso-recorte")).toBeNull();
    await fireEvent.change(screen.getByTestId("filtro-indicador"), { target: { value: "pct_preta" } });
    await waitFor(() => expect(screen.getByTestId("legenda-setores")).toHaveTextContent("% de pessoas pretas no setor"));
  });

  it("#827: as áreas por padrão; a troca do nível pede o mapa de novo", async () => {
    abrir("?codigo_ibge=3549904");
    expect(await screen.findByTestId("legenda-areas")).toHaveTextContent("Distritos");
    await fireEvent.change(screen.getByTestId("filtro-nivel"), { target: { value: "bairro" } });
    expect(await screen.findByTestId("sem-areas-coloridas")).toBeInTheDocument();
    expect(screen.getByTestId("camada-areas")).toBeChecked();
  });

  it("#693: a capital grande, com o recorte dos setores das escolas", async () => {
    abrir("?codigo_ibge=3550308");
    // #827: com as áreas na tela, o aviso dos setores some; volta na camada dos setores
    expect(await screen.findByTestId("legenda-areas")).toBeInTheDocument();
    expect(screen.queryByTestId("aviso-recorte")).toBeNull();
    await fireEvent.click(screen.getByTestId("camada-setores"));
    expect(await screen.findByTestId("aviso-recorte")).toHaveTextContent("27.301 setores censitários");
  });

  it("#694: o quadro dos extremos, a frase, o CSV e o imprimir", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    expect(await screen.findByTestId("frase-extremos")).toHaveTextContent("2,5 vezes");
    const q = screen.getByTestId("quadro-extremos");
    expect(q).toHaveTextContent("As 2 de maior IDEB");
    expect(q).toHaveTextContent("EMEF Sebastiana");
    expect(screen.getByTestId("extremo-pct_preta")).toHaveTextContent("−11,0 p.p.");
    const print = vi.spyOn(window, "print").mockImplementation(() => {});
    await fireEvent.click(screen.getByTestId("imprimir-extremos"));
    expect(print).toHaveBeenCalled();
    expect(document.body.classList.contains("imprimindo-extremos")).toBe(true);
    window.dispatchEvent(new Event("afterprint"));
    expect(document.body.classList.contains("imprimindo-extremos")).toBe(false);
    print.mockRestore();
  });

  it("#694: rede com poucas escolas, sem quadro", async () => {
    abrir("?codigo_ibge=1100015");
    expect(await screen.findByTestId("sem-extremos")).toHaveTextContent("São 3 escolas com IDEB");
  });

  it("#695: a rede entre as redes da UF, as que fogem do padrão e o filtro de porte", async () => {
    abrir("?codigo_ibge=3549904");
    expect(await screen.findByTestId("entre-contagem")).toHaveTextContent("3 redes no grupo · calculado em 2026-12-01");
    expect(screen.getByTestId("entre-renda_media")).toHaveTextContent("Esta rede: ρ +0,49: maior que o de 67% das redes");
    expect(screen.getByTestId("fogem-renda_media")).toHaveTextContent("Rede A");
    expect(screen.queryByTestId("entre-inse")).toBeNull();
    // a rede escolhida em destaque; a outra rede nula, vazada
    expect(screen.getByTestId("rede-renda_media").getAttribute("r")).toBe("6");
    expect(screen.getByTestId("mediana-renda_media")).toBeInTheDocument();
    await fireEvent.change(screen.getByTestId("filtro-porte"), { target: { value: "mesmo" } });
    await waitFor(() => expect(screen.getByTestId("entre-contagem")).toHaveTextContent("2 redes no grupo"));
  });

  it("#826: a rede estadual no endereço: o médio, as escolas estaduais, o mapa e a comparação só municipal", async () => {
    abrir("?codigo_ibge=3549904&rede=estadual&etapa=medio");
    expect(await screen.findByTestId("contagem")).toHaveTextContent("16 escolas estaduais com IDEB nesta etapa");
    expect(screen.getByTestId("filtro-rede").value).toBe("estadual");
    expect(screen.getByTestId("filtro-etapa").value).toBe("medio");
    expect([...screen.getByTestId("filtro-etapa").querySelectorAll("option")].map((o) => o.value)).toEqual(["anos_iniciais", "anos_finais", "medio"]);
    expect(window.location.search).toBe("?codigo_ibge=3549904&rede=estadual&etapa=medio");
    expect(screen.getByTestId("entre-so-municipal")).toHaveTextContent("é a das redes municipais");
    expect(screen.getByTestId("entre-so-municipal").querySelector("a").getAttribute("href")).toBe("/uf/mapa?uf=SP&rede=estadual&indicador=ideb&etapa=medio");
    expect(screen.queryByTestId("filtro-porte")).toBeNull();
  });

  it("#826: trocar para a rede municipal no médio volta aos anos iniciais", async () => {
    abrir("?codigo_ibge=3549904&rede=estadual&etapa=medio");
    await screen.findByTestId("contagem");
    await fireEvent.change(screen.getByTestId("filtro-rede"), { target: { value: "municipal" } });
    await waitFor(() => expect(window.location.search).toBe("?codigo_ibge=3549904"));
    expect(await screen.findByTestId("entre-contagem")).toBeInTheDocument();
    expect([...screen.getByTestId("filtro-etapa").querySelectorAll("option")].map((o) => o.value)).toEqual(["anos_iniciais", "anos_finais"]);
  });

  it("#695: UF ainda não calculada", async () => {
    abrir("?codigo_ibge=1100015");
    expect(await screen.findByTestId("entre-nao-calculado")).toHaveTextContent("ainda não foi calculada");
  });

  it("#706: o aviso sobre a cor junto da frase e no quadro das pontas; sem aviso, nada", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    expect(await screen.findByTestId("aviso-cor")).toHaveTextContent("Sobre a cor: A cor mede a desigualdade do território e da matrícula");
    expect(screen.getByTestId("aviso-cor").querySelector("a").getAttribute("href")).toMatch(/#como-ler-a-cor$/);
    expect(screen.getByTestId("aviso-cor-extremos")).toBeInTheDocument();
  });

  it("#706: rede sem a cor na frase, sem aviso", async () => {
    abrir("?codigo_ibge=1100015");
    await screen.findByTestId("leitura");
    expect(screen.queryByTestId("aviso-cor")).toBeNull();
  });

  it("#708: a marca no limite no tipo do fator, com a explicação", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    const m = await screen.findByTestId("no-limite-pct_analfabeto_15mais");
    expect(m).toHaveTextContent("no limite");
    expect(m.getAttribute("title")).toMatch(/encosta no zero/);
    expect(screen.queryByTestId("no-limite-renda_media")).toBeNull();
  });
});
