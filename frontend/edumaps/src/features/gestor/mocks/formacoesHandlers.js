// src/features/gestor/mocks/formacoesHandlers.js — #993: a trilha de formação em gestão (dados fictícios).
import { http, HttpResponse } from "msw";

export const FORMACOES = {
  aviso: "As ofertas apontam o site oficial: a inscrição e o curso são lá. A carga horária é a declarada pela oferta; o Censo Escolar pergunta à escola pela formação continuada de 80 horas ou mais, e a escola é quem declara. A ordem é a rede, a UF e o nacional, e depois o nome: não é ranking nem recomendação.",
  formacoes: [
    { id: 3, nome: "Formação de diretoras da rede", ofertante: "Secretaria Municipal de Vila Esperança", url: "https://exemplo.test/rede",
      carga_horaria: 120, modalidade: "hibrida", modalidade_rotulo: "híbrida", gratuito: true, escopo: "rede", tp_dependencia: 3,
      co_municipio: 9999999, fonte: "Edital da secretaria", conferido_em: "2026-11-02", antiga: false, oitenta_ou_mais: true, observacao: "Turma em março" },
    { id: 2, nome: "Gestão democrática na UF", ofertante: "Escola de governo fictícia", url: "https://exemplo.test/uf",
      carga_horaria: 40, modalidade: "presencial", modalidade_rotulo: "presencial", gratuito: false, escopo: "uf", sg_uf: "ZZ",
      fonte: "Página do curso", conferido_em: "2025-01-10", antiga: true, oitenta_ou_mais: false },
    { id: 1, nome: "Curso nacional de gestão escolar", ofertante: "Ofertante nacional fictício", url: "https://exemplo.test/nacional",
      carga_horaria: 80, modalidade: "online", modalidade_rotulo: "a distância (on-line)", gratuito: true, escopo: "nacional",
      fonte: "Página do curso", conferido_em: "2026-12-01", antiga: false, oitenta_ou_mais: true, indicada_pela_rede: "2026-12-10" },
  ],
};

export const gestorFormacoesHandlers = [
  http.get("/api/gestor/:inep/formacoes", () => HttpResponse.json(FORMACOES)),
];
