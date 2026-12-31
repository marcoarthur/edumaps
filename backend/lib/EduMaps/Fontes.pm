package EduMaps::Fontes;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(decode_json);

# ============================================================================
# CATÁLOGO PÚBLICO DAS FONTES (#428, AN-08)
# ============================================================================
#
# As bases por trás das análises públicas, com o que pode ir a público: nome,
# órgão, descrição, links oficiais, o ano/período do dado (calculado da
# própria tabela) e a última carga registrada em clean.import_metadata.
#
# O que NUNCA sai daqui (decisão do developer, 2026-11-15): caminhos internos
# dos arquivos, notas de engenharia e situação de licença não verificada ou
# pendente. Licença só aparece quando verificada; senão o texto aponta os
# termos do próprio órgão.
#
# Carga sem registro (a folha, carregada antes do import_metadata; o IDEB até
# a #913, quando o job INEPIdeb passou a registrar)
# aparece como "não registrada": nada é inventado para trás.

use EduMaps::Model::FolhaEquipe ();     # #1149: o texto dos cartões da folha
use EduMaps::Model::FolhaAcumulo ();
use EduMaps::Model::FolhaEfetivos ();

our @CATALOGO = (
  {
    id        => 'censo',
    nome      => 'Censo Escolar',
    orgao     => 'INEP',
    descricao => 'Escolas, matrículas, docentes, gestores e infraestrutura de todas as escolas de educação básica do país.',
    url       => 'https://www.gov.br/inep/pt-br/areas-de-atuacao/pesquisas-estatisticas-e-indicadores/censo-escolar',
    metodologia => 'https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar',
    tabelas   => [qw(clean.censo_escolas clean.censo_docentes clean.censo_matriculas clean.censo_matriculas_serie)],
    periodo_sql => 'SELECT max(nu_ano_censo)::text, max(nu_ano_censo)::text FROM clean.censo_escolas',
    # #539: ranking_atendimento = o ranking de redes na taxa de atendimento
    # da educação infantil (matrículas do Censo sobre a população por idade).
    # #624 (QV-01 da P6): as matrículas da folha por aluno (#619, #622)
    telas     => [qw(comparacao_redes perfil_escola ranking ranking_atendimento agrupamento busca base_analise financeiro mercado mapa_uf)],
  },
  {
    id        => 'ideb',
    nome      => 'IDEB e SAEB',
    orgao     => 'INEP',
    descricao => 'Índice de Desenvolvimento da Educação Básica e notas do SAEB por escola e etapa, nas edições bienais. O painel da escola decompõe o IDEB em aprendizado (a nota padronizada N) e fluxo (o indicador de rendimento P), IDEB = N × P; a série da rede usa N e P oficiais da rede (ideb-decomposto-v2, docs/analises/ideb-decomposto.md).',
    url       => 'https://www.gov.br/inep/pt-br/areas-de-atuacao/pesquisas-estatisticas-e-indicadores/ideb',
    metodologia => 'https://www.gov.br/inep/pt-br/areas-de-atuacao/pesquisas-estatisticas-e-indicadores/ideb/resultados',
    tabelas   => [qw(clean.ideb_notas_escolas clean.ideb_redes)],
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.ideb_notas_escolas',
    telas     => [qw(comparacao_redes perfil_escola ranking agrupamento base_analise mapa_uf)],
  },
  {
    id        => 'inse',
    nome      => 'Indicador de Nível Socioeconômico (INSE)',
    orgao     => 'INEP',
    descricao => 'Nível socioeconômico médio dos estudantes de cada escola, a partir dos questionários do SAEB.',
    url       => 'https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/indicadores-educacionais/nivel-socioeconomico',
    metodologia => 'https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/indicadores-educacionais/nivel-socioeconomico',
    tabelas   => [qw(clean.inse)],
    periodo_sql => 'SELECT max(nu_ano_saeb)::text, max(nu_ano_saeb)::text FROM clean.inse',
    # #624: o nível socioeconômico da folha por aluno
    telas     => [qw(perfil_escola ranking base_analise financeiro)],
  },
  {
    id        => 'siope',
    nome      => 'Folha de pagamento da educação (SIOPE)',
    orgao     => 'FNDE',
    descricao => 'Remuneração dos profissionais da educação declarada pelos municípios ao SIOPE. Cobertura parcial: só os municípios já carregados, listados abaixo com os anos.',
    url       => 'https://www.gov.br/fnde/pt-br/assuntos/sistemas/siope',
    metodologia => 'https://www.gov.br/fnde/pt-br/assuntos/sistemas/siope',
    tabelas   => [qw(clean.remuneracao_municipal)],
    # #947: da folha agregada (no produto, a folha tem 32,5 milhões de linhas)
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM analytics.mv_folha_mes',
    telas     => [qw(financeiro folha base_analise)],
  },
  {
    # #611 (QE-02 da P2): a receita do Fundeb do município, para o bloco "A
    # folha e o Fundeb" do painel da rede.
    id        => 'siconfi_fundeb',
    nome      => 'Receita do Fundeb dos municípios (SICONFI, DCA)',
    orgao     => 'Tesouro Nacional',
    descricao => 'Receita bruta realizada do Fundeb e da complementação da União, do balanço anual (DCA, Anexo I-C) que o município entrega ao Tesouro até 30 de abril do ano seguinte. Cobertura parcial: só os municípios já carregados.',
    url       => 'https://siconfi.tesouro.gov.br/',
    metodologia => 'https://apidatalake.tesouro.gov.br/docs/siconfi/',
    tabelas   => ['clean.siconfi_receita#fundeb'],
    periodo_sql => q{SELECT min(exercicio)::text, max(exercicio)::text FROM clean.siconfi_receita WHERE tipo_receita = 'fundeb'},
    telas     => [qw(financeiro)],
  },
  {
    id        => 'ibge_malha',
    nome      => 'Malha municipal',
    orgao     => 'IBGE',
    descricao => 'Limites e códigos dos municípios, usados nos mapas e nos recortes por município.',
    url       => 'https://www.ibge.gov.br/geociencias/organizacao-do-territorio/malhas-territoriais.html',
    metodologia => 'https://www.ibge.gov.br/geociencias/organizacao-do-territorio/malhas-territoriais.html',
    tabelas   => [qw(clean.municipios_sp)],
    periodo   => ['2024', '2024'],
    telas     => [qw(comparacao_redes agrupamento busca mapa_uf)],
  },
  {
    id        => 'ibge_populacao',
    nome      => 'Estimativa da população dos municípios',
    orgao     => 'IBGE',
    descricao => 'População estimada de cada município, usada para o porte do município no ranking de redes.',
    url       => 'https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html',
    metodologia => 'https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html',
    tabelas   => [qw(clean.populacao_municipal)],
    # A tabela não guarda o ano; a carga é a estimativa de 2025
    # (data_pipeline/deploy/raw_populacao.sql, pop_2025_mun.csv).
    periodo   => ['2025', '2025'],
    telas     => [qw(ranking ranking_atendimento base_analise)],
  },
  # #533 (QP-01 da P2): a população por idade do Censo 2022, base da taxa
  # de atendimento da creche e da pré-escola (job IBGEPopulacaoIdade).
  {
    id        => 'ibge_populacao_idade',
    nome      => 'População por idade (Censo Demográfico)',
    orgao     => 'IBGE',
    descricao => 'Crianças e jovens de cada idade por município, contados no Censo Demográfico, '
      . 'usados na taxa bruta de matrícula da creche (0 a 3 anos) e da pré-escola (4 e 5 anos).',
    url       => 'https://sidra.ibge.gov.br/tabela/9514',
    metodologia => 'https://www.ibge.gov.br/estatisticas/sociais/trabalho/22827-censo-demografico-2022.html',
    tabelas   => [qw(clean.populacao_idade)],
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.populacao_idade',
    telas     => [qw(comparacao_redes ranking_atendimento base_analise)],
  },
  # #801 (DU-05 da P2/P6): os nascidos vivos do SINASC por município, ano e
  # mês (só a contagem; o microdado é apagado no serviço analítico), para as
  # crianças da idade da creche e da pré-escola em cada edição do Censo.
  {
    id        => 'sinasc',
    nome      => 'Nascidos vivos (SINASC)',
    orgao     => 'Ministério da Saúde (DATASUS)',
    descricao => 'Nascidos vivos por município de residência da mãe e mês de nascimento, usados para contar as crianças '
      . 'da idade da creche e da pré-escola em cada edição do Censo Escolar (a idade em 31 de março). O EduMaps guarda só '
      . 'a contagem; o nascido vivo não é o morador de hoje.',
    url       => 'https://datasus.saude.gov.br/nascidos-vivos-desde-1994',
    metodologia => 'ftp://ftp.datasus.gov.br/dissemin/publicos/SINASC/1996_/Doc/Estrutura_SINASC_para_CD.pdf',
    tabelas   => [qw(clean.sinasc_nascidos)],
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.sinasc_nascidos',
    telas     => [qw(matriculas_rede mercado comparacao_redes painel_escola mapa_uf)],   # #807 mercado; #808 comparação; #809 escola
  },
  {
    # #429 (AN-10 da P3): a população por setor censitário, para o mercado
    # em volta da escola (crianças por faixa de idade e renda do responsável)
    id        => 'ibge_setores',
    nome      => 'Censo Demográfico 2022 por setor censitário',
    orgao     => 'IBGE',
    descricao => 'Moradores por faixa de idade e renda do responsável pelo domicílio em cada setor censitário, com a malha dos setores. '
      . 'Setores com poucos moradores têm células suprimidas pelo IBGE (ficam sem o dado, não com zero).',
    url       => 'https://www.ibge.gov.br/estatisticas/sociais/populacao/22827-censo-demografico-2022.html',
    metodologia => 'https://www.ibge.gov.br/estatisticas/sociais/populacao/22827-censo-demografico-2022.html',
    tabelas   => [qw(clean.censo2022_setor clean.malha_setor_censitario)],
    periodo   => ['2022', '2022'],
    telas     => [qw(mercado contexto_ideb base_analise)],   # #696
  },
  # #932 (rodada OS): as associações do entorno, do CNPJ aberto da Receita
  # (o Mapa das OSCs proíbe o uso comercial), localizadas pelo CNEFE 2022.
  {
    id        => 'receita_associacoes',
    nome      => 'Associações de cultura, esporte e educação (CNPJ da Receita Federal)',
    orgao     => 'Receita Federal e IBGE',
    descricao => 'Associações e fundações privadas ativas com atividade (CNAE) de cultura e arte, esporte ou educação, sem as associações das próprias escolas (UEx do PDDE), pela lista curada associacoes-v1. '
      . 'A localização vem do Cadastro Nacional de Endereços (CNEFE 2022, IBGE): o ponto do endereço ou, sem ele, o centro do CEP. '
      . 'Só o dado institucional (sem telefone, e-mail, sócios nem endereço completo). A área vem da atividade declarada à Receita, que a entidade nem sempre atualiza: é um ponto de partida, não uma indicação.',
    url       => 'https://www.gov.br/receitafederal/pt-br/assuntos/orientacao-tributaria/cadastros/consultas/dados-publicos-cnpj',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/associacoes-entorno.md',
    tabelas   => [qw(clean.associacoes clean.receita_municipio)],
    telas     => [qw(painel_escola)],
  },
  # #462 (RX-01): os seis índices calculados pelo EduMaps a partir do Censo.
  # Não é base de terceiros: a versão e o histórico vêm do registro em
  # EduMaps::Model::Rank::School, e a "carga" é a última materialização.
  {
    id        => 'indices_edumaps',
    nome      => 'Índices do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Seis índices de 0 a 10 por escola, calculados pelo EduMaps a partir do Censo Escolar: '
      . 'infraestrutura, capacidade de atendimento, capacitação docente, diversidade discente, '
      . 'capacidade gestora e sustentabilidade. Cada um é uma média ponderada de itens do Censo; '
      . 'item sem resposta conta como ausente. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/rankings.md#o-que-cada-%C3%ADndice-mede',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/ivet.md#22-sistema-b--cleanmv_escolas_scores-mv--can%C3%B4nico',
    tabelas   => [],
    periodo_sql => 'SELECT max(nu_ano_censo)::text, max(nu_ano_censo)::text FROM clean.mv_escolas_scores',
    carga_sql => q{SELECT to_char(max(data_atualizacao) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.mv_escolas_scores},
    telas     => [qw(ranking perfil_escola agrupamento)],
    versao_de => 'indices',
  },
  # #489 (RK-02): o IVET, índice próprio de vulnerabilidade de acesso. A
  # versão e o histórico vêm de EduMaps::Model::Ivet::Versao (espelho do
  # `ivet_versao()` do pacote R); a "carga" é o último cálculo do painel.
  {
    id        => 'ivet_edumaps',
    nome      => 'IVET do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Índice de vulnerabilidade de acesso de 0 a 1 por escola (maior = mais barreira), '
      . 'calculado pelo EduMaps como a média de sete blocos: a própria escola, o entorno socioeconômico, '
      . 'o acesso, a saúde, a segurança, o meio ambiente e os recursos do município. '
      . 'Só vira número quando a região tem os blocos de acesso, saúde e segurança; '
      . 'bloco sem dado fica fora da média. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/gestor/ivet.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/ivet.md',
    tabelas   => [],
    periodo_sql => 'SELECT min(nu_ano_censo)::text, max(nu_ano_censo)::text FROM analytics.ivet_escola',
    carga_sql => q{SELECT to_char(max(calculado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM analytics.ivet_escola},
    telas     => [qw(painel_escola)],
    versao_de => 'ivet',
  },
  # #696 (épico #689): o contexto do IDEB, método próprio a partir do TGI de
  # Iago Epifânio (FFLCH-USP, 2025). A versão e o histórico vêm de
  # EduMaps::Model::ContextoIdeb; a "carga" é o último cálculo entre as redes.
  {
    id        => 'contexto_ideb_edumaps',
    nome      => 'Contexto do IDEB do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'O quanto o IDEB das escolas de uma rede municipal acompanha o território (o setor censitário de cada escola), '
      . 'o perfil dos alunos e a gestão e a estrutura, medido dentro da rede (Spearman, com intervalo de 95% por bootstrap). '
      . 'Generaliza para qualquer rede o trabalho de Iago Epifânio, "Mapeamento multidimensional das condições territoriais, '
      . 'institucionais e socioeconômicas das notas do IDEB da rede municipal de São José dos Campos – SP" (TGI, FFLCH-USP, 2025). '
      . 'Associação não é causa. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/contexto-do-ideb.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/contexto-do-ideb.md',
    tabelas   => [],
    periodo_sql => 'SELECT min(edicao_ideb)::text, max(edicao_ideb)::text FROM analytics.contexto_ideb_redes',
    carga_sql => q{SELECT to_char(max(computado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM analytics.contexto_ideb_redes},
    telas     => [qw(contexto_ideb base_analise)],
    versao_de => 'contexto',
  },
  # #771 (DR-02): o dinheiro da educação (épico #712). As fontes de terceiros
  # e os métodos próprios das telas do dinheiro, para citar.
  {
    id        => 'cgu_transferencias',
    nome      => 'Transferências da União aos municípios (Portal da Transparência)',
    orgao     => 'CGU',
    descricao => 'Os repasses federais da função Educação a cada município, por programa e mês (PNAE, PDDE, PNATE, complementação da União ao Fundeb, Proinfância e outros), com o nome oficial da ação orçamentária. '
      . 'Ano sem registro de um programa que aparece antes e depois é marcado "sem registro", nunca R$ 0.',
    url       => 'https://portaldatransparencia.gov.br/download-de-dados/transferencias',
    metodologia => 'https://portaldatransparencia.gov.br/pagina-interna/603399-download-de-dados-transferencias',
    # #1068: a tabela da carga, para a licença e os arquivos (antes, [], e só a data)
    tabelas   => ['clean.transferencia_educ'],
    # #1072: o ano de cada arquivo, do nome do ZIP (AAAAMM_Transferencias.zip)
    ano_do_arquivo => qr{/(\d{4})\d{2}_Transferencias\.zip$},
    periodo_sql => q{SELECT min(extract(year FROM data_inicio))::int::text, max(extract(year FROM data_inicio))::int::text FROM clean.transferencia_educ},
    carga_sql => q{SELECT max(dt_snapshot)::text FROM clean.transferencia_educ},
    telas     => [qw(dinheiro_municipio dinheiro_rede comparacao_redes base_analise)],
  },
  {
    id        => 'pdde_info',
    nome      => 'PDDE Info: o PDDE por escola',
    orgao     => 'FNDE',
    descricao => 'O repasse do PDDE a cada escola e a sua UEx (o par oficial INEP ↔ CNPJ), a situação da UEx por programa e exercício (adimplente, inadimplente, suspensão) e o texto da prestação de contas, '
      . 'que diz se a pendência é da escola (UEx) ou da rede (EEx/EM).',
    url       => 'https://www.fnde.gov.br/pddeinfo/',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/pdde-info-conferencia.md',
    tabelas   => [qw(clean.pdde_fnde_repasse clean.pdde_fnde_prestacao)],
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.pdde_fnde_repasse',
    telas     => [qw(dinheiro_escola dinheiro_rede dinheiro_municipio base_analise mapa_uf)],
  },
  {
    id        => 'normas_pdde',
    nome      => 'As normas do PDDE',
    orgao     => 'FNDE',
    descricao => 'O texto das resoluções do Conselho Deliberativo do FNDE que regem o PDDE e as ações integradas, lido dos PDFs oficiais e recortado por artigo, parágrafo, inciso e alínea. '
      . 'O acervo é curado: cada norma tem a URL oficial, o que altera e revoga, as destinações do PDDE que rege e os exercícios. A norma revogada fica no acervo, marcada.',
    url       => 'https://www.gov.br/mec/pt-br/pdde/legislacao',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/normas-pdde.md',
    tabelas   => [qw(clean.norma clean.norma_trecho clean.norma_destinacao)],
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.norma',
    telas     => [],
  },
  {
    id        => 'siconfi_execucao',
    nome      => 'Execução do orçamento da educação (SICONFI: RREO Anexo 02 e DCA)',
    orgao     => 'Tesouro Nacional',
    descricao => 'A dotação, o empenhado, o liquidado e o pago da função Educação por subfunção, que o ente declara ao Tesouro: o RREO bimestral e, no exercício fechado, o pago do balanço anual (DCA). '
      . 'É a execução declarada, não a auditoria.',
    url       => 'https://siconfi.tesouro.gov.br/',
    metodologia => 'https://apidatalake.tesouro.gov.br/docs/siconfi/',
    tabelas   => [qw(clean.siconfi_execucao_educacao)],
    periodo_sql => 'SELECT min(exercicio)::text, max(exercicio)::text FROM clean.siconfi_execucao_educacao',
    telas     => [qw(dinheiro_municipio dinheiro_rede base_analise)],
  },
  {
    id        => 'siconfi_minimos',
    nome      => 'Mínimos legais da educação (SICONFI: RREO Anexo 14)',
    orgao     => 'Tesouro Nacional',
    descricao => 'O percentual aplicado em manutenção e desenvolvimento do ensino (MDE, mínimo de 25%), o Fundeb na remuneração dos profissionais (70%) e a complementação VAAT (50% na educação infantil, 15% em capital), '
      . 'como o ente declarou no demonstrativo simplificado do RREO. Não é a verificação legal; vale o julgamento do tribunal de contas.',
    url       => 'https://siconfi.tesouro.gov.br/',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/minimos-fontes.md',
    tabelas   => [qw(clean.siconfi_minimos_educacao)],
    periodo_sql => q{SELECT min(exercicio)::text, max(exercicio)::text FROM clean.siconfi_minimos_educacao WHERE pct_aplicado IS NOT NULL},
    telas     => [qw(dinheiro_municipio dinheiro_rede base_analise)],
  },
  {
    id        => 'ibge_amazonia_legal',
    nome      => 'Municípios da Amazônia Legal',
    orgao     => 'IBGE',
    descricao => 'A lista oficial dos municípios da Amazônia Legal, para o selo e o quadro dentro × fora no repasse federal por aluno.',
    url       => 'https://www.ibge.gov.br/geociencias/cartas-e-mapas/mapas-regionais/15819-amazonia-legal.html',
    metodologia => 'https://www.ibge.gov.br/geociencias/cartas-e-mapas/mapas-regionais/15819-amazonia-legal.html',
    tabelas   => [qw(clean.amazonia_legal)],
    periodo_sql => 'SELECT min(edicao)::text, max(edicao)::text FROM clean.amazonia_legal',
    telas     => [qw(comparacao_redes dinheiro_municipio base_analise)],
  },
  {
    id        => 'metodo_uex_escola',
    nome      => 'Ligação UEx → escola do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Como o PDDE pago a cada UEx (CNPJ) chega à escola: a confirmação do gestor, depois o par oficial do FNDE (PDDE Info) e, por fim, o nome no município, com a confiança. '
      . 'A conferência mede a precisão da ligação pelo nome contra a do FNDE. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/uex-escola.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/pdde-info-conferencia.md',
    rotulo_url => 'O método',
    rotulo_metodologia => 'A conferência com o FNDE',
    tabelas   => [],
    periodo_sql => q{SELECT min(left(ano_mes, 4)), max(left(ano_mes, 4)) FROM analytics.pdde_escola_mes},
    carga_sql => q{SELECT to_char(max(calculado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.uex_escola_sugestao},
    telas     => [qw(dinheiro_escola dinheiro_rede dinheiro_municipio)],
    versao_de => 'uex_escola',
  },
  {
    id        => 'metodo_execucao',
    nome      => 'Alertas da execução do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'A regra dos alertas sobre a execução declarada ao Tesouro: execução baixa e execução nula, só no exercício fechado. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/dinheiro-da-educacao.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/minimos-fontes.md',
    rotulo_url => 'Como ler',
    rotulo_metodologia => 'As fontes da execução e dos mínimos',
    tabelas   => [],
    # a regra é aplicada na consulta, sobre a última carga do SICONFI
    periodo_sql => q{SELECT min(exercicio)::text, max(exercicio)::text FROM clean.siconfi_execucao_educacao},
    carga_sql => q{SELECT to_char(max(COALESCE(retrieved_at, import_timestamp)) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.siconfi_execucao_educacao' AND COALESCE(ultimo_status, 'ok') = 'ok'},
    telas     => [qw(dinheiro_municipio dinheiro_rede base_analise)],
    versao_de => 'execucao',
  },
  {
    id        => 'metodo_minimos',
    nome      => 'Marca dos mínimos legais do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Como o declarado no RREO Anexo 14 é lido contra o mínimo legal: "cumpre", "na margem" (até 1 ponto acima), "abaixo" e "não declarado". Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/dinheiro-da-educacao.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/minimos-fontes.md',
    rotulo_url => 'Como ler',
    rotulo_metodologia => 'As fontes dos mínimos',
    tabelas   => [],
    # a regra é aplicada na consulta, sobre a última carga do SICONFI
    periodo_sql => q{SELECT min(exercicio)::text, max(exercicio)::text FROM clean.siconfi_minimos_educacao WHERE pct_aplicado IS NOT NULL},
    carga_sql => q{SELECT to_char(max(COALESCE(retrieved_at, import_timestamp)) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.siconfi_minimos_educacao' AND COALESCE(ultimo_status, 'ok') = 'ok'},
    telas     => [qw(dinheiro_municipio dinheiro_rede base_analise)],
    versao_de => 'minimos',
  },
  {
    id        => 'metodo_pdde_retido',
    nome      => 'PDDE devido e pago por dono da pendência, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Como o PDDE devido e o pago a cada escola municipal (PDDE Info) são somados pelo dono da pendência de prestação de contas: sem pendência, só da escola (UEx) e da prefeitura (EEx/EM), com a pendência, o devido e o pago do exercício escolhido (o mais recente, por padrão). '
      . 'O FNDE não publica o motivo de cada retenção: a coincidência não é causa. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/dinheiro-da-educacao.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/pdde-info-conferencia.md',
    rotulo_url => 'Como ler',
    rotulo_metodologia => 'A conferência com o FNDE',
    tabelas   => [],
    # a regra é aplicada na consulta, sobre a última carga do PDDE Info
    periodo_sql => 'SELECT min(ano)::text, max(ano)::text FROM clean.pdde_fnde_repasse',
    carga_sql => q{SELECT to_char(max(import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.pdde_fnde_repasse'},
    telas     => [qw(dinheiro_municipio dinheiro_rede)],
    versao_de => 'retido',
  },
  {
    id        => 'metodo_mapa_uf',
    nome      => 'O mapa da UF, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Como os municípios da UF são classificados no mapa: as variações (as crianças da idade, a matrícula, o "além da geração") em escala divergente com quebras fixas em torno de zero, o IDEB da rede em quintis das redes da UF, o PDDE retido pela parte do devido sem pagamento e o magistério efetivo da rede municipal (método efetivos-v1) em classes fixas pela referência do PNE (30, 50, 70 e 90%). A rede estadual tem o IDEB (com o ensino médio) e a matrícula. '
      . 'A concentração compara a parte dos municípios de cada região geográfica intermediária do IBGE na classe crítica com a parte da UF. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/mapa-da-uf.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/mapa-uf.md',
    rotulo_url => 'Como ler',
    rotulo_metodologia => 'O método do mapa',
    tabelas   => [],
    periodo_sql => q{SELECT min(nu_ano_censo)::text, max(nu_ano_censo)::text FROM clean.censo_matriculas_serie},
    carga_sql => q{SELECT to_char(max(import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.censo_matriculas_serie'},
    telas     => [qw(mapa_uf)],
    versao_de => 'mapa_uf',
  },
  {
    id        => 'metodo_ideb_inse',
    nome      => 'O IDEB contra o esperado pelo INSE, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'A reta de mínimos quadrados do IDEB médio das redes da UF (municipais ou estaduais) contra o INSE médio das mesmas escolas, por etapa. O resíduo, em pontos do IDEB, diz quanto a rede está acima ou abaixo do que o nível socioeconômico dos alunos sugere. '
      . 'Não é efeito da gestão: o INSE é um controle só. A tela mostra o n e o R² da reta. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/mapa-da-uf.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/mapa-uf.md',
    rotulo_url => 'Como ler',
    rotulo_metodologia => 'O método (a seção do IDEB contra o INSE)',
    tabelas   => [],
    periodo_sql => q{SELECT min(ano)::text, max(ano)::text FROM clean.ideb_notas_escolas},
    carga_sql => q{SELECT to_char(max(import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.inse'},
    telas     => [qw(mapa_uf)],
    versao_de => 'ideb_inse',
  },
  {
    # #839 (épico #837): o que as normas do PDDE dizem sobre a ação
    id        => 'metodo_diretrizes',
    nome      => 'O que as normas do PDDE dizem sobre a ação, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Para uma ação paga com o PDDE, a busca nos trechos das normas da destinação e do exercício (as resoluções do FNDE do acervo) e a resposta de um modelo de linguagem em três estados: há base, há vedação ou não encontrei, sempre com o trecho citado. '
      . 'As vedações das normas da ação vão todas ao modelo, e a base que cita uma vedação vira vedação. Sem o Painel liberar, só o modelo local responde, e a descrição da ação não sai do servidor. '
      . 'Não é parecer jurídico: é um apontamento para conferir no texto da norma. A taxa de acerto está no relatório de avaliação. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/diretrizes.md',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/diretrizes-avaliacao-v3.md',
    rotulo_url => 'O método',
    rotulo_metodologia => 'A avaliação (a taxa de acerto)',
    tabelas   => [],
    periodo_sql => q{SELECT min(vigencia_de)::text, max(vigencia_de)::text FROM clean.norma},
    carga_sql => q{SELECT to_char(max(lida_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.norma},
    telas     => [],
    versao_de => 'diretrizes',
  },
  {
    # #855 (épico #854): o assessor do gestor, as regras sobre o perfil da escola
    id        => 'metodo_assessor',
    nome      => 'O assessor do gestor: os apontes sobre o perfil da escola, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => 'Regras que leem o perfil da escola (o PDDE recebido e registrado no plano, o custeio e o capital do plano contra o recebido, as necessidades de manutenção, a prestação de contas e a pendência no FNDE) e apontam o que merece atenção, com o dado e o ano que dispararam cada aponte. '
      . 'Sem modelo de linguagem e sem nota composta. O aponte aponta, não prescreve: quem escolhe é o gestor, e o aponte não é fundamento de despesa na prestação de contas. '
      . 'Nos apontes de dinheiro do PDDE, mostra o que a norma permite: os trechos de base das resoluções das destinações recebidas (a própria da destinação ou, sem ela, a regra geral), nunca um trecho de vedação. Nos apontes de pendência e de prazo, mostra o que a norma prevê: os trechos de consequência (a notificação, a suspensão do repasse, a devolução), marcados à mão no manifesto. Aponta também os programas do PDDE a que a escola pode aderir, pelos critérios de elegibilidade curados das normas (elegibilidade-v3, docs/analises/elegibilidade.md); a adesão da rede às políticas que os programas exigem é a que a própria rede informa, e sem ela o critério fica "depende"; a prioridade de quem recebe primeiro não é avaliada. Avisa a janela de adesão aberta a um programa compatível, quando a rede ou a administração a informam com o aviso oficial: não há calendário oficial estruturado, e sem janela informada nada é dito. Aponta ainda a educação especial sem o material pedagógico ou a sala de AEE no Censo. '
      . 'Os apontes são privados da escola; este cartão publica as regras e os limiares. Para citar, use a versão abaixo.',
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/assessor.md',
    rotulo_url => 'As regras',
    tabelas   => [],
    telas     => [],
    versao_de => 'assessor',
  },
  {
    # #1149 (rodada FM, FM-01): os métodos da folha do SIOPE, com o texto das
    # telas (D-FM-1: o $COMO e o $AVISO de cada modelo)
    id        => 'metodo_equipe',
    nome      => 'A equipe da escola na folha, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => "$EduMaps::Model::FolhaEquipe::COMO $EduMaps::Model::FolhaEquipe::AVISO Em público, só contagens; os nomes ficam nas contas da escola e da rede. Para citar, use a versão abaixo.",
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/gestor/equipe-da-escola.md',
    rotulo_url => 'Como ler',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/folha-metodos.md',
    rotulo_metodologia => 'O método',
    tabelas   => [],
    periodo_sql => q{SELECT min(ano)::text, max(ano)::text FROM analytics.folha_equipe_escola},
    telas     => [qw(folha base_analise)],
    versao_de => 'equipe',
  },
  {
    id        => 'metodo_acumulo',
    nome      => 'O indício de acúmulo por rede, do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => "$EduMaps::Model::FolhaAcumulo::COMO $EduMaps::Model::FolhaAcumulo::AVISO Para citar, use a versão abaixo.",
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/rede/indicio-de-acumulo.md',
    rotulo_url => 'Como ler',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/folha-metodos.md',
    rotulo_metodologia => 'O método',
    tabelas   => [],
    periodo_sql => q{SELECT min(ano)::text, max(ano)::text FROM analytics.folha_acumulo_rede},
    telas     => [qw(comparacao_redes)],
    versao_de => 'acumulo',
  },
  {
    id        => 'metodo_efetivos',
    nome      => 'Os efetivos da rede pela folha (estratégia 18.1 do PNE), do EduMaps',
    orgao     => 'EduMaps',
    proprio   => 1,
    descricao => "$EduMaps::Model::FolhaEfetivos::COMO $EduMaps::Model::FolhaEfetivos::AVISO Para citar, use a versão abaixo.",
    url       => 'https://github.com/marcoarthur/edumaps/blob/main/docs/ajuda/comunidade/comparar-redes.md',
    rotulo_url => 'Como ler',
    metodologia => 'https://github.com/marcoarthur/edumaps/blob/main/docs/analises/folha-metodos.md',
    rotulo_metodologia => 'O método',
    tabelas   => [],
    periodo_sql => q{SELECT min(ano)::text, max(ano)::text FROM analytics.folha_efetivos_rede},
    telas     => [qw(comparacao_redes mapa_uf base_analise)],
    versao_de => 'efetivos',
  },
);

# Versão e histórico de uma base própria: `indices` (#462) ou `ivet` (#489).
sub versao_propria ($class, $de) {
  # #771 (DR-02): os métodos do dinheiro da educação, com o histórico no próprio modelo
  my %modelo = (execucao => 'ExecucaoEducacao', minimos => 'MinimosEducacao', uex_escola => 'UexEscola', retido => 'PddePrestacao', mapa_uf => 'MapaUf', ideb_inse => 'IdebInse', diretrizes => 'Diretrizes::Versao', assessor => 'Assessor::Versao',
               equipe => 'FolhaEquipe', acumulo => 'FolhaAcumulo', efetivos => 'FolhaEfetivos');   # #1149
  if (my $m = $modelo{ $de // '' }) {
    my $pkg = "EduMaps::Model::$m";
    eval "require $pkg; 1" or die $@;
    no strict 'refs';
    my @hist = @{"${pkg}::HISTORICO"};
    return { versao => $hist[0]{versao}, data => $hist[0]{data}, historico => [ map { +{ %$_ } } @hist ] };
  }
  return $class->ivet_versao if ($de // '') eq 'ivet';
  return $class->contexto_versao if ($de // '') eq 'contexto';   # #696
  return $class->indices_versao;
}

# Versão e histórico do contexto do IDEB (#696).
sub contexto_versao ($class) {
  require EduMaps::Model::ContextoIdeb;
  no warnings 'once';
  my @hist = @EduMaps::Model::ContextoIdeb::HISTORICO;
  return { versao => $EduMaps::Model::ContextoIdeb::VERSAO, data => $hist[0]{data}, historico => [ map { +{ %$_ } } @hist ] };
}

# Versão e histórico do IVET (#489).
sub ivet_versao ($class) {
  require EduMaps::Model::Ivet::Versao;
  no warnings 'once';
  my @hist = @EduMaps::Model::Ivet::Versao::HISTORICO;
  return {
    versao    => $EduMaps::Model::Ivet::Versao::VERSAO,
    data      => $hist[0]{data},
    historico => [ map { +{ %$_ } } @hist ],
  };
}

# Versão e histórico dos índices próprios (#462). `require` aqui, e não `use`
# no topo: o Model::Rank::School já usa este módulo.
sub indices_versao ($class) {
  require EduMaps::Model::Rank::School;
  no warnings 'once';
  return {
    versao    => $EduMaps::Model::Rank::School::INDICES_VERSAO,
    data      => $EduMaps::Model::Rank::School::INDICES_HISTORICO[0]{data},
    historico => [ map { +{ %$_ } } @EduMaps::Model::Rank::School::INDICES_HISTORICO ],
  };
}

# Licença que pode ir a público: preenchida e sem marca de pendência.
sub licenca_publica ($texto) {
  return undef unless defined $texto && length $texto && $texto ne '-';
  return undef if $texto =~ /n[ãa]o verificad|pendente|decis[ãa]o|exige/i;
  return $texto;
}

# Arquivos do manifesto sem o caminho interno: url, sha256, bytes, data.
# #1072 (MD-02): os anos dos arquivos listados (pelo padrão do nome) e os anos
# do período que não têm arquivo registrado (carga anterior ao manifesto
# acumulado, #1068). Sem padrão, ou sem arquivo com ano, nada.
sub anos_dos_arquivos ($arquivos, $padrao, $ini, $fim) {
  return () unless $padrao && @$arquivos;
  my %anos = map { ($_->{url} // '') =~ $padrao ? ($1 => 1) : () } @$arquivos;
  return () unless %anos;
  my @com = sort { $a <=> $b } map { 0 + $_ } keys %anos;
  my @sem = (defined $ini && defined $fim && $ini =~ /^\d{4}$/ && $fim =~ /^\d{4}$/)
    ? grep { !$anos{$_} } $ini .. $fim : ();
  return (anos_arquivos => \@com, anos_sem_arquivo => \@sem);
}

sub arquivos_publicos ($manifesto) {
  return [] unless defined $manifesto;
  my $lista = ref $manifesto ? $manifesto : eval { decode_json($manifesto) };
  return [] unless ref $lista eq 'ARRAY';
  # #1166: o mesmo arquivo (URL e conteúdo) listado duas vezes no manifesto
  # aparece uma vez só
  my %visto;
  return [
    map { +{ url => $_->{url}, sha256 => $_->{sha256}, bytes => $_->{bytes}, baixado_em => $_->{baixado_em} } }
    grep { !$visto{ join "\0", $_->{url} // '', $_->{sha256} }++ }
    grep { ref $_ eq 'HASH' && $_->{sha256} } @$lista
  ];
}

# Resolve o catálogo contra o banco. `$dbh` = DBI handle.
# Com $so (hashref de ids), resolve só essas bases (#575: `versao` pedia o
# catálogo inteiro, com a cobertura da folha de todos os municípios, para
# saber o período da população: 6 s em cada `anos` da base de análise).
sub resolver ($class, $dbh, $so = undef) {
  my @out;
  for my $f (@CATALOGO) {
    next if $so && !$so->{ $f->{id} };
    my ($ini, $fim) = @{ $f->{periodo} // [] };
    if ($f->{periodo_sql}) {
      ($ini, $fim) = eval { $dbh->selectrow_array($f->{periodo_sql}) };
    }

    # Carga mais recente entre as tabelas da base que tenham registro.
    my $carga;
    for my $tabela (@{ $f->{tabelas} }) {
      my $row = eval {
        $dbh->selectrow_hashref(q{
          SELECT table_name,
                 to_char(COALESCE(retrieved_at, import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS data,
                 COALESCE(retrieved_at, import_timestamp) AS ts,
                 source_license, raw_manifest::text AS manifesto, ultimo_status
            FROM clean.import_metadata
           WHERE table_name = ? AND COALESCE(ultimo_status, 'ok') = 'ok'
        }, undef, $tabela);
      };
      next unless $row;
      $carga = $row if !$carga || ($row->{ts} // '') gt ($carga->{ts} // '');
    }

    # Base própria (#462): a data da última materialização, sem arquivos.
    if (!$carga && $f->{carga_sql}) {
      my ($data) = eval { $dbh->selectrow_array($f->{carga_sql}) };
      $carga = { data => $data } if $data;
    }

    push @out, {
      (map { $_ => $f->{$_} } qw(id nome orgao descricao url metodologia telas)),
      (map { exists $f->{$_} ? ($_ => $f->{$_}) : () } qw(rotulo_url rotulo_metodologia)),   # #771
      ($f->{proprio} ? (proprio => \1, %{ $class->versao_propria($f->{versao_de}) }) : ()),
      periodo => {
        inicio => $ini,
        fim    => $fim,
        texto  => !defined $fim ? undef : (defined $ini && $ini ne $fim ? "$ini–$fim" : "$fim"),
      },
      carga => $carga ? do {
        my $arq = arquivos_publicos($carga->{manifesto});
        +{ data => $carga->{data}, arquivos => $arq,
           anos_dos_arquivos($arq, $f->{ano_do_arquivo}, $ini, $fim) };   # #1072
      } : undef,
      licenca => $carga ? licenca_publica($carga->{source_license}) : undef,
      # #512 (QZ-01): a folha do SIOPE cobre poucos municípios; a lista,
      # com os anos, os meses e as escolas de cada um, fica no cartão.
      ($f->{id} eq 'siope' ? (cobertura => do {
        require EduMaps::BaseAnalise;
        EduMaps::BaseAnalise->cobertura_siope($dbh);
      }) : ()),
    };
  }
  return \@out;
}

# Versão dos dados de algumas bases, para guardar junto de um resultado
# (ex.: execução do agrupamento): { censo => {periodo, carga}, ... }.
sub versao ($class, $dbh, @ids) {
  my %quer = map { $_ => 1 } @ids;
  return {
    map { $_->{id} => { periodo => $_->{periodo}{texto}, carga => $_->{carga} ? $_->{carga}{data} : undef } }
    grep { $quer{ $_->{id} } } @{ $class->resolver($dbh, \%quer) }
  };
}

1;
