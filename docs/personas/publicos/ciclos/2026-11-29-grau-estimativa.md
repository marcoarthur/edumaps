# Ciclo 2026-11-29: a dependência e o grau da estimativa

- **Período:** 2026-11-29 a 2026-11-30.
- **Histórias:** #663 (PR #666), achado QG-11 da
  [12ª avaliação da P5](../avaliacoes/2026-11-29-p5-estimativa-mt.md). Com
  ele, os dois achados da rodada estão entregues.
- **Engenharia:** nota técnica 307.

## Resumo

- **De quanto a seleção depende da estimativa:** no quadro "gastam mais e
  entregam menos", cada rede diz uma de duas coisas: que entraria também
  com a folha declarada, ou que entra só com a estimada, e com quantos
  meses estimados.
- **Estimativa frágil:** a rede com 4 meses estimados ou mais recebe a
  marca no quadro, na tabela e no gráfico. O corte aparece na tela.
- **Trilha de evidência:** o CSV leva o SHA-256 da planilha do SIOPE de
  cada rede.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto relevante:** a comparação
entre redes não é a tela da escola.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto médio:** a
secretaria vê se a própria rede entra no quadro por causa dos meses que
declarou pela metade, e quantos são.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:** a sensibilidade da
seleção à estimativa fica explícita: pela declarada, a seleção muda em duas
redes.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto).
**Resolvido:** QG-11. O papel de trabalho pode citar "selecionada só pela
folha estimada, com N meses estimados", e o SHA-256 da planilha. Os dois
achados da 12ª rodada estão entregues.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** quem publica a lista
sabe quais nomes dependem da estimativa, antes de citá-los.

## O que este ciclo ensinou

- Uma seleção feita sobre um valor estimado deve dizer se o resultado se
  mantém com o valor medido. A pergunta certa é se a rede seria selecionada
  se ninguém tivesse sido estimado, e por isso a comparação usa os quartis
  recalculados sobre a declarada.
