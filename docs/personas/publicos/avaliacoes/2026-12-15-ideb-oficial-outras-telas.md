# Avaliação: o IDEB oficial nas outras telas, de 2026-12-15

Rodada do modo autônomo, depois da #915 (PR #917), que trocou a média das escolas pelo IDEB oficial do INEP na comparação das redes e no mapa da UF, e da #916 (PR #918), que trouxe a variação desde 2023. A pergunta é da P2 e da P6: **onde mais o produto chama de "IDEB da rede" (ou "do município") um número que não é o do INEP?**

- **Avaliaram:**
  - P2, a secretaria, que abre a página da rede do município e o mapa do IDEB contra o INSE;
  - P6, a jornalista, que cita o IDEB da rede estadual e da federal no município;
  - P4, a pesquisadora, que lê os indicadores do município pela API.
- **Não se aplica:**
  - P1: o painel da escola usa o IDEB da própria escola, que é o oficial;
  - P3: a rede privada não tem IDEB de rede;
  - P5: a leitura dela (a folha contra o IDEB) é a comparação das redes, que a #915 já corrigiu.
- **Material:** o Docker local com `clean.ideb_redes` (a divulgação oficial por município, de 2005 a 2025), a página da rede do município (`/api/network/<ibge>/performance`), a busca analítica de municípios (`/api/city/search`) e o mapa "IDEB contra o esperado pelo INSE" (`ideb-inse-uf-v1`).
- ⚠️ É uma simulação: não substitui usuários reais.

## Medições

**1. A página da rede do município: a série do IDEB por rede.** O gráfico "IDEB por rede, etapa e ano" usa a média simples das escolas de cada rede. O INEP publica o IDEB da rede municipal, da estadual e da federal no município, e esse é o número que a secretaria e a imprensa citam.

| Salvador, 2025 | Na tela (média das escolas) | INEP |
|---|---|---|
| Municipal, anos iniciais | 5,73 | 5,6 |
| Estadual, anos finais | 3,82 | 3,7 |
| Federal, ensino médio | 6,40 (1 escola) | 4,7 |

No país, a distância entre a média das escolas e o IDEB oficial em 2025 é esta:

| Rede, etapa | Redes | Diferença média | De 0,3 ponto ou mais | De 0,5 ou mais |
|---|---|---|---|---|
| Municipal, anos iniciais | 5.318 | 0,15 | 915 | 347 |
| Municipal, anos finais | 3.288 | 0,15 | 603 | 244 |
| Estadual, anos finais | 3.613 | 0,08 | 255 | 67 |
| Estadual, ensino médio | 5.421 | 0,06 | 257 | 63 |

**2. O "IDEB do município" da base municipal.** Na visão consolidada dos municípios (`analytics.mv_municipios_consolidado`), as colunas `ideb_fund_i`, `ideb_fund_ii` e `ideb_medio` não são o IDEB do município. São o **máximo** entre todas as escolas com IDEB, de todas as redes e de todas as edições.
- Em Salvador, essas colunas dão 7,5 nos anos iniciais e 7,9 nos anos finais. O IDEB oficial da rede pública é 5,6 e 3,9.
- No país, nos anos iniciais, elas ficam em média 0,75 ponto acima do oficial da rede pública. Em 3.481 municípios a diferença é de 0,5 ponto ou mais; em 1.874, de 1 ponto ou mais.
- A API pública devolve essas colunas na busca analítica de municípios (`/api/city/search`, em `analise.ideb_fund_i`), e o comentário da coluna diz "IDEB dos anos finais do fundamental".

**3. O IDEB contra o esperado pelo INSE (mapa da UF).** O método `ideb-inse-uf-v1` ajusta uma reta do IDEB da rede contra o INSE e mostra o resíduo. O IDEB da rede usado ali ainda é a média das escolas, a mesma conta que a #915 tirou da comparação das redes. A PR #917 deixou isso registrado como fora do escopo. Um mapa da UF pode, então, pintar uma rede pelo IDEB oficial e, ao lado, pelo resíduo de uma média de escolas.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| IO-01 | atrapalha | **A página da rede do município mostra a média das escolas como o IDEB de cada rede.** O IDEB oficial do INEP (municipal, estadual e federal, de 2005 a 2025) já está na base. A rede federal de Salvador aparece com 6,4 (uma escola), e o INEP divulga 4,7. | Medição 1. | P2, P6 |
| IO-02 | atrapalha | **O "IDEB do município" da base municipal é o máximo entre as escolas** (de todas as redes e edições). Fica 0,75 ponto acima do oficial, em média, e sai na API pública. | Medição 2. | P4, P6 |
| IO-03 | atrapalha | **O IDEB contra o INSE ajusta a média das escolas**, não o IDEB oficial. É um método versionado; a mudança sobe a versão para `ideb-inse-uf-v2`. | Medição 3. | P2 |

## Vereditos

| Persona | Veredito |
|---|---|
| P2 | adotaria em piloto (mantido) |
| P4 | adotaria (mantido), com a condição do IO-02 para o uso da API municipal |
| P6 | adotaria (mantido) |
| P1, P3, P5 | não se aplica |

## Encaminhamento (issues #919 a #921)

O developer autorizou, no modo autônomo de 2026-12-15 (noite), abrir e implementar as issues desta rodada.

- **IO-01 (#919):** na página da rede do município, a série do IDEB por rede vem de `clean.ideb_redes` (o oficial). A média das escolas só entra onde o INEP não divulga a rede, marcada como tal.
- **IO-02 (#920):** o "IDEB do município" passa a ser o IDEB oficial da rede pública, na edição mais recente, com o ano. A troca é feita por uma change nova, que recria a visão consolidada, sem editar a change já deployada.
- **IO-03 (#921):** o IDEB contra o INSE passa a ajustar o IDEB oficial da rede (com o INSE médio das escolas, como hoje). Sobe para a versão `ideb-inse-uf-v2`.
- **IO-04 (#925):** achado na implementação da #919. A `analytics.mv_rede_escolas` (o resumo das redes e o relatório "redes no território") também usava a média das escolas. Passa ao oficial, com a origem por etapa.
