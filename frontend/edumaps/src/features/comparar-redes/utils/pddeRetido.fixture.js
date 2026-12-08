// #797 (DU-01): a resposta de /api/redes/pdde-retido?uf=AM
export const RETIDO = {
  uf: "AM", porte: null, ano_censo: 2025, exercicios: [2025], metodo: "pdde-retido-v1",
  aviso: "O FNDE não publica o motivo de cada pagamento retido: a tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.",
  resumo: { prefeituras: 3, escolas: 207, devido: 1233411, pago: 0, sem_pagar: 1233411, escolas_sem_pagamento: 207,
            uex: { escolas: 12, sem_pagar: 88000, redes: 5 } },
  pais: { prefeituras: 73, escolas: 646, devido: 5108232, pago: 0, sem_pagar: 5108232, escolas_sem_pagamento: 646 },
  redes: [
    { codigo_ibge: "1302207", municipio: "Juruá", porte: "10_20mil", escolas: 30, escolas_rede: 31, escolas_sem_pagamento: 30,
      devido: 569698, pago: 0, sem_pagar: 569698, uex_escolas: 0, uex_sem_pagar: 0 },
    { codigo_ibge: "1300805", municipio: "Borba", porte: "20_50mil", escolas: 134, escolas_rede: 140, escolas_sem_pagamento: 134,
      devido: 529413, pago: 0, sem_pagar: 529413, uex_escolas: 2, uex_sem_pagar: 4000 },
    { codigo_ibge: "1301951", municipio: "Japurá", porte: "10_20mil", escolas: 43, escolas_rede: 46, escolas_sem_pagamento: 43,
      devido: 134300, pago: 0, sem_pagar: 134300, uex_escolas: 0, uex_sem_pagar: 0 },
  ],
};
