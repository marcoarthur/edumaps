---
titulo: O dinheiro da educação no município
modulo: analise
status: ativo
audiencia: [controle, comunidade, pesquisador, gestor]
relacionadas: [financeiro, folha-pagamento, comparar-redes-municipais, dinheiro-da-escola, visao-da-rede]
---

# O dinheiro da educação no município

> Módulo: `analise` · Status: 🟢 ativo · Público: conselhos e órgãos de controle, imprensa e terceiro setor, comunidade, secretaria

## O que é

Uma página pública e padronizada, igual para todo município, que reúne numa
só leitura o dinheiro da educação: quanto a União repassou, quanto do PDDE
chegou às escolas de cada rede, quanto do orçamento da educação o município
empenhou, liquidou e pagou, os mínimos legais e a folha da rede. Cada número
tem a fonte e a data da carga; o que não tem dado aparece como ausente, nunca
como zero. Serve ao conselho (CACS-Fundeb, conselho municipal de educação),
ao controle social e a quem quer conferir o município sem montar planilha.

## Capacidades

- Sistema pode **mostrar os repasses federais da educação ao município** por
  programa e ano (Fundeb, PNAE, PNATE, PDDE…), com a carga mais recente; o
  ano que não acabou diz até que mês vai.
- Sistema pode **mostrar o repasse federal por aluno** da rede municipal
  (e a complementação do Fundeb) contra a mediana das redes do mesmo porte na
  UF, e **marcar o município da Amazônia Legal** (lista do IBGE).
- Sistema pode **mostrar, sem login, a prestação de contas do PDDE das
  escolas municipais no FNDE** (#779): quantas têm pendência da prefeitura
  (EEx/EM) e quantas da própria escola (UEx), com o exercício, a lista e o
  alerta quando a pendência é da prefeitura (PDDE Info, dado público).
- Sistema pode **mostrar quanto PDDE as escolas municipais deixaram de
  receber** (#788): o devido e o pago no exercício da pendência, pelo dono
  da pendência (sem, só da escola, da prefeitura), com o valor de cada
  escola e o aviso de que a coincidência não é causa (`pdde-retido-v2`);
  por exercício (#810), com o seletor do ano.
- Sistema pode **mostrar o PDDE das escolas do município por rede**
  (municipal, estadual e outras): o total pago às unidades executoras, quanto
  chegou às escolas de cada rede, o que ficou em unidades executoras sem
  escola ligada e o mês usual da primeira parcela, frente ao do país.
- Sistema pode **mostrar a execução do orçamento da educação** do município
  por subfunção (dotação, empenhado, liquidado e pago), com os alertas de
  execução baixa ou nula do exercício fechado e o ano em curso até o último
  bimestre.
- Sistema pode **mostrar os mínimos legais declarados** pelo município (MDE
  25%, Fundeb 70% na remuneração, VAAT 50% na educação infantil e 15% em
  capital) contra o mínimo legal, com o alerta de abaixo do mínimo no
  exercício fechado e, ao lado, o Fundeb na remuneração calculado pela folha.
- Sistema pode **mostrar o Fundeb inteiro** do exercício, com a complementação
  da União como parte dele, para a complementação não ser lida como o Fundeb:
  a receita realizada declarada ao Tesouro ou, sem ela, a base dos 70%
  declarada, com a precisão medida contra a receita onde há as duas e a
  versão do método.
- Sistema pode **resumir a folha da rede municipal** do ano e levar ao painel
  da folha.
- Sistema pode **exportar a página** em CSV (com a fonte e a data de cada
  linha) e em PDF (impressão).

## Regras

- Só dados públicos e agregados. Nada dos planos de gestão das escolas (D7).
- A mesma estrutura para todo município; seção sem dado diz que não há.
- A execução é a declarada pelo município ao Tesouro, não a auditoria.

## Valor

O conselho e o cidadão leem num só lugar o que hoje está espalhado em quatro
portais (Portal da Transparência, FNDE, SICONFI e SIOPE), com os mesmos
números para todos.
