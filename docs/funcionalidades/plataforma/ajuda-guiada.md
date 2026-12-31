---
titulo: Ajuda guiada interativa
modulo: plataforma
status: parcial
audiencia: [comunidade, gestor, pesquisador]
relacionadas: [escolas, rede-municipal, telemetria-de-sessao]
---

# Ajuda guiada interativa

> Módulo: `plataforma` · Status: 🟡 parcial · Público: `comunidade`, `gestor`, `pesquisador`

## Resumo

A plataforma conduz a pessoa pela tela, passo a passo: escurece o resto da
página, destaca o campo ou botão em questão e explica para que ele serve, em
português. Um mesmo roteiro pode continuar em outra página. Há vários roteiros: o de primeiro acesso, na página inicial, que apresenta a plataforma e
as entradas principais do menu (desde a #1014, oferecido num convite no fim
da página, sem abrir sozinho); o da busca de escolas, que termina na
comparação de redes do município; o do painel do gestor, que apresenta o
raio-x da escola e os módulos de gestão; o das análises, que ensina a
agrupar escolas parecidas e a ler o resultado no mapa; e um por módulo do
gestor — relatórios, contatos, listas com QR code, envios de e-mail, listas
dinâmicas, pesquisas com a comunidade, reuniões e atas, inventário, relações
institucionais e documentos e planos; o do Assistente do Censo; e os dos
painéis de Administração e de Configuração. As telas secundárias também têm o
seu: criar e editar pesquisa e reunião, resultados da pesquisa, detalhes de
reunião e de relação, relatórios salvos, versões do consentimento e histórico
do Assistente.

## Para quem

Quem chega ao EduMaps pela primeira vez (família, cidadão, gestor, pesquisador)
e quer entender uma página sem ler um manual. Serve também para quem já usa e
quer rever uma tela.

## O que o sistema permite

- Sistema pode apresentar um roteiro de ajuda na primeira visita a uma página
  que tenha roteiro, uma única vez, sem insistir em visitas seguintes.
- Sistema pode esperar a página terminar de carregar os dados antes de abrir
  o roteiro, e não abri-lo quando a página não carrega (por exemplo, escola
  inexistente), para que a pessoa o veja numa visita em que a página funcione.
- Sistema pode reabrir o roteiro da página a qualquer momento pelo botão “?”
  do menu.
- Sistema pode destacar um elemento por vez (campo, botão, área de
  resultados) com texto explicativo e indicação de progresso (“3 de 7”).
- Sistema pode continuar o roteiro em outra página, levando a pessoa até lá.
- Sistema pode retomar o roteiro no mesmo passo se a página for recarregada.
- Sistema pode reapresentar um roteiro quando o conteúdo dele for revisto.
- Sistema pode abrir um roteiro a partir de um link, por exemplo numa página
  de ajuda ou num material de formação.
- Sistema pode ter a abertura automática desligada num navegador por um link
  (útil para apresentações, computadores compartilhados e testes
  automatizados), sem perder o acesso aos roteiros pelo botão “?”.
- Sistema pode medir o uso de cada roteiro — quantas vezes foi aberto (e se
  sozinho, pelo botão “?” ou por link), concluído ou fechado antes do fim, e o
  passo em que as pessoas mais desistem — de forma anônima e só em totais,
  para orientar a revisão dos roteiros.
- Sistema pode ser usado só pelo teclado (setas avançam e voltam, Esc fecha) e
  é anunciado como diálogo por leitores de tela.

## Valor

Reduz a barreira de entrada para quem não tem familiaridade com dados
educacionais e diminui pedidos de suporte sobre “onde fica” cada coisa. Mantém
o aprendizado dentro da própria tela, no momento em que a dúvida aparece.

## Limitações atuais

- O que tem roteiro, por conta (decisão D-TG-2 da rodada TG):
  - **páginas abertas:** a página inicial (primeiro acesso), a busca de
    escolas (com a passagem para a comparação de redes), o agrupamento de
    escolas, a comparação das redes municipais da UF (#1131), o painel público
    da escola (#1137), o mapa da UF e a base de análise (#1145);
  - **conta do gestor:** o painel, os dez módulos, o Assistente do Censo e o
    histórico dele, as telas de criar e editar pesquisa e reunião, os
    resultados da pesquisa, os detalhes de reunião e de relação e os
    relatórios salvos;
  - **conta da rede:** o painel da rede (#1131). As outras páginas da rede são
    curtas e têm a frase-resposta no alto; página nova da rede que cresça
    entra com o próprio roteiro (D-TG-1);
  - **administração:** os painéis de Administração e de Configuração e as
    versões do consentimento.
- Não têm roteiro, entre as públicas, o mapa da UF, o contexto do IDEB, o
  mercado e os rankings.
- O registro de “já vi este roteiro” fica no navegador: em outro aparelho, ou
  após limpar os dados do navegador, o roteiro volta a aparecer.

## Relacionadas

- [Busca de escolas](../busca/escolas.md)
- [Rede municipal e comparação de redes](../analise/rede-municipal.md)
- [Painel do gestor](../gestor/painel.md)
- [Painel de Administração](painel-administracao.md)
- [Agrupamento de escolas (clusters)](../analise/clusters.md)
- [Telemetria de sessão](telemetria-de-sessao.md)
