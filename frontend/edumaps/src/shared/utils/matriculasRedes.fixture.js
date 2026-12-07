// #789: as outras redes de Taubaté, para os testes.
export const v = (n, pct) => ({ de: 2023, ate: 2025, n, pct });
export const OUTRAS = {
  disponivel: true, edicoes: [2023, 2024, 2025], municipios: [{ codigo_ibge: 3554102, nome: "Taubaté" }],
  aviso: "O Censo Escolar conta as matrículas de cada escola; não segue o aluno.",
  redes: [
    { rede: "municipal", rotulo: "Rede municipal", propria: true, etapas: [
      { etapa: "total", rotulo: "Educação básica (total)", anos: [], variacao: v(-1826, -4.4) },
      { etapa: "anos_iniciais", rotulo: "Anos iniciais", anos: [], variacao: v(-651, -4.1) } ] },
    { rede: "estadual", rotulo: "Rede estadual", propria: false, etapas: [
      { etapa: "total", rotulo: "Educação básica (total)", anos: [], variacao: v(-1872, -14.6) },
      { etapa: "anos_iniciais", rotulo: "Anos iniciais", anos: [], variacao: null, variacao_motivo: "sem_edicao_anterior" } ] },
    { rede: "privada", rotulo: "Escolas privadas", propria: false, etapas: [
      { etapa: "total", rotulo: "Educação básica (total)", anos: [], variacao: v(91, 0.5) } ] },
    { rede: "total", rotulo: "Total do município", propria: false, etapas: [
      { etapa: "total", rotulo: "Educação básica (total)", anos: [], variacao: v(-3607, -5) },
      { etapa: "anos_iniciais", rotulo: "Anos iniciais", anos: [], variacao: v(-613, -2.9) } ] },
  ],
};
