// #1033: as funções puras da autoavaliação (Indique).
import { describe, it, expect } from "vitest";
import {
  respostaEscola, respostaRede, contarCores, textoContagem, dimensaoMaisVermelha, linhasDoRegistro, coloridosNaDimensao, chave,
} from "./autoavaliacao.js";
import { CATALOGO } from "../mocks/handlers.js";

describe("autoavaliacao utils (#1033)", () => {
  it("a frase da escola sem o ano atual aponta o último", () => {
    const r = respostaEscola({ ano_atual: 2026, catalogo: CATALOGO, anos: [{ ano: 2025, situacao: "concluida", cores: {} }] });
    expect(r.frase).toBe("Ainda não há autoavaliação de 2026.");
    expect(r.itens[0].texto).toBe("A última é de 2025 (concluída).");
  });

  it("a frase da escola conta dimensões, prioridades e vermelhos (sem nota)", () => {
    const r = respostaEscola({ ano_atual: 2026, catalogo: CATALOGO, anos: [{
      ano: 2026, situacao: "rascunho", dimensoes_registradas: 1, prioridades: 2, no_plano: 1,
      cores: { "1.0": "vermelho", "1.1": "vermelho", "1.2": "verde" } }] });
    expect(r.frase).toBe("Autoavaliação de 2026 em registro: 1 de 2 dimensões registradas.");
    expect(r.itens.map((i) => i.texto)).toEqual(["2 prioridades; 1 no plano de gestão.", "1 indicador ficou em vermelho."]);
    expect(r.itens[0].tipo).toBe("acao");
  });

  it("conta as cores dos indicadores ou das dimensões", () => {
    const cores = { "1.0": "amarelo", "1.1": "vermelho", "1.2": "vermelho", "7.1": "verde" };
    expect(contarCores(cores)).toEqual({ verde: 1, amarelo: 0, vermelho: 2 });
    expect(contarCores(cores, { dimensoes: true })).toEqual({ verde: 0, amarelo: 1, vermelho: 0 });
    expect(textoContagem({ verde: 1, amarelo: 0, vermelho: 2 })).toBe("1 verde, 2 vermelho");
    expect(textoContagem({ verde: 0, amarelo: 0, vermelho: 0 })).toBe("sem cor");
  });

  it("a frase da rede: a concordância com 0 e 1 concluída (#1044)", () => {
    const base = { ano: 2026, em_registro: 0, piso: 5, agregado: null, encaminhados: [], catalogo: CATALOGO };
    expect(respostaRede({ ...base, concluidas: 0, escolas_confirmadas: 1 }).frase).toBe("0 de 1 escola com a conta confirmada concluiu a autoavaliação de 2026.");
    expect(respostaRede({ ...base, concluidas: 0, escolas_confirmadas: 4 }).frase).toBe("0 de 4 escolas com a conta confirmada concluíram a autoavaliação de 2026.");
    expect(respostaRede({ ...base, concluidas: 2, escolas_confirmadas: 4 }).frase).toBe("2 de 4 escolas com a conta confirmada concluíram a autoavaliação de 2026.");
  });

  it("a frase da rede: abaixo do piso, sem retrato", () => {
    const r = respostaRede({ ano: 2026, concluidas: 1, escolas_confirmadas: 5, em_registro: 1, piso: 5, agregado: null,
      encaminhados: [{}, {}], catalogo: CATALOGO });
    expect(r.frase).toBe("1 de 5 escolas com a conta confirmada concluiu a autoavaliação de 2026.");
    expect(r.itens.map((i) => i.texto)).toEqual([
      "1 escola está registrando.",
      "O retrato da rede aparece com 5 escolas concluídas, para a cor não apontar uma escola.",
      "2 problemas encaminhados à secretaria.",
    ]);
  });

  it("a frase da rede aponta a dimensão com mais vermelho", () => {
    const agregado = [
      { dimensao: 1, cores: { verde: 0, amarelo: 1, vermelho: 4 }, indicadores: [] },
      { dimensao: 7, cores: { verde: 2, amarelo: 0, vermelho: 3 }, indicadores: [] },
    ];
    expect(dimensaoMaisVermelha(agregado)).toEqual({ dimensao: 1, vermelho: 4 });
    const r = respostaRede({ ano: 2026, concluidas: 5, escolas_confirmadas: 5, em_registro: 0, piso: 5, agregado, encaminhados: [], catalogo: CATALOGO });
    expect(r.itens[0].texto).toBe("Ambiente educativo tem mais vermelho (4 escolas).");
  });

  it("monta as linhas do formulário com o que já foi gravado", () => {
    const linhas = linhasDoRegistro(CATALOGO, [{ dimensao: 1, indicador: 2, cor: "verde", divergencia: 1, justificativa: null, encaminhar: 0, problema: null }]);
    expect(Object.keys(linhas)).toEqual(["1.0", "1.1", "1.2", "7.0", "7.1"]);
    expect(linhas[chave(1, 2)]).toMatchObject({ cor: "verde", divergencia: 1, justificativa: "" });
    expect(linhas["1.1"].cor).toBeNull();
    expect(coloridosNaDimensao(linhas, CATALOGO.dimensoes[0])).toBe(1);
  });
});
