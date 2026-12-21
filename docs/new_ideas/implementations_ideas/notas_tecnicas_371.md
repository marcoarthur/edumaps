# Nota técnica 371: o calendário da escola e da rede (#1029)

Ciclo de 2026-12-20 e 2026-12-21, depois da nota 370. É a primeira issue do
próximo ciclo da gestão (rodada OP, OP-03). As perguntas são "o que vence este
mês?" (P1) e "o que vence na rede este mês?" (P2). O plano está em
[`docs/design/2026-12-20-calendario.md`](../../design/2026-12-20-calendario.md).
PR #1034, mergeado com o OK do developer.

**Decisões do developer (20/12):**
- o `.ics` é para baixar, sem link de assinatura;
- a rede vê os prazos dela e as contagens por dia das ações das escolas, não cada ação.

## O que foi construído

- **`EduMaps::Model::Calendario`**: só leitura, sem migração.
  - **O que junta:** o que já tem data no produto, vindo de 9 fontes. São as ações, as metas e o fim dos planos vigentes; os prazos do PDDE e as janelas de adesão informados pela rede; o período eleitoral do Mural; os apontes do assessor com prazo; as reuniões; as relações e as suas tarefas.
  - **O formato:** cada fonte devolve o mesmo, com `id`, `tipo`, `data`, `fim`, `hora`, `titulo`, `situacao` e `link`.
  - **Os atrasados:** vêm à parte, de qualquer data.
- **Rotas:** `/api/gestor/:cod_inep/calendario` e `/api/rede/calendario`, cada uma também em `/ics`.
- **Páginas:** `/gestor/calendario` e `/rede/calendario`, na base visual do #1008.
  - a frase-resposta;
  - a lista por semana e o filtro por tipo;
  - dois meses por vez;
  - o arquivo da agenda e a impressão.

## Decisões de design

- **A situação vem da tela de origem.**
  - **As ações:** atrasada pela `sql_atrasada` (#760); vence em breve em 7 dias, como o painel da rede.
  - **O PDDE:** 30 dias, como a prestação (#717); os atrasados até 60 dias depois do vencimento, como o resumo diário.

  Assim o calendário não discorda das telas.
- **Sem repetir o mesmo prazo.** O aponte de prestação e o de adesão do assessor ficam fora, porque o prazo do PDDE e a janela já entram pelas próprias fontes.
- **Os apontes só para a conta confirmada** (#897), como no assessor.
- **O `.ics` escrito à mão (RFC 5545), sem dependência nova.**
  - o dia inteiro com o DTEND exclusivo;
  - a reunião com TZID America/Sao_Paulo e a duração;
  - escape e dobra em 75 octetos;
  - UID estável por item e por escola.
- **A visão da rede não lista ação por ação.** Ela conta as ações por dia de hoje em diante; as de antes de hoje vão para "escolas com ações atrasadas".
- **A mensagem de erro no padrão da auditoria** ("Não foi possível carregar…"). Com "montar", uma página com erro passaria na auditoria como página vazia.

## O que se aprendeu

- **O teste de rota não pode contar com um aponte fictício.** No CI, ele some antes da chamada. A suposição é que o assessor reavalia os apontes e encerra o que nenhum dado sustenta; o caminho exato não foi confirmado. Foram duas rodadas de CI para tirar a dependência. A regra fica testada no modelo e no caso da conta não confirmada.

## Números

- **Testes:** `t/04-api/gestor/calendario.t` tem 12 subtestes. O vitest tem 241 arquivos e 2.028 testes, todos passando.
- **Auditoria de telas:** gestor-calendario 1 tela; rede-calendario 1,2 (desktop) e 1,5 (celular).
- **Com dados locais:** a escola 35245239 mostra uma relação atrasada, uma reunião e uma ação no prazo.

## Pendências

- **O prazo do Censo:** entra com a #1030, como mais uma fonte.
- **A grade do mês:** opcional no plano, ficou fora.
- **O link de assinatura do `.ics`:** fora, por decisão do developer.
