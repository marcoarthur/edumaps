# Avaliação: o próximo ciclo da gestão (rodada OP, proposta, 2026-12-20)

Rodada sobre uma **proposta trazida pelo developer**: dez frentes para o
próximo ciclo do módulo `gestor`. O argumento é que o módulo está maduro em
diagnóstico, compliance e engajamento, e que as lacunas estão na **operação
diária, na comunicação e na colaboração**.

As dez frentes, com a prioridade da proposta:

| # | Frente | Prioridade da proposta |
|---|---|---|
| 1 | Concluir as capacidades 🟡 (planos de gestão, o dinheiro da escola, equipamentos no entorno) | P0 |
| 2 | Calendário unificado da escola | P1 |
| 3 | Gestão de equipe e pessoas | P2 |
| 4 | WhatsApp e Telegram no painel do gestor | P1 |
| 5 | Ocorrências e incidentes | P2 |
| 6 | Celular e modo offline | P2 |
| 7 | O Censo Escolar ativo | P1 |
| 8 | Comunidade de prática entre gestores | P3 |
| 9 | Autoavaliação institucional | P3 |
| 10 | Pedidos da rede à escola, com resposta | P3 |

A pergunta da rodada é a de sempre: **a frente responde, na tela, uma pergunta
de quem usa ou paga?** Pela decisão de 2026-12-10, ela também precisa servir
aos públicos P1 a P6 e ter embasamento na literatura.

- **Avaliaram:**
  - P1, a diretora (o foco);
  - P2, a secretaria;
  - P5, o conselho e o controle (pelos pedidos da rede, pelo Censo e pelas ocorrências).
- **Leram e registraram pouco ou nenhum impacto:** P3, P4 e P6. O motivo vai na seção de cada um.
- **Material:**
  - a proposta;
  - as fichas em `docs/funcionalidades/` e as decisões no `memory.md`;
  - o código (o service worker, os canais);
  - uma medição no LXC (o Censo 2025);
  - a busca no acervo (`docs/` e Zotero).
- ⚠️ É uma simulação: não substitui usuários reais. A rodada não baixou nenhuma base.

## O que a base já tem e muda a proposta

**1. Duas das três capacidades 🟡 já estão quase prontas: o que está atrasado é a ficha.**

- **Planos de gestão acompanháveis.** O único item de "Ainda não disponível" da ficha é a visão da secretaria (#375). Ela foi entregue em 13/11: o painel da rede mostra o plano vigente de cada escola, as ações atrasadas e as que vencem em 7 dias, e desde a #1011 abre com "sem plano vigente" e "ações atrasadas". O 🟡 está desatualizado.
- **O dinheiro da escola.** A ficha lista como pronto:
  - o repasse por UEx;
  - a ligação à escola e a confirmação do gestor;
  - a linha do tempo;
  - o recebido × planejado × executado;
  - o PDDE Info, a prestação assistida, o plano de manutenção e o dinheiro da rede.

  Faltam dois itens. A adimplência da UEx não é consultada. O PDDE pago à prefeitura (EEx) não tem como chegar à escola, e esse é limite da fonte, não do produto. O épico #712 segue aberto.
- **Equipamentos no entorno.** A lacuna é real e pequena: a completude da malha viária é calculada e não aparece na tela.

"Concluir antes de abrir frentes" vale, mas o trabalho é menor do que a proposta supõe:
- conferir e acertar duas fichas;
- consultar a adimplência da UEx, se houver fonte;
- mostrar a completude das vias.

**2. Os prazos existem, espalhados; o calendário não.**

Hoje há prazo em vários lugares:
- a prestação de contas e a adesão ao PDDE, no assessor e no dinheiro da escola, com aviso a 60 dias;
- as ações do plano de gestão, com "vencem em 7 dias";
- as reuniões, em reuniões e atas;
- os prazos que a rede informa.

Não há uma visão única nem exportação em ICS: nada no código gera `text/calendar`. A frente 2 é, na maior parte, **juntar o que já existe**.

**3. O WhatsApp já tem decisão e meio caminho.**

- **Decisões do developer (11/10/2026):** os canais v1 são e-mail, WhatsApp e Telegram, com o Telegram primeiro. O WhatsApp tem o modo `link` e o modo `cloud` (a API da Meta).
- **Já existe:** a confirmação de posse do telefone nas listas por QR, que é o opt-in que a Meta exige.
- **Não existe:** o envio em massa por WhatsApp e Telegram. A ficha de canais diz "previsto".
- **O que a proposta não menciona: o custo.** A API oficial cobra por mensagem de modelo e exige modelo aprovado pela Meta. Alguém paga cada convocação: a escola, a rede ou o EduMaps. É decisão de negócio, antes de ser de produto.

**4. O celular já não transborda; o offline é só da casca.**

- A #1009 tirou o transbordo das páginas no celular.
- O service worker guarda a casca do app (o `index.html` e os arquivos do build) e mais nada. Nenhuma tela grava sem rede, e não há fila de sincronização.
- O "envio sem duplicidade" (#416) é a base certa para reenviar depois sem duplicar.
- **Quanto pesa o offline, no Censo 2025** (medido no LXC, 107.372 escolas municipais em funcionamento):
  - 7,5% declaram não ter internet;
  - 13,5% não têm banda larga;
  - 41,3% são rurais, e entre elas 17,0% não têm internet.

  O offline atende um grupo real, mas minoritário. Para a maioria, o celular com rede basta.

**5. O EduMaps não escreve no Censo.**

- **O que o Censo é:** o preenchimento é no Educacenso, o sistema do INEP. O EduMaps não pré-preenche nem valida lá dentro.
- **Quando o dado chega:** o dado de referência é da última quarta-feira de maio, e o microdado chega ao EduMaps no ano seguinte. "Validar no momento do preenchimento" só pode ser contra o Censo do ano anterior.
- **O que dá para fazer:** uma folha de conferência antes do preenchimento, com o que o Censo do ano passado registrou da escola e o que mudou de um ano para o outro (matrícula que caiu, infraestrutura que regrediu, gestão).
- **Por que importa:** o Censo decide o Fundeb, o PDDE e o IDEB. É a frente de maior alavanca sobre o dinheiro da escola, como diz a proposta.

**6. Equipe: o dado existe, e a decisão sobre a equipe não é da diretora.**

- A base tem os docentes do Censo por escola (`clean.censo_docentes`) e a folha do SIOPE por escola. A folha é pública por decisão do developer (09/11), com o CPF mascarado.
- Na rede municipal, quem lota, substitui e forma é a secretaria. Ela costuma ter um sistema de RH próprio.
- Um "cadastro da equipe" na escola duplicaria o RH da rede e criaria uma base de dado pessoal de servidores dentro do EduMaps.

**7. Ocorrências com aluno é dado de criança, e muitas vezes de saúde.**

- **Dado de criança e adolescente:** a LGPD trata no art. 14, e o ECA protege.
- **Dado sensível:** saúde, e às vezes violência, cai no art. 11.
- **Programa de combate ao bullying:** a Lei 13.185/2015 o institui.
- **Quem já registra:** várias redes estaduais têm sistema próprio de registro de ocorrências.

Guardar ocorrência ligada ao aluno muda o nível de risco do produto inteiro. Até hoje o EduMaps não guarda nenhum dado de aluno. Somar "ocorrências por escola" para a secretaria pode estigmatizar a escola, como já se discutiu sobre o Mural.

**8. A comunidade de prática não tem com quem começar.**

As escolas semelhantes existem (similaridade e clusters), mas **não há nenhum usuário real ainda**: o plano de negócios põe isso como o bloqueio principal. Uma comunidade sem membros é uma página vazia, e moderar o que circula entre escolas exige alguém, a rede ou o EduMaps.

**9. A autoavaliação tem um instrumento nacional pronto.**

- **O instrumento:** os **Indicadores da Qualidade na Educação** (Indique; Ação Educativa, Unicef, PNUD, Inep e MEC, 2004) são o roteiro de autoavaliação participativa mais usado nas escolas brasileiras. Têm dimensões, indicadores, perguntas e as cores da avaliação.
- **A base legal:** o PNE (Lei 13.005/2014, estratégia 7.4) manda induzir a autoavaliação das escolas.
- **O que a proposta muda e não deveria:** propõe pontuar e comparar com escolas semelhantes e com a rede. O Indique é **participativo e não é ranking**: a comunidade discute e decide as prioridades.
- **O que já existe:** a infraestrutura de pesquisas com a comunidade, para ouvir a comunidade, e o plano de gestão, para virar ação.

**10. A rede já aciona a escola em parte.**

A rede já:
- vê os planos;
- confirma as contas das escolas;
- informa os prazos da prestação de contas;
- indica cursos da trilha (#1003);
- decide a fila do Mural.

Falta o **pedido com prazo e resposta**, por exemplo "envie o plano até X" ou "confirme o inventário", com o estado visível dos dois lados.

**Literatura.** O acervo (`docs/` e Zotero) não tem nada sobre o tempo do diretor, comunidades de prática de gestores, autoavaliação ou ocorrências; só uma aula sobre o Censo Escolar (Z:11901). Fora do acervo, e **a ler antes de planejar**:
- Horng, Klasik e Loeb (2010), sobre o tempo do diretor e a eficácia da escola: o tempo em gestão da organização se associa ao resultado. É o argumento a favor do calendário.
- Grissom, Loeb e Mitani (2015), sobre o manejo do tempo do diretor.
- O próprio Indique (2004) e a estratégia 7.4 do PNE.
- A literatura de redes de aprendizagem entre diretores, para a frente 8.

## P1: diretora de escola municipal (o foco)

**O que ela tentou responder:**
- "O que vence este mês?"
- "Como aviso os pais da reunião?"
- "O Censo deste ano vai sair certo?"
- "Como registro o que aconteceu hoje?"

| # | Frente | Veredito da P1 | Por quê |
|---|---|---|---|
| 1 | Concluir 🟡 | **adotaria** (pouco muda para ela) | Para ela, o plano e o dinheiro já estão de pé. O que muda é a ficha e a completude das vias. |
| 2 | Calendário | **adotaria** | "O que vence este mês" é a pergunta de toda segunda-feira. Hoje a resposta está em quatro telas. Pede o ICS para o celular e para imprimir na sala. |
| 7 | Censo ativo | **adotaria** | "O que eu declarei ano passado e o que mudou" antes de abrir o Educacenso evita perder matrícula no Fundeb. Não espera que o EduMaps preencha por ela. |
| 4 | WhatsApp | **adotaria com ressalvas** | É onde os pais estão. Mas só se não sair do bolso dela nem da escola, e se não usar o número pessoal dela. |
| 6 | Celular e offline | **adotaria com ressalvas** | O celular, sim, e já cabe (#1009). O offline só pesa numa escola rural sem internet. Na dela não pesa. |
| 9 | Autoavaliação | **adotaria com ressalvas** | Se for o Indique, que a rede já conhece, levado ao plano de gestão. Não quer nota comparada com as semelhantes: seria mais um ranking da escola. |
| 10 | Pedidos da rede | **adotaria com ressalvas** | Quer ver o que a rede pediu e até quando, mas teme virar mais uma caixa de cobrança. O pedido precisa vir com o prazo no calendário. |
| 3 | Equipe | **não adotaria** | Ela não lota nem contrata; quem faz é a secretaria. Cadastrar a equipe seria digitar duas vezes o que o RH da rede já tem. A formação dela já está na trilha. |
| 8 | Comunidade de prática | **não adotaria agora** | Não sabe quem estaria lá. Prefere conversar com a diretora da escola semelhante por telefone, e o EduMaps já mostra qual é. |
| 5 | Ocorrências | **não adotaria** (com aluno) | Registro de aluno é com a rede e com o conselho tutelar. A ocorrência de prédio (vazamento, porta quebrada) já vai para o plano de manutenção. |

**A ordem dela:** o calendário, o Censo e o WhatsApp (se não pagar). O resto depois, ou nunca.

## P2: secretário municipal de educação

**O que ele tentou responder:**
- "Quais escolas não entregaram o que pedi?"
- "O Censo da rede vai sair certo?"
- "O que vence na rede este mês?"

| # | Frente | Veredito da P2 | Por quê |
|---|---|---|---|
| 10 | Pedidos da rede | **adotaria** | É o que mais falta. Hoje ele vê, mas não pede. O pedido com prazo e o estado por escola tira a cobrança do WhatsApp do técnico e vira evidência para o conselho. |
| 7 | Censo ativo | **adotaria** | O Censo da rede define o Fundeb (VAAF, VAAT e as condicionalidades do VAAR) e o PDDE. Quer ver, antes do prazo, as escolas com queda de matrícula ou mudança estranha. |
| 2 | Calendário | **adotaria** | Com os prazos da rede (os que ele informa) aparecendo no calendário de cada escola, e a visão de "o que vence na rede". |
| 4 | WhatsApp | **adotaria com ressalvas** | Se a rede pagar, com um número da rede e as listas por QR que já confirmam o telefone. Pergunta pelo custo por mensagem antes de decidir. |
| 1 | Concluir 🟡 | **adotaria** | A ficha do plano diz que ele não vê os planos, e ele vê. A ficha errada atrapalha a venda. |
| 9 | Autoavaliação | **adotaria com ressalvas** | Quer o agregado da rede por dimensão do Indique. Mas sabe que a nota comparada estraga o instrumento: as escolas vão se dar nota boa. |
| 3 | Equipe | **adotaria com ressalvas** | O agregado (docentes por etapa, formação, temporários) ele já tem pelo Censo e pela folha. O cadastro nominal ele já tem no RH. Não pagaria por um terceiro. |
| 6 | Celular e offline | **sem posição forte** | Importa para as rurais da rede dele, se houver. |
| 8 | Comunidade de prática | **adotaria com ressalvas, depois** | Gostaria de grupos da rede moderados por ele, mas só com as escolas usando o produto. |
| 5 | Ocorrências | **não adotaria** (com aluno) | Responsabilidade demais, e risco de vazamento com o nome do aluno. |

**A ordem dele:** os pedidos da rede, o Censo, o calendário.

## P5: auditor de controle externo e conselheiro do CACS-Fundeb

- **O Censo ativo (7): adotaria.** Matrícula inflada no Censo vira Fundeb a mais, e matrícula perdida vira Fundeb a menos. É o achado clássico de auditoria. A diferença ano a ano por escola, na tela da rede, é evidência que ele usaria. Mas o EduMaps não pode virar o lugar onde a rede "ajusta" o Censo antes do fiscal ver: a conferência mostra o que o INEP publicou, e não recebe correção.
- **Os pedidos da rede (10): adotaria com ressalva.** O registro do que a secretaria pediu e do que cada escola entregou, com a data, é prova de governança na prestação ao conselho. Ressalva: o conselho vê os totais, não a troca de mensagens.
- **As ocorrências (5): não se aplica.** Nem o tribunal nem o conselho do Fundeb fiscalizam ocorrência escolar.
- **As demais:** sem impacto.

## P3, P4 e P6

- **P3, rede privada (mantenedor): sem impacto.**
  - A escola privada usa um sistema de gestão escolar comprado, com calendário, equipe, comunicação e ocorrências.
  - O PDDE e o Censo ativo da rede pública não se aplicam do mesmo jeito.
  - O interesse da P3 no EduMaps é o mercado e o território.
- **P4, academia (pesquisadora): impacto baixo.**
  - A autoavaliação pelo Indique, se agregada e anônima por rede, seria dado novo de pesquisa. Seria a única frente com dado novo, e só com o consentimento das escolas.
  - O Censo ativo melhora a qualidade do dado na origem, mas o efeito aparece no microdado do INEP, não no EduMaps.
- **P6, terceiro setor e jornalismo: sem impacto.**
  - Nada público muda.
  - "Ocorrências por escola" seria pauta, e é exatamente o motivo para não as agregar.

## Achados (para decisão do developer)

| Código | Público | Achado | Gravidade | Encaminhamento proposto |
|---|---|---|---|---|
| OP-01 | P1, P2 | As fichas de "Planos de gestão" e de "O dinheiro da escola" dizem 🟡 com o que já foi entregue (a visão da secretaria, #375; a lista de prontos do dinheiro). A ficha errada diz à secretaria que ela não vê os planos. | atrapalha | Correção de documentação, sem issue: rever o status das duas fichas e do README. |
| OP-02 | P1 | Equipamentos no entorno: a completude da malha viária é calculada e não aparece. | detalhe | Issue pequena (mostrar a confiabilidade do mapa de equipamentos). |
| OP-03 | P1, P2 | "O que vence este mês?" não tem resposta numa tela: os prazos estão no assessor, no dinheiro, no plano e nas reuniões. | atrapalha | Issue: **o calendário da escola** (e o da rede), juntando os prazos que já existem, com exportação ICS e impressão. Sem prazo novo inventado. |
| OP-04 | P1, P2, P5 | "O Censo deste ano vai sair certo?" não tem resposta: o EduMaps tem o Censo dos anos anteriores da escola e não o mostra como conferência. | atrapalha | Issue: **a folha de conferência do Censo**: o que a escola declarou no último Censo, o que mudou de um ano para o outro com aviso nas quedas fortes, e o prazo no calendário. A rede vê as escolas com mudança forte. Não recebe correção nem escreve no Educacenso. |
| OP-05 | P2, P5 | A rede vê, mas não pede: não há pedido com prazo e resposta da escola. | atrapalha | Issue: **pedidos da rede à escola**, com o prazo (no calendário dos dois lados), o anexo ou a ação esperada e o estado por escola. O conselho vê os totais. |
| OP-06 | P1, P2 | O envio em massa por WhatsApp e Telegram está "previsto" desde outubro e não tem decisão de custo. | atrapalha | **Decidido pelo developer (20/12): a rede paga.** O envio sai pela conta da rede (o número e a cobrança da Meta são dela), não pelo número da diretora nem pela conta do EduMaps. A issue fica à espera do OK, como as demais. |
| OP-07 | P1, P2 | A autoavaliação não existe no produto; o instrumento nacional (Indique) e a infraestrutura (pesquisas, plano de gestão) existem. | lacuna | Issue, depois da OP-03 a OP-05: **o Indique na escola**, com as dimensões, a pesquisa com a comunidade e as prioridades levadas ao plano de gestão. A rede vê o agregado por dimensão, **sem nota comparada** entre escolas. |
| OP-08 | P1 | Offline: 17,0% das escolas municipais rurais não têm internet; o service worker guarda só a casca. | lacuna (para um grupo) | Sem issue agora. Reavaliar com uma rede piloto que tenha escolas rurais, começando pelo registro de ações do plano e pelo inventário. |

**Não é achado:**
- **Equipe (3):** a P1 não decide sobre pessoas, e a P2 já tem o RH e o agregado do Censo e da folha. Fica a anotação: a "Busca de pessoas" (⚪) segue planejada como busca pública, não como cadastro.
- **Ocorrências com aluno (5):** nenhum público adotaria, e o risco (LGPD art. 11 e 14, ECA) muda o produto inteiro. A ocorrência de prédio já tem caminho: a necessidade no plano de manutenção.
- **Comunidade de prática (8):** sem usuários reais, não há comunidade. Reavaliar depois do piloto da P2, com grupos da rede moderados por ela.

## A ordem que sai da rodada

A proposta põe o calendário e o Censo como "espinha dorsal". A rodada concorda e acrescenta os pedidos da rede, que são o que a P2, quem paga, mais quer.

| Ordem | Frente | Públicos | Por quê |
|---|---|---|---|
| 0 | OP-01 e OP-02 (fichas e malha viária) | P1, P2 | Barato; a ficha errada atrapalha a venda |
| 1 | OP-03, o calendário da escola e da rede | P1, P2 | Junta o que já existe; base dos itens 2 e 3 |
| 2 | OP-04, a conferência do Censo | P1, P2, P5 | Maior alavanca sobre o dinheiro; dado já na base |
| 3 | OP-05, os pedidos da rede | P2, P5 | A maior lacuna de quem paga; usa o calendário |
| 4 | OP-06, o WhatsApp e o Telegram | P1, P2 | Depois da decisão de custo |
| 5 | OP-07, o Indique | P1, P2, P4 | Fecha o ciclo diagnóstico → plano, sem ranking |
| — | Equipe, ocorrências, comunidade, offline | — | Fora do ciclo, pelos motivos acima |

**Fio condutor:** concorda com a proposta em sair do "diagnóstico" para a
"rotina". Discorda em três pontos:
- em abrir dado de pessoas, seja de aluno ou de servidor;
- em criar ranking na autoavaliação;
- em abrir colaboração antes de haver usuários.

Os vereditos gerais não mudam: P1 adotaria; P2 adotaria em piloto; P5
adotaria com ressalva. São de propostas, não de telas, e se confirmam só
com o que for construído.

## Encaminhamento (developer, 2026-12-20)

| Achado | Encaminhamento |
|---|---|
| OP-01 | Fichas e ajudas de "Planos de gestão" e "O dinheiro da escola" corrigidas para 🟢 (commit `d87cd253`). A adimplência da UEx já vinha do PDDE Info (#717, #743). |
| OP-02 | #1028 |
| OP-03 | #1029 |
| OP-04 | #1030 |
| OP-05 | #1031 |
| OP-06 | #1032 (a rede paga, decisão de 20/12) |
| OP-07 | #1033 |
| OP-08 | sem issue; reavaliar num piloto com escolas rurais |

