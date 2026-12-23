# Nota técnica 384: o ano do dinheiro no documento do conselho (#1056)

Ciclo de 2026-12-23, depois da nota 383. Achado AR-03 (P5, "detalhe") da
rodada AR, o último dela. PR #1059, mergeado com o OK do developer.

## O que foi construído

- **O cabeçalho do documento do conselho** ganha, logo abaixo do ano de referência (#1050), a linha "O dinheiro, no último ano com dado: os repasses de 2025; a execução de 2025 (fechada); o PDDE de 2025".
- `RedeDocumentoDinheiro` informa à página os anos que mostra (`onAnos`), depois de carregar os três blocos; `utils/anosDinheiro.js` junta os anos (o último ano com repasse de cada rede, o exercício da execução com "fechada" ou o bimestre, o exercício do PDDE) e monta a frase.

## Decisões

- **Dizer o ano, não forçar o ano:** o dinheiro chega com atraso (no LXC, os repasses e o PDDE vão até 2025); filtrar pelo ano de referência deixaria os blocos vazios em janeiro. O cabeçalho diz de que ano é cada um.
- **A frase sai do que o bloco mostra**, dos mesmos dados, para não divergir dele. Bloco que falhou fica fora da frase.
- **Ponto e vírgula entre as partes:** a execução pode listar dois exercícios (o município e o estado); com vírgulas e "e", a frase ficava ambígua.

## Testes e validação

- `anosDinheiro.test.js`; `RedeDocumentoAno.test.js` confere a linha no cabeçalho. Vitest de `rede`: 33 arquivos. Auditoria da conta: 32/32. CI verde.
- Deploy local e no LXC (a frase no bundle dos dois).

## Pendências

- A rodada AR está entregue (#1054, #1055, #1056). Fica a decisão sobre um servidor Overpass próprio (nota 383).
