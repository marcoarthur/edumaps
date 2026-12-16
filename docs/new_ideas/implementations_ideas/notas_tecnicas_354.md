# Nota técnica 354: o IDEB oficial da rede em todo o produto (#915, #916, #919 a #921, #925)

Ciclo de 2026-12-15 e 16, depois da nota 353, quase todo no modo autônomo da noite. A rodada IB mostrou que o "IDEB da rede" era a média simples das escolas. O IDEB oficial do INEP por município e rede passou a ser carregado, e a rodada IO procurou as outras telas que ainda mostravam a média (ou pior).

| PR | Issue | O quê |
|---|---|---|
| #917 | #915 (IB-01) | `clean.ideb_redes` e a parte `redes` do job `INEPIdeb`; a comparação das redes e o mapa da UF (`mapa-uf-v4`) com o oficial |
| #918 | #916 (IB-02) | a variação desde a edição anterior, na comparação das redes |
| #922 | #920 (IO-02) | o "IDEB do município" da `mv_municipios_consolidado` era o MÁXIMO das escolas; passa a ser o oficial da rede pública |
| #923 | #919 (IO-01) | a linha do IDEB por rede da página da rede do município |
| #924 | #921 (IO-03) | o IDEB contra o INSE (`ideb-inse-uf-v2`) com o IDEB oficial |
| #926 | #925 (IO-04) | a `mv_rede_escolas` (o resumo das redes e o relatório "redes no território"), com a origem por etapa |

## O que foi construído

- **A tabela `clean.ideb_redes`** (change `ideb_redes_oficial`). Tem uma linha por município, rede (municipal, estadual, pública e federal), etapa e edição, com a série de 2005 a 2025, a aprovação, o rendimento, as notas, o IDEB e a projeção. O GRANT ao `edumaps_leitor` foi dado porque o dado é público. O verify usa `DO/RAISE`.
- **A parte `redes` do job `INEPIdeb`.** O job lê `divulgacao_<etapa>_municipios_<edição>.zip`, que traz a série inteira, e substitui a tabela numa transação, com o `import_metadata`.
  - **Opções:** `--arg partes=escolas|redes`; o padrão faz as duas.
  - **Falhas:** rede desconhecida ou linha repetida param a carga.
  - **Valores:** a planilha traz valores em notação científica (`2.7385E-2`), e o leitor os aceita.
  - **MV:** depois da carga, o job atualiza a `mv_municipios_consolidado`.
- **A regra de reserva, igual em todas as telas.** Vale o oficial do INEP. A média simples das escolas só entra onde o INEP não divulga a rede, marcada como tal: `origem: media_escolas`, um "*" na célula ou "(média das escolas)" no cartão. O CSV leva a origem.
- **A variação (#916)** só é calculada quando a origem é a mesma nas duas edições, o oficial com o oficial ou a média com a média. Misturar as duas contas inventaria variação.
- **A `mv_municipios_consolidado` (#920)** foi recriada por uma change nova (`ideb_municipio_oficial`), sem editar a change deployada; nada dependia dela. O IDEB é o da rede pública, na edição mais recente da série, com `ano_ideb`.
- **A `mv_rede_escolas` (#925)** foi recriada da mesma forma (`ideb_oficial_rede_escolas`). Cada etapa recebe o oficial na mesma edição da média (a última da rede naquela etapa) e uma coluna de origem. A IO-04 não veio da rodada: foi achada ao implementar a #919, e a issue foi aberta no modo autônomo.

## Medido

| | Valor |
|---|---|
| Linhas de `clean.ideb_redes` (2005–2025) | 338.900 |
| Redes municipais com o IDEB oficial de 2025 | 5.320 (anos iniciais), 3.292 (anos finais) |
| Redes municipais a 0,3 ponto ou mais da média das escolas (2025, anos iniciais) | 1.067 |
| Comparação das redes, MT, anos iniciais | 134 redes com o oficial, 5 com a média, 2 sem IDEB; 114 sobem e 11 caem desde 2023 |
| "IDEB do município" antes (máximo das escolas), anos iniciais | em média +0,75 ponto acima do oficial; 1.874 municípios a 1 ponto ou mais |
| Salvador: o "IDEB do município" antes → depois | 7,5 / 7,9 / 7,1 → 5,6 / 3,9 / 3,5 |
| Salvador, rede federal, ensino médio (página da rede e `mv_rede_escolas`) | 6,40 (uma escola) → 4,7 |
| `mv_rede_escolas`, redes com o oficial nos anos iniciais | municipais 5.353 de 5.524; estaduais 2.996 de 3.271; federais 16 de 16 |

## Testes

- `t/02-models/ideb_rede_oficial.t`: o oficial, a média de reserva, uma edição anterior, a rede estadual e a variação (oficial com oficial, média com média e o caso misto, que fica sem variação).
- `t/05-tasks/inep_ideb_loader.t`: a planilha municipal real (Salvador e um valor em notação científica), as partes, a allowlist, rede desconhecida e linha repetida.
- `t/02-models/ideb_municipio_oficial.t`: a MV lê o oficial, os anos iniciais batem com ele em todos os municípios, e `ano_ideb` é a edição.
- `t/04-api/network/performance.t`: o oficial no lugar da média, e a média sem o oficial.
- `t/02-models/ideb_inse.t`: um teste de banco com 10 redes fictícias e uma delas com o oficial.
- `t/02-models/ideb_oficial_rede_escolas.t`: a MV lê o oficial, cada rede diz a origem, e a origem `inep` traz o valor da edição.
- **Vitest:** a marca "*", a coluna e a frase da variação, a ordenação, o tooltip da linha do IDEB, o cartão e o CSV do mapa.
- **Suítes:** backend com 284 arquivos e 2.777 testes; frontend com 224 arquivos e 1.916 testes; o build passa; `sqitch verify` ok; CI verde nas seis PRs.

## Decisões

- **O teste de adesão às políticas** (`t/04-api/rede/politicas.t`) comparava a data de São Paulo com o relógio do runner, em UTC, e falhava no CI toda noite entre 21h e meia-noite. Foi corrigido na própria PR #917: o teste pede o dia ao banco, no fuso de São Paulo.
- **Fora do escopo:**
  - o contexto do IDEB (`ContextoIdeb`) e o território, que comparam escolas, não redes;
  - as notas do SAEB e a aprovação nas MVs e na página da rede, que seguem médias das escolas (o IDEB era a pergunta das personas).
- **Versões:** `mapa-uf-v4` (#915) e `ideb-inse-uf-v2` (#921).

## Depois

- **LXC (depois de 18/12):**
  - `deploy_db_dev`, com as changes `ideb_redes_oficial`, `ideb_municipio_oficial` e `ideb_oficial_rede_escolas`;
  - backend, minion e frontend;
  - a carga `perl ingestion_runner.pl --job=INEPIdeb` (as duas partes).
