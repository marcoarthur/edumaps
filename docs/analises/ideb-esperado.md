# O IDEB esperado pelo contexto (`ideb-esperado-v2`)

**Versão**: `ideb-esperado-v2` (2026-12-14; a v1 é de 2026-12-12). Issues #697, #889, #890 e #891 (épico #689, RF-006). Código: `EduMaps::Model::IdebEsperado`.

| Versão | Data | O que mudou |
|---|---|---|
| `ideb-esperado-v2` | 2026-12-14 | Onde a escola perde (IE-01), a faixa nas duas edições anteriores e a persistência (IE-02), a própria escola vê a sua faixa (IE-03). O modelo de cada edição é o mesmo da v1. |
| `ideb-esperado-v1` | 2026-12-12 | O modelo, a faixa e a página da rede. |

**Acesso:** a conta de rede (as escolas da rede) e a conta da escola (só a própria escola). A D5 (2026-12-12) foi revista na rodada IE (2026-12-14, `docs/personas/publicos/avaliacoes/2026-12-14-ideb-esperado.md`): sem publicação; a escola vê a própria faixa; a publicação volta a ser discutida depois do piloto da P2.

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

## Onde a escola perde (IE-01)

Para a escola com faixa, o caso do `ideb-decomposto-v1` (`docs/analises/ideb-decomposto.md`): **fluxo** quando a reprovação e o abandono tiram 0,3 ponto ou mais (N × (1 − P)); **os dois** quando, além disso, a nota fica abaixo da mediana das escolas da rede no município (com 3 escolas ou mais); **aprendizado** no resto. A frase da etapa conta as escolas abaixo do esperado por caso.

Na base local (2023, redes municipais), das escolas abaixo do esperado, o fluxo tira 0,3 ponto ou mais em 83% (BA, anos iniciais), 95% (BA, anos finais), 14% (SP, anos iniciais) e 31% (SP, anos finais).

## A persistência (IE-02)

- A faixa é calculada também nas duas edições anteriores (de 2 em 2 anos), cada uma com o modelo **daquela edição** (as mesmas regras e o mesmo mínimo de escolas). O INSE e a localização são os mais recentes da escola.
- A escola ganha "abaixo nas N edições", "abaixo só nesta edição" ou "abaixo em V de N edições". "Dentro" nunca é marca.
- A frase da etapa conta as escolas abaixo em todas as edições com o modelo.
- Quando 2021 está entre as edições, a tela avisa: foi a edição da pandemia, com a aprovação atípica.

**Por quê:** a faixa de uma edição só é ruidosa. Na base local (modelo só com o INSE, redes municipais), a correlação da diferença entre 2019 e 2023 fica entre 0,51 e 0,62, e só 32% a 46% das escolas abaixo em 2023 também estavam abaixo em 2019. Kane e Staiger (2002) mostraram o mesmo para as medidas de escola nos Estados Unidos: num ano só, boa parte da variação é ruído de amostra e de coorte.

## O que a tela diz

- O R², o erro e o número de escolas do modelo.
- Com R² abaixo de 0,15, o aviso de que o contexto explica pouco. Exemplos: BA, anos iniciais municipais, R² 0,13; anos finais, R² 0,09.
- Sempre: a diferença não é efeito da escola, porque o modelo não vê o que mais difere entre as escolas. A faixa não é nota nem ordem.

## Exemplos (base local)

- **Taubaté, rede municipal, anos iniciais de 2023:** 26 escolas dentro do esperado, 1 acima e 19 abaixo. O modelo de SP tem 4.528 escolas, R² 0,35 e erro de 0,5.
- **Feira de Santana, rede municipal, anos finais:** 13 escolas dentro e 8 abaixo. O modelo da BA tem R² 0,09, e a tela avisa que a faixa diz pouco.

## Referência

KANE, Thomas J.; STAIGER, Douglas O. The promise and pitfalls of using imprecise school accountability measures. *Journal of Economic Perspectives*, v. 16, n. 4, p. 91–114, 2002.
