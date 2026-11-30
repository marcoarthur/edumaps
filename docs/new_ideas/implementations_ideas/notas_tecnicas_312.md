# Nota técnica 312: as escolas municipais sem folha (#675)

Um PR: #676. Achado QG-17 da 15ª avaliação da P5 (a fiscalização na
escola, em Poconé). Ciclo feito no modo autônomo autorizado pelo developer.

## O problema

O painel da rede compara a folha por aluno entre as escolas, por INSE e
IDEB, para responder "o recurso chegou às escolas que mais precisam?". O
painel não dizia quantas escolas municipais do Censo ficaram sem nenhuma
linha de folha. Em Poconé, só 6 de 15 escolas aparecem (48% das
matrículas), e essas 6 carregam a folha toda: até R$ 53.976 por aluno, e
uma escola com 103 profissionais por 100 alunos. Em MT, isso acontece em 43
redes, com 88 escolas e 19.015 matrículas.

## Decisões (recomendadas, modo autônomo)

- **Base:** as escolas municipais em funcionamento no Censo mais recente da
  UF, contra as escolas com alguma linha de folha no ano. É a mesma base
  da folha por aluno da rede.
- **Aviso:** com 20% ou mais das matrículas em escolas sem folha. Em MT
  são 14 redes.
- **Painel:** a frase, a lista (recolhida quando passa de 5 escolas) e o
  aviso junto da folha por aluno entre as escolas.
- **Comparação:** o aviso na linha e as colunas no CSV. A seleção não
  muda, porque a folha por aluno da rede inteira não depende disso.

## Construção

- `EduMaps::Model::Redes->escolas_sem_folha($dbh, $uf, $ano, $cod6s)`
  devolve uma consulta por UF ou por rede, com
  `$SEM_FOLHA_AVISO_PCT = 20`. Entra em `_uf` (comparação) e em
  `Finance.pm` (painel da rede, com a lista).
- O teste novo `t/04-api/network/escolas_sem_folha.t` usa uma rede de teste
  na UF TO com três escolas: uma com folha, uma sem folha com matrículas e
  uma sem matrícula.
- Frontend:
  - `textoEscolasComFolha` e `textoAvisoSemFolha` (`redeFolha.js`), usadas
    no bloco `FolhaPorAluno`;
  - o aviso em `avisos()` e as colunas no CSV da comparação.
