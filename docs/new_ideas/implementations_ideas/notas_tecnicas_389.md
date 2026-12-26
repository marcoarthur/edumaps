# Nota técnica 389: o ano aberto na página pública e os anos dos arquivos (#1071, #1072)

Ciclo de 2026-12-26, depois da nota 388. Os dois achados da rodada MD:
MD-01 (atrapalha; P4, P5, P6) e MD-02 (detalhe; P4). PRs #1073 e #1074,
abertos no modo autônomo e mergeados com o OK do developer. O LXC está
fora desde 25/12: o ciclo foi validado só no Docker local.

## O que foi construído

- **#1071, a página pública do dinheiro do município:** a resposta traz `repasses.cobertura`, o mesmo cálculo das telas da rede (#1067). O cabeçalho da coluna do ano aberto diz "até novembro" (ou "até dezembro, parcial"). O CSV ganha a linha "ano ainda aberto na base".
- **#1072, `/fontes`:** o catálogo ganha o padrão do ano no nome do arquivo (`ano_do_arquivo`, nos repasses da CGU). O resolver devolve `anos_arquivos` e `anos_sem_arquivo`. O cartão diz "Arquivos baixados de 2025" e avisa os anos do período sem o registro.

## Decisões

- **O CSV não mexe na coluna Ano:** quem soma por ano lê um número. O aviso vai numa linha própria, por ano aberto.
- **Um cálculo da cobertura só:** a página pública chama `DinheiroRede->cobertura_cgu`, em vez de repetir a regra.
- **O ano dos arquivos sai do nome**, por um padrão declarado no catálogo; base sem padrão segue com "Arquivos da última carga". Nada inventado: arquivo sem ano no nome não conta.
- **Demo:** a cena da página pública entrou no `rede-documento-conselho` (o conselheiro confere o documento), que é a história do achado. O `/fontes` não ganhou demo: só mudou o texto de um cartão.
- **Modo autônomo:** os PRs foram abertos sem a validação visual antes (decisão recomendada); o quadro do demo mostrava a coluna.

## Testes e validação

- `t/04-api/municipio/dinheiro.t` (a cobertura e a linha do CSV); `t/04-api/fontes.t` (`anos_dos_arquivos` e o cartão); `MunicipioDinheiroPage.test.js`; `FontesPage.test.js`. CI verde nos dois PRs.
- O primeiro CI do #1074 falhou: o teste supunha repasses na base, e o banco de fixtures não tem. A expectativa passou a seguir o período (vazio, nenhum ano a avisar).
- Docker local reconstruído do `main`: `/fontes` com `anos_arquivos` [2025] e `anos_sem_arquivo` [2023, 2024].

## Pendências

- **Deploy no LXC na volta:** #1069, #1070, #1073 e #1074 (backend, minion e frontend; sem `deploy_db_dev`).
- FV-02 (decisão do developer).
