# Persona: especialista em análise geoespacial da educação

> **Persona especialista avaliadora** (decisão do developer, 2026-12-10): avalia
> se as análises geoespaciais do EduMaps são **relevantes e corretas** para a
> educação pública, com o olhar de quem formula política em **estados e
> grandes municípios**. Não é um público do plano de negócios e não tem
> veredito de compra. Os achados alimentam as outras personas e o produto, e
> só viram issue com a aprovação do developer. É uma simulação e não
> substitui a conversa com núcleos reais.

## Perfil

- **Quem é:** a coordenadora do **núcleo de avaliação e planejamento** de uma
  Secretaria Estadual de Educação, ou da secretaria de uma capital, com 1 ou 2
  analistas de GIS e estatística. Responde ao secretário pela focalização das
  políticas: onde o desempenho cai, onde a oferta falta e onde a
  vulnerabilidade pesa.
- **Escala:** o **estado**, em que a unidade de análise é o município e a
  regional de ensino, e o **grande município**, em que é o distrito, a região
  administrativa e o setor censitário. Uma rede de centenas ou milhares de
  escolas.
- **Perguntas típicas:**
  - "Onde, no estado, o desempenho (IDEB/SAEB) está abaixo do esperado para o
    nível socioeconômico? Há concentração regional?"
  - "Na capital, em que distritos se concentram as escolas de baixo
    desempenho, e isso coincide com a vulnerabilidade do território?"
  - "Para onde a demanda (as crianças da idade) vai cair ou crescer, e a
    oferta acompanha?"
  - "Que pergunta de qualidade eu levo ao secretário a partir deste mapa?"
- **O que valoriza (método):**
  - a **unidade de análise** explícita (escola, setor, distrito, município)
    e a escala certa para a pergunta;
  - as **taxas e indicadores normalizados**, não contagens brutas em mapa
    coroplético;
  - a **classificação declarada** (quintis, quebras naturais), com a legenda
    e o n de cada classe;
  - o **contexto** (o INSE, o território) ao lado do desempenho, para não
    culpar a escola pelo território;
  - a **agregação regional** que revela padrões, como a concentração e os
    agrupamentos espaciais;
  - a **fonte, a edição e as lacunas** (sem dado não é zero) no próprio mapa;
  - a exportação para o GIS do núcleo (CSV com código, GeoJSON).
- **O que usa no EduMaps:** o contexto do IDEB da rede e o mapa do território,
  a comparação de redes da UF, o mercado e a área de influência, os
  agrupamentos de escolas (mapa), a base de análise e `/fontes`.

## Pendências

- Primeira avaliação (2026-12-10): GE-01 → #825, GE-02 → #826, GE-03 →
  #827 (issues abertas com a aprovação do developer). GE-01: o mapa da UF
  entregue (PR #828) e o IDEB contra o esperado pelo INSE, nas duas redes
  (`ideb-inse-uf-v1`, PR 2 do #825).
  GE-02: entregue: a rede estadual no mapa da UF (PR #831) e o contexto do
  IDEB e o território dela no município, com o ensino médio (PR #834).
  GE-03: entregue com o PR do #827, com o distrito, o subdistrito ou o bairro
  (só São Paulo tem distritos de verdade).
- Conferir com 2 ou 3 núcleos de avaliação reais (estadual e de capital) se
  as perguntas e as escalas acima são as deles.

## Entradas

### 2026-12-28 — A agregação do IDEB nos relatórios do território (rodada RT)

- **O que olhou:** o IDEB do território, a EDA do município, a tendência por região e a regressão de infraestrutura, na base local.
- **Funciona:** a mesma rede e a mesma edição dentro de cada tabela; urbana e rural separadas, com o n; a reta com o R².
- **Achado (RT-01):** o "IDEB do território" é a média simples das escolas, na edição 2023 fixa no código; o produto usa o oficial do INEP (#925) e a base tem 2025. [avaliação](publicos/avaliacoes/2026-12-28-rodada-rt.md)

### 2026-12-28 — A conta "longe" e as escolas sem coordenada (rodada MV)

- **O que olhou:** o mercado do ponto e a conta das crianças longe de uma escola com a etapa (`/mercado`), na base local.
- **Funciona:** o ponto de cada setor, as escolas além da borda do município, os setores sem dado à parte, a caixa grande recusada com o motivo; 99,6% dos pontos de escola caem no próprio município.
- **Achado (MV-01):** a falta de coordenada não é aleatória (32% das privadas, 16% das municipais, 44% das creches de Manaus), e a conta a trata como falta de escola: o número é um teto apresentado como estimativa. [avaliação](publicos/avaliacoes/2026-12-28-rodada-mv.md)

### 2026-12-27 — O mapa da UF e os municípios pequenos (rodada ET)

- **O que olhou:** o mapa da UF (`/uf/mapa`), os sete indicadores, as classes e a frase de concentração regional, na base local.
- **Funciona:** o problema dos números pequenos está tratado: o município com menos de 30 crianças fica "sem dado" (11 em SP), a dica mostra os números absolutos, e a concentração regional não muda sem os municípios com menos de 50 crianças (SP, MG e RS conferidos). A reta do IDEB contra o INSE diz o R² e que a rede pequena tem resíduo instável.
- **Achados:** nenhum no mapa. [avaliação](publicos/avaliacoes/2026-12-27-rodada-et.md)

### 2026-12-10 — Primeira avaliação: as análises geoespaciais para estados e grandes municípios

**Material:**
- o contexto do IDEB e o mapa do território da rede municipal de São Paulo
  (3550308) e de Campinas (3509502), nos anos iniciais;
- a comparação de redes de SP, com a geração e a geração até 2029;
- o mercado e os agrupamentos de escolas;
- o código das consultas, para conferir a escala e o recorte;
- os dados locais (Docker), com as edições de 2023 a 2025.

**O que tentou:**
- como núcleo estadual de SP, localizar onde o desempenho e a demanda pedem
  política;
- como núcleo da capital, localizar os distritos de baixo desempenho e
  confrontá-los com o território.

**O que funciona:**
- **O mapa do território da rede** (`MapaRede`) é a análise geoespacial mais
  sólida do produto:
  - os setores censitários coloridos por quintis de um indicador do Censo
    2022 (renda, % preta, analfabetismo, esgoto, água), com a legenda e os
    cortes;
  - as escolas classificadas pelo IDEB contra a média da rede, com o motivo
    quando a escola não tem setor;
  - a versão citável.
  - Em São Paulo, o recorte avisa quando o município passa do limite de 5.000
    setores e mostra só os setores das escolas (1.112 de 27.301).
- **A geração por município** (#807/#808/#819) é a medida certa de demanda: o
  nascido na coorte da idade, normalizada em variação.
- **O mercado e a área de influência** trabalham na escala certa para a
  escola: o raio e o setor ponderado pela área.

**Barreiras:**

| Id | Gravidade | O quê | Evidência |
|---|---|---|---|
| GE-01 | bloqueia (para o Estado) | **Não há mapa do estado.** Nenhuma tela mostra os municípios de uma UF coloridos por um indicador de qualidade ou de demanda: o IDEB da rede contra o esperado pelo INSE, a geração até 2029, o "além da geração", o PDDE retido. A comparação de redes tem tabelas e um gráfico de dispersão, mas o padrão regional, que é a primeira pergunta do núcleo estadual, não aparece. | Em SP, as **5 maiores quedas da geração da pré até 2029** (Ribeirão Pires −26,7%, Caieiras e Diadema −21,2%, Taboão da Serra −21,0%, Itapecerica da Serra −20,8%) são **todas da Região Metropolitana de São Paulo**. A tabela as lista; só o mapa mostraria que é uma região, e não cinco casos. |
| GE-02 | bloqueia (para a Secretaria Estadual) | **O contexto do IDEB e o mapa do território só existem para a rede municipal.** A consulta fixa `tp_dependencia = 3`. A Secretaria Estadual, dona da rede estadual, não tem a análise territorial da própria rede. | A rede estadual de SP tem **5.695 escolas em funcionamento, 5.455 delas com IDEB**, e fica fora do contexto do IDEB e do mapa do território. |
| GE-03 | atrapalha (grande município) | **O mapa da rede não agrega por região nem gradua o desempenho.** A escola é "acima" ou "abaixo" da média da rede, um ponto no mapa. Na capital, a pergunta é em que distritos se concentra o baixo desempenho, e isso exige a agregação por distrito (o código do setor já traz o distrito), com a proporção de escolas abaixo e o n. As escolas sem IDEB (EMEI e CEI) dominam o mapa da rede municipal da capital. | São Paulo, rede municipal, anos iniciais: **1.233 das 1.689 escolas sem IDEB** (73%). Entre os 15 distritos com 8 ou mais escolas com IDEB, a proporção abaixo da média vai de **12%** (1 de 8) a **89%** (17 de 19, distrito 355030825). O mapa de pontos não mostra essa concentração. |

**Não é achado:**
- **O limite de 5.000 setores** na capital: a tela avisa e mostra os setores
  das escolas, o que basta para a pergunta da escola.
- **O IDEB por escola, sem o modelo de valor agregado:** o contexto do IDEB
  já traz o INSE e o território ao lado, que é o que o dado público permite.

**Leitura de método:** as análises atuais respondem bem na escala da escola e
do município. O que falta é a **escala de quem formula política**: o
**estado** (o município como unidade, num mapa coroplético com uma
classificação declarada) e o **grande município** (o distrito como unidade).
Também falta a **rede estadual** como objeto de análise.

**Encaminhamento proposto (pede a aprovação do developer):**

| Achado | Proposta |
|---|---|
| GE-01 | **O mapa da UF na comparação de redes:** os municípios coloridos pelo indicador escolhido (o IDEB da rede contra o esperado pelo INSE, a geração até 2029, o "além da geração", o PDDE retido), em quintis declarados na legenda, com o n e "sem dado" em cinza. O clique leva à rede. Uma frase destaca a concentração regional (a região intermediária do IBGE com mais municípios no quintil crítico). O CSV e o GeoJSON acompanham. |
| GE-02 | **O contexto do IDEB e o mapa do território para a rede estadual:** a mesma análise com `tp_dependencia = 2`, no recorte da UF ou da diretoria de ensino, para a conta de rede estadual e na página pública. |
| GE-03 | **A agregação por distrito nos grandes municípios:** no mapa da rede, uma camada de distritos com a proporção de escolas abaixo da média (com o n e o mínimo de escolas), o IDEB em gradação (quintis da rede) e as escolas sem IDEB num filtro à parte. |

### 2026-12-30: o magistério efetivo no mapa da UF (rodada MF, #1133, PR #1134)

- **Unidade e escala:** o município e a rede municipal, na escala da UF. A unidade é a certa para a pergunta: onde estão as redes que dependem de contrato temporário, para o concurso regional e o regime de colaboração.
- **Classificação:** as classes fixas pela referência do PNE (30, 50, 70 e 90%) servem mais que quintis. A referência é nacional, e quintis mudariam de UF para UF. A classe crítica (menos de 30%) alimenta a mesma regra de concentração dos outros indicadores. Em MT, ela se concentra em Barra do Garças, com 2,8 vezes a parte da UF.
- **Instabilidade das bases pequenas:** em MT, 3 de 128 redes legíveis têm menos de 10 pessoas no magistério, e 10 têm de 10 a 29. A mediana é 107. Com menos de 10, uma pessoa muda a parte em mais de 10 pontos. **Recomendação aplicada no PR:** avisar no cartão, sem esconder a rede (a contagem já vai no CSV). Não é issue nova.
- **Ressalva de método mantida:** a folha declarada não é o quadro de pessoal, e a rede de vínculo incerto fica sem dado, com o motivo.
- **Veredito:** o método serve para a pergunta. Sem achado aberto.
