# Nota técnica 349: o documento da rede para o conselho (#901, #902, #903)

Ciclo de 2026-12-15, depois da nota 348. Veio da rodada CS (`docs/personas/publicos/avaliacoes/2026-12-15-conselho-no-piloto.md`). Pela decisão do developer, foi feito sem download novo. A PR #904 foi mergeada com o OK do developer.

## O que foi construído

- **O Fundeb inteiro (#901):**
  - `MinimosEducacao->fundeb` entra no retorno de `por_ente`. Por isso chega ao documento, ao dinheiro da rede e à página pública, que usam o mesmo caminho.
  - A receita realizada do DCA (`clean.siconfi_receita`, `tipo_receita='fundeb'`, o snapshot mais recente por coluna), que já existia para a conferência da folha (#611).
  - Sem o DCA, a base calculada do RREO: o valor aplicado na remuneração sobre o percentual, com `calculada: true` e a conta na fonte.
  - A complementação da União vem do DCA ou, sem ele, dos repasses da CGU do ano.
  - Uma frase pronta para citar.
  - O rótulo do repasse passa a "Complementação da União ao Fundeb (parte do Fundeb)".
- **A ordem do conselho (#902):** no documento, os botões "Para acompanhar os planos" e "Para o conselho" (`?para=conselho`).
  - O modo do conselho abre pelo dinheiro e pelas matrículas; a lista dos planos traz só as escolas com plano, e as sem plano ficam numa linha.
  - Sem plano vigente nenhum, a lista vira uma linha nos dois modos (eram 414 linhas em Salvador).
  - Os blocos viraram snippets do Svelte para as duas ordens não duplicarem a marcação.
- **As matrículas (#903):** o `MatriculasEvolucao` da rede entra no documento, pelo mesmo endpoint do painel.

## Decisões

- **O DCA antes do cálculo:** a receita realizada é o número oficial. O cálculo é a contingência, sempre marcado.
- **Nada calculado com o percentual fora do plausível** (a faixa do #778): dividir por um percentual impossível daria um Fundeb impossível.
- **O modo do conselho não esconde os planos:** muda a ordem e resume as escolas sem plano. O modo de sempre continua para quem acompanha os planos.

## Medido

| | Valor |
|---|---|
| Salvador, 2025 | R$ 1.175.065.431,86 (calculado), dos quais R$ 295.810.106,53 de complementação |
| Com o DCA, por exercício | 138–139 municípios |
| Com o percentual do RREO em 2025 | 3.665 de 5.531 |

A rodada FU, feita em seguida, mediu o calculado contra o DCA:

| Exercício | Até 2% de diferença | Mais de 10% |
|---|---|---|
| 2024 | 54 de 68 | 5 |
| 2025 | 25 de 67 | 7 |

## Testes

- `t/04-api/municipio/dinheiro.t`:
  - a base calculada e a complementação da CGU;
  - a receita do DCA, com o snapshot mais recente;
  - o percentual fora do plausível;
  - os rótulos em três testes.
- Vitest: `MinimosLegais` (+2) e `RedeDocumentoPage` (+2: a ordem, a URL, a linha sem plano).
- Suítes: backend com 279 arquivos e 2.736 testes; frontend com 223 arquivos e 1.911 testes; o build passa; CI verde.

## Pendências

- **O cálculo entrou sem subir a versão do método** (`minimos-v3`) e sem a precisão. É o achado FU-02 da rodada FU.
- O LXC depois de 18/12: o backend e o frontend.
