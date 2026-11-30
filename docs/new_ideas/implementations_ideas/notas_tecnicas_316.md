# Nota técnica 316: de quantas escolas vem o IDEB da rede (#683)

Um PR: #685. Achado QG-21 da 19ª avaliação da P5 (a entrega menor se
repete?).

## O problema

O IDEB da rede é a média das escolas municipais com nota na etapa. A API já
devolvia quantas escolas entram nessa média (`ideb.<etapa>.escolas`), mas a
tela não mostrava: nem o quadro, nem a tabela, nem o CSV. Em MT 2025, 50
das 133 redes com IDEB nos anos iniciais têm a nota de uma escola só,
inclusive as 3 do núcleo da seleção (#681). A nota de uma escola varia
muito de uma edição para outra, e o auditor não tinha como saber.

## Decisões (do developer, todas as recomendadas)

- **Formato "IDEB de N escolas":** só o número de escolas com nota. O "N de
  M" (as escolas que oferecem a etapa) exigiria uma contagem nova no
  backend e não muda o aviso.
- **Aviso:** em cada rede do quadro com uma escola só, mais uma frase no
  topo que conta as marcadas nessa situação.
- **Tabela:** o número vai na célula do IDEB ("5,1 · 1 esc."), como já se
  faz com o INSE. A ordenação continua pelo IDEB.
- **CSV:** as colunas `ideb_escolas_anos_iniciais` e
  `ideb_escolas_anos_finais`.

## Construção

- Só frontend. Em `comparar.js`, os helpers `idebEscolas`,
  `textoIdebEscolas`, `textoIdebCelula` e `fraseIdebUmaEscola`.
- Os helpers aparecem nas três listas do quadro (marcadas, excluídas pela
  estimativa, só INSE parecido), na frase do topo, nas células e na nota
  do método.
- Sem o número de escolas na resposta, a célula mostra só o IDEB.

## MT 2025, anos iniciais

"3 das 5 redes marcadas têm o IDEB dos anos iniciais de uma escola só."
Santa Cruz do Xingu, Santa Terezinha e General Carneiro levam o aviso.

## Nota

Quem melhor resiste às leituras de sensibilidade (folha declarada e INSE
parecido) ainda pode depender de um número frágil do outro eixo. A #684
(QG-22) completa a leitura com as edições anteriores do IDEB.
