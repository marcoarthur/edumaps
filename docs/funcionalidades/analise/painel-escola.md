---
titulo: Painel da escola
modulo: analise
status: ativo
audiencia: [gestor, pesquisador, investidor, comunidade]
relacionadas: [escolas, similaridade, ranking, perfil-escola, area-de-influencia]
---

# Painel da escola

> Módulo: `analise` · Status: 🟢 ativo · Público: gestor, pesquisador, investidor, comunidade

## Resumo

Um raio-x de uma escola a partir dos dados públicos: matrículas, docentes,
infraestrutura, equipamentos, acessibilidade, desempenho e **vulnerabilidade
de acesso** (IVET), com escolas semelhantes como referência e a **área de
influência** da escola no mapa.

## Para quem

Gestores, pesquisadores, órgãos públicos e qualquer interessado no retrato de
uma escola.

## O que o sistema permite

- Sistema pode dizer, numa linha logo abaixo da frase do alto, quantas pessoas
  a rede declarou na folha da escola no mês de referência e a parte temporária
  ao lado da rede, com o link para a folha da escola naquele mês. Só contagens
  (#1137).
- Sistema pode guiar a primeira leitura do painel com um roteiro, aberto pelo
  botão "?" do menu (#1137).
- Sistema pode **abrir o painel público pelo que o visitante procura**
  (#1012): no alto, numa frase, o IDEB mais recente por etapa, a posição do
  IDEB no município e o que o Censo registra de básico faltando; depois, os
  indicadores e o desempenho. As etapas e a infraestrutura viram uma linha
  cada ("Oferece creche e pré-escola. Tem 8 de 11 itens; falta internet…"),
  e o resto fica em seções fechadas, com um índice fixo para chegar a cada uma.
- Sistema pode **mostrar a evolução das matrículas da escola** (#780): as
  três últimas edições do Censo Escolar por etapa, com a variação, sem +100%
  para a escola nova e sem percentual de base pequena. Ao lado de cada etapa,
  a variação da rede da escola no município no mesmo período (#789) e, na
  creche e na pré-escola, a das crianças da idade nascidas no município
  (SINASC), com as da pré que já nasceram para as próximas edições (#809).
- Sistema pode mostrar as **escolas públicas vizinhas na mesma etapa**
  (#798): num raio de 500 m, 1 km ou 2 km, quanto as vizinhas ganharam e
  perderam na etapa em que a escola perdeu, uma a uma, com a que fechou e a
  que abriu no período. O aviso diz que o Censo não segue o aluno, então a
  coincidência não prova a migração.
- Sistema pode reunir, em um só lugar, o retrato da escola por etapa, turno e
  perfil dos alunos.
- Sistema pode descrever infraestrutura, equipamentos e acessibilidade em
  linguagem simples.
- Sistema pode dizer, item a item, se a escola **tem, não tem ou não informou**
  cada etapa e cada item de infraestrutura, com as mesmas regras da base de
  análise: esgoto e energia contam a fossa e o gerador como "outra solução",
  não como falta, e o que o Censo não traz fica como "sem dado".
- Sistema pode mostrar as **matrículas** da escola pelo total da educação
  básica do Censo, com o ano, e a **posição** em cada indicador com o empate
  dito e o caminho para a posição completa.
- Sistema pode mostrar onde o IDEB da escola perde, separando o aprendizado
  (a nota do SAEB) do fluxo (a reprovação e o abandono), com a comparação com
  o município e com as escolas semelhantes.
- Sistema pode apresentar o desempenho (IDEB/SAEB) e escolas semelhantes para
  comparação.
- Sistema pode exibir o **índice de vulnerabilidade de acesso (IVET)** da
  escola — de 0 (sem barreira) a 1 (barreira máxima) — com a decomposição por
  **bloco temático** (a própria escola, contexto socioeconômico, acesso,
  saúde, segurança, meio ambiente e recursos do município), com a versão da
  fórmula para citar.
- Sistema pode **desenhar a área de influência** da escola no mapa (o quanto se
  chega a pé em 15 min e de carro em 45 min), com legenda que liga e desliga
  cada faixa.
- Sistema pode distinguir **"ainda não medido"** de um valor baixo: quando o
  índice ou uma de suas partes não foi calculado, informa isso, sem exibir zero.
- Sistema pode **dizer por que o IVET ficou sem número**: quando a região ainda
  não tem os blocos de território (acesso, saúde ou segurança), informa quais
  faltam e mostra os blocos já medidos.

## Valor

Dá à escola e à rede uma leitura objetiva e comparável de sua situação — agora
incluindo **quão acessível** a escola é no território —, apoiando priorização e
planejamento.

## Relacionadas

- [Busca de escolas](../busca/escolas.md)
- [Escolas similares](../busca/similaridade.md)
- [Ranking de escolas](ranking.md)
- [Perfil analítico da escola](perfil-escola.md)
- [Área de influência](../gestor/area-de-influencia.md)
