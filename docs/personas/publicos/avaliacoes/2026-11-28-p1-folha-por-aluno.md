# Reavaliação: P1 quer saber se a escola recebe menos por aluno que a rede (2026-11-28)

Rodada da P1 (gestora escolar), em modo autônomo a pedido do developer. A
anterior (2026-11-25, o salário da escola e da rede) teve o veredito
**adotaria**, com P1-FL-03 → #589 (#590) entregue. Desde então, o painel da
rede ganhou a porta pela escola (#614), a folha e o Fundeb (#611) e, no PR
#621 (#619), a folha por aluno nas escolas da rede, pelo INSE.

- **Avaliou:** só a P1.
- **Material:** o painel financeiro da EMEB Prof. Zeferino Leite de
  Oliveira (51171805, Cuiabá) em 2025, o painel da rede pelo link dele (com
  o bloco da #619, no ambiente local) e a ajuda de financeiro e folha.
  Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ela faria:** antes da reunião com a secretaria, saber se
  a escola recebe menos por aluno que as outras da rede ("estou abaixo da
  média do município?", em dinheiro) e por quê, para pedir reforço de
  pessoal com um número que se sustente.
- ⚠️ Simulação: não substitui uma diretora de verdade.

## O que ela fez

1. **O painel da escola, 2025:** custo total de R$ 5.021.449,30, 109
   profissionais (66 docentes na folha, 50 no Censo), o salário do
   magistério 19% abaixo da rede, a fonte do pagamento. Nada diz quanto isso
   é **por aluno**, nem como fica perto das outras escolas.
2. **O painel da rede, pelo link "Ver o painel da rede municipal":** no
   bloco "A folha por aluno nas escolas da rede", ela encontra a própria
   escola citada como **a menor folha por aluno da rede**: "Menor folha por
   aluno: EMEB PROF ZEFERINO LEITE DE OLIVEIRA (R$ 4.002, sem INSE)". A
   mediana das 81 escolas de ensino fundamental é R$ 6.922. A escola tem
   1.292 matrículas, todas no fundamental, e não tem INSE (sem SAEB).
3. **O porquê:** ela não acha na tela. Juntando o que o painel da escola
   mostra (66 docentes na folha, carga mais comum de 20 horas, salário 19%
   abaixo da rede), a explicação plausível é poucos profissionais por aluno
   e jornada curta; mas a tela não põe as duas coisas lado a lado, e a única
   menção à folha por aluno da escola dela está no painel da rede, como o
   extremo da lista.

## O que funciona para ela

- O link do painel da escola leva à rede e ao bloco da folha por aluno.
- O salário da escola ao lado do da rede (#589) e os docentes da folha
  contra os do Censo (#567) já explicam parte da diferença.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| P1-FA-01 | atrapalha | **"Minha escola recebe menos por aluno que a rede?" não tem resposta no painel da escola.** O painel da escola não diz a folha por aluno nem a posição da escola entre as da rede; a diretora só descobre no painel da rede, onde a escola aparece como o extremo da lista, sem o porquê. Pedido: no painel da escola da rede municipal, nos anos declarados por escola, a folha por aluno da escola (a mesma conta do bloco da rede), comparada com a mediana das escolas da mesma etapa e, quando houver, do mesmo nível de INSE, com a posição ("a menor de 81") e o que costuma explicar a diferença lado a lado: profissionais da folha por 100 alunos, a carga mais comum e o salário contra os da rede. Aviso: a folha da Secretaria sem escola fica de fora. | EMEB Prof. Zeferino (51171805), 2025: R$ 4.002 por aluno, a menor das 81 escolas de fundamental (mediana R$ 6.922); 1.292 matrículas; carga mais comum 20 h | P1, P2 |

Não é achado: a escola é citada pelo nome como o extremo da rede no painel
público. A folha por escola já é pública (decisão do developer,
2026-11-09), e o nome da escola não é dado pessoal.

## Veredito

**Adotaria** (mantido). O dado que ela precisa para a reunião existe e é
dela, mas está no painel da rede, e sem o porquê; no painel da escola, que
é onde ela olha, a pergunta não tem resposta.

## Encaminhamento

Uma issue (modo autônomo): P1-FA-01 → #622, depois do #621 (usa a mesma conta).

## Andamento

- 2026-11-28: #622 (PR #623) mergeado: P1-FA-01 resolvido. O painel da
  escola diz a folha por aluno (R$ 4.002), a posição (a menor das 81), a
  diferença para a mediana (42% abaixo) e os profissionais por 100 alunos
  (8,4 contra 12,5).
