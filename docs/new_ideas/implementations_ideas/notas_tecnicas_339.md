# Nota técnica 339: o acervo das destinações e o que a norma permite (#857, #858)

Ciclo de 2026-12-11, depois da nota 338. Dois PRs, cada merge com o OK do developer, fecham as peças pendentes do assessor do gestor (épico #854): o acervo das normas das destinações mais recebidas (AS-10) e, sobre ele, o que a norma permite em cada aponte (peça 3, AS-11).

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #857 | #863 (713ba8af) | **O acervo `normas-pdde-v3`**: a Res. 16/2024 (Escola e Comunidade), a 17/2024 (PDDE Equidade de 2024 e 2025) e a 8/2026 (o Equidade a partir de 2026, que revoga a 17/2024), com a marca de base curada.<br>A Educação Conectada fica declarada sem norma própria do FNDE.<br>O campo `ruido:` do manifesto.<br>O conjunto `avaliacao-diretrizes-v3` (64 ações). |
| #858 | #864 (c4d07959) | **"O que a norma permite"** em cada aponte de dinheiro do PDDE: os trechos de base das normas das destinações que a escola recebeu, com o link oficial.<br>A vedação já consultada para uma necessidade.<br>O gate `avaliacao-assessor-normas-v1`; a versão `assessor-v2`. |

## Decisões

- **Cada download com o OK do developer (#857).** A busca e a leitura das páginas HTML do FNDE e do MEC vieram antes, sem baixar PDF: o inventário foi ao developer com o link de cada resolução, e só as três autorizadas foram baixadas. A carga rodou com esses mesmos arquivos (`pdf_dir`), sem baixar de novo.
- **Declarar a lacuna em vez de buscar outra fonte.** A Educação Conectada não tem resolução do FNDE: o critério sai em portaria anual da SEB/MEC, e o gasto segue a 15/2021. O acervo diz isso, e a tela também. Ficam declaradas, sem link oficial localizado, a 5/2025 (o ciclo 2025 do Escola e Comunidade) e a atualização de 2025 do Equidade. O Cantinho segue recusado, porque o PDF oficial é a página do DOU em colunas.
- **O ruído pela linha inteira.** O PDF do gov.br da 8/2026 traz, na margem, o recorte de um aviso em linhas soltas ("Con", "Conte", "acessí"), que vazava para quatro trechos. O manifesto lista as linhas exatas, e só a linha inteira igual sai; a palavra no meio do texto fica.
- **O gate das diretrizes segue sem erro grave.** Com as destinações novas, foram 0 erros graves em 34 vedações. As 2 vedações falsas (a contratação de mão de obra, que a norma permite, lida como "gastos com pessoal" pela checagem) ficam do lado conservador. O conjunto da v2 não mudou dentro da v3.
- **"O que a norma permite" sem modelo de linguagem (#858).** O aponte abre a cada visita ao painel e vai ao resumo das 07:00 de todos os gestores; uma chamada ao modelo por aponte seria lenta e cara. A peça usa a marca `base`, curada à mão no manifesto, e só faz SQL. O "erro grave" desta peça seria mostrar um trecho de vedação como base, e isso é impossível por construção: o banco recusa o trecho que é base e vedação ao mesmo tempo (`norma_trecho_base_ou_vedacao`), e o gate confere o acervo inteiro.
- **A própria antes da geral.** A norma própria do programa (a 16/2024) aparece sozinha: a regra geral do PDDE não diz o que o Projeto de Formação paga. Sem norma própria, aparecem os artigos da regra geral, e o aponte avisa. A norma própria que é a regra geral (a 15/2021 do PDDE Básico) traz as outras gerais (a 6/2023, que vale para toda conta do PDDE); sem isso, a Educação Conectada mostraria a 6/2023 e o Básico não.
- **A consulta da escola vale mais que o trecho genérico.** Se a escola já consultou as normas para a necessidade e a consulta apontou vedação, o aponte diz para não usar o PDDE nela. É o único lugar onde o modelo de linguagem entra, e pela consulta que a escola já fez (#840), com o gate dela.
- **Nunca "compre X".** O texto diz o que a norma permite, com o dispositivo e o link, e que não é parecer.

## Validação

- #857: `t/05-tasks/normas_pdde.t` (o manifesto v3 e o ruído) e `t/02-models/diretrizes_avaliacao.t` (a v2 igual dentro da v3). Carga local: 257 trechos e os embeddings. Relatório `docs/analises/diretrizes-avaliacao-v3.md`.
- #858: `t/02-models/assessor_normas.t` (INEP 60858001, normas de teste em 2097) e `AssessorCard.test.js`. Gate: zero vedação, cobertura de 12 em 12. Relatório `docs/analises/assessor-normas-avaliacao-v1.md`. Validado na tela pelo developer.
- Suítes: Perl 269 arquivos / 2.530 testes; vitest 212 / 1.864; R 2.611. CI verde nos dois PRs.

## Pendências

- O deploy no LXC (a partir de 18/12): rodar `NormasPdde` e `NormasPddeEmbed`; as imagens do backend e do frontend.
- A AS-03 (a infraestrutura do Censo como sinal): só com o OK do developer.
- A versão web do DOU da 22/2023 (o Cantinho): outro download, com o OK.
