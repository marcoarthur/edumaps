---
titulo: Assessor do gestor
modulo: gestor
status: ativo
audiencia: [gestor, secretaria]
relacionadas: [dinheiro-da-escola, normas-do-pdde, plano-de-manutencao, painel]
---

# Assessor do gestor

> Módulo: `gestor` · Status: 🟢 ativo · Público: `gestor`, `secretaria`

## Resumo

O sistema lê o perfil da escola (o dinheiro do PDDE, o plano, a manutenção, a
prestação de contas e a pendência no FNDE) e aponta o que merece atenção, com o
dado e o ano que dispararam cada apontamento. Aponta, não prescreve.

## Para quem

O gestor da escola (P1), que hoje precisa juntar o que está espalhado em várias
telas; e, no agregado, a secretaria (P2).

## O que o sistema permite

- Numa escola de rede com conta de rede, mostrar os apontes só à conta que a
  secretaria confirmou (ou convidou) como da escola (#897); até lá, o cartão
  diz que a conta espera a confirmação, e o resumo por e-mail não traz os
  apontes.

- Ler o perfil da escola numa visão só, com a fonte e o ano de cada dado (Censo,
  IVET, INSE, IDEB, matrículas, PDDE, manutenção e prestação de contas).
- Apontar o dinheiro do PDDE sem gasto registrado: "parado" só para a escola
  que registra o PDDE no plano; para a que não registra, o convite a registrar.
- Apontar as necessidades essenciais de manutenção sem fonte de recurso quando
  a escola recebeu PDDE de custeio ou de capital.
- Avisar, a até 60 dias do prazo da prestação de contas (o da rede ou, sem ele,
  o fim do exercício), das ações do PDDE sem consulta às normas ou com a vedação
  ainda sem a escolha do gestor.
- Avisar da pendência no FNDE, dizendo se é da escola ou da rede.
- Apontar quando a escola tem alunos da educação especial e o Censo não declara
  o material pedagógico nem a sala de atendimento especializado, com a
  matrícula e o ano do dado, e trazer essas faltas ao plano de manutenção sem
  o gestor abrir a tela.
- Mostrar, quando a escola recebeu o PDDE Escola e Comunidade, como montar e
  contratar as ações do Projeto de Formação: o valor e a ordem de grandeza por
  ação, quem contrata e quem assina (a UEx com três orçamentos; a secretaria na
  parceria com associações), o que pedir no orçamento, as vedações que o
  sistema não confere e o que pode ter custo zero, como a visita guiada a um
  equipamento público do entorno (que o próprio cartão levanta, se o entorno
  da escola ainda não foi levantado). Lista as associações de cultura, esporte e
  educação a até 3 km, pela distância e com a busca pelo nome, a partir do
  cadastro público de CNPJ; não indica nenhuma organização. Com menos de três
  perto, diz o que a norma prevê para menos de três orçamentos e mostra, à
  parte, as mais perto até 20 km e o total do município; a escola sem
  localização no cadastro vê as do município, sem distância. Cada associação
  pode ser registrada nas Relações institucionais com um clique, com o CNPJ e
  a relação de parceria (#989).
- Avisar a janela de adesão aberta a um programa do PDDE, informada pela rede
  ou pela administração, à escola que atende aos critérios ou depende da
  adesão da rede, com o prazo e o link do aviso oficial.
- Apontar os programas do PDDE que a escola não recebeu e a que pode aderir, pelos
  critérios das normas conferidos pelo Censo e pelo PDDE Info, dizendo o que
  depende da adesão da rede.
- Mostrar, nos avisos de pendência e de prazo, o que as normas do PDDE preveem
  quando a prestação de contas falta ou tem pendência, com o link oficial.
- Apontar quando as ações do PDDE no plano somam mais custeio ou mais capital
  do que a escola recebeu na categoria no ano, com as ações sem natureza à parte.
- Guardar o rastro de cada apontamento: a versão das regras, os dados que o
  dispararam e a data; o que deixa de valer é encerrado, não apagado.
- Mostrar no painel da escola, em "O que merece atenção", no máximo três
  apontamentos pelo prazo (sem nota), e os demais em "ver todos". Sem prazo, a
  ordem é fixa: primeiro a pendência no FNDE, depois o que a escola resolve e,
  por último, os convites. Os programas que só dependem da rede ficam em
  "ver todos", com a pergunta a fazer à secretaria.
- Dizer, no aviso de pendência no FNDE, quando a escola não recebeu pagamento
  do PDDE no exercício da pendência.
- Transformar o apontamento em ação do plano (com a fonte e a natureza
  sugeridas e a origem no histórico da ação), em necessidade de manutenção, ou
  dispensá-lo com o motivo; o dispensado não volta enquanto o dado não mudar.
- Levar os apontamentos novos ao resumo diário, no mesmo e-mail dos prazos do
  plano, sem repetir o que já foi enviado.
- Mostrar, nos apontamentos do dinheiro do PDDE, o que a norma permite: os
  trechos das resoluções das destinações que a escola recebeu (a própria da
  destinação ou, sem ela, a regra geral), com o link oficial, e a vedação que
  a escola já consultou para uma necessidade.
- Manter o apontamento fora da prestação de contas como fundamento da despesa.
- Mostrar à secretaria, na visão da rede, os apontamentos de cada escola e o
  desfecho que a escola deu (inclusive "ainda não viu" e "sem resposta"),
  com o aviso quando a rede não informou o prazo da prestação de contas, o
  resumo por tipo de apontamento e, na pendência no FNDE, quantas escolas
  têm pendência da própria escola e quantas da rede.
- Mostrar à secretaria a que políticas nacionais a rede deveria aderir e em
  quantas escolas cada adesão decide um programa do PDDE. A secretaria informa
  a adesão, e a elegibilidade de cada escola passa a seguir o que ela
  informou.
- Publicar as regras e a versão citável no catálogo de fontes.

## Valor

As dificuldades do PDDE nas escolas (Evangelista, 2018) são o saldo sem uso, a
falta de planejamento e a prestação de contas fora do prazo. O assessor leva
esses sinais ao gestor antes do prazo, com o dado para conferir, sem nota
composta e sem decidir no lugar dele.

## Relacionadas

- [O dinheiro da escola](dinheiro-da-escola.md)
- [O que as normas do PDDE dizem sobre a ação](normas-do-pdde.md)
