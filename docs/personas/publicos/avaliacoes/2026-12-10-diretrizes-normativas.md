# Avaliação: as normas do MEC e do FNDE ao lado das ações da escola (caso de uso para um épico), de 2026-12-10

O developer trouxe um caso de uso para o próximo ciclo, que deve ser um épico, e pediu que as personas o analisem e o corrijam se for o caso. É uma proposta escrita fora do projeto, em duas partes.

**A ideia:**
- guardar as normas do MEC (a fonte sugerida é o "MEC Normas") no PostgreSQL com pgvector;
- cruzá-las com as ações do plano de gestão por busca semântica;
- mostrar ao gestor as "diretrizes relacionadas" e um alerta de vedação;
- levar a base normativa à prestação de contas do PDDE.

**O exemplo:** a EMEFI Adelia Chucri Neme (35009604, São José dos Campos) e o PDDE Toda Matemática.

- **Avaliaram:** P1 (o usuário da tela), P2 (quem paga e acompanha a rede), P5 (quem recebe a prestação de contas) e o Tech Lead (o método e a arquitetura).
- **Não se aplica:**
  - **P3:** a rede privada não recebe PDDE;
  - **P4:** a pesquisa não usa o plano de gestão de uma escola;
  - **P6:** os planos são privados da escola, e a P6 só vê dados públicos.
- **Material:**
  - a proposta;
  - as fichas `gestor/planos-gestao.md`, `gestor/dinheiro-da-escola.md`, `gestor/plano-de-manutencao.md`, `gestor/documentos-planos.md` e `gestor/reunioes-atas.md`;
  - o PDDE Info da base local;
  - a verificação das fontes citadas nas páginas oficiais do MEC (2026-12-10).
- ⚠️ É uma simulação, e a funcionalidade ainda não existe: a avaliação é da proposta, não de uma tela.

## 1. O que a verificação das fontes encontrou

A proposta cita fontes e trechos com precisão (número de resolução, artigo, lista de despesas). Conferidos nas páginas oficiais:

| Afirmação da proposta | Verificação |
|---|---|
| O MEC Normas é a plataforma oficial das normas do MEC e dos órgãos vinculados | **Confirmada em parte.** A FAQ do MEC confirma o sistema ("normas editadas pelo MEC e órgãos vinculados"), com foco nas normas de 2018 em diante. O endereço `normas.mec.gov.br` não resolveu. |
| Atualização diária, extraída do Diário Oficial | **Não encontrada.** A FAQ não fala de frequência nem de extração do DOU; manda ler o ato no DOU "da forma como foi publicado". |
| Exporta a lista em CSV ou Excel | **CSV, sim; Excel, não** (pela FAQ). Sem API documentada. A vigência (revogada, alterada) não é documentada. |
| A Resolução CD/FNDE nº 24/2025 trata do Toda Matemática | **Confirmada**, mas a FAQ a descreve como os critérios técnicos de seleção das escolas. O programa se chama "Compromisso Nacional Toda Matemática". |
| A resolução permite "recursos pedagógicos para a diversificação de insumos…" | **Não encontrada.** |
| Um "Guia de Execução Financeira" lista kits, materiais manipuláveis e oficineiros | **Não encontrado.** A FAQ cita outros guias (formação continuada, orientação curricular). |
| O PDDE veda "pagamento de pessoal com ou sem vínculo empregatício" | **Não encontrada** na verificação. A resolução geral do PDDE não foi lida. |
| O PDDE Escola Acessível financia rampas | **Não encontrada** (a FAQ só cita o programa). |

**Na base local**, o PDDE Info de 2025 não tem nenhuma destinação "Toda Matemática" nem "Escola Acessível". As destinações mais comuns são:
- o PDDE Básico (109.629 escolas);
- a Educação Conectada (103.979);
- o Escola e Comunidade (28.771);
- o PDDE Básico Primeira Infância (26.441);
- o Cantinho da Leitura (17.540);
- as Diversidades (16.598).

A escola do exemplo recebeu, em 2024 e 2025, o PDDE Básico (em 2025, R$ 2.455 de custeio e R$ 2.455 de capital) e a Educação Conectada de 2024 (só capital). **O cenário do exemplo não existe nos dados:** a escola não recebe o dinheiro cujas regras o painel mostraria.

**Consequência:** os trechos "que a busca provavelmente retornaria" não podem ser tomados como conteúdo das normas. O produto não pode citar nada disso sem ler o texto oficial.

## 2. As avaliações

### P1 — a diretora (o usuário da tela)

**A pergunta dela:** "Posso gastar o dinheiro do PDDE nisso?" Ela não pergunta "que normas se parecem com a minha ação".

| Id | Achado | Gravidade |
|---|---|---|
| DN-01 | **Cinco trechos parecidos não respondem a pergunta.** A proposta mostra os trechos mais próximos com um limiar de similaridade. Ela precisa de uma resposta por ação em três estados: **há base** (o trecho que permite), **há vedação** (o trecho que proíbe) ou **não encontrei base**. Cada estado vem com o artigo, o link para o texto oficial e a frase "não é parecer jurídico". O número de similaridade não aparece. | bloqueia |
| DN-02 | **As regras do dinheiro que ela não tem.** O exemplo mostra o Toda Matemática para uma escola que só recebe o PDDE Básico. O painel começa pela **fonte do recurso que ela já marca na ação** (PDDE, Fundeb…) e pelas **destinações que a escola recebeu** (PDDE Info), não pelo acervo inteiro do MEC. | bloqueia |
| DN-03 | **O alerta depois de salvar chega tarde.** Ela já decidiu. A resposta aparece ao escrever a ação, sem bloquear. Se ela seguir apesar da vedação, registra o motivo numa linha. | atrapalha |
| DN-04 | **O custeio e o capital.** A ação já tem fonte do recurso, mas não tem a categoria. A regra muda conforme a categoria (material de consumo é custeio; equipamento é capital), e o PDDE Info paga as duas em separado. | atrapalha |
| DN-05 | **Sugerir ações pelo perfil da escola** (a extensão da proposta). Ela gostaria, mas a sugestão prescreve o que fazer com dinheiro público a partir de uma busca. Fica para depois da v1, com as personas de novo. | detalhe (fora da v1) |

**Veredito sobre a proposta:** adotaria **com ressalvas**. Com DN-01 a DN-04, o painel economiza a leitura de resoluções que ela hoje não faz. Sem elas, é uma lista de trechos que ela não sabe usar.

### P2 — o secretário (quem paga e acompanha a rede)

| Id | Achado | Gravidade |
|---|---|---|
| DN-06 | **A norma do exercício.** As destinações do PDDE mudam de ano a ano: "Escola e Comunidade 2024" e "2025" são ações diferentes, com resolução própria. O painel mostra a norma em vigor no exercício da ação ("vigente em 2025") e avisa quando a ação cai num exercício sem norma carregada. | bloqueia |
| DN-07 | **A rede vê o que as escolas planejam.** Ele quer saber, antes da prestação de contas, quais ações das escolas têm **vedação apontada** ou **nenhuma base encontrada**, por escola e por programa. Isso entra na visão da rede que ele já usa. | atrapalha |
| DN-08 | **As normas da própria rede.** O município tem decreto e portaria próprios (os prazos do PDDE que a rede informa, por exemplo). A rede poderia carregar os documentos dela no mesmo acervo, valendo só para as escolas dela. Fica para depois da v1. | detalhe (fora da v1) |

**Veredito:** adotaria, **em piloto**, com DN-06 e DN-07. O argumento de venda é forte: menos prestação de contas devolvida pelo FNDE, e a rede hoje não tem como ver isso.

### P5 — o conselheiro e o auditor (quem recebe a prestação de contas)

| Id | Achado | Gravidade |
|---|---|---|
| DN-09 | **"A base normativa que autoriza a despesa" no relatório.** Para quem audita, isso é um parecer. Uma busca semântica não autoriza nada. O relatório diz "trecho indicado pelo gestor", com o estado que o sistema apontou e se o gestor o confirmou ou o ignorou (com o motivo). Leva também a norma (número, data, artigo), o link oficial e a data da leitura. A frase "não substitui o parecer da EEx nem a análise do FNDE" acompanha o relatório. | bloqueia |
| DN-10 | **De onde veio o texto.** Cada trecho guarda a URL oficial, o número e a data do ato, a data em que foi lido e um hash do texto. A norma revogada ou alterada aparece marcada, e não some: a ação de 2024 segue ligada à norma de 2024. | bloqueia |
| DN-11 | **A trilha.** Registrar o alerta ignorado e ligar a ata que mudou a ação ao trecho que motivou a mudança: a proposta já sugere isso, e é o que dá valor ao conselho. | atrapalha (se faltar) |

**Veredito (linha do CACS, na oferta do município):** adotaria **com ressalvas**, desde que o relatório não pareça um parecer (DN-09) e o texto tenha procedência (DN-10).

### Tech Lead — o método e a arquitetura

| Id | Achado | Direção |
|---|---|---|
| TL-DN-1 | **A similaridade não separa o permitido do vedado.** "Pagar o oficineiro" fica perto tanto da permissão de contratar serviço quanto da vedação de pagar pessoal. O vetor acha os candidatos, mas não decide. | Busca híbrida (pgvector com o `tsvector` em português, que o projeto já usa no chat) restrita às normas do programa e do exercício. Depois, um modelo de linguagem classifica em base, vedação ou não encontrei, **obrigado a citar o trecho** (resposta sem trecho vira "não encontrei"). Método versionado (`diretrizes-v1`), com cartão em `/fontes`. |
| TL-DN-2 | **O limiar de 0,75 é arbitrário.** | Um **conjunto de avaliação** antes de abrir a tela: cerca de 30 ações reais de planos, com o trecho e o estado esperados, escritos à mão a partir do texto oficial. É o gate: a tela só abre com a taxa de acerto declarada. "Há base" errado é o pior erro, e ele é medido à parte. |
| TL-DN-3 | **Recortar por artigo, não por 500 tokens.** O texto legal tem estrutura (artigo, parágrafo, inciso). | Um trecho por dispositivo, com o caput junto e o artigo como metadado. O "Art. 7º, II" que a proposta quer vem de graça. |
| TL-DN-4 | **Começar por um acervo pequeno e curado, não pelo MEC Normas inteiro.** | A v1 cobre a resolução geral do PDDE e as resoluções das destinações que as escolas recebem (Básico, Educação Conectada, Escola e Comunidade, Primeira Infância, Cantinho da Leitura, Diversidades), por exercício: isso cobre as 136 mil escolas do PDDE Info. Uma tabela curada e versionada liga a destinação do PDDE Info e o exercício às normas. O CSV do MEC Normas serve de catálogo para crescer depois. Cada fonte baixada precisa da permissão do developer. |
| TL-DN-5 | **Não há modelo de embedding de texto.** O pgvector (0.8.6) está instalado, mas o único vetor é o de 6 escores das escolas semelhantes. O Ollama local tem `qwen3.5:9b`, `granite4.1:8b` e um modelo remoto, nenhum de embedding. | `bge-m3` (multilíngue, 1.024 dimensões) no serviço R, pelo mesmo padrão do provedor de LLM (#815): local se houver, remoto se não. Baixar o modelo para o Ollama é um download e pede a permissão do developer. |
| TL-DN-6 | **O texto da ação é dado interno da escola.** | Com o provedor remoto, a descrição da ação sai do servidor. O aviso e a escolha ficam no Painel de Configuração, como no Assistente. |

## 3. O caso de uso corrigido

**Contexto:** a direção da EMEFI Adelia Chucri Neme monta o plano de gestão de 2026. A escola recebe o PDDE Básico (R$ 2.455 de custeio e R$ 2.455 de capital em 2025).

1. **A ação:** "Adquirir kits de materiais manipuláveis de matemática para as turmas de 4º e 5º ano". Fonte do recurso: PDDE. Categoria: custeio (DN-04). Exercício: 2026.
2. **O que a tela faz:** enquanto ela escreve, o painel "O que as normas dizem" busca só nas normas do PDDE Básico em vigor no exercício e na resolução geral do PDDE (DN-02, DN-06).
3. **A resposta, em três estados (DN-01):**
   - "Há base: material de consumo pedagógico no custeio", com o artigo, o link para o texto oficial e "não é parecer jurídico";
   - ou "Não encontrei base nas normas do PDDE Básico de 2026", com o que foi consultado;
   - ou, para "pagar uma bolsa ao professor de matemática", "Há vedação", com o trecho.
   Os trechos de verdade saem do texto oficial carregado. Nada da proposta original é citado sem conferência.
4. **A decisão dela:** confirmar a ação ou seguir apesar do alerta, com o motivo numa linha (DN-03, DN-09). Se uma reunião mudou a ação, ela liga a ata ao trecho (DN-11).
5. **A prestação de contas:** o relatório traz, por ação, o trecho indicado, o estado apontado, a confirmação ou o motivo, e a norma com o link e a data. Leva a frase de que não substitui a análise da EEx nem a do FNDE (DN-09, DN-10).
6. **A rede:** a secretaria vê, por escola e por programa, as ações com vedação apontada ou sem base, antes do prazo da prestação (DN-07).

**Fora da v1:**
- a sugestão de ações pelo perfil da escola (DN-05);
- as normas próprias da rede (DN-08);
- os outros recursos além do PDDE (Fundeb, programas sem PDDE);
- o acervo inteiro do MEC Normas.

## 4. O épico (aberto com a aprovação do developer: #837, peças #838 a #842)

**Decisões do developer (2026-12-10):** o acervo só do PDDE; o `bge-m3` local ou remoto (o download com o OK dele); a classificação em três estados com o trecho obrigatório e o gate de avaliação.

**Épico: o que as normas dizem sobre as ações da escola (PDDE).**

| # | Peça | Achados | Camadas |
|---|---|---|---|
| 1 | **O acervo das normas do PDDE.** As normas, com a procedência (URL oficial, número, data, data da leitura, hash), os trechos por dispositivo e a vigência por exercício; a tabela curada que liga a destinação do PDDE Info e o exercício às normas; o loader; o cartão em `/fontes`. | DN-06, DN-10, TL-DN-3, TL-DN-4 | Sqitch, backend (ingestão), docs |
| 2 | **A busca e o método `diretrizes-v1`.** O embedding (`bge-m3`) e a busca híbrida restrita ao programa e ao exercício; a classificação em três estados com o trecho obrigatório; o conjunto de avaliação e o gate de acerto. | DN-01, TL-DN-1, TL-DN-2, TL-DN-5, TL-DN-6 | R (serviço analítico), backend |
| 3 | **O painel na ação.** A categoria (custeio ou capital) na ação; o painel ao escrever, nos planos de gestão e no plano de manutenção; a confirmação ou o motivo; a ligação com a ata. | DN-01 a DN-04, DN-11 | backend, frontend, ajuda |
| 4 | **Na prestação de contas.** O trecho indicado e o estado de cada ação no relatório, em PDF e CSV, com a procedência e a frase de que não é parecer. | DN-09, DN-10 | backend, frontend |
| 5 | **Na visão da rede.** As ações com vedação apontada ou sem base, por escola e por programa. | DN-07 | backend, frontend |

**A ordem:** 1, depois 2 (o gate decide se a tela abre), depois 3, depois 4 e 5.

**Decisões do developer antes do plano da peça 1:**
- o acervo inicial (só PDDE, a recomendação, ou mais amplo);
- o modelo de embedding (`bge-m3` local, com o download, ou o provedor remoto);
- a classificação por modelo de linguagem, ou só os trechos (o que derruba o DN-01);
- a permissão para baixar cada fonte oficial.
