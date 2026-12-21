# Plano: o convite das escolas da rede em lote (#1042, OE-01)

**Origem:** a rodada OE (`docs/personas/publicos/avaliacoes/2026-12-21-ciclo-op-entregue.md`), achado da P2.
**Pergunta:** "como ponho as escolas da rede no EduMaps?"

**Hoje:** o convite é escola por escola, com o nome e o e-mail digitados, e devolve um link que a secretaria copia e manda por conta própria. As 437 redes com 50 escolas ou mais têm 40,5% das escolas municipais. A conta confirmada abre os pedidos, o Indique da rede e o assessor.

## Decisões do developer (21/12)

- **Entrega:** e-mail pela plataforma, por job, como o "esqueci a senha". A tela mostra, por conta, se o e-mail saiu ou falhou. O link individual de hoje continua.
- **Entrada:** colar da planilha (INEP, nome, e-mail e, opcional, cargo), separados por tab, ponto e vírgula ou vírgula. Uma prévia valida cada linha antes de convidar.
- **Escola que já tem conta** (confirmada, a confirmar ou convidada): a linha fica de fora, com o motivo. Uma segunda pessoa da escola segue pelo convite individual.

## O que se constrói

- **Prévia** (`POST /api/rede/escolas/convites/previa`, `{ texto }`): cada linha volta com `convidar` ou `fora` e o motivo:
  - INEP inválido;
  - escola fora da rede;
  - nome inválido (3 a 120);
  - e-mail inválido;
  - e-mail que já tem conta;
  - e-mail ou escola repetidos na lista;
  - escola que já tem conta (confirmada, a confirmar ou convidada).

  Uma linha de cabeçalho sem INEP é ignorada. O limite é de 500 linhas por envio.
- **Convidar** (`POST /api/rede/escolas/convites`, `{ texto }`):
  - refaz a prévia no servidor;
  - cria a conta confirmada de cada linha `convidar`, como o convite de hoje, com auditoria;
  - enfileira um e-mail por conta;
  - devolve o resultado por linha e os totais.

  Recusa (409) se o e-mail da plataforma não estiver configurado: sem ele, as contas nasceriam sem convite.
- **Job `rede_convite_email [{ gestor_id, rede_id }]`:**
  - o token nasce dentro do job (os argumentos ficam gravados no banco e só levam ids);
  - invalida o link anterior e manda o e-mail com o nome da escola, o município e a validade de 7 dias;
  - grava no convite `email_enviado_em` ou `email_erro`;
  - o histórico do canal guarda o corpo com o token mascarado.
- **Reenviar por e-mail** (`POST /api/rede/contas-escolas/:id/convite-email`): para a conta convidada que ainda não definiu a senha.
- **Change `rede_convites_email`:** duas colunas em `clean.rede_convites`, sem GRANT novo; a tabela já é interna.
- **Tela das contas das escolas:**
  - a seção "Convidar várias escolas", recolhida, com a caixa de colar, a prévia em tabela e o botão "Convidar N escolas";
  - na lista, a conta convidada diz "convite enviado por e-mail em …" ou "o e-mail falhou", com "Reenviar por e-mail".

## LGPD

- A lista colada não é guardada: a prévia e o convite processam o texto no pedido.
- Fica só o que o convite individual já grava: a conta (nome, e-mail, cargo) e a auditoria.
- O job leva só ids.
- O log não leva e-mail nem token.

## Testes e validação

- `t/04-api/rede/convites_lote.t`, com o SMTP simulado, a fila própria e o `ConfigSnapshot`:
  - a prévia com cada motivo;
  - o convite, o e-mail com o link que funciona e o reenvio;
  - a falha de SMTP;
  - os 409 e o 404 fora da rede;
  - que a lista não fica guardada.
- vitest da tela.
- Auditoria `--conta`, com a página das contas das escolas.
- Deploy local e no LXC. **Nenhum e-mail real:** o e-mail da plataforma no LXC não é ligado para esta validação.
