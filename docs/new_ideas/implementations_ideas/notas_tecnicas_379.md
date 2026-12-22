# Nota técnica 379: o convite vencido na lista e o reenvio em lote (#1048)

Ciclo de 2026-12-22, depois da nota 378. Primeiro achado da rodada CV
(CV-01, P2, "atrapalha"): o link do convite vale 7 dias, e depois disso a
lista das contas não dizia que ele tinha vencido; o reenvio era escola por
escola. PR #1051, mergeado com o OK do developer.

## O que foi construído

- **A lista das contas** (`rede_contas_escolas`):
  - na conta convidada, `convite_vencido` (sem link aberto e válido) e `convite_expira_em` (a validade do último link aberto);
  - nos totais, `convites_vencidos`; na resposta, `email_pronto`.
- **O reenvio em lote** (`POST /api/rede/contas-escolas/convites-vencidos/reenviar`):
  - `rede_convites_vencidos` reaproveita a própria lista, para a regra ser a mesma: escolas da rede, conta convidada (sem senha, não recusada), sem link válido;
  - um e-mail por conta na fila do convite (`rede_convite_email`, #1042): o token nasce no job e invalida o anterior;
  - 409 sem o e-mail da plataforma.
- **A tela:**
  - "O link venceu em …" (ou "Sem link válido") na conta;
  - o aviso "N convites com o link vencido" acima da lista, com "Reenviar a todas as N"; depois, "N convites reenviados";
  - sem o e-mail da plataforma, o botão desligado e o caminho do link manual.

## Decisões

- **Reenviar só os vencidos**, não todos os convidados: o link ainda válido não é trocado sem pedido (o reenvio individual segue para isso).
- **Sem novo prazo nem lembrete automático:** a secretaria decide quando reenviar; um lembrete automático mandaria e-mail sem ação de ninguém.

## Testes e validação

- `t/04-api/rede/convites_lote.t`: o subteste do convite vencido (a conta e a data, o total, a outra rede não reenvia, só a vencida recebe, o total zera, 401, 409 e o aviso).
- **O CI pegou** o `t/04-api/rede/contas_escolas.t`, que compara os totais por inteiro e não conhecia `convites_vencidos`; corrigido no PR. Lição: campo novo em resposta comparada por inteiro → rodar a pasta da API (`prove -l -j4 t/04-api/rede/`) contra o banco de fixtures antes do push.
- Vitest de `rede`: 31 arquivos (3 casos novos). Auditoria da conta: 32/32. CI verde.
- Deploy local e no LXC (no LXC não há conta de rede; a tela sem convites não mostra o aviso).

## Pendências

- A rodada CV segue com #1049 (as mensagens da diretora) e #1050 (o ano do documento do conselho, antes de janeiro).
