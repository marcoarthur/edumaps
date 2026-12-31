---
titulo: Histórico de conversas
modulo: analise
status: parcial
audiencia: [gestor, pesquisador]
relacionadas: [assistente-censo, painel-escola]
---

# Histórico de conversas

> Módulo: `analise` · Status: 🟡 parcial · Público: gestor, pesquisador

## Resumo

O gestor guarda as conversas que teve com o Assistente do Censo, relê o que
perguntou antes, reencontra um assunto pelo texto e leva o registro para fora
da plataforma em Markdown.

## Para quem

O gestor que usa o assistente com frequência e quer retomar um raciocínio
anterior, e o pesquisador que precisa citá-lo.

## O que o sistema permite

- Sistema pode salvar a conversa quando o gestor pede (botão “Salvar
  conversa”, com título opcional) e listar as conversas salvas por data, da
  mais recente para a mais antiga. Conversa não salva não entra no histórico.
- Sistema pode mostrar em que dias houve conversas, para o gestor localizar
  um assunto pelo período em vez de rolar a lista.
- Sistema pode filtrar a lista por um dia escolhido no calendário, contando o
  dia no fuso de quem usa (o mesmo da data exibida em cada conversa).
- Sistema pode encontrar conversas pelo conteúdo das mensagens, uma vez cada,
  mostrando o trecho que casou com o termo destacado e quantas mensagens a
  conversa tem.
- Sistema pode exportar uma conversa, um conjunto selecionado, as conversas
  do dia escolhido no calendário, todas as que casam com uma busca ou todo o
  histórico em um arquivo Markdown, para leitura, citação ou arquivo.
- Sistema pode encontrar conversas sem diferença de acento (“matriculas”
  acha “Matrículas”, destacada como foi escrita) e também pelo título que o
  gestor deu. (#1129)
- Sistema pode reabrir uma conversa salva no assistente para continuar: as
  perguntas novas entram no fim e são gravadas na mesma conversa, sem
  duplicar. O assistente responde a cada pergunta sozinha, sem ler as
  anteriores, e a tela diz isso. (#1128)
- Sistema pode buscar dentro do dia escolhido no calendário, na lista e na
  exportação, sem que um apague o outro, e dizer quantas conversas casam,
  trazendo as seguintes com "Mostrar mais". (#1147)
- Sistema pode permitir que o gestor exclua uma conversa que não queira mais
  manter.

## Valor

Evita refazer perguntas e dá continuidade ao trabalho: quem perguntou "como
ficou a matrícula da rede municipal?" no mês passado encontra a resposta em
segundos, em vez de reconstruir a consulta. O export em Markdown torna o
registro utilizável fora da plataforma — em relatório, em ata, em
documento de trabalho.

## Limitações conhecidas

- **Continuar não é memória.** A conversa salva reabre no assistente e
  recebe as perguntas novas, mas o assistente responde a cada pergunta
  sozinha, sem ler as anteriores (decisão D-HC-1 da rodada HC).
- **Um dia por vez.** O filtro do calendário não seleciona intervalos (o dia
  se combina com a busca por texto desde a #1147).

## Relacionadas

- [Assistente do Censo](assistente-censo.md)
- [Painel da escola](painel-escola.md)
