# Nota técnica 374: o Telegram e o WhatsApp da rede nas listas da escola (#1032)

Ciclo de 2026-12-21, depois da nota 373. É a quarta issue do ciclo da gestão
(rodada OP, OP-06). A pergunta é "como aviso as famílias pelo canal que elas
leem, sem usar o meu celular?" (P1), com a condição da P2: "quero ver o custo
antes de ligar". O plano está em
[`docs/design/2026-12-21-whatsapp-telegram-da-rede.md`](../../design/2026-12-21-whatsapp-telegram-da-rede.md).
PRs #1037 (fase 1) e #1038 (fase 2), mergeados com o OK do developer.

**Decisões do developer (20 e 21/12):**
- duas fases, dois PRs;
- a rede paga, e cadastra a própria conta da Meta na tela dela;
- o gasto é a contagem das mensagens cobradas vezes a tabela de preço que o admin registra;
- o Telegram sai pelo bot público da instalação.

## O que foi construído

- **Fase 1, o Telegram** (change `canal_envios_telegram`):
  - o envio para as listas ganha o canal; o Telegram reaproveita a fila, a cota, o agendamento e o histórico do e-mail;
  - recebe só quem confirmou o telefone pelo Telegram (tem o `chat_id`); a mensagem leva o nome da escola no topo e o link de saída;
  - a saída da lista passa a ser por canal.
- **Fase 2, o WhatsApp da rede** (change `rede_whatsapp`):
  - `clean.rede_whatsapp_contas` e `clean.rede_whatsapp_modelos`, sem GRANT ao leitor;
  - `EduMaps::Model::WhatsAppRede`: a cifra, o teste da conexão, ligar, suspender, o modelo da escola, o webhook e o gasto;
  - `EduMaps::WhatsApp::Graph`: o cliente mínimo da Graph API (o número, o modelo, enviar por modelo);
  - as rotas da rede (`/api/rede/whatsapp`), do admin (`/api/admin/canais/whatsapp-redes`) e o webhook público (`/api/canais/whatsapp/webhook/:vt`);
  - o preço por categoria no Painel (`canais.whatsapp_rede.preco_*`);
  - as telas `/rede/whatsapp`, o modelo e os campos no compositor da escola e a lista das redes no Painel.

## Decisões de design

- **O endereço é por canal, o hash também.** A coluna `email_hash` guarda o hash do e-mail, de `tg:<chat_id>` ou de `wa:<telefone>`. O dedupe e a saída da lista seguem iguais para os três canais.
- **O contrato dos modelos:** `{{1}}` é o nome da escola, o último é o link de saída, os do meio a escola preenche. Assim toda mensagem tem o link de saída, mesmo pelo modelo da Meta.
- **O token e o segredo do app são cifrados com a chave mestra**, como os segredos do Painel, e nunca voltam à tela. Credencial nova desliga o envio até testar de novo.
- **O webhook é da rede:** o `verify_token` aleatório na URL identifica a conta; a assinatura `X-Hub-Signature-256` usa o segredo do app dela. Só mudam mensagens do número da conta e de escolas da própria rede.
- **O status não regride, e "cobrada" só passa a verdadeiro.** A Meta manda os eventos fora de ordem.
- **Sem preço, só a contagem.** Uma categoria sem preço tira o valor do mês inteiro, para não mostrar um R$ parcial.
- **Rede suspensa ou desligada:** a escola ainda escreve o rascunho (como no e-mail suspenso), mas o envio espera.

## O que se aprendeu

- **A regex do Postgres não repete mais de 255 vezes.** O CHECK `{1,512}` passou no `sqitch` e quebrou no primeiro INSERT. Corrigido com `+` e `length()`, revertendo só a change no banco local.
- **Os testes que usam o Minion não rodam no host** (a versão do Minion local é mais antiga que o esquema). Dois deles comparavam o JSON exato e só o CI viu o campo novo (`canal`, `sem_canal`).

## Números

- **Testes:**
  - `envio_telegram.t` (5 subtestes) e `whatsapp_rede.t` (11 subtestes), com o bot e a Graph API falsos;
  - vitest: 250 arquivos e 2.062 testes.

  O CI passou depois de dois ajustes de expectativa.
- **Auditoria das telas de conta:** 26/26. `rede-whatsapp`: 1,4 tela no computador e 2 no celular (teto 2,5 e 4).

## Pendências

- **Validar com uma conta real da Meta** (a rede do piloto), sem enviar a pessoas reais sem o aceite.
- **As respostas pelo WhatsApp** ficam no aplicativo da Meta da rede.
- **O valor real lido da Meta** (a API de análise) fica de fora.
