# Especificação de Requisitos — O contexto do IDEB da rede: o território, os alunos e a escola

**Data:** 2026-12-01
**Autor:** engenharia de requisitos (agente) com o developer
**Versão:** 0.1, rascunho; as decisões da §7 aguardam o developer
**Issue relacionado:** #689 (épico); sprint #690–#696; backlog #697 e #698
**Base:**
- EPIFÂNIO, Iago Miguel Ribeiro. *Mapeamento multidimensional das
  condições territoriais, institucionais e socioeconômicas das notas do
  IDEB da rede municipal de São José dos Campos – SP*. Trabalho de
  Graduação Individual, Geografia, FFLCH-USP, 2025. Orientação: Prof.
  Dr. Eduardo Donizeti Girotto. Neste documento: "o TGI".
- O inventário de dados do EduMaps (§3) e um teste de viabilidade feito
  na base local em 2026-12-01 (§2).
- As personas de público P1, P2, P4, P5 e P6 (`docs/personas/publicos/`).

---

## 0. Em uma frase

Fazer para **qualquer rede municipal do Brasil** o que o TGI fez à mão
para São José dos Campos. O produto liga cada escola ao setor censitário
onde ela está e mede, dentro da rede, o quanto o IDEB acompanha dois
grupos de forças:
- **forças externas:** o território (renda, perfil racial, analfabetismo,
  saneamento);
- **forças internas:** os alunos (INSE, raça, distorção idade-série) e a
  gestão (formação docente, regularidade, complexidade, infraestrutura,
  turmas).

O resultado sai em mapas, numa síntese de correlações e num quadro dos
extremos. Tudo é reprodutível e tem versão citável.

---

## 1. O trabalho de origem (o TGI)

### 1.1 Pergunta e método

O TGI parte de uma premissa crítica: o IDEB, lido sozinho, não basta para
falar de "qualidade educacional". A pergunta é quais relações existem
entre o território, as condições institucionais da escola, o contexto
socioeconômico e o IDEB das escolas municipais de ensino fundamental de
São José dos Campos (SP).

O método tem quatro partes:
- **Unidade espacial:** o **setor censitário** da escola, a menor unidade
  do Censo Demográfico.
- **Dados:**
  - IDEB 2023 por escola;
  - indicadores intraescolares do INEP de 2024, do Censo Escolar e dos
    indicadores educacionais;
  - indicadores extraescolares do Censo 2022 por setor e da Prefeitura
    (valor venal da Planta Genérica de Valores).
- **Análise:**
  - mapas temáticos que separam as escolas abaixo da média da rede das
    escolas na média ou acima;
  - a correlação de **15 fatores** com o IDEB, em cada etapa (anos
    iniciais e anos finais);
  - um **estudo de caso dos extremos**: as 4 maiores e as 4 menores
    notas de cada etapa, lado a lado.
- **Síntese:** um quadro do tipo de correlação de cada fator (positiva,
  negativa ou nula) e se ela confirma o que a literatura espera
  (Figura 34 do TGI).

### 1.2 Os 15 fatores e o que o TGI encontrou

| Grupo | Fator | Achado em São José dos Campos (anos iniciais e finais) |
|---|---|---|
| Interno — alunos | Composição racial discente (% brancos) | positiva, como esperado |
| Interno — alunos | Taxa de distorção idade-série | negativa, como esperado |
| Interno — gestão/docentes | Formação docente (adequação) | nula ou negativa fraca (contraintuitiva) |
| Interno — gestão/docentes | Índice de Complexidade de Gestão (ICG) | positiva nos iniciais (contraintuitiva), nula nos finais |
| Interno — gestão/docentes | Índice de Esforço Docente (IED) | positiva nos iniciais (contraintuitiva), nula nos finais |
| Interno — gestão/docentes | Indicador de Regularidade Docente (IRD) | positiva, como esperado |
| Interno — estrutura | Infraestrutura (quadra coberta, biblioteca, laboratório de informática) | positiva, em geral |
| Interno — estrutura | Média de alunos por turma | positiva (contraintuitiva) |
| Interno — estrutura | Média de horas-aula diárias | negativa (contraintuitiva) |
| Interno — posição | Região geográfica do município | concentração espacial (Sul e Leste) |
| Externo — território | Rendimento médio mensal do setor | positiva forte |
| Externo — território | Valor venal genérico do entorno | positiva forte |
| Externo — território | % da população preta no setor | negativa |
| Externo — território | % de analfabetos no setor | negativa |
| Externo/estudo de caso | INSE da escola | nível VI–VII nas maiores notas e V nas menores |

**Conclusão do TGI:** todos os fatores externos e os fatores internos
ligados ao perfil dos alunos seguem a direção esperada. Metade dos fatores
internos de gestão e de condição docente fica nula ou contraintuitiva.
Nessa rede, o IDEB reflete mais **onde a escola está** e **quem ela
atende** do que **como ela se organiza**. A hipótese inicial foi
confirmada só em parte: o contexto conta, a gestão interna não aparece
como diferencial.

**Limites que o próprio TGI aponta, e que o épico precisa tratar:**
- **Anos diferentes:** IDEB de 2023, INSE de 2021 e Censo de 2022.
- **Valor venal:** é dado municipal e difícil de extrair.
- **Um município só:** o escopo não permite generalizar.
- **O que não foi medido:** clima escolar, rotatividade de diretores e
  séries no tempo.

O TGI propõe, como pesquisa futura, **comparar com outras cidades** e
fazer **exames longitudinais**. É exatamente o que este épico torna
possível.

---

## 2. Por que dá para generalizar: teste de viabilidade

O teste foi feito em 2026-12-01 na base local, só com dados que o EduMaps
já tem. Cada escola municipal em funcionamento (Censo Escolar 2025) foi
ligada ao setor do Censo 2022 que a contém, e a correlação de Pearson foi
medida contra o IDEB 2023 da escola.

**São José dos Campos, a rede do TGI:**

| Etapa | Escolas | Renda do setor | % pretos | % analfabetos | INSE | Distorção (2024) |
|---|---|---|---|---|---|---|
| Anos iniciais | 65 | +0,29 | −0,37 | −0,46 | +0,85 | −0,41 |
| Anos finais | 45 | +0,58 | −0,50 | −0,57 | +0,81 | −0,53 |

As direções são as mesmas do TGI nos cinco fatores.

**As redes municipais de SP, com a correlação calculada dentro de cada
rede.** Entram as redes com 15 escolas ou mais com IDEB, e a tabela mostra
a mediana entre as redes:

| Etapa | Redes | Renda | Redes com renda positiva | % pretos | INSE | Distorção |
|---|---|---|---|---|---|---|
| Anos iniciais | 78 | +0,34 | 88% | −0,27 | +0,67 | −0,31 |
| Anos finais | 8 | +0,38 | 88% | −0,38 | +0,62 | −0,50 |

**Lições do teste, que viram requisitos:**
1. **A conta tem de ser feita dentro de cada rede.** Com todas as escolas
   de SP juntas, a renda cai para +0,19, porque misturar municípios
   dilui a relação. A unidade de análise é a rede; a comparação entre
   redes vem depois, como distribuição.
2. **O tamanho da rede limita a leitura.** Nos anos finais só 8 redes de
   SP têm 15 escolas ou mais com nota. O mínimo de escolas, o intervalo
   de confiança e a mensagem "rede pequena demais para esta leitura" são
   obrigatórios.
3. **O INSE é a força mais forte em toda parte.** A tela precisa
   mostrá-lo sempre, junto do território.

---

## 3. Inventário: o que temos para cada fator

| Fator do TGI | No EduMaps | Situação |
|---|---|---|
| IDEB por escola e etapa (2005–2023) | `clean.ideb_notas_escolas` (também nota SAEB e aprovação) | ✅ tem |
| INSE da escola | `clean.inse` (SAEB 2023) | ✅ tem |
| Composição racial discente | `clean.censo_matriculas` (`qt_mat_bas_branca/preta/parda…`) | ✅ tem |
| Distorção idade-série | `clean.inep_distorcao_escola` (2023–2025, por etapa) | ✅ tem |
| Infraestrutura | `analytics.escola_indicadores_meta` (`infra_*`) | ✅ tem |
| Formação docente | `clean.censo_docentes` (licenciatura, pós) | 🟡 proxy; o indicador oficial (AFD) do INEP fica a ingerir |
| Regularidade docente (IRD) | — | ⚪ a ingerir (indicadores educacionais do INEP, por escola) |
| Esforço docente (IED) | — | ⚪ a ingerir |
| Complexidade de gestão (ICG) | — | ⚪ a ingerir |
| Média de alunos por turma (ATU) | — | ⚪ a ingerir |
| Média de horas-aula diárias (HAD) | — | ⚪ a ingerir |
| Gestão escolar (forma de acesso ao cargo, formação do gestor) | `clean.censo_gestor` | ✅ tem (o TGI não usou; é um ganho) |
| Setor censitário da escola | `clean.malha_setor_censitario` + coordenadas de `clean.censo_escolas` | ✅ tem (468.097 setores, 5.570 municípios) |
| Renda do setor | `clean.censo2022_setor` (`rend_media`, renda média do responsável) | ✅ tem; a renda **per capita** não é publicada por setor no Censo 2022 (#238) |
| % população preta, parda e indígena | `clean.censo2022_setor` (`cor_*`) | ✅ tem |
| Analfabetismo (15 anos ou mais) | `clean.censo2022_setor` (`alf_*`) | ✅ tem |
| Escolaridade dos adultos | — | ❌ o Censo 2022 por setor não publica escolaridade (#238); as colunas `esc_*` ficam nulas por desenho |
| Saneamento do setor | `clean.censo2022_setor` (`dom_agua_*`, `dom_esgoto_*`) | ✅ tem (ganho) |
| Área de influência da escola | `clean.escola_influencia` + IVET bloco B | ✅ tem (alternativa ao setor único) |
| Valor venal (Planta Genérica de Valores) | — | ❌ **não generaliza**: é municipal e sem padrão nacional. Fica de fora; a renda per capita e o IVET ocupam o lugar dele |
| Região geográfica do município | — | 🔁 substituída por uma leitura nacional: o quintil de renda do setor dentro da rede e o mapa |

**Resumo:** 12 dos 15 fatores do TGI estão na base, ou têm substituto à
altura. Cinco indicadores docentes e de gestão (IRD, IED, ICG, ATU e HAD)
dependem de baixar os **Indicadores Educacionais do INEP**, e o download
precisa da permissão do developer. O valor venal fica de fora, com o
motivo dito na tela.

---

## 4. Para quem

### 4.1 O público da pesquisa: P4, a academia, e o próprio TGI

**Quem é:**
- a pesquisadora de políticas educacionais (P4);
- o estudante de graduação ou pós em Geografia da Educação, como o autor
  do TGI;
- o orientador que quer replicar o estudo em outra cidade.

**O que o TGI custou a ele, e o épico entrega pronto:**
- **Montar a base:** juntar IDEB, Censo Escolar, indicadores do INEP e
  Censo 2022 por setor, e ligar cada escola ao setor no GIS. Aqui vira
  uma planilha com uma linha por escola, a versão citável e o dicionário
  das colunas.
- **Calcular as 15 correlações por etapa:** a síntese sai pronta, com n,
  intervalo e direção esperada.
- **Fazer os mapas:** saem prontos, com as mesmas classes (abaixo da
  média da rede, na média ou acima).
- **Replicar em outra cidade:** o TGI propõe isso como pesquisa futura.
  Aqui basta trocar o município, e a comparação entre redes fica
  disponível.

**O que a P4 valoriza e o épico precisa garantir:**
- método explícito;
- versão fixada (`contexto-vN`);
- ausência tratada como ausência: setor com supressão, escola sem
  coordenada, escola sem nota;
- a conta refeita fora da plataforma, com o script R no `edumapsr`.

**Pergunta que passa a ter resposta:** "O padrão de São José dos Campos
(o território pesa mais que a gestão) se repete nas redes do mesmo porte?
Em quais não se repete?" As redes que fogem do padrão são o achado de
pesquisa mais valioso.

### 4.2 O gestor da rede: P2, a secretaria municipal

**Quem é:** o secretário de educação, ou a equipe técnica da secretaria,
de uma rede com 30 a 80 escolas.

**A dor que o TGI expõe:**
- **Responsabilizar as escolas pelo IDEB sem olhar o território.** Isso
  pune quem atende os alunos mais vulneráveis e não diz o que fazer (o TGI
  cita esse limite do IDEB: "um IDEB baixo só diz que algo não vai bem").
- **Prestar contas ao conselho, ao tribunal e ao VAAR** sem um argumento
  que separe o que é da escola do que é do território.

**O que o épico entrega a ele:**
- **"O que pesa no IDEB da minha rede":** a síntese de correlações da
  própria rede, em linguagem simples, por exemplo:
  > "Nos anos finais, o IDEB das escolas acompanha de perto o INSE e a
  > renda do entorno; a formação docente não diferencia as escolas
  > (quase todas têm a mesma)."
- **O mapa da rede no território:** cada escola sobre os setores
  coloridos pela renda, pelo analfabetismo ou pelo perfil racial. Ele
  mostra onde as desigualdades da rede se sobrepõem às da cidade.
- **Os extremos da rede:** as escolas de maior e de menor IDEB lado a
  lado, com as forças internas e externas de cada uma. É o quadro que o
  secretário leva ao conselho para pedir uma política **intersetorial**
  (moradia, assistência, transporte), como recomenda o TGI.
- **Onde a escola foge do esperado** (RF-006, fase 2): as escolas com
  IDEB acima ou abaixo do que o contexto prevê. É a leitura mais útil
  para o gestor e a mais delicada (§6).

**O que a P2 valoriza e o épico precisa garantir:**
- número comparável entre escolas;
- rastro da fonte;
- dados públicos neutros e iguais para todos (decisão de posicionamento
  de 2026-11-29);
- nada que "exponha a rede sem o controle dele" vire ranking de culpa.
  O texto é sempre de contexto, nunca de veredito.

### 4.3 Os outros públicos

| Público | Uso |
|---|---|
| **P1, gestor escolar** | No painel da escola: "o território da minha escola" e onde ela fica entre as da rede com contexto parecido. Ajuda a defender a escola diante da comparação crua do IDEB. |
| **P5, órgãos de controle** | Responde de outro ângulo a pergunta das 21 rodadas: o quadro "gastam mais e entregam menos" ganha o contexto da rede. A leitura "INSE parecido" (#679) vira um caso particular deste épico. |
| **P6, terceiro setor e jornalismo** | O mapa e a síntese são a matéria "a nota da escola reflete o bairro". O texto neutro é obrigatório. |
| **P3, rede privada** | Sem impacto: as escolas privadas não têm IDEB por escola. |

---

## 5. Escopo: as capacidades do épico

1. **Escola no território (base).** Cada escola é ligada ao setor
   censitário que a contém e, como alternativa, à área de influência do
   IVET, com os indicadores do setor e a versão.
2. **O que pesa no IDEB da rede.** A síntese de correlações por rede e
   etapa, com classificação e leitura em texto (a "Figura 34" de qualquer
   rede).
3. **O mapa da rede no território.** As escolas sobre os setores, com as
   classes do TGI.
4. **Os extremos da rede.** O quadro das maiores e das menores notas, com
   as forças internas e externas.
5. **A rede entre as redes.** A distribuição das correlações entre as
   redes da UF e do porte, com a posição da rede escolhida.
6. **Onde a escola foge do esperado** (fase 2). O IDEB esperado pelo
   contexto e a diferença da escola para ele.
7. **Base e reprodutibilidade.** O CSV, o dicionário, a versão citável e
   o script R.
8. **Ingestão dos indicadores docentes e de gestão do INEP.** IRD, IED,
   ICG, AFD, ATU e HAD (depende de permissão).

---

## 6. Requisitos formais

### RF-001: Ligar cada escola ao seu território

**Ator:** sistema (ingestão)
**Descrição:** O sistema deve associar cada escola em funcionamento, de
qualquer rede, ao setor censitário do Censo 2022 que contém a coordenada
dela. Também deve guardar, como leitura alternativa, os indicadores
agregados da área de influência.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] A ligação ponto-em-polígono usa a malha de setores (`clean.malha_setor_censitario`) e as coordenadas do Censo Escolar mais recente.
- [ ] Uma escola sem coordenada, ou com coordenada fora do município, fica **sem setor**, com o motivo. Nunca recebe um setor vizinho em silêncio.
- [ ] Os indicadores do setor saem prontos por escola:
  - renda média do responsável (a per capita não é publicada por setor, #238);
  - % de pretos, pardos, indígenas e brancos;
  - % de analfabetos com 15 anos ou mais;
  - % de domicílios sem esgoto ou sem água da rede.
- [ ] A supressão é tratada **por variável**: o indicador fica ausente só quando o valor dele é nulo no setor, nunca zero (#154). O setor com `supressao_celula_pequena` fica marcado como "alguma célula suprimida" (409.864 dos 468.097 setores têm a marca, e a maioria tem renda, cor e alfabetização).
- [ ] A base tem versão citável (`contexto-v1`), com o ano do Censo Escolar, do Censo Demográfico, do IDEB e do INSE.
- [ ] Os anos diferentes ficam escritos na tela e no CSV, o limite que o TGI aponta.

### RF-002: O que pesa no IDEB da rede (síntese de correlações)

**Ator:** P2, P4, P5, P6 (público, sem login)
**Descrição:** Para uma rede municipal e uma etapa, o sistema deve medir,
entre as escolas da rede com IDEB, a associação do IDEB com cada fator
interno e externo. Deve mostrar o resultado como a síntese do TGI: tipo,
força, se confirma a literatura, e o n.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] Os fatores entram em três grupos:
  - **território:** renda, % pretos, analfabetismo, saneamento;
  - **alunos:** INSE, % brancos na matrícula, distorção idade-série;
  - **gestão e estrutura:** formação docente, infraestrutura e, depois do
    RF-008, IRD, IED, ICG, ATU e HAD.
- [ ] O coeficiente é calculado **dentro da rede**, nunca juntando municípios (lição 1 da §2).
- [ ] Cada fator traz:
  - o coeficiente;
  - o n de escolas;
  - um intervalo de confiança (bootstrap);
  - a classificação: positiva, negativa ou nula, quando o intervalo cruza zero;
  - a direção que a literatura espera, com "confirma" ou "contraintuitiva";
  - o ano do dado.
- [ ] A rede precisa de um mínimo de escolas com nota por etapa (proposta: 15; decisão D3). Abaixo dele, a tela diz "rede pequena demais para esta leitura" e não mostra coeficiente.
- [ ] Uma frase de leitura, em linguagem simples, gerada por regra a partir da síntese. Por exemplo: "o IDEB acompanha o território e o perfil dos alunos mais do que os fatores de gestão medidos".
- [ ] A tela repete sempre: "associação não é causa; correlação entre escolas não descreve alunos individuais (falácia ecológica)".
- [ ] Os textos sobre raça são neutros e descritivos: a variável mede a desigualdade do território e da matrícula, não os alunos.

### RF-003: O mapa da rede no território

**Ator:** P2, P4, P6
**Descrição:** O sistema deve mostrar as escolas da rede sobre os setores
censitários do município, coloridos por um indicador do território à
escolha. As escolas são marcadas pela classe do IDEB na rede.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] Os indicadores do território à escolha são renda, % pretos, analfabetismo e saneamento. A legenda usa quantis da própria rede.
- [ ] As classes da escola seguem o TGI: abaixo da média da rede, ou na média ou acima, por etapa.
- [ ] Clicar na escola abre um cartão com as forças internas e externas e o link para o painel da escola.
- [ ] O mapa funciona com o setor da escola e com a área de influência (decisão D1).
- [ ] O mapa pode ser exportado como imagem, para o relatório e para o TGI ou artigo.

### RF-004: Os extremos da rede

**Ator:** P2, P4, P5
**Descrição:** Para uma rede e uma etapa, o sistema deve montar o quadro
das N escolas de maior e de menor IDEB (proposta: 4 e 4, como no TGI), com
as forças internas e externas lado a lado e a razão entre os dois grupos.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] As colunas são as mesmas do RF-002, com o valor de cada escola e a razão entre os grupos. Por exemplo: "a renda do entorno das maiores é 2,5 vezes a das menores".
- [ ] Uma escola com IDEB de poucos alunos, ou sem nota, fica fora, com o aviso.
- [ ] O quadro pode ser exportado (CSV e PDF) para o conselho.

### RF-005: A rede entre as redes

**Ator:** P4, P2, P5
**Descrição:** Para um fator e uma etapa, o sistema deve mostrar a
distribuição do coeficiente entre as redes da UF (ou do Brasil), no mesmo
porte, e a posição da rede escolhida.
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] Mostra a mediana, os quartis e quantas redes têm o sinal esperado. Por exemplo: "em 88% das 78 redes de SP com 15 escolas ou mais, a renda do setor acompanha o IDEB".
- [ ] Destaca as redes que fogem do padrão (sinal oposto com intervalo que não cruza zero), com o link para a síntese de cada uma.
- [ ] Usa só redes acima do mínimo do RF-002.

### RF-006: Onde a escola foge do esperado (fase 2)

**Ator:** P2, P1
**Descrição:** O sistema deve estimar o IDEB esperado de cada escola pelo
contexto (território e alunos), dentro da rede ou entre redes
semelhantes, e mostrar a diferença entre o IDEB observado e o esperado,
com a incerteza.
**Prioridade:** Desejável (fase 2)
**Critérios de aceitação:**
- [x] O modelo é explícito e versionado (por exemplo, regressão do IDEB pelo INSE e pela renda do setor), com o R² e o erro mostrados. (#697: `ideb-esperado-v1`, pelo INSE e a localização; a renda do setor não acrescentou ao INSE.)
- [x] A diferença é mostrada como faixa ("dentro do esperado", "acima", "abaixo"), nunca como ranking.
- [x] A tela diz que a diferença não é efeito da escola: o modelo não vê fatores não medidos.
- [x] Fica fora do perfil público da escola até a decisão D5.

### RF-007: Base de análise e reprodutibilidade

**Ator:** P4
**Descrição:** O sistema deve entregar, sem login, a base com uma linha
por escola, as forças internas e externas e o IDEB, junto com a síntese do
RF-002 e o script que refaz a conta.
**Prioridade:** Essencial
**Critérios de aceitação:**
- [ ] Entrega:
  - o CSV com o dicionário das colunas, a versão `contexto-vN` e as fontes;
  - a síntese da rede também em CSV.
- [ ] Uma função no `edumapsr` refaz a síntese de uma rede a partir do CSV. O teste usa São José dos Campos, e as direções devem bater com o TGI nos fatores que existem.
- [ ] A página de fontes e metodologia ganha o cartão "Contexto do IDEB", com o método e a referência ao TGI.

### RF-008: Indicadores docentes e de gestão do INEP

**Ator:** sistema (ingestão)
**Descrição:** O sistema deve ingerir os Indicadores Educacionais do INEP
por escola e pô-los na síntese:
- Regularidade Docente (IRD);
- Esforço Docente (IED);
- Complexidade de Gestão (ICG);
- Adequação da Formação Docente (AFD);
- Média de Alunos por Turma (ATU);
- Média de Horas-aula Diárias (HAD).
**Prioridade:** Importante
**Critérios de aceitação:**
- [ ] O download depende de permissão do developer (regra do projeto).
- [ ] É uma tabela nova em `clean`, com ano, escola, indicador e valor, e a carga é idempotente.
- [ ] Até a carga, os fatores aparecem na síntese como "dado a carregar", sem inventar proxy.

---

## 7. Decisões para o developer

| Id | Decisão | Opções | Recomendação |
|---|---|---|---|
| D1 | Unidade espacial | (a) só o setor da escola, como o TGI; (b) só a área de influência do IVET; (c) o setor por padrão e a área como alternativa | **(c)**: reproduz o TGI e responde a crítica de que a escola atende mais que o próprio setor |
| D2 | Coeficiente | Pearson (o do teste e o mais citado); Spearman (robusto a poucos casos e a valores extremos) | **Spearman** na tela e os dois no CSV |
| D3 | Mínimo de escolas por rede e etapa | 10, 15 ou 20 | **15**, com intervalo de confiança sempre |
| D4 | Onde fica no produto | (a) página nova "O contexto do IDEB" ligada ao painel da rede; (b) aba no painel da rede; (c) só na base de análise | **(a)**, com um resumo no painel da rede e na comparação de redes |
| D5 | "Onde a escola foge do esperado" (RF-006) | fase 1 pública; fase 2 pública; fase 2 só com login de rede | **fase 2, primeiro com login de rede**, revendo a publicação depois de uma rodada da P2 e da P1. **Decidido pelo developer em 2026-12-12** (#697). **Revista em 2026-12-14** (rodada IE, modo autônomo, recomendação adotada): sem publicação; a própria escola vê a sua faixa (#891); a publicação volta depois do piloto da P2. **Confirmada pelo developer em 2026-12-15.** |
| D6 | Ingestão dos indicadores do INEP (RF-008) | agora, no sprint; depois, com a síntese já pronta sem eles | **depois**: o sprint 1 entrega 12 fatores; os 5 restantes entram quando o download for autorizado |
| D7 | Contato com o autor do TGI | citar só; citar e convidar a validar a replicação para São José dos Campos | **citar e, se o developer quiser, convidar a validar** (decisão de negócio) |

---

## 8. Proposta de sprint

| Ordem | Issue | Cobre |
|---|---|---|
| 1 | #690: a escola no território (setor e área, indicadores, `contexto-v1`) | RF-001 |
| 2 | #691: o que pesa no IDEB da rede (síntese; backend + `edumapsr`) | RF-002, RF-007 (parte) |
| 3 | #692: a página "O contexto do IDEB" | RF-002 (tela) |
| 4 (paralelo) | #693: o mapa da rede no território | RF-003 |
| 4 (paralelo) | #694: os extremos da rede | RF-004 |
| 5 | #695: a rede entre as redes | RF-005 |
| 6 | #696: base de análise, cartão de metodologia e script R | RF-007 |

**Backlog:**
- #697: onde a escola foge do esperado (RF-006, depois da D5);
- #698: os Indicadores Educacionais do INEP (RF-008, depois da permissão de download).

As decisões D1 a D7 (§7) são confirmadas no planejamento de cada issue.

---

## 9. Validação

1. **Replicar o TGI:** para São José dos Campos, a síntese do produto deve
   ter as mesmas direções do TGI nos fatores disponíveis. O teste de
   viabilidade (§2) já indica isso para renda, % pretos, analfabetismo,
   INSE e distorção. Divergência só com explicação: ano do dado ou
   unidade espacial.
2. **Rodada da P4:** a pesquisadora replica o TGI em outra rede do mesmo
   porte só com a plataforma, e refaz a conta pelo CSV.
3. **Rodada da P2:** o secretário prepara a apresentação ao conselho com a
   síntese, o mapa e os extremos, e diz se o texto culpa ou contextualiza
   as escolas.
4. **Rodada da P5:** o auditor usa a síntese para contextualizar o quadro
   "gastam mais e entregam menos".
5. **Revisão de texto:** neutralidade (raça, território), nenhuma
   linguagem causal e nenhum ranking de escolas.

---

## 10. Riscos

| Risco | Mitigação |
|---|---|
| Falácia ecológica: ler a correlação entre escolas como relação entre alunos | aviso fixo; o texto fala de escolas e territórios, nunca de alunos |
| Causalidade implícita ("a renda causa o IDEB") | linguagem de associação; o RF-006 explica que o modelo não vê fatores não medidos |
| Rede pequena com coeficiente instável | mínimo de escolas (D3), intervalo de confiança e "rede pequena demais" |
| Anos diferentes (IDEB 2023, Censo 2022, INSE 2023, indicadores 2024) | os anos na tela e no CSV; atualização com o IDEB 2025 quando sair |
| A escola atende alunos de fora do setor | área de influência como alternativa (D1); a matrícula por raça e o INSE vêm da própria escola |
| Variável racial lida como atributo do aluno | texto neutro e descritivo de desigualdade territorial; revisão na validação |
| Ranking de culpa entre escolas | nenhuma ordenação por resíduo na fase 1; RF-006 com login de rede (D5) |
| Coordenadas erradas de escolas | escola sem setor fica sem setor, com o motivo (RF-001); contagem na tela |
