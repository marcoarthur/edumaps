# Avaliação: a rodada AR como entregue (rodada SV, 2026-12-23)

**O que se avalia:** o que a rodada AR (22/12) pediu, entregue entre 22 e 23/12.
- os convites vencidos na frase do painel da rede (#1054);
- os servidores do mapa em ordem, no Painel de Configuração (#1055);
- o ano do dinheiro no cabeçalho do documento do conselho (#1056).

**Quem avalia:**

| Persona | O que avalia |
|---|---|
| P1, a diretora | a busca do entorno quando o servidor de sempre cai |
| P2, a secretaria | a frase do painel com os convites vencidos e o caminho do reenvio |
| P5, o controle e os conselhos | o cabeçalho do documento com o ano do dinheiro |

**Não se aplica:**
- **P3:** a busca do entorno vale igual para a escola privada, e a P1 já a avalia; o painel e o conselho são da rede pública.
- **P4:** nada novo é público.
- **P6:** nada muda nas páginas públicas.

**Material:**
- as fichas e ajudas atualizadas nos ciclos (`gestor/visao-da-rede.md`, `rede/acompanhar-planos-da-rede.md`, `gestor/equipamentos-entorno.md`) e `docs/admin/overpass-servidores.md`;
- as telas da conta com os dados de demonstração (os testes de 22 e 23/12 e a auditoria `--conta`, 32 páginas);
- as rotas do dinheiro da rede (que anos cada bloco aceita);
- medições no LXC, só leitura, e consultas mínimas aos três servidores do Overpass às 05h34 de 23/12.

⚠️ É uma simulação e não substitui usuários reais. A rodada não baixou nenhuma base.

## O que o LXC mostra

| Medida (LXC, 23/12) | Valor |
|---|---|
| Contas de rede / o e-mail da plataforma / servidores do Overpass configurados | **0 / não configurado / nenhum** (vale só o padrão) |
| Os três servidores públicos, 00h04 | **os três fora**: `overpass-api.de` 502; `overpass.kumi.systems` e `overpass.private.coffee` 200 com "runtime error" |
| Os mesmos, 05h34 | `overpass-api.de` **de volta**; os outros dois **ainda fora** (mais de 5 h) |
| Os anos que o dinheiro do documento aceita | a execução (`?ano_execucao=`) e o PDDE (`?ano=`) aceitam o ano; os repasses vêm com todos os anos e a tela mostra o último |

## Avaliações

**P1, a diretora.** *Adotaria (mantido).*
- **Funciona:** quando a busca falha, a frase diz o que fazer, e a busca anterior fica.
- **Atrapalha, sem mudança na prática (SV-01):** a lista de servidores existe, mas os alternativos públicos ficaram fora ao mesmo tempo que o de sempre e voltaram depois dele: na noite de 22 para 23/12, a busca não teria saído por nenhum. Para a diretora, o mapa do entorno continua dependendo do serviço público. **Não é issue:** a saída é um servidor próprio, que tem custo e operação: decisão do developer.

**P2, a secretaria.** *Adotaria em piloto (mantido).*
- **Funciona:**
  - o painel diz "N convites de escola venceram sem uso" e não diz mais "Nada pede ação" com convites parados;
  - "Reenviar" leva à página das escolas, e o aviso dos vencidos fica logo no alto (o convite em lote abre fechado).
- **Não é achado:** sem o e-mail da plataforma, o painel conta os vencidos e o botão da página fica desligado, com o caminho do link manual. É o passo do piloto.

**P5, o controle e os conselhos.** *Adotaria em piloto, com ressalva (mantido).*
- **Funciona:** o cabeçalho diz de que ano é cada bloco do dinheiro, ao lado do ano de referência.
- **Detalhe (SV-02):** o dinheiro não segue o ano escolhido nem quando há dado dele. Com o ano de referência em 2024 (para comparar), a autoavaliação e os pedidos vão a 2024, e os repasses, a execução e o PDDE ficam em 2025. A execução e o PDDE já aceitam o ano, e os repasses vêm com todos os anos.

## Achados

| Achado | Quem | Gravidade | O que a tela passa a responder |
|---|---|---|---|
| **SV-01** | P1 | atrapalha (decisão) | A busca do entorno não depende dos servidores públicos: um servidor Overpass próprio na frente da lista. **Decisão do developer** (custo e operação), não issue. |
| **SV-02** | P5 | detalhe | O dinheiro do documento do conselho segue o ano de referência quando há dado dele (os repasses daquele ano, a execução e o PDDE do exercício); sem dado, o último ano, como hoje, com o cabeçalho dizendo qual. |

**Não é achado:**
- **O caminho do "Reenviar":** o aviso fica no alto da página das escolas.
- **O e-mail da plataforma no LXC:** passo do piloto.
- **A busca da cidade** (`query_osm`, legado) sem a lista de servidores: não é a da diretora.

## Encaminhamento proposto

Issues só com o OK do developer.

1. **SV-02, o dinheiro no ano de referência.** Pequeno, só frontend (as rotas já aceitam o ano).
2. **SV-01:** levar ao developer a decisão sobre um servidor Overpass próprio (custo, onde roda, quem opera). Sem issue até a decisão.

## Decisão e issue (developer, 23/12)

- **SV-01: decisão final do developer, manter os servidores públicos do Overpass.** Sem servidor próprio; a lista em ordem (#1055) fica para a administração usar se quiser, e a falha segue explicada em palavras (#1049). O risco fica registrado no plano (§9) como aceito.
- **SV-02:** issue #1060.
