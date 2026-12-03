# Nota técnica 325: a frente P2 no dinheiro da rede (#761–#763)

Ciclo de 2026-12-03, continuação da nota 324. Os merges foram feitos com o OK do developer, depois de CI verde.

## O ponto de partida

A rodada com destaque em P1 e P2 (`docs/personas/publicos/avaliacoes/2026-12-03-p1-p2-dinheiro.md`) deixou três achados da secretaria:
- o "saldo" da rede somava o recebido inteiro de quem não acompanha o PDDE (DE-04);
- a pendência no FNDE não dizia de quem era (DE-05);
- o documento para o conselho não trazia o dinheiro (DE-06).

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #761 (DE-04) | #767 | **O saldo só de quem acompanha.** `PddeEscola->acompanham_pdde` (uma ação PDDE não cancelada num plano não arquivado) decide, em lote, quem tem o saldo estimado. As demais escolas mostram "não acompanhado", no dinheiro e na manutenção da rede. O topo da lista soma só as que acompanham, e o CSV deixa a coluna vazia. |
| #762 (DE-05) | #768 | **A pendência com dono e exercício.** `PddePrestacao->pendencia_partes` lê o texto do PDDE Info (`UEx: … \| EEx/EM: …`, ou separado por linha) e devolve UEx, EEx (1, 0 ou indefinido quando a informação está indisponível) e "alguma". O exercício é o ano do registro. A rede ganha o alerta da EEx em destaque, o filtro UEx/EEx e as colunas no CSV; a escola diz de quem é a pendência. |
| #763 (DE-06) | #769 | **O dinheiro no documento da rede.** Uma seção com os repasses do último ano, a execução com os alertas, os mínimos com a margem e as escolas com pendência (UEx × EEx). Usa os mesmos endpoints de "O dinheiro da rede"; cada bloco carrega à parte e traz a sua fonte. |

## Decisões

- **Sem registro de execução, não há saldo.** O número que enganava (R$ 1,98 mi "de saldo" em Taubaté na rodada) sai da tela. Ele não foi trocado por outra estimativa.
- **Ler o texto, não migrar.** O PDDE Info já diz de quem é a pendência; separá-la na consulta evitou uma change e a recarga de todos os anos. No país, 663 escolas têm pendência da EEx e 5.012 da UEx.
- **"Informação indisponível" não é "em dia".** O trecho fica indefinido e não entra em nenhuma das contagens.
- **O documento usa os endpoints da rede, não os da página pública.** É uma mudança em relação ao plano: os números batem com a tela que o secretário usa, e a rede estadual funciona.
- **PRs empilhados** porque os três mexem no CSV e nas telas da rede. A ordem foi retarget e depois merge.

## O que não se reproduziu

- **As 8 escolas de Taubaté com "há pendência"** da rodada não aparecem na base local atual (122 escolas, todas "não foi identificada", em qualquer ano). A #762 foi conferida no município 1200435.
- **O PDF do documento** não foi gerado aqui: o diálogo de impressão não é automatizável. Os blocos seguem o padrão de impressão do documento.

## Resultados

- Main combinado: backend com 242 arquivos e 2.289 testes; vitest com 185 arquivos e 1.692 testes.

## Pendências

- **Validar a impressão** do documento da rede em A4.
- **O deploy no LXC** está no roteiro, sem change nova.
- **As cargas nacionais** e o vigia do OData continuam.
