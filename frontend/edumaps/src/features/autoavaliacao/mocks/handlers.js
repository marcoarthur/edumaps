// src/features/autoavaliacao/mocks/handlers.js
// #1033: o MSW padrão da autoavaliação (nenhum ano registrado). Os testes
// trocam pelo que precisam com server.use.
import { http, HttpResponse } from "msw";

export const CATALOGO = {
  versao: "indique-ef-2013",
  fonte: "Indicadores da Qualidade na Educação: Ensino Fundamental. Ação Educativa, Unicef, Pnud, Inep e SEB/MEC (coord.), 2013.",
  link: "https://www.unicef.org/brazil/relatorios/indicadores-da-qualidade-no-ensino-fundamental",
  licenca: "A reprodução do caderno depende da autorização dos organizadores.",
  segmentos: [{ codigo: "professores", rotulo: "Professores" }, { codigo: "familias", rotulo: "Mães, pais e responsáveis" }],
  dimensoes: [
    { numero: 1, nome: "Ambiente educativo", indicadores: [{ numero: 1, nome: "Amizade e solidariedade" }, { numero: 2, nome: "Alegria" }] },
    { numero: 7, nome: "Ambiente físico escolar", indicadores: [{ numero: 1, nome: "Suficiência do ambiente físico escolar" }] },
  ],
};

export const autoavaliacaoHandlers = [
  http.get("/api/gestor/:cod_inep/autoavaliacao", () => HttpResponse.json({ ano_atual: 2026, catalogo: CATALOGO, anos: [] })),
  http.get("/api/rede/autoavaliacao", () => HttpResponse.json({
    ano: 2026, piso: 5, escolas_rede: 0, escolas_confirmadas: 0, concluidas: 0, em_registro: 0, anos: [],
    agregado: null, encaminhados: [], catalogo: CATALOGO })),
  // #1043: o documento do conselho, só os totais
  http.get("/api/rede/autoavaliacao/conselho", () => HttpResponse.json({
    ano: 2026, escolas_rede: 12, escolas_confirmadas: 8, concluidas: 5, em_registro: 2,
    problemas_encaminhados: 7, escolas_que_encaminharam: 3 })),
];
