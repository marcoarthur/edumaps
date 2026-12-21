# Plano: a conferência do Censo (#1030)

Da rodada OP ([avaliação](../personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md), OP-04).

**As perguntas:**
- "o Censo deste ano vai sair certo?" (P1, a diretora, antes de abrir o Educacenso);
- "quais escolas da rede mudaram muito no Censo?" (P2, a secretaria).

**A regra:**
- a tela mostra o que o INEP **publicou**;
- não escreve nem pré-preenche o Educacenso;
- não recebe correção da rede (condição da P5).

A conferência compara o último Censo publicado (hoje, 2025) com o anterior (2024). Quando o INEP publicar o de 2026, a comparação anda um ano.

## Por que importa

O Censo Escolar é a base da distribuição do Fundeb e do PDDE e entra no IDEB. Uma matrícula que não foi declarada é dinheiro que não chega no ano seguinte. Não há promessa de resultado: a folha **ajuda a conferir**. Quem declara é a escola.

## O que a base tem (inventário de 21/12, LXC)

| Dado | 2023 | 2024 | 2025 |
|---|---|---|---|
| Matrículas por etapa (`censo_matriculas_serie`) | sim | sim | sim |
| Infraestrutura, salas, equipamentos (`censo_escolas`) | — | — | sim |
| Docentes (`censo_docentes`) | — | — | sim |
| Turmas | — | — | **não** (não entrou na carga de 2025) |
| Gestão (`censo_gestor`) | — | — | sim |

Os microdados de 2023 e 2024 estão em `raw/censo_escolar/` (baixados com permissão em 03/12). Eles têm a infraestrutura, as salas, os equipamentos, os docentes e as turmas. O arquivo de 2025 **não está no disco**.

A gestão de anos anteriores vem num arquivo à parte, que não está na base. Por isso a folha mostra a gestão de 2025 e leva ao cartão "A gestão da escola no Censo", sem comparação.

## O que se constrói

1. **A série das escolas (migração `censo_escolas_serie`)**:
   - uma linha por escola e edição, com as colunas da conferência: turmas por etapa, docentes, salas utilizadas, computadores para alunos e os itens de infraestrutura (água, energia, esgoto, banheiro e banheiro acessível, cozinha, alimentação, biblioteca ou sala de leitura, laboratórios, quadra, refeitório, internet para alunos, banda larga, acessibilidade);
   - a edição de 2025 é copiada de `censo_escolas` e `censo_docentes` na migração, como fez a série das matrículas (#773);
   - dado público: `GRANT SELECT` ao `edumaps_leitor`.
2. **A carga `CensoEscolasSerie`**: a mesma forma da `CensoMatriculasSerie`. Uma edição por vez, do CSV do INEP, idempotente e registrada em `import_metadata`. Carrega 2024 e 2023 no Docker e no LXC.
3. **O modelo e as rotas**:
   - `GET /api/gestor/:inep/censo`: a folha;
   - `GET /api/rede/censo`: as escolas com mudança forte.
4. **As telas**:
   - `/gestor/censo`, a folha para imprimir:
     - no alto, a frase-resposta ("3 mudanças fortes para conferir");
     - abaixo, as matrículas por etapa, as turmas, os docentes, as salas e os itens de infraestrutura, com o ano anterior ao lado e o aviso na mudança forte;
   - `/rede/censo`, as escolas com mudança forte, com o motivo e o link à escola.
5. **O calendário**: uma fonte nova, a data de referência do próximo Censo (a última quarta-feira de maio). O prazo de envio sai a cada ano em portaria do INEP e não é inventado; a ajuda diz isso.
6. **Documentação**: a ficha, as ajudas da diretora e da rede, e a auditoria de telas com teto.

## Mudança forte

Medido nas matrículas de 2024 e 2025, só nas escolas públicas municipais e estaduais com matrícula (134.125 escolas):

| Queda da matrícula total (e ao menos 10 alunos) | Escolas | % |
|---|---|---|
| 10% ou mais | 23.159 | 17,3% |
| 20% ou mais | 9.112 | 6,8% |
| 30% ou mais | 4.171 | 3,1% |
| Alta de 30% ou mais | 5.977 | 4,5% |

**Proposta:** é mudança forte
- a matrícula total que caiu **20% ou mais** (e ao menos 10 alunos);
- a etapa que a escola oferecia e que **zerou**;
- o item de infraestrutura que passou de **"tem" para "não tem"**.

Com 10%, o aviso cobriria uma escola em seis e perderia o sentido. A alta forte aparece na tabela, sem aviso.

## Decisões do developer (21/12/2026)

- **As turmas ficam de fora por ora:** sem baixar o arquivo de 2025. As colunas das turmas entram na série (2023 e 2024 têm), e a comparação aparece quando houver as duas edições.
- **A mudança forte:**
  - a matrícula total que caiu 20% ou mais (e ao menos 10 alunos);
  - a etapa que zerou;
  - o item de infraestrutura que passou de "tem" para "não tem".
