# Nota técnica 383: os servidores do Overpass em ordem (#1055)

Ciclo de 2026-12-22/23, depois da nota 382. Achado AR-02 (P1, "atrapalha")
da rodada AR: a busca do entorno ficou ~19 h fora do ar em 21–22/12, porque
dependia de um único servidor público. PR #1058, mergeado com o OK do
developer.

## O que foi construído

- **`EduMaps::Services::OSM`:**
  - `overpass_urls`, os servidores em ordem; sem a lista, o `overpass_url` de sempre;
  - cada servidor recebe as tentativas com backoff de antes (`_request_servidor`); quando todas falham por motivo passageiro, `_request_com_retry` passa ao próximo; um 4xx (exceto 429) sai na hora;
  - o log diz `Overpass <host> não respondeu; tentando o próximo servidor` e `Overpass respondeu: <host>`.
- **A resposta sem JSON:** um servidor que responde 200 com a página de erro do Overpass (HTML, "runtime error") conta como fora do ar (status 503 para o retry), com o motivo extraído da página.
- **O Painel de Configuração:** `integrations.osm.overpass_urls` (Integrações → "OpenStreetMap (a busca do entorno)"), com a ajuda do item e do grupo. `AppConfig->osm_config`: só https com host, sem repetição, até 5; vazio, `https://overpass-api.de/api/interpreter`.
- **`Task::OSM::overpass_urls`** lê a config a cada job e a passa ao `Model::OSM`.

## Decisões

- **O padrão não muda:** sem config, o mesmo servidor de antes; o alternativo é decisão da administração, pela política de uso de cada servidor.
- **A troca é por servidor, não por tentativa:** as 3 tentativas com backoff seguem valendo em cada um, para não tratar um 504 passageiro como queda.
- **A busca da cidade** (`query_osm`, legado) não lê a config; a da escola, que é a da diretora, sim.

## Testes e validação

- `t/osm_overpass_conformidade.t` (a troca, 4xx sem troca, todos caem), `t/osm_service_errors.t` (200 com HTML, servidor embutido), `t/02-models/app-config.t` (`osm_config`), `t/04-api/admin/config_ajuda.t`. Suíte inteira contra o banco de fixtures: 319 arquivos, PASS. CI verde.
- **No LXC** (busca avulsa, sem gravar config), às 00h04 de 23/12: a troca funcionou, mas os três servidores públicos testados estavam fora (`overpass-api.de` 502; `overpass.kumi.systems` e `overpass.private.coffee` 200 com `runtime error: open64 … osm3s_osm_base`). **Servidores públicos caem juntos:** um segundo servidor público dá pouca garantia; para depender menos deles, um servidor próprio (registrado em `docs/admin/overpass-servidores.md`).

## Pendências

- A rodada AR segue com #1056 (o ano do dinheiro no documento do conselho).
- Avaliar um servidor Overpass próprio (decisão do developer: custo e operação).
