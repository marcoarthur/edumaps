// #800 (DU-04 da P3): a série do raio por etapa, com os números de 35005466 a 2 km.
const E = ["creche", "pre_escola", "anos_iniciais", "anos_finais", "medio"];
const ed = (ano, total, v) => ({ ano, total, escolas: 1, ...Object.fromEntries(E.map((e, i) => [e, v[i]])) });
const va = (de, ate) => (de > 0 ? { de: 2023, ate: 2025, n: ate - de, pct: Math.round((1000 * (ate - de)) / de) / 10 } : null);
const linha = (s) => ({
  serie: s,
  variacao: va(s[0].total, s[s.length - 1].total),
  variacao_etapas: Object.fromEntries(E.map((e) => [e, va(s[0][e], s[s.length - 1][e])])),
});

export const MERCADO = linha([ed(2023, 16427, [1049, 1134, 4587, 3501, 4308]), ed(2024, 16832, [1000, 1050, 4620, 3708, 4633]),
  ed(2025, 17247, [1053, 978, 4663, 3990, 4666])]);
export const PUBLICAS = {
  ...linha([ed(2023, 4495, [740, 495, 818, 927, 1198]), ed(2024, 4722, [700, 530, 832, 911, 1495]), ed(2025, 4164, [731, 520, 817, 880, 1047])]),
  fecharam: { escolas: 1, matriculas: 37, etapas: { creche: 20, pre_escola: 17, anos_iniciais: 0, anos_finais: 0, medio: 0 },
    escolas_etapas: { creche: 1, pre_escola: 1, anos_iniciais: 0, anos_finais: 0, medio: 0 } },
};
PUBLICAS.redes = [{ rede: "estadual", ...linha(PUBLICAS.serie) }];

export const concorrenteEtapas = {
  cod_inep: "9", escola: "COLEGIO C", conveniada: false, distancia_m: 900, creche: 0, pre_escola: 30, anos_iniciais: 0, anos_finais: 0, medio: 120, total: 150,
  matriculas_serie: [ed(2023, 140, [0, 40, 0, 0, 100]), ed(2024, 145, [0, 35, 0, 0, 110]), ed(2025, 150, [0, 30, 0, 0, 120])],
  variacao: { de: 2023, ate: 2025, n: 10, pct: 7.1 },
  variacao_etapas: { creche: null, pre_escola: { de: 2023, ate: 2025, n: -10, pct: -25 }, anos_iniciais: null, anos_finais: null,
    medio: { de: 2023, ate: 2025, n: 20, pct: 20 } },
};
