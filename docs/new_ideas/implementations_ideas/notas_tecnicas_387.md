# Nota técnica 387: os repasses dizem até que mês vão (#1067)

Ciclo de 2026-12-23/24, depois da nota 386. Achado TR-01 (P5, P2,
"atrapalha") da rodada TR. PR #1069, mergeado com o OK do developer.

## O que foi construído

- **A cobertura de cada ano dos repasses** na rota do dinheiro da rede: o último mês com repasse, se o ano está completo e se o último mês é parcial.
- **O documento do conselho** diz "os repasses de 2026 (até novembro)" (ou "até dezembro, parcial") no cabeçalho e na linha da rede; **a tela do dinheiro da rede**, no alto da coluna do ano.
- **O demo do conselho** regravado: o ano corrente com os repasses até o mês anterior.

## Decisões

- **Completo = chega a dezembro e foi carregado depois de acabar.** O mês de dezembro baixado em 18/12 existe na base e não está fechado: o último mês sozinho não basta; a data da carga (`dt_snapshot`) diz se o ano já tinha acabado.
- **"Parcial" no último mês** quando a carga foi feita durante ele: o mês aparece, mas incompleto.
- **O PDDE das escolas (rede estadual)** não tem a data da carga por linha: o ano corrente nunca é dado como completo; os anteriores, sim.
- **O seed do demo usa o ano e o mês da gravação**, para o vídeo não envelhecer: 2024 e 2025 passaram a dezembro (completos).

## Testes e validação

- `t/04-api/rede/dinheiro.t` (subteste da cobertura); vitest de `rede`: 34 arquivos, 125 testes. CI verde.
- Deploy local e no LXC sem o passo do banco, conferindo antes que nenhuma carga rodava; as imagens locais reconstruídas depois do merge.

## Pendências

- A página pública `/municipio/dinheiro` usa outra rota e não diz o mês (sem issue).
- #1068 (TR-02): a licença e os arquivos dos repasses em `/fontes`.
- FV-02: onde os vídeos ficam até o canal (decisão do developer).
