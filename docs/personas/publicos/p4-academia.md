# Persona P4: pesquisadora em políticas educacionais

> Público **P4 — Pesquisadores e academia** 🥈 do plano de negócios
> (`publicos-alvo.md`). Perfil **e** memória: as avaliações entram em
> "Entradas" (mais recente no topo). Protocolo em [`README.md`](README.md).

## Perfil

- **Quem é:** economista da educação, doutora em políticas públicas, num
  programa de pós-graduação ou instituto. Usa microdados do Censo Escolar,
  IDEB e IBGE para estudar desigualdades regionais.
- **Quem paga:** agência de fomento, instituto ou assinatura institucional
  (R$ 20 mil a 80 mil por ano, dados ou API).
- **Dor central:** montar bases de análise **reprodutíveis** sem escrever SQL
  nem federar fontes à mão.
- **Perguntas típicas:**
  - "Municípios de porte e região semelhantes têm oferta parecida?"
  - "Quanto da variação do IDEB se associa à infraestrutura, controlando por
    rede?"
  - "Como o perfil docente muda entre regiões?"
- **O que usa:** clusters, ranking, escolas similares, comparação de redes,
  fontes de dados, busca de análises, histórico de conversas.
- **O que valoriza:** metodologia explícita e citável, versão dos dados
  fixada, dado ausente tratado como ausente (#154), possibilidade de refazer
  a conta.
- **O que a faz desistir:** número sem método, base que muda sem aviso,
  resultado que não se reproduz.
- **Fonte de leitura:** a pesquisadora educacional do repositório `eduBR` (só
  leitura) é a mesma figura do lado do pacote de dados.

## Progresso por ciclo

Veredito ao fim de cada ciclo ([fechamentos](ciclos/README.md)):

- [2026-11-12 — planos de gestão](ciclos/2026-11-12-planos-de-gestao.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-13 — visão da rede](ciclos/2026-11-13-visao-da-rede.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-13 — fluxo do INEP](ciclos/2026-11-13-fluxo-inep.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-13 — escolas semelhantes em dia](ciclos/2026-11-13-embedding-diario.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-14 — botão de salvar sem réplica](ciclos/2026-11-14-duplo-envio.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-14 — envio sem duplicidade no servidor](ciclos/2026-11-14-envio-sem-duplicidade.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-14 — suíte em paralelo e backend sem o PDL](ciclos/2026-11-14-build-e-testes.md#p4--academia-pesquisadora): sem impacto direto.
- [2026-11-15 — análises públicas legíveis e ausência honesta](ciclos/2026-11-15-analises-legiveis.md#p4--academia-pesquisadora): não adotaria por ora (mantido; sem reavaliação). Regra dos sinais versionada; ficam AN-05, AN-08, AN-09.
- [2026-11-15 — busca por município, menus em PT-BR e menos jargão](ciclos/2026-11-15-busca-e-linguagem.md#p4--academia-pesquisadora): não adotaria por ora (mantido). IDEB com edição e etapa; ficam #427 e #428.
- [2026-11-15 — agrupamento que presta contas e se reproduz](ciclos/2026-11-15-agrupamento-reprodutivel.md#p4--academia-pesquisadora): não adotaria por ora (mantido). AN-05 e AN-09 resolvidos; fica #428. Reavaliar depois dela.
- [2026-11-15 — fonte, ano e versão dos dados na tela](ciclos/2026-11-15-fontes-e-metodologia.md#p4--academia-pesquisadora): não adotaria por ora (mantido). AN-08 resolvido: os três bloqueios saíram; reavaliar.
- [2026-11-15 — ranking de redes municipais e de escolas por município](ciclos/2026-11-15-ranking-de-redes.md#p4--academia-pesquisadora): não adotaria por ora (mantido; reavaliação pendente). CSV de redes com INSE.
- [2026-11-15 — ranking com salto atípico, mínimo e ordem crescente](ciclos/2026-11-15-ranking-atipico.md#p4--academia-pesquisadora): adotaria com ressalvas (mantido). RV-01 resolvido; ficam #438 e #439.
- [2026-11-16 — versão dos dados no CSV do agrupamento](ciclos/2026-11-16-csv-versao.md#p4--academia-pesquisadora): adotaria com ressalvas (mantido). RV-03 resolvido; fica #439.
- [2026-11-16 — porte no ranking e base de análise](ciclos/2026-11-16-base-analise.md#p4--academia-pesquisadora): adotaria com ressalvas (mantido até nova rodada). RV-02 e RV-05 resolvidos; nenhum achado da reavaliação aberto.
- [2026-11-16 — avisos da base de análise](ciclos/2026-11-16-avisos-base.md#p4--academia-pesquisadora): adotaria (mantido). BA-01, BA-03 e BA-04 resolvidos; fica #445.
- [2026-11-16 — recorte por região no ranking](ciclos/2026-11-16-ranking-regiao.md#p4--academia-pesquisadora): adotaria (mantido). BA-02 resolvido no ranking (região e porte); base por região fica na assinatura. Nenhum achado aberto.
- [2026-11-16 — região na base e recorte nos CSVs](ciclos/2026-11-16-regiao-base-csv.md#p4--academia-pesquisadora): adotaria (mantido). RG-01 e RG-02 resolvidos; fica #449 (RG-03).
- [2026-11-16 — município destacado no ranking](ciclos/2026-11-16-destaque-municipio.md#p4--academia-pesquisadora): adotaria (mantido). RG-03 resolvido; nenhum achado da P4 aberto.
- [2026-11-16 — itens inexistentes e coordenadas na base](ciclos/2026-11-16-infra-inexistente.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: infraestrutura básica sem confusão e coordenadas.
- [2026-11-16 — posição pela variação e variação vazia](ciclos/2026-11-16-variacao-csv.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: as duas posições no arquivo.
- [2026-11-16 — infraestrutura básica e método dos índices](ciclos/2026-11-16-infraestrutura-basica.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: índices com método, inclusive a falha da diversidade (#459).
- [2026-11-16 — diversidade discente com a educação especial](ciclos/2026-11-16-diversidade-especial.md#p4--academia-pesquisadora): adotaria (mantido). Impacto direto: índice sem componente constante; IVET ivet-v1.4.
- [2026-11-16 — etapas oferecidas e cobertura do IDEB](ciclos/2026-11-16-etapas-cobertura.md#p4--academia-pesquisadora): adotaria (mantido). RX-02 resolvido; fica #462.
- [2026-11-16 — versão citável dos índices](ciclos/2026-11-16-versao-indices.md#p4--academia-pesquisadora): adotaria (mantido). RX-01 resolvido; nenhum achado aberto da quinta avaliação.
- [2026-11-16 — índices do EduMaps na base de análise](ciclos/2026-11-16-indices-na-base.md#p4--academia-pesquisadora): adotaria (mantido). RY-01 e RY-02 resolvidos; nenhum achado aberto da sexta avaliação.
- [2026-11-17 — índice vazio, não 0, sem registro](ciclos/2026-11-17-indices-sem-registro.md#p4--academia-pesquisadora): adotaria (mantido). RZ-01 e RZ-02 resolvidos; nenhum achado aberto da sétima avaliação.
- [2026-11-17 — partes do índice de capacitação docente](ciclos/2026-11-17-partes-capacitacao.md#p4--academia-pesquisadora): adotaria (mantido). RW-01 e RW-02 resolvidos; nenhum achado aberto da oitava avaliação.
- [2026-11-17 — cor/raça sobre os declarados](ciclos/2026-11-17-diversidade-cor-declarada.md#p4--academia-pesquisadora): adotaria (mantido), com a diversidade. RT-01 a RT-03 resolvidos; nenhum achado aberto da nona avaliação.
- [2026-11-17 — lotação por sala e por turno](ciclos/2026-11-17-atendimento-por-turno.md#p4--academia-pesquisadora): adotaria (mantido), com o atendimento. RS-01 e RS-02 resolvidos; nenhum achado aberto da décima avaliação.
- [2026-11-17 — capacidade gestora sem o zero imposto](ciclos/2026-11-17-gestora-partes.md#p4--academia-pesquisadora): adotaria (mantido). RR-01 e RR-02 resolvidos; nenhum achado aberto da décima primeira avaliação.
- [2026-11-17 — a ajuda refaz os seis índices](ciclos/2026-11-17-ajuda-refaz-indices.md#p4--academia-pesquisadora): adotaria (mantido). RQ-01 e RQ-02 resolvidos; nenhum achado aberto da décima segunda avaliação.
- [2026-11-17 — comparação de redes só com escolas em funcionamento](ciclos/2026-11-17-comparacao-redes-ativas.md#p4--academia-pesquisadora): adotaria (mantido), com a comparação de redes. RP-01 a RP-04 resolvidos; nenhum achado aberto da décima terceira avaliação.
- [2026-11-17 — agrupamento por desempenho numa etapa](ciclos/2026-11-17-agrupamento-etapa.md#p4--academia-pesquisadora): adotaria (mantido), com o agrupamento por desempenho. RO-01 e RO-02 resolvidos; nenhum achado aberto da décima quarta avaliação.
- [2026-11-17 — IDEB do perfil na mesma etapa](ciclos/2026-11-17-perfil-ideb-etapa.md#p4--academia-pesquisadora): adotaria (mantido), com o IDEB do perfil. RN-01 e RN-02 resolvidos; nenhum achado aberto da décima quinta avaliação.
- [2026-11-17 — evolução com o SAEB por etapa](ciclos/2026-11-17-evolucao-saeb-etapa.md#p4--academia-pesquisadora): adotaria (mantido), com a série do SAEB. RM-01 e RM-02 resolvidos; nenhum achado aberto da décima sexta avaliação.
- [2026-11-18 — escolas semelhantes pela distância entre as notas](ciclos/2026-11-18-semelhantes-distancia-notas.md#p4--academia-pesquisadora): adotaria (mantido), com as escolas semelhantes. RL-01 e RL-02 resolvidos; nenhum achado aberto da décima sétima avaliação.
- [2026-11-18 — IVET com o motivo certo e a versão citável](ciclos/2026-11-18-ivet-motivo-versao.md#p4--academia-pesquisadora): adotaria (mantido), com o IVET citável. RK-01 e RK-02 resolvidos; fica a régua da `ivet-v1.8` (medição no LXC).
- [2026-11-18 — folha pela pessoa, por ano e na base](ciclos/2026-11-18-folha-pessoa-ano.md#p4--academia-pesquisadora): adotaria (mantido), com a folha. RJ-01, RJ-02 e RJ-03 resolvidos; fica a cobertura do SIOPE.
- [2026-11-18 — grupo de referência do perfil pelo contexto](ciclos/2026-11-18-perfil-grupo-contexto.md#p4--academia-pesquisadora): adotaria (mantido), com o grupo de referência. RI-01 a RI-03 resolvidos; ficam as similares do Perfil.
- [2026-11-19 — escolas similares do perfil pelo contexto](ciclos/2026-11-19-perfil-similares-contexto.md#p4--academia-pesquisadora): adotaria (mantido), com as escolas similares. RH-01 e RH-02 resolvidos; nenhum achado aberto da vigésima primeira avaliação.
- [2026-11-19 — perfil da rede contra a mesma rede](ciclos/2026-11-19-perfil-rede-referencia.md#p4--academia-pesquisadora): adotaria (mantido), com o perfil da rede. RG-01 e RG-02 resolvidos; nenhum achado aberto da vigésima segunda avaliação.
- [2026-11-19 — variação do ranking de redes nas mesmas escolas](ciclos/2026-11-19-ranking-variacao-pareada.md#p4--academia-pesquisadora): adotaria (mantido), com a variação do ranking de redes. RF-01 resolvido; nenhum achado aberto da vigésima terceira avaliação.
- [2026-11-19 — versão citável dos índices nos textos](ciclos/2026-11-19-versao-indices-textos.md#p4--academia-pesquisadora): adotaria (mantido). RE-01 e RE-02 resolvidos; nenhum achado aberto da vigésima quarta avaliação.
- [2026-11-19 — lista de escolas pelo IDEB com cobertura](ciclos/2026-11-19-ranking-escolas-cobertura.md#p4--academia-pesquisadora): adotaria (mantido), com a lista de escolas pelo IDEB. RD-01 e RD-02 resolvidos; nenhum achado aberto da vigésima quinta avaliação.
- [2026-11-20 — posição da escola com empate](ciclos/2026-11-20-posicao-escola-empate.md#p4--academia-pesquisadora): adotaria (mantido), agora também com a posição da escola. RC-01 e RC-02 resolvidos; nenhum achado aberto da vigésima sexta avaliação.
- [2026-11-20 — ranking de redes só com escolas em funcionamento](ciclos/2026-11-20-ranking-redes-funcionamento.md#p4--academia-pesquisadora): adotaria (mantido), agora citando o ranking de redes. RB-01 resolvido; nenhum achado aberto da vigésima sétima avaliação.
- [2026-11-21 — painel público da escola](ciclos/2026-11-21-painel-publico-escola.md#p4--academia-pesquisadora): adotaria (mantido), agora também descrevendo a escola pelo painel público. RA-01 a RA-03 resolvidos; nenhum achado aberto da vigésima oitava avaliação.
- [2026-11-21 — folha da base por UF](ciclos/2026-11-21-base-folha-uf.md#p4--academia-pesquisadora): adotaria (mantido), agora com a remuneração em todos os municípios carregados. QZ-01 a QZ-03 resolvidos; nenhum achado aberto da vigésima nona avaliação.
- [2026-11-21 — aviso de anos na base](ciclos/2026-11-21-base-aviso-anos.md#p4--academia-pesquisadora): adotaria (mantido), com a base para a pergunta do perfil. QY-01 resolvido; nenhum achado aberto da trigésima avaliação.
- [2026-11-21 — matrículas na base](ciclos/2026-11-21-base-matriculas.md#p4--academia-pesquisadora): adotaria (mantido), agora com a base para medir a oferta. QX-01 e QX-02 resolvidos; nenhum achado aberto da trigésima primeira avaliação.
- [2026-11-21 — conveniadas](ciclos/2026-11-21-conveniadas.md#p4--academia-pesquisadora): adotaria (mantido), com a oferta da prefeitura somando as conveniadas. QW-01 resolvido; nenhum achado aberto da trigésima segunda avaliação.
- [2026-11-22 — teto das conveniadas](ciclos/2026-11-22-conveniadas-teto.md#p4--academia-pesquisadora): adotaria (mantido). QV-01 e QV-02 resolvidos; nenhum achado aberto da trigésima terceira avaliação.
- [2026-11-22 — sem formação continuada](ciclos/2026-11-22-sem-formacao-continuada.md#p4--academia-pesquisadora): adotaria (mantido), sem a ressalva no perfil docente. QU-01 e QU-02 resolvidos; nenhum achado aberto da trigésima quarta avaliação.
- [2026-11-22 — concursados vazios nas privadas](ciclos/2026-11-22-concursados-privadas.md#p4--academia-pesquisadora): adotaria (mantido), sem a ressalva entre pública e privada. QT-01 e QT-02 resolvidos; nenhum achado aberto da trigésima quinta avaliação.
- [2026-11-23 — rótulos curtos e a privada sem comparação](ciclos/2026-11-23-sobras-concursados.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o agrupamento fala do indicador do mesmo jeito em toda a tela.
- [2026-11-23 — docentes por etapa](ciclos/2026-11-23-docentes-por-etapa.md#p4--academia-pesquisadora): adotaria (mantido), sem a ressalva em modelos por etapa. QS-01 resolvido; nenhum achado aberto da trigésima sexta avaliação.
- [2026-11-23 — CEP e endereço na base](ciclos/2026-11-23-cep-endereco.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: a cobertura das coordenadas por rede no dicionário.
- [2026-11-23 — taxa de atendimento da educação infantil](ciclos/2026-11-23-taxa-atendimento-infantil.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: a população por idade na base, com fonte e ano.
- [2026-11-23 — taxa de atendimento no ranking de redes](ciclos/2026-11-23-ranking-atendimento.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o CSV dos municípios sem rodar R.
- [2026-11-23 — nomes acentuados da folha](ciclos/2026-11-23-folha-nomes-acentuados.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante: a base usa os totais.
- [2026-11-23 — fontes do ranking pelo indicador](ciclos/2026-11-23-fontes-ranking-indicador.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: a referência da população por idade na tela.
- [2026-11-23 — posição da escola sem verde fixo](ciclos/2026-11-23-posicao-sem-verde.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-23 — sinal de atenção com os números](ciclos/2026-11-23-sinais-com-numeros.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-23 — rede distrital do DF](ciclos/2026-11-23-df-rede-distrital.md#p4--academia-pesquisadora): adotaria (mantido), sem a ressalva no DF. QL-01 resolvido.
- [2026-11-23 — vagas que faltam para a meta](ciclos/2026-11-23-vagas-faltam-meta.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o déficit em vagas por recorte.
- [2026-11-23 — taxa bruta de matrícula](ciclos/2026-11-23-taxa-bruta.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o método nomeado.
- [2026-11-24 — fontes no CSV do ranking](ciclos/2026-11-24-fontes-csv-ranking.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o arquivo diz a carga.
- [2026-11-24 — folha por fonte de recurso (Fundeb)](ciclos/2026-11-24-fundeb-na-folha.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o financiamento da folha na base.
- [2026-11-24 — fechamento da folha na base](ciclos/2026-11-24-fechamento-folha.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: quanto da folha a base não cobre.
- [2026-11-24 — mês com a folha pela metade](ciclos/2026-11-24-meses-folha-incompletos.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: que meses tirar antes de modelar.
- [2026-11-24 — meses da folha por escola e da Secretaria](ciclos/2026-11-24-folha-meses-secretaria.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: em que meses a folha é por escola.
- [2026-11-24 — gasto da folha só dos meses completos](ciclos/2026-11-24-folha-meses-completos.md#p4--academia-pesquisadora): adotaria (mantido). QM-01 resolvido.
- [2026-11-24 — salário base do magistério e o piso](ciclos/2026-11-24-salario-base-piso.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: salário base e total separados.
- [2026-11-24 — registro da carga da folha](ciclos/2026-11-24-registro-carga-siope.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: data e SHA-256 da planilha.
- [2026-11-24 — docentes do Censo ao lado da folha](ciclos/2026-11-24-folha-docentes-censo.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-24 — meses em vez de competências no painel](ciclos/2026-11-24-painel-meses-categorias.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-11-24 — salário do magistério da rede inteira](ciclos/2026-11-24-salario-rede-municipal.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: a mediana da rede.
- [2026-11-24 — carga que não parece em horas](ciclos/2026-11-24-carga-nao-horas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: as contas por 40 h não misturam unidades.
- [2026-11-24 — piso na rede inteira](ciclos/2026-11-24-piso-rede-inteira.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: mesma regra na escola e na rede.
- [2026-11-24 — aviso do mês incompleto com a carga](ciclos/2026-11-24-aviso-mes-fonte.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-24 — Fundeb da folha inteira e folha por município](ciclos/2026-11-24-folha-por-municipio.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-24 — aviso de anos com o ano da folha](ciclos/2026-11-24-aviso-anos-folha.md#p4--academia-pesquisadora): adotaria (mantido). QF-01 resolvido.
- [2026-11-24 — folha detalhada do total da Secretaria](ciclos/2026-11-24-folha-secretaria.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-25 — salário da escola ao lado do da rede](ciclos/2026-11-25-salario-escola-rede.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-26 — os abaixo do piso por situação](ciclos/2026-11-26-piso-por-situacao.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-26 — a marca do piso na folha detalhada](ciclos/2026-11-26-folha-marca-piso.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto relevante.
- [2026-11-26 — a lista do ano dos abaixo do piso](ciclos/2026-11-26-lista-piso-ano.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-27 — a folha que não se compara ao ano anterior](ciclos/2026-11-27-folha-nao-compara.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-27 — o custo até o piso](ciclos/2026-11-27-custo-do-piso.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-27 — o painel da rede com toda a folha](ciclos/2026-11-27-painel-rede-inteira.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-27 — a folha e o Fundeb](ciclos/2026-11-27-folha-e-fundeb.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-27 — a porta do painel da rede](ciclos/2026-11-27-porta-da-rede.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-28 — a folha por aluno, na rede e na escola](ciclos/2026-11-28-folha-por-aluno.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-28 — o custo do reforço e a folha contra o IDEB](ciclos/2026-11-28-reforco-e-ideb.md#p4--academia-pesquisadora): adotaria (mantido). QR-01 resolvido.
- [2026-11-28 — o IDEB da escola contra o das parecidas](ciclos/2026-11-28-ideb-da-escola.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio (errata do IDEB).
- [2026-11-29 — o mercado em volta da escola](ciclos/2026-11-29-mercado-em-volta.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — os concorrentes certos e comparáveis](ciclos/2026-11-29-concorrentes.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-29 — vale abrir aqui? o mercado de um ponto](ciclos/2026-11-29-mercado-ponto.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-29 — o mapa da cidade com a oferta](ciclos/2026-11-29-mapa-com-oferta.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-29 — as creches conveniadas, uma a uma](ciclos/2026-11-29-conveniadas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-11-29 — as crianças longe da oferta](ciclos/2026-11-29-longe-da-oferta.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — comparar as redes municipais](ciclos/2026-11-29-comparar-redes.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — a declaração parcial provável](ciclos/2026-11-29-declaracao-parcial.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — o padrão e a posição de cada rede](ciclos/2026-11-29-padrao-redes.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — a proporção abaixo do piso](ciclos/2026-11-29-piso-proporcao.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-11-29 — quem gasta mais e entrega menos](ciclos/2026-11-29-gasta-mais-entrega-menos.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — a seleção na folha estimada](ciclos/2026-11-29-folha-estimada.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-29 — a folha por aluno da rede no painel](ciclos/2026-11-29-folha-aluno-painel.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-11-29 — o Fundeb estimado acima de 100%](ciclos/2026-11-29-fundeb-estimada-100.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-11-29 — a dependência e o grau da estimativa](ciclos/2026-11-29-grau-estimativa.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — a estimativa frágil pelo peso](ciclos/2026-11-30-peso-estimativa.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — as redes que a estimativa tira do quadro](ciclos/2026-11-30-excluidas-estimativa.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — os cortes de cada porte](ciclos/2026-11-30-cortes-porte.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — o alcance da seleção](ciclos/2026-11-30-alcance-selecao.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — as escolas municipais sem folha](ciclos/2026-11-30-escolas-sem-folha.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-11-30 — o INSE das redes na comparação](ciclos/2026-11-30-inse-redes.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-11-30 — a seleção contra redes de INSE parecido](ciclos/2026-11-30-inse-parecido.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-11-30 — o resultado e o núcleo antes do método](ciclos/2026-11-30-quadro-resumo.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-11-30 — de quantas escolas vem o IDEB](ciclos/2026-11-30-ideb-escolas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-01 — a entrega menor se repete?](ciclos/2026-12-01-entrega-persistente.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-01 — as leituras lado a lado](ciclos/2026-12-01-leituras-lado-a-lado.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-12-01 — o contexto do IDEB da rede (épico #689)](ciclos/2026-12-01-contexto-do-ideb.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-01 — o contexto do IDEB além do INSE](ciclos/2026-12-01-contexto-alem-do-inse.md#p4--academia-pesquisadora): adotaria (mantido). CX-02 e CX-03 resolvidos.
- [2026-12-02 — o dinheiro da escola (1ª leva)](ciclos/2026-12-02-dinheiro-da-escola.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-02 — o dinheiro da educação do município (2ª leva)](ciclos/2026-12-02-dinheiro-da-educacao-municipio.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-03 — o dinheiro da educação com os dados do país](ciclos/2026-12-03-dinheiro-dados-do-pais.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-03 — o caminho da diretora no dinheiro (rodada P1/P2)](ciclos/2026-12-03-p1-p2-caminho-da-diretora.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-03 — a frente P2 no dinheiro da rede](ciclos/2026-12-03-p2-dinheiro-da-rede.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo.
- [2026-12-06 — a rodada P3 a P6, do dinheiro ao mercado](ciclos/2026-12-06-p3-p6-dinheiro-e-mercado.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-06 — a rodada com todas as personas](ciclos/2026-12-06-todas-as-personas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-07 — a rodada DT, do PDDE retido às redes que perdem alunos](ciclos/2026-12-07-rodada-dt.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-09 — a rodada DU, das prefeituras que seguram o PDDE às crianças da idade](ciclos/2026-12-09-rodada-du.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-09 — a rodada DV, a geração que vem e o atrasado que some](ciclos/2026-12-09-rodada-dv.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-10 — a rodada DW, o Assistente que confere e a geração que vem](ciclos/2026-12-10-rodada-dw.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-10 — o mapa da UF, a rede estadual e a porta das análises](ciclos/2026-12-10-mapa-da-uf.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-10 — as divisões do IBGE no mapa da rede e o IDEB contra o esperado pelo INSE](ciclos/2026-12-10-divisoes-e-ideb-inse.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto.
- [2026-12-10 — as normas do PDDE e o método que diz se a despesa tem base](ciclos/2026-12-10-normas-pdde.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-10 — o painel "O que as normas do PDDE dizem" na ação e na manutenção](ciclos/2026-12-10-painel-normas-pdde.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto novo.
- [2026-12-10 — as normas do PDDE na prestação de contas e na visão da rede](ciclos/2026-12-10-normas-prestacao-e-rede.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-10 — o assessor do gestor, v1](ciclos/2026-12-10-assessor-v1.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-10 — os apontes do assessor na visão da rede](ciclos/2026-12-10-assessor-rede.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-11 — o acervo das destinações e o que a norma permite](ciclos/2026-12-11-assessor-normas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-11 — as dores de um diretor de capital no assessor](ciclos/2026-12-11-assessor-diretor.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-12 — onde o IDEB perde](ciclos/2026-12-12-ideb-decomposto.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-12 — onde o IDEB perde, na rede](ciclos/2026-12-12-ideb-decomposto-rede.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio.
- [2026-12-13 — o IDEB e o esperado pelo contexto](ciclos/2026-12-13-ideb-esperado.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno.
- [2026-12-13 — a vigia diária do dados.gov.br](ciclos/2026-12-13-monitor-dados-gov.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto direto.
- [2026-12-14 — a ajuda do Painel de Configuração](ciclos/2026-12-14-config-ajuda.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-15 — o IDEB esperado, onde a escola perde e há quanto tempo](ciclos/2026-12-15-ideb-esperado-v2.md#p4--academia-pesquisadora): adotaria (mantido). Impacto pequeno: o método trata a volatilidade da faixa.
- [2026-12-15 (ii) — o assessor antes do piloto da rede](ciclos/2026-12-15-assessor-antes-do-piloto.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-15 (iii) — a primeira semana do piloto da rede](ciclos/2026-12-15-primeira-semana-piloto.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-15 (iv) — o documento da rede para o conselho](ciclos/2026-12-15-documento-do-conselho.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo: o Fundeb inteiro; falta a versão do calculado (FU-02).
- [2026-12-15 (v) — o Fundeb com versão, precisão e entre municípios](ciclos/2026-12-15-fundeb-entre-municipios.md#p4--academia-pesquisadora): adotaria (mantido; condição do FU-02 atendida). Impacto alto: versão e precisão.
- [2026-12-15 (vi) — o CNPJ fictício não liga concorrentes](ciclos/2026-12-15-cnpj-ficticio.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto.
- [2026-12-15 (vii) — o Fundeb por matrícula com as conveniadas](ciclos/2026-12-15-fundeb-conveniadas.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo: as duas contagens no CSV.
- [2026-12-15 (viii) — o IDEB 2025](ciclos/2026-12-15-ideb-2025.md#p4--academia-pesquisadora): adotaria (mantido). Impacto médio: a série 2005–2025 com a carga registrada.
- [2026-12-15 (ix) — o IDEB oficial da rede](ciclos/2026-12-15-ideb-oficial-rede.md#p4--academia-pesquisadora): adotaria (mantido; a condição do IO-02 atendida). Impacto médio: a série oficial por rede e o IDEB do município corrigido na API.
- [2026-12-16 (i) — as partes do IDEB da rede](ciclos/2026-12-16-partes-ideb-rede.md#p4--academia-pesquisadora): adotaria (mantido; a ressalva do CR-03 atendida). Impacto médio: as partes oficiais na API e o método v2.
- [2026-12-16 (ii) — a oficina do Projeto de Formação](ciclos/2026-12-16-oscs-oficina.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo: a base das associações versionada, com a cobertura medida.
- [2026-12-16 (iii) — a oficina onde falta associação perto](ciclos/2026-12-16-oficina-entorno.md#p4--academia-pesquisadora): adotaria (mantido). Impacto baixo: a cobertura medida e os nomes do OSM corretos.
- [2026-12-17 — o produto no LXC](ciclos/2026-12-17-produto-no-lxc.md#p4--academia-pesquisadora): adotaria (mantido). Impacto alto: o dicionário e o CSV da folha da base de análise abrem em 5 s (antes, mais de 3 min); com o adendo (#963), a base por escola com a remuneração também (MT em 5 s, antes mais de 17 min).
- [2026-12-17 (ii) — o Mural Público](ciclos/2026-12-17-mural-publico.md#p4--academia-pesquisadora): adotaria (mantido). Sem impacto: dado autodeclarado, seletivo e sem exportação na v1.
- [2026-12-17 (iii) — os vídeos de demonstração](ciclos/2026-12-17-demos-em-video.md#p4--academia-pesquisadora): sem impacto: vídeo de uso não muda a pesquisa.
- [2026-12-17 (iv) — a foto, as redes e a galeria do Mural](ciclos/2026-12-17-mural-personalizacao.md#p4--academia-pesquisadora): sem impacto: a imagem não vira dado de pesquisa.
- [2026-12-18 — a retirada de imagem no piloto e a fila da rede](ciclos/2026-12-18-mural-retirada-e-fila.md#p4--academia-pesquisadora): sem impacto: a retirada de imagem não vira dado de pesquisa.
- [2026-12-18 (ii) — as associações nas Relações institucionais](ciclos/2026-12-18-associacoes-nas-relacoes.md#p4--academia-pesquisadora): sem impacto: a medida é da escola e não vira dado de pesquisa.
- [2026-12-18 (iii) — os textos da imagem no Mural](ciclos/2026-12-18-mural-textos-imagem.md#p4--academia-pesquisadora): sem impacto: os textos da imagem não viram dado de pesquisa.
- [2026-12-18 (iv) — a gestão da escola no Censo](ciclos/2026-12-18-gestao-no-censo.md#p4--academia-pesquisadora): sem impacto: o Censo dos gestores já é público no INEP.
- [2026-12-18 (v) — a trilha de formação em gestão](ciclos/2026-12-18-trilha-formacao.md#p4--academia-pesquisadora): sem impacto: o catálogo não é dado de pesquisa.
- [2026-12-18 (vi) — o nome da escola no Mural e a trilha com oferta](ciclos/2026-12-18-gm-filtro-e-trilha.md#p4--academia-pesquisadora): sem impacto: nada muda no dado de pesquisa.
- [2026-12-18 (vii) — a rede indica e o conselho vê as retiradas](ciclos/2026-12-18-gm-indica-e-conselho.md#p4--academia-pesquisadora): sem impacto: nada muda no dado de pesquisa.
- [2026-12-19 — a revisão de UX por público](ciclos/2026-12-19-revisao-ux.md#p4--academia-pesquisadora): impacto médio: o /fontes com busca, de 150 para 3,3 telas.
- [2026-12-20 — a folha do LXC](ciclos/2026-12-20-folha-lxc.md): impacto médio: a base por escola com a folha cobre as 95.200 escolas da folha de 2025.
- [2026-12-21 — o calendário](ciclos/2026-12-21-calendario.md): sem impacto: nada público nem dado novo.
- [2026-12-21 — a conferência do Censo](ciclos/2026-12-21-conferencia-censo.md): sem impacto direto: a série das escolas é pública para o leitor, sem tela nova.
- [2026-12-21 — os pedidos da rede](ciclos/2026-12-21-pedidos-da-rede.md): sem impacto: dado interno, fechado ao leitor.
- [2026-12-21 — o Telegram e o WhatsApp da rede](ciclos/2026-12-21-whatsapp-telegram.md): sem impacto: dado interno, fechado ao leitor.
- [2026-12-21 — o Indique na escola, o mapa do entorno e a página do dinheiro](ciclos/2026-12-21-indique.md): sem impacto: a autoavaliação é dado interno, fechado ao leitor.
- [2026-12-21 — o convite das escolas em lote](ciclos/2026-12-21-convite-em-lote.md): sem impacto: o convite é dado interno da conta.
- [2026-12-21 — a autoavaliação no documento do conselho](ciclos/2026-12-21-autoavaliacao-conselho.md): sem impacto: nada novo é público.
- [2026-12-22 — as vias por padrão, o Indique no calendário e a frase da rede](ciclos/2026-12-22-ajustes-oe.md): sem impacto: nada novo é público.
- [2026-12-22 — o convite vencido e o reenvio em lote](ciclos/2026-12-22-convite-vencido.md): sem impacto: nada novo é público.
- [2026-12-22 — as mensagens da diretora em palavras](ciclos/2026-12-22-mensagens-diretora.md): sem impacto: nada novo é público.
- [2026-12-22 — o ano de referência no documento do conselho](ciclos/2026-12-22-conselho-ano.md): sem impacto: nada novo é público.
- [2026-12-22 — os convites vencidos no painel da rede](ciclos/2026-12-22-painel-convites-vencidos.md): sem impacto: nada novo é público.
- [2026-12-23 — os servidores do mapa em ordem](ciclos/2026-12-23-overpass-servidores.md): sem impacto: nada novo é público.
- [2026-12-23 — o ano do dinheiro no documento do conselho](ciclos/2026-12-23-conselho-ano-dinheiro.md): sem impacto: nada novo é público.
- [2026-12-23 — o dinheiro no ano de referência e os demos](ciclos/2026-12-23-demos-e-dinheiro-do-ano.md): sem impacto: nada novo é público.
- [2026-12-23 — os repasses de 2024 e 2026 e o mapa dos vídeos](ciclos/2026-12-23-repasses-e-mapa-dos-videos.md): impacto baixo: a série dos repasses passa de um a três anos.
- [2026-12-24 — os repasses dizem até que mês vão](ciclos/2026-12-24-repasses-ate-o-mes.md): sem impacto: a página pública do dinheiro não mudou.
- [2026-12-26 — a licença e os arquivos dos repasses em /fontes](ciclos/2026-12-26-fontes-repasses.md): adotaria (mantido). Impacto médio: a licença e os arquivos dos repasses para citar e reproduzir.
- [2026-12-26 — o ano aberto na página pública e os anos dos arquivos](ciclos/2026-12-26-ano-aberto-e-anos-dos-arquivos.md): adotaria (mantido). Impacto médio: o CSV público marca o ano aberto; o cartão da fonte diz os anos dos arquivos.
- [2026-12-27 — o ano aberto no PDDE da página pública](ciclos/2026-12-27-pdde-ano-aberto.md): adotaria (mantido). Impacto médio: o CSV público marca o ano aberto no PDDE.
- [2026-12-27 — o ano aberto no painel do PDDE da escola](ciclos/2026-12-27-pdde-escola-ano-aberto.md): sem impacto: o painel fica na área do gestor.
- [2026-12-27 — o mês do PDDE nas redes não municipais](ciclos/2026-12-27-rede-pdde-mes-da-carga.md): sem impacto: o dinheiro da rede fica na área logada.
- [2026-12-27 — o contexto do IDEB sem espera nas capitais](ciclos/2026-12-27-contexto-ideb-cache.md): adotaria (mantido). Impacto médio: as capitais abrem sem espera, com o mesmo resultado.
- [2026-12-27 — a escola paralisada ou extinta](ciclos/2026-12-27-escola-fora-de-funcionamento.md): adotaria (mantido). Impacto médio: a escola que não abre diz que fechou, e quando.
- [2026-12-27 — a rede estadual no ranking](ciclos/2026-12-27-ranking-rede-estadual.md): adotaria (mantido). Impacto alto: o ensino médio entre os municípios com a rede que o oferece.
- [2026-12-28 — o mercado da escola sem coordenada](ciclos/2026-12-28-mercado-escola-sem-coordenada.md): sem impacto: usa a base de análise.
- [2026-12-28 — as crianças longe e as escolas sem coordenada](ciclos/2026-12-28-longe-escolas-sem-coordenada.md): sem impacto: usa a base de análise.
- [2026-12-28 — os relatórios na edição mais recente do IDEB](ciclos/2026-12-28-relatorios-ideb-ultima-edicao.md): impacto baixo: a versão e o commit do eduBR em cada relatório e em /fontes.
- [2026-12-28 — os relatórios pela conta da rede](ciclos/2026-12-28-relatorios-pela-rede.md): sem impacto: usa a base de análise.
- [2026-12-29 — a resposta confiável do Assistente](ciclos/2026-12-29-assistente-confiavel.md): sem impacto: usa a base de análise.
- [2027-01-01 — encerrar a pesquisa com a comunidade](ciclos/2027-01-01-pesquisa-encerrar.md): sem impacto: lê a consulta só pelo Mural, e o agregado não mudou.
- [2027-01-01 — o cartaz do QR das listas](ciclos/2027-01-01-listas-cartaz.md): sem impacto: não lê contatos.
- [2027-01-01 — o cadastro procura a escola pelo nome](ciclos/2027-01-01-cadastro-escola-pelo-nome.md): sem impacto: não tem conta de escola.
- [2027-01-02 — quem mora em volta da escola](ciclos/2027-01-02-quem-mora-em-volta.md): sem impacto: não tem a seção.
- [2027-01-02 — os envios dizem a quem chegou](ciclos/2027-01-02-envios-a-quem-chegou.md): sem impacto: não manda mensagens pela escola.
- [2027-01-02 — a página inicial acha a escola pelo nome](ciclos/2027-01-02-pagina-inicial.md): sem impacto: a entrada de dados já respondia.

## Pendências

- **Rodada BP (2026-12-30):** decisões aceitas (a busca pelo nome só no escopo da conta, sem contato); reavaliar quando #1116 (BP-01) e #1117 (BP-02) tiverem tela.
- Planos de gestão: **não se aplica** (motivo na matriz do
  [`README.md`](README.md)).
- Análises públicas: reavaliada em 2026-11-16 (**adotaria**). Os achados
  RV-01 a RV-05 foram entregues (#440 a #443). BA-01, BA-03 e BA-04 entregues
  (#446). BA-02 entregue no ranking (#447); a base por região fica na
  assinatura (decisão de produto). Quarta rodada (2026-11-16, **adotaria**):
  RG-01 a RG-03, detalhes, entregues (#450 e #451). Nenhum achado aberto. Quinta rodada
  (2026-11-16, **adotaria**): RX-02 entregue (#463) e RX-01 entregue
  (#464). Sexta rodada (2026-11-16, **adotaria**): RY-01 (índices fora da
  base) e RY-02 (versão no nome do CSV) → #465, entregues
  (#466). Sétima rodada
  (2026-11-17, **adotaria**): RZ-01 (índice 0 para escola sem registro) e
  RZ-02 (dicionário da infraestrutura) → #467 (opção A, `indices-v3`),
  entregues (#468). Oitava rodada (2026-11-17, **adotaria**): RW-01 (partes do
  índice de capacitação fora da base) e RW-02 (pesos normativos não ditos),
  → #469, entregues (#470). Nona rodada (2026-11-17, **adotaria**, sem
  a diversidade): RT-01 (parte racial mede a cor não declarada), RT-02
  (partes da diversidade fora da base) e RT-03 (motivo do INSE vazio)
  → #471, entregues (#472). Décima rodada (2026-11-17, **adotaria**, sem o
  atendimento): RS-01 (alunos por sala sem os turnos) e RS-02 (partes do
  atendimento fora da base) → #473, entregues (#474). Décima primeira rodada
  (2026-11-17, **adotaria**): RR-01 e RR-02, detalhes da capacidade gestora
  → #475 (fórmula, `indices-v6`), entregues (#476). Décima segunda rodada (2026-11-17, **adotaria**): RQ-01 (expressão R da
  ajuda errada para a capacidade gestora) e RQ-02 (infraestrutura e
  sustentabilidade sem partes na base) → #477, entregues (#478). Décima terceira rodada (2026-11-17, **adotaria**, sem a
  comparação de redes): RP-01 (escolas fechadas contadas), RP-02 (n e etapa
  do perfil), RP-03 e RP-04 (detalhes) → #479, entregues (#480). Décima quarta rodada (2026-11-17, **adotaria**, sem o
  agrupamento por desempenho): RO-01 (etapas misturadas) e RO-02 (fossa
  como falta) → #481 (modo autônomo), entregues (#482). Décima quinta rodada (2026-11-17, **adotaria**, sem o IDEB
  do perfil): RN-01 (médias de etapas misturadas) e RN-02 (uma etapa só)
  → #483 (modo autônomo), entregues (#484). Décima sexta rodada (2026-11-17, **adotaria**, sem a série
  do SAEB): RM-01 (SAEB só dos anos iniciais) e RM-02 (▲ 0.0) → #485
  (modo autônomo), entregues (#486).
  Décima sétima rodada (2026-11-18, **adotaria**, sem as escolas
  semelhantes do painel): RL-01 (cosseno ignora o nível das notas) e RL-02
  (cartão sem o quanto se parece; ajuda) → #487, entregues (#488).
  Décima oitava rodada (2026-11-18, **adotaria**, sem o IVET): RK-01
  (privacidade dada como motivo do IVET sem os blocos de território) e RK-02
  (ajuda na `ivet-v1.2`, régua de antes da escala log, IVET fora de
  `/fontes`) → #489, entregues (#490); a régua da `ivet-v1.8` volta depois
  da medição no LXC.
  Décima nona rodada (2026-11-18, **adotaria**, sem a folha): RJ-01
  (profissionais contados pelo CPF mascarado), RJ-02 (totais de anos
  diferentes sem o período) e RJ-03 (folha por escola sem saída para
  baixar) → #491, entregues (#492).
  Vigésima rodada (2026-11-18, **adotaria**, sem o grupo de referência do
  perfil): RI-01 (grupo formado com o próprio IDEB), RI-02 (INSE como sinal
  de atenção) e RI-03 (N do grupo no lugar do N com dado) → #493,
  entregues (#494); ficam as escolas similares do Perfil (usam o IDEB).
  Vigésima primeira rodada (2026-11-18, **adotaria**, sem as escolas
  similares do perfil): RH-01 (similares escolhidas pelo IDEB) e RH-02 (só
  as primeiras 299 escolas do município) → #495, entregues (#496).
  Vigésima segunda rodada (2026-11-19, **adotaria**, sem o perfil da rede):
  RG-01 (rede comparada com o Brasil de todas as redes) e RG-02 (grupos da
  rede = último agrupamento gravado) → #497, entregues (#498).
  Vigésima terceira rodada (2026-11-19, **adotaria**, sem a variação do
  ranking de redes): RF-01 (variação compara escolas diferentes) → #499,
  entregue (#500).
  Vigésima quarta rodada (2026-11-19, **adotaria**): RE-01 (versão citável
  dos índices diverge entre os textos) e RE-02 (arquivos da carga
  prometidos e ausentes) → #501, entregues (#502).
  Vigésima quinta rodada (2026-11-19, **adotaria**, sem a lista de escolas
  pelo IDEB para descrever o município): RD-01 (cobertura do IDEB não dita)
  e RD-02 (escolas fora de funcionamento na lista) → #503, entregues
  (#504).
  Vigésima sexta rodada (2026-11-19, **adotaria**, sem a posição da escola):
  RC-01 ("acima de X%" conta os empates como abaixo) e RC-02 (posição do
  IDEB com escolas fora de funcionamento, sem ajuda) → #506, entregues
  (#507).
  Vigésima sétima rodada (2026-11-20, **adotaria**, sem citar o ranking
  de redes): RB-01 (o ranking de redes conta escolas fora de
  funcionamento e não se refaz pela base) → #508, entregue (#509).
  Vigésima oitava rodada (2026-11-21, **adotaria**, sem o painel público
  para descrever a escola): RA-01 (etapas e infraestrutura apagadas que a
  escola tem), RA-02 (matrículas contadas duas vezes, porte sem fonte) e
  RA-03 (cartões sem o empate, ajuda do painel vazia) → #510, entregues
  (#511).
  Vigésima nona rodada (2026-11-21, **adotaria**, com a remuneração só para
  Cuiabá): QZ-01 (ano da folha único para o Brasil, sem dizer quem tem
  folha), QZ-02 (educação infantil sem magistério, motivo não dito) e QZ-03
  (`prof_magisterio` não é o número de professores) → #512, entregues
  (#513).
  Trigésima rodada (2026-11-21, **adotaria**, com a base para a pergunta
  do perfil): QY-01 (cruzamento de anos só dito com edição antiga do IDEB)
  → #514, entregue (#515).
  Trigésima primeira rodada (2026-11-21, **adotaria**, sem a base para
  medir a oferta): QX-01 (a base não traz o número de matrículas) e QX-02
  (comparação de redes junta creche e pré-escola e não exporta) → #516,
  entregues (#517).
  Trigésima segunda rodada (2026-11-21, **adotaria**, com as matrículas,
  sem as conveniadas): QW-01 (creches conveniadas com o poder público na
  rede privada, sem a parceria na base) → #518, entregue (#519).
  Trigésima terceira rodada (2026-11-21, **adotaria**, com a oferta pública
  somando as conveniadas): QV-01 (a soma das conveniadas é um teto, sem
  aviso) e QV-02 (o código da ajuda para no `subset` e a junção perde
  municípios) → #520, entregues (#521).
  Trigésima quarta rodada (2026-11-22, **adotaria**, com ressalva no
  perfil docente): QU-01 ("sem especialização" mede quem não fez formação
  continuada) e QU-02 (duas medidas de formação continuada sem a relação
  dita) → #522, entregues (#523).
  Trigésima quinta rodada (2026-11-22, **adotaria**, com ressalva na
  comparação entre pública e privada): QT-01 (concursados 0 nas privadas,
  onde o Censo não pergunta, no agrupamento, no índice e no ranking) e
  QT-02 (o agrupamento ainda fala `prop_sem_especializacao` e mostra o
  comentário inteiro do banco) → #524, entregues (#525).
  Trigésima sexta rodada (2026-11-22, **adotaria**, com ressalva em
  modelos por etapa): QS-01 (a docência é da escola inteira e mistura as
  etapas, sem os docentes por etapa na base) → #529, entregue (#530).
  Trigésima sétima rodada (2026-11-23, **adotaria**, com ressalva no DF):
  QL-01 (no Distrito Federal a rede distrital e as conveniadas com o
  governo distrital somem da taxa da rede e do teto) → #545, entregue (#546).
  Trigésima oitava rodada (2026-11-24, **adotaria**, com ressalva no gasto
  anual de 2025 em Cuiabá): QM-01 (os meses incompletos marcados, sem como
  tirá-los da conta) → #561, entregue (#562).
  Trigésima nona rodada (2026-11-24, **adotaria**, modo autônomo): QF-01
  (o aviso de anos diferentes não fala da folha) → #583, entregue (#584).
  Quadragésima rodada (2026-11-28, **adotaria**, modo autônomo): QR-01 (a
  folha por aluno e o IDEB sem tela que os cruze) → #627, entregue (#630).
- Voltar a checar quando houver mais de um Censo carregado (séries) ou base
  nacional (assinatura).
- O contexto do IDEB, replicar o TGI em Taubaté (2026-12-01, quadragésima
  primeira rodada, **adotaria**): CX-02 (o território sem separar do INSE) → #707, entregue (#709), e
  CX-03 (o tipo no limite do zero, detalhe) → #708, entregue (#711).
- Citar o dinheiro da educação (2026-12-03, **adotaria**): DR-02 (`/fontes` sem as fontes e os métodos do dinheiro), → entregue(s) (#774–#777, 2026-12-06).
- O dinheiro dos municípios do país numa base (2026-12-06, **adotaria**): DS-05 (sem a base municipal do dinheiro) e DS-01 → #778, #782.
- Quem perde alunos recebe menos? (2026-12-07, **adotaria**): DT-03 (a comparação sem a evolução das matrículas, #790) → entregues (#792–#795, 2026-12-07).
- Em que etapa as redes perdem alunos? (2026-12-08, **adotaria**): DU-03 (a comparação só no total) → issues abertas em 2026-12-08 (DU-03 → #799, entregue (#803)).
- A queda da pré-escola é demográfica, rede a rede? (2026-12-09, **adotaria**): DV-02 (a comparação por etapa sem a geração) → issue aberta em 2026-12-09 (#808), entregue (#812).
- Quais redes vão perder mais crianças? (2026-12-09, **adotaria**): DW-02 → issue aberta em 2026-12-09 (#819), entregue (#823).
- Onde o IDEB perde (2026-12-12, **adotaria**): DX-02 → #881, entregue (#883).

## Entradas

### 2026-12-30 — A busca de pessoas, planejada (rodada BP)

- **Adotaria a parte agregada; o nome não serve à pesquisa** e pesa no comitê de ética.
- **BP-03 (detalhe):** a parte de temporários e a de pessoas em mais de uma escola, por escola e por rede, na tela (BP-01) e dela na base de análise. Detalhe na [rodada BP](avaliacoes/2026-12-30-rodada-bp.md).

### 2026-12-27 — As telas do estado: o mapa da UF, o fluxo e o ranking de redes (rodada ET)

- **Perguntas:** "Como está o ensino médio da rede estadual em cada município?"
- **Funciona:** o mapa da UF e o fluxo entre as redes se explicam (a reta com o R², o mínimo de escolas, o mínimo de crianças).
- **Barreiras:**
  - **atrapalha (ET-01):** o ranking do ensino médio compara só redes municipais (6 no Brasil, 3 em SP); a rede estadual, que tem a etapa, não entra.
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-et.md)

### 2026-12-27 — Os caminhos públicos: a busca, o perfil e o contexto do IDEB (rodada BU)

- **Perguntas:** "A escola da lista ainda funciona? O contexto do IDEB das capitais abre?"
- **Funciona:** a base de análise, o território e o IDEB decomposto, rápidos e explicados.
- **Barreiras:**
  - **atrapalha (BU-01):** a busca lista escolas paralisadas e extintas sem marca, e o perfil diz "Escola não encontrada".
  - **atrapalha (BU-02):** o contexto do IDEB das capitais leva de 8 a 11 s.
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-bu.md)

### 2026-12-27 — O ano aberto no PDDE, da página pública à escola (rodada GP)

- **Perguntas:** "O CSV marca o PDDE do ano aberto?"
- **Funciona:** a linha do PDDE do ano aberto no CSV.
- **Barreiras:** nenhuma nova.
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-gp.md)

### 2026-12-26 — O ano aberto na página pública e os anos dos arquivos (rodada PU)

- **Perguntas:** "Posso somar o PDDE das escolas por ano?"
- **Funciona:** a linha "ano ainda aberto na base" no CSV; os anos dos arquivos no cartão da fonte.
- **Barreiras:**
  - **atrapalha (PU-01):** a seção do PDDE por rede e ano mostra o ano aberto como inteiro.
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-26-rodada-pu.md)

### 2026-12-26 — Os repasses até o mês e a fonte dos repasses (rodada MD)

- **Perguntas:** "Posso reproduzir os repasses de cada ano?"
- **Funciona:** a licença e os arquivos com sha256 no cartão dos repasses.
- **Barreiras:**
  - **atrapalha (MD-01):** a página pública do dinheiro do município não diz até que mês vai o ano aberto.
  - **detalhe (MD-02):** o período diz "2023–2025" e os arquivos são só de 2025, sem dizer de que anos são.
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-26-rodada-md.md)

### 2026-12-23 — Os repasses e o mapa dos vídeos (rodada TR)

- **Perguntas:** "Como eu cito os repasses e reproduzo a base?"
- **Funciona:** `/fontes` diz o período (2024–2026) e a data da carga.
- **Barreiras:**
  - **atrapalha (TR-02):** sem a licença (CC-BY-4.0) e sem os arquivos com sha256, que a carga registra; e o registro guarda só a última carga (2024).
- **Veredito:** **adotaria** (mantido). [avaliação](avaliacoes/2026-12-23-rodada-tr.md)

### 2026-12-20 — O próximo ciclo da gestão (rodada OP, proposta)

- **Impacto baixo.** O Indique agregado e anônimo por rede, com o consentimento das escolas, seria a única frente com dado novo de pesquisa. O Censo ativo melhora o dado na origem, mas aparece no microdado do INEP. [avaliação](avaliacoes/2026-12-20-proximo-ciclo-gestao.md)

### 2026-12-17 — A personalização do Mural entregue (rodada PE)

- **Não se aplica:** imagem e link não são dado de pesquisa. [avaliação](avaliacoes/2026-12-17-mural-personalizacao-entregue.md)

### 2026-12-17 — A personalização do Mural (rodada PZ, proposta)

- **Não se aplica:** imagem e link não são dado de pesquisa.

### 2026-12-17 — Os vídeos de demonstração do Mural (rodada VD, proposta)

- **Não se aplica:** o Mural é autodeclarado e sem exportação; vídeo de uso não muda a pesquisa. Consolidação em [`avaliacoes/2026-12-17-demos-em-video.md`](avaliacoes/2026-12-17-demos-em-video.md).

### 2026-12-16 — As partes do IDEB da rede (N e P)

- **Pergunta:** a decomposição do IDEB da rede usa N e P da rede? O desempenho pela API fecha a conta?
- **Achados:**
  - CR-01: a série da rede é a da escola mediana, com a composição mudando a cada edição; o INEP divulga N e P da rede;
  - CR-03 (detalhe): na API do desempenho, o IDEB é oficial, mas a nota, o SAEB e a aprovação são médias das escolas (Salvador: 5,79 × 0,99 ≠ 5,6).
- **Veredito:** adotaria (mantido), com a ressalva do CR-03. Consolidação em [`avaliacoes/2026-12-16-componentes-ideb-rede.md`](avaliacoes/2026-12-16-componentes-ideb-rede.md).

### 2026-12-15 (noite) — O IDEB do município na API

- **Pergunta:** o "IDEB do município" que a API devolve é o do INEP?
- **Achados:** IO-02 (#920). É o máximo entre as escolas, de todas as redes e edições: em média, 0,75 ponto acima do oficial da rede pública nos anos iniciais; em 1.874 municípios, 1 ponto ou mais.
- **Veredito:** adotaria (mantido), com a condição do IO-02 para usar a API municipal. Consolidação em [`avaliacoes/2026-12-15-ideb-oficial-outras-telas.md`](avaliacoes/2026-12-15-ideb-oficial-outras-telas.md).

### 2026-12-15 — O Fundeb calculado se cita? (o Fundeb na pauta)

- **O que tentei:** conferir o "calculado do declarado" contra a receita do DCA, onde há os dois.
- **O que funciona:** a marca de cálculo, a fonte e a trava do percentual fora do plausível.
- **Barreiras:**
  - FU-02 (**atrapalha**): o cálculo entrou sem subir a versão do método (`minimos-v3`) e sem a precisão. Em 2024 ele bate com o DCA (54 de 68 municípios a até 2%); em 2025 a diferença cresce (25 de 67 a até 2%, 7 a mais de 10%);
  - FU-01: sem a tabela entre municípios.
- **Veredito:** adotaria (mantido), com a condição do FU-02 para citar o calculado. Consolidação em [`avaliacoes/2026-12-15-fundeb-na-pauta.md`](avaliacoes/2026-12-15-fundeb-na-pauta.md).

### 2026-12-14 — O esperado pelo contexto é estável? (revisão da D5, modo autônomo)

- **O que tentei:** medir se a faixa de uma edição se repete na seguinte.
- **O que funciona:** o método versionado e a escolha das variáveis medida (nota 343).
- **Barreiras:**
  - IE-02 (**atrapalha**): a correlação da diferença entre 2019 e 2023 fica entre 0,51 e 0,62; uma edição só não basta (Kane e Staiger, 2002).
- **Sobre a publicação (D5):** uma lista pública por escola vira ranking; publicar só a persistência e, antes, o método.
- **Veredito:** adotaria (mantido). Consolidação em [`avaliacoes/2026-12-14-ideb-esperado.md`](avaliacoes/2026-12-14-ideb-esperado.md).

### 2026-12-09 — Quais redes vão perder mais crianças? (rodada com todas as personas, DW)

**Material:** a comparação de SP por etapa, com a geração e a diferença em pontos (#808), e o CSV.
Consolidação em [`avaliacoes/2026-12-09-rodada-dw.md`](avaliacoes/2026-12-09-rodada-dw.md).

**O que tentou:** estudar a pressão demográfica sobre a pré-escola, rede a rede, para os próximos anos.

**O que funciona:** a pendência DV-02 respondeu na tela (#808): 45 das 398 redes de mil alunos perdem mais de 5 pontos além da geração, com o CSV.

**Barreiras:**
- DW-02 (atrapalha): a geração da comparação para em 2025. As coortes de 2026 a 2029 já nasceram e estão no banco: SP −14,1%, 30 de 136 redes grandes com −15% ou mais. A tela não ordena as redes por essa queda, que é a pergunta de pesquisa.

**Veredito:** **adotaria** (mantido).

### 2026-12-09 — A queda da pré-escola é demográfica, rede a rede? (rodada com todas as personas)

**Material:** a comparação de redes de SP, com as matrículas por etapa (#799), e `/fontes` com o cartão do SINASC.
Consolidação em [`avaliacoes/2026-12-09-todas-as-personas.md`](avaliacoes/2026-12-09-todas-as-personas.md).

**O que tentou:** separar, entre as redes municipais de SP, a queda da pré-escola que acompanha a geração da que é perda de alunos para outras redes ou para fora da escola.

**O que funciona:** a etapa na comparação (#799), com o CSV, e o método dos nascidos em `/fontes`, com a coorte em 31 de março e a cobertura das 27 UFs.

**Barreiras:**
- DV-02 (atrapalha): a comparação por etapa não tem a geração ao lado. As redes municipais de SP perdem 7,9% na pré, e a geração do estado caiu 8,1%. Das 140 redes com mil alunos ou mais na pré, 11 perdem mais de 5 pontos além da geração (Itupeva −7,8% com a geração +0,8%; Mogi das Cruzes −12,0% com −5,3%), e 24 perdem menos. Isso só se calcula fora da tela.

**Veredito:** **adotaria** (mantido).

### 2026-12-08 — Em que etapa as redes perdem alunos? (rodada com todas as personas)

**Material:** a comparação de redes de SP, com o bloco das matrículas e o CSV.
Consolidação em [`avaliacoes/2026-12-08-todas-as-personas.md`](avaliacoes/2026-12-08-todas-as-personas.md).

**O que tentou:** separar a creche, que depende da oferta, do fundamental, que segue a demografia, ao relacionar a variação das matrículas com o repasse por aluno.

**O que funciona:** o bloco das matrículas de todas as redes da UF, com o repasse e a folha por aluno, e o CSV (#790).

**Barreiras:**
- DU-03 (atrapalha): só o total. As redes municipais de SP perdem 2,4% no total, mas a pré-escola cai 7,9% e os anos iniciais sobem 1,4%; 439 de 642 redes perderam na infantil.

**Veredito:** **adotaria** (mantido).

### 2026-12-07 — Quem perde alunos recebe menos? (rodada com todas as personas)

**Material:** o bloco do dinheiro dos municípios de SP 2025 na base de análise e a comparação de redes.
Consolidação em [`avaliacoes/2026-12-07-todas-as-personas.md`](avaliacoes/2026-12-07-todas-as-personas.md).

**O que tentou:** relacionar a queda de matrículas das redes com o repasse por aluno e o MDE.

**O que funciona:** o CSV do dinheiro bate com a comparação e se junta ao contexto do IDEB pelo `codigo_ibge`.

**Barreiras:**
- DT-03 (atrapalha): a comparação sem a evolução das matrículas das redes.
- Detalhe (não é achado): a base de escolas sem a série das matrículas.

**Veredito:** **adotaria** (mantido).

### 2026-12-06 — O dinheiro dos municípios do país numa base (rodada com todas as personas)

**Material:** a base de análise, `/fontes` e a comparação de redes.
Consolidação em [`avaliacoes/2026-12-06-todas-as-personas.md`](avaliacoes/2026-12-06-todas-as-personas.md).

**O que tentou:** montar a base municipal do MDE, do repasse por aluno e do IDEB para todo o país.

**O que funciona:** `/fontes` com as fontes e os métodos versionados.

**Barreiras:**
- DS-05 (atrapalha): sem a base nacional por município (27 CSVs por UF). DS-01: declarações impossíveis sem marca. **Resolvidas** em 2026-12-06 (#782, PR #787, por UF e exercício; #778, PR #783).

**Veredito:** **adotaria** (mantido).

### 2026-12-03 — Citar o dinheiro da educação (rodada P3 a P6)

**Material:** `/fontes`, a página pública de Taubaté e a comparação de redes do MA.
Consolidação em [`avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md`](avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md).

**O que tentou:** citar num artigo o repasse por aluno, os mínimos e a ligação do PDDE à escola, com a fonte e a versão do método.

**O que funciona para ela:** os métodos versionados em cada tela e a conferência do PDDE Info.

**Barreiras:**
- DR-02 (atrapalha): `/fontes` não cita a CGU, o PDDE Info, o SICONFI da execução e dos mínimos, a Amazônia Legal nem os métodos `execucao-v1`, `minimos-v2` e `uex-escola-v2`.

**Veredito:** **adotaria** (mantido).

### 2026-12-02 — O repasse federal por aluno do MA (rodada do épico #712)

**Material:** as telas locais com os dados reais carregados depois do PDDE Info do país.
Consolidação em [`avaliacoes/2026-12-02-dinheiro-da-educacao.md`](avaliacoes/2026-12-02-dinheiro-da-educacao.md).

**O que tentou:** a comparação de redes do MA com o repasse por aluno, os métodos e o CSV.

**Barreiras:**
- DM-05 (atrapalha): o denominador do repasse por aluno (as matrículas da rede municipal no Censo, sem as conveniadas) não está dito, e a complementação segue as matrículas ponderadas do Fundeb.

**Veredito:** **adotaria** (mantido).

### 2026-12-01 — Replicar o TGI de São José dos Campos em Taubaté (quadragésima primeira rodada)

**Material:** a página do contexto do IDEB, Fontes, a base de análise com o
bloco do contexto, o CSV das redes de SP e o script R (épico #689).
Consolidação em [`avaliacoes/2026-12-01-p4-contexto-ideb-replicar.md`](avaliacoes/2026-12-01-p4-contexto-ideb-replicar.md).

**O que tentou:** replicar o TGI em outra rede e separar o território do
nível socioeconômico dos alunos.

**O que funciona para ela:** a base do TGI para qualquer rede, o script que
reproduz os ρ e a versão citável.

**Barreiras:**
- CX-02 (atrapalha): com o INSE na conta, a renda do setor cai de +0,47
  para −0,01 em Taubaté, e a tela não mostra a parcial.
- CX-03 (detalhe): o analfabetismo sai "nula" na tela e "negativa" no R,
  porque o intervalo encosta no zero.

**Veredito:** **adotaria** (mantido).

### 2026-11-28 — A folha por aluno e o IDEB (quadragésima rodada, modo autônomo)

**Material:** o painel da rede de Cuiabá (2025) com a folha por aluno e a
lista das escolas, o painel de uma escola com o IDEB e `/fontes`.
Consolidação em [`avaliacoes/2026-11-28-p4-folha-e-ideb.md`](avaliacoes/2026-11-28-p4-folha-e-ideb.md).

**O que tentou:** saber se as escolas com mais folha por aluno têm IDEB
maior, controlando pelo nível socioeconômico.

**O que funciona para ela:** a folha por aluno com método, fonte e lista;
o IDEB por escola.

**Barreiras:**
- QR-01 (atrapalha): nenhuma tela cruza a folha por aluno com o IDEB
  (fora da tela: r = 0,11 nos anos iniciais, 0,45 nos finais).

**Veredito:** **adotaria** (mantido).

### 2026-11-24 — Salário do professor e IDEB (trigésima nona rodada)

**Material:** a base da rede municipal de Cuiabá (Desempenho, INSE e
Remuneração, folha de 2025). Consolidação em
[`avaliacoes/2026-11-24-p4-salario-ideb.md`](avaliacoes/2026-11-24-p4-salario-ideb.md).

**O que tentou:** "o salário do professor se associa ao IDEB, controlando
o INSE?".

**O que funciona para ela:** salário total e base por 40 horas, sem
dezembro, com a carga; +0,13 de IDEB por R$ 1.000, em 50 escolas.

**Barreiras:**
- QF-01 (incomoda): o aviso de anos diferentes não diz o ano da folha
  (IDEB 2023, folha 2025).

**Veredito:** **adotaria** (mantido).

### 2026-11-24 — Gasto com pessoal por aluno em Cuiabá (trigésima oitava rodada)

**Material:** a base da rede municipal de Cuiabá (folha de 2025) e o
dicionário, as ajudas da base e de financeiro e folha, o painel de uma
escola. Consolidação em
[`avaliacoes/2026-11-24-p4-folha-por-aluno.md`](avaliacoes/2026-11-24-p4-folha-por-aluno.md).

**O que tentou:** "o gasto com pessoal por aluno é maior nas escolas que
atendem alunos mais pobres?", e a educação infantil contra o fundamental.

**O que funciona para ela:** os meses incompletos em toda linha, com o
motivo no dicionário; o gasto por fonte somando o do ano; nas 52 escolas
com INSE (todas com 12 meses), R$ 6.368 por aluno na metade mais pobre
contra R$ 7.104 na mais rica.

**Barreiras:**
- QM-01 (atrapalha): sem o gasto dos meses completos, não dá para
  anualizar; 53 creches com 10 meses e as escolas de fundamental sem os
  auxiliares em setembro e outubro. A comparação com a educação infantil
  fica de fora.

**Veredito:** **adotaria** (mantido), com ressalva no gasto anual de 2025
em Cuiabá.

### 2026-11-23 — Educação infantil por porte e região (trigésima sétima rodada)

**Material:** o ranking de redes com a creche e a pré-escola no recorte
nacional, a base de análise de PE e de SC para refazer a conta, e a
comparação de redes e a base do DF. Consolidação em
[`avaliacoes/2026-11-23-p4-atendimento-infantil.md`](avaliacoes/2026-11-23-p4-atendimento-infantil.md).

**O que tentou:** "municípios de porte e região semelhantes têm oferta
parecida?" para a creche e a pré-escola, com a conta refeita a partir dos
dados por escola.

**O que funciona para ela:** a mediana por região e porte sai do CSV
nacional (Norte e Centro-Oeste abaixo em todos os portes; no Nordeste a
taxa cai com o porte); a conta refeita pela base bate em todos os 480
municípios de PE e de SC; as crianças no CSV para ponderar.

**Barreiras:**
- QL-01 (atrapalha): o DF aparece com 0,0% na rede municipal e sem teto,
  embora 24.570 matrículas em creche estejam em conveniadas com o governo
  distrital.

**Veredito:** **adotaria** (mantido), com ressalva no DF.

### 2026-11-22 — Base de análise (trigésima sexta rodada, IDEB e formação docente)

**Veredito:** **adotaria** (mantido), com ressalva em modelos por etapa.
Consolidação em
[`avaliacoes/2026-11-22-p4-ideb-docencia.md`](avaliacoes/2026-11-22-p4-ideb-docencia.md).

**O que funcionou:** etapas, docência, IDEB por etapa, INSE e porte numa
leitura só; concursados vazios só nas privadas.

**Barreiras:**
- QS-01 (atrapalha): a docência é da escola inteira; em 1.725 das 5.779
  escolas de SP com IDEB dos anos iniciais há outras etapas (mediana de 55%
  do quadro nos anos iniciais), e o efeito dos concursados vai de +0,02
  para −0,30. Os docentes por etapa existem no banco, mas não na base.

### 2026-11-22 — Agrupamento (trigésima quinta rodada, docência em SP)

**Veredito:** **adotaria** (mantido), com ressalva na comparação entre
pública e privada. Consolidação em
[`avaliacoes/2026-11-22-p4-agrupamento-docencia.md`](avaliacoes/2026-11-22-p4-agrupamento-docencia.md).

**O que funcionou:** o CSV do agrupamento diz a base no nome e nas colunas;
o rótulo "sem formação continuada" chegou ao perfil e ao banco.

**Barreiras:**
- QT-01 (atrapalha): `prop_efetivos` é 0 nas privadas, mas o Censo só
  pergunta o vínculo na escola pública; 92,7% das privadas de SP caem em
  "Baixa"/"Muito baixa qualidade da docência", o índice de capacitação
  docente delas tem teto de 8, e 116 das 136 privadas de Franca ficam na
  metade de baixo do ranking.
- QT-02 (detalhe): o agrupamento ainda usa `prop_sem_especializacao` (a
  base usa `prop_sem_formacao_continuada`), e a tela mostra o comentário
  inteiro do banco como rótulo.

### 2026-11-22 — Análises públicas (trigésima quarta rodada, perfil docente entre regiões)

**Veredito:** **adotaria** (mantido), com ressalva no perfil docente.
Consolidação em
[`avaliacoes/2026-11-22-p4-perfil-docente-regioes.md`](avaliacoes/2026-11-22-p4-perfil-docente-regioes.md).

**O que funcionou:** dez bases (cinco UFs, uma por região, redes municipal
e estadual) juntam pela coluna `regiao`; o dicionário diz o denominador de
cada proporção e a contagem dupla de quem dá aula em duas escolas.

**Barreiras:**
- QU-01 (atrapalha): "docentes sem especialização" vem de
  `qt_doc_bas_espec_nenhum`, que o INEP define como sem formação
  continuada de 80 horas ou mais; em 56% das escolas, pós-graduação + "sem
  especialização" passa de 1. O rótulo está na base, nos perfis da escola
  e da rede, no agrupamento e nas ajudas.
- QU-02 (detalhe): duas medidas de formação continuada (soma de cursos e
  docentes com ao menos um curso) sem a relação dita; 15,5% e 9,5% na rede
  estadual de SP.

### 2026-11-21 — Análises públicas (trigésima terceira rodada, oferta com as conveniadas)

**Veredito:** **adotaria** (mantido), com a oferta pública somando as
conveniadas. Consolidação em
[`avaliacoes/2026-11-21-p4-oferta-conveniadas.md`](avaliacoes/2026-11-21-p4-oferta-conveniadas.md).

**O que funcionou:** o bloco Parceria refaz pela base a conta que antes
pedia o banco (correlação de postos de 0,51 e 25 municípios que mudam 20
posições ou mais, nos 71 de 100 a 500 mil habitantes); com as conveniadas,
a oferta pública de creche fica entre 18 e 25 por mil habitantes em todos
os portes, e o convênio cresce com o porte (29% acima de 500 mil).

**Barreiras:**
- QV-01 (detalhe): a soma das conveniadas é um teto (o Censo marca a
  escola, não a vaga), e nenhum texto diz isso; 9.844 matrículas em creche
  em conveniadas da categoria Particular em SP.
- QV-02 (detalhe): o código da ajuda para no `subset`; o `merge` padrão
  do R deixa só 271 dos 645 municípios de SP.

### 2026-11-21 — Análises públicas (trigésima segunda rodada, creche conveniada)

**Veredito:** **adotaria** (mantido), com as matrículas, sem as
conveniadas. Consolidação em
[`avaliacoes/2026-11-21-p4-creche-conveniada.md`](avaliacoes/2026-11-21-p4-creche-conveniada.md).

**O que funcionou:** o bloco Matrículas lê no R e soma por município com a
linha da ajuda; o total de creche da rede municipal de SP bate com o Censo
(579.970).

**Barreiras:**
- QW-01 (atrapalha): a oferta de creche das prefeituras feita por convênio
  fica na rede privada, e a base não traz a parceria com o poder público.
  Em SP, 41% das matrículas em creche custeadas pelas prefeituras estão em
  conveniadas; Franca tem 0 na rede municipal e 7.758 em 78 conveniadas, e
  vai da 71ª para a 21ª posição entre os 71 municípios de 100 a 500 mil
  habitantes.

### 2026-11-21 — Análises públicas (trigésima primeira rodada, oferta de municípios parecidos)

**Veredito:** **adotaria** (mantido), sem a base para medir a oferta.
Consolidação em
[`avaliacoes/2026-11-21-p4-oferta-municipios.md`](avaliacoes/2026-11-21-p4-oferta-municipios.md).

**Barreiras:**
- QX-01 (atrapalha): a base não traz o número de matrículas, só as etapas
  oferecidas (0 ou 1). Nos 182 municípios da BA de 10 a 20 mil habitantes,
  contar escolas com creche tem correlação de postos de 0,36 com as
  matrículas em creche; Mirante e São José do Jacuípe têm 3 escolas cada e
  106 contra 329 matrículas.
- QX-02 (detalhe): a comparação de redes junta creche e pré-escola na
  "Infantil", um município por vez, sem arquivo.

### 2026-11-21 — Análises públicas (trigésima rodada, IDEB e infraestrutura pela base)

**Veredito:** **adotaria** (mantido), com a base para a pergunta "quanto da
variação do IDEB se associa à infraestrutura, controlando por rede?".
Consolidação em
[`avaliacoes/2026-11-21-p4-ideb-infraestrutura.md`](avaliacoes/2026-11-21-p4-ideb-infraestrutura.md).

**O que funcionou:** a base lê no R com `read.csv2`, o IDEB se refaz (nota
média × rendimento), os seis índices se refazem pelo bloco R da ajuda (0
diferenças em 11.932 escolas), e o modelo dos anos finais roda com 2.271
escolas.

**Barreiras:**
- QY-01 (detalhe): com a edição mais recente do IDEB (2023), a base cruza
  com o Censo 2025 sem aviso; o aviso só aparece com uma edição antiga.
  Preditor medido depois do resultado; 254 de 41.295 escolas com IDEB dos
  anos iniciais fora (0,6%).

### 2026-11-21 — Análises públicas (vigésima nona rodada, remuneração na base de análise)

**Veredito:** **adotaria** (mantido), com a remuneração só para Cuiabá.
Consolidação em
[`avaliacoes/2026-11-21-p4-remuneracao-base.md`](avaliacoes/2026-11-21-p4-remuneracao-base.md).

**Barreiras:**
- QZ-01 (atrapalha): o Ano da folha (SIOPE) é um só para o Brasil (2025),
  e a tela não diz quais municípios da UF têm folha em cada ano. SP
  (Ubatuba, só 2026) e RO (Alta Floresta d'Oeste, só 2024) saem vazios no
  padrão; `/fontes` não tem a lista que a ajuda promete.
- QZ-02 (detalhe): 53 das 167 escolas de Cuiabá com folha são só de
  educação infantil e não têm magistério no SIOPE (auxiliares/assistentes
  educacionais); `prof_magisterio` = 0, salário vazio, motivo não dito.
- QZ-03 (detalhe): `prof_magisterio` conta as pessoas pagas no ano (mediana
  1,59 vez os docentes do Censo; EMEB Ranulpho: 89 no ano, 75 por mês, 37
  docentes).

### 2026-11-21 — Análises públicas (vigésima oitava rodada, painel público da escola)

**Veredito:** **adotaria** (mantido), sem o painel público para descrever a
escola. Consolidação em
[`avaliacoes/2026-11-21-p4-painel-publico.md`](avaliacoes/2026-11-21-p4-painel-publico.md).

**Barreiras:**
- RA-01 (atrapalha): o painel apaga o que a escola tem. Pré-escola (98.010
  escolas) e quadra (72.800) por nomes diferentes entre a resposta e a tela;
  acessibilidade sempre apagada; esgoto por fossa (70.538) e energia de outra
  fonte (3.857) como falta. Amai Pro (29190231): pré-escola na base, apagada
  no painel.
- RA-02 (atrapalha): as matrículas somam a infantil, a EJA e o médio ao
  total que já as contém (Amai Pro: 357 contra 285; 148.190 escolas,
  36.034 mudam de porte); faixas de porte sem fonte; ano do Censo não dito.
- RA-03 (detalhe): os cartões do painel não dizem o empate (#507), e a ajuda
  do painel público não explica blocos, fonte, ano nem ícone apagado.

### 2026-11-20 — Análises públicas (vigésima sétima rodada, refazer o ranking de redes)

**Veredito:** **adotaria** (mantido), sem citar o ranking de redes.
Consolidação em
[`avaliacoes/2026-11-20-p4-refazer-ranking-redes.md`](avaliacoes/2026-11-20-p4-refazer-ranking-redes.md).

**Barreiras:**
- RB-01 (atrapalha): o valor da rede conta escolas paralisadas, extintas ou
  fora do Censo, que a base de análise não traz; 17 das 348 redes da BA não
  se refazem. Mário Campos (MG) fica em 216º de 302 por uma escola
  paralisada com IDEB 3,0 (69º sem ela). A ajuda de rankings não diz.

### 2026-11-19 — Análises públicas (vigésima sexta rodada, posição da escola)

**Veredito:** **adotaria** (mantido), sem a posição da escola. Consolidação
em [`avaliacoes/2026-11-19-p4-posicao-escola.md`](avaliacoes/2026-11-19-p4-posicao-escola.md).

**Barreiras:**
- RC-01 (atrapalha): "acima de X% das escolas" conta as empatadas como
  abaixo (sustentabilidade 0: "acima de 29%" no Brasil; aprovação 100%:
  14.508 escolas "1º, acima de 100%").
- RC-02 (detalhe): a posição do IDEB conta escolas fora de funcionamento
  ("1º de 257" contra 247 na lista) e nenhuma ajuda explica a posição.

### 2026-11-19 — Análises públicas (vigésima quinta rodada, ranking de escolas pelo IDEB)

**Veredito:** **adotaria** (mantido), sem a lista de escolas pelo IDEB para
descrever o município. Consolidação em
[`avaliacoes/2026-11-19-p4-ranking-escolas.md`](avaliacoes/2026-11-19-p4-ranking-escolas.md).

**Barreiras:**
- RD-01 (atrapalha): a lista não diz a cobertura do IDEB (Salvador: 794
  escolas oferecem os anos iniciais, 243 com IDEB; Brasil: 52% das públicas,
  24% das rurais) nem que a falta não é aleatória.
- RD-02 (detalhe): entram escolas paralisadas, extintas ou fora do Censo
  2025 (10 de 257 em Salvador).

### 2026-11-19 — Análises públicas (vigésima quarta rodada, citação dos índices)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-19-p4-citar-indices.md`](avaliacoes/2026-11-19-p4-citar-indices.md).

**Barreiras:**
- RE-01 (atrapalha): a versão citável dos índices é `indices-v6` em
  `/fontes` e no CSV, `indices-v5` na ajuda de rankings e `indices-v2` na
  fórmula completa.
- RE-02 (detalhe): a ajuda manda conferir o SHA-256 dos "arquivos da última
  carga", e nenhuma base pública tem arquivos registrados.

### 2026-11-19 — Análises públicas (vigésima terceira rodada, variação do ranking de redes)

**Veredito:** **adotaria** (mantido), sem a variação do ranking de redes.
Consolidação em
[`avaliacoes/2026-11-19-p4-variacao-redes.md`](avaliacoes/2026-11-19-p4-variacao-redes.md).

**Barreiras:**
- RF-01 (atrapalha): a variação é a média das escolas com IDEB em 2023
  menos a das escolas com IDEB em 2021, conjuntos diferentes (129 de 2.476
  redes com o sinal trocado; São Sebastião da Boa Vista/PA +1,15 na tela,
  +0,03 nas mesmas escolas).

### 2026-11-19 — Análises públicas (vigésima segunda rodada, perfil da rede)

**Veredito:** **adotaria** (mantido), sem o perfil da rede. Consolidação em
[`avaliacoes/2026-11-19-p4-perfil-rede.md`](avaliacoes/2026-11-19-p4-perfil-rede.md).

**Barreiras:**
- RG-01 (atrapalha): a rede filtrada é comparada com o Brasil de todas as
  redes (Salvador, municipal: efetivos +17,6 p.p. na tela, +3,9 p.p. contra
  as redes municipais).
- RG-02 (atrapalha): os "grupos de contexto parecido" são o último
  agrupamento gravado (k-means de infraestrutura, só no ES; Salvador inteira
  em "Sem cluster").

### 2026-11-18 — Análises públicas (vigésima primeira rodada, escolas similares do perfil)

**Veredito:** **adotaria** (mantido), sem as escolas similares do perfil.
Consolidação em
[`avaliacoes/2026-11-18-p4-similares-perfil.md`](avaliacoes/2026-11-18-p4-similares-perfil.md).

**Barreiras:**
- RH-01 (atrapalha): as similares são escolhidas pelos indicadores do perfil,
  inclusive o IDEB (correlação 0,97 entre o IDEB da escola e a mediana das
  similares, 37 escolas de Salvador).
- RH-02 (atrapalha): só as primeiras 299 escolas do município entram (São
  Paulo: similares só entre os INEPs 35000243 e 35044428).

### 2026-11-18 — Análises públicas (vigésima rodada, grupo de referência do perfil)

**Veredito:** **adotaria** (mantido), sem o grupo de referência do perfil.
Consolidação em
[`avaliacoes/2026-11-18-p4-grupo-referencia.md`](avaliacoes/2026-11-18-p4-grupo-referencia.md).

**Barreiras:**
- RI-01 (atrapalha): o grupo "de contexto parecido" é um k-means sobre os
  indicadores comparados, inclusive IDEB, nota e INSE; correlação 0,83 entre
  o IDEB da escola e a mediana do grupo (37 escolas de Salvador).
- RI-02 (atrapalha): o INSE vira sinal de atenção (13 de 38 escolas).
- RI-03 (detalhe): o N da distribuição é o tamanho do grupo (IDEB N = 436
  num município com 417 escolas com IDEB).

### 2026-11-18 — Análises públicas (décima nona rodada, folha de pagamento)

**Veredito:** **adotaria** (mantido), sem a folha. Consolidação em
[`avaliacoes/2026-11-18-p4-folha.md`](avaliacoes/2026-11-18-p4-folha.md).

**Barreiras:**
- RJ-01 (atrapalha): "Profissionais (total)" conta pelo CPF mascarado, que
  junta pessoas diferentes (Cuiabá 2025: −4,1%; Alta Floresta 2024: −11,4%).
- RJ-02 (atrapalha): o custo total e por categoria somam 2025 e dois meses
  de 2026, com o 13º, sem dizer o período.
- RJ-03 (atrapalha): a folha por escola não se baixa; "salário docente ×
  IDEB" só sai por SQL (r = 0,23 em 50 escolas de Cuiabá).

### 2026-11-18 — Análises públicas (décima oitava rodada, IVET)

**Veredito:** **adotaria** (mantido), sem o IVET. Consolidação em
[`avaliacoes/2026-11-18-p4-ivet.md`](avaliacoes/2026-11-18-p4-ivet.md).

**Barreiras:**
- RK-01 (atrapalha): o painel diz "não é publicável (amostra insuficiente ou
  dado sensível)" quando só falta o bloco C, D ou E; esconde o bloco A.
- RK-02 (atrapalha): a ajuda está na `ivet-v1.2`, com a régua de leitura de
  antes da escala logarítmica; o IVET não está em `/fontes`.

### 2026-11-18 — Análises públicas (décima sétima rodada, escolas semelhantes)

**Veredito:** **adotaria** (mantido), sem as escolas semelhantes do painel.
Consolidação em
[`avaliacoes/2026-11-18-p4-escolas-semelhantes.md`](avaliacoes/2026-11-18-p4-escolas-semelhantes.md).

**Barreiras:**
- RL-01 (atrapalha): o cosseno das seis notas junta escolas de níveis
  diferentes (CEIFAR, de Salvador, tem como "mais parecida" uma escola 2 a
  3 pontos abaixo em todas as notas).
- RL-02 (detalhe): o cartão não diz o quanto a vizinha se parece, e a ajuda
  descreve outro critério.

### 2026-11-17 — Análises públicas (décima sexta rodada, evolução da escola)

**Veredito:** **adotaria** (mantido), sem a série do SAEB. Consolidação em
[`avaliacoes/2026-11-17-p4-evolucao-saeb.md`](avaliacoes/2026-11-17-p4-evolucao-saeb.md).

**Barreiras:**
- RM-01 (atrapalha): a série do SAEB é só dos anos iniciais, sem dizer, e
  falta para 18.533 escolas.
- RM-02 (detalhe): série de uma edição mostra "▲ 0.0".

### 2026-11-17 — Análises públicas (décima quinta rodada, IDEB do perfil)

**Veredito:** **adotaria** (mantido), sem o IDEB do perfil. Consolidação em
[`avaliacoes/2026-11-17-p4-perfil-ideb-etapa.md`](avaliacoes/2026-11-17-p4-perfil-ideb-etapa.md).

**O que tentou:**
- O perfil de uma escola como estudo de caso, comparando o IDEB com o do
  Brasil, do município, da rede e do grupo.

**Barreiras:**
- RN-01 (atrapalha): as médias de comparação misturam etapas ("Brasil"
  5,33 contra 4,74 nos anos finais).
- RN-02 (detalhe): o perfil mostra só a etapa de maior nota.

### 2026-11-17 — Análises públicas (décima quarta rodada, agrupamento por desempenho)

**Veredito:** **adotaria** (mantido), sem o agrupamento por desempenho.
Consolidação em
[`avaliacoes/2026-11-17-p4-agrupamento-desempenho.md`](avaliacoes/2026-11-17-p4-agrupamento-desempenho.md).

**O que tentou:**
- Usar o agrupamento por "Desempenho dos alunos" do ES como tipologia.

**O que funciona para ela:**
- a execução guardada, com CSV, que permitiu conferir os grupos.

**Barreiras:**
- RO-01 (atrapalha): o agrupamento mistura as etapas e separa a etapa
  oferecida ("Alto" com IDEB menor que "Baixo").
- RO-02 (detalhe): o agrupamento por infraestrutura conta fossa como falta.

### 2026-11-17 — Análises públicas (décima terceira rodada, comparação de redes)

**Veredito:** **adotaria** (mantido), sem a comparação de redes.
Consolidação em
[`avaliacoes/2026-11-17-p4-comparar-redes.md`](avaliacoes/2026-11-17-p4-comparar-redes.md).

**O que tentou:**
- Comparar as redes de Salvador em `/municipio/compare` e
  `/municipio/perfil`, conferindo com a base.

**O que funciona para ela:**
- docentes, proporções e IDEB por rede batem com a base.

**Barreiras:**
- RP-01 (atrapalha): a comparação conta escolas paralisadas e extintas
  (+16% no Brasil; Formoso, MG: 56 contra 4).
- RP-02 (atrapalha): o perfil não diz em quantas escolas cada média se
  apoia, e o IDEB mistura etapas.
- RP-03 e RP-04 (detalhes): n da linha do IDEB e ajuda antiga.

### 2026-11-17 — Análises públicas (décima segunda rodada, partes dos índices)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-17-p4-partes-dos-indices.md`](avaliacoes/2026-11-17-p4-partes-dos-indices.md).

**O que tentou:**
- "Quanto do IDEB se associa à infraestrutura, controlando por rede?", com
  as partes de todos os índices (BA e MG, 32 mil escolas).
- Refazer os seis índices com as expressões da ajuda.

**O que funciona para ela:**
- `indices-v6` em todo lugar; quatro índices se refazem pela base;
- as partes mostram o acesso ao cargo associado ao IDEB ao contrário do
  peso.

**Barreiras:**
- RQ-01 (atrapalha): a expressão R da ajuda para a capacidade gestora erra
  por até 4,1 pontos (precedência do `!`).
- RQ-02 (atrapalha): a infraestrutura e a sustentabilidade não se
  decompõem pela base, e a ajuda não diz quais índices se refazem.

### 2026-11-17 — Análises públicas (décima primeira rodada, capacidade gestora)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-17-p4-gestora.md`](avaliacoes/2026-11-17-p4-gestora.md).

**O que tentou:**
- Fechar a revisão dos seis índices, procurando dado ausente que vira valor.

**O que funciona para ela:**
- a lotação por turno e as partes do atendimento;
- infraestrutura, sustentabilidade e colegiados sem resposta vazia.

**Barreiras:**
- RR-01 (detalhe): a escola sem matrícula conta 0 em "gestores por aluno"
  (1.774 escolas).
- RR-02 (detalhe): "acesso ao cargo" vale 0 em toda privada, por
  construção.

### 2026-11-17 — Análises públicas (décima rodada, oferta e turnos)

**Veredito:** **adotaria** (mantido), sem o índice de capacidade de
atendimento. Consolidação em
[`avaliacoes/2026-11-17-p4-oferta-e-turnos.md`](avaliacoes/2026-11-17-p4-oferta-e-turnos.md).

**O que tentou:**
- "Municípios de porte semelhante têm oferta parecida?", com o índice de
  capacidade de atendimento.
- Abrir o método e recalcular a lotação por turno.

**O que funciona para ela:**
- a diversidade corrigida e as partes na base;
- o porte na base e no ranking.

**Barreiras:**
- RS-01 (atrapalha): "alunos por sala" ignora os turnos. 14.673 das
  16.220 escolas com 0 nessa parte têm menos de 35 alunos por turno.
- RS-02 (atrapalha): as partes do índice de atendimento não estão na base.

### 2026-11-17 — Análises públicas (nona rodada, regiões e diversidade)

**Veredito:** **adotaria** (mantido), sem o índice de diversidade.
Consolidação em
[`avaliacoes/2026-11-17-p4-regioes-e-diversidade.md`](avaliacoes/2026-11-17-p4-regioes-e-diversidade.md).

**O que tentou:**
- Perfil docente por região, com SP, BA, RS, PA e GO (72.151 escolas).
- O modelo do IDEB com os seis índices e as partes da capacitação.
- Entender por que a diversidade sai negativa.

**O que funciona para ela:**
- cinco UFs baixadas em segundos;
- as partes da capacitação, que mostram o efeito dos efetivos mudando de
  sinal entre regiões.

**Barreiras:**
- RT-01 (atrapalha): a parte racial do índice de diversidade mede a cor não
  declarada (correlação 0,78; 0,99 com mais de 80% não declarada).
- RT-02 (atrapalha): as partes do índice de diversidade não estão na base.
- RT-03 (detalhe): o dicionário não diz por que o INSE é vazio (63% da
  base).

### 2026-11-17 — Análises públicas (oitava rodada, índice vazio sem registro)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-17-p4-indices-v3.md`](avaliacoes/2026-11-17-p4-indices-v3.md).

**O que tentou:**
- Conferiu o vazio dos índices contra o registro de docentes e matrículas.
- Refez a comparação das redes municipais e o modelo do IDEB.
- Tentou decompor o índice de capacitação docente com a base.

**O que funciona para ela:**
- vazio só onde falta o registro, e o 0 de volta a ser nota;
- `indices-v3` em `/fontes`, no arquivo e na coluna.

**Barreiras:**
- RW-01 (atrapalha): o índice de capacitação junta partes de sinais
  opostos no modelo (licenciatura +0,34, efetivos −0,30), e a base não traz
  as partes para separá-lo.
- RW-02 (detalhe): a ajuda não diz que os pesos são uma escolha do EduMaps.

### 2026-11-17 — Análises públicas (sétima rodada, índices na base)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-17-p4-indices-na-base.md`](avaliacoes/2026-11-17-p4-indices-na-base.md).

**O que tentou:**
- Baixou a BA e o ES com os seis índices e conferiu com o ranking.
- Pôs os índices no modelo do IDEB.
- Comparou as redes municipais pela capacitação docente.

**O que funciona para ela:**
- os índices no arquivo da UF, com a versão no nome e na linha;
- a base igual ao ranking escola a escola;
- o índice de infraestrutura associado ao IDEB (0,084 por ponto,
  p < 0,001), onde a contagem básica não se associa.

**Barreiras:**
- RZ-01 (atrapalha): 312 escolas sem registro de docentes e matrículas
  ficam com 0, não vazio. Elas baixam médias municipais em até 2 pontos e
  ficam no fim do ranking de escolas.
- RZ-02 (detalhe): o dicionário da infraestrutura aponta para uma coluna
  que não está na base.

### 2026-11-16 — Análises públicas (sexta rodada, seleção do IDEB e versão dos índices)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-16-p4-versao-e-selecao.md`](avaliacoes/2026-11-16-p4-versao-e-selecao.md).

**O que tentou:**
- Refez a seleção do IDEB só com a base (BA e ES) e modelou "tem IDEB".
- Citou o índice de diversidade com a versão.
- Tentou pôr o índice de infraestrutura do EduMaps no modelo.

**O que funciona para ela:**
- as etapas oferecidas e o exemplo da ajuda, que se reproduz;
- a versão `indices-v2` em `/fontes`, na tela e no CSV, com o histórico.

**Barreiras:**
- RY-01 (atrapalha): os índices não estão na base de análise, só no ranking
  de um município por vez.
- RY-02 (detalhe): o nome do CSV do ranking de escolas não traz a versão.

### 2026-11-16 — Análises públicas (quinta rodada, índices e cobertura do IDEB)

**Veredito:** **adotaria** (mantido). Consolidação em
[`avaliacoes/2026-11-16-p4-indices-e-cobertura.md`](avaliacoes/2026-11-16-p4-indices-e-cobertura.md).

**O que tentou:**
- Juntou a BA e o ES (19.152 escolas, com a coluna `regiao`).
- Refez o modelo do IDEB com a infraestrutura básica.
- Montou os pontos com as coordenadas.
- Tentou citar a diversidade corrigida hoje.

**O que funciona para ela:**
- a região, as coordenadas e o "sem" que é "sem";
- o método de cada índice, com a data da correção.

**Barreiras:**
- RX-02 (atrapalha): o IDEB falta sobretudo nas escolas sem infraestrutura
  (12,7% contra 44,3% com nota), e a base não traz as etapas oferecidas
  para separar a falta da não oferta.
- RX-01 (atrapalha): os índices próprios não têm versão citável nem lugar
  em `/fontes`.


### 2026-11-16 — Análises públicas (quarta rodada, região no ranking)

**Veredito:** **adotaria** (mantido), agora também para comparar regiões no
ranking. Consolidação em
[`avaliacoes/2026-11-16-p4-ranking-regiao.md`](avaliacoes/2026-11-16-p4-ranking-regiao.md).

**O que tentou:**
- "Porte e região semelhantes": o ranking do Nordeste com 10 a 20 mil
  habitantes (519 redes), contra o Sul e o Brasil do mesmo porte.
- "Perfil docente entre regiões": baixou a docência das 27 UFs (22 s),
  juntou no R (180.540 escolas) e comparou a licenciatura por região e porte.

**O que funciona para ela:**
- região e porte no mesmo link, com o salto atípico e o INSE medidos no
  recorte;
- as bases das UFs se juntam sem ajuste (mesmo cabeçalho, versão na linha,
  `NA` como ausência).

**Barreiras (detalhes):**
- RG-01: a base não traz a região, e o mapa UF → região vai à mão;
- RG-02: o CSV do ranking não diz o recorte nas colunas;
- RG-03: não dá para achar um município na lista de redes.


### 2026-11-16 — Análises públicas (terceira rodada, base de análise)

**Veredito:** adotaria com ressalvas → **adotaria**, como base de artigo para
um corte transversal de uma UF; séries e Brasil inteiro, ainda não.
Consolidação em
[`avaliacoes/2026-11-16-p4-base-analise.md`](avaliacoes/2026-11-16-p4-base-analise.md).

**O que tentou:** as três perguntas do perfil.
- "IDEB × infraestrutura, controlando por rede": baixou a base do ES, abriu
  com `read.csv2()` e rodou `lm(ideb_ai ~ infra + rede + inse_media)` (822
  escolas).
- "Porte e região semelhantes": o ranking nacional de 10 a 20 mil
  habitantes.
- "Perfil docente entre regiões": o bloco de docência da base.

**O que funciona para ela:**
- a base sai sem SQL e com o IDEB por etapa ao lado do Censo;
- a versão vem em cada linha e no nome do arquivo;
- o dicionário dá a fonte e o link de cada coluna;
- ausente é `NA`, nunca zero;
- o porte refaz o ranking entre cidades do mesmo tamanho.

**Barreiras:**
- BA-01 (atrapalha): o IDEB de uma edição antiga é cruzado com o Censo 2025
  sem aviso.
- BA-02 (detalhe): não há recorte por região.
- BA-03 (detalhe): o link não fixa a versão.
- BA-04 (detalhe): falta a fórmula das proporções de docência.


### 2026-11-15 — Análises públicas (reavaliação)

**Veredito:** não adotaria por ora → **adotaria com ressalvas** (exploração e
recortes citáveis; ainda não como base de artigo). Consolidação em
[`avaliacoes/2026-11-15-analises-publicas-reavaliacao.md`](avaliacoes/2026-11-15-analises-publicas-reavaliacao.md).

- **Resolveu:** os três bloqueios (AN-05, AN-08 e AN-09).
  - O agrupamento diz o universo, guarda parâmetros e versão dos dados, tem
    link por 90 dias e CSV com os valores.
  - `/fontes` traz o ano lido da base, a data da carga e o SHA-256.
- **Atrapalha:**
  - RV-01: resultados atípicos sem aviso no topo do ranking de redes;
  - RV-02: sem exportação multi-indicador direta; o agrupamento serve de
    exportador.
- **Detalhes:**
  - RV-03: o CSV do agrupamento não traz o ano dos dados;
  - RV-05: falta o porte do município como contexto no ranking.


### 2026-11-14 — Análises públicas (primeira avaliação)

**Material:** agrupamento, escolas semelhantes, ranking, perfil da escola e
da rede, comparação de redes, numa sessão no navegador com a stack local
(Vitória, ES). Consolidação em
[`avaliacoes/2026-11-14-analises-publicas.md`](avaliacoes/2026-11-14-analises-publicas.md).

**O que tentou:** agrupar as escolas de Vitória por infraestrutura e
relacionar com o IDEB; ver onde a escola fica contra o município, a rede e
o Brasil.

**O que funciona para ela:** o perfil diz o Censo usado (2025) e quando foi
atualizado; a evolução do IDEB e do SAEB vem desde 2005; o ranking diz o
universo ("de 180").

**Barreiras:**
- AN-09 (bloqueia): o agrupamento não se reproduz. A URL não guarda os
  parâmetros, e não há exportação nem lista das escolas.
- AN-08 (bloqueia): não há página pública de fontes, metodologia e versão dos
  dados.
- AN-05 (atrapalha): 167 escolas no mapa, 180 no resumo e 226 no município,
  sem dizer quem ficou de fora. Para ela, o dado ausente tem que aparecer
  como ausente.
- AN-02 (atrapalha): o sinal de atenção lê ao contrário os indicadores em
  que menor é melhor.
- AN-03 (atrapalha): a distância das escolas semelhantes aparece como
  "0.00", sem método.

**Veredito:** **não adotaria** por ora. Usaria para explorar, não para
publicar: número sem método e resultado que não se reproduz são o que a faz
desistir.
