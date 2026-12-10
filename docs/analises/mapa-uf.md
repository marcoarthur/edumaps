# O método do mapa da UF (`mapa-uf-v2`)

#825 (GE-01, especialista em análise geoespacial), 2026-12-10. A v2 traz a rede estadual (#826, GE-02).

| Versão | O que mudou |
|---|---|
| `mapa-uf-v2` | A rede estadual: o IDEB das escolas estaduais (anos iniciais, anos finais e ensino médio) e a matrícula da rede estadual, com as mesmas classes e a mesma regra de concentração. |
| `mapa-uf-v1` | O mapa da rede municipal. |

## Unidade e recorte

A unidade é o município. O valor é o da **rede escolhida**:

- **municipal** (a padrão): a matrícula e o IDEB das escolas municipais. As crianças da idade e o PDDE devido às escolas municipais são do município;
- **estadual**: a matrícula da rede estadual no município (total, anos iniciais, anos finais e ensino médio) e o IDEB das escolas estaduais do município (anos iniciais, anos finais e ensino médio), na edição mais recente da UF.

A geração, o "além da geração" e o PDDE ficam só na rede municipal, e a API responde `indicador_fora_da_rede` se pedidos na estadual. O recorte é a UF.

## A geometria

A malha é a `clean.malha_municipio` do IBGE, guardada na MV `analytics.mv_malha_uf`:
- **Simplificação:** cada município é simplificado sozinho, com `ST_SimplifyPreserveTopology` e tolerância de 0,005°, cerca de 500 m. SP passa de 2 milhões de pontos a 23 mil (460 kB), e o país a 5,7 MB.
- **Frestas entre vizinhos:** as divisas de dois vizinhos simplificam cada uma por si e deixam frestas menores que a tolerância. No mapa, elas ficam sob o contorno branco.
- **Alternativas descartadas:**
  - `ST_CoverageSimplify`, que simplifica as divisas compartilhadas, pede GEOS 3.12 (o banco tem a 3.11);
  - a reconstrução pelas arestas levou mais de 7 minutos só para SP.

## As classes

A classe 1 é sempre a crítica.

| Escala | Indicadores | Classes |
|---|---|---|
| Divergente, quebras fixas | as crianças da idade (geração e até o último ano nascido), a matrícula | ≤ −15%, (−15, −5], (−5, +5), [+5, +15), ≥ +15% |
| Divergente, quebras fixas | o "além da geração" (pp) | ≤ −5, (−5, −1], (−1, +1), [+1, +5), ≥ +5 |
| Quintis da UF | o IDEB da rede | os cortes nos quantis 0,2, 0,4, 0,6 e 0,8 das redes com IDEB (com menos de 5, sem quintis) |
| PDDE | a parte do devido sem pagamento | ≥ 75%, [50, 75), [25, 50), < 25%, sem pendência da prefeitura |

Por que duas escalas:
- **As variações têm um zero com sentido** (perde ou ganha). As quebras fixas mantêm o sentido da cor entre as UFs. Em quintis, o quinto "melhor" de SP na geração até 2029 ainda seria uma queda.
- **O IDEB é um nível.** O que o núcleo pergunta é a posição entre as redes da UF.

## A concentração regional

- **A região:** a geográfica intermediária do IBGE (2017), com 11 em SP e 13 em MG.
- **A medida:** a parte dos municípios da região (com dado) na classe crítica, comparada à da UF.
- **O destaque:** a região de maior parte, com ao menos 3 municípios na classe, é destacada se chega a **1,5 vez** a parte da UF. Abaixo disso, a classe crítica está "espalhada".

A contagem simples favorece as regiões grandes. Em SP, São José do Rio Preto (100 municípios) tinha o maior número de municípios na queda forte da geração até 2029 (34 de 211), com a mesma parte da UF (35% contra 33%). Pela parte, quem se destaca é Araraquara (54%, 1,6 vez).

## Exemplos (2026-12-10, base local)

| UF | Indicador | Classe crítica na UF | Destaque |
|---|---|---|---|
| SP | IDEB anos iniciais | 23% (1º quintil) | São Paulo: 24 de 50 (48%), 2,1 vezes |
| SP | Geração da pré até 2029 | 33% (queda ≥ 15%) | Araraquara: 14 de 26 (54%), 1,6 vez |
| MG | IDEB anos iniciais | 23% | Teófilo Otoni: 48 de 80 (60%), 2,6 vezes |
| BA | Geração da pré até 2029 | 41% | espalhada |
| SP | IDEB estadual, anos finais | 27,5% (até 5,0) | Ribeirão Preto: 17 de 34 (50%), 1,8 vez |
| SP | IDEB estadual, ensino médio | 22,1% (até 4,1) | Bauru: 14 de 37 (38%), 1,7 vez |
| MG | IDEB estadual, ensino médio | 26,8% (até 3,8) | Teófilo Otoni: 39 de 78 (50%), 1,9 vez |
| BA | IDEB estadual, ensino médio | 27,2% (até 3,5) | Salvador: 15 de 32 (47%), 1,7 vez |
| SP | Matrícula estadual, ensino médio (2023 a 2025) | 50,7% (queda ≥ 15%) | espalhada |

## Limites

- **Município pequeno:** a variação percentual é instável. A tela mostra a base no cartão.
- **O IDEB:** sem ajuste pelo nível socioeconômico. O IDEB contra o esperado pelo INSE é o PR 2 do #825.
- **Os empates nos quintis:** o IDEB da rede vai com uma casa decimal, e os municípios no corte ficam na classe de baixo. Com poucos municípios com dado (a rede estadual de SP nos anos iniciais: 102), as classes ficam desiguais (35, 9, 22, 17 e 19).
- **A matrícula do ensino médio na rede estadual:** em SP, cai de 1.514.428 (2024) para 1.257.489 (2025), enquanto a educação profissional da rede sobe de 270.979 para 359.127 e os anos finais ficam estáveis. No país, a queda é de 6,6%. O mapa mostra a variação do Censo como ela é; a causa (classificação da etapa, oferta integrada ou perda real) não está apurada.
- **A rede estadual no município:** o cartão do município leva ao contexto do IDEB e ao mapa do território da rede estadual (#826, `contexto-v4`).
