---
titulo: Envios para listas (e-mail e Telegram)
modulo: gestor
status: ativo
audiencia: [gestor, comunidade, administrador]
relacionadas: [listas-autoinscricao, canais-de-comunicacao, privacidade-lgpd, painel-configuracao, whatsapp-da-rede]
---

# Envios para listas (e-mail e Telegram)

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor · comunidade · administrador

## Resumo

A escola pode **escrever uma mensagem e enviá-la a quem se inscreveu** nas suas
listas, por **e-mail** ou pelo **Telegram** — na hora ou agendada —, com saída em ritmo controlado, limites
definidos pela administração, um link para cada pessoa deixar de receber e o
resultado de cada envio à vista do gestor.

## Para quem

Gestores escolares que precisam avisar, convidar ou lembrar a comunidade
(responsáveis, professores, parceiros) que se inscreveu pelo QR. Indiretamente,
a comunidade que recebe as mensagens e a administração da instalação, que
responde pelo bom uso do remetente.

## O que o sistema permite

- Gestor pode **escolher o canal** do envio: o **e-mail** ou o **Telegram**.
  Pelo Telegram, a mensagem sai pelo bot da plataforma, com o nome da escola no
  topo, e só chega a quem **confirmou o telefone pelo Telegram**; a prévia diz
  quantos da lista ficam de fora por não ter o Telegram confirmado. O canal
  aparece na lista e no detalhe de cada envio.
- Gestor pode **compor um e-mail** (assunto, texto com formatação simples e o
  motivo da mensagem: aviso, informação, pedido, convite, lembrete ou alerta),
  guardá-lo como rascunho e editá-lo antes de enviar.
- Gestor pode **pré-visualizar** o e-mail exatamente como será recebido (com o
  rodapé que explica por que a pessoa o recebe) e ver **quantas pessoas** vão
  recebê-lo antes de confirmar.
- Gestor pode **mandar uma cópia de teste para si mesmo**, sem consumir a cota
  da escola.
- Gestor pode enviar para **uma lista** ou para uma **lista dinâmica** — um
  recorte salvo sobre os inscritos das listas da escola (por exemplo,
  "confirmados das listas do 8º e do 9º ano", filtrando por estado da
  confirmação, e-mail confirmado e período de inscrição), com prévia da
  contagem e de uma amostra com os endereços parcialmente ocultos.
- Gestor pode enviar **agora** ou **agendar** para uma data e hora (até 90 dias
  à frente), e **cancelar** um envio agendado ou em andamento: quem ainda não
  recebeu não recebe mais.
- Sistema pode enviar **uma única vez por endereço**, mesmo quando a pessoa está
  em mais de uma lista do recorte, e não enviar a quem **saiu da lista** ou
  teve os dados removidos.
- Sistema pode **fixar os destinatários no momento do envio**: quem se inscrever
  depois não recebe aquela mensagem.
- Sistema pode entregar os e-mails **aos poucos, em fila**, no ritmo e na cota
  diária definidos pela administração. Um envio que não cabe no saldo do dia
  é recusado antes de começar; se a cota acabar com o envio já em andamento,
  ele **pausa e retoma no dia seguinte** sozinho.
- Gestor pode acompanhar cada envio **ao vivo** e ver o resultado: quantos
  destinatários, quantos enviados, quantas falhas, quantos ignorados e quantas
  pessoas saíram da lista a partir dele, com a situação de cada destinatário
  (endereços parcialmente ocultos).
  Uma frase no alto responde a quem chegou, conforme o estado (quando sai, quantas já
  saíram, a quantas chegou e quantas falharam), com o atalho para ver quem
  falhou.
- Gestor pode ver o **saldo da cota do dia** e é avisado quando a escola está
  **suspensa** pela administração ou quando o e-mail da instalação não está
  disponível.
- Destinatário pode **deixar de receber mensagens daquela lista** por um link
  presente em todo e-mail — e o próprio programa de e-mail pode oferecer o
  descadastro em um clique —, sem apagar seus dados.
- Administração pode **limitar o volume** (ritmo, cota diária por escola e teto
  de destinatários por envio) e **suspender ou reativar** os envios de uma
  escola, com o motivo registrado.

## Valor

Fecha o ciclo das listas por QR: a escola coleta os contatos com consentimento
e passa a **falar com a comunidade por um canal próprio**, com rastro do que foi
enviado e sem depender de ferramentas externas. Os limites e a suspensão
protegem a reputação do remetente da instalação; o link de saída e a ausência
de rastreio de abertura e de clique respeitam quem recebe.

## Nota

O envio é em texto simples, sem anexos e sem medir aberturas ou cliques. Pelo
e-mail, recebem os inscritos com e-mail — confirmados e ainda pendentes de
confirmação —; a lista dinâmica permite restringir a quem já confirmou. Pelo
Telegram, só quem confirmou o telefone pelo Telegram, e não há envio de teste.
A saída da lista vale para o canal do envio: quem sai do Telegram continua
recebendo os e-mails, e o contrário. O WhatsApp sai pela conta da rede de
ensino, por modelo aprovado (ver [O WhatsApp da rede](whatsapp-da-rede.md)).
Modelos reutilizáveis de e-mail e nova tentativa automática de falhas estão
previstos.

## Relacionadas

- [Listas com autoinscrição por QR](listas-autoinscricao.md)
- [Canais de comunicação](../plataforma/canais-de-comunicacao.md)
- [Privacidade e LGPD](../plataforma/privacidade-lgpd.md)
- [Painel de Configuração](../plataforma/painel-configuracao.md)
