---
titulo: Área de influência
modulo: gestor
status: ativo
audiencia: [gestor, comunidade]
relacionadas: [painel, equipamentos-entorno, painel-escola]
---

# Área de influência

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor, comunidade

## Resumo

O gestor vê, no mapa, a **área de influência da sua escola** — o entorno
considerado nas leituras de território da plataforma — já calculado, com um
polígono por raio, a **leitura do entorno** (população e densidade, Censo 2022)
e a legenda de para que serve cada um. No painel da escola, a mesma base
territorial aparece como **isócrona**: o alcance a pé em 15 min e de carro em
45 min.

## Para quem

Gestores escolares que precisam entender **qual território** a plataforma
considera ao ler a escola (equipamentos, uso do solo, queimada, chuva) e que
querem uma leitura comum entre a escola e os órgãos públicos.

## O que o sistema permite

- Sistema pode **exibir a área de influência** da escola em três raios
  documentados, cada um para um grupo de leituras: **500 m** (feições locais,
  equipamentos e vias), **1 km** (uso do solo e densidade) e **2 km** (queimada
  e chuva).
- Sistema pode **desenhar no mapa** a escola e cada anel, com **legenda** que
  liga e desliga cada raio e mostra a **área em km²** de cada um.
- Sistema pode **identificar cada anel no próprio mapa**, com uma cartela sobre
  a borda de cada raio que traz o **raio**, a **leitura do entorno** (população e
  densidade estimadas no entorno, Censo 2022) e a **área em km²**; quando não há
  leitura, mostra "—" — nunca zero.
- Sistema pode **responder quem mora em volta da escola** no raio escolhido
  (começa em 1 km): a frase com a população, a renda média do responsável e a
  parte dos domicílios sem água da rede, e seis números do entorno (renda,
  analfabetismo de 15 anos ou mais, água, esgoto, lixo e banheiro), com o
  aviso quando parte do entorno está sem dado por sigilo do IBGE.
- Sistema pode **desenhar a isócrona** da escola — o alcance a pé em **15 min**
  e de carro em **45 min** — como grades hexagonais no mapa, cada faixa com sua
  cor e um liga/desliga na legenda.
- Sistema pode usar essa mesma área como base das **leituras de território** da
  escola — inclusive o **contexto socioeconômico do entorno** (**instrução,
  renda do responsável e saneamento**: analfabetismo, rendimento médio/mediano do
  responsável e água/esgoto/lixo/banheiro do setor censitário), lido por
  arealização da área de influência e reunido no IVET.
- Sistema pode informar a **proveniência** do dado — de que versão da
  metodologia veio e quando foi calculado.
- Sistema pode distinguir **"área ainda não calculada"** de um entorno vazio:
  quando a escola ainda não teve a área materializada, informa isso, sem
  desenhar um buffer inventado.

## Valor

Dá ao gestor a mesma **base territorial** usada nas análises da plataforma,
tornando concreto e auditável o que significa "o entorno da escola". Ajuda a
interpretar indicadores (por que um valor aparece), a planejar ações no bairro
e a dialogar com a rede e o poder público usando um recorte comum. Ao ser
somente leitura sobre uma camada única e versionada, garante que escola e
plataforma falem do **mesmo** território.

## Limitações conhecidas

- **Só população e densidade por raio.** As leituras de uso do solo,
  queimada, chuva e equipamentos por anel ainda não são calculadas; a tela
  avisa isso na dica do mapa.
- A isócrona aparece no mapa do painel público da escola, não no painel do
  gestor.

## Relacionadas

- [Painel do gestor](painel.md)
- [Equipamentos no entorno](equipamentos-entorno.md)
- [Painel da escola](../analise/painel-escola.md)
