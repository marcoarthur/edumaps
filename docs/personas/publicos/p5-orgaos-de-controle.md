# Persona P5: auditor de controle externo e conselheiro do CACS-Fundeb

> Público **P5 — Órgãos de controle e conselhos** ⏳ do plano de negócios
> (`publicos-alvo.md`). Perfil **e** memória: as avaliações entram em
> "Entradas" (mais recente no topo). Protocolo em [`README.md`](README.md).

## Perfil

- **Quem é:** auditor de um tribunal de contas estadual que fiscaliza a
  educação dos municípios; e, no nível local, o conselheiro do CACS-Fundeb
  que recebe a prestação de contas da secretaria.
- **Quem paga:** o orçamento institucional do órgão (licenciamento ou
  projeto). Ciclo longo, mas estável e fora do ciclo eleitoral.
- **Dor central:** fiscalizar a aplicação de cerca de R$ 370 bilhões por ano
  com **evidência territorial comparável**.
- **Perguntas típicas:**
  - "Este município gasta parecido com os semelhantes? E entrega parecido?"
  - "O recurso do Fundeb chegou às escolas que mais precisam?"
  - "A prestação de contas que recebi se sustenta nos dados públicos?"
- **O que usa:** painel financeiro, folha de pagamento, comparação de redes,
  ranking, fontes de dados.
- **O que valoriza:** rastro da fonte, comparabilidade, dado que não pode ser
  maquiado por quem é fiscalizado.
- **Posicionamento (decisão do developer, 2026-11-29): ambos, com separação
  de produto.** Era a ressalva do plano de negócios ("vender ao fiscal, ao
  fiscalizado ou aos dois"). A decisão:
  - **os dados públicos ficam neutros e iguais para todos** (folha, Fundeb,
    conveniadas, mercado em volta, comparações): o auditor e o secretário
    veem a mesma tela, sem versão "para tribunal";
  - **o CACS-Fundeb entra na oferta do município**: a secretaria mostra o
    painel da rede ao conselho (a pergunta do conselho é a do secretário que
    presta contas, como nas rodadas da P2);
  - **TCE, TCU e Ministério Público são uma linha institucional separada**
    (comparação entre municípios, trilha de evidências, exportação para
    auditoria), prospectada só depois do piloto da P2;
  - **a P5 passa a orientar produto**: as rodadas deixam de ser "só
    registro", e o veredito vale para essa linha institucional.

## Progresso por ciclo

Veredito ao fim de cada ciclo ([fechamentos](ciclos/README.md)):

- [2026-11-12 — planos de gestão](ciclos/2026-11-12-planos-de-gestao.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-13 — visão da rede](ciclos/2026-11-13-visao-da-rede.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-13 — fluxo do INEP](ciclos/2026-11-13-fluxo-inep.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-13 — escolas semelhantes em dia](ciclos/2026-11-13-embedding-diario.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-14 — botão de salvar sem réplica](ciclos/2026-11-14-duplo-envio.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-14 — envio sem duplicidade no servidor](ciclos/2026-11-14-envio-sem-duplicidade.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-14 — suíte em paralelo e backend sem o PDL](ciclos/2026-11-14-build-e-testes.md#p5--órgãos-de-controle-e-conselhos): sem impacto direto.
- [2026-11-15 — análises públicas legíveis e ausência honesta](ciclos/2026-11-15-analises-legiveis.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Resolvidos AN-01, AN-04 e a cobertura na tela (AN-12).
- [2026-11-15 — busca por município, menus em PT-BR e menos jargão](ciclos/2026-11-15-busca-e-linguagem.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto direto.
- [2026-11-15 — agrupamento que presta contas e se reproduz](ciclos/2026-11-15-agrupamento-reprodutivel.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto indireto: rastro da análise.
- [2026-11-15 — fonte, ano e versão dos dados na tela](ciclos/2026-11-15-fontes-e-metodologia.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Fonte e data na tela; fica AN-12.
- [2026-11-15 — ranking de redes municipais e de escolas por município](ciclos/2026-11-15-ranking-de-redes.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Município vs. semelhantes respondido.
- [2026-11-15 — ranking com salto atípico, mínimo e ordem crescente](ciclos/2026-11-15-ranking-atipico.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto indireto: casos atípicos marcados.
- [2026-11-16 — versão dos dados no CSV do agrupamento](ciclos/2026-11-16-csv-versao.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto indireto: anexo com a versão dos dados.
- [2026-11-16 — porte no ranking e base de análise](ciclos/2026-11-16-base-analise.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto indireto: planilha citável para anexar.
- [2026-11-16 — avisos da base de análise](ciclos/2026-11-16-avisos-base.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto direto.
- [2026-11-16 — recorte por região no ranking](ciclos/2026-11-16-ranking-regiao.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto direto.
- [2026-11-16 — região na base e recorte nos CSVs](ciclos/2026-11-16-regiao-base-csv.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto direto.
- [2026-11-16 — município destacado no ranking](ciclos/2026-11-16-destaque-municipio.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: acha a própria rede.
- [2026-11-16 — itens inexistentes e coordenadas na base](ciclos/2026-11-16-infra-inexistente.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: conta as escolas sem esgoto com o número certo.
- [2026-11-16 — posição pela variação e variação vazia](ciclos/2026-11-16-variacao-csv.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto direto.
- [2026-11-16 — infraestrutura básica e método dos índices](ciclos/2026-11-16-infraestrutura-basica.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: lista das escolas sem infraestrutura básica.
- [2026-11-16 — diversidade discente com a educação especial](ciclos/2026-11-16-diversidade-especial.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: inclusão no índice.
- [2026-11-16 — etapas oferecidas e cobertura do IDEB](ciclos/2026-11-16-etapas-cobertura.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: oferta sem avaliação.
- [2026-11-16 — versão citável dos índices](ciclos/2026-11-16-versao-indices.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: número rastreável à fórmula.
- [2026-11-16 — índices do EduMaps na base de análise](ciclos/2026-11-16-indices-na-base.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: índices da UF num arquivo citável.
- [2026-11-17 — índice vazio, não 0, sem registro](ciclos/2026-11-17-indices-sem-registro.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: média sem misturar ausência e nota baixa.
- [2026-11-17 — partes do índice de capacitação docente](ciclos/2026-11-17-partes-capacitacao.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: pesos ditos normativos.
- [2026-11-17 — cor/raça sobre os declarados](ciclos/2026-11-17-diversidade-cor-declarada.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: diversidade que não confunde falta de registro.
- [2026-11-17 — lotação por sala e por turno](ciclos/2026-11-17-atendimento-por-turno.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: segundo turno não é superlotação.
- [2026-11-17 — capacidade gestora sem o zero imposto](ciclos/2026-11-17-gestora-partes.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: acesso ao cargo só nas públicas.
- [2026-11-17 — a ajuda refaz os seis índices](ciclos/2026-11-17-ajuda-refaz-indices.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a parte da acessibilidade na base.
- [2026-11-17 — comparação de redes só com escolas em funcionamento](ciclos/2026-11-17-comparacao-redes-ativas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto direto: sem escolas extintas na contagem.
- [2026-11-17 — agrupamento por desempenho numa etapa](ciclos/2026-11-17-agrupamento-etapa.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: tipologia sem confundir etapa.
- [2026-11-17 — IDEB do perfil na mesma etapa](ciclos/2026-11-17-perfil-ideb-etapa.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto direto: "abaixo do Brasil" na mesma etapa.
- [2026-11-17 — evolução com o SAEB por etapa](ciclos/2026-11-17-evolucao-saeb-etapa.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: série com a etapa.
- [2026-11-18 — escolas semelhantes pela distância entre as notas](ciclos/2026-11-18-semelhantes-distancia-notas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto.
- [2026-11-18 — IVET com o motivo certo e a versão citável](ciclos/2026-11-18-ivet-motivo-versao.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto.
- [2026-11-18 — folha pela pessoa, por ano e na base](ciclos/2026-11-18-folha-pessoa-ano.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: contagem certa.
- [2026-11-18 — grupo de referência do perfil pelo contexto](ciclos/2026-11-18-perfil-grupo-contexto.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: régua defensável.
- [2026-11-19 — escolas similares do perfil pelo contexto](ciclos/2026-11-19-perfil-similares-contexto.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto.
- [2026-11-19 — perfil da rede contra a mesma rede](ciclos/2026-11-19-perfil-rede-referencia.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: comparação com redes iguais.
- [2026-11-19 — variação do ranking de redes nas mesmas escolas](ciclos/2026-11-19-ranking-variacao-pareada.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: variação sem efeito de composição.
- [2026-11-19 — versão citável dos índices nos textos](ciclos/2026-11-19-versao-indices-textos.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a mesma versão em todo lugar.
- [2026-11-19 — lista de escolas pelo IDEB com cobertura](ciclos/2026-11-19-ranking-escolas-cobertura.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-20 — posição da escola com empate](ciclos/2026-11-20-posicao-escola-empate.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-20 — ranking de redes só com escolas em funcionamento](ciclos/2026-11-20-ranking-redes-funcionamento.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-21 — painel público da escola](ciclos/2026-11-21-painel-publico-escola.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: fossa não aparece mais como falta de esgoto.
- [2026-11-21 — folha da base por UF](ciclos/2026-11-21-base-folha-uf.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a lista dos municípios com folha em /fontes.
- [2026-11-21 — aviso de anos na base](ciclos/2026-11-21-base-aviso-anos.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-21 — matrículas na base](ciclos/2026-11-21-base-matriculas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: creche separada da pré-escola para acompanhar a meta 1 do PNE.
- [2026-11-21 — conveniadas](ciclos/2026-11-21-conveniadas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: dá para ver quanto da creche um município oferece por convênio.
- [2026-11-22 — teto das conveniadas](ciclos/2026-11-22-conveniadas-teto.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a oferta conveniada dita como teto.
- [2026-11-22 — sem formação continuada](ciclos/2026-11-22-sem-formacao-continuada.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: o indicador docente diz o que mede.
- [2026-11-22 — concursados vazios nas privadas](ciclos/2026-11-22-concursados-privadas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: o ranking misto sem favorecer a pública por construção.
- [2026-11-23 — rótulos curtos e a privada sem comparação](ciclos/2026-11-23-sobras-concursados.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-23 — docentes por etapa](ciclos/2026-11-23-docentes-por-etapa.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-23 — CEP e endereço na base](ciclos/2026-11-23-cep-endereco.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-23 — taxa de atendimento da educação infantil](ciclos/2026-11-23-taxa-atendimento-infantil.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto direto: a meta 1 do PNE mensurável por município.
- [2026-11-23 — taxa de atendimento no ranking de redes](ciclos/2026-11-23-ranking-atendimento.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido), mais perto. QO-01 resolvido; QO-02 (#536) aberto.
- [2026-11-23 — nomes acentuados da folha](ciclos/2026-11-23-folha-nomes-acentuados.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido), mais perto. QO-02 resolvido.
- [2026-11-23 — fontes do ranking pelo indicador](ciclos/2026-11-23-fontes-ranking-indicador.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: o anexo cita as bases da conta.
- [2026-11-23 — posição da escola sem verde fixo](ciclos/2026-11-23-posicao-sem-verde.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-23 — sinal de atenção com os números](ciclos/2026-11-23-sinais-com-numeros.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-23 — rede distrital do DF](ciclos/2026-11-23-df-rede-distrital.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a oferta conveniada do DF.
- [2026-11-23 — vagas que faltam para a meta](ciclos/2026-11-23-vagas-faltam-meta.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto direto: o déficit da meta 1 em vagas.
- [2026-11-23 — taxa bruta de matrícula](ciclos/2026-11-23-taxa-bruta.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido), mais perto. QJ-01 resolvido; QJ-02 (#550) aberto.
- [2026-11-24 — fontes no CSV do ranking](ciclos/2026-11-24-fontes-csv-ranking.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido), mais perto. QJ-02 resolvido.
- [2026-11-24 — folha por fonte de recurso (Fundeb)](ciclos/2026-11-24-fundeb-na-folha.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). QS-01 resolvido; QS-02 (#554) aberto.
- [2026-11-24 — fechamento da folha na base](ciclos/2026-11-24-fechamento-folha.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). QS-02 resolvido.
- [2026-11-24 — mês com a folha pela metade](ciclos/2026-11-24-meses-folha-incompletos.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: mês incompleto não é corte.
- [2026-11-24 — meses da folha por escola e da Secretaria](ciclos/2026-11-24-folha-meses-secretaria.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: vê quando a folha deixou de ser por escola.
- [2026-11-24 — gasto da folha só dos meses completos](ciclos/2026-11-24-folha-meses-completos.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: o gasto anual sem os meses pela metade.
- [2026-11-24 — salário base do magistério e o piso](ciclos/2026-11-24-salario-base-piso.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: indício por escola.
- [2026-11-24 — registro da carga da folha](ciclos/2026-11-24-registro-carga-siope.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: a falta está na declaração.
- [2026-11-24 — docentes do Censo ao lado da folha](ciclos/2026-11-24-folha-docentes-censo.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno: aponta quem declara sem escola.
- [2026-11-24 — meses em vez de competências no painel](ciclos/2026-11-24-painel-meses-categorias.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-24 — salário do magistério da rede inteira](ciclos/2026-11-24-salario-rede-municipal.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-24 — carga que não parece em horas](ciclos/2026-11-24-carga-nao-horas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-24 — piso na rede inteira](ciclos/2026-11-24-piso-rede-inteira.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). QH-01 resolvido; QH-02 (#576) aberto.
- [2026-11-24 — aviso do mês incompleto com a carga](ciclos/2026-11-24-aviso-mes-fonte.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). QH-02 resolvido.
- [2026-11-24 — Fundeb da folha inteira e folha por município](ciclos/2026-11-24-folha-por-municipio.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-24 — aviso de anos com o ano da folha](ciclos/2026-11-24-aviso-anos-folha.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-24 — folha detalhada do total da Secretaria](ciclos/2026-11-24-folha-secretaria.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-25 — salário da escola ao lado do da rede](ciclos/2026-11-25-salario-escola-rede.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-26 — os abaixo do piso por situação](ciclos/2026-11-26-piso-por-situacao.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-26 — a marca do piso na folha detalhada](ciclos/2026-11-26-folha-marca-piso.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-26 — a lista do ano dos abaixo do piso](ciclos/2026-11-26-lista-piso-ano.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-27 — a folha que não se compara ao ano anterior](ciclos/2026-11-27-folha-nao-compara.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-27 — o custo até o piso](ciclos/2026-11-27-custo-do-piso.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-27 — o painel da rede com toda a folha](ciclos/2026-11-27-painel-rede-inteira.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto alto.
- [2026-11-27 — a folha e o Fundeb](ciclos/2026-11-27-folha-e-fundeb.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto alto.
- [2026-11-27 — a porta do painel da rede](ciclos/2026-11-27-porta-da-rede.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-28 — a folha por aluno, na rede e na escola](ciclos/2026-11-28-folha-por-aluno.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido, mais perto). QG-01 e QG-02 resolvidos.
- [2026-11-28 — o custo do reforço e a folha contra o IDEB](ciclos/2026-11-28-reforco-e-ideb.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto médio.
- [2026-11-28 — o IDEB da escola contra o das parecidas](ciclos/2026-11-28-ideb-da-escola.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-29 — o mercado em volta da escola](ciclos/2026-11-29-mercado-em-volta.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Impacto pequeno.
- [2026-11-29 — os concorrentes certos e comparáveis](ciclos/2026-11-29-concorrentes.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-29 — vale abrir aqui? o mercado de um ponto](ciclos/2026-11-29-mercado-ponto.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-29 — o mapa da cidade com a oferta](ciclos/2026-11-29-mapa-com-oferta.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). Sem impacto relevante.
- [2026-11-29 — as creches conveniadas, uma a uma](ciclos/2026-11-29-conveniadas.md#p5--órgãos-de-controle-e-conselhos): não adotaria (registro; mantido). QG-03 resolvido.
- [2026-11-29 — as crianças longe da oferta](ciclos/2026-11-29-longe-da-oferta.md#p5--órgãos-de-controle-e-conselhos): não adotaria (mantido; posicionamento decidido, passa a orientar produto). Impacto médio.
- [2026-11-29 — comparar as redes municipais](ciclos/2026-11-29-comparar-redes.md#p5--órgãos-de-controle-e-conselhos): não adotaria (mantido; orienta produto). QG-04 resolvido.
- [2026-11-29 — a declaração parcial provável](ciclos/2026-11-29-declaracao-parcial.md#p5--órgãos-de-controle-e-conselhos): não adotaria (mantido; orienta produto). QG-05 resolvido.
- [2026-11-29 — o padrão e a posição de cada rede](ciclos/2026-11-29-padrao-redes.md#p5--órgãos-de-controle-e-conselhos): **adotaria em piloto** (sobe; orienta produto). QG-06 resolvido.
- [2026-11-29 — a proporção abaixo do piso](ciclos/2026-11-29-piso-proporcao.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-08 resolvido.
- [2026-11-29 — quem gasta mais e entrega menos](ciclos/2026-11-29-gasta-mais-entrega-menos.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-07 resolvido.
- [2026-11-29 — a seleção na folha estimada](ciclos/2026-11-29-folha-estimada.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-09 resolvido (a condição do piloto).
- [2026-11-29 — a folha por aluno da rede no painel](ciclos/2026-11-29-folha-aluno-painel.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-10 resolvido.
- [2026-11-29 — o Fundeb estimado acima de 100%](ciclos/2026-11-29-fundeb-estimada-100.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-12 resolvido.
- [2026-11-29 — a dependência e o grau da estimativa](ciclos/2026-11-29-grau-estimativa.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-11 resolvido.
- [2026-11-30 — a estimativa frágil pelo peso](ciclos/2026-11-30-peso-estimativa.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-13 resolvido.
- [2026-11-30 — as redes que a estimativa tira do quadro](ciclos/2026-11-30-excluidas-estimativa.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-14 resolvido.
- [2026-11-30 — os cortes de cada porte](ciclos/2026-11-30-cortes-porte.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-15 resolvido.
- [2026-11-30 — o alcance da seleção](ciclos/2026-11-30-alcance-selecao.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-16 resolvido.
- [2026-11-30 — as escolas municipais sem folha](ciclos/2026-11-30-escolas-sem-folha.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-17 resolvido.
- [2026-11-30 — o INSE das redes na comparação](ciclos/2026-11-30-inse-redes.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-18 resolvido.
- [2026-11-30 — a seleção contra redes de INSE parecido](ciclos/2026-11-30-inse-parecido.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-19 resolvido.
- [2026-11-30 — o resultado e o núcleo antes do método](ciclos/2026-11-30-quadro-resumo.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-20 resolvido.
- [2026-11-30 — de quantas escolas vem o IDEB](ciclos/2026-11-30-ideb-escolas.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-21 resolvido.
- [2026-12-01 — a entrega menor se repete?](ciclos/2026-12-01-entrega-persistente.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-22 resolvido.
- [2026-12-01 — as leituras lado a lado](ciclos/2026-12-01-leituras-lado-a-lado.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). QG-23 resolvido.
- [2026-12-01 — o contexto do IDEB da rede (épico #689)](ciclos/2026-12-01-contexto-do-ideb.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto médio.
- [2026-12-01 — o contexto do IDEB além do INSE](ciclos/2026-12-01-contexto-alem-do-inse.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto médio.
- [2026-12-02 — o dinheiro da escola (1ª leva)](ciclos/2026-12-02-dinheiro-da-escola.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-02 — o dinheiro da educação do município (2ª leva)](ciclos/2026-12-02-dinheiro-da-educacao-municipio.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-03 — o dinheiro da educação com os dados do país](ciclos/2026-12-03-dinheiro-dados-do-pais.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-03 — o caminho da diretora no dinheiro (rodada P1/P2)](ciclos/2026-12-03-p1-p2-caminho-da-diretora.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto baixo.
- [2026-12-03 — a frente P2 no dinheiro da rede](ciclos/2026-12-03-p2-dinheiro-da-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-06 — a rodada P3 a P6, do dinheiro ao mercado](ciclos/2026-12-06-p3-p6-dinheiro-e-mercado.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-06 — a rodada com todas as personas](ciclos/2026-12-06-todas-as-personas.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-07 — a rodada DT, do PDDE retido às redes que perdem alunos](ciclos/2026-12-07-rodada-dt.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-09 — a rodada DU, das prefeituras que seguram o PDDE às crianças da idade](ciclos/2026-12-09-rodada-du.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-09 — a rodada DV, a geração que vem e o atrasado que some](ciclos/2026-12-09-rodada-dv.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto alto.
- [2026-12-10 — a rodada DW, o Assistente que confere e a geração que vem](ciclos/2026-12-10-rodada-dw.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Sem impacto direto.
- [2026-12-10 — o mapa da UF, a rede estadual e a porta das análises](ciclos/2026-12-10-mapa-da-uf.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto médio.
- [2026-12-10 — as divisões do IBGE no mapa da rede e o IDEB contra o esperado pelo INSE](ciclos/2026-12-10-divisoes-e-ideb-inse.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; orienta produto). Impacto médio.
- [2026-12-10 — as normas do PDDE e o método que diz se a despesa tem base](ciclos/2026-12-10-normas-pdde.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto pequeno por ora; médio com o relatório (#841).
- [2026-12-10 — o painel "O que as normas do PDDE dizem" na ação e na manutenção](ciclos/2026-12-10-painel-normas-pdde.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto pequeno por ora; alto com o relatório (#841).
- [2026-12-10 — as normas do PDDE na prestação de contas e na visão da rede](ciclos/2026-12-10-normas-prestacao-e-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto alto.
- [2026-12-10 — o assessor do gestor, v1](ciclos/2026-12-10-assessor-v1.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto pequeno (AS-08 cumprida).
- [2026-12-10 — os apontes do assessor na visão da rede](ciclos/2026-12-10-assessor-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto pequeno.
- [2026-12-11 — o acervo das destinações e o que a norma permite](ciclos/2026-12-11-assessor-normas.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio.
- [2026-12-11 — as dores de um diretor de capital no assessor](ciclos/2026-12-11-assessor-diretor.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio.
- [2026-12-12 — onde o IDEB perde](ciclos/2026-12-12-ideb-decomposto.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio.
- [2026-12-12 — onde o IDEB perde, na rede](ciclos/2026-12-12-ideb-decomposto-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto alto.
- [2026-12-13 — o IDEB e o esperado pelo contexto](ciclos/2026-12-13-ideb-esperado.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Sem impacto (não é pública).
- [2026-12-13 — a vigia diária do dados.gov.br](ciclos/2026-12-13-monitor-dados-gov.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Sem impacto direto.
- [2026-12-14 — a ajuda do Painel de Configuração](ciclos/2026-12-14-config-ajuda.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Sem impacto.
- [2026-12-15 — o IDEB esperado, onde a escola perde e há quanto tempo](ciclos/2026-12-15-ideb-esperado-v2.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Sem impacto.
- [2026-12-15 (ii) — o assessor antes do piloto da rede](ciclos/2026-12-15-assessor-antes-do-piloto.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: quantas escolas têm pendência e de quem é.
- [2026-12-15 (iii) — a primeira semana do piloto da rede](ciclos/2026-12-15-primeira-semana-piloto.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto baixo: a faixa do IDEB esperado só para conta conferida.
- [2026-12-15 (iv) — o documento da rede para o conselho](ciclos/2026-12-15-documento-do-conselho.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto alto: CS-01 a CS-03 resolvidos.
- [2026-12-15 (v) — o Fundeb com versão, precisão e entre municípios](ciclos/2026-12-15-fundeb-entre-municipios.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: o que o número é e quanto pode errar.
- [2026-12-15 (vi) — o CNPJ fictício não liga concorrentes](ciclos/2026-12-15-cnpj-ficticio.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Sem impacto.
- [2026-12-15 (vii) — o Fundeb por matrícula com as conveniadas](ciclos/2026-12-15-fundeb-conveniadas.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: sem o falso positivo.
- [2026-12-15 (viii) — o IDEB 2025](ciclos/2026-12-15-ideb-2025.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio.
- [2026-12-15 (ix) — o IDEB oficial da rede](ciclos/2026-12-15-ideb-oficial-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: a folha contra o IDEB oficial da rede.
- [2026-12-16 (i) — as partes do IDEB da rede](ciclos/2026-12-16-partes-ideb-rede.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto baixo: se a alta do IDEB veio da aprovação.
- [2026-12-16 (ii) — a oficina do Projeto de Formação](ciclos/2026-12-16-oscs-oficina.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: a lista neutra e as vedações lembradas.
- [2026-12-16 (iii) — a oficina onde falta associação perto](ciclos/2026-12-16-oficina-entorno.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido; ressalva da rodada OF atendida). Impacto médio: a norma dos menos de três orçamentos na tela.
- [2026-12-17 — o produto no LXC](ciclos/2026-12-17-produto-no-lxc.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: o PDDE retido da UF e as fontes abrem em segundos.
- [2026-12-17 (ii) — o Mural Público](ciclos/2026-12-17-mural-publico.md#p5--órgãos-de-controle-e-conselhos): adotaria em piloto (mantido). Impacto médio: o "N de M" público, as parcerias e deliberações com data e o PDDE com o recebido oficial ao lado do gasto declarado.
- [2026-12-17 (iii) — os vídeos de demonstração](ciclos/2026-12-17-demos-em-video.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: os vídeos do PDDE e da regra das 10 respostas, para formar o conselheiro quando publicados.
- [2026-12-17 (iv) — a foto, as redes e a galeria do Mural](ciclos/2026-12-17-mural-personalizacao.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: a foto da obra do PDDE ligada ao demonstrativo, com a data; autodeclarada.
- [2026-12-18 — a retirada de imagem no piloto e a fila da rede](ciclos/2026-12-18-mural-retirada-e-fila.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: o pedido de retirada fica registrado com a decisão e quem revisou; a trilha não é pública.
- [2026-12-18 (ii) — as associações nas Relações institucionais](ciclos/2026-12-18-associacoes-nas-relacoes.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: a parceria vai ao Mural com o CNPJ da base pública.
- [2026-12-18 (iii) — os textos da imagem no Mural](ciclos/2026-12-18-mural-textos-imagem.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: a vedação de promoção pessoal conferida no texto; a galeria com o selo.
- [2026-12-18 (iv) — a gestão da escola no Censo](ciclos/2026-12-18-gestao-no-censo.md#p5--órgãos-de-controle-e-conselhos): sem impacto: não é prestação de contas.
- [2026-12-18 (v) — a trilha de formação em gestão](ciclos/2026-12-18-trilha-formacao.md#p5--órgãos-de-controle-e-conselhos): sem impacto: não é prestação de contas.
- [2026-12-18 (vi) — o nome da escola no Mural e a trilha com oferta](ciclos/2026-12-18-gm-filtro-e-trilha.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto baixo: o filtro barra a primeira-dama, o ministro e a emenda parlamentar; o GM-03 segue aberto.
- [2026-12-18 (vii) — a rede indica e o conselho vê as retiradas](ciclos/2026-12-18-gm-indica-e-conselho.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto médio: o conselho vê os pedidos de retirada e quem decidiu (GM-03).
- [2026-12-19 — a revisão de UX por público](ciclos/2026-12-19-revisao-ux.md#p5--órgãos-de-controle-e-conselhos): adotaria com ressalva (mantido). Impacto médio: comparar redes e /fontes legíveis; #1024 a #1026 abertas (dinheiro e piso).
- [2026-12-20 — a folha do LXC](ciclos/2026-12-20-folha-lxc.md): adotaria com ressalva (mantido). Impacto alto: a AN-12 pode ser reavaliada, o salário da rede e o piso cobrem 5.306 municípios.
- [2026-12-21 — o calendário](ciclos/2026-12-21-calendario.md): sem impacto: o calendário é das contas da escola e da rede.
- [2026-12-21 — a conferência do Censo](ciclos/2026-12-21-conferencia-censo.md): sem impacto na tela; a condição foi cumprida: só o que o INEP publicou, sem correção da rede.
- [2026-12-21 — os pedidos da rede](ciclos/2026-12-21-pedidos-da-rede.md): impacto baixo; a condição foi cumprida: o documento para o conselho traz só os totais do ano, sem os textos.
- [2026-12-21 — o Telegram e o WhatsApp da rede](ciclos/2026-12-21-whatsapp-telegram.md): sem impacto: o gasto é da rede com a Meta, fora do documento do conselho.
- [2026-12-21 — o Indique na escola, o mapa do entorno e a página do dinheiro](ciclos/2026-12-21-indique.md): impacto médio: a página do dinheiro do município e o piso voltam a abrir no produto (eram 504), o piso cabe no celular.
- [2026-12-21 — o convite das escolas em lote](ciclos/2026-12-21-convite-em-lote.md): sem impacto: nenhum dado novo para o conselho.
- [2026-12-21 — a autoavaliação no documento do conselho](ciclos/2026-12-21-autoavaliacao-conselho.md): adotaria em piloto, com ressalva (mantido). Impacto alto: quantas escolas fizeram a autoavaliação participativa, de quantas com conta, e quantos problemas foram encaminhados, só em totais.
- [2026-12-22 — as vias por padrão, o Indique no calendário e a frase da rede](ciclos/2026-12-22-ajustes-oe.md): sem impacto: nada muda no documento do conselho.
- [2026-12-22 — o convite vencido e o reenvio em lote](ciclos/2026-12-22-convite-vencido.md): sem impacto: nada muda no documento do conselho.
- [2026-12-22 — as mensagens da diretora em palavras](ciclos/2026-12-22-mensagens-diretora.md): sem impacto: nada muda no documento do conselho.
- [2026-12-22 — o ano de referência no documento do conselho](ciclos/2026-12-22-conselho-ano.md): adotaria em piloto, com ressalva (mantido). Impacto alto: os totais do ano analisado.
- [2026-12-22 — os convites vencidos no painel da rede](ciclos/2026-12-22-painel-convites-vencidos.md): sem impacto: nada muda no documento do conselho.
- [2026-12-23 — os servidores do mapa em ordem](ciclos/2026-12-23-overpass-servidores.md): sem impacto: nada muda no documento do conselho.
- [2026-12-23 — o ano do dinheiro no documento do conselho](ciclos/2026-12-23-conselho-ano-dinheiro.md): adotaria em piloto, com ressalva (mantido). Impacto baixo: o ano do dinheiro no cabeçalho.
- [2026-12-23 — o dinheiro no ano de referência e os demos](ciclos/2026-12-23-demos-e-dinheiro-do-ano.md): adotaria em piloto, com ressalva (mantido). Impacto médio: o dinheiro do ano analisado no documento do conselho.
- [2026-12-23 — os repasses de 2024 e 2026 e o mapa dos vídeos](ciclos/2026-12-23-repasses-e-mapa-dos-videos.md): adotaria em piloto, com ressalva (mantido). Impacto alto: os repasses do ano que o conselho analisa.
- [2026-12-24 — os repasses dizem até que mês vão](ciclos/2026-12-24-repasses-ate-o-mes.md): adotaria em piloto, com ressalva (mantido). Impacto médio: o documento diz se os repasses do ano são do ano inteiro.
- [2026-12-26 — a licença e os arquivos dos repasses em /fontes](ciclos/2026-12-26-fontes-repasses.md): impacto baixo: conferir de onde vem cada número dos repasses.
- [2026-12-26 — o ano aberto na página pública e os anos dos arquivos](ciclos/2026-12-26-ano-aberto-e-anos-dos-arquivos.md): adotaria em piloto, com ressalva (mantido). Impacto médio: o documento e a página pública dizem o mesmo mês.
- [2026-12-27 — o ano aberto no PDDE da página pública](ciclos/2026-12-27-pdde-ano-aberto.md): adotaria em piloto, com ressalva (mantido). Impacto médio: repasses e PDDE dizem o mesmo mês.
- [2026-12-27 — o ano aberto no painel do PDDE da escola](ciclos/2026-12-27-pdde-escola-ano-aberto.md): sem impacto direto: a página pública já marcava o ano aberto.
- [2026-12-27 — o mês do PDDE nas redes não municipais](ciclos/2026-12-27-rede-pdde-mes-da-carga.md): adotaria em piloto, com ressalva (mantido). Impacto médio: o documento da rede estadual com o mês certo do PDDE.
- [2026-12-27 — o contexto do IDEB sem espera nas capitais](ciclos/2026-12-27-contexto-ideb-cache.md): impacto baixo: a página pública da capital abre sem espera.
- [2026-12-27 — a escola paralisada ou extinta](ciclos/2026-12-27-escola-fora-de-funcionamento.md): adotaria em piloto, com ressalva (mantido). Impacto médio: a escola paralisada aparece como paralisada.
- [2026-12-27 — a rede estadual no ranking](ciclos/2026-12-27-ranking-rede-estadual.md): adotaria em piloto, com ressalva (mantido). Impacto alto: a rede estadual município a município.
- [2026-12-28 — o mercado da escola sem coordenada](ciclos/2026-12-28-mercado-escola-sem-coordenada.md): sem impacto: o controle não usa o mercado em volta.
- [2026-12-28 — as crianças longe e as escolas sem coordenada](ciclos/2026-12-28-longe-escolas-sem-coordenada.md): sem impacto: o controle não usa o mercado em volta.
- [2026-12-28 — os relatórios na edição mais recente do IDEB](ciclos/2026-12-28-relatorios-ideb-ultima-edicao.md): sem impacto: o controle não usa os relatórios do território.
- [2026-12-28 — os relatórios pela conta da rede](ciclos/2026-12-28-relatorios-pela-rede.md): impacto baixo: pode receber da secretaria a EDA do município, com as fontes.
- [2026-12-29 — a resposta confiável do Assistente](ciclos/2026-12-29-assistente-confiavel.md): sem impacto: sem conta de gestor.
- [2027-01-01 — encerrar a pesquisa com a comunidade](ciclos/2027-01-01-pesquisa-encerrar.md): sem impacto: lê a consulta só pelo Mural.
- [2027-01-01 — o cartaz do QR das listas](ciclos/2027-01-01-listas-cartaz.md): sem impacto: não lê contatos.
- [2027-01-01 — o cadastro procura a escola pelo nome](ciclos/2027-01-01-cadastro-escola-pelo-nome.md): sem impacto: não tem conta de escola.
- [2027-01-02 — quem mora em volta da escola](ciclos/2027-01-02-quem-mora-em-volta.md): sem impacto: não tem a seção.
- [2027-01-02 — os envios dizem a quem chegou](ciclos/2027-01-02-envios-a-quem-chegou.md): sem impacto: não manda mensagens pela escola.
- [2027-01-02 — a página inicial acha a escola pelo nome](ciclos/2027-01-02-pagina-inicial.md): sem impacto: "Fiscalizar" já respondia.

## Pendências

- **Rodada BP (2026-12-30):** reavaliada na [rodada RB](avaliacoes/2026-12-30-rodada-rb.md), com as telas: veredito mantido. Pendente: RB-01 (a lista em CSV na conta da rede) → #1151.
- **(SV, 23/12)** SV-02: o dinheiro segue o ano de referência quando há dado dele? Issue #1060.
- **(OE, 21/12)** OE-02: a autoavaliação das escolas (concluídas e encaminhados, em totais) no documento do conselho.
- Rodada OP (2026-12-20, proposta): a conferência do Censo (OP-04) só serve se mostrar o publicado pelo INEP e não receber correção da rede.
- Rodada GM (2026-12-18, **adotaria com ressalva**): GM-02 → #998, entregue (#1000); GM-03 → #1004, entregue (#1007). Conferir com um conselho real se os totais bastam.
- Planos de gestão: **não se aplica** por ora (motivo na matriz do
  [`README.md`](README.md)). Se a decisão de posicionamento incluir o
  fiscal, avaliar o relatório do plano como **peça recebida** na prestação de
  contas.
- Análises públicas (2026-11-14): reavaliar quando a folha cobrir mais
  municípios (AN-12; a cobertura já aparece na tela, PR #426). A fonte e a
  data já estão na tela (AN-08, #428).
- Auditoria de Cuiabá (2026-11-23, **não adotaria**, registro; mais
  perto): QO-01 (taxa de atendimento só município a município, fora do
  ranking de redes) e QO-02 (nomes acentuados quebrados na folha de
  Cuiabá) → #535, entregue (#537), e #536, entregue (#538).
- Meta 1 do PNE em Pernambuco (2026-11-23, **não adotaria**, registro; mais
  perto): QJ-01 (a "taxa de atendimento" é uma taxa bruta, e nada diz que
  não é o indicador oficial) e QJ-02 (o CSV do ranking sem as fontes)
  → #549, entregue (#551), e #550, entregue (#552). Sem
  comparação de gasto entre municípios (AN-12; SICONFI vazio e sem tela).
- Folha do Fundeb em Ubatuba (2026-11-24, **não adotaria**, registro):
  QS-01 (a parte do Fundeb na folha não aparece) e QS-02 (a folha da
  Secretaria fora da soma das escolas) → #553, entregue (#555), e #554, entregue (#556).
- Fiscalização do piso em Cuiabá (2026-11-24, **não adotaria**, registro):
  QH-01 (a contagem do piso fora da Secretaria) e QH-02 (o aviso do mês
  incompleto sem o registro da carga) → #575, entregue (#577), e #576, entregue (#578).
- O painel da rede de Cuiabá no conselho do Fundeb (2026-11-27, **não
  adotaria**, registro; mais perto): QG-01 (a parte do Fundeb ignora os
  meses pela metade) e QG-02 (a folha por aluno entre as escolas, pela
  necessidade, sem resposta na tela) → #618, entregue (#620), e #619, entregue (#621).
- As creches conveniadas de Cuiabá (2026-11-29, **não adotaria**, registro;
  mais perto): QG-03 (a lista das conveniadas com a prefeitura) → #643, entregue (#644).
- Comparar as redes de MT (2026-11-29, **não adotaria**, orientando produto;
  mais perto): QG-04 (o painel de comparação entre redes municipais) → #648, entregue (#649).
- A matriz de risco das 141 redes de MT (2026-11-29, **não adotaria**,
  orientando produto; bem mais perto): QG-05 (a declaração parcial passa
  como gasto baixo) → #650, entregue (#652), e QG-06 (o padrão e a posição de cada rede na
  tela) → #651, entregue (#653).

- A seleção para a fiscalização em MT (2026-11-29, **adotaria em piloto**,
  orientando produto): QG-07 (gasta mais e entrega menos que as
  semelhantes) → #654, entregue (#657), e QG-08 (a proporção do magistério abaixo do piso)
  → #655, entregue (#656).
- O papel de trabalho da seleção de MT (2026-11-29, **adotaria em piloto**,
  com condição): QG-09 (a seleção usa a folha declarada, abaixo da real nos
  meses pela metade) → #658, entregue (#660), e QG-10 (dois "folha por aluno" para a mesma
  rede) → #659, entregue (#662).
- O papel de trabalho de Poconé, que entrou pela estimativa (2026-11-29,
  **adotaria em piloto**): QG-11 (a dependência e o grau da estimativa)
  → #663, entregue (#666), e QG-12 (a parte estimada do Fundeb acima de 100%) → #664, entregue (#665).
- O peso da estimativa na seleção de MT (2026-11-30, **adotaria em
  piloto**): QG-13 (a marca "estimativa frágil" conta meses, não o peso)
  → #667, entregue (#669), e QG-14 (as redes que a estimativa tira da seleção não aparecem)
  → #668, entregue (#670).
- O alcance e os cortes da seleção de MT (2026-11-30, **adotaria em
  piloto**): QG-15 (os cortes do porte não aparecem) → #671, entregue (#673), e QG-16 (o
  quadro não diz o que ficou sem avaliação) → #672, entregue (#674).
- A fiscalização na escola, em Poconé (2026-11-30, **adotaria em piloto**):
  QG-17 (as escolas municipais sem folha e a comparação entre escolas
  distorcida) → #675, entregue (#676).
- A seleção e o nível socioeconômico das redes (2026-11-30, **adotaria em
  piloto**): QG-18 (o INSE das redes na comparação) → #677, entregue (#678).
- A seleção contra redes de INSE parecido (2026-11-30, **adotaria em
  piloto**): QG-19 → #679, entregue (#680).
- O quadro de MT no colegiado (2026-11-30, **adotaria em piloto**): QG-20
  → #681, entregue (#682).
- A entrega menor se repete? (2026-11-30, **adotaria em piloto**): QG-21
  (o IDEB da rede sem o número de escolas) → #683, entregue (#685), e QG-22 (a entrega
  menor de uma edição só) → #684, entregue (#686). Registro: a folha de 2024 de MT não
  está na base.
- As redes de MT a fiscalizar com as quatro leituras (2026-12-01,
  **adotaria em piloto**): QG-23 (as leituras lado a lado; o núcleo do
  resumo usa duas de quatro) → #687, entregue (#688).
- O quadro de MT nos anos finais (2026-12-01, **adotaria em piloto**):
  QG-24 (o IDEB sem separar aprendizado e aprovação) e QG-25 (as edições
  anteriores com escolas diferentes, detalhe), aguardando aprovação.
- A seleção pelo MDE em SP (2026-12-03, **adotaria em piloto**, orientando produto): DR-01 (os mínimos fora da comparação de redes), DR-03 (a lacuna sem lista) e DR-02 (`/fontes`), → entregue(s) (#774–#777, 2026-12-06).
- Confiar nos mínimos e ver a pendência da prefeitura (2026-12-06, **adotaria em piloto**): DS-01 e DS-02 → #778, #779.
- A prefeitura custou o PDDE às escolas? (2026-12-07, **adotaria em piloto**): DT-01 (o PDDE retido sem o valor, #788) e DT-03 (#790) → entregues (#792–#795, 2026-12-07).
- Quais prefeituras deixaram escolas sem PDDE? (2026-12-08, **adotaria em piloto**): DU-01 (sem a lista das prefeituras) e DU-03 → issues abertas em 2026-12-08 (DU-01 → #797, entregue (#805), e DU-03 → #799, entregue (#803)).
- A prefeitura que segurou o PDDE pagou depois? (2026-12-09, **adotaria em piloto**): DV-04 (a lista só com a pendência mais recente) → issue aberta em 2026-12-09 (#810), entregue (#814).
- A prefeitura que regularizou pagou o atrasado? (2026-12-09, **adotaria em piloto**): sem achado novo; DV-04 respondeu na tela.
- O assessor do gestor (2026-12-10, proposta da #854, **adotaria em piloto**): AS-08 (o aponte fora da prestação como fundamento) e AS-09 (o rastro) → issues abertas em 2026-12-10 (AS-08 → #856, AS-09 → #855).
- O IDEB subiu por aprovar mais? (2026-12-12, **adotaria, em piloto**): DX-01 → #880, entregue (#883), DX-02 → #881, entregue (#883), DX-03 → #882, entregue (#883).
- O assessor como foi entregue (2026-12-15, **adotaria em piloto**): AE-04 → #895; AE-03 → #893.

## Entradas

### 2026-12-30 — A busca de pessoas, planejada (rodada BP)

- **Adotaria o indício de acúmulo (BP-02), por rede e comparável na UF:** a carga somada acima de 60 h e a pessoa em outro município, sem as linhas repetidas (em MT, 5.695 nas linhas brutas, 123 de fato), com o aviso "indício, não irregularidade".
- O nome ele tem pelo próprio órgão: o valor do EduMaps é o indicador comparável. Detalhe na [rodada BP](avaliacoes/2026-12-30-rodada-bp.md).

### 2026-12-27 — As telas do estado: o mapa da UF, o fluxo e o ranking de redes (rodada ET)

- **Perguntas:** "Onde fica a rede estadual no ranking?"
- **Funciona:** —
- **Barreiras:**
  - **atrapalha (ET-01):** a rede estadual, que o conselho do Fundeb estadual e o TCE fiscalizam, não existe no ranking de redes.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-et.md)

### 2026-12-27 — Os caminhos públicos: a busca, o perfil e o contexto do IDEB (rodada BU)

- **Perguntas:** "Esta escola foi paralisada?"
- **Funciona:** —
- **Barreiras:**
  - **atrapalha (BU-01):** a escola paralisada aparece na busca e o perfil diz "não encontrada".
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-bu.md)

### 2026-12-27 — O PDDE da escola no ano aberto e o mês da rede estadual (rodada ES)

- **Perguntas:** "O documento da rede estadual diz o mês certo do PDDE?"
- **Funciona:** —
- **Barreiras:**
  - **atrapalha (ES-01):** o ano fechado com "até <mês>", e o aberto com o mês do último pagamento.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-es.md)

### 2026-12-27 — O ano aberto no PDDE, da página pública à escola (rodada GP)

- **Perguntas:** "Os repasses e o PDDE dizem o mesmo mês?"
- **Funciona:** sim, na mesma página.
- **Barreiras:** nenhuma nova.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-27-rodada-gp.md)

### 2026-12-26 — O ano aberto na página pública e os anos dos arquivos (rodada PU)

- **Perguntas:** "O documento e a página pública dizem o mesmo?"
- **Funciona:** os repasses dizem o mesmo mês no documento e na página.
- **Barreiras:**
  - **atrapalha (PU-01):** o PDDE por rede, logo abaixo, não diz o mês do mesmo ano.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-26-rodada-pu.md)

### 2026-12-26 — Os repasses até o mês e a fonte dos repasses (rodada MD)

- **Perguntas:** "O que o documento diz bate com a página pública?"
- **Funciona:** o documento diz "os repasses de 2026 (até novembro)".
- **Barreiras:**
  - **atrapalha (MD-01):** a página pública do município mostra o mesmo ano sem o aviso.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-26-rodada-md.md)

### 2026-12-23 — Os repasses e o mapa dos vídeos (rodada TR)

- **Perguntas:** "Os repasses deste documento são do ano que o conselho analisa? Do ano inteiro?"
- **Funciona:** escolhido 2024, os repasses, a execução e o PDDE são todos de 2024.
- **Barreiras:**
  - **atrapalha (TR-01):** os repasses do ano corrente não dizem até que mês vão; a execução, ao lado, diz o bimestre.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-23-rodada-tr.md)

### 2026-12-23 — O dinheiro do ano e os vídeos (rodada FV)

- **Perguntas:** "O dinheiro deste documento é do ano que o conselho analisa?"
- **Funciona:** escolhido 2024, a execução e o PDDE vão a 2024, e o cabeçalho diz o que ficou de outro ano.
- **Barreiras:**
  - **atrapalha (FV-01):** os repasses federais da base são só de 2025; 2024 e os meses de 2026 exigem a carga (download, com o OK do developer).
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-23-rodada-fv.md)

### 2026-12-23 — A rodada AR como entregue (rodada SV)

- **Perguntas:** "De que ano é o dinheiro deste documento?"; "E se eu quiser comparar com 2024?"
- **Funciona:** o cabeçalho diz o ano de cada bloco do dinheiro.
- **Barreiras:**
  - **detalhe (SV-02):** com o ano de referência em 2024, o dinheiro fica em 2025, embora a execução e o PDDE aceitem o ano e os repasses tragam todos.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-23-rodada-ar-entregue.md)

### 2026-12-22 — A rodada CV como entregue (rodada AR)

- **Perguntas:** "As escolas fizeram a autoavaliação no ano que passou?"
- **Funciona:** em janeiro o documento abre no ano anterior; o ano sai impresso, com as seções que ele rege.
- **Barreiras:**
  - **detalhe (AR-03):** o dinheiro não segue o ano de referência (hoje, 2025 ao lado de "Ano de referência: 2026"); cada bloco diz o seu ano.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-22-rodada-cv-entregue.md)

### 2026-12-22 — A rodada OE como entregue (rodada CV)

- **Perguntas:** "As escolas fizeram a autoavaliação participativa no ano que passou?"
- **Funciona:** a autoavaliação no documento do conselho, em totais, com o denominador das escolas com conta.
- **Barreiras:**
  - **atrapalha (CV-02):** o documento mostra a autoavaliação e os pedidos só do ano corrente; o conselho analisa o ano que passou, em geral no primeiro trimestre.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-22-rodada-oe-entregue.md)

### 2026-12-21 — O próximo ciclo da gestão, como entregue (rodada OE)

- **Perguntas:** "A rede cobrou as escolas, e elas responderam?"; "O Censo que define o Fundeb foi conferido?"; "As escolas fizeram a autoavaliação (PNE 7.4)?"
- **Funciona:** os pedidos no documento do conselho, só em totais; a conferência separa a mudança forte da comum.
- **Barreiras:**
  - **atrapalha (OE-02):** o documento do conselho não diz quantas escolas concluíram a autoavaliação no ano, nem quantos problemas foram encaminhados à secretaria.
- **Veredito:** **adotaria em piloto, com ressalva** (mantido). [avaliação](avaliacoes/2026-12-21-ciclo-op-entregue.md)

### 2026-12-20 — O próximo ciclo da gestão (rodada OP, proposta)

- **Adotaria:** a conferência do Censo (matrícula inflada ou perdida é achado clássico de auditoria), desde que mostre o que o INEP publicou e não receba correção da rede.
- **Com ressalva:** os pedidos da rede, como prova de governança, com o conselho vendo os totais.
- **Não se aplica:** as ocorrências e as demais frentes.
- **Veredito geral:** adotaria com ressalva (mantido). [avaliação](avaliacoes/2026-12-20-proximo-ciclo-gestao.md)

### 2026-12-18 — O Mural depois da rodada PE (rodada GM)

- **Perguntas:** "O filtro barra a promoção pessoal comum?"; "Quem decide o pedido de retirada por propaganda, e eu fico sabendo?"
- **Funciona:** o cargo recusado com a regra da Constituição; o selo e a data "informada pela escola".
- **Barreiras:**
  - **atrapalha (GM-02):** passam "a primeira-dama", "o ministro", "o presidente da República" e "a emenda parlamentar do Fulano";
  - **atrapalha (GM-03):** a secretaria do prefeito decide manter a foto denunciada como propaganda, e o conselho não vê quantos pedidos houve nem o que foi decidido.
- **A gestão no Censo e a trilha:** não se aplica (não é prestação de contas).
- **Veredito:** **adotaria com ressalva** (mantido). [avaliação](avaliacoes/2026-12-18-gestao-e-mural-entregues.md)

### 2026-12-17 — A personalização do Mural entregue (rodada PE)

- **Tentou:** ver a foto da obra do PDDE ao lado do demonstrativo.
- **Funciona:** a foto dentro do demonstrativo, com a data; ela sai do ar junto com a publicação.
- **Detalhe (PE-05):** a data aparece como fato, sem "informada pela escola"; a galeria geral não tem o selo de autodeclarado.
- **Veredito:** **adotaria com ressalva** (mantido). [avaliação](avaliacoes/2026-12-17-mural-personalizacao-entregue.md)

### 2026-12-17 — A personalização do Mural (rodada PZ, proposta)

- **Pergunta:** "Vejo a foto da obra feita com o PDDE ao lado do demonstrativo?"
- **Barreiras:** atrapalha: a galeria solta vira propaganda (PZ-06); a foto de equipamento mostra o que roubar (PZ-07).
- **Veredito:** adotaria com ressalva. Consolidação em [`avaliacoes/2026-12-17-mural-personalizacao.md`](avaliacoes/2026-12-17-mural-personalizacao.md).

### 2026-12-17 — Os vídeos de demonstração do Mural (rodada VD, proposta)

- **Pergunta:** "O conselheiro entende, pelo vídeo, o 'N de M', o selo e o PDDE?"
- **Barreiras:** atrapalha: falta o demo do demonstrativo do PDDE e a regra das 10 respostas na consulta (VD-07).
- **Veredito:** adotaria com ressalva. Consolidação em [`avaliacoes/2026-12-17-demos-em-video.md`](avaliacoes/2026-12-17-demos-em-video.md).

### 2026-12-16 — A oficina do Projeto de Formação e as associações (rodada OF)

- **Veredito:** adotaria em piloto (mantido). A lista é neutra e as vedações aparecem.
- **O que falta:** com menos de três perto, a tela tem de dizer o que a norma prevê (Res. 15/2021, Art. 23, § 6º); é ali que a cotação de fachada aparece (OF-02).
- Consolidação em [`avaliacoes/2026-12-16-oficina-associacoes.md`](avaliacoes/2026-12-16-oficina-associacoes.md).

### 2026-12-16 — As OSCs do entorno e o dinheiro do PDDE (proposta)

- **Pergunta:** a lista de OSCs "parceiras" vira favorecimento na pesquisa de preços do PDDE (Res. 15/2021, Art. 20)?
- **Condição:** a lista é neutra (por distância, sem nota nem "melhores"), com a fonte e a data, e o sistema não guarda a escolha como indicação.
- **Veredito:** adotaria em piloto (mantido). Consolidação em [`avaliacoes/2026-12-16-oscs-parceiras.md`](avaliacoes/2026-12-16-oscs-parceiras.md).

### 2026-12-15 — O IDEB 2025 da rede contra a folha

- **O que tentei:** ler a entrega da rede (o IDEB) com a edição nova.
- **Barreira:** IB-01 (**atrapalha**; #915): a média das escolas difere do IDEB oficial da rede em 1.067 redes. Um apontamento com o número que o INEP não publicou não se sustenta.
- **Veredito:** adotaria em piloto (mantido). Consolidação em [`avaliacoes/2026-12-15-ideb-2025-na-tela.md`](avaliacoes/2026-12-15-ideb-2025-na-tela.md).

### 2026-12-15 — A rede fora da curva no Fundeb por matrícula (modo autônomo)

- **O que tentei:** achar as redes com o Fundeb por matrícula fora da curva na UF.
- **Barreira:** FR-01 (**atrapalha**): as redes com muitas conveniadas sobem na ordem só porque o denominador não as conta (52 redes com as conveniadas acima de 25% das matrículas municipais).
- **Veredito:** adotaria em piloto (mantido). Consolidação em [`avaliacoes/2026-12-15-fundeb-por-matricula.md`](avaliacoes/2026-12-15-fundeb-por-matricula.md).

### 2026-12-15 — O documento que a secretaria me entrega (o conselho no piloto)

- **O que tentei:** ler, como conselheira do CACS-Fundeb de Salvador, o documento da rede, e conferir os números na página pública.
- **O que funciona:** os mínimos com a fonte e o aviso; o alerta da EJA; o link para a página pública, que deixa conferir sem a secretaria.
- **Barreiras:**
  - CS-01 (**atrapalha**): o "Fundeb" do documento é só a complementação da União (R$ 295,8 milhões), e a base dos 70% não aparece;
  - CS-02 (**atrapalha**): 414 linhas de "Sem plano vigente" antes do dinheiro;
  - CS-03 (**atrapalha**): as matrículas, que supervisiono, não vão para o documento.
- **Veredito:** adotaria em piloto (mantido). Consolidação em [`avaliacoes/2026-12-15-conselho-no-piloto.md`](avaliacoes/2026-12-15-conselho-no-piloto.md).

### 2026-12-15 — Quantas escolas da rede estão com o repasse em risco? (o assessor como foi entregue)

- **O que tentei:** levar ao CACS de Belém quantas escolas têm pendência no FNDE e de quem é a pendência.
- **O que funciona:** a pendência diz de quem é (UEx ou EEx), e o aponte nunca entra na prestação de contas como fundamento (AS-08).
- **Barreiras:**
  - AE-04 (**atrapalha**): o número sai só contando as linhas filtradas; 37 das 128 escolas, todas da UEx, e a tela não diz isso numa frase;
  - AE-03 (**atrapalha**): 26 dessas escolas estão sem repasse no ano, e nem o aponte nem a rede ligam a pendência ao dinheiro que não veio.
- **Veredito:** adotaria em piloto (mantido). Consolidação em [`avaliacoes/2026-12-15-assessor-entregue.md`](avaliacoes/2026-12-15-assessor-entregue.md).

### 2026-12-10 — O sistema sugeriu essa despesa? (proposta: o assessor do gestor, #854)

- **O que tentei:** ler a proposta como quem recebe a prestação de contas: "a despesa nasceu de uma sugestão do sistema? isso a justifica?".
- **O que funciona:** os apontes são regras citáveis, com versão, e não um modelo decidindo o que comprar.
- **Barreiras:**
  - AS-08 (**bloqueia**): o aponte não pode aparecer na prestação de contas como fundamento; ali seguem só a norma consultada e a decisão da escola;
  - AS-09 (**atrapalha**): o rastro de cada aponte (a versão das regras, os dados e a data), para reproduzir por que o sistema apontou.
- **Veredito sobre a proposta:** adotaria em piloto (mantido), com AS-08. Consolidação em [`avaliacoes/2026-12-10-assessor-perfil.md`](avaliacoes/2026-12-10-assessor-perfil.md).

### 2026-12-10 — O relatório diz o que autorizou a despesa? (proposta: as normas ao lado das ações)

- **O que tentei:** ler a proposta como quem recebe a prestação de contas (o conselho, na oferta do município).
- **O que funciona:** a trilha (o alerta ignorado com o motivo e a ata ligada ao trecho).
- **Barreiras:**
  - DN-09 (**bloqueia**): "a base normativa que autoriza" soa como parecer; o relatório diz "trecho indicado", com a confirmação e o aviso de que não substitui a análise da EEx nem a do FNDE;
  - DN-10 (**bloqueia**): a procedência de cada trecho (URL oficial, número, data, data da leitura, hash) e a norma revogada marcada, não apagada;
  - DN-11 (**atrapalha** se faltar): a trilha.
- **Veredito sobre a proposta:** adotaria com ressalvas (linha do CACS). Consolidação em [`avaliacoes/2026-12-10-diretrizes-normativas.md`](avaliacoes/2026-12-10-diretrizes-normativas.md).

### 2026-12-09 — A prefeitura que regularizou pagou o atrasado? (rodada com todas as personas, DW)

**Material:** o PDDE retido por exercício (#810, `pdde-retido-v2`), em AM e no país, e a página de Lábrea.
Consolidação em [`avaliacoes/2026-12-09-rodada-dw.md`](avaliacoes/2026-12-09-rodada-dw.md).

**O que tentou:** cobrar o atrasado das prefeituras que saíram da lista.

**O que funciona:** a pendência DV-04 respondeu na tela (#810). Em 2024, as 59 prefeituras e o seletor do exercício; em 2025, a frase "saíram da lista … R$ 7,6 mi de 2024 sem pagamento", com o aviso do retroativo. Em AM, Lábrea.

**Barreiras:** nenhuma nova.

**Veredito:** **adotaria em piloto** (mantido; orienta produto).

### 2026-12-09 — A prefeitura que segurou o PDDE pagou depois? (rodada com todas as personas)

**Material:** a lista das prefeituras com o PDDE retido (#797), em AM e no país, e a página pública do dinheiro.
Consolidação em [`avaliacoes/2026-12-09-todas-as-personas.md`](avaliacoes/2026-12-09-todas-as-personas.md).

**O que tentou:** escolher onde fiscalizar e conferir se as prefeituras com pendência regularizaram e as escolas receberam.

**O que funciona:** a pendência DU-01 respondeu na tela (#797). No país, 73 prefeituras, 646 escolas e R$ 5,1 milhões em 2025, com o AM em R$ 1,23 milhão em 3 prefeituras, e o exercício de cada escola.

**Barreiras:**
- DV-04 (atrapalha): a lista mostra só a pendência mais recente de cada escola. Em 2024, 59 prefeituras tinham 780 escolas com pendência da EEx, com R$ 9,12 milhões devidos e R$ 1,30 milhão pagos no exercício. Nenhuma delas tem pendência em 2025, e por isso todas saíram da lista. A tela não diz se o dinheiro de 2024 chegou depois. Pelo dado do FNDE, não chegou, e o conselho perde de vista a prefeitura que já regularizou sem pagar o atrasado.

**Veredito:** **adotaria em piloto** (mantido; orienta produto).

### 2026-12-08 — Quais prefeituras deixaram escolas sem PDDE? (rodada com todas as personas)

**Material:** a página pública do dinheiro de Borba/AM e de Santa Rosa do Purus/AC, e a comparação de redes do AM.
Consolidação em [`avaliacoes/2026-12-08-todas-as-personas.md`](avaliacoes/2026-12-08-todas-as-personas.md).

**O que tentou:** escolher, numa UF, os municípios para fiscalizar pela pendência da prefeitura que deixou escolas sem o PDDE.

**O que funciona:** na página de cada município, o PDDE devido e o pago por dono da pendência, com o aviso e o método `pdde-retido-v1` (#788). Borba/AM: 134 escolas, R$ 529.413 devidos e nada pago.

**Barreiras:**
- DU-01 (atrapalha): não há lista. Em 2025 são 73 municípios e R$ 5,12 milhões no país, e o AM tem R$ 1,23 milhão em 3 municípios. Para achar cada um, é preciso abrir as páginas uma por uma.
- DU-03 (atrapalha): a comparação de redes não diz em que etapa a rede perde alunos.

**Veredito:** **adotaria em piloto** (mantido; orienta produto).

### 2026-12-07 — A prefeitura custou o PDDE às escolas? (rodada com todas as personas)

**Material:** a página pública de Santa Rosa do Purus/AC e a comparação de SP.
Consolidação em [`avaliacoes/2026-12-07-todas-as-personas.md`](avaliacoes/2026-12-07-todas-as-personas.md).

**O que tentou:** saber, para o conselho, quanto as escolas municipais deixaram de receber pela pendência da prefeitura.

**O que funciona:** a declaração fora do plausível fora das contagens, com o valor visível, e a pendência da EEx na página pública.

**Barreiras:**
- DT-01 (atrapalha): 47 escolas com pendência da prefeitura, R$ 247.072 devidos em 2025 e nada pago, e a tela não diz o valor. No país, 652 escolas e R$ 5,12 milhões.
- DT-03 (atrapalha): a comparação sem a evolução das matrículas.

**Veredito:** **adotaria em piloto** (mantido).

### 2026-12-06 — Confiar nos mínimos e ver a pendência da prefeitura (rodada com todas as personas)

**Material:** a comparação de SP (mínimos de 2025) e a página pública de Santa Rosa do Purus/AC.
Consolidação em [`avaliacoes/2026-12-06-todas-as-personas.md`](avaliacoes/2026-12-06-todas-as-personas.md).

**O que tentou:** selecionar as redes pelos mínimos de 2025 e saber, como conselheiro, se a prefeitura deixou de prestar contas do PDDE.

**O que funciona:** os mínimos de todas as redes da UF, com o filtro e a contagem.

**Barreiras:**
- DS-01 (atrapalha): declarações impossíveis como "cumpre" (Arealva: Fundeb 5.569,93%). DS-02 (atrapalha): a pendência da EEx fora da página pública (Santa Rosa do Purus: 47 escolas). **Resolvidas** em 2026-12-06 (#778 e #779, PRs #783 e #784).

**Veredito:** **adotaria em piloto** (mantido).

### 2026-12-03 — Selecionar as redes de SP pelo MDE (rodada P3 a P6)

**Material:** a comparação de redes de SP, a página pública de Taubaté e `/fontes`.
Consolidação em [`avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md`](avaliacoes/2026-12-03-p3-p6-dinheiro-e-mercado.md).

**O que tentou:** listar as redes de SP que aplicaram menos de 25% em MDE em 2024, ou ficaram na margem, para a seleção da fiscalização.

**O que funciona para ele:** a página pública com a série dos mínimos, a marca "na margem", o "não declarado" e a lacuna do PNAE com a causa provável.

**Barreiras:**
- DR-01 (atrapalha): os mínimos só se leem município a município. Em SP, 2024: 402 de 645 declararam; 23 abaixo de 25% e 46 na margem.
- DR-03 (atrapalha): a lacuna de um programa não tem lista.
- DR-02: `/fontes` sem o SICONFI da execução e dos mínimos.

**Veredito:** **adotaria em piloto** (mantido; orienta produto).

### 2026-12-02 — A página pública do dinheiro da educação de Taubaté (rodada do épico #712)

**Material:** as telas locais com os dados reais carregados depois do PDDE Info do país.
Consolidação em [`avaliacoes/2026-12-02-dinheiro-da-educacao.md`](avaliacoes/2026-12-02-dinheiro-da-educacao.md).

**O que tentou:** conferir no conselho do Fundeb os mínimos, a execução e os repasses de Taubaté.

**Barreiras:**
- DM-03 (atrapalha): o MDE caiu de 27,4% para 25,2% e a tela mostra um ano por vez.
- DM-04 (atrapalha): o alerta da EJA (R$ 21 mil) pesa como o da administração geral (R$ 80 mi).
- DM-02 (atrapalha): os programas com o código interno.
- DM-06 e DM-07.

**Veredito:** **adotaria em piloto** (mantido; orienta produto).

### 2026-12-01 — O quadro de MT nos anos finais (21ª rodada)

**Material:** o quadro de MT nos anos finais depois do #687; as notas do
SAEB e a aprovação das escolas, na base.
Consolidação em [`avaliacoes/2026-12-01-p5-anos-finais-mt.md`](avaliacoes/2026-12-01-p5-anos-finais-mt.md).

**O que tentou:** repetir nos anos finais o roteiro dos anos iniciais e
entender o IDEB 2,2 de Canarana.

**O que funciona para ele:** a tabela das leituras e o "sem leitura".

**Barreiras:**
- QG-24 (atrapalha): o IDEB não separa o aprendizado (SAEB) da aprovação
  (fluxo); em Canarana, a aprovação é alta e a nota do SAEB é muito baixa.
- QG-25 (detalhe): a edição de 2019 de Canarana vem de outra escola, e a
  linha não diz.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-12-01 — As redes de MT a fiscalizar com as quatro leituras (20ª rodada)

**Material:** o quadro de MT nos anos iniciais depois do #684.
Consolidação em [`avaliacoes/2026-12-01-p5-leituras-lado-a-lado-mt.md`](avaliacoes/2026-12-01-p5-leituras-lado-a-lado-mt.md).

**O que tentou:** propor ao colegiado duas redes para a fiscalização em
loco, pelas que resistem a mais leituras.

**O que funciona para ele:** cada leitura tem a regra no método e o
resultado em cada rede.

**Barreiras:**
- QG-23 (atrapalha): as quatro leituras estão em frases separadas; o
  núcleo do resumo (2 leituras) e as persistentes só se cruzam em Santa
  Terezinha. Pela contagem, Santa Terezinha e Poconé resistem a 3 de 4.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — A entrega menor se repete? (19ª rodada)

**Material:** o quadro de MT nos anos iniciais depois do #681, com as
edições 2017 a 2021 do IDEB tiradas da base.
Consolidação em [`avaliacoes/2026-11-30-p5-entrega-persistente-mt.md`](avaliacoes/2026-11-30-p5-entrega-persistente-mt.md).

**O que tentou:** conferir se o resultado das redes do núcleo é
estrutural antes de propor a fiscalização.

**O que funciona para ele:** o resumo no topo; o aviso de que os anos da
folha e do IDEB são diferentes.

**Barreiras:**
- QG-21 (atrapalha): o IDEB das 3 redes do núcleo vem de uma escola só (50
  das 133 redes em MT), e a tela não diz.
- QG-22 (atrapalha): a tela não diz se a entrega menor se repete. Poconé,
  Porto Alegre do Norte e Santa Terezinha ficam abaixo em todas as edições
  com nota; Santa Cruz do Xingu e General Carneiro não.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — O quadro de MT no colegiado (18ª rodada)

**Material:** o quadro de MT nos anos iniciais, depois de #667 a #679.
Consolidação em [`avaliacoes/2026-11-30-p5-quadro-colegiado-mt.md`](avaliacoes/2026-11-30-p5-quadro-colegiado-mt.md).

**O que tentou:** projetar o quadro para o colegiado, que lê o resultado
antes do método.

**O que funciona para ele:** cada informação responde uma pergunta do papel
de trabalho.

**Barreiras:**
- QG-20 (atrapalha): cerca de 25 linhas de método antes da primeira rede;
  o núcleo que resiste às duas leituras (3 de 5) não aparece.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — A seleção contra redes de INSE parecido (17ª rodada)

**Material:** o quadro de MT com o INSE de cada rede (#677).
Consolidação em [`avaliacoes/2026-11-30-p5-selecao-inse-parecido-mt.md`](avaliacoes/2026-11-30-p5-selecao-inse-parecido-mt.md).

**O que tentou:** saber se a seleção se mantém quando cada rede é comparada
com as do mesmo porte e da mesma metade de INSE.

**O que funciona para ele:** o INSE de cada rede com a cobertura.

**Barreiras:**
- QG-19 (atrapalha): a tela não faz a conta. Nos anos iniciais, 4 das 5
  marcadas continuam; Porto Alegre do Norte sai; entram Diamantino, São
  José do Xingu, Juscimeira e Nova Mutum.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — A seleção e o nível socioeconômico das redes (16ª rodada)

**Material:** o quadro e a tabela da comparação de MT, com os cortes e o
alcance (#671, #672), e o INSE das escolas.
Consolidação em [`avaliacoes/2026-11-30-p5-inse-selecao-mt.md`](avaliacoes/2026-11-30-p5-inse-selecao-mt.md).

**O que tentou:** responder a objeção "o IDEB é baixo porque atendemos os
mais pobres" antes de levar a seleção ao colegiado.

**O que funciona para ele:** o quadro já avisa que o nível socioeconômico
pesa; o painel da rede mostra o INSE escola a escola.

**Barreiras:**
- QG-18 (atrapalha): a comparação não mostra o INSE da rede; 3 das 5
  marcadas nos anos iniciais e as 3 dos anos finais estão no 1º quartil de
  INSE de MT; correlação INSE × IDEB de 0,47 e 0,50.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — A fiscalização na escola, em Poconé (15ª rodada)

**Material:** o painel de folha e Fundeb de Poconé (folha por aluno entre
as escolas) e o Censo 2025.
Consolidação em [`avaliacoes/2026-11-30-p5-escolas-sem-folha-mt.md`](avaliacoes/2026-11-30-p5-escolas-sem-folha-mt.md).

**O que tentou:** responder "o recurso chegou às escolas que mais
precisam?" em uma rede selecionada.

**O que funciona para ele:** a folha por aluno da rede inteira não depende
da declaração por escola.

**Barreiras:**
- QG-17 (atrapalha): 9 das 15 escolas municipais de Poconé (52% das
  matrículas) não têm folha; as 6 que aparecem carregam a folha toda (até
  R$ 53.976 por aluno), e o painel não diz. Em MT, 43 redes e 19.015
  matrículas.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — O alcance e os cortes da seleção de MT (14ª rodada)

**Material:** a comparação de MT nas duas etapas, com o peso e as
excluídas pela estimativa (#667, #668), e o CSV.
Consolidação em [`avaliacoes/2026-11-30-p5-cobertura-selecao-mt.md`](avaliacoes/2026-11-30-p5-cobertura-selecao-mt.md).

**O que tentou:** anexar a seleção à matriz de planejamento, com o critério
em números e o alcance.

**O que funciona para ele:** a seleção explica quem entra e quem sai pela
estimativa.

**Barreiras:**
- QG-15 (atrapalha): os quartis de cada porte não aparecem na tela nem no
  CSV; o CSV filtrado não permite recalculá-los.
- QG-16 (atrapalha): nos anos finais, 14 redes (55% das matrículas, 52% da
  folha) ficam fora pelo porte com menos de 5 redes, e só 51 de 139 são
  avaliadas; a tela não diz.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-30 — O peso da estimativa na seleção de MT (13ª rodada)

**Material:** o quadro da comparação de MT com a dependência, a marca
"estimativa frágil" e o SHA-256 no CSV (#663, PR #666); os painéis de Santa
Cruz do Xingu e de São José do Xingu.
Consolidação em [`avaliacoes/2026-11-30-p5-peso-estimativa-mt.md`](avaliacoes/2026-11-30-p5-peso-estimativa-mt.md).

**O que tentou:** conferir se a marca de fragilidade separa as seleções em
que a estimativa pesa, e se alguma rede ficou de fora por causa dela.

**O que funciona para ele:** a frase da dependência e o SHA-256 entram no
papel de trabalho como estão.

**Barreiras:**
- QG-13 (atrapalha): a marca conta meses. Tabaporã (6 meses, +0,0%) é
  frágil, e Poconé (2, +18,2%) e Porto Alegre do Norte (3, +22,9%) não são.
- QG-14 (atrapalha): São José do Xingu (anos iniciais) e Jaciara (anos
  finais) entrariam pela declarada e saem porque a estimativa das outras
  sobe o corte; o quadro não as mostra.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-29 — O papel de trabalho de Poconé, que entrou pela estimativa (12ª rodada)

**Material:** o quadro da comparação de MT na folha estimada (#658) e os
painéis com o cartão da folha por aluno da rede (#659, PR #662).
Consolidação em [`avaliacoes/2026-11-29-p5-estimativa-mt.md`](avaliacoes/2026-11-29-p5-estimativa-mt.md).

**O que tentou:** escrever por que Poconé foi selecionada e o quanto a
seleção depende da estimativa.

**O que funciona para ele:** o mesmo número no quadro, no CSV e no painel;
a trilha fecha.

**Barreiras:**
- QG-11 (atrapalha): Poconé e Porto Alegre do Norte entram só pela
  estimada, e o quadro não diz; 24 redes com 4 a 6 meses estimados, sem
  grau na tela.
- QG-12 (atrapalha): o Fundeb estimado passa de 100% em 4 redes (Porto dos
  Gaúchos 122,4%, contra 98,0% declarada), e a nota culpa a declaração.

**Veredito:** **adotaria em piloto** (mantido; orientando produto).

### 2026-11-29 — O papel de trabalho da seleção de MT (décima primeira rodada)

**Material:** o quadro "gastam mais e entregam menos" da comparação de MT
(#654) e os painéis das redes marcadas.
Consolidação em [`avaliacoes/2026-11-29-p5-papel-de-trabalho-mt.md`](avaliacoes/2026-11-29-p5-papel-de-trabalho-mt.md).

**O que tentou:** levar as redes selecionadas ao papel de trabalho,
conferindo os números no painel de cada uma.

**O que funciona para ele:** a seleção com o critério, o link ao painel e o
CSV; o painel do Fundeb já estima os meses pela metade (#618).

**Barreiras:**
- QG-09 (bloqueia): a seleção usa a folha declarada; com a estimada, entram
  Poconé e Porto Alegre do Norte e sai São José do Xingu.
- QG-10 (atrapalha): R$ 10.890 na comparação e R$ 15.613 de mediana entre
  as escolas no painel de Santa Terezinha, sem explicação.

**Veredito:** **adotaria em piloto** (mantido; com a condição do QG-09).

### 2026-11-29 — A seleção das redes de MT para a fiscalização (décima rodada)

**Material:** `/municipio/comparar-redes?uf=MT&ano=2025` com o padrão do
porte, a declaração parcial e o destaque (#651, PR #653, no Docker local).
Consolidação em [`avaliacoes/2026-11-29-p5-selecao-fiscalizacao-mt.md`](avaliacoes/2026-11-29-p5-selecao-fiscalizacao-mt.md).

**O que tentou:** escolher as redes de MT para a fiscalização de 2025 por
três critérios: gasta mais e entrega menos que as semelhantes, piso e Fundeb.

**O que funciona para ele:** a triagem inteira começa na tela, com o padrão
do porte, a declaração parcial separada e a rede destacada pelo link.

**Barreiras:**
- QG-07 (atrapalha): o IDEB sem a referência do porte; as 5 redes que gastam
  mais e entregam menos saem de um cruzamento fora da tela.
- QG-08 (atrapalha): "abaixo do piso" em número; Luciara (87%) fica atrás de
  Rondonópolis (9,6%).

**Veredito:** **adotaria em piloto** (sobe de "não adotaria"; orientando produto).

### 2026-11-29 — A matriz de risco das 141 redes de MT (nona rodada)

**Material:** `/municipio/comparar-redes?uf=MT&ano=2025`, com a folha de
2025 de 141 das 142 redes municipais de MT carregada para a rodada.
Consolidação em [`avaliacoes/2026-11-29-p5-matriz-de-risco-mt.md`](avaliacoes/2026-11-29-p5-matriz-de-risco-mt.md).

**O que tentou:** a matriz de risco do TCE-MT, ou seja, quem foge do padrão
das semelhantes no gasto e no resultado.

**O que funciona para ele:** a UF inteira numa tela, com a cobertura, o
porte, os avisos de mês e o link de cada rede.

**Barreiras:**
- QG-05 (bloqueia): Rosário Oeste (15 do magistério para 1.637 alunos,
  Fundeb 16,6%) aparece como o menor gasto da UF, sem aviso de declaração
  parcial.
- QG-06 (atrapalha): a nuvem de 133 pontos sem nomes e sem a mediana; a
  posição no porte é calculada fora da tela.

**Veredito:** **não adotaria** (mantido, orientando produto; bem mais perto).

### 2026-11-29 — Comparar o gasto e o resultado de nove redes de MT (oitava rodada)

**Material:** os painéis de rede de nove municípios de MT (folha de 2025
carregada para a rodada), o ranking de redes de MT e a base de análise.
Consolidação em [`avaliacoes/2026-11-29-p5-comparar-municipios.md`](avaliacoes/2026-11-29-p5-comparar-municipios.md).

**O que tentou:** a matriz de risco do TCE: quem gasta e entrega fora do
padrão entre as redes de MT.

**O que funciona para ele:** cada painel de rede, com as ressalvas.

**Barreiras:**
- QG-04 (bloqueia): nenhuma tela compara as redes pela folha por aluno, pela
  parte do Fundeb e pelo resultado (fora da tela: R$ 5.427 a R$ 8.239 por
  aluno; Fundeb de 53% a 84,5%).

**Veredito:** **não adotaria** (mantido, orientando produto; mais perto).

### 2026-11-29 — As creches conveniadas de Cuiabá (sétima rodada, só registro)

**Material:** a comparação de redes de Cuiabá, o painel da rede pelo
município (2025), o mercado em volta de um ponto e a base de análise.
Consolidação em [`avaliacoes/2026-11-29-p5-conveniadas.md`](avaliacoes/2026-11-29-p5-conveniadas.md).

**O que tentou:** auditar as creches conveniadas: quais, onde, quanto cada
uma atende e se ficam onde faltam vagas públicas.

**O que funciona para ele:** a folha da rede e o Fundeb com as ressalvas; a
folha por aluno pela necessidade; o total das conveniadas, com o aviso.

**Barreiras:**
- QG-03 (atrapalha): a tela diz quantas matrículas há nas conveniadas, mas
  não lista quais são nem onde ficam (20 com a prefeitura, 17 com educação
  infantil, 6 sem coordenada; a tela diz 21).

**Veredito:** **não adotaria** (registro; mantido, mais perto).

### 2026-11-27 — O painel da rede de Cuiabá no conselho do Fundeb (sexta rodada, só registro)

**Material:** o painel da rede de Cuiabá pelo município (2025), a folha do
mês, a lista do piso e `/fontes`. Consolidação em
[`avaliacoes/2026-11-27-p5-fundeb-cuiaba.md`](avaliacoes/2026-11-27-p5-fundeb-cuiaba.md).

**O que tentou:** conferir a parte do Fundeb na remuneração que a
secretaria leva ao conselho e saber se o recurso chegou às escolas que mais
precisam.

**O que funciona para ele:** o link pelo município no ano certo; o total e
as partes batem com a base; a receita com fonte oficial, data e aviso.

**Barreiras:**
- QG-01 (atrapalha): a parte do Fundeb (77,8%) ignora setembro e outubro
  pela metade; pelos meses completos, perto de 85%.
- QG-02 (atrapalha): a folha por aluno entre as escolas, pela necessidade,
  só sai de planilha (INSE IV R$ 6.521, V R$ 7.141 por aluno).

**Veredito:** **não adotaria** (registro; mantido, mais perto).

### 2026-11-24 — A fiscalização do piso em Cuiabá (quinta rodada, só registro)

**Material:** a base da rede municipal de Cuiabá (2025 e 2026), o painel
de uma escola, `/fontes`. Consolidação em
[`avaliacoes/2026-11-24-p5-piso-cuiaba.md`](avaliacoes/2026-11-24-p5-piso-cuiaba.md).

**O que tentou:** a matriz de achados da folha do magistério: o piso, a
declaração ao SIOPE e a folha sem escola.

**O que funciona para ele:** o piso do ano com a regra do mês típico e o
aviso; os avisos da folha sem escola e do mês incompleto; a carga com data
e SHA-256.

**Barreiras:**
- QH-01 (atrapalha): a contagem do piso é só por escola; em Cuiabá 2026,
  157 na base contra 1.780 na rede inteira (1.637 só na Secretaria).
- QH-02 (incomoda): o aviso do mês incompleto divide a causa, mesmo com a
  recarga mostrando que a falta está na fonte.

**Veredito:** **não adotaria** (registro; mantido).

### 2026-11-24 — Folha do Fundeb em Ubatuba (quarta rodada, só registro)

**Material:** `/fontes`, a folha de uma escola municipal e a base de
análise da rede municipal de Ubatuba (folha de 2026). Consolidação em
[`avaliacoes/2026-11-24-p5-cacs-fundeb-ubatuba.md`](avaliacoes/2026-11-24-p5-cacs-fundeb-ubatuba.md).

**O que tentou:** como conselheiro do CACS-Fundeb, conferir a folha
declarada contra as escolas e os professores, quanto foi pago com o Fundeb
e se o recurso chegou às escolas que mais precisam.

**O que funciona para ele:** 47 de 51 escolas com folha (as 4 sem folha
são pequenas); 616 profissionais do magistério por mês contra 693 docentes
do Censo, com a maior diferença numa escola de 1.316 matrículas; nas
escolas de INSE mais baixo, gasto por aluno parecido, mais profissionais e
salário menor.

**Barreiras:**
- QS-01 (atrapalha): a parte da folha paga com o Fundeb (70%, 30%, outras)
  não aparece, embora o SIOPE a traga (em Ubatuba, 94,5% pela parte dos
  70%).
- QS-02 (incomoda): a folha sem escola (R$ 11,8 mi da Secretaria) não
  aparece, e a soma da base não fecha com o total declarado.
- AN-12 (aberto): sem a receita do Fundeb e sem comparação de gasto.

**Veredito:** **não adotaria** (registro; mantido).

### 2026-11-23 — Meta 1 do PNE em Pernambuco (terceira rodada, só registro)

**Material:** o ranking da creche e da pré-escola em PE e o CSV, as ajudas
e o rodapé de fontes. Consolidação em
[`avaliacoes/2026-11-23-p5-meta1-pernambuco.md`](avaliacoes/2026-11-23-p5-meta1-pernambuco.md).

**O que tentou:** acompanhar a meta 1 no estado para o TCE-PE, com a
planilha anexada ao relatório.

**O que funciona para ele:** 174 de 185 municípios abaixo da meta da
creche e 96.578 vagas faltando; metade do déficit em 15 municípios
(Jaboatão dos Guararapes, Recife, Paulista, Olinda, Caruaru…); os anos e o
recorte em cada linha do CSV.

**Barreiras:**
- QJ-01 (atrapalha): a taxa é bruta (matrículas de qualquer idade e
  município ÷ crianças), e nada diz que não é o indicador oficial da meta
  (frequência, de pesquisa domiciliar).
- QJ-02 (incomoda): o CSV sem o nome das bases, a carga e o link.
- AN-12 (aberto): sem comparação de gasto.

**Veredito:** **não adotaria** (registro; mantido), mais perto.

### 2026-11-23 — Auditoria da educação de Cuiabá (segunda avaliação, só registro)

**Material:** `/fontes`, a comparação de redes de Cuiabá (MT) com a taxa
de atendimento, o ranking de redes de MT e o nacional dos municípios com
mais de 500 mil habitantes, a base da rede municipal com a folha de 2025 e
a folha de uma escola. Consolidação em
[`avaliacoes/2026-11-23-p5-auditoria-cuiaba.md`](avaliacoes/2026-11-23-p5-auditoria-cuiaba.md).

**O que tentou:** as três perguntas do perfil e a meta 1 do PNE, para a
fiscalização do TCE-MT.

**O que funciona para ele:** a fonte e a data da carga em `/fontes`; a
posição de Cuiabá entre as redes de MT (25ª de 53) e entre os municípios
com mais de 500 mil habitantes (20ª de 47); a taxa de atendimento de
Cuiabá (creche 44,9% em todas as redes, pré-escola 92,8%); a folha por
escola cruzada com matrícula e INSE.

**Barreiras:**
- QO-01 (atrapalha): a taxa de atendimento não está no ranking de redes.
  Os 141 municípios de MT só saem baixando a base e rodando R (116 abaixo
  dos 50% na creche).
- QO-02 (atrapalha): os nomes com acento da folha de Cuiabá estão
  quebrados (~440 nomes; o "Ç" perdido), e o nome não bate com o do
  portal da transparência.
- AN-12 (atrapalha, aberto): sem comparação de gasto entre municípios.

**Veredito:** **não adotaria** (registro; mantido), mais perto.

### 2026-11-14 — Análises públicas (primeira avaliação, só registro)

**Material:** painel financeiro, folha, comparação de redes, perfil da rede
e ranking, numa sessão no navegador com a stack local (Vitória, ES, e
Cuiabá, MT, onde há folha por escola). Consolidação em
[`avaliacoes/2026-11-14-analises-publicas.md`](avaliacoes/2026-11-14-analises-publicas.md).

**O que tentou:** "este município gasta e entrega parecido com os
semelhantes?", "a prestação de contas se sustenta nos dados públicos?".

**O que funciona para ele:** a folha por escola em Cuiabá (custo mensal,
profissionais por mês, por categoria, folha detalhada por competência) e a
comparação das quatro redes do município.

**Barreiras:**
- AN-12 (atrapalha): a folha cobre 3 municípios.
- AN-04 (atrapalha): onde não há dado, a folha diz "Erro ao carregar" e o
  financeiro não diz por quê.
- AN-01 (atrapalha): o total do custo por categoria aparece como "NaN".
- AN-08 (bloqueia): nenhuma tela diz a fonte e a data da extração.
- AN-11 (atrapalha): não compara municípios semelhantes.

**Veredito:** **não adotaria**. É só registro: a persona não orienta produto
até a decisão de posicionamento.
