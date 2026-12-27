# Nota técnica 391: o ano aberto no painel do PDDE da escola (#1077)

Ciclo de 2026-12-27, depois da nota 390. Achado GP-01 (atrapalha; P1)
da rodada GP. PR #1078, mergeado com o OK do developer. O LXC está fora
desde 25/12: validado só no Docker local.

## O que foi construído

- `PddeEscola->ano_aberto`: o ano da data da carga de `clean.pdde_uex` (`import_metadata`), até o último mês carregado dele.
- O painel do PDDE da escola marca o ano aberto ("até novembro: o ano ainda não acabou na base"); a frase da inconstância e o por aluno usam só os anos completos; a tabela mostra "·" nos meses não carregados; a frase do ano aberto sem repasse diz "Até <mês> de <ano>".
- Demo novo `escola-pdde-ano-aberto` (51 s), com PDDE e UEx fictícias.

## Decisões

- **O ano aberto vem da data da carga**, não do maior ano da tabela nem do último mês com PDDE da escola: o PDDE não sai todo mês, e os testes guardam anos fictícios no futuro. Uma carga em janeiro sem linha do ano novo deixa o anterior completo (a regra da #1067); sem registro da carga, nenhum aberto.
- **O por aluno cai no ano aberto só se não houver ano completo**, e aí diz o mês.
- **Fora do escopo:** o "Recebido, planejado e executado" do ano corrente (o recebido até agora é o esperado lá).

## Testes e validação

- `pdde_linha_do_tempo.t`: `ano_aberto` e a linha do tempo com a carga "hoje", numa transação desfeita na mesma conexão.
- **Teste instável anterior:** a linha do tempo usava 2091 a 2093; o 2095 do `municipio/dinheiro.t` e o 2093 do `receita_associacoes.t` entravam no meio com `-j4` (falhava também no `main`, conferido num worktree). Os anos passaram a 2097 a 2099.
- `DinheiroPage.test.js`; a suíte do `gestor` (745 testes). CI verde. Docker local reconstruído do `main`.

## O que deu errado

- O PR foi aberto sem pedir a validação visual antes (o modo autônomo já tinha acabado). Registrado ao developer no mesmo instante.
- A primeira checagem "no main" usou `git stash` com o working tree limpo: rodou o meu código. A prova no `main` foi refeita num worktree.

## Pendências

- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076 e #1078; sem `deploy_db_dev`.
- FV-02 (decisão do developer).
