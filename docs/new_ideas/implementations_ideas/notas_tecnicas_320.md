# Nota técnica 320: o contexto do IDEB além do INSE (#706, #707, #708)

Três PRs: #710, #709 e #711. Achados da 11ª avaliação da P2 (CX-01) e da 41ª
da P4 (CX-02, CX-03), feitas sobre a página do contexto do IDEB (épico #689).

## O ponto de partida

A P4 replicou o TGI de Epifânio em Taubaté com a plataforma e refez a conta
com a correlação parcial, controlando o INSE da escola. O resultado: a
relação do território com o IDEB some quase toda. A renda de Taubaté vai de
+0,47 a −0,01; em São José dos Campos, de +0,49 a +0,07 nos anos iniciais.

A frase "acompanha o território e o perfil dos alunos" lia como duas forças
separadas o que, em boa parte, é uma só. A P2 apontou outro risco: a frase
punha "% de pessoas pretas no setor" entre as relações mais fortes, sem
dizer o que a variável mede.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #707 | #709 | **Além do INSE (`contexto-v3`).** Correlação parcial de Spearman de cada fator (menos o INSE) controlando o INSE; intervalo pelo bootstrap das triplas de postos; tipo resiste/some/inverte/nula_antes. A frase ganha uma segunda frase com o que some e o que continua, e a primeira deixa de separar território e alunos quando o território não resiste. A tela ganha uma segunda linha no gráfico e colunas na tabela; os CSVs e o R também. A comparação entre as redes diz em quantas o fator resiste (change `analytics_contexto_ideb_redes_parcial`). |
| #706 | #710 | **O aviso sobre a cor.** Quando um fator de cor entra na frase, a síntese traz `aviso_cor`: a cor mede a desigualdade do território e da matrícula, não um atributo dos alunos, mais o que a rede mostra além do INSE. O aviso aparece junto da frase, no quadro das pontas e nos CSVs. A ajuda ganha "Como ler a cor". |
| #708 | #711 | **No limite.** Quando uma ponta do intervalo fica a menos de 0,03 do zero, o fator e a parcial são marcados: o tipo pode mudar com outra reamostragem, como entre a plataforma e o R. A marca vai na tela, nos CSVs, no R e na tabela das redes (change `analytics_contexto_ideb_redes_no_limite`). |

## Resultados (base local)

- **Taubaté, anos iniciais:** a frase diz que, com o INSE na conta, a renda,
  a % de pessoas pretas e a % de brancos na matrícula deixam de acompanhar o
  IDEB, e que a distorção idade-série continua. O aviso sobre a cor diz que
  a relação com a cor some. O analfabetismo do setor fica "no limite".
- **SP, anos iniciais:** das 41 redes em que a renda do setor tem relação
  clara com o IDEB, ela **resiste ao INSE em só 15%**.
- **O que muda na leitura do TGI:** o peso do território no IDEB passa, em
  boa parte, pelo perfil socioeconômico dos alunos. As duas forças que o
  TGI separa, a plataforma agora mostra juntas, sem esconder nenhuma.

## Decisões

- **A parcial vale para todos os fatores, menos o INSE:** a pergunta "pesa
  além do perfil dos alunos?" vale também para a gestão.
- **A frase principal continua pela correlação simples,** com a segunda
  frase pela parcial, para não sumir com a leitura do TGI.
- **O aviso sobre a cor é gerado no backend,** para a API e os CSVs
  levarem o mesmo texto.
- **A marca "no limite" e o aviso não mudam a conta.** A versão continua
  `contexto-v3`.

## Pendências

- **Deploy no LXC:** três changes do contexto do IDEB (#704, #709 e #711)
  mais a materialização, e o job `refresh_contexto_ideb_redes` para o país
  na versão `contexto-v3`.
- **Backlog do épico #689:** #697 (onde a escola foge do esperado; com a
  parcial, a conta natural é o resíduo do IDEB pelo INSE) e #698 (os
  indicadores do INEP).
