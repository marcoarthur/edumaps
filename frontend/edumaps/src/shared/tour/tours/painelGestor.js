// src/shared/tour/tours/painelGestor.js
//
// Tour do painel do gestor (/gestor/painel?inep=...). Os alvos só existem
// depois que os dados da escola carregam, por isso `prontoQuando`: o tour
// automático espera o cabeçalho da escola aparecer (e não abre se o painel
// der erro).
//
// Textos conferidos com docs/funcionalidades/gestor/ (painel, área de
// influência) e busca/similaridade.md. Ausência aparece como "—" (#154).

// #1010: não abre sozinho (cobria a primeira tela na primeira visita); o
// convite é o "?" do menu. Versão 2: a frase-resposta, o índice e as seções
// recolhidas no lugar dos cartões de números e das pílulas de atalho.
export default {
  id: "painel-gestor",
  versao: 2,
  titulo: "Conhecer o painel do gestor",
  rotaInicial: "/gestor/painel",
  automatico: false,
  prontoQuando: "gestor-escola",
  passos: [
    {
      alvo: "gestor-escola",
      titulo: "O painel da sua escola",
      texto:
        "O nome, o município, a rede e o ano do Censo usado. Os links abrem o perfil analítico, " +
        "o painel público, o painel financeiro e o Mural da escola. " +
        "Use as setas do teclado ou os botões para avançar; Esc fecha.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "gestor-resposta",
      titulo: "O que a escola precisa fazer",
      texto:
        "A primeira coisa da página: o que pede ação agora (os apontes do assessor, as fotos do Mural " +
        "fora do ar, as contestações), com o link para resolver. Quando nada pede ação, ela diz isso.",
      lado: "bottom",
      alinhamento: "start",
    },
    {
      alvo: "gestor-modulos",
      titulo: "Módulos de gestão",
      texto:
        "As ferramentas do dia a dia, agrupadas: Comunidade (pesquisas, reuniões, relações, o Mural), " +
        "Gestão (planos, manutenção, inventário), o Dinheiro da escola e Documentos (documentos e relatórios).",
      lado: "bottom",
      alinhamento: "end",
    },
    {
      alvo: "gestor-atalhos",
      titulo: "Nesta página",
      texto:
        "O índice fica no alto enquanto você rola: vá direto à atenção, às matrículas, aos docentes, " +
        "à infraestrutura, à gestão no Censo ou ao entorno.",
      lado: "bottom",
    },
    {
      alvo: "gestor-matriculas",
      titulo: "As seções recolhidas",
      texto:
        "Cada seção mostra o resumo numa linha; clique no título para abrir. Quando um dado não existe, " +
        "aparece “—”, nunca zero.",
      lado: "top",
    },
    {
      alvo: "gestor-infraestrutura",
      titulo: "Infraestrutura",
      texto:
        "O resumo já diz o que falta. Aberta, a seção mostra as salas, os serviços, os espaços, " +
        "os equipamentos e a acessibilidade. Para rever esta ajuda, use o “?” no menu.",
      lado: "top",
    },
  ],
};
