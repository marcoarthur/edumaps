---
titulo: Assistente do Censo
modulo: analise
status: ativo
audiencia: [gestor]
relacionadas: [painel-escola, fontes-de-dados, privacidade-lgpd]
---

# Assistente do Censo

> Módulo: `analise` · Status: 🟢 ativo · Público: gestor

## Resumo

Conversa em linguagem natural sobre a base do Censo Escolar, exclusiva para
gestores escolares cadastrados: o gestor entra com a sua conta, pergunta
("quantos alunos tem minha escola?", "qual o salário médio dos professores?") e
recebe a resposta formatada, com os números e, quando ajuda, um gráfico — sempre
no escopo da sua escola e do seu município.

## Para quem

Gestores escolares com conta na plataforma. O acesso exige login porque cada
pergunta consome o serviço de inteligência artificial contratado pela
instalação; visitantes sem conta veem o convite para entrar.

## O que o sistema permite

- Sistema pode responder perguntas em português sobre escolas, matrículas,
  docentes, infraestrutura, indicadores e finanças, traduzindo-as para consultas
  à base pública.
- Sistema pode exigir que o gestor esteja logado para perguntar e para
  acompanhar a resposta; com a sessão expirada, volta ao login.
- Sistema pode definir o escopo da consulta a partir da escola vinculada à conta
  do gestor (a escola, o município e a UF), sem exigir códigos e sem permitir
  trocar o escopo — a tela apenas mostra qual escola e município estão valendo.
- Sistema pode garantir que cada gestor só acompanhe as próprias perguntas.
- Sistema pode apresentar a resposta formatada (destaques, listas, títulos), com
  números concretos e, quando fizer sentido, um gráfico de barras, linhas,
  pizza ou dispersão, acompanhado de uma descrição em texto e da tabela com
  os dados. A dispersão mostra a relação entre duas medidas (o IDEB contra o
  INSE das escolas, por exemplo), com o nome de cada ponto e o r de Pearson,
  e avisa que associação não é causa (#832).
- Sistema pode mostrar, para conferência, **todas** as consultas da resposta
  e o resultado bruto,
  as tabelas de onde vieram os números, **qual modelo respondeu** (local ou
  remoto) e a nota de que os painéis da escola e da rede são a referência,
  com o link (#818).
- Sistema pode responder sobre a **evolução das matrículas** (a série de três
  edições do Censo, por etapa) e sobre as **crianças da idade** da creche e
  da pré-escola do município, inclusive as dos próximos anos, que já
  nasceram, com os mesmos números dos painéis (#818).
- Sistema pode **avisar quando um número da resposta não aparece em nenhum
  resultado** das consultas, para o gestor conferir no painel antes de usar;
  quando o modelo não redige, a tela diz isso e mostra a tabela do resultado
  (#1095).
- Sistema pode responder o **IDEB da escola e o da rede** com a mesma fonte
  dos painéis: o IDEB oficial do INEP para a rede, com a média das escolas
  dita como tal; e os **alunos por etapa** (nas edições da série) e os
  **professores e a formação** da escola, com consultas prontas, sem depender
  da consulta que o modelo escreve (#1095); e o **PDDE que a escola recebeu**
  (o total por ano e mês a mês, com o ano que a carga não fechou), os mesmos
  números do painel do PDDE da escola (#1096). Sem a Unidade Executora
  ligada, diz que não sabe, e não R$ 0.
- Sistema pode responder o IDEB **só da edição mais recente**. A etapa sem
  nota nessa edição é dita com o ano da última, sem o número antigo. Quando
  a resposta vem só das consultas prontas, até os números pequenos são
  conferidos (#1100). A soma e a diferença de dois números da mesma consulta
  pequena contam como conferidas, e o aviso fica para o número que não sai
  do resultado (#1110).
- Sistema pode responder as **contagens da rede do município** da conta,
  com os números do painel da rede, por uma consulta pronta (#1101). São as
  escolas, as matrículas por etapa (a creche, a pré-escola…) e os
  professores da rede municipal ou estadual, e as escolas da rede pelo IDEB
  da edição mais recente: as mais baixas, as mais altas e quantas ficam
  abaixo de um valor, com os nomes. E a **série da matrícula da rede**, ano a
  ano, total e por etapa, com quanto a rede perdeu ou ganhou entre as edições
  já calculado (#1105). E, escola a escola, quantas escolas da rede perderam,
  ganharam ou mantiveram a matrícula entre as duas últimas edições, com as
  maiores quedas e altas pelo nome (#1109).
- Sistema pode responder a **formação dos professores**, as **turmas** e a
  **infraestrutura** da escola por consulta pronta, em frases (#1104). A
  pós-graduação conta a especialização. As turmas dizem a edição que ainda
  não está na base e a última que está, com a média de alunos por turma. A
  infraestrutura diz o que a escola tem e o que não tem (biblioteca e sala de
  leitura à parte, laboratórios, quadra, internet para os alunos, banheiro
  acessível, recursos de acessibilidade), sem nome de coluna.
- Sistema pode responder as **notas do SAEB** (matemática e português) e a
  aprovação da escola e da rede, junto do IDEB, e comparar a escola com o
  IDEB oficial da rede em todas as etapas dela. Também responde a **educação
  especial** da escola: quantos alunos, em classes comuns ou exclusivas, com
  o total da escola ao lado, e se há sala de AEE (#1108). Quando o modelo não
  redige, o resumo parte do que as consultas prontas responderam. A consulta
  pronta da escola diz o que não cobre (cor/raça, transporte, tempo integral,
  turno), e essas perguntas seguem pela consulta que o modelo escreve, na
  escola (#1113).
- Sistema pode restringir a consulta à leitura de dados públicos e remover
  informações pessoais do retorno. O Assistente só consulta as bases públicas
  curadas (Censo, avaliações, IBGE, indicadores); contas, contatos, conversas
  e registros internos ficam fora do seu alcance, e o próprio banco recusa o
  acesso.
- Sistema pode usar um modelo de linguagem **local** (Ollama), quando a
  instalação tem um, e cair sozinho no provedor remoto quando o local está
  fora do ar ou não tem o modelo (#815). As perguntas e os dados não saem da
  máquina enquanto o local responde. A administração pode fixar o provedor
  no Painel de Configuração.

## Valor

Aproxima dados complexos de quem decide no dia a dia da escola, reduzindo a
dependência de intermediários técnicos para obter respostas simples e
confiáveis sobre a rede.

## Relacionadas

- [Painel da escola](painel-escola.md)
- [Fontes de dados](../plataforma/fontes-de-dados.md)
- [Privacidade e LGPD](../plataforma/privacidade-lgpd.md)
