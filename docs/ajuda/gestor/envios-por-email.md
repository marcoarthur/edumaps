---
titulo: "Enviar e-mails, Telegram e WhatsApp para quem se inscreveu nas listas"
publico: [gestor]
modulo: gestor
nivel: intermediario
status: ativo
relacionadas: [lista-com-qr, contatos-e-grupos]
funcionalidade: ../../funcionalidades/gestor/envios-email.md
ultima_revisao: 2027-01-02
---

# Enviar e-mails, Telegram e WhatsApp para quem se inscreveu nas listas

> **Para quem:** gestor que quer avisar, convidar ou lembrar a comunidade inscrita nas listas da escola.
> **Tempo de leitura:** ~5 min

## Em 30 segundos

Você escreve o e-mail, escolhe uma lista (ou uma lista dinâmica), confere a
prévia e envia na hora ou agenda. Os e-mails saem aos poucos, dentro da cota
diária da escola, e cada um leva um link para a pessoa deixar de receber. Ao
final, uma frase diz a quantas pessoas o envio saiu, quantas falharam e
quantas ficaram de fora, com o atalho para ver quem falhou.

## Passo a passo

1. **Onde ir:** em **Listas e QR** (veja como chegar lá em
   [Listas com QR](lista-com-qr.md)), use **Envios** no topo da página. Para já
   começar com a lista escolhida, use **Enviar e-mail** na linha da lista (ou
   da lista dinâmica). Se pedir, entre com a sua conta de gestor. A página se
   chama **Envios às listas**.
2. **O que ver:** no topo, os limites de hoje: **Saldo de hoje**, **Enviados
   hoje**, **Cota diária** e **Máx. por envio**. Abaixo, **Envios**, com o
   estado de cada um (Rascunho, Agendado, Enviando, Pausado (cota do dia),
   Suspenso, Concluído, Cancelado). O filtro **Estado** mostra só um deles.
3. **Escrever:** clique em **+ Novo envio** e preencha:
   - **Enviar por**: **E-mail**, **Telegram** ou **WhatsApp (da rede)**. O
     Telegram só aparece quando o bot da plataforma está ligado, e só chega a
     quem confirmou o telefone pelo Telegram. O WhatsApp só aparece quando a
     rede da escola cadastrou o dela; aí, em vez da mensagem livre, escolha o
     **Modelo da mensagem** e preencha os campos (o nome da escola e o link
     para sair entram sozinhos), e o assunto vira só o título no histórico;
   - **Enviar para**: uma das **Listas** ou das **Listas dinâmicas**;
   - **Motivo**: Aviso, Informação, Pedido, Convite, Lembrete ou
     Alerta (aparece no rodapé do e-mail);
   - **Assunto** e **Mensagem**. Linha em branco separa parágrafos, `- item`
     vira lista e `**negrito**` vira negrito; o quadro **Como fica** mostra o
     resultado enquanto você digita.
   Use **Salvar rascunho** para continuar depois (na lista, o rascunho tem
   **Editar**).
4. **Conferir:** **Pré-visualizar** mostra o e-mail como será recebido, com o
   rodapé, e a **Estimativa** de destinatários (quantos saíram da lista e quantos
   estavam repetidos ficam de fora; no Telegram e no WhatsApp, também quantos
   não têm o telefone confirmado por ali). No WhatsApp, a prévia mostra o
   gasto estimado para a rede. **Enviar teste para mim** manda uma cópia para o
   e-mail da sua conta de gestor; no Telegram não há teste, confira a prévia.
5. **Enviar:** **Enviar agora**, ou **Agendar…**, escolha **Data e hora do
   envio** e clique em **Agendar**. Uma janela confirma quantas pessoas vão
   receber; confirme com **Enviar** ou **Agendar**.
6. **Acompanhar:** o envio abre sozinho no detalhe (na lista, use **Ver**). No
   alto, uma frase responde a quem chegou: "Saiu para 21 das 24 pessoas. 2
   falharam…". Agendado, ela diz quando sai; enviando, quantas já saíram. Se
   houve falha, **Ver quem falhou** mostra essas pessoas na tabela. Os
   números se atualizam enquanto o envio está agendado ou enviando, e os
   quadros com zero não aparecem. Em
   **Destinatários**, filtre por **Estado** (Pendentes, Enviados, Falharam,
   Cancelados, Saíram da lista, Dados removidos).
7. **Cancelar, se preciso:** **Cancelar envio** no detalhe, enquanto ele está
   agendado, enviando, pausado ou suspenso. Quem já recebeu não é afetado;
   quem ainda não recebeu não recebe mais.
8. **Como saber que deu certo:** o selo do envio vira **Concluído**, e a frase
   do detalhe diz a quantas pessoas ele saiu e quem ficou sem receber.

### Mandar só para parte das pessoas: listas dinâmicas

Em **Listas dinâmicas** (no topo de **Listas e QR** ou de **Envios**), use
**+ Nova lista dinâmica**: dê um **Nome**, marque as **Listas da escola**, e
filtre por **Estado do inscrito** (nenhum marcado = todos), **E-mail
confirmado** e **Inscritos desde**/**Inscritos até**. A prévia mostra quantos
destinatários com e-mail entram e uma amostra. Salve com **Salvar lista
dinâmica** e use **Enviar e-mail** na linha dela. Apagar uma lista dinâmica não
muda as listas nem os inscritos.

## Entendendo os números

- **Destinatários** é quem estava na lista **no momento do disparo**: quem se
  inscrever depois não recebe aquele e-mail.
- Cada endereço recebe **uma vez só**, mesmo que esteja em várias listas da
  lista dinâmica. Os repetidos aparecem na prévia e entram em **Ignorados**.
- **Ignorados** inclui quem saiu da lista (não recebe mais nada dela) e quem
  teve os dados removidos antes de receber.
- **Saídas** conta as pessoas que usaram o link de saída **a partir deste
  envio**.
- Recebem os inscritos com e-mail, **confirmados ou ainda pendentes de
  confirmação**. Para mandar só para quem confirmou, use uma lista dinâmica com
  **E-mail confirmado: Sim**.
- **Saldo de hoje** é a cota diária menos o que a escola já enviou hoje
  (horário de Brasília). O e-mail de teste não gasta cota.
- Não há contagem de aberturas nem de cliques: o sistema não rastreia isso.
  “Enviado” quer dizer que o e-mail saiu da plataforma, não que foi lido.

## Limitações conhecidas

- Texto simples: sem imagens, anexos ou modelos prontos de e-mail.
- Pelo WhatsApp, só os modelos que a rede aprovou na Meta, e só para quem
  confirmou o telefone. Se a rede desligar ou a administração suspender, o
  rascunho fica guardado e o envio espera.
- Pelo Telegram, a mensagem sai pelo bot da plataforma, com o nome da escola no
  topo, e só para quem confirmou o telefone pelo Telegram. Quem confirmou pelo
  WhatsApp não recebe pelo Telegram.
- A **cota diária** vale para as mensagens da escola, somando e-mail,
  Telegram e WhatsApp.
- Quem sai da lista sai do canal daquele envio: deixar o Telegram ou o
  WhatsApp não tira a pessoa dos e-mails.
- **Enviar agora** só passa se o envio couber no **Saldo de hoje**; se não
  couber, a mensagem pede para agendar. Um envio agendado precisa caber na
  cota diária inteira. Se, durante o envio, a cota acabar, ele fica **Pausado
  (cota do dia)** e continua sozinho no dia seguinte.
- Nenhum envio passa do **Máx. por envio**; divida a lista se precisar.
- O agendamento vai até 90 dias à frente.
- No máximo 5 e-mails de teste por rascunho.
- Falhas não são reenviadas automaticamente.
- Se a administração suspender os envios da escola, ou se o e-mail da
  plataforma estiver fora do ar, um aviso aparece no topo e os botões de envio
  ficam desligados (o rascunho continua possível).
- O gestor não pode desfazer a saída de alguém: só a própria pessoa, ao se
  inscrever de novo pelo QR.

## Privacidade

- Só recebe quem se inscreveu na lista com consentimento. Todo e-mail traz no
  rodapé o motivo de a pessoa o receber, um link para **deixar de receber
  mensagens daquela lista** (sem apagar os dados) e o link da página de
  privacidade.
- No detalhe do envio e na prévia das listas dinâmicas, os endereços aparecem
  **parcialmente ocultos**. Ao terminar ou cancelar um envio, a plataforma
  apaga os endereços guardados nele.
- Quem teve os dados removidos não recebe, mesmo que o envio já tenha começado.
- Escreva só o necessário: não coloque no e-mail dados de alunos ou de outras
  famílias.

## Perguntas frequentes

- **Por que o botão Enviar agora está apagado?** Os envios da escola estão
  suspensos, desligados pela administração ou o e-mail da plataforma está fora
  do ar. Veja o aviso no topo da página.
- **Alguém diz que não recebeu.** Abra o envio e procure a pessoa em
  **Destinatários**: pode ter **Falhado**, ter **Saído da lista** ou não ter
  e-mail na inscrição. Vale também pedir que olhe a caixa de spam.
- **Posso editar um envio já agendado?** Não. Cancele-o e crie outro.

## Veja também

- [Listas com QR para inscrição](lista-com-qr.md)
- [Contatos e grupos](contatos-e-grupos.md)
- Ficha da funcionalidade: [Envios por e-mail para listas](../../funcionalidades/gestor/envios-email.md)
