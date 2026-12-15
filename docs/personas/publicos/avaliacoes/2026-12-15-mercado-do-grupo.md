# Avaliação: o mercado do grupo, de 2026-12-15

Rodada no modo autônomo (o developer pediu "siga no modo autônomo pelas próximas 3h"). A P3 estava sem rodada desde 09/12. A pergunta: **o mantenedor de um grupo leva o mercado de cada unidade para a reunião da diretoria, e o mercado separa as suas unidades das concorrentes?**

- **Avaliou:** P3 (o mantenedor).
- **Não se aplica:** P1, P2, P4, P5 e P6, porque o mercado em volta é a pergunta da rede privada.
- **Material:**
  - o mercado em volta da escola (`/api/school/:inep/mercado`, a tela do mercado);
  - o Censo Escolar 2025 na base local (`clean.censo_escolas`, o CNPJ da mantenedora).
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições

**1. Os grupos privados (escolas privadas em funcionamento, pelo CNPJ da mantenedora).**

| Unidades por CNPJ | Grupos | Escolas |
|---|---|---|
| 1 | 32.078 | 32.078 |
| 2 a 3 | 1.379 | 3.064 |
| 4 a 10 | 404 | 2.272 |
| 11 ou mais | 77 | 5.040 |

**2. O CNPJ fictício.**

- 3.346 escolas privadas declaram a mantenedora `99999999999999`, em 594 municípios. É o maior "grupo" da tabela.
- Das 2.326 com coordenada, 1.942 têm outra com o mesmo CNPJ a até 2 km, e 1.603 a até 1 km.
- O mercado em volta liga as unidades pelo CNPJ (#636), e esse CNPJ não é excluído.
- **Na API**, uma escola de Santo André (INEP 35133735) a 1 km tem 30 escolas no raio. Destas, 22 aparecem como "da mesma mantenedora" (fora dos concorrentes) e só 3 como concorrentes.
- Nenhum outro CNPJ de dígitos repetidos ou de tamanho errado aparece em 2025.

**3. Levar o raio à diretoria.** A tela do mercado não tem CSV nem impressão. Cada unidade do grupo é uma página: um grupo de 100 unidades são 100 páginas.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| PV-01 | **impede** | **O CNPJ fictício faz das concorrentes "a mesma mantenedora".** Para quase 2 mil escolas privadas, o mercado tira do concorrente quem não é do grupo. A resposta à pergunta central da P3 sai errada. | Medição 2. | P3 |

**Não é achado; é decisão do developer (a camada paga, §7.2 do plano):**

- **A exportação do raio** (CSV, relatório para a diretoria). O plano a lista como candidata à camada paga; abrir de graça é decisão de negócio.
- **O painel do grupo** (todas as unidades num lugar só). Também é candidato à camada paga. A medição 1 dá o tamanho: 481 grupos com 4 unidades ou mais (7.312 escolas).

## O que funciona

- As unidades do grupo ficam à parte dos concorrentes, com a forma distinta no mapa e a nota de que o vínculo é pelo CNPJ declarado (#636). O defeito é só o CNPJ fictício.

## Vereditos

| Persona | Veredito |
|---|---|
| P3 | adotaria em piloto (mantido), **com a condição do PV-01** |
| P1, P2, P4, P5, P6 | não se aplica |

## Encaminhamento (modo autônomo, decisão recomendada)

1. **PV-01 vira issue e correção (#909):** um CNPJ inválido (dígitos verificadores) ou de dígitos repetidos não liga unidades; a escola fica como concorrente, e a nota diz isso.
2. **A exportação do raio e o painel do grupo** vão ao developer como decisão da camada paga, sem issue.
