---
titulo: O dinheiro da escola
modulo: gestor
status: ativo
audiencia: [gestor, secretaria, pesquisa]
relacionadas: [painel, planos-gestao, visao-da-rede]
---

# O dinheiro da escola

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor, secretaria, pesquisa

## Resumo

O EduMaps reúne o dinheiro que chega à escola por fontes públicas. A primeira
fonte é o **PDDE** (Programa Dinheiro Direto na Escola), pago à **Unidade
Executora (UEx)**, a associação da escola. A fonte é o Portal da Transparência
(CGU), mês a mês. O arquivo traz o CNPJ da UEx, mas não a escola. Por isso o
sistema liga a UEx à escola pelo nome e o gestor confirma.

Faz parte do épico "O dinheiro da escola" (#712). A prestação de contas
assistida e a visão completa da rede chegam nas próximas entregas.

## Para quem

- **Gestores escolares**, que precisam saber quanto a escola recebeu e quando.
- **Secretarias**, que acompanham o repasse da rede e as escolas sem UEx ligada.
- **Pesquisa e controle social**, que usam o repasse por escola com o método
  e a confiança da ligação declarados.

## O que o sistema permite

- O sistema pode **guardar cada repasse do PDDE à UEx**, mês a mês, com os
  estornos. Também mostra quando o município da UEx não foi identificado, em vez
  de atribuí-la a um vizinho.
- O sistema pode **ligar cada UEx à escola pelo cadastro oficial do FNDE**
  (PDDE Info: o par escola ↔ CNPJ da UEx). Quando a UEx representa várias
  escolas, o repasse é dividido entre elas pelo que o FNDE pagou a cada uma.
- O sistema pode **guardar o detalhe do FNDE**: o devido, o ajuste e o pago de
  cada destinação (Básico, Qualidade, Equidade…), custeio e capital, e a situação
  da prestação de contas da UEx e da prefeitura ou secretaria. A tela da
  adimplência é a #717.
- Quando o FNDE não traz a escola, o sistema pode **ligar a UEx pelo nome**, dentro do município, com
  uma **confiança**:
  - **alta ou média:** a UEx entra no repasse da escola, com o selo;
  - **baixa:** fica só como sugestão.
  - Quando duas escolas têm o mesmo nome, a ligação nunca é automática.
- O sistema pode **mostrar ao gestor a UEx da escola dele** no painel, com o
  total recebido, para ele **confirmar**, **escolher outra** UEx do município
  (busca por nome ou CNPJ) ou marcar que a **escola não tem UEx**. A palavra do
  gestor vale sobre a ligação automática e fica num **histórico** de quem
  alterou, quando e de qual para qual.
- O sistema pode **contar, por rede, as UEx sem escola ligada** e o valor delas.
- O sistema pode **assistir a prestação de contas do PDDE**, por exercício:
  - **calendário:** os prazos que a rede informa, porque o FNDE delegou à
    EEx o prazo da UEx;
  - **situação no FNDE:** a situação do exercício e a pendência atual, com a
    data da carga, o exercício consultado e de quem é a pendência: da escola
    (UEx) ou da rede (EEx/EM);
  - **checklist:** a execução registrada, os comprovantes, os dados do
    pagamento (documento fiscal e CNPJ do fornecedor, nunca CPF), a ata do
    conselho e o saldo estimado;
  - **relatório:** em PDF e CSV, no formato mais próximo do demonstrativo do
    FNDE, sem ser o documento oficial;
  - **alerta:** entra no resumo diário quando o prazo se aproxima e falta algo.
  O EduMaps não envia nada ao FNDE.
- O sistema pode **deixar a rede informar os prazos do PDDE** e ver a situação
  das escolas no FNDE.
- O sistema pode **reunir o dinheiro da rede numa página**, para a secretaria:
  - os repasses por programa e ano (a rede municipal com todos os programas
    federais do município; a estadual, só com o PDDE das suas escolas);
  - as escolas com os indicadores e os alertas, com filtros e CSV;
  - os prazos e a situação do PDDE;
  - a manutenção;
  - as UEx sem escola ligada.
- O sistema pode **mostrar a linha do tempo dos repasses** da escola, na página
  "O dinheiro da escola", com login de gestor:
  - os repasses do PDDE por ano e mês, na mesma escala, com os estornos;
  - o total de cada ano e a **inconstância** entre os anos;
  - se a primeira parcela do ano veio **depois do calendário usual**. O
    calendário usual é medido nos próprios dados: o mês em que metade e o mês em
    que três quartos das UEx do país receberam a primeira parcela;
  - o **repasse por aluno** comparado com a mediana das **escolas semelhantes**;
  - a fonte, a data da carga e as versões dos métodos.
- Sem UEx ligada, o sistema **não mostra R$ 0**: pede a confirmação da UEx.
- O sistema pode **cruzar o recebido com o plano de gestão**, por fonte e ano:
  - o recebido (só o PDDE tem fonte), o planejado e o executado das ações e o
    saldo estimado;
  - as ações sem valor são contadas, nunca tratadas como zero.
- O sistema pode **alertar o saldo parado**: repasse do PDDE recebido há mais de
  120 dias (parâmetro na configuração) sem execução registrada depois dele. O
  alerta aparece na página da escola, no resumo diário dos alertas de prazo e,
  para a secretaria, na lista das escolas da rede com saldo parado. Só conta a
  escola que acompanha o PDDE no plano, e não conta os exercícios que o FNDE
  registra como adimplentes (#743).

## Limitações conhecidas

- A ligação automática depende do nome. Nomes muito diferentes entre a UEx e o
  Censo ficam sem ligação até o gestor confirmar.
- O PDDE pago à prefeitura (EEx, para escolas sem UEx) não tem como ser ligado a
  uma escola e fica no total da rede.

## Status

🟢 ativo: a base por UEx, a ligação à escola, a confirmação do gestor, a
linha do tempo e o recebido × planejado × executado com o saldo parado
(#713 a #716), o PDDE Info com a situação da prestação de contas da UEx
(#729, #717, #743), o plano de manutenção (#718), o dinheiro da rede (#719) e a
segunda leva (#720 a #723). O que resta é limite da fonte: o PDDE pago à
prefeitura (EEx). Corrigido em 20/12/2026 (rodada OP, OP-01): a ficha dizia
🟡 e que a adimplência não era consultada.
