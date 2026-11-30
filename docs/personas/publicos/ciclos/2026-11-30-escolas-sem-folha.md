# Ciclo 2026-11-30: as escolas municipais sem folha

- **Período:** 2026-11-30.
- **Histórias:** #675 (PR #676), achado QG-17 da
  [15ª avaliação da P5](../avaliacoes/2026-11-30-p5-escolas-sem-folha-mt.md).
- **Engenharia:** nota técnica 312.
- Ciclo feito no modo autônomo autorizado pelo developer.

## Resumo

- **Quais escolas ficaram fora da folha:** o painel da rede diz quantas
  escolas municipais do Censo têm folha declarada no ano e lista as que
  não têm. Quando elas passam de 20% das matrículas, um aviso explica que
  a folha por aluno das escolas que aparecem fica acima da real. A
  comparação leva o mesmo aviso na linha da rede.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto baixo:** a diretora de uma
escola sem folha vê, no painel da rede, que a escola dela não aparece e
por quê.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto alto:** a
secretaria vê quais escolas declara sem folha e que isso distorce a
comparação entre as escolas. É o primeiro passo para corrigir a declaração
ao SIOPE.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:** a folha por aluno
entre escolas tem o limite dito, rede a rede.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto).
**Resolvido:** QG-17. Na execução, o auditor sabe quando a comparação
entre escolas descreve a rede e quando descreve só a forma de declarar.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** evita a manchete de
"escola com R$ 54 mil por aluno" que só reflete a declaração.

## O que este ciclo ensinou

- Antes de comparar as partes, a tela precisa dizer quantas partes
  faltam. Uma escola com R$ 54 mil por aluno não é uma escola cara: é a
  folha de outras escolas lançada nela.
