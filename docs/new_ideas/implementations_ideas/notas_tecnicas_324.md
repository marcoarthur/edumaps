# Nota técnica 324: a rodada P1/P2 no dinheiro e o caminho da diretora (#758–#760)

Ciclo de 2026-12-03. Os merges foram feitos com o OK do developer, depois de CI verde.

## O ponto de partida

Depois das correções da nota 323, a rodada das personas com destaque na P1 e na P2 refez as tarefas reais: a diretora prepara a prestação de contas do PDDE de 2025, e o secretário decide que escolas cobrar e o que levar ao conselho (`docs/personas/publicos/avaliacoes/2026-12-03-p1-p2-dinheiro.md`). Saíram seis achados, DE-01 a DE-06, que viraram as issues #758 a #763. Este ciclo entregou as três da P1, que também tocam a P2.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #758 (DE-01) | #764 | **Os anos padrão com dado.** O quadro "Recebido, planejado e executado" da escola abre no último ano com repasse, não no último ano do plano. Na rede, a adimplência abre no último exercício do FNDE, com o seletor "Exercício no FNDE" separado do "Exercício dos prazos". |
| #759 (DE-02) | #765 | **"Registrar ação PDDE" leva ao formulário.** O convite e o checklist da prestação apontam para o plano vigente (`?nova_acao=pdde`), que abre a ação com a fonte PDDE já escolhida. Sem plano vigente, o link leva à lista de planos. |
| #760 (DE-03) | #766 | **A ação paga até o prazo não atrasa.** "Atrasada" passa a ser prazo vencido **e** nenhuma execução até o prazo. A regra está num só lugar (`sql_atrasada`) e vale no plano, na lista, no relatório, no painel da rede e nos alertas. Registrar a execução numa ação não iniciada a põe em andamento, e a lista oferece "Executada em DD/MM. Concluir a ação?". |

## Decisões

- **Abrir onde há dado.** Cada seção escolhe o próprio ano padrão pelo dado que mostra. Antes, um ano comum a todas abria seções vazias.
- **Execução registrada é prova de andamento.** A situação "não iniciada" com pagamento registrado era uma contradição. O sistema corrige sozinho, a menos que a situação venha no mesmo pedido.
- **Pagar dentro do prazo não é atraso,** mas a ação também não é concluída automaticamente. Concluir continua sendo um ato da escola, e o sistema só sugere.
- **Uma só condição de "atrasada"** para todas as consultas (`sql_atrasada`). Antes, eram cinco cópias da mesma expressão.

## O que deu errado e foi corrigido

- **A medição do DE-02 estava errada:** os campos de pagamento já apareciam na criação com a fonte PDDE. O DOM tinha sido lido antes da atualização. A correção foi registrada publicamente na #759.
- **A fixture da ação atrasada** do vitest tinha execução antes do prazo. Com a regra nova, ela deixaria de ser atrasada; passou a ter execução depois do prazo.

## Resultados

- Main combinado: backend com 242 arquivos e 2.282 testes; vitest com 183 arquivos e 1.687 testes.
- No navegador, com uma sessão temporária no plano 4, a ação paga no prazo aparece "Em andamento", sem a marca de atrasada. Concluída pelo botão, o resumo passa a mostrar uma só atrasada.

## Pendências

- **#761, #762 e #763 (P2), planejadas:** o saldo "não acompanhado" na rede; a pendência do FNDE separada em UEx e EEx, lida do texto do FNDE; a seção "O dinheiro da educação" no documento da rede, montada com as APIs existentes e depois da #762.
- **O vigia do OData (#739)** está no crontab desde 2026-12-03, às 09:17, por 14 dias. A primeira rodada recebeu 500.
- **As cargas nacionais** da execução e dos mínimos continuam em andamento.
- **O deploy no LXC** está no roteiro.
