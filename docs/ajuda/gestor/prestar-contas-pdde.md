---
titulo: "Prestar contas do PDDE"
publico: [gestor]
modulo: gestor
nivel: intermediario
status: parcial
relacionadas: [dinheiro-da-escola, uex-da-escola, planos-de-gestao, reunioes-e-atas]
funcionalidade: ../../funcionalidades/gestor/dinheiro-da-escola.md
ultima_revisao: 2026-12-02
---

# Prestar contas do PDDE

> **Para quem:** gestor escolar com login
> **Tempo de leitura:** ~5 min

## Em 30 segundos

Na página **O dinheiro da escola**, a seção **Prestação de contas do PDDE**
mostra, para cada ano:

- o **prazo** que a rede informou;
- a **situação da escola no FNDE**;
- **o que falta**: a execução registrada, os comprovantes, os dados do
  pagamento, a ata do conselho e o saldo.

Ela também gera um **relatório** para imprimir, salvar em PDF ou baixar em CSV.
O EduMaps **não envia nada ao FNDE**: o relatório é um apoio para a UEx preencher
a prestação de contas no sistema oficial.

## Passo a passo

1. **Onde ir:** Painel do Gestor > **💰 Dinheiro da escola** > seção
   **Prestação de contas do PDDE**. Escolha o exercício.
2. **O que ver:**
   - **Calendário:** os prazos de execução e de prestação de contas que a rede
     informou. Sem prazo informado, a tela diz isso e não há alerta.
   - **Situação no FNDE:** a situação do exercício por programa (adimplente ou
     inadimplente, e se o pagamento está suspenso) e a pendência que o FNDE
     mostra hoje, com a data da carga e o exercício consultado. A tela diz de
     quem é a pendência: **da escola (UEx)**, que a associação precisa
     resolver, ou **da rede (EEx/EM)**, que é da prefeitura ou secretaria.
   - **O que falta:** cada item com ✅ ou ⬜.
3. **O que fazer para completar o checklist:**
   - registre o valor e a data da execução nas ações com a fonte **PDDE** do
     plano de gestão;
   - anexe a nota ou o documento como **evidência** da ação;
   - preencha, na ação, os **dados do pagamento**: o documento fiscal, o CNPJ do
     fornecedor e a natureza (custeio ou capital). **CPF não é aceito**;
   - ligue a **ata da reunião do conselho** como evidência de uma ação PDDE.
4. **Como saber que deu certo:** todos os itens com ✅. Então use **Relatório
   (imprimir ou PDF)** ou **Baixar CSV**.

## Entendendo os números

- **Saldo estimado** é o recebido no ano (Portal da Transparência) menos o
  executado registrado no plano. Não é o saldo da conta bancária. Quem decide
  se ele é reprogramado ou devolvido é a prefeitura ou secretaria ou o FNDE.
- **"A preencher"** no relatório é o que o EduMaps não tem: o saldo do ano
  anterior, os rendimentos da aplicação financeira e os dados do pagamento que
  não foram informados na ação.
- **Normas indicadas:** para cada ação PDDE do ano, o relatório traz a última
  consulta às normas feita na ação (ver
  [O que as normas do PDDE dizem](normas-do-pdde.md)): o que o sistema apontou
  (trecho de base, vedação ou nada claro), o trecho com a norma, a data do ato,
  o link oficial, quando a norma foi lida e uma impressão digital (sha256) do
  texto, e a sua decisão, com o motivo e a reunião. A ação sem consulta aparece
  como "não consultada". O CSV traz uma linha por ação e trecho.
- **A situação do exercício e a pendência de hoje** podem não bater. O FNDE mostra
  as duas, em consultas diferentes, e cada uma aparece com o seu rótulo.

## Limitações conhecidas

- O relatório segue o formato mais próximo do demonstrativo do FNDE, mas **não
  é o documento oficial**.
- A situação no FNDE vem da última carga do PDDE Info, não é consultada em tempo
  real.
- As normas indicadas são **trechos apontados por um método automático** e
  confirmados ou não por você. Não são parecer: não substituem o da prefeitura
  ou secretaria (EEx) nem a análise do FNDE. A norma revogada depois aparece
  marcada. A consulta feita antes de 10/12/2026 mostra a procedência do acervo
  atual, e o relatório diz isso.

## Privacidade

A relação de pagamentos guarda só fornecedor pessoa jurídica (CNPJ). A página só
abre para o gestor da própria escola.

## Veja também

- [O dinheiro da escola](dinheiro-da-escola.md)
- [Planos de gestão](planos-de-gestao.md)
- [O que as normas do PDDE dizem](normas-do-pdde.md)
- [Reuniões e atas](reunioes-e-atas.md)
- Ficha da funcionalidade: [O dinheiro da escola](../../funcionalidades/gestor/dinheiro-da-escola.md)
