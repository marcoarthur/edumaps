---
titulo: Plano de manutenção da escola
modulo: gestor
status: ativo
audiencia: [gestor, secretaria]
relacionadas: [inventario, planos-gestao, dinheiro-da-escola, visao-da-rede]
---

# Plano de manutenção da escola

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor, secretaria

## Resumo

O gestor vê as **necessidades de manutenção** da escola, de três origens:

- **o Censo:** o que falta, por uma lista curada e versionada;
- **o inventário:** os bens com conservação ruim ou inservível;
- **o próprio gestor.**

Cada necessidade tem **custo e fonte** e vira **ação do plano de gestão** com um
clique. A secretaria vê as escolas da rede por necessidade e por recurso.

Faz parte do épico "O dinheiro da escola" (#712).

## Para quem

- **Gestores escolares**, que precisam organizar o que consertar, com quanto
  e com qual dinheiro.
- **Secretarias**, que distribuem recurso e apoio entre as escolas da rede.

## O que o sistema permite

- O sistema pode **montar a lista de necessidades** a partir do Censo, com 8
  itens essenciais (água, energia, esgotamento, coleta de lixo, banheiro,
  cozinha, banheiro acessível, rampas) e 6 desejáveis (corrimão, sinalização,
  biblioteca ou sala de leitura, quadra, pátio, área verde).
  - O esgotamento conta como resolvido com rede **ou** fossa séptica.
  - O que depende do prédio ou da etapa (elevador, auditório, laboratórios)
    fica fora.
  - Item sem dado no Censo não vira necessidade.
- O sistema pode **trazer do inventário os bens estragados**: a conservação ruim
  ou inservível. O bem que veio do Censo fica com a categoria da lista do Censo
  (o pátio e a área verde são desejáveis); o bem cadastrado pelo gestor fica
  essencial (`manutencao-v3`, #1156).
- O sistema pode **registrar o custo e a fonte** que o gestor informa. Ele não
  estima preço: a necessidade sem custo é contada à parte, nunca como R$ 0.
- Com o PDDE como fonte, o sistema pode **registrar a natureza da despesa**
  (custeio ou capital) e **mostrar o que as normas do PDDE dizem** sobre a
  necessidade, com a decisão da escola (ver
  [O que as normas do PDDE dizem sobre a ação](normas-do-pdde.md)). A natureza e
  a decisão seguem para a ação do plano.
- O sistema pode **transformar uma necessidade em ação do plano de gestão**, no
  objetivo "Manutenção e infraestrutura", com o custo e a fonte. A necessidade
  acompanha a ação: quando a ação é concluída, ela aparece resolvida.
- O sistema pode **marcar uma necessidade como "não se aplica"**, com o motivo,
  e reabri-la.
- O sistema pode **mostrar à secretaria uma tabela das escolas da rede**:
  - as necessidades essenciais e desejáveis abertas;
  - o custo informado e quantas estão sem custo;
  - o repasse do PDDE por aluno e o saldo estimado, este só para as escolas que
    acompanham o PDDE no plano de gestão.

  A tabela ordena por qualquer coluna. Não há nota composta: a rede decide o
  peso de cada coluna.

## Limitações conhecidas

- A lista do Censo é a mesma para todas as escolas. O que não se aplica a uma
  escola (por exemplo, rampas numa escola térrea) é descartado pelo gestor.
- O Censo é anual. Uma necessidade resolvida antes da próxima edição continua
  aberta até o gestor marcar a ação como concluída.
