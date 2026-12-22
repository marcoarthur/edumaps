# Nota técnica 378: as vias por padrão e à parte, o Indique no calendário e a frase da rede (#1044)

Ciclo de 2026-12-21/22, depois da nota 377. Fecha a rodada OE com os três
ajustes que faltavam (OE-03, OE-04, OE-05). PR #1047, mergeado com o OK do
developer.

## O que foi construído

- **OE-03, as vias por padrão:**
  - com o raio de 500 m a 1 km, "Medir também as vias em volta" vem marcada, também para quem já tinha buscado sem as vias; acima de 1 km vem desmarcada; a diretora desmarca;
  - **as vias numa consulta própria (decisão do developer, 21/12):** a conferência no LXC mostrou o risco (abaixo). As vias saíram da consulta dos equipamentos e vão numa segunda consulta, só de ruas (`way["highway"]`, sem os nós de faixa e semáforo) e no raio da medida (500 m, 4× menos área que o 1 km de antes);
  - se a consulta das vias falha, os equipamentos ficam, a seleção é gravada sem a medida, o job devolve `vias_falhou` e a tela diz "não medida" (o serviço de mapas pode não ter respondido);
  - a medida acha o digest das vias; as buscas antigas, com as vias no digest da busca, seguem valendo. Uma rua que a busca dos equipamentos já tinha relacionado passa à consulta das vias (`ON CONFLICT DO UPDATE`): fica fora do resumo pelo `$SEM_VIAS`.
- **OE-04:** o dia registrado da autoavaliação do Indique no calendário da escola (concluída: feito; em registro: agendado), com o filtro "Autoavaliação".
- **OE-05:** a frase da rede concorda: "0 de 1 escola … concluiu"; plural com 2 ou mais concluídas, ou com 0 de 2 ou mais.

## A conferência no LXC (21 e 22/12)

| Escola | Busca de 1 km | Resultado |
|---|---|---|
| Barras/PI (rural) | com as vias, antes da separação | 183 s, medida feita |
| São Paulo (urbana) | com as vias, antes da separação | timeout do Overpass (2 de 2) |
| São Paulo | sem as vias | 502 / timeout |
| Barras/PI | com as vias, depois da separação | equipamentos ok; a medida das vias falhou (502/timeout) e a busca ficou |
| São Paulo e Barras | com e sem as vias, 22/12 00:20 | 502 / timeout nos equipamentos |

O Overpass público (overpass-api.de) esteve instável a noite inteira (502,
timeout e 406 até numa consulta mínima). A busca de 1 km em São Paulo falha
**também sem as vias**: o problema da cidade densa é a consulta dos
equipamentos, anterior a este ciclo.

## Testes

- Novo `t/osm_vias_separadas.t` (Overpass simulado): duas consultas, a das vias só de ruas em 500 m, a falha das vias não derruba a busca, a rua fora do resumo, a medida pela tela e pelo job.
- `osm_query_builder`, `osm_mobilidade_completude`, `osm_model_offline`, `osm_pois`, `calendario` (o dia da autoavaliação), `autoavaliacao`. Vitest de `gestor`, `autoavaliacao`, `calendario` e `rede`: 114 arquivos. Auditoria da conta: 32/32. CI verde.

## Pendências

- **A medida de São Paulo com as vias**, quando o Overpass estabilizar (o merge saiu sem ela, com o OK do developer).
- **A busca de 1 km em cidade densa** falha sem as vias: confirmar se é o Overpass ou o tamanho da consulta; se for o tamanho, propor uma issue (dividir a consulta por perfil, como as vias, ou outra instância do Overpass).
- Com as vias sempre em 500 m, o limite do raio a 1 km para medir as vias pode cair; fica para depois da medida.
- A rodada OE está fechada: OE-01 a OE-05 entregues (#1042 a #1044).
