---
titulo: Planos de gestão acompanháveis
modulo: gestor
status: ativo
audiencia: [gestor]
relacionadas: [documentos-planos, painel, reunioes-atas]
---

# Planos de gestão acompanháveis

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor

## Resumo

A plataforma transforma o plano da escola, antes só um arquivo, num plano
**acompanhável**: objetivos, metas mensuráveis e ações com responsável e prazo.
O andamento é calculado, e os prazos são lembrados por e-mail.

## Para quem

Gestores escolares que conduzem o plano de gestão, o plano de ação (PDDE/PDE
Escola) ou o Projeto Político-Pedagógico, e precisam mostrar à secretaria e ao
conselho escolar o que avançou.

## O que o sistema permite

- **Tipos de plano:** o gestor pode cadastrar planos de gestão, planos de ação,
  PPP e outros, com período de vigência.
- **Situação do plano:** o plano passa de rascunho a vigente e depois a
  encerrado. Encerrado fica só para leitura, mas pode ser reaberto, e a
  reabertura fica registrada.
- **Arquivo do plano:** o plano pode apontar para o arquivo correspondente em
  Documentos e planos (o PDF do PPP, por exemplo), que continua guardado lá.
  O gestor liga, troca ou desliga o arquivo na página do plano, baixa a
  versão atual por ali, e o relatório traz o nome do arquivo.
- **Metas:** cada objetivo tem metas com linha de base, alvo, prazo e sentido
  (aumentar, reduzir ou manter).
- **Metas com indicador oficial:** a meta pode seguir um indicador oficial da
  escola (IDEB, taxas de aprovação, reprovação e abandono, distorção
  idade-série, matrículas, infraestrutura do Censo, vulnerabilidade
  territorial), que se atualiza sozinho todo dia nos planos vigentes (o
  encerrado fica congelado) e mostra a fonte e o ano. O histórico
  fica guardado mesmo que a fonte mude depois. Se a escola ajustar a linha de
  base de uma meta oficial, o ajuste aparece marcado ("ajustada pela escola",
  com o valor oficial) na tela e no relatório.
- **Metas manuais:** o gestor registra as medições, com data e nota.
- **Andamento:** é calculado por meta, por objetivo e para o plano inteiro,
  sempre indicando **quantas metas foram medidas**. Uma meta sem medição ou
  sem dado da escola na fonte aparece assim, **nunca como 0%**.
- **Ações:** cada ação tem responsável, prazo, situação, custo previsto, custo
  executado (com a data) e fonte do recurso (PDDE, Fundeb, recurso próprio,
  parceria). As atrasadas e
  as que vencem nos próximos 7 dias ficam destacadas. Ação executada até o
  prazo não conta como atrasada: o sistema sugere concluí-la, e registrar a
  execução de uma ação não iniciada a põe em andamento.
- **Alertas por e-mail:** o gestor recebe por e-mail um resumo diário dos
  prazos, só quando há novidade, e pode desligar os alertas por plano.
- **Evidências:** cada ação e cada meta pode ter a prova do que foi feito: a
  ata de uma reunião já registrada, uma versão de um documento já guardado ou
  uma nota. Nada é reenviado, e só entra o que é da própria escola. Se a
  reunião ou o documento for apagado depois, a evidência continua, marcada
  como "origem removida".
- **Relatório de acompanhamento:** com um clique, o gestor gera o relatório
  do plano para imprimir ou salvar em PDF (A4) e prestar contas à secretaria e
  ao conselho escolar. Ele traz a escola, o plano e o período, o andamento por
  objetivo e por meta (cada indicador oficial com a fonte e o ano; meta sem
  medição aparece escrita assim, nunca como 0%), o custo previsto e o executado
  por fonte de recurso (PDDE, Fundeb, recurso próprio, parceria), filtrável
  por exercício (previsto pelo ano do prazo, executado pelo da execução), o cargo de
  quem emitiu, as ações por situação,
  as evidências e a data de emissão. O único nome que pode aparecer é o
  responsável de cada ação, como o gestor escreveu.
- **Correção sem retrabalho:** objetivos, metas e ações podem ser corrigidos
  depois de cadastrados, sem perder as medições nem as evidências.
- **Histórico:** toda mudança no plano fica registrada, com autor e data.

## Ainda não disponível

Nada do que a spec previa. A visão da secretaria sobre os planos das escolas
(#375), que constava aqui, foi entregue em 13/11/2026: ver
[Visão da rede](visao-da-rede.md). Corrigido em 20/12/2026 (rodada OP, OP-01).

## Valor

Dá ao gestor o acompanhamento semanal do plano e a evidência do que foi feito
para prestar contas. O histórico do plano fica na escola, e não depende da
memória de quem estava na gestão.

## Relacionadas

- [Documentos e planos escolares](documentos-planos.md)
- [Painel do gestor](painel.md)
- [Reuniões e atas](reunioes-atas.md)
