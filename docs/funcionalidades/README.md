# Catálogo de Funcionalidades — EduMaps

> Ponto central da **documentação funcional** do EduMaps. Lista, em alto nível, o
> que a plataforma possibilita — **sem** rotas, arquivos ou funções. É a fonte
> para sínteses (PDF, wiki, apresentações) e para entender rapidamente o produto.
>
> **Manutenção**: sempre que uma funcionalidade **mudar** ou uma **nova** for
> criada, atualize o arquivo da capacidade em `docs/funcionalidades/<módulo>/` e
> este índice. Ver o passo "Documentação funcional" no `AGENTS.md`.

## Como usar

- Cada **capacidade** é um arquivo markdown curto com front-matter YAML
  (`titulo`, `modulo`, `status`, `audiencia`, `relacionadas`).
- O **status** indica o momento no roadmap: 🟢 ativo · 🟡 parcial ·
  ⚪ planejado · 🔴 descontinuado.
- Para sintetizar (ex.: gerar um PDF ou alimentar uma wiki), use o front-matter
  e a tabela abaixo; o corpo de cada arquivo traz resumo, público, o que o
  sistema permite e valor.
- Novo documento: copie `_template.md`.

## Módulos

| Módulo | O que reúne |
|--------|-------------|
| **busca** | Encontrar escolas, similares, análises e a equipe da escola e da rede. |
| **analise** | Leitura analítica: raio-x, ranking, clusters, rede, finanças, folha. |
| **gestor** | Gestão escolar: acesso, painel, pesquisas, reuniões, contatos, inventário, relações. |
| **comunidade** | Participação da comunidade (resposta pública). |
| **plataforma** | Fontes de dados e privacidade que sustentam tudo. |

## Índice de capacidades

### busca
| Capacidade | Resumo | Status |
|------------|--------|--------|
| [Busca de escolas](busca/escolas.md) | Encontrar escolas por nome/município, com contato, mapa e atalhos de acesso. | 🟢 |
| [Escolas similares](busca/similaridade.md) | Identificar escolas semelhantes para comparação e troca de experiências. | 🟢 |
| [Busca de análises](busca/analises.md) | Explorar as análises disponíveis por tema, recorte e indicador. | ⚪ |
| [A equipe da escola e da rede](busca/pessoas.md) | A equipe da escola e da rede pela folha do SIOPE: composição por função e vínculo, quem está em mais de uma escola e o indício de acúmulo por rede; a busca pelo nome só no escopo da conta, sem contato. Hoje: o indício de acúmulo por rede (contagens em público, os nomes para a própria rede). | 🟡 |

### analise
| Capacidade | Resumo | Status |
|------------|--------|--------|
| [Painel da escola](analise/painel-escola.md) | Raio-x da escola, com o IDEB, a posição e o básico que falta numa frase no alto: matrículas (com as públicas vizinhas na mesma etapa e as crianças da idade do município), docentes, infraestrutura, desempenho (com onde o IDEB perde: aprendizado ou fluxo), similares, vulnerabilidade de acesso (IVET com blocos) e área de influência no mapa. | 🟢 |
| [Perfil analítico da escola](analise/perfil-escola.md) | Diagnóstico, posição relativa (município/rede/Brasil), benchmarking justo e sinais de atenção. | 🟢 |
| [Mercado em volta da escola](analise/mercado-em-volta.md) | Num raio de 500 m, 1 km ou 2 km, sem login: crianças por faixa de idade e renda (Censo 2022 por setor), a oferta por rede e etapa e os concorrentes privados, com o mapa; a evolução das matrículas do raio por etapa, nas privadas e nas públicas; a geração da pré-escola da cidade, até as edições que já nasceram. | 🟢 |
| [Ranking de escolas](analise/ranking.md) | Posicionar a escola por indicadores no município e no estado. | 🟢 |
| [Base de análise](analise/base-de-analise.md) | Baixar, sem login, uma planilha por escola com os indicadores escolhidos (infraestrutura, docência, IDEB/SAEB por etapa, INSE, porte, remuneração do SIOPE), a versão dos dados e o dicionário das colunas. | 🟢 |
| [Clusters de escolas](analise/clusters.md) | Agrupar escolas por características e geografia. | 🟢 |
| [Comparação de redes](analise/rede-municipal.md) | Comparar as redes (federal, estadual, municipal, privada) de um município. | 🟢 |
| [Comparar as redes municipais da UF](analise/comparar-redes-municipais.md) | Sem login: as redes municipais de uma UF lado a lado, com filtro de porte: folha por aluno, Fundeb na folha, magistério abaixo do piso e IDEB da rede, num gráfico e numa tabela, com os avisos e a cobertura da folha; as redes que perdem alunos, por etapa, e as que perdem mais que a geração (creche e pré); as prefeituras com o PDDE retido pela pendência delas; o Fundeb de cada rede no exercício, com a complementação da União por matrícula e a parte da União onde há a receita; o indício de acúmulo na folha de cada rede (só as contagens). | 🟢 |
| [O mapa da UF](analise/mapa-da-uf.md) | Sem login: os municípios da UF coloridos por um indicador da rede municipal (as crianças da idade até o último ano nascido, a geração, a matrícula, o "além da geração", o IDEB, o IDEB contra o esperado pelo INSE, o PDDE retido) ou da rede estadual (o IDEB, com o ensino médio, o IDEB contra o INSE e a matrícula), com a classificação declarada, a concentração por região intermediária do IBGE, a lista da classe crítica e o CSV e o GeoJSON. | 🟢 |
| [O dinheiro da educação no município](analise/dinheiro-da-educacao-municipio.md) | Sem login, igual para todo município: os repasses federais da educação, o PDDE das escolas por rede, a execução do orçamento da educação por subfunção com alertas, os mínimos legais com o Fundeb inteiro e a folha da rede, com a fonte e a data de cada número; CSV e PDF. | 🟢 |
| [O contexto do IDEB da rede](analise/contexto-do-ideb.md) | Sem login: para qualquer rede municipal (ou a rede estadual no município, com o ensino médio) e etapa, quanto o IDEB das escolas acompanha o território (setor censitário), o perfil dos alunos e a gestão e estrutura, com intervalo, tipo, direção esperada e uma frase de leitura; no mapa, onde se concentram as escolas abaixo da média (distrito, subdistrito ou bairro do IBGE); resumo no perfil da rede. Onde o IDEB perde, escola a escola (aprendizado ou fluxo), a série da nota e do rendimento, e as redes em que o fluxo mais tira. Com a conta de rede: o IDEB de cada escola contra o esperado pelo contexto. | 🟢 |
| [Painel financeiro](analise/financeiro.md) | Acompanhar recursos e gastos da educação. | 🟢 |
| [Folha de pagamento](analise/folha-pagamento.md) | Ler a remuneração e o perfil dos profissionais. | 🟢 |
| [Assistente do Censo](analise/assistente-censo.md) | Gestor logado pergunta em linguagem natural e recebe a resposta formatada, com números e gráfico, no escopo da sua escola. | 🟢 |
| [Histórico de conversas](analise/historico-conversas.md) | Guardar as conversas com o assistente, reencontrá-las por texto ou por dia no calendário e exportá-las em Markdown. | 🟡 |
| [Relatórios do território](analise/relatorios-territorio.md) | O gestor da escola ou a secretaria, pela conta da rede, escolhe um assistente ("Relatório por tema" ou "EDA do município", relatório exploratório completo em capítulos com resumo geral) e um recorte, e recebe um relatório com números, tabelas, gráficos e texto explicativo; inclui análises aprofundadas (escola a escola, infraestrutura × IDEB, histórico e escolas parecidas), exportação em PDF/Markdown, relatórios salvos e novos assistentes criados pela equipe sem programação. | 🟡 |

### gestor
| Capacidade | Resumo | Status |
|------------|--------|--------|
| [Acesso do gestor](gestor/acesso.md) | Entrar ou se cadastrar para gerir a escola. | 🟢 |
| [Painel do gestor](gestor/painel.md) | Central de gestão: no alto, o que a escola precisa fazer agora; o raio-x da escola em seções recolhidas; os módulos; a gestão da escola no Censo ao lado da rede. | 🟢 |
| [O calendário da escola e da rede](gestor/calendario.md) | "O que vence este mês?": os prazos que a escola já tem no EduMaps (plano, PDDE e adesões, Mural, assessor, reuniões, relações) numa página, com os atrasados no alto e o arquivo da agenda; a rede vê os prazos dela e as ações das escolas por dia. | 🟢 |
| [A conferência do Censo](gestor/conferencia-do-censo.md) | "O Censo deste ano vai sair certo?": o último Censo publicado da escola ao lado do anterior, com aviso nas mudanças fortes (matrícula que caiu, etapa que zerou, item essencial que sumiu), para conferir antes do Educacenso; a rede vê as escolas com mudança forte. Não escreve no Educacenso. | 🟢 |
| [Os pedidos da rede à escola](gestor/pedidos-da-rede.md) | "O que a rede me pediu, e até quando?": a secretaria pede um documento ou uma confirmação, com motivo e prazo; a escola confirmada responde com texto e documento; a rede vê quem respondeu e quem está atrasado; o prazo entra no calendário; o conselho vê só os totais. Sem e-mail. | 🟢 |
| [O WhatsApp da rede nas listas da escola](gestor/whatsapp-da-rede.md) | A rede cadastra a própria conta do WhatsApp Business e paga à Meta; as escolas da rede avisam as listas por modelo aprovado, só a quem confirmou o telefone; a rede vê o gasto estimado por mês e por escola; o admin registra o preço e pode suspender. | 🟢 |
| [A autoavaliação da escola (Indique)](gestor/autoavaliacao-indique.md) | "Como a nossa comunidade avalia a escola, e o que vamos fazer primeiro?": a escola registra as cores que a comunidade deu às dimensões e aos indicadores do Indique, leva as prioridades ao plano de gestão e acompanha ano a ano; a rede vê o retrato sem nome de escola (com 5 escolas ou mais) e o que as escolas encaminharam. Sem nota nem ranking. | 🟢 |
| [Trilha de formação em gestão](gestor/formacao-em-gestao.md) | As ofertas oficiais de formação em gestão escolar (a rede, a UF e o nacional), com a carga declarada, a fonte e a data da conferência; a rede cadastra as suas. | 🟢 |
| [Pesquisas com a comunidade](gestor/pesquisas.md) | Ouvir a comunidade e ler os resultados agregados. | 🟢 |
| [Reuniões e atas](gestor/reunioes-atas.md) | Agendar reuniões, gerar convite, registrar ata e anexos. | 🟢 |
| [Contatos e grupos](gestor/contatos-grupos.md) | Organizar a agenda de contatos da escola. | 🟢 |
| [Listas com autoinscrição por QR](gestor/listas-autoinscricao.md) | Publicar uma lista por QR code para a comunidade se inscrever, evitando duplicatas, coletando telefone e/ou e-mail, com confirmação opcional dos contatos, exclusão a pedido, listas dinâmicas (recortes salvos) e funil de conversão (acessos → inscrições → confirmações). | 🟢 |
| [Envios para listas (e-mail e Telegram)](gestor/envios-email.md) | Escrever uma mensagem e enviá-la a uma lista ou lista dinâmica, por e-mail ou pelo Telegram (só a quem confirmou o telefone por ele), na hora ou agendada: prévia, teste para si, fila com ritmo e cota, link de saída por lista e resultado de cada envio, sem rastreio de abertura. | 🟢 |
| [Inventário escolar](gestor/inventario.md) | Inventariar recursos e serviços, partindo do Censo. | 🟢 |
| [Relações institucionais](gestor/relacoes-institucionais.md) | Gerir as relações com entidades externas e suas demandas; procurar as associações de cultura, esporte e educação perto da escola e registrá-las com o CNPJ. | 🟢 |
| [Documentos e planos escolares](gestor/documentos-planos.md) | Guardar os documentos e planos da escola em pastas, com versões, tags e histórico. | 🟢 |
| [Planos de gestão acompanháveis](gestor/planos-gestao.md) | Acompanhar o plano da escola em objetivos, metas (indicador oficial — IDEB, aprovação, reprovação, abandono, distorção idade-série, matrículas, infraestrutura, IVET — ou manual) e ações com responsável e prazo, com o andamento calculado (sempre com quantas metas foram medidas), evidências ligadas a atas, documentos e notas, alertas de prazo por e-mail e relatório de acompanhamento para imprimir ou salvar em PDF. | 🟢 |
| [Visão da rede (secretaria)](gestor/visao-da-rede.md) | Conta da secretaria por convite, ligada pelo administrador às redes (municipal ou estadual, por município); painel que diz no alto o que pede atenção na rede, com o plano de gestão de cada escola (andamento, atrasadas, evidências), filtros para achar quem precisa de apoio, o relatório de cada escola, metas comparáveis por indicador oficial, o custo por fonte de recurso (previsto × executado, consolidado e por escola) e o dinheiro da rede (repasses, execução orçamentária da educação por subfunção com alertas, PDDE das escolas, manutenção, as janelas de adesão aos programas do PDDE que a rede informa, as ações das escolas com vedação ou sem base nas normas do PDDE); as contas das escolas conferidas pela rede (quem já entrou, confirmar, recusar, convidar a diretora ou várias escolas de uma vez, com o convite por e-mail); o documento da rede para imprimir, também no modo para o conselho (o dinheiro e as matrículas primeiro); as matrículas da rede e das outras redes do município, com as crianças nascidas da idade da creche e da pré-escola e, na pré, as dos próximos anos, que já nasceram. Só leitura, menos a adesão, os prazos e as contas das escolas. | 🟢 |
| [Equipamentos no entorno](gestor/equipamentos-entorno.md) | Ver no mapa (e atualizar) os equipamentos públicos ao redor da escola, com a confiabilidade do mapa (as vias mapeadas em volta) e o aviso quando ela é baixa. | 🟢 |
| [Área de influência](gestor/area-de-influencia.md) | Ver no mapa o entorno considerado nas leituras territoriais da escola, em três raios documentados (500 m, 1 km, 2 km), e a isócrona (15 min a pé, 45 min de carro), com a leitura do entorno (população e densidade, Censo 2022), cartelas, legenda, área, proveniência e aviso de "ainda não calculada". | 🟢 |
| [O dinheiro da escola](gestor/dinheiro-da-escola.md) | O PDDE que a escola recebe, pago à UEx: cada repasse mês a mês (CGU), a UEx ligada à escola pelo nome com a confiança, a confirmação do gestor (que vale, com o histórico), a linha do tempo por ano e mês com o calendário usual, a inconstância e o repasse por aluno frente às semelhantes, o recebido × planejado × executado por fonte com o alerta de saldo parado (na escola, no resumo diário e na rede), a prestação de contas assistida (prazos da rede, situação no FNDE, checklist, relatório em PDF e CSV) e a contagem das UEx sem escola na rede. | 🟢 |
| [Plano de manutenção da escola](gestor/plano-de-manutencao.md) | As necessidades da escola pelo Censo (lista curada), pelo inventário (conservação ruim) e pelo gestor, com custo e fonte informados por ele, viram ação do plano de gestão com um clique; a rede vê as escolas por necessidade e recurso, sem nota composta. | 🟢 |
| [O que as normas do PDDE dizem sobre a ação](gestor/normas-do-pdde.md) | Para cada ação do plano paga com o PDDE: há base, há vedação ou não encontrei nas resoluções do FNDE das destinações que a escola recebeu no ano, sempre com o trecho e o link oficial para conferir; a escola registra a decisão (confirmar, ou seguir apesar da vedação com o motivo e a ata). A descrição da ação não sai do servidor sem o Painel liberar. Vale também no plano de manutenção (com a natureza da despesa), e a decisão segue para a ação. O relatório da prestação de contas traz as normas indicadas por ação, com a procedência e a decisão. A secretaria vê, por escola e programa, as ações com vedação ou sem base. | 🟢 |
| [Assessor do gestor](gestor/assessor-do-gestor.md) | No painel da escola, "O que merece atenção": o sistema lê o perfil da escola e aponta, com o dado, a fonte e o ano, até três itens pelo prazo: o PDDE sem gasto registrado ("parado" só para quem registra no plano), as necessidades essenciais sem fonte, a prestação de contas chegando com ações sem consulta às normas, a pendência no FNDE o custeio ou o capital do plano acima do recebido a educação especial sem o recurso que o Censo declara, a janela de adesão aberta a um programa compatível, como montar e contratar as ações do Projeto de Formação do PDDE Escola e Comunidade (quem assina, o orçamento, as vedações, o que tem custo zero e as associações de cultura, esporte e educação a até 3 km, sem indicar ninguém) e os programas do PDDE a que a escola pode aderir (pelos critérios das normas, com o que depende da rede). Cada um vira ação do plano, necessidade de manutenção ou é dispensado com o motivo; os novos vão ao resumo diário. Os apontes de dinheiro mostram o que a norma permite (os trechos de base das destinações recebidas); os de pendência e de prazo, o que a norma prevê (a notificação, a suspensão, a devolução). Sem prazo, a pendência no FNDE vem primeiro e os convites por último; os programas que só dependem da rede ficam em "ver todos". A secretaria vê, por escola e sinal, o desfecho que a escola deu, o aviso de prazo não informado, o resumo por sinal com quem responde pela pendência, e a que políticas nacionais a rede deveria aderir, com quantas escolas cada adesão abre; a adesão informada pela rede decide o critério nas escolas. Aponta, não prescreve, e não é fundamento de despesa; as regras são versionadas e publicadas nas fontes. | 🟢 |
| [Mural Público da Escola](gestor/mural-publico.md) | A escola publica numa página aberta, com um clique e sob o selo de autodeclarado, parte do que registra na gestão: ações e metas, documentos, parcerias com CNPJ, deliberações de reuniões, o resultado agregado das pesquisas e o demonstrativo do PDDE. Mostra quantos itens publicou de quantos tem; nunca publica ata, resposta livre ou contato. A rede vê, suspende e liga o período eleitoral. A foto da escola, sem pessoa identificável, e os links das redes sociais; qualquer pessoa pede a retirada de uma imagem. A galeria, com as imagens ligadas às publicações. | 🟢 |

### comunidade
| Capacidade | Resumo | Status |
|------------|--------|--------|
| [Resposta de pesquisa](comunidade/resposta-pesquisa.md) | A comunidade responde à pesquisa por link público. | 🟢 |

### plataforma
| Capacidade | Resumo | Status |
|------------|--------|--------|
| [A página de análises](plataforma/pagina-de-analises.md) | O menu "Análises" abre as análises agrupadas por tema em cards (mapas e território, agrupamentos, comparações e rankings), cada um com a pergunta que responde e o público; o menu segue marcado dentro de cada análise. | 🟢 |
| [Fontes de dados](plataforma/fontes-de-dados.md) | Bases públicas em uso (Censo, IDEB, SIOPE, SICONFI, transferências federais, IBGE e Censo 2022 por setor, segurança, trânsito (com os acidentes das rodovias federais concedidas situados por município), saúde (CNES, Mais Médicos), uso da terra), carga com estado e arquivo bruto preservado, versão fixada por hashes (dados e cálculo) com vigência declarada, catálogo curado de fontes candidatas, com prioridade avaliada e justificativa registrada, e vigia diária do dados.gov.br que pontua os conjuntos novos e avisa dos candidatos. | 🟢 |
| [Privacidade e LGPD](plataforma/privacidade-lgpd.md) | Tratamento de dados pessoais: termo de consentimento versionado, exclusão a pedido pelo titular (inclusive do histórico de envios), saída das comunicações por lista em um clique, sem rastreio de e-mails, e retenção com expurgo automático. | 🟢 |
| [Canais de comunicação](plataforma/canais-de-comunicacao.md) | Alcançar a comunidade por e-mail, WhatsApp e Telegram, validando endereços, confirmando posse (Telegram e WhatsApp nas listas por QR), enviando e-mail em massa em fila com ritmo e cota, limites e suspensão pela administração, e registrando o histórico e o resultado de cada envio. | 🟡 |
| [Telemetria de sessão](plataforma/telemetria-de-sessao.md) | Reconhecer o visitante por sessão e registrar uso da plataforma em lotes, de forma agregada e privada — do servidor e do navegador (navegação, buscas, login/logout, erros, uso da ajuda guiada), sem texto digitado; valores validados quando preciso. | 🟢 |
| [Painel de Administração](plataforma/painel-administracao.md) | Acompanhar, em tempo quase real, logins de gestores (6/12/24 h), sessões ativas (logadas/anônimas), rotas mais acessadas, buscas, uso da ajuda guiada por roteiro (aberturas, conclusão, passo de abandono) e atividade ao longo do tempo — só agregados. | 🟢 |
| [Painel de Configuração](plataforma/painel-configuracao.md) | Categorias e grupos de configurações globais da instalação, com uma ajuda item a item só para a administração; hoje as Integrações (Assistente do Censo e Bot Telegram) e os Canais de comunicação (e-mail, WhatsApp, bot público do Telegram, autoinscrição, consentimento, retenção e limites de envio, com painel de volume e suspensão por escola). | 🟡 |
| [Bot Telegram](plataforma/bot-telegram.md) | Enviar notificações e alertas por Telegram — teste manual, envio automático em eventos de ingestão (sucesso, falha, stall) e categoria de envio p/ eventos do sistema por severidade (ex.: login de gestor) — com ações autorizadas configuradas pela administração. | 🟡 |
| [Página inicial por público](plataforma/pagina-inicial.md) | A página inicial pergunta o que a pessoa quer saber e oferece uma entrada por público (conhecer uma escola, minha escola, minha rede, fiscalizar, pesquisar dados), cada uma com a pergunta que responde; o tour de boas-vindas vira convite; o menu do visitante só com as entradas públicas. | 🟢 |
| [Ajuda guiada interativa](plataforma/ajuda-guiada.md) | Roteiros passo a passo dentro da tela, destacando campos e botões com explicação em PT-BR: na primeira visita ou pelo botão “?”, continuando em outra página, retomando após recarregar, e utilizáveis só por teclado. Hoje: primeiro acesso (página inicial e menu), busca de escolas → comparação de redes, painel do gestor, análises (agrupamento de escolas) e os dez módulos do gestor, o Assistente do Censo, os painéis de Administração e de Configuração e as telas secundárias (assistentes de criação, detalhes, relatórios salvos, versões do consentimento, histórico do Assistente); uso medido no Painel de Administração. | 🟡 |
| [Observabilidade de erros](plataforma/observabilidade.md) | Registro central de falhas (API 5xx, jobs e erros de navegador) com dados pessoais redigidos. | 🟡 |
| [Envio sem duplicidade](plataforma/envio-sem-duplicidade.md) | Ao salvar um registro, criá-lo uma vez só: o botão trava até a confirmação e uma nova tentativa depois de falha de conexão devolve o registro já criado, em vez de uma cópia. | 🟢 |
