# Nota técnica 306: o Fundeb estimado acima de 100% volta à declarada (#664)

Um PR: #665. Achado QG-12 da 12ª avaliação da P5 (o papel de trabalho de
Poconé).

## O problema

A parte estimada do Fundeb (#618 no painel, #658 na comparação) supõe, nos
meses estimados, o mês típico da parcela de 70%. Em 4 redes de MT ela
passava de 100% da receita sem que a declarada passasse:

| Rede | Estimada | Declarada |
|---|---|---|
| Porto dos Gaúchos | 122,4% | 98,0% |
| Ribeirão Cascalheira | 108,6% | 92,3% |
| Porto Alegre do Norte | 107,2% | 87,2% |
| Gaúcha do Norte | 106,4% | 88,9% |

A nota da tela (#650) atribuía o excesso a "saldo do ano anterior ou erro de
declaração", quando quem passava de 100% era a estimativa.

## Decisão (do developer)

Vale a declarada. A estimada é descartada, com uma nota própria: os meses
estimados podem ter sido pagos por outra fonte. Limitar a 100% seria outro
número que não foi medido.

## Construção

- `EduMaps::Model::Redes->fundeb_parte($estimada, $declarada)` decide e
  devolve a parte a mostrar e a descartada. Vale para a comparação e para
  o painel (`_folha_fundeb`).
- A nota `acima_100` (#650) fica só para a declarada acima de 100%
  (General Carneiro e São José do Rio Claro). A nova é
  `estimativa_acima_100`.
- Porto dos Gaúchos paga toda a folha pela parcela de 70%: o mês típico do
  Fundeb, aplicado aos meses pela metade, conta como Fundeb o que pode ter
  vindo de outra fonte. Por isso a regra volta à declarada, em vez de
  ajustar a estimativa.
