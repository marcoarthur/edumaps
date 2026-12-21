---
titulo: "O WhatsApp da rede"
publico: [rede]
modulo: gestor
nivel: intermediario
status: ativo
relacionadas: [contas-das-escolas, pedidos-da-rede]
funcionalidade: ../../funcionalidades/gestor/whatsapp-da-rede.md
ultima_revisao: 2026-12-21
---

# O WhatsApp da rede

> **Para quem:** a secretaria, com a conta de rede, que vai pagar as mensagens do WhatsApp das escolas.
> **Tempo de leitura:** ~6 min

## Em 30 segundos

A rede cadastra a conta do WhatsApp Business dela, testa a conexão e liga.
Daí em diante, as escolas da rede podem avisar as famílias das listas pelo
WhatsApp, por modelos aprovados na Meta. A Meta cobra a rede; o EduMaps mostra
o gasto estimado por mês e por escola.

## Antes de começar

Na Meta (Business Manager), a rede precisa de:

- uma **conta WhatsApp Business** com um número verificado;
- um **app** com o WhatsApp, o **token de acesso permanente** (de um usuário
  do sistema) e o **segredo do app**;
- os **modelos de mensagem** aprovados. Em cada modelo, o primeiro campo
  (`{{1}}`) é o nome da escola e o último é o link para sair da lista; os do
  meio a escola preenche. Exemplo de convocação de reunião:
  "A escola {{1}} convida para a reunião: {{2}}, {{3}}. Para sair da lista:
  {{4}}".

## Passo a passo

1. No **painel da rede**, clique em **"O WhatsApp da rede"** (ou abra
   `/rede/whatsapp`).
2. Em **A conta da Meta**, preencha a conta WhatsApp Business (WABA ID), o
   identificador do número, o token e o segredo do app.
3. Em **Os modelos aprovados na Meta**, escreva o nome de cada modelo
   (convocação de reunião, aviso de pesquisa, lembrete de prazo). Pode deixar
   um em branco.
4. Clique em **Guardar a conta**. O token e o segredo não aparecem mais; para
   trocá-los, escreva de novo.
5. Clique em **Testar a conexão**. A tela mostra o número e a situação de cada
   modelo (aprovado, em análise, recusado) e quantos campos a escola preenche.
6. Em **O aviso de entrega da Meta**, copie o **endereço** e o **token de
   verificação** para o app da Meta (WhatsApp › Configuração, campo
   *messages*). Sem isso, a rede não vê o gasto.
7. Clique em **Ligar para as escolas**.
8. **Como saber que deu certo:** a frase do alto diz "O WhatsApp da rede está
   ligado", e a escola vê "WhatsApp (da rede)" em **Enviar por**.

## Como ler sem errar

- **O gasto é estimado:** as mensagens que a Meta informou como cobradas,
  vezes o preço por categoria que a administração registrou. A fatura é a da
  Meta.
- **Sem preço registrado**, a tela mostra só quantas mensagens foram cobradas,
  nunca R$ 0.
- **Nem toda mensagem é cobrada:** a Meta não cobra algumas (por exemplo,
  dentro de uma conversa aberta pela pessoa).

## Limitações conhecidas

- Só modelos aprovados: não há texto livre pelo WhatsApp.
- As respostas das famílias chegam ao número da rede, no aplicativo da Meta.
- Trocar o token ou o número desliga o WhatsApp até testar de novo.
- A administração pode suspender o WhatsApp da rede; a rede vê o motivo.

## Privacidade

O token e o segredo ficam cifrados. Só recebe quem confirmou o telefone na
lista, e cada mensagem leva o link para sair. O telefone fica guardado no envio
só até ele terminar.

## Veja também

- [Os pedidos da rede às escolas](pedidos-da-rede.md)
- [As contas das escolas](contas-das-escolas.md)
