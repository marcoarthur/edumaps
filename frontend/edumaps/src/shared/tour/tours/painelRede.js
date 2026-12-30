// src/shared/tour/tours/painelRede.js
//
// #1131 (rodada TG, TG-01): o roteiro do painel da rede (/rede), a entrada da
// conta da secretaria. Os alvos só existem com a conta carregada e a rede
// ligada, por isso `prontoQuando`. Como o painel do gestor (#1010), não abre
// sozinho: o convite é o "?" do menu. Um roteiro por página de entrada
// (D-TG-1): as outras páginas da rede são curtas e têm a frase no alto.
//
// Textos conferidos com docs/ajuda/rede/ e docs/funcionalidades/gestor/.
export default {
  id: "painel-rede",
  versao: 1,
  titulo: "Conhecer o painel da rede",
  rotaInicial: "/rede",
  automatico: false,
  prontoQuando: "rede-resposta",
  passos: [
    {
      alvo: "rede-cabecalho",
      titulo: "O painel da sua rede",
      texto:
        "A rede ligada à sua conta e quem a usa. Daqui a secretaria acompanha as escolas da rede e os planos de gestão delas. " +
        "Use as setas do teclado ou os botões para avançar; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "rede-resposta",
      titulo: "O que pede atenção",
      texto:
        "A primeira coisa da página: o que pede ação na rede agora (escolas sem plano vigente, ações atrasadas nos planos, contas de escola a confirmar, convites vencidos), " +
        "com o link para cada uma. Quando nada pede ação, ela diz isso.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "rede-indice",
      titulo: "As seções da página",
      texto:
        "O índice leva a cada seção: as escolas e os planos, o dinheiro da rede, as matrículas e a gestão no Censo. " +
        "As seções recolhidas abrem com um clique no título.",
      lado: "bottom",
    },
    {
      alvo: "rede-escolas",
      titulo: "As escolas e os planos",
      texto:
        "Quantas escolas a rede tem, quantas usam o EduMaps e quantas têm plano. A lista abaixo leva ao plano e ao relatório de cada escola.",
      lado: "top",
    },
    {
      alvo: "rede-paginas",
      titulo: "As páginas da rede",
      texto:
        "O que não cabe no painel tem página própria: o calendário, os pedidos às escolas, a conferência do Censo, " +
        "a equipe das escolas, os relatórios do território e o documento da rede, entre outras.",
      lado: "bottom",
      alinhamento: "start",
    },
  ],
};
