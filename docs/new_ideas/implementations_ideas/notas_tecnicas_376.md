# Nota técnica 376: o convite das escolas em lote, por e-mail (#1042)

Ciclo de 2026-12-21, depois da nota 375. Primeiro achado da rodada OE
(OE-01, P2): numa rede com dezenas ou centenas de escolas, convidar uma
diretora por vez, copiando um link e mandando por fora, não fecha a
primeira semana do piloto. Na base do LXC, 437 redes têm 50 escolas ou mais
(40,5% das escolas municipais), e nenhuma conta de escola está confirmada.
PR #1045, mergeado com o OK do developer. O plano está em
[`docs/design/2026-12-21-convite-em-lote.md`](../../design/2026-12-21-convite-em-lote.md).

**Decisões do developer (21/12):**
- a entrega pelo e-mail da plataforma, como no "esqueci a senha": a tela diz, por conta, se o e-mail saiu ou falhou, e o link individual continua;
- a entrada é colar da planilha (INEP, nome, e-mail e, opcional, cargo), com uma prévia que valida cada linha;
- a escola que já tem conta (confirmada, a confirmar ou convidada) fica de fora com o motivo: a segunda pessoa da escola vai pelo convite individual.

## O que foi construído

- **A prévia** (`rede_escolas_lote_previa`):
  - separa por tab, `;` ou `,`; ignora o cabeçalho (a primeira linha sem 8 dígitos no primeiro campo); aceita até 500 linhas;
  - cada linha "convida" ou fica "de fora" com um motivo e o texto dele;
  - os motivos, na ordem: INEP inválido, fora da rede, escola repetida, nome, e-mail ou cargo inválido, e-mail repetido, escola que já tem conta, e-mail que já tem conta;
  - a escola com conta vem antes do e-mail com conta, para que colar a lista de novo diga "já convidada", e não "e-mail já tem conta".
- **O convite** (`rede_escolas_lote_convidar`):
  - refaz a prévia no servidor e não confia na do navegador;
  - cria cada conta confirmada numa transação própria, com a auditoria `escola_conta_criada` (`lote: true`);
  - se o e-mail ganhou conta entre a prévia e o convite, a linha volta "de fora", sem derrubar o lote.
- **O e-mail** (`EduMaps::Task::RedeConvite`, task `rede_convite_email`):
  - o token nasce no job e invalida o anterior; os argumentos levam só os ids;
  - o corpo leva o nome da escola, o município e a validade de 7 dias;
  - o histórico do canal guarda o corpo com o token mascarado; o log não tem e-mail nem token;
  - grava no convite `email_enviado_em` ou `email_erro` (change `rede_convites_email`).
- **As rotas:** a prévia; o convite (409 sem o e-mail da plataforma pronto, isto é, ligado, com SMTP, remetente e URL pública); o reenvio por conta.
- **A tela:**
  - "Convidar várias escolas de uma vez", recolhida, acima da lista das contas: o campo, "Conferir a lista", a tabela por linha, "Convidar N escolas";
  - sem o e-mail da plataforma, o aviso e o botão desligado;
  - na conta convidada, "Convite enviado por e-mail em …" ou "O e-mail do convite falhou", e "Reenviar por e-mail".

## Testes e validação

- `t/04-api/rede/convites_lote.t`: os 11 motivos, a outra rede, o limite de linhas, o 409 sem e-mail, o e-mail com o link válido e o nome da escola, o histórico sem o token, o colar de novo, a falha do SMTP e o reenvio, e as linhas de fora fora do banco e da auditoria.
- Com os 30 arquivos vizinhos: 513 testes. Vitest de `rede` e `gestor`: 111 arquivos. Auditoria da conta: 32/32 (`rede-escolas` com 1,3 de 1,5 telas no celular). CI verde.
- Deploy local e no LXC. No LXC o e-mail da plataforma não está configurado: a prévia funciona e o convite fica bloqueado com o aviso, e nenhum e-mail real saiu.

## Achado de engenharia

Os testes que usam o Minion rodam no host contra o **banco de fixtures do CI**
(`EDUMAPS_DB_PORT=55432 EDUMAPS_DB_NAME=edumaps_ci ...`), não só no CI: o
Minion do host cria lá o schema na versão dele. Contra o Postgres do Docker
eles falham com "Active version 26 is greater than the latest version 25".

## Pendências

- Para mandar convites no produto, a administração precisa configurar o e-mail da plataforma no LXC.
- O retorno do provedor (bounce) não é lido: "saiu" quer dizer que o SMTP aceitou.
- A rodada OE segue com #1043 (a autoavaliação no documento do conselho) e #1044 (as vias medidas por padrão, o dia da autoavaliação no calendário, o texto da tela da rede).
