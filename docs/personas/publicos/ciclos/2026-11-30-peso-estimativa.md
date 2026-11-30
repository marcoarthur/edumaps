# Ciclo 2026-11-30: a estimativa frágil pelo peso

- **Período:** 2026-11-30.
- **Histórias:** #667 (PR #669), achado QG-13 da
  [13ª avaliação da P5](../avaliacoes/2026-11-30-p5-peso-estimativa-mt.md).
  O QG-14 (#668) segue aberto.
- **Engenharia:** nota técnica 308.

## Resumo

- **O peso da estimativa:** a tela diz o quanto a folha estimada soma à
  declarada, em %: na tabela, no quadro, no CSV e no painel da rede.
- **Estimativa frágil pelo peso:** a marca vale para a rede com estimada
  mais de 10% acima da declarada, não mais para quem tem 4 meses estimados.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto médio:** o
painel da própria rede diz o quanto a estimativa pesa e se ela é frágil,
com o mesmo corte da comparação.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto relevante.**

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:** o peso no CSV permite
testar a seleção com outros cortes.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto).
**Resolvido:** QG-13. A marca aponta para as redes em que a estimativa
pesa, inclusive as duas que só entram pela estimada. Falta o QG-14 (#668):
as redes que a estimativa tira da seleção.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto baixo:** o peso em % é mais
fácil de citar do que a contagem de meses.

## O que este ciclo ensinou

- Uma marca de incerteza deve medir o efeito no número, não a quantidade de
  dado faltante. Seis meses estimados sem efeito valem menos que dois meses
  que mudam a folha em 18%.
