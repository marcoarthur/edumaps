# Nota técnica 309: as redes que a estimativa tira do quadro (#668)

Um PR: #670. Achado QG-14 da 13ª avaliação da P5 (o peso da estimativa na
seleção de MT).

## O problema

O quadro "gastam mais e entregam menos" usa a folha estimada (#658) e diz
de que estimativa cada rede marcada depende (#663). Mas não mostrava o
caso oposto: a rede que a folha declarada marcaria e a estimada não marca.
Em MT 2025, São José do Xingu (anos iniciais) e Jaciara (anos finais) não
têm mês estimado. Elas saem porque a estimativa das outras redes do porte
sobe o corte. Para um tribunal, a exclusão pesa tanto quanto a inclusão.

## Decisões (do developer)

- Uma lista à parte no quadro, "Sairiam só pela estimativa das outras". Na
  tabela vai um aviso, e no CSV, uma coluna. O gráfico não muda.
- O corte do porte nas duas folhas aparece na frase de cada rede excluída.

## Construção

- Não houve mudança de código no backend: a API já devolvia
  `gasta_mais_entrega_menos_declarada{etapa}` e os quartis do porte nas duas
  folhas (`criterio_gasta.portes{porte}{folha, folha_declarada}`).
- O motivo da exclusão é sempre o mesmo, porque:
  - a estimada da própria rede nunca fica abaixo da declarada;
  - o IDEB e a base do porte são os mesmos nas duas contas.

  Logo, a rede só sai porque o 3º quartil subiu. O teste Perl garante essa
  regra no fixture.
- Frontend (`comparar.js`):
  - `excluidaPelaEstimativa`, `excluidasPelaEstimativa` e `textoExcluida`;
  - `avisos(rede, etapa)` ganha a etapa, para o aviso da tabela;
  - o CSV leva `excluida_pela_estimativa_<etapa>`;
  - o filtro "só essas redes" inclui as excluídas.
