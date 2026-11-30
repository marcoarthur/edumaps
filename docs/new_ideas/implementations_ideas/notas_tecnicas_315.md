# Nota técnica 315: o resultado e o núcleo antes do método (#681)

Um PR: #682. Achado QG-20 da 18ª avaliação da P5 (o quadro levado ao
colegiado). Ciclo feito no modo autônomo autorizado pelo developer.

## O problema

Em um dia, o quadro "gastam mais e entregam menos" ganhou:
- a dependência da estimativa e o peso;
- as excluídas pela estimativa;
- os cortes e o alcance;
- o INSE e a comparação com INSE parecido.

Tudo isso é necessário para o papel de trabalho, mas tudo entrou acima da
lista. Antes da primeira rede vinham cerca de 25 linhas de método, e o
colegiado não via o núcleo, isto é, as redes que resistem às duas leituras
de sensibilidade.

## Decisões (recomendadas, modo autônomo)

- **Núcleo:** a rede marcada que também é marcada com a folha declarada e
  entre as de INSE parecido. Sem a comparação com INSE parecido, a rede
  fica fora do núcleo e é contada à parte.
- **Ordem do quadro:**
  1. o resumo;
  2. a frase do INSE;
  3. as listas;
  4. "Como a seleção foi feita", recolhível e aberto por padrão.
- **CSV:** a coluna `resiste_declarada_e_inse_<etapa>`.

## Construção

- Só frontend: `resisteDuas` e `textoResumoQuadro` (`comparar.js`). O
  bloco do método foi movido para um `<details>` no fim do quadro, e a
  regra do INSE parecido foi para dentro dele.

## MT 2025, anos iniciais

"5 redes marcadas entre as 130 avaliadas nos anos iniciais; 3 resistem à
folha declarada e ao INSE parecido: Santa Cruz do Xingu, Santa Terezinha e
General Carneiro."

## Nota

Cada achado acrescentou um bloco acima da lista, porque cada um respondia
uma pergunta do papel de trabalho. Depois de uma sequência assim, convém
uma rodada que leia a tela inteira do ponto de vista de quem decide, não
só de quem confere.
