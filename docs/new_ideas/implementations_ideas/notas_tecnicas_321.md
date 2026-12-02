# Nota técnica 321: o dinheiro da escola, 1ª leva (#713–#719, #724, #729, #734)

Épico #712. Os PRs foram #725, #726, #727, #728, #730, #731, #732, #733, #735 e #736, mais a pesquisa da #724. A especificação está em `docs/specs/2026-12-01-dinheiro-da-escola.md`.

## O ponto de partida

O gestor queria saber quanto a escola recebeu do PDDE e quando, o que já foi gasto, o que falta prestar contas e o que precisa consertar. A secretaria queria ver isso em toda a rede.

O EduMaps já tinha o lado transacional: o plano de gestão, com o custo previsto, o executado e a fonte. Faltavam os dados públicos e a ligação entre eles e a escola.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #713 | #725 | **O PDDE por UEx** na carga mensal da CGU (`clean.pdde_uex`): uma linha por repasse, com os estornos negativos. O município sai do SIAFI ou do CNPJ; sem município resolvido, fica nulo, nunca o de um vizinho. |
| #714 | #726 | **A ligação UEx → escola pelo nome** (`uex-escola-v1`): conjunto de palavras com o peso das palavras raras, o tipo de escola como desempate e a confiança pela margem para o segundo candidato. O gestor confirma ou corrige, com auditoria, e o repasse por escola fica materializado. |
| #715 | #727 | **A linha do tempo** em "O dinheiro da escola": o calendário usual medido nos dados (`pdde-calendario-v1`: mediana e p75 da primeira parcela), a inconstância entre os anos e o repasse por aluno frente às escolas semelhantes. |
| #716 | #728 | **Recebido × planejado × executado** por fonte (só o PDDE tem o recebido; as outras fontes ficam "sem fonte") e o **saldo parado**, com prazo de 120 dias configurável, na escola, no resumo diário e na rede. |
| #724 | — | **A pesquisa:** o PDDE Info do FNDE tem o INEP, o CNPJ da UEx e a adimplência. Os xlsx saem por GET, sem login. |
| #729 | #730 | **A carga do PDDE Info** (o job `PDDEInfo` e um leitor de xlsx próprio que só abre a aba 1: as contas bancárias, os saldos e o telefone nunca entram). **A ligação v2** segue a ordem gestor > FNDE > nome; a UEx que representa várias escolas é dividida pelo pago do FNDE. |
| #717 | #731 | **A prestação de contas assistida:** os prazos que a rede informa (o FNDE delegou à EEx o prazo da UEx), a situação no FNDE (a do exercício e a pendência de hoje), o checklist e o relatório em PDF e CSV no formato mais próximo do demonstrativo, sem ser o oficial. A relação de pagamentos aceita só CNPJ, nunca CPF. |
| #718 | #732 | **O plano de manutenção:** as necessidades do Censo (lista curada `manutencao-v1`), do inventário (o campo de conservação) e do gestor, com custo e fonte informados por ele, viram ação do plano. A rede vê uma tabela sem nota composta. |
| — | #733 | **O menu do painel do gestor em grupos**, sem rolagem horizontal (pedido do developer). |
| #734 | #735 | **A barra do topo vira menu ☰ abaixo de 1024 px.** O tour aceita `alvoCelular` e `textoCelular`. |
| #719 | #736 | **O dinheiro da rede** (`/rede/dinheiro`): os totais por programa e ano, as escolas com indicadores e alertas (filtros e CSV), os prazos, a manutenção e as UEx sem escola ligada. |

## Resultados (base local)

- **A carga da CGU de 2023 a 2025:** 1,11 milhão de repasses, cerca de 110 mil UEx por ano e R$ 1,9 a 2,1 bilhões por ano. O município saiu pelo SIAFI em 888 mil linhas e pelo CNPJ em 225 mil; só 30 linhas ficaram sem município.
- **O calendário usual:** metade das UEx do país recebe a primeira parcela até abril (maio em 2025), e três quartos até maio.
- **A ligação pelo nome contra o par oficial do FNDE** (AC, AL, AM e AP, 2023): a confiança alta acertou 99,6%, a média 97,1% e a baixa 59,6%. Os limiares ficaram, e deixar a baixa fora do repasse se justificou.
- **Taubaté (municipal e estadual), na visão da rede:** 152 escolas e 141 UEx ligadas, 3 sem escola. Com o saldo parado restrito a quem tem plano, 12 escolas ficaram com algum alerta.

## Decisões

- **Ausência nunca é zero.** O recebido sem fonte, o custo não informado, o item sem dado no Censo e o total sem nenhum custo aparecem como "—" ou "sem fonte", e são contados à parte.
- **A palavra do gestor vale** sobre o FNDE e sobre o nome. A do FNDE vale sobre o nome.
- **O EduMaps não envia nada ao FNDE.** O relatório é um apoio e diz que não é o documento oficial.
- **Sem nota composta na rede.** A secretaria ordena e decide o peso de cada coluna.
- **Nada de dado pessoal:** o CPF é recusado na relação de pagamentos, e as contas bancárias e o telefone não entram.

## O que deu errado e foi corrigido

- **Uma consulta lenta de verdade:** a ligação v2 usava um `OR` dentro de `NOT EXISTS` sobre um `DISTINCT` e passava de 30 s. Com duas condições e um índice por INEP, caiu para cerca de 1,5 s.
- **O saldo parado disparava em 152 de 152 escolas sem plano.** Na rede, o alerta passou a valer só para quem acompanha a execução.
- **Um título da ajuda da rede foi apagado na #717** por um replace que trocou o título em vez de inserir antes dele. Ele voltou na #718.
- **A carga em contêiner próprio pulou o entrypoint** e foi para o banco errado, e o aviso "terminou" saiu mesmo assim. Agora o aviso depende do `rc=0` de cada ano.
- **A conferência visual pegou** vários "R$ 0,00" onde o valor era desconhecido, uma dica de mês cortada na borda e a linha do tempo sem anos fora da carga.

## Pendências

- **A carga do PDDE Info do país** (o download de 2023 a 2025 está em andamento, com 307 arquivos baixados e nenhuma falha), o `ligar_uex_escola` do país e a conferência completa, com a cobertura, a precisão no país, a CGU × FNDE e São José dos Campos.
- **O PNAE de 2024 de Taubaté sem dado na CGU:** pode ser outro código de ação; conferir o mapa de ações do job.
- **A 2ª leva do épico:** #720 a #723.
- **O deploy no LXC:** todas as changes do épico estão no roteiro.
