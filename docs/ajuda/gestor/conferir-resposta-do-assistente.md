---
titulo: "Conferir a resposta do Assistente do Censo"
publico: [gestor, rede]
modulo: gestor
nivel: basico
status: ativo
relacionadas: [historico-do-assistente.md, ajuda-guiada-painel.md]
funcionalidade: ../../funcionalidades/analise/assistente-censo.md
ultima_revisao: 2026-12-29
---

# Conferir a resposta do Assistente do Censo

> **Para quem:** quem usa o Assistente do Censo e vai levar o número para uma reunião ou um documento.
> **Tempo de leitura:** ~2 min

## Em 30 segundos

O Assistente responde com um **modelo de linguagem**, que pode errar. Os
números dos **painéis** (o da escola e o da rede) são a referência. Embaixo
de cada resposta, veja **quem respondeu** e a **nota** com o link do painel
da escola, e confira lá antes de usar o número.

## Passo a passo

1. Faça a pergunta. Exemplos: "Quantos alunos a minha escola tinha na
   pré-escola na primeira e na última edição do Censo?", "Quantas crianças
   da idade da pré-escola a minha cidade terá em 2029?".
2. Embaixo da resposta:
   - **Ver SQL executado** e **Ver resultado**: a consulta e os dados que o
     Assistente usou. Quando ele fez mais de uma consulta, **Ver as N
     consultas executadas** lista todas, na ordem;
   - **o aviso amarelo dos números**: quando a resposta traz um número que
     não aparece em nenhum resultado das consultas, o aviso diz qual. É o
     sinal de que o modelo pode ter inventado ou calculado o número: confira
     no painel antes de usar. Quando a resposta vem só das consultas
     prontas da escola, até os números pequenos ("2 professores") são
     conferidos. Nas outras, os números até 10 ficam de fora, e o aviso
     não cobre esses. A soma ou a diferença de dois números da mesma
     consulta (pretos e pardos juntos, a creche e a pré-escola juntas, a
     queda de um ano para o outro) conta como conferida e não ganha aviso;
   - **Tabelas**: de onde vieram os números;
   - **Respondido por …**: o modelo, local (na instalação) ou remoto;
   - **a nota**, com o link do painel da escola.
3. Abra o painel e confira o número antes de levá-lo adiante.

**O aviso amarelo** aparece quando a instalação está no modo automático
(#815). Ele diz qual modelo e qual provedor responderam e por quê: o modelo
local estava disponível, ou estava fora do ar e o provedor remoto assumiu.
Não é um erro. Para usar sempre um provedor, o administrador o escolhe no
Painel de Configuração (Integrações › Assistente do Censo › Provedor).

**Quando o modelo não redige.** Às vezes o modelo consulta os dados, mas não
escreve o texto. A resposta diz isso e mostra a tabela com os números que a
consulta trouxe. Quando o texto vem de um resumo automático do resultado, uma
linha embaixo avisa.

## Entendendo os números

- **O IDEB da escola e o da rede** vêm da mesma fonte dos painéis. O IDEB da
  rede é o **oficial do INEP**. A **média das escolas** é outra conta, e a
  resposta diz qual número é qual e de que edição ele é.
- **O IDEB vem só da edição mais recente.** Se a escola não teve nota de
  uma etapa nessa edição, a resposta diz isso e o ano da última nota, sem
  pôr um número antigo ao lado dos atuais.
- **As contagens da rede do seu município** saem dos números do painel da
  rede: "quantos alunos a rede tem na creche?", "quantas escolas da rede
  estão abaixo de 6 no IDEB?". A resposta traz o nome das escolas. A média
  das escolas aparece dita como média, que não é o IDEB oficial da rede.
  "A rede perdeu ou ganhou matrícula de 2024 para 2025?" sai da mesma série
  do painel, com a diferença já calculada, no total e por etapa. "Quantas
  escolas da rede perderam matrícula?" sai da mesma série, escola a escola,
  com as maiores quedas e altas pelo nome.
- **Os alunos e os professores da escola** (as matrículas por etapa, a
  série das edições, quantos professores têm curso superior) também saem de
  consultas prontas, as mesmas do painel. Na **pós-graduação**, a
  especialização conta. O Censo conta cada título, por isso a resposta pode
  vir como faixa ("entre 30 e 31"): quem tem especialização e mestrado
  aparece nos dois.
- **As turmas e a infraestrutura da escola** (biblioteca, sala de leitura,
  laboratórios, quadra, internet para os alunos, banheiro acessível) também
  saem de uma consulta pronta. As turmas do Censo 2025 ainda não estão na
  base: a resposta diz isso e traz as de 2024.
- **As notas do SAEB e a educação especial** saem de consultas prontas. As
  notas de matemática e português e a aprovação vêm junto do IDEB, da mesma
  edição. A educação especial diz quantos alunos estão em classes comuns e em
  classes exclusivas, ao lado do total da escola, e se a escola tem sala de
  AEE.
- **A cor/raça, o transporte escolar, o tempo integral e o turno** dos alunos
  não estão nas consultas prontas: saem da consulta que o modelo escreve,
  filtrada na sua escola. Confira na tabela que ela usou a coluna certa.
- **O PDDE da escola** ("quanto recebi de PDDE em 2025?") sai dos mesmos
  repasses do painel do PDDE: o total do ano e os meses. Se o ano ainda está
  aberto, a resposta diz até que mês a base vai. Se a escola não tem a
  Unidade Executora ligada, o Assistente diz que não sabe o valor: confirme a
  UEx no painel do PDDE. As outras perguntas dependem da
  consulta que o modelo escreve: confira nela a escola, o ano e a etapa.

- **Pré-escola** (4 e 5 anos) não é **educação infantil**, que soma a creche
  e a pré-escola. Se a resposta disser "educação infantil", o número inclui a
  creche.
- **A evolução das matrículas** (2023, 2024, 2025) vem da série de três
  edições do Censo, a mesma do painel. O Assistente passou a enxergá-la em
  09/12/2026 (#818).
- **As crianças da idade** são os nascidos vivos do município na idade da
  etapa (SINASC), os mesmos números do painel da rede, inclusive os dos
  próximos anos, que já nasceram. É a geração, não a matrícula prevista.
- **O gráfico de dispersão** (peça "um gráfico de dispersão do IDEB contra o
  INSE das escolas") põe um ponto por escola ou município. Passe o mouse no
  ponto para ver o nome. Abaixo do gráfico, o **r de Pearson** vai de −1 a 1:
  perto de 1, as duas medidas sobem juntas; perto de 0, não andam juntas.
  É associação, não causa. A tabela "Ver os dados do gráfico" traz cada
  ponto com os dois valores.

## Limitações conhecidas

- O modelo pode montar uma consulta errada e responder com segurança. A
  conferência da instalação mede quantas perguntas de referência ele acerta
  (`docs/admin/llm-provedor.md`).
- O modelo local é mais lento (de 30 s a 1 min por pergunta) que o remoto.
- Na dispersão, confira na consulta se as escolas e a etapa são as pedidas:
  o modelo pode juntar etapas ou redes que você não pediu.

## Veja também

- [Reencontrar conversas com o Assistente do Censo](historico-do-assistente.md)
- [A ajuda guiada no painel](ajuda-guiada-painel.md)
