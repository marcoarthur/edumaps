// src/shared/tour/tours/primeiroAcesso.js
//
// Tour de primeiro acesso: apresenta a plataforma na página inicial e as
// entradas principais do menu. #1014: não abre mais sozinho (cobria a
// primeira tela); a página inicial o oferece num convite. Configurações e Administração ficam de fora:
// são áreas internas, não ponto de partida.
//
// Alvos: `data-tour` na HomePage e nos itens do menu (NAV_LINKS em App.svelte).
// No celular (< 1024 px, #734) os itens do menu ficam no ☰: os passos marcados
// com `noMenu` destacam o botão ☰ e ganham a frase do menu no texto.

const NO_MENU = " No celular, fica no menu ☰, no topo da página.";

const tour = {
  id: "primeiro-acesso",
  versao: 2,
  titulo: "Conhecer o EduMaps",
  rotaInicial: "/",
  automatico: false,
  passos: [
    {
      alvo: "home-apresentacao",
      titulo: "Bem-vindo ao EduMaps",
      texto:
        "O EduMaps reúne mapas, indicadores e ferramentas de análise das escolas públicas brasileiras. " +
        "Em poucos passos mostramos por onde começar. Use as setas do teclado ou os botões; Esc fecha.",
      lado: "bottom",
    },
    {
      alvo: "home-publicos",
      titulo: "Por onde começar",
      texto:
        "Escolha quem você é: cada entrada diz a pergunta que responde e leva à tela certa. " +
        "Conhecer uma escola, a sua escola, a sua rede, fiscalizar ou pesquisar os dados.",
      lado: "bottom",
    },
    {
      alvo: "menu-busca",
      alvoCelular: "menu-celular",   // #734: no celular, o link fica no menu ☰
      noMenu: true,
      titulo: "Busca de escolas",
      texto:
        "Encontre qualquer escola pública pelo nome ou pelo município, e abra o painel e o ranking dela.",
      lado: "bottom",
    },
    {
      alvo: "menu-analises",
      alvoCelular: "menu-celular",   // #734: no celular, o link fica no menu ☰
      noMenu: true,
      titulo: "Análises",
      texto:
        "As análises por tema: mapas e território, agrupamentos de escolas parecidas e comparações e rankings. Cada card diz a pergunta que a análise responde.",
      lado: "bottom",
    },
    {
      alvo: "menu-assistente",
      alvoCelular: "menu-celular",   // #734: no celular, o link fica no menu ☰
      noMenu: true,
      titulo: "Assistente do Censo",
      texto:
        "Gestores com conta perguntam em português sobre o Censo Escolar da sua escola e do seu município, " +
        "e recebem os números e, quando ajuda, um gráfico. Exige login.",
      lado: "bottom",
    },
    {
      alvo: "menu-gestor",
      alvoCelular: "menu-celular",   // #734: no celular, o link fica no menu ☰
      noMenu: true,
      titulo: "Área do gestor",
      texto:
        "Para quem dirige uma escola: pesquisas com a comunidade, reuniões e atas, contatos e relatórios. Exige acesso.",
      lado: "bottom",
    },
    {
      alvo: "menu-ajuda",
      titulo: "Ajuda sempre à mão",
      texto:
        "Nas páginas que têm roteiro, este botão abre a ajuda da página. Aqui, ele repete este tour.",
      lado: "bottom",
      alinhamento: "end",
    },
  ],
};

tour.passos = tour.passos.map(({ noMenu, ...p }) => (noMenu ? { ...p, textoCelular: p.texto + NO_MENU } : p));

export default tour;
