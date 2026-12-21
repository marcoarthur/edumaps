# Plano: os pedidos da rede à escola (#1031)

Da rodada OP ([avaliação](../personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md), OP-05).

**As perguntas:**
- "quais escolas não entregaram o que pedi?" (P2, a prioridade dele);
- "o que a rede me pediu, e até quando?" (P1).

**O cuidado da P1:** não virar caixa de cobrança. O pedido tem **prazo e motivo**, e a escola vê tudo o que a rede pediu num lugar só.

**A condição da P5:** o conselho vê os totais (pedidos, respondidos no prazo), não a troca de mensagens.

## O que existe e se reaproveita

- **Documentos da escola** (pastas, versões, auditoria): a escola responde anexando um documento dela.
- **Calendário** (#1029): o prazo do pedido entra dos dois lados.
- **Escopo da rede:** `rede_escolas` e os vínculos.
- **Confirmação da conta pela rede** (#897): a mesma regra da formação da rede e do assessor.
- **Documento da rede para o conselho** (#405, #1004): recebe os totais.

## O que se constrói

1. **Dados** (migração; dado interno, **sem GRANT** ao `edumaps_leitor` e na lista de sensíveis de `leitor_grants.t`):
   - `clean.rede_pedidos`:
     - campos: a rede (dependência e município), o título, o **motivo** (obrigatório), o que se espera, o prazo, quem criou e quando, e o cancelamento;
     - o que se espera: um **documento** ou uma **confirmação**.
   - `clean.rede_pedidos_escolas`:
     - uma linha por escola pedida;
     - a resposta: o texto, o documento anexado (dos documentos da escola), quando e quem respondeu.
2. **A rede** (`/rede/pedidos`):
   - **criar o pedido** para todas as escolas da rede ou para as escolhidas;
   - **mudar o prazo ou cancelar** (fica registrado);
   - **a frase-resposta:** "3 pedidos abertos; 12 escolas ainda não responderam";
   - **cada pedido com o estado por escola:**
     - pendente, respondido, respondido com atraso, atrasado;
     - sem conta, para a escola sem conta confirmada;
   - **o documento anexado** pela escola abre para a rede, e só o que foi anexado ao pedido.
3. **A escola** (`/gestor/pedidos`, com aviso no painel):
   - a frase-resposta: "A rede pediu 2 coisas; 1 vence em 5 dias";
   - cada pedido com o motivo, o prazo e o botão de responder (texto e, se pedido, um documento).
4. **O calendário:** o prazo de cada pedido aberto, dos dois lados. O atrasado segue a regra das ações: depois do prazo, sem resposta.
5. **O conselho:** no documento da rede, os totais do ano. São os pedidos, as escolas pedidas e o quanto foi respondido no prazo, com atraso e sem resposta. Não há texto de pedido nem de resposta.
6. **Documentação:** a ficha, as ajudas da diretora e da rede, e a auditoria de telas com teto.

## Fora deste ciclo

- **O pedido de "ação no plano":** a escola registra a ação no plano de gestão e responde com o texto. Não há vínculo automático com a ação.
- **O envio por WhatsApp:** fica com a #1032.

## Decisões do developer (21/12/2026)

- **Quem responde:** só a conta confirmada pela rede. A conta não confirmada vê que há pedidos e o recado para pedir a confirmação; na rede, a escola aparece como "sem conta confirmada".
- **O e-mail:** nenhum neste ciclo. O pedido aparece no painel da escola e no calendário.
- **Os tipos:** o documento e a confirmação. A ação no plano fica fora.
