# Nota técnica 352: o Fundeb por matrícula com as conveniadas do município (#911)

Ciclo de 2026-12-15, no modo autônomo, depois da nota 351. Veio da rodada FR (`docs/personas/publicos/avaliacoes/2026-12-15-fundeb-por-matricula.md`, P2 e P5). A PR #912 foi mergeada com o OK do developer.

## O problema

- A tabela "O Fundeb das redes municipais" (#906) dividia o Fundeb e a complementação pelas matrículas só das escolas municipais.
- O Fundeb do município também paga as matrículas das conveniadas com ele: creches e pré-escolas comunitárias, confessionais e filantrópicas.
- No Censo 2025, as privadas em parceria com o município são 7.507 escolas, com 958 mil matrículas.
- Em 268 redes elas passam de 10% das matrículas municipais; em 52, de 25%.
- O "por matrícula" saía superestimado nessas redes, e a ordem padrão da tabela (pela complementação por matrícula) as punha acima.

## A correção

- `MinimosEducacao->fundeb_redes` soma às matrículas da rede as das privadas em funcionamento com `in_poder_publico_parceria = 1` e `tp_poder_publico_parceria` 1 (municipal) ou 3 (estadual e municipal), no Censo mais recente. Uma consulta por UF.
- O retorno traz `matriculas`, `matriculas_rede` e `matriculas_conveniadas`.
- A tabela mostra "com N em conveniadas" sob o valor por matrícula; o CSV traz as duas contagens e uma linha de nota.
- A nota, a ajuda (`comparar-redes-municipais.md`) e a fonte dizem que é uma aproximação: a distribuição do Fundeb pondera as matrículas por etapa e usa o Censo do ano anterior.

## Medido

| | Valor |
|---|---|
| São Paulo, rede municipal | 702.936 matrículas |
| São Paulo, conveniadas com o município | 285.770 matrículas |
| São Paulo, Fundeb por matrícula | R$ 8.247 (sem as conveniadas, cerca de 41% acima) |
| Consulta da UF (SP) | 0,44 s |

## Testes

- `t/04-api/base_analise_dinheiro.t`: uma conveniada com o município (25 matrículas, conta) e uma com o estado (30, fica fora). O por matrícula de A cai de 10 para 8.
- Vitest: `FundebRedes.test.js` (a contagem na linha, a nota, o CSV).
- Suítes: backend com 280 arquivos e 2.753 testes; frontend com 224 arquivos e 1.914 testes; o build passa; CI verde.

## Decisões

- Os fatores de ponderação do Fundeb ficam de fora: o "por matrícula" é uma aproximação, e a nota diz isso. Refazer a distribuição do FNDE é outro método.
- A parceria estadual (tipo 2) não entra: essas matrículas são pagas pelo Fundeb do estado.
- O repasse por aluno do #723 tem o mesmo denominador. Fica fora do escopo, registrado na #911.

## Pendências

- O LXC depois de 18/12.
- A #913 (IDEB 2025): depende de permissão de download.
