// src/shared/tour/tours/compararRedes.js
//
// #1131 (rodada TG, TG-02): o roteiro da comparação das redes municipais da UF
// (/municipio/comparar-redes), a análise pública mais longa. Sem UF escolhida,
// o índice ainda não existe: o driver mostra o passo no centro (o texto vale
// assim também). Não abre sozinho; o convite é o "?" do menu.
//
// Textos conferidos com docs/funcionalidades/analise/comparar-redes-municipais.md.
export default {
  id: "comparar-redes",
  versao: 1,
  titulo: "Como comparar as redes da UF",
  rotaInicial: "/municipio/comparar-redes",
  automatico: false,
  passos: [
    {
      alvo: "comparar-cabecalho",
      titulo: "As redes municipais lado a lado",
      texto:
        "A folha por aluno, o Fundeb, o IDEB, as matrículas, os repasses e a folha de cada rede municipal da UF, " +
        "com os dados que o município declarou. Use as setas do teclado ou os botões; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "comparar-filtros",
      titulo: "Primeiro, a UF",
      texto:
        "Escolha a UF; o ano vem no mais recente com dados. O porte separa as redes pelo número de alunos, " +
        "e a etapa troca o IDEB entre os anos iniciais e os finais.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "comparar-indice",
      titulo: "O índice das seções",
      texto:
        "Com a UF escolhida, o índice leva a cada seção. A maior parte vem recolhida: abra pelo título. " +
        "O link com a seção no fim (por exemplo, #efetivos) já abre a seção, e a página Análises acha a seção pela pergunta.",
      lado: "bottom",
    },
  ],
};
