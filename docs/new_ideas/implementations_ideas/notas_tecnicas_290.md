# Nota técnica 290: a folha por aluno, na rede e na escola (#618, #619, #622, #624, #625)

Quatro PRs empilhados, mergeados na ordem com o retarget de cada filho:
#620 (#618), #621 (#619), #623 (#622) e #626 (#624, #625). Achados QG-01 e
QG-02 da sexta avaliação da P5, P1-FA-01 da P1 e QV-01 e QV-02 da P6, em
modo autônomo (avaliar, planejar, implementar e abrir PR sem esperar; os
merges com o OK do developer).

## O problema

- A parte do Fundeb (77,8% em Cuiabá 2025) não avisava que setembro e
  outubro vieram pela metade (QG-01).
- "O recurso do Fundeb chegou às escolas que mais precisam?" só se
  respondia cruzando o CSV da base com as matrículas numa planilha (QG-02).
- A diretora não via no painel da escola a folha por aluno nem a posição
  dela na rede; a escola aparecia só como o extremo do bloco da rede
  (P1-FA-01).
- O número citável dependia do Censo e do INSE, ausentes da linha de fonte,
  e as escolas por trás da mediana não estavam na tela (QV-01, QV-02).

## Decisões (as recomendadas; o developer aprovou o plano da #619)

- **#618:** cada mês incompleto vale um mês típico da parcela de 70% (a
  mediana dos meses completos, sem dezembro, que tem o 13º); a frase diz os
  meses e a parte estimada (Cuiabá 2025: 82,8%), sem tirar o número
  calculado da tela.
- **#619:** a folha de cada escola nos meses por escola e completos, levada
  a 12 meses, pelas matrículas do Censo (o ano da folha ou o mais recente
  antes), pelo INSE; as só de educação infantil à parte; nível com menos de
  3 escolas marcado como leitura frágil; menos de 6 meses por escola no ano,
  sem conta e com o porquê. A frase compara o nível mais baixo com o mais
  alto (±5% é "praticamente a mesma").
- **#622:** a mesma conta (`_por_aluno_escolas`, agora com as pessoas da
  folha) no painel da escola: a posição entre as da mesma etapa, a
  diferença para a mediana, a mediana do mesmo INSE (com 3 ou mais) e os
  profissionais por 100 alunos, que explicam boa parte da diferença.
- **#624:** o Censo e o INSE passam a ser fontes da tela financeiro no
  catálogo; a linha de fonte do painel os cita com ano e data.
- **#625:** a lista das escolas no bloco da rede (aberta sob demanda),
  filtrável e ordenável, com o link do painel de cada escola no ano.
- Sem migração; nada com CPF ou nome de pessoa sai da folha (só escolas).

## Resultado (Cuiabá 2025)

- INSE nível IV: R$ 6.523 por aluno (25 escolas); nível V: R$ 7.381 (26):
  as mais vulneráveis recebem menos por aluno. Educação infantil: 86
  escolas, mediana R$ 17.353.
- EMEB Prof. Zeferino (51171805): R$ 4.002 por aluno, a menor das 81 de
  fundamental, 42% abaixo da mediana; 8,4 profissionais por 100 alunos
  contra 12,5.
- Painel da rede em ~1,4 s com os blocos novos.

## Testes

- `t/04-api/school/finance_por_aluno.t` (novo), `finance_fundeb.t` e
  `fontes.t`; vitest dos blocos, da lista e dos textos.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev` (roteiro).
- Quando houver folha de outros municípios: comparar a folha por aluno
  entre redes.
