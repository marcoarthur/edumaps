# Os servidores do Overpass: a busca do entorno com mais de um (#1055)

A busca dos equipamentos no entorno das escolas (e a medida das vias)
consulta a API do Overpass, do OpenStreetMap. Por padrão, um servidor só:
`https://overpass-api.de/api/interpreter`. Em 21 e 22/12/2026 ele ficou
cerca de 19 horas fora do ar, e nenhuma escola teve o entorno novo nesse
tempo (rodada AR, AR-02).

## Como configurar

No Painel de Configuração, em **Integrações → OpenStreetMap (a busca do
entorno)**, a chave `integrations.osm.overpass_urls` recebe os servidores em
ordem, separados por vírgula ou espaço:

```
https://overpass-api.de/api/interpreter, https://overpass.kumi.systems/api/interpreter
```

- Só endereços `https`, sem repetição, até 5. O que não serve é ignorado.
- Vazio (ou nada válido): só o servidor padrão.
- Vale a partir da próxima busca, sem reiniciar nada (a task lê a config a
  cada job).

## Como funciona

1. A busca tenta o primeiro servidor, com as mesmas tentativas e esperas
   de sempre (3 tentativas; 429, 504, 5xx e falha de rede são passageiros).
2. Se todas falharem, passa ao próximo; o log diz
   `Overpass <host> não respondeu; tentando o próximo servidor` e, quando
   um responde, `Overpass respondeu: <host>`.
   Um servidor que responde 200 com a página de erro do Overpass (HTML,
   "runtime error") em vez de JSON também conta como fora do ar; o log diz
   `Overpass <host> respondeu sem JSON: <motivo>`.
3. Um 4xx (exceto 429) é definitivo: o pedido está errado em qualquer
   servidor, e o erro sai na hora.
4. Se todos caírem, a diretora vê a frase de sempre: o serviço de mapas não
   respondeu, a busca anterior continua (#1049).

O cache e o digest das consultas não dependem do servidor: os equipamentos
já buscados não mudam com a troca.

## A política de uso

Cada servidor público tem a sua política. O EduMaps se identifica pelo
User-Agent da aplicação, serializa as chamadas (um lock por host) e espaça
as consultas (`osm_min_interval`). Antes de pôr um servidor na lista,
confira se a política dele permite o volume da instalação; para volume
alto, um servidor próprio é o caminho.

## A medida de 22/12/2026

Na validação, às 00h04 de 23/12, os três servidores testados estavam fora:
`overpass-api.de` com 502, e `overpass.kumi.systems` e
`overpass.private.coffee` com 200 e a página de erro
(`runtime error: open64 … osm3s_osm_base`). A troca de servidor funcionou;
nenhum respondeu. Servidores públicos caem juntos: para depender menos
deles, um servidor próprio.
