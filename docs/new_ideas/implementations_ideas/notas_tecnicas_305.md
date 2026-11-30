# Nota técnica 305: a folha por aluno da rede no painel (#659)

Um PR: #662. Achado QG-10 da 11ª avaliação da P5. No mesmo ciclo, o PR
#661 corrigiu uma colisão antiga de código de teste que deixou o CI do
main vermelho depois do #660.

## O problema

Havia dois "folha por aluno" para a mesma rede. Em Santa Terezinha, a
comparação dava R$ 10.890 (a folha inteira sobre as matrículas). O painel,
aberto pelo link, mostrava R$ 15.613 de mediana entre as escolas (#619: só
meses completos, sem a Secretaria). Nenhuma das duas telas dizia que a
outra existia.

## Decisões (do developer)

- Um cartão no topo do painel da rede, com a estimada, a declarada, a
  diferença explicada e o link para a comparação com a rede destacada.
- A posição contra a mediana do porte fica só pelo link: a conta da UF
  inteira leva cerca de 6 s na primeira vez, e o painel continua rápido.

## Construção

- **Uma conta só** em `EduMaps::Model::Redes`:
  - `meses_folha`: a folha de cada mês, arredondada por mês;
  - `matriculas_rede`: a rede municipal no Censo mais recente da UF;
  - `folha_por_aluno_rede`: usa `estimar_ano` (#658).
  A comparação passou a tirar a declarada da soma dos meses, e não do
  fechamento por parte, para que as duas telas deem exatamente o mesmo
  valor. O teste confere a igualdade.
- **O cartão** traz só o número, a declarada e o link. A explicação ficou
  numa linha abaixo da grade: dentro do cartão, ela esticava a fileira
  inteira.

## O CI do main (#661)

`finance_rede.t` usava `6006129` como "município sem folha", mas esse
código tem o mesmo prefixo de 6 dígitos (`600612`) do município com folha
de `finance_por_aluno.t`. A folha é ligada pelo código de 6 dígitos, então,
com `-j4`, um teste via a folha do outro. A troca para `6006909` corrigiu.
Regra: o código de 6 dígitos de teste também tem de ser único por arquivo.
