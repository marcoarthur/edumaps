# A conferência do PDDE Info do país (#724, #729)

> Carga local de 2026-12-02: o PDDE Info do FNDE (2023 a 2025, as 27 UFs,
> 619 planilhas, nenhuma falha) e a ligação UEx → escola `uex-escola-v2` do
> país (27 jobs; o de SP levou 1h10).

## 1. A carga

| Ano | Repasses (linhas) | Escolas | UFs |
|---|---|---|---|
| 2023 | 471.556 | 136.516 | 27 |
| 2024 | 467.182 | 136.112 | 27 |
| 2025 | 496.060 | 136.070 | 27 |

**Cobertura frente ao Censo 2025:** receberam PDDE pelo FNDE em 2025
**92,0%** das escolas municipais em funcionamento (98.741 de 107.372) e
**85,8%** das estaduais (25.736 de 29.998).

## 2. CGU × FNDE: o dinheiro bate

| Ano | FNDE, pago às UEx | CGU, ação 0515 | Diferença |
|---|---|---|---|
| 2023 | R$ 1,997 bi | R$ 1,988 bi | +0,5% |
| 2024 | R$ 1,875 bi | R$ 1,880 bi | −0,3% |
| 2025 | R$ 2,093 bi | R$ 2,090 bi | +0,1% |

Pelo CNPJ da UEx:

| Ano | Nas duas fontes | Só no FNDE | Só na CGU |
|---|---|---|---|
| 2023 | 106.621 | 10.241 (R$ 4,4 mi) | 1.197 (R$ 10,5 mi) |
| 2024 | 109.406 | 7.569 (R$ 4,3 mi) | 1.236 (R$ 4,1 mi) |
| 2025 | 110.928 | 6.319 (R$ 2,7 mi) | 1.066 (R$ 5,7 mi) |

As UEx de uma fonte só somam pouco dinheiro. As "só no FNDE" são, em geral,
as que tinham valor devido e quase nada pago no ano.

## 3. A ligação UEx → escola

**Depois da carga, quase tudo chega à escola pelo par oficial do FNDE**
(2025):

| Origem | Escolas | Valor |
|---|---|---|
| FNDE | 118.532 | R$ 2,084 bi (**99,7%** dos R$ 2,090 bi da CGU) |
| Pelo nome, alta | 11 | R$ 0,1 mi |
| Pelo nome, média | 13 | R$ 0,1 mi |
| Confirmada pelo gestor | 2 | — |

**A precisão da ligação pelo nome (`uex-escola-v1`) contra o par oficial,
agora no país todo** (antes, só AC, AL, AM e AP):

| Confiança | Sugestões com par no FNDE | Acerto |
|---|---|---|
| alta | 76.227 | **99,0%** |
| média | 16.942 | **96,3%** |
| baixa | 14.816 | 60,3% |

Os limiares da #714 se confirmam no país inteiro. Deixar a baixa fora do
repasse por escola foi a escolha certa. A ligação pelo nome agora só pesa
onde o FNDE não tem o par.

## 4. São José dos Campos (3549904)

| Ano | CGU (UEx, valor) | FNDE (UEx, escolas, valor) | Ligado às escolas |
|---|---|---|---|
| 2023 | 159 UEx, R$ 3,79 mi | 189 UEx, 195 escolas, R$ 4,16 mi | 158 escolas, R$ 3,78 mi |
| 2024 | 190 UEx, R$ 3,62 mi | 190 UEx, 195 escolas, R$ 3,61 mi | 188 escolas, R$ 3,61 mi |
| 2025 | 190 UEx, R$ 3,49 mi | 190 UEx, 196 escolas, R$ 3,49 mi | 189 escolas, R$ 3,49 mi |

Em 2024 e 2025, as três contas batem. **Em 2023, a CGU tem 30 UEx a menos
que o FNDE** (R$ 0,37 mi), e o repasse por escola daquele ano fica abaixo do
pago pelo FNDE. O repasse por escola parte da CGU (o dinheiro que saiu, mês a
mês) e usa o FNDE só para ligar.

## 5. O que fica

- **O tempo da ligação:** a de SP levou 1h10 (645 municípios). A causa: cada
  município refazia a ligação efetiva e os pesos do FNDE do país inteiro.
  Corrigido na #755 (Taubaté: de 8,1 s para 0,44 s, com a saída idêntica). A
  capital ainda leva cerca de 90 s, por causa da comparação de nomes (2.507
  UEx contra as escolas).
- **O repasse por escola continua partindo da CGU.** Onde a CGU não tem a UEx
  e o FNDE tem (SJC em 2023), o pago do FNDE não aparece na escola.
- **O vigia de jobs da conferência** encerrou cedo, porque a janela de 3 h
  deixou o job de SP de fora. Corrigido na hora, com um vigia pelo id do job
  (lição operacional, não do produto).
