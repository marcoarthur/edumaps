# A avaliação de "o que a norma permite" (`assessor-v2`, avaliacao-assessor-normas-v1)

Rodada de 2026-12-11, contra o acervo de normas do banco. Gerado por `backend/script/assessor/avaliar_normas.pl`. Sem modelo de linguagem: o resultado é o mesmo a cada rodada com o mesmo acervo.

## O resumo

| Medida | Resultado |
|---|---|
| **Trecho de vedação mostrado como base** (o erro grave) | **0** |
| Casos com todos os trechos esperados (a cobertura) | 12 de 12 |
| O acervo | 31 trechos de base e 17 de vedação |

## Caso a caso

| Caso | Destinações (exercício) | Esperado | Mostrado | Resultado |
|---|---|---|---|---|
| P01 | PDDE / PDDE Basico - 1 Parcela (2025) | res-cd-fnde-15-2021, Art. 4º | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-6-2023, Art. 1º; res-cd-fnde-6-2023, Art. 2º | ok |
| P02 | PDDE / PDDE Basico - Primeira Infancia - P1 (2025) | res-cd-fnde-15-2021, Art. 4º | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-6-2023, Art. 1º; res-cd-fnde-6-2023, Art. 2º | ok |
| P03 | PDDE QUALIDADE / Escola e Comunidade 2025 (2025) | res-cd-fnde-16-2024, Art. 13 | res-cd-fnde-16-2024, Art. 13 | ok |
| P04 | PDDE EQUIDADE / PDDE SRM 2025 (2025) | res-cd-fnde-17-2024, Art. 11; res-cd-fnde-17-2024, Anexo III | res-cd-fnde-17-2024, Art. 11; res-cd-fnde-17-2024, Anexo III | ok |
| P05 | PDDE EQUIDADE / PDDE Diversidades-R. Étnico-Raciais 2025 (2025) | res-cd-fnde-17-2024, Anexo III | res-cd-fnde-17-2024, Art. 11; res-cd-fnde-17-2024, Anexo III | ok |
| P06 | PDDE EQUIDADE / PDDE Água e Campo 2025 (2025) | res-cd-fnde-17-2024, Anexo III | res-cd-fnde-17-2024, Art. 11; res-cd-fnde-17-2024, Anexo III | ok |
| P07 | PDDE EQUIDADE / PDDE Campo 2021 (2025) | res-cd-fnde-17-2024, Anexo III | res-cd-fnde-17-2024, Art. 11; res-cd-fnde-17-2024, Anexo III | ok |
| P08 | PDDE EQUIDADE / PDDE Água e Campo 2026 (2026) | res-cd-fnde-8-2026, Art. 2º; res-cd-fnde-8-2026, Art. 10; res-cd-fnde-8-2026, Anexo III | res-cd-fnde-8-2026, Art. 2º; res-cd-fnde-8-2026, Art. 10; res-cd-fnde-8-2026, Anexo III | ok |
| P09 | PDDE QUALIDADE / Educação Conectada 2025 (2025), só a regra geral | res-cd-fnde-15-2021, Art. 4º | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-6-2023, Art. 1º; res-cd-fnde-6-2023, Art. 2º | ok |
| P10 | PDDE QUALIDADE / Escola das Adolescências 2025 (2025), só a regra geral | res-cd-fnde-15-2021, Art. 4º | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-6-2023, Art. 1º; res-cd-fnde-6-2023, Art. 2º | ok |
| P11 | PDDE QUALIDADE / Toda Matemática 2026 (2026) | res-cd-fnde-24-2025, Art. 5º; res-cd-fnde-24-2025, Art. 7º | res-cd-fnde-24-2025, Art. 5º; res-cd-fnde-24-2025, Art. 7º | ok |
| P12 | PDDE / PDDE Basico - 1 Parcela; PDDE QUALIDADE / Escola e Comunidade 2025; PDDE QUALIDADE / Educação Conectada 2025 (2025), só a regra geral | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-16-2024, Art. 13 | res-cd-fnde-15-2021, Art. 4º; res-cd-fnde-16-2024, Art. 13; res-cd-fnde-6-2023, Art. 1º; res-cd-fnde-6-2023, Art. 2º | ok |

O gate (#858): zero trecho de vedação mostrado. A marca `base` é curada à mão no manifesto `data_pipeline/normas/pdde.yml` e exclui a vedação na carga.
