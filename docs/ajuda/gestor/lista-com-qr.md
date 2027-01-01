---
titulo: "Listas com QR para a comunidade se inscrever"
publico: [gestor]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [envios-por-email, contatos-e-grupos, pesquisa-publica]
funcionalidade: ../../funcionalidades/gestor/listas-autoinscricao.md
ultima_revisao: 2027-01-01
---

# Listas com QR para a comunidade se inscrever

> **Para quem:** gestor que quer reunir contatos de responsáveis, professores ou parceiros sem cadastrar um a um.
> **Tempo de leitura:** ~5 min

## Em 30 segundos

Crie uma lista com nome, escolha o que ela coleta (telefone, e-mail, os dois
ou qualquer um) e gere um QR code com link. Quem lê o QR se inscreve pelo
celular, sem criar conta e aceitando o termo de consentimento. Você vê os
inscritos, acompanha quanto o QR converte e, depois, manda e-mails para a
lista.

## Passo a passo

1. **Onde ir:** a página **Listas e QR** abre pela agenda de contatos: no
   **Painel do Gestor**, **👥 Comunidade** > **📅 Reuniões da escola** → **Agenda** → **Listas e
   QR →**. Se pedir, entre com a sua conta de gestor.
2. **Criar a lista:** **+ Nova lista**. Dê um nome (ex.: “Responsáveis 6ºA”),
   uma descrição opcional, escolha **Coletar** (**Telefone**, **E-mail**,
   **Ambos** ou **Qualquer um**) e, se quiser, marque **Exigir confirmação**
   (do telefone, do e-mail ou dos contatos, conforme a coleta). Clique em
   **Criar lista**.
3. **Gerar o QR:** na linha da lista, **Gerar QR**. Opcionalmente defina
   **Válido até** e **Limite de inscrições**, e clique em **Gerar QR code**.
   A janela mostra o QR, o **Link de inscrição** com **Copiar link**, os
   **Usos** e quando **Expira em**.
4. **Divulgar:** mostre o QR na tela, cole o link nos canais oficiais da escola
   ou imprima o cartaz: na janela do QR ativo, **Imprimir cartaz** abre uma
   página A4 com o nome da escola e da lista, a descrição, o QR, o link, o
   prazo e o aviso de privacidade. O botão **Imprimir cartaz** dessa página usa
   a impressão do navegador, que também salva em PDF. O cartaz não mostra
   quantas pessoas se inscreveram nem o nome de ninguém.
5. **Ver quem se inscreveu:** **Inscrições** na linha da lista. A tabela mostra
   nome, telefone e/ou e-mail, quando, o estado da confirmação e selos como
   **Saiu dos envios**. Filtre por **Estado** (Confirmados, Parciais,
   Pendentes, Não exigida). Aqui você também muda o que a lista coleta e se
   ela exige confirmação.
6. **Ver se o QR funciona:** aba **Funil** (ao lado de **Inscrições**). Escolha
   7, 30 ou 90 dias e veja **Acessos ao QR**, **Inscrições**, **Confirmados** e
   **Saídas**, com as taxas de conversão e um gráfico dia a dia.
7. **Encerrar ou trocar o QR:** em **Ver QR**, **Revogar QR** desliga o link na
   hora; **Gerar novo QR (o atual deixa de funcionar)** troca o link.
8. **Como saber que deu certo:** a linha da lista mostra **QR ativo**, com o
   prazo e as vagas quando houver (ex.: “QR ativo até 31/01 · 40 de 60
   inscrições”), e, depois das primeiras inscrições, o número de contatos
   sobe.

Para mandar e-mail à lista, use **Enviar e-mail** na linha dela — veja
[Enviar e-mails para quem se inscreveu nas listas](envios-por-email.md).

## Entendendo os números

- **Usos** é quantas inscrições entraram pelo QR atual; com limite, aparece
  como “usos / limite”.
- **Estado do inscrito:** **Confirmado** (todos os contatos confirmados),
  **Parcial** (um contato confirmado, outro não), **Pendente** (ainda não
  confirmou) ou **Não exigida** (a lista não pede confirmação). O telefone é
  confirmado pelo Telegram ou por código no WhatsApp; o e-mail, por código
  enviado por e-mail.
- Quem não concluiu a confirmação **continua na lista** como pendente.
  O selo **conflito** marca quem tentou confirmar um número que não era o seu.
- No funil, **Confirmados** aparece como “—” quando a lista não exige
  confirmação: não é zero, é que não se aplica. O mesmo vale para uma taxa sem
  base de cálculo.
- **Acessos ao QR** conta as aberturas da página de inscrição por dia, não
  pessoas diferentes.
- Quem já estava inscrito com o mesmo telefone não vira um contato repetido.

## Limitações conhecidas

- O cartaz só sai com o QR ativo. Com o QR vencido, esgotado ou revogado,
  gere um novo antes de imprimir.
- Se a página avisa que **as inscrições por QR estão desligadas na
  plataforma**, o link não abre para as famílias, mesmo com o QR gerado: a
  administração liga as inscrições no Painel de Configuração. Até lá, não
  divulgue o QR nem imprima o cartaz.
- O QR de uma lista é só para **inscrição**. Pesquisas têm o próprio link,
  gerado ao publicar (veja [Pesquisa com a comunidade](pesquisa-publica.md)).
- Um QR **expirado** ou **esgotado** não aceita mais inscrições; gere um novo.
- Muitas inscrições seguidas **do mesmo celular ou da mesma rede** no mesmo QR
  são freadas por alguns segundos (“Muitas inscrições por este link. Tente
  novamente em instantes.”). Pessoas diferentes, cada uma no seu celular, não
  se atrapalham. Se a escola usa um único computador para inscrever várias
  pessoas, espere alguns segundos entre uma e outra.
- Você não pode desfazer o **Saiu dos envios** de alguém: só a pessoa, ao se
  inscrever de novo pelo QR.
- Não há atalho direto do Painel do Gestor para **Listas e QR**: o caminho é
  pela agenda de contatos.

## Privacidade

- As inscrições têm **nome, telefone e e-mail**: dados pessoais. Só o gestor
  da escola vê a lista, e quem se inscreve aceita o termo de consentimento e
  pode ler a política de privacidade antes de enviar.
- **O QR leva só ao link de inscrição**: ele não contém nome nem dado de
  ninguém. Mesmo assim, afixe cartazes em locais onde faça sentido para a
  finalidade da lista.
- **Remover um inscrito** (botão **Remover** na tabela, com motivo opcional)
  apaga nome, telefone e e-mail daquela pessoa de **todas** as listas da
  escola. Não pode ser desfeito. A seção **Exclusões** guarda só o histórico,
  com datas e quantidades, sem dados pessoais.
- Cada inscrito recebe um link pessoal para **remover os próprios dados** sem
  precisar pedir à escola.
- O funil conta acessos por dia, sem guardar quem abriu a página.
- Excluir uma lista não apaga os contatos: eles ficam na agenda da escola.

## Perguntas frequentes

- **Qualquer um pode se inscrever?** Sim, quem tem o link ou o QR, enquanto ele
  estiver ativo. Use **Válido até** e **Limite de inscrições** para restringir,
  e **Revogar QR** para encerrar.
- **Uma família pediu para sair.** Se for só dos e-mails, ela mesma usa o link
  no rodapé do e-mail. Se pediu para apagar os dados, use **Remover** na
  tabela de inscrições.

## Veja também

- [Enviar e-mails para quem se inscreveu nas listas](envios-por-email.md)
- [Contatos e grupos](contatos-e-grupos.md)
- [Glossário](../_glossario.md)
- Ficha da funcionalidade: [Listas com autoinscrição por QR](../../funcionalidades/gestor/listas-autoinscricao.md)
