---
titulo: "Onde a reprovação mais tira do IDEB"
publico: [comunidade]
modulo: comunidade
nivel: basico
status: ativo
relacionadas: [contexto-do-ideb, painel-publico-da-escola, fontes-e-metodologia]
funcionalidade: ../../funcionalidades/analise/contexto-do-ideb.md
ultima_revisao: 2026-12-12
---

# Onde a reprovação mais tira do IDEB

> **Para quem:** conselhos, órgãos de controle, jornalistas e secretarias que
> querem saber em que redes o IDEB perde mais pela reprovação e o abandono do
> que pelo aprendizado.

## Em 30 segundos

O IDEB é a nota do SAEB (N) vezes o rendimento (P). Sem reprovação nem
abandono, o IDEB seria a nota; a diferença é o que **o fluxo tira**. A página
ordena as redes municipais pelo quanto o fluxo tira do IDEB da escola
mediana da rede, na última edição.

## Passo a passo

1. Abra **Análises → Onde a reprovação mais tira do IDEB**
   (`/ideb/fluxo-redes`).
2. Escolha a UF (ou todo o país) e a etapa (anos iniciais ou finais).
3. Leia a frase: em quantas redes o fluxo tira 0,5 ponto ou mais da escola
   mediana.
4. A tabela traz, por rede: as escolas com IDEB, o que o fluxo tira na
   mediana, em quantas escolas ele pesa (0,3 ponto ou mais), a nota, o
   rendimento e o IDEB medianos. As linhas marcadas são as redes acima de
   0,5 ponto.
5. Clique na rede para abrir o [contexto do IDEB](contexto-do-ideb.md) dela,
   com as escolas uma a uma. **Baixar CSV** leva todas as redes, com as
   fontes.

## Como ler sem errar

- **Só entram as redes com 15 escolas ou mais com IDEB** na edição.
- **A ordem é descritiva, não uma nota.** O fluxo depende também da rede (a
  política de aprovação, o transporte, a distorção idade-série), não só da
  escola.
- **Rendimento alto não é aprendizado.** Uma rede que aprova quase todos e
  tem nota baixa aparece no fim da lista: o IDEB dela perde no aprendizado.

## De onde vem

IDEB e SAEB por escola (INEP). Método `ideb-decomposto-v1`
(IDEB = N × P, Fernandes, 2007), em `docs/analises/ideb-decomposto.md`.
