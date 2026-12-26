---
titulo: "O dinheiro da educação no município"
publico: [comunidade]
modulo: comunidade
nivel: basico
status: ativo
relacionadas: [comparar-redes-municipais, fontes-e-metodologia, painel-publico-da-escola]
funcionalidade: ../../funcionalidades/analise/dinheiro-da-educacao-municipio.md
ultima_revisao: 2026-12-02
---

# O dinheiro da educação no município

> **Para quem:** conselheiros (CACS-Fundeb, conselho de educação), órgãos de controle, imprensa e qualquer cidadão
> **Tempo de leitura:** ~4 min

## Em 30 segundos

Uma página pública, igual para todo município, com o dinheiro da educação: os
repasses federais, o PDDE das escolas, a execução do orçamento da educação, os
mínimos legais e a folha da rede municipal. Cada número diz de onde veio e
quando foi carregado. Não precisa de login.

## Passo a passo

1. **Onde ir:** no painel financeiro de uma escola ou da rede municipal,
   clique em **💰 O dinheiro da educação no município**. O endereço é
   `/municipio/dinheiro?codigo_ibge=` seguido do código IBGE do município.
2. **O que ver:** cinco seções, sempre na mesma ordem:
   1. **Os repasses federais** por programa e ano;
   2. **O PDDE das escolas**, por rede, com o mês usual da 1ª parcela, e a
      **prestação de contas das escolas municipais no FNDE**: quantas têm
      pendência da prefeitura (EEx/EM) e quantas da própria escola (UEx), com o
      exercício e a lista das escolas. Quando a pendência é da prefeitura, um
      alerta em destaque diz isso: a prestação de contas dessas escolas é da
      prefeitura, não da escola. O alerta e uma tabela dizem também **quanto PDDE
      era devido e quanto foi pago** no exercício da pendência, separando as
      escolas sem pendência, as com pendência só da escola (UEx) e as com
      pendência da prefeitura (EEx/EM). Exemplo: "47 escola(s) com pendência
      da prefeitura: R$ 247.072,00 devidos em 2025, nada pago". Cada escola da
      lista traz o seu devido e o seu pago. O FNDE não publica o motivo de cada
      pagamento retido: a tela mostra que a pendência e a falta de pagamento
      coincidem, sem afirmar que uma causou a outra (método `pdde-retido-v2`).
      O seletor **Exercício** troca o ano: a pendência, as contagens e o
      devido e o pago passam a ser os do registro daquele exercício no PDDE
      Info. A tela abre no exercício mais recente do município; um ano
      anterior mostra a pendência que já foi resolvida e o que daquele ano
      segue sem pagamento;
   3. **A execução do orçamento da educação**, por subfunção;
   4. **Os mínimos legais**;
   5. **A folha da rede municipal**.
3. **O que fazer:** em **Exercício**, escolha o ano da execução (o padrão é o
   último fechado). **Imprimir / salvar PDF** gera o documento para levar à
   reunião do conselho; **Baixar CSV** leva todos os números com a fonte e a
   data de cada linha, inclusive o Fundeb do exercício (ou a base dos 70%
   declarada, com a precisão) e a complementação da União.
4. **Como saber que deu certo:** o endereço guarda o exercício escolhido; o
   link enviado a outra pessoa abre igual.

## Entendendo os números

- **Repasses:** o que a União transferiu ao município na função Educação
  (Portal da Transparência, CGU), com o nome de cada programa e a ação
  orçamentária na dica. O PDDE dessa tabela é o de todas as UEx do município,
  municipais e estaduais; a divisão por rede está na seção do PDDE. O ano que
  ainda não acabou diz, no cabeçalho da coluna, **até que mês vão os repasses**
  ("até novembro"; "até dezembro, parcial" quando a carga é do próprio mês):
  não compare essa coluna com um ano inteiro. O CSV traz a mesma informação
  numa linha "ano ainda aberto na base". A tabela do **PDDE por rede** marca o
  mesmo ano com o mesmo mês: o PDDE vem dos mesmos arquivos mensais da CGU (e
  não é pago todo mês, então o último mês com PDDE não diz até onde vai a
  base). Logo abaixo, o **repasse federal por
  aluno** da rede municipal, com a complementação do Fundeb, contra a mediana
  das redes do mesmo porte na UF, e o link para comparar com elas.
- **🌳 Amazônia Legal:** o selo no topo marca os municípios da Amazônia Legal
  pela lista oficial do IBGE.
- **PDDE:** é pago às unidades executoras (APM, caixa escolar) das escolas. A
  divisão por rede depende da ligação de cada unidade à sua escola (pelo
  cadastro do FNDE, pelo gestor ou pelo nome). O que não foi ligado com
  segurança aparece em **UEx sem escola ligada**, à parte.
- **Execução:** dotação atualizada, empenhado, liquidado e pago, com o
  percentual sobre a dotação. **⚠️ Execução baixa** é o pago abaixo de 70% da
  dotação no exercício fechado; **⛔ execução nula**, a dotação sem nenhum
  empenho. O ano em curso aparece até o último bimestre publicado, sem alerta.
  O liquidado e não pago no fim do ano vira restos a pagar. Cada subfunção
  mostra o seu **peso** na dotação da Educação, e os alertas vêm do maior
  valor não pago para o menor: um alerta numa subfunção pequena pesa menos.
  Um pago acima de 100% (marcado com \*) é diferença entre o balanço anual
  (DCA), de onde vem o pago, e o RREO, de onde vem a dotação, não gasto acima
  do orçado.
- **Mínimos legais:** o percentual que o município **declarou** no RREO
  (Anexo 14) contra o **mínimo legal**: 25% das receitas de impostos em
  manutenção e desenvolvimento do ensino (MDE), 70% do Fundeb na remuneração
  dos profissionais e, para quem recebe a complementação VAAT, 50% dela na
  educação infantil e 15% em despesas de capital. **⛔ Abaixo do mínimo
  legal** só aparece no exercício fechado; o ano em curso mostra o percentual
  parcial, sem alerta. "Não declarado" quer dizer que o município não
  informou o indicador. Ao lado, quando há folha, o Fundeb na remuneração
  calculado pelo EduMaps, para conferir. O exercício é o mesmo escolhido para
  a execução. Uma segunda tabela mostra **todos os exercícios carregados**,
  com a **margem** em pontos sobre o mínimo legal; **⚠️ na margem** marca o
  exercício fechado a menos de 1 ponto acima do mínimo (não é descumprimento,
  é o aviso de que a folga está acabando).
- **O Fundeb inteiro**, abaixo dos mínimos: quanto foi o Fundeb do município
  no exercício e quanto dele é a **complementação da União**. A complementação
  é só uma parte do Fundeb (a linha "Complementação da União ao Fundeb (parte
  do Fundeb)" dos repasses), e o Fundeb inteiro é a base dos 70%. O valor vem
  da receita realizada que o município informou ao Tesouro (SICONFI, DCA). Se
  essa receita do ano ainda não está carregada, a tela mostra **a base dos
  70% que o município declarou** no RREO (o valor aplicado na remuneração
  dividido pelo percentual declarado). Ela não é o Fundeb inteiro quando há
  complementação da União: a tela diz o valor da complementação e a
  **precisão** medida no exercício (nos municípios que têm as duas fontes,
  quanto a base declarada bate com a receita). Sem percentual declarado, ou
  com um percentual fora do plausível, nada é calculado. O método é o
  `minimos-v4`.
- **⚠️ Fora do plausível — confira no SICONFI** marca a declaração impossível:
  MDE fora de 0% a 60%, Fundeb 70% fora de 0% a 150% ou VAAT fora de 0% a
  100%. Um exemplo é o valor em reais posto no campo do percentual
  (6.297.270,99%). O número declarado continua na tela, mas não conta como
  "cumpre" nem como "abaixo" e não gera alerta. O Fundeb vai até 150% porque o
  saldo do ano anterior pode levar a aplicação acima de 100%.
- **"—" ou "sem dado"** é ausência de dado, nunca zero. **⚠️ sem registro**
  na tabela dos repasses marca o ano em que um programa **contínuo** (merenda,
  transporte, PDDE, complementação do Fundeb) não tem repasse na CGU, embora
  apareça no ano anterior e no seguinte (por exemplo, o PNAE de 2024 em
  Taubaté). Os programas de obra ou convênio (Proinfância, infraestrutura)
  são esporádicos, e faltar um ano é o normal: neles não há a marca. O EduMaps conferiu no arquivo da CGU que o repasse não
  aparece na fonte; a causa mais comum é a suspensão pelo FNDE (pendência na
  prestação de contas ou no conselho do programa). O arquivo não diz o motivo,
  e o conselho deve perguntar ao município.

## Fontes e versões para citar

Cada fonte tem um cartão em [Fontes e metodologia](fontes-e-metodologia.md) (`/fontes`), com o período carregado e a
data da carga: as transferências da União (CGU), o PDDE Info (FNDE), a
execução e os mínimos (SICONFI) e a lista da Amazônia Legal (IBGE).

As regras do próprio EduMaps têm versão. Ao citar, informe a versão:

- a ligação UEx → escola: **`uex-escola-v2`**;
- os alertas da execução: **`execucao-v1`**;
- os mínimos legais e o Fundeb do exercício: **`minimos-v4`**.

O histórico de cada versão está no cartão dela em `/fontes`.

## Limitações conhecidas

- É o que o município **declarou** (SICONFI, SIOPE) e o que os portais
  publicam, não a auditoria: vale o julgamento do tribunal de contas.
- Os repasses ao **estado** (Fundeb, PNAE estadual…) não estão na página; o
  PDDE das escolas estaduais do município está.
- A folha só existe para os municípios com o SIOPE carregado.
- Os mínimos vêm do Anexo 14 do RREO no SICONFI. Muitos municípios pequenos
  (RREO Simplificado) não declaram ali os indicadores da educação; para eles a
  página diz "não declarado". A comparação usa o mínimo legal, não o que o
  município informou como mínimo (há quem informe 0,15).

## Privacidade

Só dados públicos e agregados. Nenhum nome, nenhum dado de pessoa, nada dos
planos de gestão das escolas.

## Perguntas frequentes

**Por que o PDDE por rede não soma o total?** A diferença é o que ficou em
unidades executoras sem escola ligada, mostrado na sua coluna.

**Por que uma subfunção tem execução baixa e o liquidado é alto?** O alerta
olha o **pago**. Despesa liquidada e não paga no fim do ano vira restos a
pagar e pode ser paga no ano seguinte.
