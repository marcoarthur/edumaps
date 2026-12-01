---
titulo: O dinheiro da escola
modulo: gestor
status: parcial
audiencia: [gestor, secretaria, pesquisa]
relacionadas: [painel, planos-gestao, visao-da-rede]
---

# O dinheiro da escola

> Módulo: `gestor` · Status: 🟡 parcial · Público: gestor, secretaria, pesquisa

## Resumo

O EduMaps reúne o dinheiro que chega à escola por fontes públicas. A primeira
fonte é o **PDDE** (Programa Dinheiro Direto na Escola), pago à **Unidade
Executora (UEx)**, a associação da escola. A fonte é o Portal da Transparência
(CGU), mês a mês. O arquivo traz o CNPJ da UEx, mas não a escola. Por isso o
sistema liga a UEx à escola pelo nome e o gestor confirma.

Faz parte do épico "O dinheiro da escola" (#712). A linha do tempo dos repasses,
o recebido × planejado × executado e a visão da rede chegam nas próximas
entregas.

## Para quem

- **Gestores escolares**, que precisam saber quanto a escola recebeu e quando.
- **Secretarias**, que acompanham o repasse da rede e as escolas sem UEx ligada.
- **Pesquisa e controle social**, que usam o repasse por escola com o método
  e a confiança da ligação declarados.

## O que o sistema permite

- O sistema pode **guardar cada repasse do PDDE à UEx**, mês a mês, com os
  estornos. Também mostra quando o município da UEx não foi identificado, em vez
  de atribuí-la a um vizinho.
- O sistema pode **ligar cada UEx à escola pelo nome**, dentro do município, com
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

## Limitações conhecidas

- A ligação automática depende do nome. Nomes muito diferentes entre a UEx e o
  Censo ficam sem ligação até o gestor confirmar.
- O PDDE pago à prefeitura (EEx, para escolas sem UEx) não tem como ser ligado a
  uma escola e fica no total da rede.
- A situação de adimplência da UEx ainda não é consultada.

## Status

🟡 parcial: a base por UEx, a ligação à escola e a confirmação do gestor estão
prontas (#713, #714). A tela do dinheiro da escola é a #715.
