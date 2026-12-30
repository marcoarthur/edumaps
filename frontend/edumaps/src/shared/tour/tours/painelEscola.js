// src/shared/tour/tours/painelEscola.js
//
// #1137 (rodada PE, PE-02): o roteiro do painel público da escola
// (/escola/panel?inep=...), a página que a busca abre. Os alvos existem depois
// que os dados da escola carregam (`prontoQuando`). Não abre sozinho: o convite
// é o "?" do menu. A linha da equipe só existe com a folha; sem ela, o passo
// aparece no centro, e o texto vale assim também.
export default {
  id: "painel-escola",
  versao: 1,
  titulo: "Conhecer o painel da escola",
  rotaInicial: "/escola/panel",
  automatico: false,
  prontoQuando: "escola-cabecalho",
  passos: [
    {
      alvo: "escola-cabecalho",
      titulo: "O painel público da escola",
      texto:
        "O nome, a rede, o município, as matrículas e o código do INEP. Os links abrem o perfil analítico, o painel financeiro, " +
        "o mercado em volta, o Mural que a escola publica e a entrada do gestor. Use as setas do teclado ou os botões; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "escola-resposta",
      titulo: "O que se destaca",
      texto: "O IDEB mais recente da escola por etapa, a posição dela no município, com o link para ver a posição, e o que falta de básico na infraestrutura.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "escola-equipe",
      titulo: "A equipe na folha",
      texto:
        "Quantas pessoas a rede declarou na folha desta escola e a parte temporária, ao lado da rede. O link abre a folha do mês. " +
        "Só contagens: os nomes ficam nas contas da escola e da rede.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "escola-indice",
      titulo: "As seções da página",
      texto:
        "O índice leva aos indicadores, ao desempenho, às etapas e à infraestrutura, às escolas semelhantes, ao acesso, à localização e às matrículas. " +
        "As seções recolhidas abrem com um clique no título.",
      lado: "bottom",
    },
  ],
};
