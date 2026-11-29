# Nota técnica 302: a proporção do magistério abaixo do piso (#655)

Um PR: #656. Achado QG-08 da décima avaliação da P5 (a seleção das redes de
MT para a fiscalização).

## O problema

Na comparação das redes, "Abaixo do piso" era só o número de profissionais.
A ordenação apontava as redes grandes. Rondonópolis, com 249 de 2.483
(10%), aparecia à frente de Luciara, com 20 de 20 (100%).

## Decisões (do developer)

- **A base:** quem recebeu 3 meses ou mais no ano, a mesma base da
  contagem do piso (`$MESES_MIN_PISO`). Todo o magistério da folha dá de 1%
  a 7% mais gente e mistura quem não entra na conta.
- **Onde:** na comparação (a coluna ordena pela proporção, com o número ao
  lado) e no painel da rede (a frase do piso diz a parte).

## Construção

- `BaseAnalise->salario_rede`: a CTE `vol` soma `n` de
  `analytics.mv_salario_rede_md` com `meses >= 3` (`piso_base`), e a
  proporção vem com uma casa (`abaixo_piso_pct`). Sem piso cadastrado ou com
  a carga fora de horas, as duas ficam vazias, como a contagem.
- A comparação repassa as duas. No front, `textoPiso` escreve "87% · 20
  de 23", e `textoPisoRede` acrescenta a parte à frase do painel.
