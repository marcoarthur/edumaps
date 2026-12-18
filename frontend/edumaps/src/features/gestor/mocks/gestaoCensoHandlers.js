// src/features/gestor/mocks/gestaoCensoHandlers.js — #992: a gestão da escola no Censo (dados fictícios).
import { http, HttpResponse } from "msw";

export const GESTAO_CENSO = {
  ano: 2025,
  aviso: "O Censo Escolar 2025 registrou estes dados para a escola, na data de referência (a última quarta-feira de maio). Podem ser de quem dirigia a escola antes e, com mais de um gestor, são da equipe gestora. A rede é a mesma rede (municipal, estadual…) no município; a UF, a mesma rede em toda a UF. Não é nota nem avaliação.",
  escola: { gestores: 1, diretores: 1 },
  rede: { gestores: 48, escolas: 46, nome: "rede municipal de Vila Esperança" },
  uf: { gestores: 5200, escolas: 5100, nome: "rede municipal de ZZ" },
  itens: [
    { chave: "formacao_gestao", rotulo: "Com formação continuada em gestão escolar (80 h ou mais)", escola: 0, rede: 31.3, uf: 27.0 },
    { chave: "nenhum_curso", rotulo: "Sem nenhum curso de formação continuada de 80 h ou mais", escola: 1, rede: 29.2, uf: 34.1 },
    { chave: "pos_graduacao", rotulo: "Com pós-graduação (especialização, mestrado ou doutorado)", escola: 1, rede: 70.8, uf: 68.0 },
  ],
  acesso: [
    { chave: "indicacao", rotulo: "Indicação ou escolha da gestão", escola: 1, rede: 41.7, uf: 28.3 },
    { chave: "selecao", rotulo: "Processo seletivo e nomeação", escola: 0, rede: 33.3, uf: 29.1 },
    { chave: "eleicao", rotulo: "Eleição com a comunidade", escola: 0, rede: 25.0, uf: 13.1 },
  ],
  formacoes: 3,
};

export const gestorGestaoCensoHandlers = [
  http.get("/api/gestor/:inep/gestao-censo", () => HttpResponse.json(GESTAO_CENSO)),
];
