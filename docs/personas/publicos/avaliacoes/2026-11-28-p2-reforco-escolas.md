# Reavaliação: P2 planeja o reforço das escolas mais vulneráveis (2026-11-28)

Décima rodada da P2 (secretaria municipal), em modo autônomo a pedido do
developer. A anterior (2026-11-27, a porta do painel da rede) teve o
veredito **adotaria, em piloto numa rede**, com QF-01 → #614 (#616) e
QF-02 → #615 (#617) entregues. Desde então, a parte do Fundeb com os meses
pela metade (#618) e a folha por aluno na rede e na escola, com a lista e
as fontes (#619, #622, #624, #625).

- **Avaliou:** só a P2.
- **Material:** o painel da rede de Cuiabá pelo município (2025), com o
  bloco da folha por aluno e a lista das escolas, e o painel de uma escola.
  Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** depois de ver que as escolas de INSE mais
  baixo recebem menos por aluno, levar ao prefeito para a LOA de 2027
  quais escolas reforçar primeiro e quanto custaria levá-las à folha por
  aluno típica da rede.
- ⚠️ Simulação: não substitui um secretário de verdade.

## O que ele fez

1. **O diagnóstico:** o bloco da rede diz que as escolas de INSE nível IV
   recebem R$ 6.523 por aluno (mediana) e as de nível V R$ 7.381; a
   mediana das 81 escolas de fundamental é R$ 6.922.
2. **Quais escolas:** na lista, filtra o INSE nível IV e ordena pela folha
   por aluno: as que ficam abaixo da mediana aparecem no topo, com os
   profissionais por 100 alunos. Ele conta à mão: 14 das 25.
3. **Quanto custa:** a pergunta do prefeito. A tela não faz a conta: para
   levar cada uma dessas escolas à mediana da rede, ele precisaria de
   (mediana − folha por aluno da escola) × matrículas, escola a escola,
   numa planilha. Feita fora da tela: **cerca de R$ 9,0 milhões por ano**
   para as 14 escolas de nível IV; R$ 4,2 mi para as 8 de nível V abaixo da
   mediana; R$ 16,6 mi para as 18 sem INSE.

## O que funciona para ele

- O diagnóstico por nível socioeconômico e a lista filtrável e ordenável,
  com o painel de cada escola.
- A posição de cada escola e os profissionais por aluno, que sugerem onde
  falta gente.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QN-01 | atrapalha | **"Quanto custa levar as escolas mais vulneráveis à folha por aluno típica da rede?" não tem resposta na tela.** O painel mostra o diagnóstico e a lista, mas o custo do reforço (e quais escolas entram nele) só sai de uma planilha. Pedido: no bloco da folha por aluno do painel da rede, uma simulação "levar à mediana da rede": o secretário escolhe os níveis de INSE (padrão: o mais baixo com 3 escolas ou mais) e a etapa; a tela diz quantas escolas ficam abaixo da mediana, quais (marcadas na lista) e quanto somaria por ano levar cada uma à mediana (diferença × matrículas), com o equivalente em profissionais ao salário típico da rede. Avisos: estimativa pela folha declarada, não pelo custo real de contratar (encargos, vagas, concurso); a mediana muda com o reforço; não é a regra do VAAR. | Cuiabá 2025: 14 das 25 escolas de INSE nível IV abaixo da mediana (R$ 6.922); cerca de R$ 9,0 mi por ano para levá-las à mediana | P2, P5, P6 |

## Veredito

**Adotaria, em piloto numa rede** (mantido). O diagnóstico e a lista
respondem "onde"; falta a conta do "quanto", que o prefeito vai pedir.

## Encaminhamento

Uma issue (modo autônomo): QN-01 → #628.

## Andamento

- 2026-11-28: #628 (PR #629) mergeado: QN-01 resolvido. O bloco da folha
  por aluno tem "Quanto custa levar as escolas à mediana da rede" (Cuiabá
  2025: 14 das 25 de INSE nível IV, cerca de R$ 9 milhões por ano, ~124
  profissionais), com as escolas marcadas na lista.
