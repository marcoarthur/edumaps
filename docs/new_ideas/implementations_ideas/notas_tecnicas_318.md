# Nota técnica 318: as leituras de sensibilidade lado a lado (#687)

Um PR: #688. Achado QG-23 da 20ª avaliação da P5 (as redes de MT a
fiscalizar com as quatro leituras).

## O problema

Depois de #663, #679, #683 e #684, cada rede marcada tinha quatro leituras
de sensibilidade, cada uma numa frase. O resumo do topo chamava de
"núcleo" as redes que resistem a duas delas (folha declarada e INSE
parecido) e listava as persistentes numa frase à parte. Em MT, nos anos
iniciais, as duas listas só se cruzavam em Santa Terezinha. Para comparar
as redes, o auditor montava a tabela à mão.

## Decisões (do developer, todas as recomendadas)

- **Quatro leituras:**
  - folha declarada;
  - INSE parecido;
  - edições anteriores (entrega persistente);
  - IDEB de mais de uma escola.
- **"Resiste a N de M":** M conta só as leituras com resultado ("sem
  leitura" fica fora). A ordem é pela parte N/M; no empate, por N e depois
  pela folha por aluno.
- **Resumo:** uma frase só: quem resiste a mais leituras e quantas resistem
  às quatro. A coluna do núcleo continua no CSV.

## Construção

- Só frontend (`comparar.js`):
  - `leiturasRede`, `contagemLeituras`, `textoContagem` e
    `ordenarPorLeituras`;
  - `textoResumoQuadro` reescrito pela contagem.
- A tabela "As leituras de cada rede marcada" fica logo depois das frases
  do topo, com "sim", "não" e "sem leitura" escritos, não só por cor.
- A regra da contagem foi para o método, e o CSV ganhou
  `leituras_resiste_<etapa>`.

## MT 2025

- **Anos iniciais:** "resistem a mais leituras: Santa Terezinha e Poconé (3
  de 4); nenhuma às quatro".
- **Anos finais:** "resiste a mais leituras: Santa Terezinha (3 de 3)". As
  edições anteriores ficam "sem leitura" em duas das três redes.

## Nota

Na contagem N/M, "3 de 3" fica à frente de "3 de 4": a rede sem uma das
leituras sobe. A ordem respeita a decisão, mas nos anos finais, onde as
edições anteriores quase sempre faltam, ela favorece quem tem menos dados.
Vale observar nas próximas rodadas.
