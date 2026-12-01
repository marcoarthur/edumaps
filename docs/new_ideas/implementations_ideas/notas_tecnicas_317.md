# Nota técnica 317: a entrega menor nas edições anteriores do IDEB (#684)

Um PR: #686. Achado QG-22 da 19ª avaliação da P5 (a entrega menor se
repete?).

## O problema

A marca "gasta mais e entrega menos" usa só a última edição do IDEB. Uma
fiscalização não se abre por um resultado de um ano só, e a base já tinha
as edições de 2017, 2019 e 2021. Para o gasto, a mesma pergunta não tem
resposta: MT só tem a folha de 2025 (a carga de 2024 depende de permissão).

## Decisões (do developer, todas as recomendadas)

- **Edições:** as três anteriores à da seleção, buscadas na base por etapa
  e UF. O método avisa que 2021 foi o ano da pandemia.
- **Grupo de cada edição:** as mesmas redes do porte que entram nos
  quartis de hoje (com folha no ano, sem declaração parcial provável), cada
  uma com o IDEB daquela edição; o mínimo é de 5 redes com nota. Ficar no
  corte não conta como abaixo, a regra estrita da seleção.
- **Persistente:** abaixo em todas as edições comparáveis, com 2 ou mais.
  Com menos de 2, a resposta é nula: "poucas edições comparáveis".
- **Onde:** uma linha nas três listas do quadro e a contagem no resumo. O
  CSV leva duas colunas para todas as redes. A regra fica no método.

## Construção

- **Backend** (`EduMaps::Model::Redes::_uf`):
  - por etapa, as edições `< edição atual` (`$PERSIST_EDICOES = 3`);
  - o IDEB da rede em cada uma, com a mesma conta da atual;
  - o p25 por porte sobre a base dos quartis atuais.
  - A saída é:
    - `ideb_anteriores{etapa}`, uma lista com `{ano, ideb, escolas, p25, n, abaixo}`;
    - `entrega_persistente{etapa}`;
    - `criterio_persistencia{edicoes, min_edicoes, min_redes}`.
- **Frontend** (`comparar.js`):
  - `entregaPersistente`, `textoPersistencia`, `colunaPersistencia` e `textoRegraPersistencia`;
  - o trecho novo no `textoResumoQuadro`.
- **Teste Perl:** três edições no fixture. A rede abaixo nas duas
  comparáveis, a rede no corte e a edição com 3 redes (sem comparação).

## MT 2025, anos iniciais

- **Persistentes** (3 de 5): Santa Terezinha, Porto Alegre do Norte e Poconé.
- **Não persistentes:**
  - Santa Cruz do Xingu: no corte em 2017 e 2019;
  - General Carneiro: abaixo só em 2019.
- Das três redes do núcleo (#681), só Santa Terezinha também persiste.

## Nota

As leituras de sensibilidade apontam em direções diferentes. O núcleo pela
folha e pelo INSE (#681) é quase disjunto do grupo persistente. Mais uma
leitura não resolve isso: cabe a decisão de método pendente com o
developer (qual leitura vira regra, e se alguma vira).
