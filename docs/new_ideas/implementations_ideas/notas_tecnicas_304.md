# Nota técnica 304: a seleção na folha estimada dos meses pela metade (#658)

Um PR: #660. Achado QG-09 da 11ª avaliação da P5 (o papel de trabalho
da seleção de MT), a condição do piloto.

## O problema

77 das 141 redes de MT têm mês pela metade em 2025. A comparação avisava
linha a linha, mas as medianas, os quartis e a marca "gasta mais e entrega
menos" (#654) usavam a folha declarada, abaixo da real. Com a estimativa que
o painel do Fundeb já fazia (#618), a seleção mudava: entravam Poconé (folha
18% abaixo da real, IDEB 4,1) e Porto Alegre do Norte, e saía São José do
Xingu.

## Decisões (do developer)

- **A regra:** a do #618. Cada mês pela metade sobe até o mês típico da rede
  (a mediana dos meses completos, sem dezembro). O mês sem registro também
  entra como típico, mas só até o último mês declarado: no ano em curso, os
  meses depois dele não entram. Dezembro pela metade sobe só ao mês típico,
  sem o 13º, então a estimativa é conservadora.
- **O Fundeb** da comparação também usa a estimativa, como o painel.
- **A tela:** a estimada vem em cima, com a declarada embaixo; as medianas,
  os quartis, a marca, o gráfico e a frase da faixa usam a estimada; o CSV
  leva as duas.

## Construção

- `EduMaps::Model::Redes->estimar_ano(\%mes, \@incompletos)` é uma função
  pura, testada sem banco. `_uf` lê a folha de cada mês por rede
  (`salario_total` e `salario_fundeb_max`). `folha_por_aluno` e
  `fundeb_parte_70` passam a ser as estimadas, de modo que o resto da tela
  (ordenação, faixa, gráfico) as usa sem mudança. As declaradas ficam em
  `*_declarada`, junto com `meses_estimados`.
- **No painel**, `_folha_fundeb` passou a contar o mês ausente e só estima
  quando há mês pela metade ou ausente. O cenário do teste do #618 ganhou
  maio a novembro (antes, esses meses passariam a contar como ausentes).
