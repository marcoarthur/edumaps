// src/shared/tour/tours/mapaUf.js
//
// #1145 (rodada TM, TM-01): o roteiro do mapa da UF (/uf/mapa). Não abre
// sozinho (#1010): o convite é o "?" do menu. Antes da UF, o mapa e as regiões
// não existem; esses passos aparecem no centro, e o texto vale assim também.
export default {
  id: "mapa-uf",
  versao: 1,
  titulo: "Conhecer o mapa da UF",
  rotaInicial: "/uf/mapa",
  automatico: false,
  prontoQuando: "mapa-filtros",
  passos: [
    {
      alvo: "mapa-cabecalho",
      titulo: "Onde o problema se concentra",
      texto:
        "O mapa pinta os municípios da UF por um indicador da rede municipal ou da estadual. O link do alto leva às mesmas redes em tabela. " +
        "Use as setas do teclado ou os botões; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "mapa-filtros",
      titulo: "Por onde começar",
      texto: "Escolha a UF, a rede e o indicador; alguns indicadores pedem a etapa. O endereço guarda a escolha, para mandar a alguém.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "mapa-mapa",
      titulo: "O mapa e as classes",
      texto:
        "A legenda diz como as classes foram feitas (quintis das redes da UF, quebras fixas ou a referência do PNE) e quantos municípios ficaram sem dado. " +
        "Clique num município para ver o valor dele. O CSV e o GeoJSON baixam o que está no mapa.",
      lado: "top",
    },
    {
      alvo: "mapa-regioes",
      titulo: "As regiões e a concentração",
      texto:
        "A tabela das regiões intermediárias do IBGE mostra onde os municípios das piores classes se juntam. A frase do alto só aponta uma região quando ela se destaca pela regra escrita embaixo.",
      lado: "top",
    },
  ],
};
