# Nota técnica 392: o mês do PDDE nas redes não municipais (#1079)

Ciclo de 2026-12-27, depois da nota 391. Achado ES-01 (atrapalha; P2,
P5) da rodada ES. PR #1080, mergeado com o OK do developer. O LXC está
fora desde 25/12: validado só no Docker local.

## O que foi construído

- `DinheiroRede->cobertura_pdde` deixa de usar o maior mês pago às escolas da rede. Vale o critério da #1077 (`PddeEscola->ano_aberto`: o ano da data da carga de `clean.pdde_uex`, até o último mês carregado; os anteriores, completos). Sem o registro da carga, os anos passados são completos e o corrente vai até o último mês da base inteira.

## Por quê

- O PDDE não sai todo mês. Com o critério antigo (o ano só fecha com pagamento em dezembro), na base local 64% das redes estaduais por município tinham 2024, ano fechado, marcado "até <mês>" (2023: 8%; 2025: 23%). Um erro da #1067, achado quando a #1077 fixou que o último mês pago não diz até onde a base vai.

## Testes e validação

- `t/04-api/rede/dinheiro.t`: o ano passado sem pagamento em dezembro, completo; o ano da carga até o mês carregado (transação desfeita). CI verde.
- Na base local, a rede estadual de 1100015 (RO): no `main`, 2024 "até 11"; depois, completo.

## O que deu errado

- A primeira comparação antes/depois leu o booleano (`\\1`/`\\0`) sem desreferenciar e mostrou "completo" nos dois lados. Refeita antes de afirmar o resultado.
- No host, `t/04-api/rede/convites_lote.t` não roda: o `Mojo::Pg` local está numa versão de migração anterior à do banco (26 > 25). Ambiente, não código.

## Pendências

- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078 e #1080; sem `deploy_db_dev`.
- FV-02 (decisão do developer).
