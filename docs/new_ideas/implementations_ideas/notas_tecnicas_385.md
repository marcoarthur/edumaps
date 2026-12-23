# Nota técnica 385: o dinheiro no ano de referência (#1060) e os demos em vídeo

Ciclo de 2026-12-23, depois da nota 384. Achado SV-02 (P5, "detalhe") da
rodada SV e a decisão do developer de 23/12: toda funcionalidade nova com
tela ganha o seu demo no mesmo ciclo. PRs #1061 e #1062, mergeados com o OK
do developer.

## O que foi construído

- **O dinheiro do documento do conselho segue o ano de referência** (#1060) quando há dado dele: os repasses daquele ano, a execução (`?ano_execucao=`) e o PDDE do exercício (`?ano=`, só se o ano está entre os anos com dado). Sem dado, cada bloco mostra o último ano. O cabeçalho diz qual ficou: "O dinheiro também é de 2024: …" ou "O dinheiro, de 2026 quando já há dado; senão, do último ano com dado: …".
- **Sete demos narrados** (`frontend/edumaps/e2e/demo/`), das funcionalidades de 18 a 23/12, que tinham ficado sem vídeo: `rede-documento-conselho`, `rede-convite-escolas`, `rede-pedidos` (com o calendário), `rede-conferencia-censo`, `autoavaliacao-indique`, `rede-canais` (o WhatsApp da rede) e `escola-entorno`. O demo passa de 13 para 20.
- **A regra no `AGENTS.md`:** o demo entra no PR da funcionalidade, antes da validação visual.

## Defeitos que a gravação achou

- **A frase do cabeçalho do #1060** dizia "no último ano com dado" mesmo quando o dinheiro já seguia o ano.
- **O reenvio do convite vencido (#1048):** o link novo nasce no job; a recarga logo depois do reenvio ainda contava o convite como vencido, sem a confirmação e com o botão de novo. Com o worker real é a mesma corrida. Agora a tela confirma o reenvio e marca o convite "na fila".
- **O mês do gasto do WhatsApp:** "Dezembro De 2026" (o `capitalize` do CSS põe maiúscula em cada palavra).
- **O entorno com nome acentuado dava 500:** `school_pois_geojson` passava ao `decode_json` (que espera bytes) o texto que o DBD::Pg já devolve decodificado (`pg_enable_utf8`). No LXC, três escolas tinham equipamentos com acento no nome e ficavam sem o entorno. Agora é `from_json`.

## Decisões

- **O seed de cada demo é autossuficiente e fictício:** escolas `609740xx`, município 9997401 (UF "ZZ"), o Censo de 2024 e 2025 na série só das escolas do demo, apagado no fim. A conta de rede sai de uma função só (`rede_conta`).
- **Nada sai do demo:** o e-mail da plataforma aponta para `smtp.exemplo.test` (o domínio `.test` não existe) e é apagado no fim; o backend do demo não tem worker; a conta do WhatsApp é fictícia e o vídeo não testa a conexão; o entorno vem já buscado, sem o Overpass.
- **O Telegram (#1037) fica sem vídeo:** depende do bot da plataforma, que o ambiente do demo não tem.
- **O PR dos demos foi empilhado sobre o do #1060**, porque o deploy sobe o working tree: assim o local e o LXC tiveram os dois juntos. A base mudou para `main` antes do merge do primeiro.

## Testes e validação

- vitest `rede` e `gestor`: 116 arquivos. `t/osm_vias_separadas.t` com o nome acentuado (falha sem a correção). Auditoria da conta: 32/32. CI verde nos dois PRs.
- Deploy local e no LXC; `OSM.pm` conferido por md5 nos dois; as imagens locais reconstruídas depois do merge.
- `t/04-api/rede/assessor.t` falha contra o Postgres do Docker local também no `main` (o CI passa): é do ambiente, não destes PRs.

## Pendências

- O `edumaps-analytic.service` do host `backend.edumaps` está falho desde 20/12 (o serviço analítico usado roda em `analytic.edumaps`).
- O e-mail da plataforma no ambiente do piloto.
- O canal no YouTube espera 95% das funcionalidades com demo.
