# Nota técnica 372: a conferência do Censo (#1030)

Ciclo de 2026-12-21, depois da nota 371. É a segunda issue do ciclo da
gestão (rodada OP, OP-04). As perguntas são "o Censo deste ano vai sair
certo?" (P1) e "quais escolas da rede mudaram muito no Censo?" (P2). O plano
está em [`docs/design/2026-12-21-conferencia-censo.md`](../../design/2026-12-21-conferencia-censo.md).
PR #1035, mergeado com o OK do developer.

**Decisões do developer (21/12):**
- as turmas ficam de fora por ora, sem baixar o arquivo de 2025;
- mudança forte:
  - a matrícula total que caiu 20% ou mais (e ao menos 10 alunos);
  - a etapa que zerou;
  - o item **essencial** de infraestrutura que sumiu.

## O que foi construído

- **A série das escolas** (`clean.censo_escolas_serie`):
  - **o que guarda:** a infraestrutura, as salas, os computadores para alunos, os docentes e as turmas, por escola e edição;
  - **de onde vem 2025:** copiado de `censo_escolas` e `censo_docentes`;
  - **as edições anteriores:** vêm pela carga `CensoEscolasSerie`, que reaproveita a leitura da série das matrículas (#773). A tabela e as colunas passaram a ser métodos.
  - **onde está carregada:** 2023 e 2024 no Docker local; 2024 no LXC.
- **`EduMaps::Model::ConferenciaCenso`:**
  - a comparação pura, usada pela escola e pela rede;
  - a data de referência (a última quarta-feira de maio) e o próximo Censo.
- **As rotas e as telas:** `/gestor/censo` e `/rede/censo`. No calendário, a data de referência como evento.

## Decisões de design

- **O limiar foi medido, não escolhido no escuro.** Nas 134 mil escolas públicas municipais e estaduais com matrícula, de 2024 para 2025:
  - **a queda da matrícula:** 10% marcaria 17,3%; 20% marca 6,8%; 30%, 3,1%;
  - **os itens de infraestrutura:** com os 16, a regra marcaria 26% das escolas; com os 7 essenciais, 3,7%;
  - **a lista da rede:** fica com 14,8% das escolas.

  O aviso que pega uma escola em quatro perde o sentido.
- **A educação especial não conta para "a etapa zerou".** Ela é a mesma matrícula contada de novo, e zerar pode ser real.
- **Energia, esgoto e acessibilidade** vêm como "inexistente" no Censo. O modelo lê essas colunas ao contrário, para falar sempre em "tem" e "não tem".
- **As edições são globais:** as duas mais recentes da série das escolas. Os testes fixam as edições no modelo e, nas rotas, gravam a escola de teste nas edições que já existem, sem criar ano novo (#943).
- **A impressão abre todas as seções antes do `print()`.** Uma seção recolhida não sairia no papel.
- **Nada de correção nem de escrita no Educacenso** (condição da P5). A nota da página diz quem declara.

## O que se aprendeu

- **A auditoria de telas reaproveita o banco de fixtures** se a porta estiver aberta. Com uma migração nova, é preciso recriá-lo (`db/fixtures/ci_db.sh up`). A primeira rodada deu 500 nas páginas novas por isso, e não por defeito.
- **O teste da carga grava `import_metadata`** com a edição do teste. Depois de rodá-lo no Docker local, é preciso recarregar a edição real para o registro voltar ao certo.

## Números

- **Testes:** conferência 12 subtestes; carga 2. O vitest tem 244 arquivos e 2.039 testes, todos passando. O CI passou de primeira.
- **Rede municipal de SP:** 105 de 1.689 escolas com mudança forte, calculadas em 0,27 s.

## Pendências

- **As turmas:** a comparação aparece quando houver duas edições com elas (a de 2026 ou o arquivo de 2025).
- **A gestão comparada:** precisaria do arquivo do gestor dos anos anteriores.
- **A altura das telas com dados reais:** não foi medida pela auditoria, porque o banco de fixtures não tem Censo.
