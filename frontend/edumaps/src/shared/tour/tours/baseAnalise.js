// src/shared/tour/tours/baseAnalise.js
//
// #1145 (rodada TM, TM-02): o roteiro da base de análise (/base-analise). Não
// abre sozinho (#1010). Os três passos da página carregam com o catálogo.
export default {
  id: "base-analise",
  versao: 1,
  titulo: "Conhecer a base de análise",
  rotaInicial: "/base-analise",
  automatico: false,
  prontoQuando: "base-recorte",
  passos: [
    {
      alvo: "base-cabecalho",
      titulo: "Uma linha por escola",
      texto:
        "A base é uma planilha com uma linha por escola e os indicadores que você escolher, para o Excel, o R ou o Python. " +
        "Use as setas do teclado ou os botões; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "base-recorte",
      titulo: "1. O recorte",
      texto: "A UF, o município (ou todos) e a rede. A página diz quantas escolas entram antes de baixar.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "base-blocos",
      titulo: "2. Os indicadores",
      texto:
        "Cada bloco diz o que traz e quantas colunas; o do IDEB e o da folha pedem o ano. No bloco da remuneração, leia a cobertura da folha antes de baixar: " +
        "quantos municípios e escolas do recorte têm folha, os meses que vieram pela metade e o ano escolhido.",
      lado: "top",
    },
    {
      alvo: "base-baixar",
      titulo: "3. Baixar, com o dicionário",
      texto:
        "O arquivo traz os anos dos dados no nome. O dicionário explica cada coluna, a fonte e quando ela fica vazia. Para citar, guarde o arquivo: o link traz sempre a carga mais recente.",
      lado: "top",
    },
  ],
};
