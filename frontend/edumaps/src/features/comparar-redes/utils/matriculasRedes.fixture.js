// #790: as matrículas de três redes, para os testes.
const v = (n, pct, extra = {}) => ({ de: 2023, ate: 2025, n, pct, ...extra });
export const MAT = {
  disponivel: true, edicoes: [2023, 2024, 2025], base_min: 30, fonte: "Censo Escolar (INEP)",
  resumo: { redes: 4, com_variacao: 3, perderam: 2, ganharam: 1, total: v(-488, -5.3) },
  redes: [
    { codigo_ibge: "3520608", municipio: "Ilha Solteira", porte: "20_50mil", de: 2260, ate: 1932, variacao: v(-328, -14.5), repasse_por_aluno: 419, folha_por_aluno: 9000 },
    { codigo_ibge: "3540705", municipio: "Porto Ferreira", porte: "50_100mil", de: 5637, ate: 5400, variacao: v(-237, -4.2), repasse_por_aluno: 257, folha_por_aluno: null },
    { codigo_ibge: "3500105", municipio: "Pequena", porte: "ate_5mil", de: 20, ate: 25, variacao: v(5, null, { base_pequena: true }), repasse_por_aluno: null, folha_por_aluno: null },
    { codigo_ibge: "3500204", municipio: "Nova", porte: "ate_5mil", de: null, ate: 1200, variacao: null, variacao_motivo: "sem_edicao_anterior", repasse_por_aluno: 300, folha_por_aluno: null },
  ],
};
