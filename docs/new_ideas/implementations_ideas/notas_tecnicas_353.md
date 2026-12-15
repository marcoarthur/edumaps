# Nota técnica 353: o IDEB 2025 pelo job INEPIdeb (#913, #454)

Ciclo de 2026-12-15, depois da nota 352. O IDEB 2025 saiu em 5/8/2026, e a base ia só até 2023. O download foi autorizado pelo developer, e a PR #914 foi mergeada com o OK dele.

## O que foi construído

- **Job `EduMaps::Ingestion::Job::INEPIdeb`.** Herda do `INEPIndicadores` (#376) o TLS com o intermediário do INEP, a allowlist, a extração do `.xlsx` do zip e o `ogr2ogr`.
  - **Fonte:** `https://download.inep.gov.br/ideb/resultados/divulgacao_<etapa>_escolas_<edição>.zip`, com três arquivos: anos iniciais (112 MB), anos finais (80 MB) e ensino médio (19 MB).
  - **Série:** cada planilha traz a série 2005 até a edição, uma linha por escola. O cabeçalho de códigos está na 11ª linha.
  - **Carga:** o job substitui os anos pedidos (padrão: só a edição) nas três etapas de `clean.ideb_notas_escolas`, numa transação. Depois atualiza `clean.consistent_schools`, `analytics.mv_rede_escolas` e `analytics.mv_municipios_consolidado`, que leem a tabela.
  - **Registro:** a carga entra no `import_metadata` com a data e o SHA-256 dos três zips. Isso resolve a #454 (VJ-05): `/fontes` deixa de dizer "carga não registrada".
- **Mapeamento:** é o da carga original. `aprovacao_si_4` é o SI_4 ou, vazio, o SI; a projeção só existe até 2021. Escola × ano sem aprovação, nota nem IDEB não vira linha.
- **Marcas da planilha:**
  - `-` e `ND`/`ND*`/`ND**`/`ND***` (resultado não divulgado) viram NULL;
  - a média calculada pela avaliação estadual vem como `201,01*` e entra como 201,01.
- **Painel da escola:** a referência nacional passa a 2025 (escolas públicas: 6,1 / 5,0 / 4,3, INEP).

## Medido

| | Valor |
|---|---|
| O leitor contra as linhas de 2023 da base | 97.615 iguais, 0 diferentes (IDEB, N, P, aprovação) |
| Linhas de 2025 | 97.361 (93.486 com IDEB) |
| Média das escolas públicas, anos iniciais, 2023 → 2025 | 5,66 → 6,05 |
| Anos finais | 4,74 → 4,99 |
| Ensino médio | 4,26 → 4,44 |
| Tempo da carga (host, zips locais) | 70 s, com as MVs |

## Testes

- `t/05-tasks/inep_ideb_loader.t`, com linhas reais das planilhas de 2025: a edição e os anos, as URLs na allowlist real, os valores, o "ND", o "*" da média estadual, a projeção, coluna faltando, escola repetida, a carga numa transação e as MVs na ordem.
- Suítes: backend com 281 arquivos e 2.761 testes; frontend com 224 arquivos e 1.914 testes; o build passa; CI verde.

## Decisões

- A licença do INEP segue "não verificada" (e-SIC pendente), como o Censo. A nota de 13/10/2026 bloqueava as cargas do INEP até o e-SIC; esta foi autorizada pelo developer.
- O padrão substitui só a edição. Revisões do INEP em edições antigas pedem `--arg anos=…` explícito.
- Ficam fora do escopo:
  - o clustering, que lê `clean.inep` (tabela larga, até 2023);
  - `school_indicators`, uma cópia estática do IDEB 2023.

## Depois

- **Rodada IB** (`avaliacoes/2026-12-15-ideb-2025-na-tela.md`): o "IDEB da rede" é a média das escolas, não o IDEB oficial da rede; em 1.067 redes a diferença é de 0,3 ponto ou mais.
- **LXC (depois de 18/12):** `deploy_backend_dev`, `deploy_minion_dev` e a carga `perl ingestion_runner.pl --job=INEPIdeb`.
