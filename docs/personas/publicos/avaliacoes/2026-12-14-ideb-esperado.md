# Avaliação: o IDEB e o esperado pelo contexto (revisão da D5), de 2026-12-14

Rodada em modo autônomo, pedida pelo developer como "nova rodada de curadoria". O tema é a revisão prevista na D5 (2026-12-12): a página `/rede/ideb-esperado` (#697, PR #884, nota 343) fica só com a conta de rede, e a publicação seria revista depois de uma rodada da P1 e da P2.

- **Avaliaram:** P1 e P2, como pede a D5, e P4, pelo método.
- **Não se aplica:**
  - P3: o mantenedor não tem a página, e a rede privada tem IDEB em poucas escolas;
  - P5 e P6: a página não é pública (D5). A posição deles sobre a publicação está em "Decisão da D5", abaixo.
- **Material:**
  - a página da rede (os dados de demonstração e a base local);
  - a ajuda `docs/ajuda/rede/ideb-esperado.md` e o método `docs/analises/ideb-esperado.md`;
  - a spec `docs/specs/2026-12-01-contexto-do-ideb.md` (RF-006);
  - duas medições na base local, feitas para esta rodada (abaixo).
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições na base local (2026-12-14)

As medições usam um modelo só com o INSE (sem a localização), por UF, etapa e ano, nas redes municipais de SP e da BA. O resultado é próximo do `ideb-esperado-v1`, mas não é o mesmo número da tela.

**1. A faixa de uma edição muda na edição seguinte.**

| UF | Etapa | Escolas nas duas edições | Correlação da diferença (2019 → 2023) | Abaixo em 2023 | Também abaixo em 2019 |
|---|---|---|---|---|---|
| SP | anos iniciais | 4.013 | 0,54 | 609 | 227 (37%) |
| SP | anos finais | 1.106 | 0,51 | 164 | 59 (36%) |
| BA | anos iniciais | 2.789 | 0,62 | 365 | 169 (46%) |
| BA | anos finais | 1.600 | 0,53 | 216 | 70 (32%) |

Contra 2021, a correlação cai para 0,43 a 0,57; 2021 é a edição da pandemia, com a aprovação atípica. Mais da metade das escolas "abaixo" de 2023 não estava abaixo na edição anterior. Isso confirma, no IDEB, o que Kane e Staiger (2002) mostraram para as medidas de escola: num ano só, boa parte da variação é ruído de amostra e de coorte, e a escola só deve ser lida pela persistência.

**2. "Abaixo do esperado" quer dizer coisas diferentes de uma UF para outra.**

| UF | Etapa | Abaixo em 2023 | Destas, o fluxo tira 0,3 ponto ou mais |
|---|---|---|---|
| BA | anos iniciais | 506 | 420 (83%) |
| BA | anos finais | 320 | 303 (95%) |
| SP | anos iniciais | 697 | 97 (14%) |
| SP | anos finais | 196 | 60 (31%) |

Na BA, quase toda escola abaixo do esperado perde pela reprovação. Em SP, a maioria perde no aprendizado. A política da rede é outra em cada caso.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| IE-01 | atrapalha | **A escola abaixo do esperado perde por aprendizado ou por fluxo?** A tabela da rede dá a faixa, mas não diz onde a escola perde. O secretário precisa abrir o painel de cada escola para saber se a política é de recuperação da aprendizagem ou de correção de fluxo. | Medição 2: na BA, 83% a 95% das escolas abaixo perdem 0,3 ponto ou mais pelo fluxo; em SP, 14% a 31%. A leitura do caso (`ideb-decomposto-v1`) já existe no painel da escola. | P2, P1 |
| IE-02 | atrapalha | **A escola está abaixo há quanto tempo?** A faixa é de uma edição só. Uma escola abaixo uma vez e uma abaixo em três edições aparecem iguais, e a rede pode cobrar a escola por ruído. | Medição 1: de 32% a 46% das escolas abaixo em 2023 também estavam abaixo em 2019; a correlação da diferença entre edições fica entre 0,43 e 0,62. Literatura: Kane e Staiger (2002). | P2, P1, P4 |
| IE-03 | atrapalha | **A diretora não vê a posição da própria escola.** A página é só da conta de rede (D5). A diretora pode ser cobrada pela faixa sem tê-la visto, nem os avisos que a acompanham. | A ajuda diz "Para quem: a secretaria". O painel do gestor da escola não tem o bloco. A P1 pede ver a própria escola, com os mesmos avisos e a série (IE-02), e não a lista das outras. | P1 |

**Não é achado:**

- **A rede como um todo, contra o esperado** (P2). A contagem por faixa já responde ("26 dentro, 1 acima, 19 abaixo" em Taubaté, anos iniciais). Uma média da diferença na rede não muda a decisão.
- **Mais variáveis no modelo** (P4). A nota 343 mediu que o território não acrescenta ao INSE. A distorção idade-série depende da #698 (download).
- **A ordem alfabética** (P2). É de propósito (não ordenar pela diferença). Com o IE-01 e o IE-02, a rede filtra pelo caso e pela persistência, e não precisa de ranking.

## O que funciona

- **P2:** a frase por etapa, com o R² e o erro, e o aviso quando o R² é baixo (BA, anos finais: 0,09).
- **P1:** o aviso "a diferença não é efeito da escola" está na tela, e a lista nunca é um ranking.
- **P4:** o método é versionado (`ideb-esperado-v1`) e diz por que o território saiu.

## Vereditos

| Persona | Veredito |
|---|---|
| P1 | adotaria (mantido); quer ver a própria escola (IE-03) antes de a rede usar a faixa |
| P2 | adotaria em piloto (mantido); o IE-01 e o IE-02 fazem a página virar decisão |
| P3 | não se aplica |
| P4 | adotaria (mantido); a persistência (IE-02) é o que a literatura pede |
| P5 | não se aplica (página não pública) |
| P6 | não se aplica (página não pública) |

## Decisão da D5 (modo autônomo, recomendação adotada; confirmada pelo developer em 2026-12-15)

A rodada não recomenda publicar. A P1 e a P2 concordam: com mais da metade das escolas "abaixo" mudando de faixa de uma edição para a outra, publicar a faixa por escola expõe a escola a uma leitura de ruído. A P6 queria a pauta, mas a P4 lembra que uma lista pública vira ranking.

**Recomendação adotada (2026-12-14):**
- a página **continua sem publicação**;
- a **própria escola** (a conta de gestor da escola) passa a ver a sua faixa, com a série e os avisos (IE-03);
- a publicação volta a ser discutida só depois do piloto da P2, com a persistência na tela.

## Encaminhamento (modo autônomo: issues abertas a pedido do developer: #889, #890, #891)

**Próximo ciclo: "o esperado pelo contexto, com o caso e a persistência"**, no épico #689, uma PR para as três:

1. **IE-01 (#889):** a coluna "Onde perde" (aprendizado, fluxo ou os dois) na tabela da rede, e a contagem das escolas abaixo por caso.
2. **IE-02 (#890):** a faixa nas edições anteriores (2019 e 2021), com o modelo de cada edição, e a marca "abaixo nas três" ou "abaixo só nesta"; o aviso da edição de 2021 (pandemia).
3. **IE-03 (#891):** o bloco da própria escola para o gestor da escola, com a faixa, a série e os avisos; nada das outras escolas.

**Fica no backlog:** #698 (distorção idade-série; exige download).

## Referência

KANE, Thomas J.; STAIGER, Douglas O. The promise and pitfalls of using imprecise school accountability measures. *Journal of Economic Perspectives*, v. 16, n. 4, p. 91–114, 2002.
