# Nota técnica 323: a rodada do dinheiro da educação com os dados do país (#743–#756)

Ciclo de 2026-12-02/03, feito em modo autônomo à noite. Os merges foram feitos de manhã, com o OK do developer.

## O ponto de partida

Com o PDDE Info do país carregado e a ligação UEx → escola refeita (#724), as personas avaliaram o épico #712 sobre dados reais: P1, P2, P4, P5 e P6 (P3 não se aplica). Saíram sete achados, DM-01 a DM-07, e um técnico, #755.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #724 | — | **A conferência do PDDE Info do país** (`docs/analises/pdde-info-conferencia.md`). |
| #743 | #750 | **O "saldo parado"** só conta a escola que acompanha o PDDE no plano e não conta os exercícios em que o FNDE marca a UEx adimplente, sem suspensão. A escola sem ação PDDE recebe o convite para registrar, e o ano em dia ganha a nota do FNDE. |
| #744 | #751 | **Os programas com rótulo legível** (`ProgramasEducacao`), com a ação na dica e no CSV. A carga da CGU grava o nome oficial das ações (`clean.cgu_acao_nome`). |
| #748 | #751 | **O PDDE da rede municipal** é o das escolas municipais. A página pública avisa que a seção 1 soma municipais e estaduais. |
| #745 | #752 | **A série dos mínimos** com a margem e a marca "na margem" (`minimos-v2`). |
| #746 | #752 | **A execução com o peso da subfunção** e o valor não pago, os alertas pelo maior não pago e a nota do pago acima de 100% (DCA × RREO). |
| #747 | #753 | **Dentro × fora da Amazônia Legal** por porte, com a nota do denominador. |
| #749 (parte) | #754 | **"⚠️ sem registro"** na lacuna de um programa nos repasses. |
| #755 | #756 | **A ligação UEx → escola restrita ao município:** Taubaté de 8,1 s para 0,44 s, com a saída idêntica. |

## Resultados

- **FNDE × CGU:** ±0,5% de 2023 a 2025.
- **A ligação do PDDE à escola:** 99,7% pelo par oficial do FNDE.
- **A ligação pelo nome no país:** alta 99,0%, média 96,3%.
- **Taubaté:** o MDE de 2025 está "na margem" (25,2%, depois de 27,4% em 2024).
- **A EMEI Albertina:** o falso "parado há 1.281 dias" sumiu.
- **MA:** o repasse por aluno é parecido dentro e fora da Amazônia Legal, porte a porte.

## Decisões

- **Não confundir falta de registro com dinheiro parado.** O FNDE em dia vale mais que a ausência no EduMaps.
- **Não adivinhar o nome de uma ação.** A carga passa a guardar o nome oficial.
- **"Na margem" não é descumprimento,** e a tela diz isso.
- **A lacuna de um programa é marcada sem afirmar a causa.**
- **As sugestões pelo nome da capital continuam sendo calculadas** (cerca de 90 s), porque pular as UEx com par no FNDE mudaria as sugestões guardadas.

## O que deu errado e foi corrigido

- **O vigia dos jobs da ligação** usava uma janela de 3 h e encerrou antes do job de SP, que esperou 2 h na fila. Agora o vigia acompanha os jobs pelo id (memória `vigiar-job-pelo-id`).
- **Um `$a` sombreado** no `sort` do nome das ações.
- **A ordem alfabética dos portes** no quadro da Amazônia Legal.
- **O #754 conflitava com o #751 e o #752.** A resolução foi preparada num branch local de integração e aplicada no merge.

## Pendências

- **#749:** a causa do PNAE de 2024 ausente em 44 municípios. Pede baixar um mês da CGU de 2024.
- **#739:** o vigia do OData do SIOPE (o `crontab` não foi instalado).
- **As cargas nacionais em andamento:** a execução de 2024, depois a de 2023 e a de 2026, e os mínimos de 2025.
- **O deploy no LXC:** está no roteiro.
