# Ciclo 2026-11-29: quem gasta mais e entrega menos que as semelhantes

- **Período:** 2026-11-29.
- **Histórias:** #654 (PR #657), achado QG-07 da
  [décima avaliação da P5](../avaliacoes/2026-11-29-p5-selecao-fiscalizacao-mt.md).
  Fecha a série da comparação das redes (QG-04 a QG-08).
- **Engenharia:** nota técnica 303.

## Resumo

- **Gasta mais e entrega menos:** a folha por aluno acima do 3º quartil do
  porte e o IDEB abaixo do 1º quartil, num quadro com o critério, no
  gráfico e num filtro da tabela; o IDEB de cada rede contra a mediana do
  porte.
- **O CSV da comparação:** a tabela como está na tela, com os avisos e as
  fontes.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto relevante:** a tela é da
rede.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto médio:** o
secretário vê se a própria rede cai no quadro antes do tribunal.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:** o CSV da comparação
com o critério e as fontes, para a análise fora da tela.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Resolvido:**
QG-07. A seleção para a fiscalização sai inteira da tela, e o CSV leva a
tabela ao papel de trabalho.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** a pauta "quem gasta
mais e entrega menos" sai com o critério e o aviso de que associação não é
causa.

## O que este ciclo ensinou

- Uma regra com a mesma lógica da faixa do gráfico (quartis do porte)
  explica-se numa frase e não depende de cortes escolhidos à mão.
- O teste de interação achou o que a revisão visual não achou: um filtro
  que esvazia a tela numa combinação de controles.
