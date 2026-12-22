import { describe, it, expect } from "vitest";
import {
  periodoMeses, rotuloPeriodo, dataCurta, dataLonga, segundaDaSemana, rotuloSemana,
  agruparPorSemana, quando, respostaEscola, respostaRede, grupoDoTipo, hojeLocal,
} from "./calendario.js";

describe("datas", () => {
  it("o período de dois meses, com deslocamento e virada de ano", () => {
    expect(periodoMeses(0, "2094-03-10")).toEqual({ de: "2094-03-01", ate: "2094-04-30" });
    expect(periodoMeses(1, "2094-03-10")).toEqual({ de: "2094-04-01", ate: "2094-05-31" });
    expect(periodoMeses(0, "2094-12-31")).toEqual({ de: "2094-12-01", ate: "2095-01-31" });
    expect(periodoMeses(-3, "2094-02-15")).toEqual({ de: "2093-11-01", ate: "2093-12-31" });
  });

  it("o rótulo do período", () => {
    expect(rotuloPeriodo("2094-03-01", "2094-04-30")).toBe("março e abril de 2094");
    expect(rotuloPeriodo("2094-03-01", "2094-03-31")).toBe("março de 2094");
    expect(rotuloPeriodo("2094-12-01", "2095-01-31")).toBe("dezembro de 2094 a janeiro de 2095");
  });

  it("as datas por extenso", () => {
    expect(dataCurta("2094-03-05")).toBe("05/03");
    expect(dataLonga("2094-03-12")).toBe("sexta, 12 de março");
    expect(hojeLocal(new Date(2094, 2, 5, 23, 30))).toBe("2094-03-05");
  });

  it("a semana começa na segunda", () => {
    expect(segundaDaSemana("2094-03-12")).toBe("2094-03-08");
    expect(segundaDaSemana("2094-03-08")).toBe("2094-03-08");
    expect(segundaDaSemana("2094-03-14")).toBe("2094-03-08");
    expect(rotuloSemana("2094-03-08")).toBe("Semana de 8 a 14 de março");
    expect(rotuloSemana("2094-03-29")).toBe("Semana de 29 de março a 4 de abril");
  });

  it("agrupa por semana, na ordem", () => {
    const g = agruparPorSemana([{ data: "2094-03-18" }, { data: "2094-03-09" }, { data: "2094-03-12" }]);
    expect(g.map((s) => s.segunda)).toEqual(["2094-03-08", "2094-03-15"]);
    expect(g[0].itens).toHaveLength(2);
  });

  it("o texto da data de cada item", () => {
    expect(quando({ data: "2094-03-18", hora: "19:00" })).toBe("18/03, 19:00");
    expect(quando({ data: "2094-03-15", fim: "2094-03-25" })).toBe("15/03 a 25/03");
    expect(quando({ data: "2094-03-15" })).toBe("15/03");
  });

  it("o grupo do filtro", () => {
    expect(grupoDoTipo("acao")).toBe("planos");
    expect(grupoDoTipo("pdde_prestacao")).toBe("dinheiro");
    expect(grupoDoTipo("relacao_tarefa")).toBe("relacoes");
    expect(grupoDoTipo("autoavaliacao")).toBe("autoavaliacao");   // #1044
    expect(grupoDoTipo("novo")).toBe("outros");
  });
});

describe("a frase-resposta", () => {
  const acao = (id, data, titulo = `Ação ${id}`) => ({ id, data, titulo, link: "/gestor/planos/1", situacao: "atrasado" });

  it("a escola com atrasados: cada um com o link, até 3", () => {
    const r = respostaEscola({
      atrasados: [acao("a", "2094-03-05", "Consertar o portão"), acao("b", "2094-03-06"), acao("c", "2094-03-07"), acao("d", "2094-03-08")],
      resumo: { prazos_no_mes: 4, proximo: { titulo: "Comprar material", data: "2094-03-12", link: "/gestor/planos/1" } },
    });
    expect(r.frase).toBe("4 prazos estão atrasados. Este mês vencem 4 prazos.");
    expect(r.itens[0]).toMatchObject({ texto: "Consertar o portão (venceu em 05/03)", nivel: "acao", acao: { href: "/gestor/planos/1" } });
    expect(r.itens[3].texto).toBe("e mais 1 atrasado, na lista abaixo");
    expect(r.itens[4]).toMatchObject({ texto: "Próximo prazo: Comprar material, sexta, 12 de março", nivel: "info" });
  });

  it("a escola em dia", () => {
    expect(respostaEscola({ atrasados: [], resumo: { prazos_no_mes: 1 } }).frase).toBe("Este mês vence 1 prazo; nada está atrasado.");
    expect(respostaEscola({ atrasados: [], resumo: {} })).toEqual({ frase: "Nada vence este mês e nada está atrasado.", itens: [] });
  });

  it("a rede: as ações das escolas e as escolas com atraso", () => {
    const r = respostaRede({
      atrasados: [],
      itens: [{ titulo: "Prazo de execução do PDDE (2093)", data: "2094-03-31", situacao: "vence_em_breve", link: "/rede/dinheiro" }],
      escolas_com_atrasos: [{ nome: "Escola A", acoes: 2, desde: "2094-03-05" }],
      resumo: { acoes_no_periodo: 3 },
    });
    expect(r.frase).toBe("3 ações das escolas vencem no período; 1 escola tem ações atrasadas.");
    expect(r.itens.map((i) => i.texto)).toEqual(["Prazo de execução do PDDE (2093): vence em 31/03", "Escola A: 2 ações atrasadas desde 05/03"]);
  });

  it("a rede sem nada", () => {
    expect(respostaRede({ resumo: {} }).frase).toBe("Nenhuma ação das escolas vence no período; nenhuma escola tem ação atrasada.");
  });
});
