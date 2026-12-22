# Nota técnica 382: os convites vencidos no painel da rede (#1054)

Ciclo de 2026-12-22, depois da nota 381. Achado AR-01 (P2, "atrapalha")
da rodada AR. PR #1057, mergeado com o OK do developer.

## O que foi construído

- **A frase do painel da rede** (`respostaRede`) ganha um item: "N convites de escola venceram sem uso", com **Reenviar** levando a `/rede/escolas`, onde fica o reenvio em lote (#1048).
- Vem depois das contas a confirmar e antes da fila do Mural. Com convites vencidos, o painel não diz mais "Nada pede ação na rede agora."

## Decisões

- **Só frontend:** o painel já lia `/api/rede/contas-escolas`; `totais.convites_vencidos` veio na #1048.
- **O botão leva à página, não reenvia dali:** o reenvio manda e-mail a várias pessoas; a secretaria vê a lista e o aviso antes de reenviar.

## Testes e validação

- `respostaRede.test.js` (o singular e o plural, o link, a ordem). Vitest de `rede`: 32 arquivos. Auditoria da conta: 32/32. CI verde.
- Deploy local e no LXC (a frase no bundle dos dois).

## Pendências

- A rodada AR segue com #1055 (um segundo servidor para a busca do entorno) e #1056 (o ano do dinheiro no documento do conselho).
