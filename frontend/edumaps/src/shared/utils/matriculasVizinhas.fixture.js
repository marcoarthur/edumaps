// #798 (DU-02): a resposta de /api/school/:inep/matriculas/vizinhas (EMEI Albertina, 1 km)
const v = (de, ate, pct) => ({ de, ate, n: ate - de, variacao: { de: 2023, ate: 2025, n: ate - de, pct } });
export const VIZINHAS = {
  disponivel: true, cod_inep: 35211576, raio_m: 1000, raios: [500, 1000, 2000], edicoes: [2023, 2024, 2025], base_min: 30,
  aviso: "O Censo Escolar conta as matrículas de cada escola; não segue o aluno.",
  etapas: [
    { etapa: "total", rotulo: "Educação básica (total)", escolas: 3, ganharam: 16, n_ganharam: 1, perderam: 60, n_perderam: 2, escola: v(237, 229, -3.4) },
    { etapa: "creche", rotulo: "Creche", escolas: 1, ganharam: 0, n_ganharam: 0, perderam: 43, n_perderam: 1, escola: v(104, 130, 25) },
    { etapa: "pre_escola", rotulo: "Pré-escola", escolas: 4, ganharam: 45, n_ganharam: 2, perderam: 73, n_perderam: 2, escola: v(133, 99, -25.6) },
    { etapa: "medio", rotulo: "Ensino médio", escolas: 1, ganharam: 30, n_ganharam: 1, perderam: 0, n_perderam: 0, escola: null },
  ],
  escolas: [
    { cod_inep: 35000004, nome: "EMEI Fechou", rede: "municipal", distancia_m: 284, situacao: "fechou",
      etapas: { pre_escola: { de: 40, ate: null, n: -40, variacao_motivo: "fechou" } } },
    { cod_inep: 35057447, nome: "EMEI Dolores", rede: "municipal", distancia_m: 530, situacao: null,
      etapas: { pre_escola: v(104, 120, 15.4), creche: v(93, 50, -46.2), total: v(197, 170, -13.7) } },
    { cod_inep: 35000005, nome: "EMEI Nova", rede: "municipal", distancia_m: 720, situacao: "abriu",
      etapas: { pre_escola: { de: null, ate: 29, n: 29, variacao_motivo: "abriu" } } },
    { cod_inep: 35000006, nome: "EE Médio", rede: "estadual", distancia_m: 1000, situacao: null,
      etapas: { medio: v(300, 330, 10), total: v(300, 330, 10) } },
    { cod_inep: 35000007, nome: "EMEI Carmelita", rede: "municipal", distancia_m: 747, situacao: null,
      etapas: { pre_escola: v(79, 46, -41.8), total: v(127, 103, -18.9) } },
  ],
};
