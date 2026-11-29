# Reavaliação: P5 audita as creches conveniadas de Cuiabá (2026-11-29)

Sétima rodada da P5 (órgãos de controle e conselhos), a pedido do
developer, **só registro** (o posicionamento segue em aberto). A anterior
(2026-11-27, o painel da rede no conselho do Fundeb) teve o veredito **não
adotaria** (registro; mais perto), com QG-01 → #618 (#620) e QG-02 → #619
(#621) entregues. Desde então: a folha por aluno na escola e na rede, com a
lista, as fontes e o custo do reforço (#622, #624, #625, #628), a folha e o
IDEB (#627, #631) e o mercado em volta de uma escola e de um ponto, com as
conveniadas marcadas (#429, #634, #641).

- **Avaliou:** só a P5.
- **Material:** a comparação de redes de Cuiabá (`/municipio/compare`), o
  painel da rede pelo município (2025), o mercado em volta de um ponto e a
  base de análise. Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** o auditor do tribunal de contas recebe a
  denúncia de que a prefeitura paga vagas em creches conveniadas sem
  critério; a matrícula conveniada de educação infantil conta no Fundeb do
  município. Perguntas: quais são as conveniadas, onde estão, quantas
  matrículas cada uma tem e se ficam onde faltam vagas públicas.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **A comparação de redes:** "Na rede privada, 1.284 matrículas em creche e
   533 na pré-escola estão em 21 escolas conveniadas com a prefeitura.
   Somadas às da rede municipal, dão o máximo da oferta pública". A taxa de
   atendimento com as conveniadas (teto): creche 38,1%, pré-escola 70,0%.
   Responde "quanto"; não diz **quais**.
2. **Quais e onde:** a tela não lista as conveniadas. No mercado em volta de
   um ponto, elas aparecem como pontos verde-água, mas só as da área
   visível e só as que têm coordenada; para montar a lista, ele baixa a base
   de análise e filtra a parceria numa planilha. Ali descobre que as
   conveniadas com a prefeitura são 20 (a tela diz 21), que só 17 têm
   matrícula de creche ou pré-escola e que 6 delas não têm coordenada no
   Censo (não aparecem em nenhum mapa).
3. **Onde faltam vagas:** para saber se as conveniadas ficam onde faltam
   vagas públicas, cruzaria a lista com o mapa das crianças de 0 a 4 anos
   por setor, ponto a ponto.
4. **O painel da rede (2025):** a parte do Fundeb com a ressalva dos meses
   pela metade e a folha por aluno pelo INSE sustentam a conferência da
   folha; a comparação com municípios semelhantes segue sem folha
   carregada fora de Cuiabá em MT (cobertura, não tela).

## O que funciona para ele

- A folha da rede e o Fundeb com as ressalvas certas; a folha por aluno pela
  necessidade, com a lista e as fontes; o link estável com o ano.
- O "quanto" das conveniadas, com o aviso de que o Censo marca a escola, não
  a vaga.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-03 | atrapalha | **"Quais creches conveniadas a prefeitura mantém, e onde?" não tem resposta na tela.** A comparação de redes diz quantas matrículas há nas conveniadas, mas não quais escolas são, onde ficam nem quanto cada uma atende; a lista só sai da base de análise numa planilha, e as conveniadas sem coordenada não aparecem em mapa nenhum. Pedido: na comparação de redes (ou no painel da rede municipal), a lista das escolas privadas conveniadas com a prefeitura (esfera municipal ou estadual e municipal): o nome, o bairro, as matrículas de creche e de pré-escola, a categoria, a marca de sem coordenada e o link para o mercado em volta de cada uma; e a frase do total contando só as que têm matrícula de educação infantil (hoje "21 escolas" para 17 com creche ou pré-escola). Aviso: o Censo marca a escola, não a vaga, e não diz o valor do convênio. | Cuiabá: 20 conveniadas com a prefeitura, 17 com creche ou pré-escola (1.284 e 533 matrículas), 6 sem coordenada; a tela diz "21 escolas" e não lista nenhuma | P5, P2, P6 |

Não é achado (cobertura): comparar o gasto com municípios semelhantes pede
folha de outros municípios de MT; é carga, não tela.

## Veredito

**Não adotaria** (registro; mantido, mais perto). A conferência da folha
e do Fundeb, que foi a matriz das últimas rodadas, se sustenta na tela; a
auditoria dos convênios de educação infantil, que é a próxima pergunta, só
tem o total. A decisão de posicionamento (vender ao fiscal, ao fiscalizado
ou aos dois) continua o que separa a P5 de "adotaria".

## Encaminhamento

Uma issue: QG-03 → #643.

## Andamento

- 2026-11-29: #643 (PR #644) mergeado: QG-03 resolvido. A comparação de
  redes lista as 17 conveniadas com a prefeitura que têm creche ou
  pré-escola (bairro, esfera, categoria, matrículas, sem coordenada, mercado
  em volta), e a nota passa a contar as mesmas 17.
