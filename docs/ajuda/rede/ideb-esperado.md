---
titulo: "O IDEB das escolas e o esperado pelo contexto"
publico: [rede]
modulo: gestor
nivel: intermediario
status: ativo
relacionadas: [acompanhar-planos-da-rede, primeiros-passos]
funcionalidade: ../../funcionalidades/analise/contexto-do-ideb.md
ultima_revisao: 2026-12-14
---

# O IDEB das escolas e o esperado pelo contexto

> **Para quem:** a secretaria, com a conta de rede. A página não é pública
> (decisão de 2026-12-12, mantida em 2026-12-14 depois de ouvir diretoras e
> secretarias). Cada escola vê a própria faixa no Painel do Gestor.

## Em 30 segundos

Escolas que atendem alunos de nível socioeconômico mais alto costumam ter
IDEB mais alto. A página estima, para cada escola da rede, o IDEB que escolas
com alunos de INSE parecido e na mesma localização (urbana ou rural) costumam
ter na UF, e mostra se a escola está **dentro**, **acima** ou **abaixo**
disso.

## Passo a passo

1. Entre com a conta de rede e abra **Rede → IDEB e o esperado pelo
   contexto** (`/rede/ideb-esperado`).
2. Para cada etapa, leia a frase: quantas escolas estão dentro, acima e
   abaixo do esperado, e quanto o modelo explica (R²).
3. Leia a frase das escolas abaixo do esperado: **onde elas perdem** o IDEB
   (no aprendizado, no fluxo ou nos dois) e quantas estão abaixo **em todas
   as edições** com o modelo.
4. A tabela traz, em **ordem alfabética**: o IDEB, o esperado, a diferença,
   a faixa, **onde perde** e **nas edições** (a faixa em até três edições;
   passe o mouse para ver cada uma). A escola sem o INSE fica sem faixa, com
   o motivo.
5. Clique na escola para abrir o painel dela, com "onde o IDEB perde"
   (aprendizado ou fluxo).

## Como ler sem errar

- **A diferença não é efeito da escola.** O modelo só vê o INSE dos alunos
  e a localização. Tudo o que mais difere entre as escolas fica na
  diferença: a gestão, mas também o que a base não mede.
- **A faixa não é nota nem ordem.** "Acima" e "abaixo" valem quando a
  diferença passa do erro do modelo (cerca de 0,4 a 0,9 ponto, conforme a
  UF e a etapa). A lista nunca é ordenada pela diferença.
- **Quando o R² é baixo, a faixa diz pouco.** Em algumas UFs o contexto
  explica pouco das diferenças de IDEB (nos anos finais da BA, 9%). A tela
  avisa quando o R² fica abaixo de 0,15.
- **Uma edição só diz pouco.** Na base, só 32% a 46% das escolas abaixo do
  esperado em 2023 também estavam abaixo em 2019. Antes de agir sobre uma
  escola, veja se ela está abaixo nas edições. 2021 foi a edição da
  pandemia, com a aprovação atípica.
- **"Onde perde" muda a política.** Na BA, quase toda escola abaixo do
  esperado perde pelo fluxo; em SP, a maioria perde no aprendizado.
- **O modelo é da UF**, com as escolas da mesma etapa e do mesmo tipo de
  rede (municipal ou estadual), na última edição do IDEB. Com menos de 30
  escolas, não há faixa.

## De onde vem

IDEB e INSE por escola (INEP); a localização vem do Censo Escolar. Método
`ideb-esperado-v2`, em `docs/analises/ideb-esperado.md`.
