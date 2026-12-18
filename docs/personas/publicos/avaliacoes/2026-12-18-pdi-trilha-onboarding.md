# Avaliação: PDI, trilha de formação e onboarding do gestor (rodada PD, proposta, 2026-12-18)

Rodada sobre uma **proposta trazida pelo developer**, com três ideias encadeadas para o módulo do gestor:

1. **o PDI**, um Plano de Desenvolvimento Individual do diretor, como objeto de gestão;
2. **a trilha de formação em gestão**, uma curadoria das formações que já existem (MEC, redes), ligada ao PDI;
3. **o onboarding por via de acesso ao cargo**, com um kit de chegada diferente para o eleito, o indicado, o concursado e o proprietário.

**O foco é a P1.** A pergunta da rodada é se a proposta responde uma pergunta da diretora, na tela, com dado que se pode usar. Pela decisão de 2026-12-10, ela também precisa servir aos públicos P1 a P6 e ter embasamento na literatura, lida antes.

- **Avaliaram:**
  - P1, a diretora (o foco);
  - P2, a secretaria, que oferece a formação e é quem a lei de São Paulo manda fazer o PDI.
- **Não se aplica:**
  - P3: o mantenedor escolhe o diretor (46,1% dos gestores da rede privada são proprietários ou sócios); reavaliar se a rede privada pedir;
  - P4: o PDI é dado pessoal e não é de pesquisa; o perfil dos gestores no Censo já está na base de análise;
  - P5: o desenvolvimento do diretor não é prestação de contas;
  - P6: nada público muda.
- **Material:**
  - a proposta (as três seções e a síntese);
  - o que a base já tem: o Censo dos gestores (`clean.censo_gestor`, por escola), o índice de capacidade gestora (`indices-v6`), os planos de gestão acompanháveis, o Mural e a conta do gestor;
  - a verificação das fontes na web e a busca no acervo (`docs/` e Zotero).
- ⚠️ É uma simulação: não substitui usuários reais. A rodada não baixou nenhuma base.

## O que a base já tem e muda a proposta

**1. Os números da proposta conferem, com dois ajustes.** Censo Escolar 2025, medido no LXC (180.540 escolas com gestor):

| Rede | Gestores | Com formação em gestão ≥ 80 h | Via de acesso mais comum |
|---|---|---|---|
| Federal | 754 | 7,2% | eleição com a comunidade, 76,0% |
| Estadual | 31.609 | 23,1% | eleição, 23,1%; seleção + eleição, 21,8% |
| Municipal | 113.963 | 27,0% | seleção + nomeação, 29,1%; indicação, 28,3% |
| Privada | 44.315 | 19,2% | proprietário ou sócio, 46,1% |

- "73% sem formação na municipal, 76,9% na estadual, 93% na federal" confere (100 − 27,0; 100 − 23,1; 100 − 7,2).
- A eleição na federal (76,0%) e o proprietário na privada (46,1%) ficam abaixo dos ~82% e ~52% da proposta. A diferença é provável: a proposta contaria só os diretores, e a base conta todos os gestores (o Censo não cruza cargo com via de acesso por escola).
- Na rede municipal, 34,1% dos gestores não têm **nenhum** curso de 80 h ou mais, de qualquer tema.

**2. O dado do Censo é da escola, mas na prática é da diretora.** 95,1% das escolas municipais (102.079 de 107.372) têm um gestor só. O "perfil da escola" é o perfil dela: formação, via de acesso, escolaridade, cor, idade. É dado aberto do INEP, mas mostrar a ela, ao lado da rede, é falar dela.

**3. Só há um ano.** A base tem o Censo dos gestores de 2025 apenas. "Indicador acompanhável ao longo do tempo" só existe a partir do Censo 2026, e o dado é de maio: pode ser de quem dirigia a escola antes.

**4. O produto já julga a via de acesso, em público.** O índice de capacidade gestora (`indices-v6`, no ranking e na base de análise) dá 10% de peso ao "acesso ao cargo por concurso, eleição ou seleção": a indicação vale zero. A proposta pede o contrário no onboarding ("descritivo, nunca a déficits"). Um kit "para o indicado" ao lado de um índice que pontua a indicação como zero é a contradição que a P1 vê primeiro.

**5. O plano de gestão é lido pela secretaria.** Os planos acompanháveis têm o aviso "a secretaria lê o plano" (P1-RD-01, #408). Um PDI montado sobre o mesmo objeto seria lido pela rede, o que é exatamente o risco (i) da proposta.

## A verificação das fontes da proposta

| Afirmação da proposta | O que se verificou | Fonte |
|---|---|---|
| Lei Municipal de São Paulo 18.221/2024 determina o PDI para diretores sem grau satisfatório na Avaliação Institucional, com formação, acompanhamento e alteração do local de exercício | **Confere** (art. 44-A, pelo texto citado em notícia; o PDF oficial está na Câmara). A regulamentação é por portaria da SME. Notícia de oposição relata afastamentos a partir de 21/05/2025: a confirmar em fonte oficial | [Câmara de SP, L18221](https://saopaulo.sp.leg.br/iah/fulltext/leis/L18221.pdf); [ICL Notícias](https://iclnoticias.com.br/ideb-castigar-justificar-politicas-privatizacao/) |
| O Referencial para Qualidade e Equidade da Gestão Escolar (MEC) diz que a avaliação de resultados subsidia os PDIs | **O referencial existe** (2026; 6 dimensões e 22 subdimensões), mas **a frase não foi achada** no sumário executivo nem na busca. Ler o texto integral antes de citar | [Sumário executivo (MEC)](https://www.gov.br/mec/pt-br/gestao-escolar/arquivos/sumario-executivo-referencial-de-gestao-escolar.pdf) |
| Espírito Santo: Trilha de Desenvolvimento Profissional para Gestores (TDPG) | **Não confirmado com esse nome.** A Sedu-ES tem formações de gestão escolar pelo CEFOPE e uma formação em gestão por mentoria | [Sedu-ES, mentoria 2025](https://www.es.gov.br/Noticia/sedu-abre-selecao-para-docentes-formadores-e-conteudistas-na-formacao-em-gestao-educacional-por-mentoria-2025) |
| MEC: curso Gestão Escolar (80 h) no AVAMEC | **Confere**: extensão, EAD, autoinstrucional, gratuita, em quatro módulos | [AVAMEC (gov.br)](https://www.gov.br/pt-br/servicos/realizar-um-curso-no-ambiente-virtual-de-aprendizagem-do-mec-avamec); [notícia de 2021](https://www.pebsp.com/mec-oferta-novo-curso-a-distancia-de-gestao-escolar/) |
| Aperfeiçoamento em Mentoria de Diretores Escolares (180 h), MEC/FNDE/Enap | **Confere a carga, não a autoria:** é da SEB/MEC, no PRODITEC, com a UFSCar e outras universidades; a EFAPE-SP também oferece. Não achado como da Enap | [Agência Gov, 2024](https://agenciagov.ebc.com.br/noticias/202410/mec-promove-curso-de-aperfeicoamento-para-diretores-escolares); [EFAPE-SP](https://efape.educacao.sp.gov.br/acao-formacao/mentoria-de-diretores-escolares/); [Guia de atividades (MEC)](https://www.gov.br/mec/pt-br/mentoria-de-diretores-escolares/pdf/copy_of_GUIADEATIVIDADESMENTORIA09jan23.pdf) |
| Alagoas (80 h, EAD) e São José/SC (80 h) | Não verificado nesta rodada | — |
| A literatura sobre os dois primeiros anos do diretor, a indução e a tutoria | **Sem fonte no acervo.** O Zotero não tem estudo sobre formação ou indução de diretores (só a notícia de um livro digital sobre gestão escolar, Z:17534), e `docs/` também não | — |

## A avaliação da P1 (a diretora)

**As perguntas que ela faria:**
- "Eu tenho a formação que a rede espera de uma diretora? Onde estou em relação às outras?"
- "Onde faço as 80 horas de graça, e a minha rede reconhece?"
- "Se eu fizer um plano de desenvolvimento, a secretaria vai ver?"
- "Sou nova no cargo: por onde começo?"

**O que funciona para ela:**
- a trilha como **lista curta de cursos gratuitos e reconhecidos**, com o link, a carga e se as inscrições estão abertas. É o que ela procuraria primeiro, e o AVAMEC e a mentoria do MEC existem;
- ver, uma vez, o que o Censo registrou sobre a gestão da escola, ao lado da rede e da UF. Hoje o dado existe e só aparece dentro de um índice, no ranking;
- registrar o curso concluído sem digitar duas vezes, com o certificado guardado em Documentos.

**As barreiras:**

| # | Gravidade | Barreira | Evidência |
|---|---|---|---|
| **PD-01** | **bloqueia** (o PDI) | Se a secretaria vê o PDI, ela não faz. Com a lei de São Paulo, PDI é o que a rede impõe a quem foi mal avaliado e pode terminar na troca de escola. Um PDI montado sobre o plano de gestão herda o aviso "a secretaria lê o plano" | P1-RD-01 (#408); Lei SP 18.221/2024, art. 44-A |
| **PD-02** | **atrapalha** | "Onde estou?" não tem resposta na tela do gestor. O dado do Censo (formação em gestão ≥ 80 h, via de acesso, escolaridade) está na base, mas só entra no índice de capacidade gestora | `clean.censo_gestor`; `indices-v6` |
| **PD-03** | **atrapalha** | O onboarding pela via de acesso a classifica antes de ela fazer qualquer coisa ("indicada → precisa de legitimidade"). E o índice público já dá zero à indicação: a plataforma diria duas coisas. O que a literatura citada pela proposta trata é o **primeiro e o segundo ano no cargo**, não a via de acesso | `indices-v6` (o acesso ao cargo, 10%); a seção 3 da proposta |
| **PD-04** | **atrapalha** | O curso concluído da diretora publicado no Mural "como ação de gestão" é promoção pessoal: o Mural acabou de passar a recusar autoridades (#986) e só publica o que é da escola | CF art. 37, § 1º; regra do Mural |
| **PD-05** | **detalhe** | O dado é de maio de 2025 e pode ser do diretor anterior; nas 5% das escolas municipais com mais de um gestor, não é só dela. A tela precisa dizer "o Censo registrou para a escola", nunca "você não tem" | 95,1% com um gestor; só o ano 2025 na base |
| **PD-06** | **detalhe** | Uma trilha sem a data da oferta vira uma lista de cursos encerrados. Cada item precisa da fonte, da carga, de quem oferece e de quando foi conferido | a oferta do MEC muda a cada edição |

**O veredito:**
- **o diagnóstico (PD-02) e a trilha curta:** **adotaria**. Respondem "onde estou?" e "onde faço?" sem nada a mais para preencher;
- **o PDI:** **adotaria com ressalvas**, só se for **privado dela**: a secretaria não vê, nem o conteúdo nem se ela tem um. Deve ser voluntário e ir com ela se mudar de escola;
- **o onboarding por via de acesso:** **não adotaria** como proposto. Adotaria um "primeiro ano no cargo" opcional, pela data de posse que ela informa, com o kit de chegada que a proposta descreve (os objetos de gestão pré-configurados, editáveis e ignoráveis), sem perguntar como ela chegou ao cargo.

## A avaliação da P2 (a secretaria)

- **Funcionaria:**
  - a trilha com as formações **da própria rede** ao lado das do MEC;
  - o número da rede, "27% das nossas diretoras com formação em gestão", que a secretaria já poderia ter pela base de análise, mas não tem na visão da rede.
- **Atrapalha:** a secretaria de São Paulo é obrigada a fazer o PDI dos mal avaliados. Um PDI privado da diretora não cumpre a lei por ela. São dois objetos diferentes, e a proposta mistura os dois:
  - o **plano de desenvolvimento voluntário**, da diretora;
  - o **PDI da rede**, imposto pela avaliação.

  Se o EduMaps fizer o segundo, a P1 sai (PD-01).
- **Veredito:** adotaria a trilha e o número da rede. O PDI da rede fica fora, pela decisão do developer, por ser o instrumento de avaliação que afasta a P1.

## O que se recomenda (proposta da rodada)

A ordem muda. A proposta põe o PDI primeiro, porque ele organiza as outras duas ideias. A P1 começaria pelo que responde uma pergunta sem pedir nada a ela:

1. **"A gestão da escola no Censo"** (PD-02, PD-05), no painel do gestor:
   - o que o Censo 2025 registrou para a escola: formação em gestão ≥ 80 h, outros cursos ≥ 80 h, escolaridade e via de acesso;
   - ao lado, a proporção da rede e da UF, sem nota, sem cor de alerta e com o aviso da data e de que o registro é da escola;
   - só para a conta do gestor da escola. A visão da rede ganha o **agregado** ("27% da rede"), nunca a escola;
   - custo baixo: o dado está na base.
2. **A trilha curta** (PD-06):
   - um catálogo pequeno e curado, com a fonte, a carga, quem oferece, a modalidade, se é gratuito e a data da última conferência;
   - começa com as ofertas verificadas (o Gestão Escolar do AVAMEC e a Mentoria de Diretores do MEC);
   - a rede pode acrescentar as dela (P2);
   - sem ordem por qualidade; o "≥ 80 h" é a carga declarada pela oferta.
3. **O plano de desenvolvimento voluntário** (PD-01, PD-04):
   - privado da conta do gestor: a rede não vê nem sabe que existe;
   - objetivos e ações que podem ser cursos da trilha, com o certificado em Documentos;
   - não vai ao Mural.
   - O nome "PDI" fica de fora: em São Paulo, ele já significa o plano imposto pela avaliação.
4. **O primeiro ano no cargo** (PD-03): opcional, pela data de posse que o gestor informa, em vez da via de acesso. Entra depois de 1 a 3.
5. **Antes de qualquer um, a literatura** (decisão de 2026-12-10). O Tech Lead levanta e lê:
   - o Referencial do MEC (o texto integral, para a frase sobre o PDI);
   - o material do PRODITEC e da Mentoria de Diretores;
   - a Lei SP 18.221/2024 e a portaria que a regulamenta;
   - estudos sobre a indução e os primeiros anos de diretores no Brasil.

   Sem isso, 3 e 4 não têm lastro. 1 e 2 se apoiam no dado do INEP e nas ofertas oficiais.

**A decisão que é do developer:**
- se o plano de desenvolvimento é **só da diretora** (a recomendação) ou se o EduMaps também atende ao **PDI da rede** (o de São Paulo);
- e se o índice de capacidade gestora continua pontuando a via de acesso (PD-03) quando o produto passar a falar com o gestor sobre ela.

**Achados viram issue só com a aprovação do developer.**

## A decisão do developer (2026-12-18)

1. **O plano de desenvolvimento é só da diretora.** O EduMaps não atende ao PDI imposto pela rede (o de São Paulo). O plano voluntário e privado entra depois da literatura.
2. **O índice de capacidade gestora mantém a via de acesso** (`indices-v6`, 10%). O cartão do Censo mostra a via de acesso como informação, sem julgamento.
3. **As issues abertas:**

   | Issue | O quê | Achados |
   |---|---|---|
   | #992 | A gestão da escola no Censo, ao lado da rede | PD-02, PD-05 |
   | #993 | A trilha curta de formação em gestão | PD-06 |
   | #994 | O Tech Lead levanta a literatura sobre a formação e a indução de diretores | antes do plano privado (PD-01, PD-04) e do primeiro ano no cargo (PD-03) |
