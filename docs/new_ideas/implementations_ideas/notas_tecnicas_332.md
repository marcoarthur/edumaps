# Nota técnica 332: o mapa da UF, a rede estadual e a porta das análises (#825, #826, #829, #832)

Ciclo de 2026-12-10. A primeira avaliação da persona especialista em análise geoespacial (GE-01 a GE-03) abriu as issues #825 a #827, com o OK do developer. O ciclo entregou a GE-01 em parte (o mapa da UF) e a GE-02 inteira (a rede estadual, nos dois níveis). No caminho entraram duas histórias do developer: a página de Análises (#829) e a dispersão no Assistente do Censo (#832). Cada plano teve as decisões do developer, e cada merge teve o OK dele.

## O ponto de partida

- As análises respondiam sobre uma rede municipal por vez. Não havia mapa de municípios para a UF, nem a rede estadual, que é a rede da Secretaria Estadual.
- O menu "Análises" levava a uma tela só, e as outras ficavam escondidas.
- O Assistente recusava o gráfico de dispersão: "só barra, linha ou pizza".

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #825 (GE-01), parte 1 | #828 | **O mapa da UF** (`/uf/mapa`, `mapa-uf-v1`).<br>A malha simplificada por município (change `analytics_mv_malha_uf`): SP passa de 2 milhões de pontos para 23 mil.<br>Os indicadores: IDEB, matrícula, a geração da pré até 2029, o "além da geração" e o PDDE retido.<br>As classes: quebras fixas nas variações, quintis da UF no IDEB, "sem pendência" numa classe própria no PDDE.<br>A concentração por região intermediária do IBGE, pela parte da região contra a da UF.<br>O CSV e o GeoJSON. |
| #829 | #830 | **A página de Análises** (`/analises`): três temas e um card por análise, cada um com uma ilustração SVG própria. Análise nova entra no catálogo e ganha um desenho, e o teste cobra. |
| #826 (GE-02), parte 1 | #831 | **A rede estadual no mapa da UF** (`mapa-uf-v2`): o seletor Rede, com o IDEB (com o ensino médio) e a matrícula. A geração e o PDDE, que são municipais, respondem 400 na rede estadual. |
| #832 | #833 | **A dispersão no Assistente.** O tipo `dispersao` no R e no contrato, com o rótulo de cada ponto. Na tela, o gráfico, o nome no tooltip, o r de Pearson e a tabela. |
| #826 (GE-02), parte 2 | #834 | **O contexto do IDEB da rede estadual** (`contexto-v4`): a síntese, a parcial além do INSE, os extremos e o mapa do território das escolas estaduais, com o ensino médio. No mapa da UF, o cartão do município leva ao contexto na mesma rede. |

## Decisões

- **A ordem do backlog geoespacial:** #826 → #827 → #825 parte 2. A rede estadual abre a Secretaria Estadual com o que já existe. Os distritos servem só às capitais. O IDEB contra o esperado pelo INSE é o único método novo e, feito por último, já nasce para as duas redes.
- **A concentração pela parte, não pela contagem.** Contar municípios favorecia as regiões grandes: São José do Rio Preto tinha 34 de 211 na queda forte da geração, com 35% dos seus municípios, contra 33% na UF. Pela parte (1,5 vez a da UF, com ao menos 3 municípios), destaca-se Araraquara, com 54%.
- **Simplificar cada município sozinho.** O `ST_CoverageSimplify` pede o GEOS 3.12, e o banco tem o 3.11. A reconstrução pelas arestas levou mais de 7 minutos só para SP. A tolerância de 0,005° (cerca de 500 m) deixa frestas entre vizinhos, invisíveis na escala da UF.
- **Os dois níveis da rede estadual, com um seletor só.** O `?rede=estadual` vale no mapa da UF e no contexto. A rede municipal é o padrão e não muda.
- **Duas versões no contexto do IDEB.** `contexto-v4` é o método citado. A tabela pré-calculada da comparação entre as redes segue municipal e guarda a versão da conta que a fez (`contexto-v3`). Subir a versão dela esvaziaria a comparação e o CSV da base de análise até recalcular todas as UFs.
- **A dispersão diz "associação, não causa".** A regra está no prompt do Assistente e na frase do r.

## Resultados (base local)

| Peça | Número |
|---|---|
| Mapa da UF, SP, IDEB dos anos iniciais | 23% no 1º quintil. Região de São Paulo: 24 de 50 (48%), 2,1 vezes |
| Mapa da UF, SP, a geração da pré até 2029 | 33% com queda de 15% ou mais. Araraquara: 14 de 26 (54%), 1,6 vez |
| Mapa da UF, SP, IDEB estadual do ensino médio | 22,1% até 4,1. Bauru: 14 de 37 (38%), 1,7 vez |
| Contexto, São José dos Campos, estadual, ensino médio | 43 escolas; a distorção idade-série com ρ −0,65, que resiste ao INSE |
| Contexto, São Paulo, estadual, ensino médio | 432 escolas; a distorção com ρ −0,76 |
| Dispersão no Assistente (Ollama local) | 176 escolas de São José dos Campos, com o nome no ponto |

**Main ao fim do ciclo:** backend com 255 arquivos e 2.393 testes; vitest com 208 arquivos e 1.829 testes; o R com os testes da dispersão. As imagens Docker locais foram conferidas.

## Achados registrados, não apurados

- **A matrícula do ensino médio estadual de SP** cai de 1.514.428 (2024) para 1.257.489 (2025). A educação profissional da rede sobe para 359.127, e os anos finais ficam estáveis. No país, a queda é de 6,6%. O método e a ajuda dizem que a causa não está apurada: pode ser a classificação da etapa, a oferta integrada ou perda real.
- **O modelo local na dispersão** juntou os anos iniciais e os finais e não filtrou a rede. A ajuda passou a pedir para conferir a consulta.
- **Os empates nos quintis** com poucos municípios: a rede estadual de SP nos anos iniciais tem 102 municípios com dado, e as classes ficam com 35, 9, 22, 17 e 19.

## O que deu errado e foi corrigido

- **A versão do contexto quase apagou a comparação.** Subir `$VERSAO` para `contexto-v4` deixaria as linhas de `analytics.contexto_ideb_redes` com a versão velha, e a consulta, que filtra pela versão, voltaria vazia. A separação em `$VERSAO_REDES` resolveu sem recalcular.
- **Um teste esperava 404 para a rede estadual sem escolas nos anos iniciais.** A resposta é 200 com `rede_pequena` e zero escolas, como já era na rede municipal. O teste foi corrigido.

## Pendências

- #827 (GE-03): a camada de distritos nas capitais.
- #825 parte 2: o IDEB contra o esperado pelo INSE, já para as duas redes.
- O deploy no LXC: os itens do roteiro `docs/admin/deploy-lxc-2026-11-16.md` (a change `analytics_mv_malha_uf`, e backend e frontend).
