# Nota técnica 314: a seleção contra redes de INSE parecido (#679)

Um PR: #680. Achado QG-19 da 17ª avaliação da P5. Ciclo feito no modo
autônomo autorizado pelo developer.

## O problema

Com o INSE na tela (#677), o colegiado vê que a maioria das redes marcadas
atende os alunos mais pobres da UF. A pergunta seguinte é se a seleção se
mantém quando a rede é comparada com redes de nível socioeconômico
parecido. Refazer essa conta pelo CSV exigia recalcular os quartis em 13
grupos.

## Decisões (recomendadas, modo autônomo)

- **Grupo:** o mesmo porte e a mesma metade do INSE das redes da UF (até a
  mediana ou acima), com o mesmo critério e o mínimo de 5 redes.
- **Leitura de sensibilidade,** no mesmo padrão da folha declarada (#663)
  e das excluídas pela estimativa (#668):
  - na dependência de cada marcada, "também entre as de INSE parecido" ou
    "não entre as de INSE parecido";
  - uma lista à parte com as redes que só entrariam nessa comparação.
- **A regra principal não muda.**

## Construção

- `_uf`: os quartis por grupo `porte|metade`. A marca
  `gasta_mais_entrega_menos_inse{etapa}` fica indefinida (null) quando não
  há comparação: sem INSE, declaração parcial, sem IDEB ou grupo pequeno.
  O topo leva `criterio_inse_parecido`.
- Frontend: `textoInseParecido`, `soComInseParecido` e
  `textoRegraInseParecido`, com a coluna no CSV.
- O fixture de teste só tem grupos pequenos. A marca verdadeira e a falsa
  foram conferidas em MT.

## MT 2025

- **Anos iniciais:**
  - 4 das 5 marcadas continuam entre as de INSE parecido;
  - Porto Alegre do Norte não continua;
  - entrariam Diamantino, Juscimeira, São José do Xingu e Nova Mutum.
- **Anos finais:** Poconé não continua.
