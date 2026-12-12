# O IDEB esperado pelo contexto (`ideb-esperado-v1`)

**Versão**: `ideb-esperado-v1` (2026-12-12). Issue #697 (épico #689, RF-006). Código: `EduMaps::Model::IdebEsperado`.

**Acesso:** só a conta de rede (decisão D5 do developer, 2026-12-12). A publicação é revista depois de uma rodada da P1 e da P2.

## O modelo

Regressão linear (MQO) do IDEB observado:

IDEB = a + b·INSE + c·rural

- O ajuste é por **UF, etapa e tipo de rede** (municipal ou estadual), com as escolas da última edição com IDEB.
- O **INSE** é o da escola, na edição mais recente.
- **rural** vale 1 quando a localização no Censo Escolar mais recente é rural.
- Uma variável sem variação na UF sai do ajuste; por exemplo, quando nenhuma escola da etapa é rural.
- A escola sem INSE fica fora do ajuste e da faixa, com o motivo.
- O modelo precisa de 30 escolas na UF.

## Por que só o INSE e a localização

Na base local (2026-12-12), as variáveis do território (renda média do setor, analfabetismo, esgoto inadequado) quase não acrescentam ao INSE, e tiram escolas da amostra:

| SP, anos iniciais, municipal | Escolas no ajuste | R² |
|---|---|---|
| INSE, renda, analfabetismo, esgoto e rural | 2.473 de 4.532 | 0,34 |
| INSE, renda, analfabetismo e rural | 4.052 | 0,33 |
| **INSE e rural** | **4.528** | **0,35** |

O esgoto vem suprimido em muitos setores (BA, anos finais municipais: 407 de 2.095 escolas com o dado). Isso confirma a CX-02 (#707): o território anda junto com o INSE.

## A faixa

- O resíduo é o IDEB observado menos o esperado.
- A faixa é **acima** quando o resíduo passa de +1 erro padrão do modelo (RMSE), **abaixo** quando fica aquém de −1 RMSE, e **dentro do esperado** no resto.
- A lista é alfabética, **nunca ordenada pelo resíduo**.

## O que a tela diz

- O R², o erro e o número de escolas do modelo.
- Com R² abaixo de 0,15, o aviso de que o contexto explica pouco. Exemplos: BA, anos iniciais municipais, R² 0,13; anos finais, R² 0,09.
- Sempre: a diferença não é efeito da escola, porque o modelo não vê o que mais difere entre as escolas. A faixa não é nota nem ordem.

## Exemplos (base local)

- **Taubaté, rede municipal, anos iniciais de 2023:** 26 escolas dentro do esperado, 1 acima e 19 abaixo. O modelo de SP tem 4.528 escolas, R² 0,35 e erro de 0,5.
- **Feira de Santana, rede municipal, anos finais:** 13 escolas dentro e 8 abaixo. O modelo da BA tem R² 0,09, e a tela avisa que a faixa diz pouco.
