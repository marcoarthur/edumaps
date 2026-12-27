---
titulo: "O dinheiro da escola: os repasses do PDDE"
publico: [gestor]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [uex-da-escola, painel-do-gestor, financeiro-e-folha]
funcionalidade: ../../funcionalidades/gestor/dinheiro-da-escola.md
ultima_revisao: 2026-12-02
---

# O dinheiro da escola: os repasses do PDDE

> **Para quem:** gestor escolar com login
> **Tempo de leitura:** ~4 min

## Em 30 segundos

A página **O dinheiro da escola** mostra quanto a escola recebeu do PDDE e
quando: mês a mês, ano a ano. Ela diz se a primeira parcela do ano veio depois
do calendário usual e compara o repasse por aluno com o das escolas
semelhantes. O PDDE é pago à UEx da escola, por isso a página começa pelo
cartão "A UEx da sua escola".

## Passo a passo

1. **Onde ir:** no **Painel do Gestor**, clique em **💰 Dinheiro da escola**.
2. **O que ver:**
   - o **cartão da UEx**. Se nenhuma UEx estiver ligada, confirme ou escolha a
     UEx primeiro; sem ela, a página não mostra repasses;
   - um gráfico por **ano**, com uma barra por mês. A barra mais escura é a
     primeira parcela do ano, a linha tracejada é o mês usual no país e as
     barras abaixo da linha são **estornos**;
   - o **total** de cada ano e uma frase sobre a **diferença entre os anos**
     (só entre os anos completos);
   - no ano que ainda não acabou na base, a marca **"até <mês>"**: a parcela
     que chegou depois desse mês ainda não aparece;
   - o repasse **por aluno** e a comparação com as escolas semelhantes.
3. **O que fazer:** passe o mouse (ou o foco do teclado) sobre uma barra para
   ver o valor do mês, ou abra **Ver os valores em tabela**.
4. **Como saber que deu certo:** a fonte e a data da carga aparecem no rodapé.

## Recebido, planejado e executado

No fim da página, a tabela **Recebido, planejado e executado** mostra, para o
ano escolhido (o padrão é o último ano com PDDE recebido) e por fonte de recurso:

- o **recebido**: só o PDDE tem o valor conhecido, porque é o único repasse que
  chega à escola. As outras fontes do plano aparecem como "sem fonte", não como
  zero;
- o **planejado** e o **executado**: a soma das ações do plano de gestão com
  aquela fonte. As ações canceladas ficam fora, e as ações sem valor são contadas
  à parte, não como zero;
- o **saldo estimado**: o recebido menos o executado registrado. Não é o saldo
  da conta bancária.

Se a escola recebeu PDDE há mais de 120 dias e não registrou nenhuma execução
com a fonte PDDE depois disso, aparece o aviso **Saldo parado**. O mesmo aviso
entra no resumo diário por e-mail dos alertas de prazo, para quem tem os alertas
de algum plano ligados. O aviso só vale quando o EduMaps tem como saber:

- **a escola precisa acompanhar o PDDE no plano**, com alguma ação com a fonte
  PDDE. Sem nenhuma, a página não mostra "saldo parado": mostra o convite para
  registrar as ações pagas com o PDDE. O botão **Registrar uma ação paga com o
  PDDE** abre o plano vigente com o formulário de ação já aberto e a fonte PDDE
  escolhida, com os campos do pagamento (documento fiscal, CNPJ do fornecedor e
  natureza). Sem plano vigente, leva à lista de planos para criar um. Os itens
  que faltam no checklist da prestação de contas também levam ao plano;
- **os exercícios que o FNDE registra em dia não entram.** Se a UEx está
  adimplente, sem suspensão, em todos os programas do ano, a prestação daquele
  ano está em dia no sistema oficial, e a página diz isso. O que falta no plano
  é registro no EduMaps, não dinheiro parado.

## Entendendo os números

- **Calendário usual:** é o mês em que metade das UEx do país recebeu a primeira
  parcela daquele ano. A escola aparece "depois do calendário usual" quando a
  primeira parcela dela veio depois do mês em que três quartos das UEx já
  tinham recebido. O calendário é o observado, não uma data oficial.
- **O ano aberto:** a base do PDDE vem dos arquivos mensais da CGU e vai até o
  mês da última carga. O ano dela diz "até <mês>"; na tabela, os meses depois
  dele têm um ponto ("·", ainda não carregado), diferente do traço ("—", sem
  repasse). A frase da diferença entre os anos e o repasse por aluno deixam o
  ano aberto de fora, para que ele não pareça "a escola recebeu menos" antes
  da 2ª parcela.
- **Por aluno:** o total do último ano completo dividido pelas matrículas do
  Censo. As escolas semelhantes são as mesmas do painel (porte, localização,
  INSE e etapas), primeiro no município e, se forem poucas, no estado.
  - Só entram as que têm a UEx ligada.
  - "Acima" e "abaixo" valem a partir de 10% de diferença da mediana.
- **Mês sem barra:** não houve repasse naquele mês. Como a UEx está ligada, isso
  é zero de verdade.

## Limitações conhecidas

- Só o **PDDE** chega à escola. PNAE, PNATE e FUNDEB vão ao município e ficam na
  visão da rede.
- O repasse depende da ligação da UEx: se a UEx estiver errada, o dinheiro
  também estará. Confira o cartão.

## Privacidade

A página só abre para o gestor da própria escola. Os repasses são dados
públicos do Portal da Transparência.

## Perguntas frequentes

- **Por que um ano aparece com R$ 0?** A UEx ligada não recebeu PDDE naquele
  ano carregado. Confira se a UEx é a certa.
- **O que é o valor negativo?** Um estorno: o dinheiro voltou ao FNDE.

## Veja também

- [A UEx da sua escola](uex-da-escola.md)
- Ficha da funcionalidade: [O dinheiro da escola](../../funcionalidades/gestor/dinheiro-da-escola.md)
