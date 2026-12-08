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

// #799: as mesmas redes com as etapas (o total de SP de 2023 a 2025 no resumo)
const et = (de, ate, extra = {}) => ({ de, ate, ...(de > 0 ? { variacao: v(ate - de, Math.round((1000 * (ate - de)) / de) / 10) } : {}), ...extra });
export const MAT_ETAPAS = {
  ...MAT,
  etapas: [{ etapa: "creche", rotulo: "Creche" }, { etapa: "pre_escola", rotulo: "Pré-escola" }, { etapa: "anos_iniciais", rotulo: "Anos iniciais" },
    { etapa: "anos_finais", rotulo: "Anos finais" }, { etapa: "medio", rotulo: "Ensino médio" }],
  resumo: { ...MAT.resumo, total: v(-92075, -2.4), etapas: {
    creche: { com_variacao: 635, perderam: 393, ganharam: 234, total: v(-21711, -3.6) },
    pre_escola: { com_variacao: 645, perderam: 430, ganharam: 205, total: v(-68660, -7.9) },
    anos_iniciais: { com_variacao: 642, perderam: 397, ganharam: 238, total: v(25269, 1.4) },
    anos_finais: { com_variacao: 290, perderam: 165, ganharam: 122, total: v(-9151, -1.7) },
    medio: { com_variacao: 23, perderam: 11, ganharam: 12, total: v(273, 1.2) },
  } },
  redes: MAT.redes.map((r, i) => ({ ...r, etapas: [
    { creche: et(300, 330), pre_escola: et(500, 400), anos_iniciais: et(900, 800), anos_finais: et(560, 402), medio: et(0, 0, { variacao_motivo: "sem_etapa" }) },
    { creche: et(1000, 1100), pre_escola: et(900, 850), anos_iniciais: et(2000, 1950), anos_finais: et(1737, 1500), medio: et(0, 0, { variacao_motivo: "sem_etapa" }) },
    { creche: et(0, 5, { variacao_motivo: "abriu_etapa" }), pre_escola: et(20, 20), anos_iniciais: et(0, 0, { variacao_motivo: "sem_etapa" }), anos_finais: et(0, 0, { variacao_motivo: "sem_etapa" }), medio: et(0, 0, { variacao_motivo: "sem_etapa" }) },
    { creche: et(null, 200, { variacao_motivo: "sem_edicao_anterior" }), pre_escola: et(null, 300, { variacao_motivo: "sem_edicao_anterior" }), anos_iniciais: et(null, 700, { variacao_motivo: "sem_edicao_anterior" }), anos_finais: et(null, 0, { variacao_motivo: "sem_edicao_anterior" }), medio: et(null, 0, { variacao_motivo: "sem_edicao_anterior" }) },
  ][i] })),
};
