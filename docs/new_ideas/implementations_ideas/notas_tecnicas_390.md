# Nota técnica 390: o ano aberto no PDDE da página pública (#1075)

Ciclo de 2026-12-26/27, depois da nota 389. Achado PU-01 (atrapalha;
P4, P5, P6) da rodada PU. PR #1076, mergeado com o OK do developer. O
LXC está fora desde 25/12: validado só no Docker local.

## O que foi construído

- A tabela do PDDE por rede e ano, na página pública do dinheiro do município, marca o ano aberto com o mês dos repasses ("até novembro").
- O CSV ganha a linha `PDDE;<ano>;ano ainda aberto na base;meses na base;até <mês>`; a coluna Ano segue número.
- O seed do demo ganhou PDDE de UEx fictícias (CNPJs com prefixo 60) em Vila Esperança; o `rede-documento-conselho` mostra a marca (105 s).

## Decisões

- **O mês do PDDE é o dos repasses** (`repasses.cobertura`, #1071): o PDDE por UEx vem dos mesmos arquivos mensais da CGU. O último mês com PDDE pago não serve: o PDDE não sai todo mês (2023, completo, tem 9 meses com pagamento na base local).
- **Sem campo novo na API:** a tela e o CSV leem a cobertura que a resposta já trazia.

## Testes e validação

- `t/04-api/municipio/dinheiro.t` (a linha do CSV); `MunicipioDinheiroPage.test.js` (a marca). CI verde.
- Docker local reconstruído do `main`.

## O que ficou de fora

- No demo, a fonte do PDDE diz "carga de data não registrada": a base do demo não tem o registro da carga do PDDE (`import_metadata`). Na base local a data aparece. Não é defeito do produto.

## Pendências

- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074 e #1076; sem `deploy_db_dev`.
- FV-02 (decisão do developer).
