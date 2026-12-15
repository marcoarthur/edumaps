# Nota técnica 350: o Fundeb com versão, precisão, no CSV e entre municípios (#905, #906, #907)

Ciclo de 2026-12-15, depois da nota 349. Veio da rodada FU (`docs/personas/publicos/avaliacoes/2026-12-15-fundeb-na-pauta.md`). Pelo pedido do developer, começou pela #905. A PR #908 foi mergeada com o OK do developer.

## O que a medição mostrou (#905)

Nos municípios com as duas fontes, comparei a base dos 70% declarada no RREO (o valor aplicado sobre o percentual) com a receita realizada do DCA:

| Exercício | Sem complementação: até 2% | Com complementação: municípios | Parte da complementação fora da base (1º quartil / mediana / 3º quartil) |
|---|---|---|---|
| 2024 | 30 de 32 | 36 | 16% / 65% / 92% |
| 2025 | 3 de 3 | 64 | 20% / 63% / 80% |

- Sem complementação, as duas fontes batem. Com ela, a base declarada deixa de fora boa parte da complementação.
- A Lei 14.113 (art. 26) só exclui da base dos 70% o VAAR. Como a parte medida é maior, a causa ficou como hipótese no método.
- **Consequência:** sem o DCA, o número não é o Fundeb inteiro. A #904 dizia "calculado do declarado" como se fosse o total.

## O que foi construído

- **#905:**
  - `minimos-v4`: o histórico, a ajuda e `docs/analises/minimos-fontes.md`, com a tabela acima;
  - `t/02-models/minimos_versao.t` confere a versão no código, no histórico e nos cinco textos que a citam;
  - sem o DCA, a frase passa a "A base dos 70% do Fundeb que o município declarou…", com a complementação do ano e "pode não incluir toda ela";
  - `fundeb_precisao($dbh, $ano)` gera da base, a cada consulta, a frase da precisão do exercício.
- **#907:** no CSV da página pública, as linhas do Fundeb (ou da base declarada, com o método), da complementação com a fonte e da precisão.
- **#906:**
  - `fundeb_redes`: três consultas para a UF inteira (o DCA, o RREO, a CGU), na mesma regra do `fundeb`;
  - entra em `MinimosEducacao->redes` e, por isso, na comparação das redes e na base de análise;
  - na tela, `FundebRedes.svelte`, com a cobertura, a ordem pela complementação por matrícula, a busca, a precisão e o CSV;
  - na base de análise, `fundeb_exercicio`, `fundeb_origem`, `complementacao_uniao` e `parte_uniao_fundeb_pct`.

## Decisões

- **A parte da União no Fundeb só com o DCA:** com a base declarada, a conta (complementação sobre a base) poderia passar de 100%.
- **A comparação entre todas as redes é pela complementação por matrícula** (CGU ou DCA): cobre as redes com repasse e não depende da base declarada.
- **A precisão é recalculada, não fixa:** quando o DCA de mais municípios entrar, o texto muda sozinho.

## Medido

- Bahia, 2025: 417 redes, 380 com a base declarada, 37 sem dado, nenhuma com o DCA, todas com complementação.
- A seção da Bahia leva 0,12 s no modelo.

## Testes

- `minimos_versao.t` (novo);
- `municipio/dinheiro.t`: a frase, a precisão num caso semeado (223%), o CSV;
- `base_analise_dinheiro.t`: a base declarada, o DCA e a parte da União, e o mesmo na comparação. A limpeza apaga o `siconfi_receita` antes da malha, por causa da FK;
- vitest: `FundebRedes.test.js` (3) e `MinimosLegais`;
- suítes: backend com 280 arquivos e 2.751 testes; frontend com 224 arquivos e 1.914 testes; o build passa; CI verde.
  - A falha intermitente de `normas_busca.t` no `-j4` voltou a aparecer. Ela é de antes deste ciclo e passa sozinha.

## Lição

Um número calculado a partir de outro pede, antes de ir à tela, a comparação com a fonte direta onde as duas existem. Aqui ela mudou o nome do número.

## Pendências

- O LXC depois de 18/12: o backend e o frontend.
- A causa da diferença com complementação: conferir o preenchimento do RREO Anexo 14 num município com as duas fontes.
