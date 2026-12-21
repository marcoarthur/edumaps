# Plano: o Telegram e o WhatsApp da rede nas listas da escola (#1032)

Da rodada OP ([avaliação](../personas/publicos/avaliacoes/2026-12-20-proximo-ciclo-gestao.md), OP-06).

**As perguntas:**
- "como convoco a reunião no WhatsApp sem usar o meu número?" (P1);
- "quanto a rede gasta com isso, por mês e por escola?" (P2, condição para ligar).

**As decisões do developer:**
- **a rede paga o WhatsApp** (20/12): o número e a cobrança da Meta são da rede;
- **o Telegram vem primeiro** (11/10);
- **21/12:**
  - duas fases, cada uma com o seu PR;
  - a própria rede cadastra a conta da Meta na tela dela;
  - o gasto é a contagem das mensagens cobradas vezes a tabela de preço;
  - o Telegram sai pelo bot público da instalação.

## O que existe e se reaproveita

- **O envio por e-mail** (`canal_envios`):
  - o rascunho, o agendamento e o cancelamento;
  - os destinatários fixados no disparo, sem repetir endereço;
  - a fila em lotes (`canais_envio`) e a cota diária por escola;
  - a suspensão pelo admin, o histórico (`canal_mensagens`) e o resultado.
- **Os descadastros já são por canal** (`canal_optouts.canal`).
- **A confirmação do telefone** nas listas:
  - pelo Telegram, guarda o `telegram_chat_id` da pessoa, e o bot da instalação consegue escrever para ela;
  - pelo WhatsApp, por um código enviado por modelo.
- **Os canais** `Channel::Telegram` e `Channel::WhatsApp` (`cloud`). Hoje usam uma única conta da instalação, e só para a confirmação.
- **A cifra dos segredos** (AppConfig, com a chave mestra).

## Fase 1: o Telegram (gratuito)

1. **Dados** (migração nova; nada é editado nas changes já deployadas):
   - `canal_envios.canal` passa a aceitar `telegram`;
   - `canal_envio_destinatarios` ganha o endereço do canal (o `chat_id`), em claro só enquanto o envio não termina, como o e-mail;
   - o `email_hash` vira o hash do endereço do canal (o comentário muda; a coluna fica).
2. **Quem recebe:** só quem confirmou o telefone **pelo Telegram** e tem o `chat_id`. Os demais contam como "sem Telegram" na prévia, sem virar falha.
3. **A mensagem:**
   - o texto livre, com o nome da escola no topo;
   - o rodapé "por que recebo" e o comando para sair daquela lista (`/sair` com um código), que grava o descadastro do canal.
4. **Fila e cota:** as mesmas do e-mail, no ritmo que o Telegram aceita (até 30 mensagens por segundo no bot; a cota diária da escola vale igual).
5. **A tela:** no compositor de envio, a escolha do canal (e-mail ou Telegram), com a prévia "N recebem pelo Telegram, M não têm Telegram".

## Fase 2: o WhatsApp da rede

1. **A conta da rede** (`/rede/whatsapp`, só a conta de rede):
   - a secretaria cadastra o token, o número (`phone_number_id`) e a conta WhatsApp Business;
   - o token fica cifrado com a chave mestra e nunca volta à tela;
   - "Testar a conexão" lê o número na Meta antes de ligar;
   - o admin pode suspender a rede, como já suspende uma escola.
2. **Os modelos** (aprovados na Meta pela rede):
   - **quais:** convocação de reunião, aviso de pesquisa e lembrete de prazo;
   - **como entram:** a rede informa o nome e o idioma de cada um; o EduMaps lê na Meta se está aprovado e qual a categoria (utilidade ou marketing);
   - **o que a diretora preenche:** só os campos do modelo, por exemplo a data, o local e o link. Fora da janela de 24 h a Meta não aceita texto livre.
3. **Quem recebe:** só quem confirmou o telefone, por qualquer via. A escola só envia se a rede dela tem o WhatsApp ligado; a escola de rede sem conta não vê a opção.
4. **O gasto** (por mês e por escola):
   - a Meta informa, a cada mensagem, se ela foi cobrada e a categoria (o webhook de status);
   - o EduMaps conta e multiplica pelo **preço por categoria** que o admin registra no Painel, a partir da tabela publicada da Meta;
   - **antes de enviar**, a diretora e a rede veem a estimativa (destinatários × preço);
   - tudo é rotulado "estimativa": a fatura é a da Meta;
   - sem preço registrado, mostra só a contagem, nunca R$ 0.
5. **O que a rede vê:** em `/rede/whatsapp`, o gasto do mês e dos meses anteriores, por escola, com quantas mensagens foram cobradas.

## Telas e textos

- **A escola:** o compositor ganha o canal, com a frase de quantos recebem por ele. O histórico do envio mostra o canal.
- **A rede:** `/rede/whatsapp` abre pela frase-resposta: "O WhatsApp da rede está ligado; em dezembro, R$ X estimados em N mensagens de M escolas" (ou "desligado: o que falta para ligar").
- **A auditoria:** entradas novas com teto.

## O que fica de fora

- **Texto livre no WhatsApp:** a Meta não aceita fora da janela de 24 h.
- **Receber respostas pelo WhatsApp:** fica para depois. A resposta da pessoa chega ao número da rede, no aplicativo da Meta.
- **O valor real lido da Meta:** a API de análise exige permissões extras e não separa por escola.

## Testes e verificação

- **Backend:**
  - **a fase 1:** o Telegram com o canal falso dos testes;
  - **a fase 2:**
    - a cifra do token;
    - a leitura do modelo e o envio por modelo, com respostas da Meta simuladas;
    - o webhook de status (a assinatura e o que foi cobrado);
    - o gasto por mês e por escola.
- **Frontend:** vitest do compositor e da tela da rede.
- **Gerais:** a auditoria, o `leitor_grants` e o `inep_teste_unico`.
- **LGPD:** as tabelas novas (a conta da rede e o gasto) ficam **sem GRANT** ao leitor e na lista de sensíveis.
- **Nada é enviado de verdade:** nenhum teste nem validação envia mensagem a pessoa real. O canal `cloud` não é ligado no LXC sem o developer pedir.

## Documentação

- **Fichas:** `canais-de-comunicacao` (a nota "só por e-mail" cai) e `envios-email`, que vira "envios para listas".
- **Ajudas:** a do envio (diretora) e uma nova, "O WhatsApp da rede" (rede).
