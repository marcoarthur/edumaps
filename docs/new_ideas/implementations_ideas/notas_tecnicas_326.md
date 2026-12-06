# Nota técnica 326: a rodada P3 a P6, do dinheiro ao mercado (#770–#773)

Ciclo de 2026-12-03 a 2026-12-06. Fecha a rodada dos seis públicos depois do épico do dinheiro (notas 324 e 325). Os merges foram feitos com o OK do developer.

## O ponto de partida

A rodada de P3 a P6 (`docs/personas/publicos/avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md`) achou quatro perguntas sem resposta na tela:
- quais redes ficaram abaixo dos mínimos (P5);
- de onde vem cada número do dinheiro, e com que método (P4);
- quem ficou sem a merenda federal (P6);
- se o concorrente está ganhando alunos (P3).

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #771 (DR-02) | #774 | **`/fontes` com o dinheiro.** Cinco cartões de terceiros (CGU, PDDE Info, SICONFI da execução e dos mínimos, Amazônia Legal) e três métodos próprios com versão e histórico (`uex-escola-v2`, `execucao-v1`, `minimos-v2`). Um teste prende a versão em uso, o histórico e a citação na ajuda. |
| #770 (DR-01) | #775 | **Os mínimos de todas as redes da UF.** O MDE e o Fundeb 70% declarados num exercício fechado, com a marca `minimos-v2`, a contagem, o filtro "só abaixo ou na margem" e o CSV. O padrão é o último exercício fechado com cobertura (ao menos metade do mais coberto), para que um ano em carga não vire o padrão. |
| #772 (DR-03) | #776 | **A lacuna como regra do servidor,** só para os programas contínuos, e a lista da UF na comparação de redes, por programa. |
| #773 (DR-04) | #777 | **A série das matrículas** numa tabela própria (`clean.censo_matriculas_serie`), a carga do CSV do INEP e a evolução dos concorrentes no mercado. |

## Decisões

- **Uma seção, não colunas.** A tabela da comparação só tem as redes com a folha do SIOPE. A pergunta "quais das 645" pedia todas as redes, como já fazia o repasse federal.
- **Lacuna só onde ela significa algo.** Em programas de obra ou convênio (Proinfância, infraestrutura), faltar um ano é o normal. Contá-los punha "suspensão pelo FNDE" onde não havia. Com a lista de SP na mão, eram 17 de 83.
- **Os anos da UF como referência.** A regra por município não via o ano em que o município não tinha registro nenhum.
- **Tabela própria para a série.** São 410 lugares que leem `clean.censo_matriculas` supondo uma edição só. Pôr outras edições nela somaria anos sem aviso.
- **Sem percentual de base pequena** (menos de 30 alunos) e sem +100% para a escola nova.
- **A verificação TLS fica ligada.** O servidor do INEP não manda o certificado intermediário. Em vez de `-k`, o download usou o intermediário oficial que o próprio certificado indica.

## Resultados

- **SP 2024:** 401 de 645 redes declararam o MDE; 25 ficaram abaixo e 50 na margem (no MDE sozinho, 23 e 46, como na rodada).
- **Dado estranho:** Jambeiro declarou −2,72% de MDE.
- **SP:** 65 programas contínuos sem registro (PNATE 2024 em 60 municípios, PNAE 2024 em 5). No país, o PNATE de 2024 chegou a 5.114 municípios, contra cerca de 5.300 nos outros anos. É dado, não carga.
- **Censo:** 2023 com 47,3 mi de matrículas, 2024 com 47,1 mi e 2025 com 46,0 mi.
- **Mercado de São José dos Campos:** o Poliedro cresceu 29,4% de 2023 a 2025.
- **Main combinado:** backend PASS; vitest com 186 arquivos e 1.700 testes.

## O que deu errado e foi corrigido

- **Link absoluto na ajuda:** o CI do #774 barrou o `/fontes`, porque o exportador da ajuda exige links relativos.
- **Conflito entre #775 e #776:** os dois mexiam no mesmo trecho de `Redes.pm` e da ajuda. A resolução foi feita no branch, com os testes das duas mudanças juntas.
- **A ordem dos municípios:** a lista das lacunas punha "Águas da Prata" no fim (ordenação sem acento). Agora ordena na tela com a regra do português.
- **Memória:** três vigias antigos em segundo plano e o banco de testes caíram por falta de memória durante a espera do limite de uso. O banco foi recriado.

## Pendências

- **O deploy no LXC**, com a change nova e a carga do Censo de 2023 e 2024, está no roteiro.
- **A complementação do Fundeb de Taubaté** em 2025 (só de janeiro a abril) fica como pergunta para uma rodada futura, se a fonte permitir separar VAAF, VAAT e VAAR.
