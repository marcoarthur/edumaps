---
titulo: Painel financeiro
modulo: analise
status: ativo
audiencia: [gestor, pesquisador, investidor]
relacionadas: [folha-pagamento, rede-municipal, painel-escola]
---

# Painel financeiro

> Módulo: `analise` · Status: 🟢 ativo · Público: gestor, pesquisador, investidor

## Resumo

A plataforma acompanha recursos e gastos da educação, apoiando a leitura de
como o dinheiro chega e é aplicado nas escolas e nos municípios.

## Para quem

Gestores escolares, gestão pública, pesquisadores e investidores.

## O que o sistema permite

- Sistema pode apresentar o resumo financeiro da educação por escola/município
  (custo por competência, total de profissionais distintos e custo por categoria),
  **um ano por vez**, com o período escrito (os meses com folha) e o aviso do
  13º em dezembro.
- Sistema pode **contar cada profissional uma vez**, pela pessoa (CPF mascarado
  e nome), sem juntar pessoas diferentes que o SIOPE publica com o mesmo CPF
  mascarado.
- Quando a escola não tem folha própria no SIOPE, o sistema pode apresentar o
  **painel de toda a rede municipal** (as escolas, o total da Secretaria e
  escolas fora da lista do Censo), claramente **escopado como rede municipal**
  (não como se fosse da unidade), dizendo por quê conforme o ano e de onde
  vem o total, com a folha detalhada da rede inteira no mês e onde cada
  pagamento foi declarado.
- Sistema pode **comparar a folha por aluno da escola com a da rede**, no
  painel da escola, com a posição entre as escolas da mesma etapa, o nível
  socioeconômico, os profissionais por aluno e o IDEB da escola contra o das
  escolas parecidas, com a escola destacada no gráfico da rede.
- Sistema pode **mostrar a folha por aluno nas escolas da rede** pelo nível
  socioeconômico das escolas, com as de educação infantil à parte, os
  extremos e o que fica de fora, para responder se o recurso chegou às
  escolas que mais precisam, com a lista das escolas na tela (filtrável e
  ordenável) e a fonte das matrículas e do nível socioeconômico.
- Sistema pode **simular o custo de levar as escolas mais vulneráveis à
  folha por aluno típica da rede**, por etapa e nível socioeconômico, com
  as escolas da conta marcadas e o equivalente em profissionais.
- Sistema pode **mostrar a associação entre a folha por aluno e o IDEB** das
  escolas da rede, por etapa, com o nível socioeconômico, a correlação, as
  metades e os avisos de causa e de poucas escolas.
- Sistema pode **abrir o painel financeiro da rede municipal pelo
  município**, a partir do perfil da rede e do painel de cada escola da rede,
  sem depender de uma escola fora da folha, com o ano no endereço para o
  link compartilhado abrir no ano escolhido.
- Sistema pode **marcar, na folha detalhada do mês, quem fica abaixo do piso
  no ano**, com a mesma regra da contagem da rede, e filtrar a lista por
  situação (efetivo, temporário, outras) e por essa marca, para conferir os
  casos pessoa a pessoa.
- Sistema pode **entregar a lista do ano de quem fica abaixo do piso na rede
  municipal**, uma pessoa por linha (situação, carga, salário base, meses e
  onde recebeu), com a regra e o total da contagem, para baixar em planilha.
- Sistema pode **estimar quanto custa pôr no piso quem fica abaixo dele**:
  a diferença mensal até o piso proporcional à carga, por pessoa, somada e
  aberta por situação, e o ano em 13 salários, como ordem de grandeza para
  o orçamento (sem encargos; não é o custo legal da adequação).
- Sistema pode **avisar quando a folha de um ano não se compara à do ano
  anterior** (o município mudou a forma de declarar ao SIOPE: o magistério
  declarado ou a parte paga só pela Secretaria mudou muito), dizendo o que
  mudou e a contagem abaixo do piso do ano anterior, para que o salto não
  seja lido como mudança na rede.
- Quando não há folha para a escola, o sistema diz o motivo (escola fora da
  rede municipal, município ainda sem dados, ou o SIOPE não traz a escola) e
  de quais municípios há folha, com os anos e se o dado é por escola ou só o
  total da Secretaria. O total da Secretaria só é usado para escolas da rede
  municipal, nunca para outra rede.
- Sistema pode **dizer de que fonte saiu a folha do ano**: a parte paga com a
  parcela de 70% do Fundeb, a de 30% e a de outras fontes, como o município
  declara ao SIOPE em cada pagamento, no painel e na base de análise. Avisa
  que não é a verificação do mínimo de 70% exigido em lei.
- Sistema pode **comparar a folha da rede com a receita do Fundeb** do
  município (balanço anual ao Tesouro, com a complementação da União): a
  parte da receita paga na remuneração pela parcela de 70% e a parte com a
  adequação ao piso. No ano ainda sem balanço, compara o custo do piso com a
  receita do último ano publicado. Com mês que veio pela metade, diz qual e
  dá a parte estimada com ele num mês típico. Diz a fonte, a data e que não
  é a verificação legal.
- Sistema pode **avisar o mês com a folha pela metade** (bem menos
  profissionais declarados que no resto do ano), no painel, na cobertura e
  na base, sem corrigir os números nem afirmar a causa.
- Sistema pode contextualizar os recursos frente à rede e ao desempenho.
- Sistema pode buscar, sob demanda e em segundo plano, os dados do **SIOPE**
  (remuneração municipal) de um ano que ainda não está disponível — para escolas
  da rede municipal, a partir do painel financeiro, pelo gestor da escola com
  login (o visitante é avisado de que essa busca existe). O progresso é acompanhado em
  tempo real, inclusive quando a busca falha.
- Sistema pode apoiar a prestação de contas e o planejamento orçamentário.

## Valor

Transparência e base objetiva para decisões de alocação de recursos.

## Relacionadas

- [Folha de pagamento](folha-pagamento.md)
- [Comparação de redes](rede-municipal.md)
- [Painel da escola](painel-escola.md)
