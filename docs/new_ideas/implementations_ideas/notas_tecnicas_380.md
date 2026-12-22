# Nota técnica 380: as mensagens da diretora em palavras (#1049)

Ciclo de 2026-12-22, depois da nota 379. Achados CV-03 (P1, "atrapalha")
e CV-04 (P1, "detalhe") da rodada CV. PR #1052, mergeado com o OK do
developer.

## O que foi construído

- **A falha da busca do entorno** (`EduMaps::Task::OSM::mensagem_falha`):
  - a queda do serviço de mapas (Overpass, HTTP 502/504, timeout, falha de conexão) vira uma frase fixa: o serviço de mapas não respondeu, a busca anterior continua, tente mais tarde;
  - as outras falhas saem sem o "at <arquivo> line N";
  - o texto técnico fica no log (`Error querying OSM POIs for school …`).
  - Vale para a busca da escola e a da cidade. O frontend não muda: o painel mostra a mensagem como vem e não limpa a busca anterior.
- **O e-mail do convite** (`EduMaps::Task::RedeConvite::quem_convidou`): "A secretaria municipal de educação de <município> (<UF>)" ou "A secretaria estadual de educação (<UF>)", pela dependência da escola; sem o dado, a frase de antes.

## Decisões

- **Traduzir no job, não no frontend:** o erro do job é o que todas as telas leem (`/api/task/progress`); traduzir na origem também tira o caminho do servidor da resposta da API.
- **Não nomear a pessoa que convidou:** o e-mail diz a secretaria, não quem a representa; o nome de um servidor no e-mail de uma plataforma nova não dá mais confiança e expõe a pessoa.

## Testes e validação

- `t/mensagens_diretora.t` (puro). `t/04-api/rede/`, `osm_pois.t` e `osm_vias_separadas.t` contra o banco de fixtures. CI verde.
- Deploy local e no LXC. Buscas reais de 1 km com as vias, no LXC, às 14h35 de 22/12: Barras (22000232) e São Paulo (35002276) falharam com a frase nova (o Overpass seguia em 502); o log guardou o texto técnico.

## Pendências

- A medida de São Paulo com as vias, quando o Overpass voltar (o Overpass público está instável desde 21/12 à noite).
- A rodada CV segue com #1050 (o ano do documento do conselho, antes de janeiro).
