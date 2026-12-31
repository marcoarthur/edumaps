package EduMaps::BaseAnalise;
use Mojo::Base -strict, -signatures;
use utf8;
use Carp qw(croak);
use Mojo::JSON ();
use EduMaps::Fontes;
use EduMaps::Model::Rank::School ();
use EduMaps::Porte;
require EduMaps::Model::ContextoIdeb;
use EduMaps::Regiao;

# ============================================================================
# BASE DE ANÁLISE (#439, RV-02)
# ============================================================================
#
# Exportação pública de uma base com vários indicadores por escola, para a
# pesquisa (P4) e o jornalismo de dados (P6): uma linha por escola em
# funcionamento, num recorte de uma UF (decisão do developer, 2026-11-16: a
# exportação é pública e limitada a uma UF; o Brasil inteiro, as séries e o
# acesso programático ficam para a assinatura de dados/API).
#
# Lê as tabelas de origem, e não clean.school_indicators: aquela tabela é
# esvaziada e refeita a cada agrupamento (TRUNCATE no job) e o IDEB dela é a
# média entre etapas do ano do último agrupamento.
#
# Cada coluna tem descrição e fonte, para o dicionário que acompanha o CSV.

my %REDE_SQL = (
  municipal => [3], estadual => [2], federal => [1], privada => [4], publica => [1, 2, 3],
);
our @REDES = (
  { id => 'publica',   label => 'Pública (federal, estadual e municipal)' },
  { id => 'municipal', label => 'Municipal' },
  { id => 'estadual',  label => 'Estadual' },
  { id => 'federal',   label => 'Federal' },
  { id => 'privada',   label => 'Privada' },
);

our @UFS = qw(AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO);

# Etapas do IDEB/SAEB, com o sufixo das colunas.
my @ETAPAS = (
  [ai => 'fundamental_i',  'anos iniciais do fundamental'],
  [af => 'fundamental_ii', 'anos finais do fundamental'],
  [em => 'ensino_medio',   'ensino médio'],
);
my @MEDIDAS_IDEB = (
  [ideb            => 'ideb_observado',  'IDEB observado'],
  [nota_matematica => 'nota_matematica', 'Nota do SAEB em Matemática'],
  [nota_portugues  => 'nota_portugues',  'Nota do SAEB em Língua Portuguesa'],
  [nota_media      => 'nota_media',      'Nota média padronizada do SAEB (Matemática e Português)'],
  [aprovacao       => 'aprovacao_si_4',  'Taxa de aprovação da etapa (em %)'],
  [rendimento      => 'indicador_rendimento', 'Indicador de rendimento do IDEB (P, de 0 a 1; IDEB = nota_media × rendimento, #881)'],
);

# Infraestrutura: as 11 colunas do conjunto pronto do agrupamento e, ao lado
# de água, energia e esgoto, se a escola não tem o serviço (#452, VJ-01):
# "rede pública = 0" não quer dizer "sem" (pode ser poço, gerador, fossa).
my @INFRA = (
  [in_agua_potavel            => 'Tem água potável (1 = sim, 0 = não). 0 não quer dizer sem água: veja in_agua_inexistente'],
  [in_agua_inexistente        => 'Não tem abastecimento de água (1 = não tem, 0 = tem)'],
  [in_energia_rede_publica    => 'Energia da rede pública (1 = sim, 0 = não). 0 não quer dizer sem energia (pode ser gerador ou fonte renovável): veja in_energia_inexistente'],
  [in_energia_inexistente     => 'Não tem energia elétrica (1 = não tem, 0 = tem)'],
  [in_esgoto_rede_publica     => 'Esgoto na rede pública (1 = sim, 0 = não). 0 não quer dizer sem esgoto (pode ser fossa): veja in_esgoto_inexistente'],
  [in_esgoto_inexistente      => 'Não tem esgotamento sanitário (1 = não tem, 0 = tem)'],
  [in_lixo_servico_coleta     => 'Coleta de lixo pelo serviço público (1 = sim, 0 = não)'],
  [in_banheiro                => 'Tem banheiro (1 = sim, 0 = não)'],
  [in_biblioteca              => 'Tem biblioteca (1 = sim, 0 = não)'],
  [in_laboratorio_ciencias    => 'Tem laboratório de ciências (1 = sim, 0 = não)'],
  [in_laboratorio_informatica => 'Tem laboratório de informática (1 = sim, 0 = não)'],
  [in_quadra_esportes         => 'Tem quadra de esportes (1 = sim, 0 = não)'],
  [in_internet                => 'Tem internet (1 = sim, 0 = não)'],
  [in_acessibilidade_rampas   => 'Tem rampas de acessibilidade (1 = sim, 0 = não)'],
);

# Etapas oferecidas (#461): 1 = oferece, 0 = não; vazio quando o Censo não
# traz. O sufixo casa com o do IDEB (_ai, _af, _em). O ensino médio do SAEB
# inclui o integrado e o normal, por isso o GREATEST (que ignora NULL).
my @ETAPAS_OFERTA = (
  [oferece_creche       => 'e.in_comum_creche', 'Oferece creche (1 = sim, 0 = não). Censo: in_comum_creche'],
  [oferece_pre          => 'e.in_comum_pre', 'Oferece pré-escola (1 = sim, 0 = não). Censo: in_comum_pre'],
  [oferece_ai           => 'e.in_comum_fund_ai', 'Oferece os anos iniciais do fundamental (1 = sim, 0 = não). Casa com ideb_ai. Censo: in_comum_fund_ai'],
  [oferece_af           => 'e.in_comum_fund_af', 'Oferece os anos finais do fundamental (1 = sim, 0 = não). Casa com ideb_af. Censo: in_comum_fund_af'],
  [oferece_em           => 'GREATEST(e.in_comum_medio_medio, e.in_comum_medio_integrado, e.in_comum_medio_normal)',
                           'Oferece ensino médio, inclusive integrado e normal (1 = sim, 0 = não). Casa com ideb_em. Censo: in_comum_medio_medio, _integrado e _normal'],
  [oferece_eja          => 'e.in_eja', 'Oferece EJA (1 = sim, 0 = não). Censo: in_eja'],
  [oferece_profissional => 'e.in_profissionalizante', 'Oferece educação profissional (1 = sim, 0 = não, vazio quando o Censo não traz). Censo: in_profissionalizante'],
  [classe_especial_exclusiva => 'e.in_especial_exclusiva', 'Tem classe especial exclusiva (1 = sim, 0 = não). Censo: in_especial_exclusiva'],
);

# Docência: as mesmas fórmulas do agrupamento (Task::Clustering). A contagem
# é a do Censo Escolar, por escola: quem dá aula em mais de uma escola conta
# em cada uma (#444, BA-04).
# #465 (RY-01): os seis índices do EduMaps (clean.mv_escolas_scores), com o
# método do ranking (%METODO; sem ';', que o dicionário dos testes separa).
my @INDICES = qw(infraestrutura capacidade_atendimento capacitacao_docente
                 diversidade_discente capacidade_gestora sustentabilidade);
# #471 (RT-02): as partes do índice de diversidade discente, no fim do bloco
# (as colunas antigas não mudam de posição), com as expressões de
# clean.mv_escolas_scores (escolas_scores_cor_declarada). mt = censo_matriculas.
my $MAT  = 'mt.qt_mat_bas';
my $DECL = '(COALESCE(mt.qt_mat_bas_branca,0) + COALESCE(mt.qt_mat_bas_preta,0) + COALESCE(mt.qt_mat_bas_parda,0)'
         . ' + COALESCE(mt.qt_mat_bas_amarela,0) + COALESCE(mt.qt_mat_bas_indigena,0))::float8';
sub _sobre_mat ($num) { "CASE WHEN $MAT > 0 THEN LEAST(1, ($num)::float8 / $MAT) END" }
my $FORMULA_DIV = 'Índice = 10 × (0,35 × diversidade_racial + 0,25 × equilibrio_genero + 0,20 × prop_educacao_especial_cc + 0,20 × prop_eja), '
                . 'ou, com diversidade_racial vazia, 10 × (0,25 × equilibrio_genero + 0,20 × prop_educacao_especial_cc + 0,20 × prop_eja) ÷ 0,65';
# #473 (RS-02): as partes do índice de capacidade de atendimento, com as
# expressões de clean.mv_escolas_scores (escolas_scores_turnos).
my $TURNOS = 'GREATEST(1, (COALESCE(mt.qt_mat_bas_dm,0) > 0)::int + (COALESCE(mt.qt_mat_bas_dv,0) > 0)::int + (COALESCE(mt.qt_mat_bas_n,0) > 0)::int)';
my $FORMULA_ATEND = 'Índice = 10 × (0,40 × máximo(0, 1 − alunos_sala_turno ÷ 50) + 0,20 × etapas_regulares ÷ 7 + 0,20 × prop_tempo_integral + 0,20 × alimentacao), '
                  . 'com alunos_sala_turno vazio contando 0 na primeira parte e alimentacao vazia contando 0';
my @ATENDIMENTO = (
  ['alunos_sala_turno', "CASE WHEN $MAT > 0 AND e.qt_salas_utilizadas > 0 THEN ${MAT}::float8 / (e.qt_salas_utilizadas * $TURNOS) END",
   "Parte de 40% do índice de capacidade de atendimento: matrículas ÷ (salas utilizadas × turnos). Vazio: sem salas informadas (a parte conta 0) ou sem matrículas. $FORMULA_ATEND", 1],
  ['turnos', "CASE WHEN $MAT > 0 THEN $TURNOS END",
   'Turnos com matrícula na escola: matutino, vespertino e noturno (mínimo 1). Escola só de tempo integral conta 1', 1],
  ['etapas_regulares', '(COALESCE(e.in_comum_creche,0) + COALESCE(e.in_comum_pre,0) + COALESCE(e.in_comum_fund_ai,0) + COALESCE(e.in_comum_fund_af,0)'
     . ' + COALESCE(e.in_comum_medio_medio,0) + COALESCE(e.in_eja,0) + COALESCE(e.in_profissionalizante,0))',
   'Parte de 20% do índice de capacidade de atendimento: etapas oferecidas no ensino regular, de 7 (creche, pré-escola, anos iniciais, anos finais, ensino médio, EJA e educação profissional). Não é a soma das colunas oferece_*, que seguem outra definição do Censo', 1],
  ['prop_tempo_integral', "CASE WHEN $MAT > 0 THEN COALESCE(mt.qt_mat_bas_int,0)::float8 / $MAT END",
   'Parte de 20% do índice de capacidade de atendimento: matrículas em tempo integral ÷ matrículas', 1],
  ['alimentacao', 'e.in_alimentacao',
   'Parte de 20% do índice de capacidade de atendimento: oferece alimentação escolar (1 = sim, 0 = não). Vazio: sem resposta no Censo, que conta 0 no índice', 1],
);

# #475: as partes do índice de capacidade gestora, com as expressões de
# clean.mv_escolas_scores (escolas_scores_gestora). gs = censo_gestor.
my $GB = 'gs.qt_gest_bas';
my $FORMULA_GEST = 'Índice = 10 × (0,3 × gestores_formacao + 0,2 × prop_gestores_espec_gestao + 0,2 × mínimo(1, 200 ÷ alunos_por_gestor) '
                 . '+ 0,2 × mínimo(1, orgaos_colegiados ÷ 5) + 0,1 × prop_acesso_cargo_selecao) ÷ (soma dos pesos das partes presentes), '
                 . 'com alunos_por_gestor e prop_acesso_cargo_selecao vazios ficando de fora da soma e dos pesos';
my @GESTORA = (
  ['gestores_formacao', "CASE WHEN $GB > 0 THEN (LEAST(1, COALESCE(gs.qt_gest_bas_esco_sup_grad,0)::float8 / $GB)"
     . " + LEAST(1, (COALESCE(gs.qt_gest_bas_esco_sup_pos_espec,0) + COALESCE(gs.qt_gest_bas_esco_sup_pos_mestra,0)"
     . " + COALESCE(gs.qt_gest_bas_esco_sup_pos_douto,0))::float8 / $GB)) / 2 END",
   "Parte de 30% do índice de capacidade gestora: média entre a proporção de gestores com ensino superior e a com pós-graduação (especialização, mestrado ou doutorado), de 0 a 1. Vazio: sem gestores no Censo. $FORMULA_GEST", 1],
  ['prop_gestores_espec_gestao', "CASE WHEN $GB > 0 THEN LEAST(1, COALESCE(gs.qt_gest_bas_espec_gestao,0)::float8 / $GB) END",
   'Parte de 20% do índice de capacidade gestora: gestores com formação em gestão ÷ gestores', 1],
  ['alunos_por_gestor', "CASE WHEN $GB > 0 AND $MAT > 0 THEN ${MAT}::float8 / $GB END",
   'Parte de 20% do índice de capacidade gestora: matrículas ÷ gestores (a parte vale 10 com 200 ou menos). Vazio: sem matrículas, e a parte fica de fora do índice com o peso redistribuído, ou sem gestores', 1],
  ['orgaos_colegiados', '(COALESCE(e.in_orgao_ass_pais,0) + COALESCE(e.in_orgao_ass_pais_mestres,0) + COALESCE(e.in_orgao_conselho_escolar,0)'
     . ' + COALESCE(e.in_orgao_gremio_estudantil,0) + COALESCE(e.in_orgao_outros,0))',
   'Parte de 20% do índice de capacidade gestora: órgãos colegiados, de 5 (associação de pais, de pais e mestres, conselho escolar, grêmio e outros)', 1],
  ['prop_acesso_cargo_selecao', "CASE WHEN $GB > 0 AND e.tp_dependencia <> 4 THEN LEAST(1, (COALESCE(gs.qt_gest_bas_acesso_cargo_conca,0)"
     . " + COALESCE(gs.qt_gest_bas_acesso_cargo_eleic,0) + COALESCE(gs.qt_gest_bas_acesso_cargo_p_sel,0))::float8 / $GB) END",
   'Parte de 10% do índice de capacidade gestora: gestores que chegaram ao cargo por concurso, eleição ou processo seletivo ÷ gestores. Vazio: escola privada (o Censo não registra a escolha pela mantenedora, e a parte fica de fora do índice com o peso redistribuído) ou sem gestores', 1],
);

# #477 (RQ-02): as partes dos índices de infraestrutura e de
# sustentabilidade, com as expressões de clean.mv_escolas_scores (lidas da
# própria escola, e = censo_escolas). Como no índice, item sem resposta conta
# como ausente (COALESCE 0), então as partes não ficam vazias.
sub _itens (@c) { join(' + ', map { /^\(/ ? $_ : "COALESCE(e.$_,0)" } @c) }
sub _ou (@c) { '(CASE WHEN ' . join(' OR ', map { "COALESCE(e.$_,0) = 1" } @c) . ' THEN 1 ELSE 0 END)' }
my $FORMULA_INFRA = 'Índice = 10 × (infra_basico + infra_salas_equipamentos + infra_acessibilidade + infra_tecnologia) ÷ 4';
my $FORMULA_SUST  = 'Índice = 10 × (energia_renovavel + reciclagem_lixo + area_verde_plantio + educacao_ambiental) ÷ 4';
my $AUSENTE = 'Item sem resposta no Censo conta como ausente, como no índice';
my @INFRA_PARTES = (
  ['infra_basico', '(' . _itens(qw(in_agua_potavel in_energia_rede_publica), _ou(qw(in_esgoto_rede_publica in_esgoto_fossa_septica)),
                                qw(in_lixo_servico_coleta in_banheiro)) . ')::float8 / 5',
   "Parte de um quarto do índice de infraestrutura: água potável, energia da rede pública, esgoto da rede ou fossa séptica, coleta de lixo e banheiro, de 5 (0 a 1). $AUSENTE. $FORMULA_INFRA", 1],
  ['infra_salas_equipamentos', '(' . _itens(_ou(qw(in_biblioteca in_biblioteca_sala_leitura)), qw(in_laboratorio_ciencias in_laboratorio_informatica
                                in_quadra_esportes in_cozinha in_refeitorio in_sala_diretoria in_secretaria in_sala_professor)) . ')::float8 / 9',
   "Parte de um quarto do índice de infraestrutura: biblioteca ou sala de leitura, laboratórios de ciências e de informática, quadra, cozinha, refeitório e salas da diretoria, da secretaria e dos professores, de 9 (0 a 1). $AUSENTE", 1],
  ['infra_acessibilidade', '(' . _itens(qw(in_acessibilidade_rampas in_acessibilidade_corrimao in_acessibilidade_pisos_tateis
                                in_acessibilidade_sinalizacao in_banheiro_pne)) . ')::float8 / 5',
   "Parte de um quarto do índice de infraestrutura: rampas, corrimão, piso tátil, sinalização e banheiro adaptado, de 5 (0 a 1). $AUSENTE", 1],
  ['infra_tecnologia', '(' . _itens(qw(in_computador in_internet in_equip_lousa_digital in_equip_multimidia),
                                _ou(qw(in_equip_impressora in_equip_impressora_mult))) . ')::float8 / 5',
   "Parte de um quarto do índice de infraestrutura: computador, internet, lousa digital, multimídia e impressora (ou multifuncional), de 5 (0 a 1). $AUSENTE", 1],
);
my @SUSTENTABILIDADE = (
  ['energia_renovavel', _ou('in_energia_renovavel'),
   "Parte de um quarto do índice de sustentabilidade: energia renovável (1 = sim, 0 = não). $AUSENTE. $FORMULA_SUST", 1],
  ['reciclagem_lixo', _ou(qw(in_tratamento_lixo_reciclagem in_tratamento_lixo_reutiliza)),
   "Parte de um quarto do índice de sustentabilidade: reciclagem ou reaproveitamento do lixo (1 = sim, 0 = não). $AUSENTE", 1],
  ['area_verde_plantio', '(' . _ou('in_area_verde') . ' + ' . _ou('in_area_plantio') . ')::float8 / 2',
   "Parte de um quarto do índice de sustentabilidade: área verde e área de plantio, meio ponto cada (0, 0,5 ou 1). $AUSENTE", 1],
  ['educacao_ambiental', _ou(qw(in_educ_ambiental in_educ_amb_conteudo in_educ_amb_curricular in_educ_amb_eixo in_educ_amb_eventos in_educ_amb_projetos)),
   "Parte de um quarto do índice de sustentabilidade: educação ambiental em qualquer forma do Censo (disciplina, conteúdo, currículo, eixo, eventos ou projetos), 1 = sim, 0 = não. $AUSENTE", 1],
);

my @DIVERSIDADE = (
  ['diversidade_racial',
   "CASE WHEN $MAT > 0 AND $DECL > 0 AND $DECL >= 0.5 * $MAT THEN 1 - ("
     . join(' + ', map { "power(COALESCE(mt.qt_mat_bas_$_,0)::float8 / $DECL, 2)" } qw(branca preta parda amarela indigena))
     . ') END',
   "Parte de 35% do índice de diversidade discente: 1 menos a soma dos quadrados das proporções de branca, preta, parda, amarela e indígena, sobre as matrículas com cor declarada (0 a 1). Vazio: menos de metade das matrículas com cor declarada (o peso vai para as outras partes) ou escola sem matrículas. $FORMULA_DIV", 1],
  ['prop_cor_nao_declarada', "CASE WHEN $MAT > 0 THEN COALESCE(mt.qt_mat_bas_nd,0)::float8 / $MAT END",
   'Matrículas sem cor/raça declarada ÷ matrículas da educação básica. Com metade ou mais, diversidade_racial fica vazia', 1],
  ['equilibrio_genero', _sobre_mat('2 * LEAST(COALESCE(mt.qt_mat_bas_fem,0), COALESCE(mt.qt_mat_bas_masc,0))'),
   'Parte de 25% do índice de diversidade discente: 2 × o menor entre meninas e meninos ÷ matrículas (1 = metade de cada)', 1],
  ['prop_educacao_especial_cc', _sobre_mat('COALESCE(mt.qt_mat_esp_cc,0)'),
   'Parte de 20% do índice de diversidade discente: alunos da educação especial em classe comum ÷ matrículas, limitada a 1', 1],
  ['prop_eja', _sobre_mat('COALESCE(mt.qt_mat_eja,0)'),
   'Parte de 20% do índice de diversidade discente: matrículas na EJA ÷ matrículas, limitada a 1', 1],
);

# #467: o vazio também é a escola sem o registro de que o índice depende.
my %SEM_REGISTRO = (
  capacidade_atendimento => 'sem matrículas no Censo',
  capacitacao_docente    => 'sem docentes no Censo',
  diversidade_discente   => 'sem matrículas no Censo',
  capacidade_gestora     => 'sem gestores no Censo',
);
# #467 (RZ-02): na base não há a coluna "Infraestrutura básica" do ranking.
my $SETOR_VAZIO = 'Vazio: a escola está sem setor (veja motivo_sem_setor) ou o IBGE suprimiu o valor (nunca é zero)';
my $BASICA_NA_BASE = 'Para água, energia, esgoto e banheiro, use as colunas in_*_inexistente e in_banheiro do bloco Infraestrutura (a soma está na ajuda).';
sub _indices_colunas {
  no warnings 'once';
  my $met = \%EduMaps::Model::Rank::School::METODO;
  return [ ( map {
    my $d = $met->{$_} =~ s/;\s*/, /gr;
    $d =~ s/Para água, energia, esgoto e banheiro, use "Infraestrutura básica"\./$BASICA_NA_BASE/;
    # #469 (RW-02): os pesos são normativos.
    $d .= ' Os pesos são uma escolha do EduMaps, não estimados contra o IDEB: índice alto não quer dizer IDEB alto.';
    my $vazio = 'Vazio: '
      . ($SEM_REGISTRO{$_} ? "escola $SEM_REGISTRO{$_}, ou " : '')
      . 'índices ainda não recalculados depois de uma carga nova do Censo';
    ["indice_$_", "s.score_${_}::float8", "$d $vazio", 1]
  } @INDICES ), @DIVERSIDADE, @ATENDIMENTO, @GESTORA, @INFRA_PARTES, @SUSTENTABILIDADE ];
}
sub indices_versao ($class) { $EduMaps::Model::Rank::School::INDICES_VERSAO }

# #531: cobertura das coordenadas (Censo 2025, escolas em funcionamento).
my $SEM_COORD = 'Vazia quando o Censo não traz, o que é bem mais comum nas escolas privadas (cerca de 1 em cada 3 no Brasil) que nas municipais (16%) e estaduais (12%). Sem a coordenada, use o cep, o bairro e o endereco';
my $DENOM = 'docentes da escola (qt_docentes)';
# #533: a conta da taxa de atendimento da educação infantil (meta 1 do PNE).
my $TAXA_ATENDIMENTO = 'Taxa bruta de matrícula: some as matrículas da etapa nas escolas do município (bloco Matrículas) e divida por este número. Não é o indicador oficial da meta 1 do PNE (o percentual das crianças da idade que frequentam creche ou escola, de pesquisa domiciliar), e os números podem diferir. Pode passar de 100%, com crianças de outros municípios ou fora da idade, e o Censo Demográfico é anterior ao Censo Escolar';
# Proporção sobre qt_doc_bas limitada a 1; vazia sem docentes (#469).
sub _ate_um ($num) {
  "CASE WHEN d.qt_doc_bas > 0 THEN LEAST(1, ($num)::float8 / d.qt_doc_bas) END";
}
my @DOCENCIA = (
  [qt_docentes             => 'd.qt_doc_bas', 'Docentes da educação básica da escola. Quem dá aula em mais de uma escola conta em cada uma (contagem do Censo Escolar)'],
  [prop_licenciatura       => 'd.qt_doc_bas_esco_sup_grad_licen::float8 / NULLIF(d.qt_doc_bas, 0)', "Docentes com licenciatura ÷ $DENOM"],
  [prop_mestrado           => 'd.qt_doc_bas_esco_sup_pos_mestra::float8 / NULLIF(d.qt_doc_bas, 0)', "Docentes com mestrado ÷ $DENOM"],
  [prop_doutorado          => 'd.qt_doc_bas_esco_sup_pos_douto::float8 / NULLIF(d.qt_doc_bas, 0)', "Docentes com doutorado ÷ $DENOM"],
  # #524 (QT-01): o Censo só pergunta o vínculo do docente na escola pública;
  # na privada a célula fica vazia (antes, 0).
  [prop_efetivos           => 'CASE WHEN e.tp_dependencia <> 4 THEN d.qt_doc_bas_vinculo_concur::float8 / NULLIF(d.qt_doc_bas, 0) END',
   "Docentes concursados (efetivos) ÷ $DENOM. Vazia nas escolas privadas: o Censo só pergunta o vínculo do docente na escola pública. Parte de 20% do índice de capacitação docente (na privada o peso vai para as outras partes)"],
  # #522 (QU-01): vem de qt_doc_bas_espec_nenhum, que o INEP descreve como
  # formação continuada de no mínimo 80 horas "Nenhum". Até 2026-11 a coluna
  # se chamava prop_sem_especializacao (dentro da plataforma o nome segue).
  [prop_sem_formacao_continuada => 'd.qt_doc_bas_espec_nenhum::float8 / NULLIF(d.qt_doc_bas, 0)',
   "Docentes sem formação continuada de no mínimo 80 horas ÷ $DENOM. Não é a pós-graduação (especialização, mestrado ou doutorado), que está em prop_pos_graduacao. Até 2026-11 a coluna se chamava prop_sem_especializacao"],
  # #469 (RW-01): as outras partes do índice de capacitação docente, com as
  # mesmas expressões de clean.mv_escolas_scores (escolas_scores_sem_registro),
  # inclusive o limite a 1. No fim do bloco, para não mudar a posição das
  # colunas antigas. O LEAST do Postgres ignora NULL (LEAST(1, NULL) = 1):
  # sem docentes, o CASE deixa a célula vazia.
  [prop_superior           => _ate_um('COALESCE(d.qt_doc_bas_esco_sup_grad,0)'),
   "Docentes com ensino superior completo ÷ $DENOM. Parte de 30% do índice de capacitação docente"],
  [prop_pos_graduacao      => _ate_um('COALESCE(d.qt_doc_bas_esco_sup_pos_espec,0) + COALESCE(d.qt_doc_bas_esco_sup_pos_mestra,0) + COALESCE(d.qt_doc_bas_esco_sup_pos_douto,0)'),
   "Docentes com pós-graduação (especialização, mestrado ou doutorado) ÷ $DENOM, limitada a 1 (quem tem mais de uma pós conta mais de uma vez no Censo). Parte de 30% do índice de capacitação docente"],
  [prop_formacao_continuada => _ate_um(join ' + ', map { "COALESCE(d.qt_doc_bas_espec_$_,0)" }
       qw(cre pre_escola anos_iniciais anos_finais ens_medio eja ed_especial bil_surdos ed_indigena campo
          ambiental dir_humanos div_sexual dir_adolesc afro gestao educ_tic outros)),
   "Formações continuadas dos docentes (soma dos cursos de formação continuada de no mínimo 80 horas do Censo) ÷ $DENOM, limitada a 1. Conta cursos, não pessoas: quem fez dois cursos conta duas vezes. Para a proporção de docentes com ao menos um curso, use 1 − prop_sem_formacao_continuada. Parte de 20% do índice de capacitação docente"],
  # #529 (QS-01): docentes por etapa, para o modelo por etapa separar ou
  # ponderar as escolas pela parte do quadro na etapa. No fim do bloco, para
  # não mudar a posição das colunas antigas. Vazias sem docentes.
  (map { my ($col, $censo, $etapa) = @$_;
         [$col => "CASE WHEN d.qt_doc_bas > 0 THEN COALESCE(d.$censo, 0) END",
          "Docentes que dão aula $etapa na escola. Quem dá aula em mais de uma etapa conta em cada uma, então a soma das etapas pode passar de qt_docentes. As proporções do bloco são sobre todos os docentes da escola, não só os desta etapa"] }
     [qt_docentes_infantil => 'qt_doc_inf',     'na educação infantil (creche e pré-escola)'],
     [qt_docentes_ai       => 'qt_doc_fund_ai', 'nos anos iniciais do fundamental'],
     [qt_docentes_af       => 'qt_doc_fund_af', 'nos anos finais do fundamental'],
     [qt_docentes_em       => 'qt_doc_med',     'no ensino médio']),
);

# #516 (QX-01): matrículas da escola (mm = censo_matriculas do mesmo Censo).
# O vazio é a escola sem linha de matrículas no Censo; 0 é 0.
my $MAT_VAZIO = 'Vazio: a escola não tem linha de matrículas no Censo Escolar (0 é 0 matrículas)';
my $MAT_NAO_SOMA = 'As etapas não somam o total da educação básica: a educação profissional repete matrículas do médio (médio integrado) e a educação especial atravessa as etapas. Para o total, use mat_basica';
our @MATRICULAS = (
  [mat_basica       => 'mm.qt_mat_bas',     "Matrículas na educação básica (total da escola, cada aluno uma vez). $MAT_VAZIO"],
  [mat_creche       => 'mm.qt_mat_inf_cre', "Matrículas na creche. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_pre          => 'mm.qt_mat_inf_pre', "Matrículas na pré-escola. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_ai           => 'mm.qt_mat_fund_ai', "Matrículas nos anos iniciais do ensino fundamental. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_af           => 'mm.qt_mat_fund_af', "Matrículas nos anos finais do ensino fundamental. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_medio        => 'mm.qt_mat_med',     "Matrículas no ensino médio (inclusive o integrado à educação profissional). $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_profissional => 'mm.qt_mat_prof',    "Matrículas na educação profissional (técnica e qualificação), inclusive as que também contam no médio. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_eja          => 'mm.qt_mat_eja',     "Matrículas na educação de jovens e adultos (EJA). $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_especial     => 'mm.qt_mat_esp',     "Matrículas de alunos da educação especial, em classes comuns e exclusivas, em todas as etapas. $MAT_NAO_SOMA. $MAT_VAZIO"],
  [mat_integral     => 'mm.qt_mat_bas_int', "Matrículas em tempo integral (7 horas diárias ou mais) na educação básica. $MAT_VAZIO"],
);

# #471 (RT-03): o INSE só existe para escolas com alunos no SAEB.
my $INSE_VAZIO = 'Vazio: a escola não teve alunos avaliados no SAEB daquela edição. As privadas nunca têm INSE, e as creches e pré-escolas quase nunca';

# Cada bloco: colunas [nome, expressão SQL, descrição, numérica?] e a fonte.
my $SIOPE_VAZIO = 'Vazio: escola fora da rede municipal, município sem folha carregada nesse ano, ou município em que o SIOPE só traz o total da Secretaria, sem separar as escolas (veja a ajuda e a lista de municípios em Fontes e metodologia)';
# #512 (QZ-02): o quarto motivo do salário do magistério vazio.
my $SEM_MAGISTERIO = 'Com prof_magisterio = 0, a escola tem folha, mas ninguém no magistério: é o caso de creches em que a folha só traz auxiliares e assistentes educacionais (veja aux_educacional)';
my $MAGISTERIO = 'Profissionais do magistério';
# #553: o que vale para as três colunas da folha por fonte.
my $FONTE_SOMA = 'As três partes (gasto_fundeb_70_ano, gasto_fundeb_30_ano e gasto_outras_fontes_ano) somam o gasto_pessoal_ano, em reais inteiros, com diferença de arredondamento de até 2 reais. Não é a verificação do mínimo de 70% exigido em lei: essa conta usa a receita do Fundeb do município (ver fundeb_exercicio e fundeb70_pct, na base do dinheiro do município).';
our $AUX_EDUCACIONAL = 'Auxiliar/Assistente Educacional';

# #557 (QT-01 da P2): o mês com a folha pela metade. Comparado com o próprio
# ano do município: tem menos categorias de profissionais que o habitual (a
# moda do ano) ou menos da metade dos registros do mês mediano. Pelo número
# de registros e de categorias, não pelo valor: dezembro (13º) e janeiro
# (mais baixo, antes dos contratos do ano) não viram alarme. A causa não se
# sabe (declaração do município ao SIOPE ou carga): só se marca.
our @MESES = qw(janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro);
# #947: da folha agregada por município e mês (no produto, a folha tem 32,5
# milhões de linhas, e esta consulta, sem município, rodava sobre todas).
my $SQL_MESES = <<~"SQL";
  WITH m AS (
    SELECT cod6, ano::int AS ano, mes, registros, categorias
      FROM analytics.mv_folha_mes_municipio
     WHERE (?::text IS NULL OR cod6 = ?)
  ), a AS (
    SELECT cod6, ano,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY registros) AS registros_habitual,
           mode() WITHIN GROUP (ORDER BY categorias) AS categorias_habitual
      FROM m GROUP BY 1, 2
  )
  SELECT m.cod6, m.ano, m.mes, m.registros, m.categorias,
         round(a.registros_habitual)::int AS registros_habitual, a.categorias_habitual
    FROM m JOIN a USING (cod6, ano)
   WHERE m.mes IS NOT NULL
     AND (m.categorias < a.categorias_habitual OR m.registros < 0.5 * a.registros_habitual)
   ORDER BY 1, 2, 3
  SQL

# #563 (QQ-01 da P6): o piso salarial profissional nacional do magistério
# público da educação básica, por 40 horas semanais, por ano. Sobe uma vez
# por ano, por ato do MEC: o reajuste entra aqui, no PR do ano, com o ato.
# Ano sem piso cadastrado deixa as colunas do piso vazias (nada inventado).
# #575 (QH-01 da P5): na contagem do piso, só quem recebeu 3 meses ou mais
# no ano (sem dezembro): fora os pagamentos avulsos, as rescisões e os
# recém-admitidos (em Ubatuba 2026, 553 pessoas só em julho e agosto).
our $MESES_MIN_PISO = 3;

our %PISO_MAGISTERIO = (
  2024 => { valor => 4580.57, ato => 'portaria do MEC de janeiro de 2024' },
  2025 => { valor => 4867.77, ato => 'portaria do MEC de janeiro de 2025' },
  2026 => { valor => 5130.63, ato => 'Portaria MEC nº 82, de 29 de janeiro de 2026' },
);

sub piso_magisterio ($class, $ano) {
  my $p = $PISO_MAGISTERIO{ $ano // '' } or return undef;
  return $p->{valor};
}

# Folha do SIOPE por escola no ano (#491). Primeiro por pessoa e mês (a mesma
# pessoa pode ter mais de um vínculo na escola no mesmo mês), depois por
# escola. O mês vem em texto, com um caso conhecido de latin1 ("Março"): as
# três primeiras letras bastam. O agregado da Secretaria (99999999) fica de
# fora: não é escola.
# #963: no produto (32,5 milhões de linhas), agregar a folha do ano no país a
# cada pedido levava mais de 10 minutos. A conta (por pessoa e mês, depois por
# escola; o mês incompleto do #561; o piso do #563 e do #575) está na
# analytics.folha_escola_ano, com a mesma regra; aqui só o piso do ano, que
# fica no código: a MV guarda as medianas do salário base para 40 h de quem
# conta para o piso (mds_base_40h), e se contam as abaixo dele.
my $SQL_FOLHA = <<~"SQL";
  WITH p AS (SELECT ?::float8 AS piso)
  SELECT f.cod_inep, f.prof_magisterio, f.prof_magisterio_mes, f.aux_educacional, f.aux_educacional_mes,
         f.salario_aux, f.salario_medio, f.carga_media, f.salario_40h,
         f.gasto_ano, f.gasto_fundeb_70, f.gasto_fundeb_30, f.gasto_outras,
         f.meses, f.meses_completos, f.gasto_completos, f.salario_base_40h,
         p.piso,
         CASE WHEN p.piso IS NULL THEN NULL
              ELSE (SELECT count(*) FROM unnest(f.mds_base_40h) x WHERE x < p.piso)::int END AS abaixo_piso
    FROM analytics.folha_escola_ano f CROSS JOIN p
   WHERE f.ano = ?
  SQL

sub _blocos {
  my @ideb;
  for my $e (@ETAPAS) {
    my ($suf, $etapa, $nome_etapa) = @$e;
    for my $m (@MEDIDAS_IDEB) {
      my ($col, $origem, $desc) = @$m;
      # #461 (RX-02): o vazio do IDEB mistura "não oferece" e "não teve
      # resultado", e a falta não é aleatória.
      push @ideb, ["${col}_$suf", "i.${col}_$suf",
        "$desc, $nome_etapa. Vazio: a escola não oferece a etapa (veja oferece_$suf) ou não teve resultado publicado "
        . '(participação insuficiente no SAEB). A falta não é aleatória: é mais comum nas escolas pequenas, rurais e sem infraestrutura (veja a ajuda)', 1];
    }
  }
  return [
    { id => 'identificacao', label => 'Identificação', fixo => 1, fonte => 'censo',
      descricao => 'INEP, nome, município, UF, região, rede, localização (urbana ou rural), as coordenadas e o endereço da escola (CEP, bairro, logradouro e número), sempre incluído.',
      colunas => [
        ['inep',        'e.co_entidade::text', 'Código INEP da escola', 0],
        ['escola',      'e.no_entidade', 'Nome da escola', 0],
        ['codigo_ibge', 'e.co_municipio::text', 'Código IBGE do município', 0],
        ['municipio',   'e.no_municipio', 'Município', 0],
        ['uf',          'e.sg_uf', 'UF', 0],
        # #448 (RG-01): a região vem da UF (EduMaps::Regiao, a mesma do
        # ranking), para juntar bases de várias UFs sem mapa à mão.
        ['regiao',      EduMaps::Regiao->case_sql('e.sg_uf'), 'Região geográfica do IBGE (Norte, Nordeste, Sudeste, Sul ou Centro-Oeste), derivada da UF', 0],
        ['rede',        q{CASE e.tp_dependencia WHEN 1 THEN 'Federal' WHEN 2 THEN 'Estadual' WHEN 3 THEN 'Municipal' WHEN 4 THEN 'Privada' END}, 'Rede (dependência administrativa)', 0],
        ['localizacao', q{CASE e.tp_localizacao WHEN 1 THEN 'Urbana' WHEN 2 THEN 'Rural' END}, 'Localização (urbana ou rural)', 0],
        # #452 (VJ-04): coordenadas como declaradas ao Censo, com 6 casas.
        # #531 (QR-01): a coordenada falta em cerca de um terço das privadas
        # (16% das municipais); o CEP e o endereço, que o Censo traz de toda
        # escola, permitem situar a escola mesmo assim.
        ['latitude',    'e.latitude::float8',  "Latitude da escola, em graus decimais (WGS84), como declarada ao Censo Escolar, sem verificação. $SEM_COORD", 'coord'],
        ['longitude',   'e.longitude::float8', "Longitude da escola, em graus decimais (WGS84), como declarada ao Censo Escolar, sem verificação. $SEM_COORD", 'coord'],
        ['cep',         q{CASE WHEN e.co_cep ~ '^[0-9]{8}$' THEN substr(e.co_cep, 1, 5) || '-' || substr(e.co_cep, 6, 3) END},
         'CEP da escola, como declarado ao Censo Escolar, no formato 00000-000 (com o hífen, o Excel não tira o zero do começo). Para situar a escola sem coordenada, geocodifique o CEP com o endereço e o município', 0],
        ['bairro',      q{NULLIF(btrim(e.no_bairro), '')}, 'Bairro da escola, como declarado ao Censo Escolar. Vazio quando o Censo não traz, o que é comum nas escolas rurais (cerca de 6 em cada 10)', 0],
        ['endereco',    q{NULLIF(concat_ws(', ', NULLIF(btrim(e.ds_endereco), ''), CASE WHEN btrim(e.nu_endereco) ~ '[1-9]' THEN btrim(e.nu_endereco) END), '')},
         'Endereço da escola (logradouro e número), como declarado ao Censo Escolar. Sem o número quando o Censo traz S/N, 0 ou nada', 0],
      ] },
    # #461 (RX-02): a oferta separa "não oferece a etapa" de "não teve IDEB".
    { id => 'etapas', label => 'Etapas oferecidas', fonte => 'censo',
      descricao => 'Se a escola oferece creche, pré-escola, anos iniciais, anos finais, ensino médio, EJA e educação profissional, e se tem classe especial exclusiva. Com o IDEB, separa "não oferece a etapa" de "não teve nota".',
      colunas => [ map { [$_->[0], $_->[1], $_->[2], 1] } @ETAPAS_OFERTA ] },
    # #516 (QX-01): o número de matrículas, para medir a oferta (contar as
    # escolas que oferecem a etapa não mede: Mirante e São José do Jacuípe/BA
    # têm 3 escolas com creche cada e 106 contra 329 matrículas).
    { id => 'matriculas', label => 'Matrículas', fonte => 'censo',
      descricao => 'Matrículas da escola na educação básica e por etapa (creche, pré-escola, anos iniciais, anos finais, médio, educação profissional, EJA), na educação especial e em tempo integral, para somar por município. As etapas não somam o total: use mat_basica.',
      colunas => [ map { [$_->[0], $_->[1], $_->[2], 1] } @MATRICULAS ] },
    # #518 (QW-01): a oferta da prefeitura feita por convênio fica na rede
    # privada (SP: 41% das matrículas em creche da prefeitura mais as
    # conveniadas). #520 (QV-01): o Censo marca a escola, não a vaga; a soma
    # é um teto. Colunas do próprio Censo, sem join.
    { id => 'parceria', label => 'Parceria com o poder público', fonte => 'censo',
      descricao => 'Se a escola tem parceria ou convênio com o poder público, com qual esfera (municipal, estadual ou as duas), e a categoria da escola privada. Com as matrículas, separa as privadas conveniadas com a prefeitura das demais.',
      colunas => [
        ['parceria_poder_publico', 'e.in_poder_publico_parceria',
         'Parceria ou convênio com o poder público (1 = sim, 0 = não), como declarado ao Censo Escolar (ex.: creche privada conveniada com a prefeitura). O Censo marca a escola conveniada, não a vaga: ela pode ter também alunos pagantes, e somar as matrículas das conveniadas dá o máximo da oferta conveniada (um teto), e as da categoria Particular são o caso mais provável de mistura. Algumas escolas públicas também têm parceria (sobretudo na educação profissional): para a oferta conveniada, filtre a rede privada', 1],
        ['parceria_esfera', q{CASE e.tp_poder_publico_parceria WHEN 1 THEN 'Municipal' WHEN 2 THEN 'Estadual' WHEN 3 THEN 'Estadual e municipal' END},
         'Esfera do poder público da parceria (Municipal, Estadual ou Estadual e municipal). Vazia sem parceria. Para a oferta da prefeitura, conte Municipal e Estadual e municipal', 0],
        ['categoria_privada', q{CASE e.tp_categoria_escola_privada WHEN 1 THEN 'Particular' WHEN 2 THEN 'Comunitária' WHEN 3 THEN 'Confessional' WHEN 4 THEN 'Filantrópica' END},
         'Categoria da escola privada (Particular, Comunitária, Confessional ou Filantrópica). Vazia nas escolas públicas', 0],
      ] },
    { id => 'infraestrutura', label => 'Infraestrutura', fonte => 'censo',
      descricao => 'Água, energia, esgoto (e se a escola não tem água, energia ou esgoto), lixo, banheiro, biblioteca, laboratórios, quadra, internet e rampas.',
      colunas => [ map { [$_->[0], "e.$_->[0]", $_->[1], 1] } @INFRA ] },
    { id => 'docencia', label => 'Docência', fonte => 'censo',
      descricao => 'Número de docentes, proporções de licenciatura, mestrado, doutorado, efetivos, sem formação continuada, ensino superior, pós-graduação e formação continuada, sobre o total de docentes da escola (as quatro partes do índice de capacitação docente), e os docentes por etapa. As proporções são da escola inteira, não de uma etapa: num modelo por etapa, use os docentes por etapa para separar ou ponderar as escolas. Quem dá aula em mais de uma escola conta em cada uma.',
      colunas => [ map { [$_->[0], $_->[1], $_->[2], 1] } @DOCENCIA ] },
    { id => 'desempenho', label => 'IDEB e SAEB por etapa', fonte => 'ideb', usa_ano_ideb => 1,
      descricao => 'IDEB, notas e aprovação nos anos iniciais (_ai), finais (_af) e no ensino médio (_em), na edição escolhida. O IDEB falta sobretudo nas escolas pequenas, rurais e sem infraestrutura: marque também as etapas oferecidas.',
      colunas => \@ideb },
    # #465 (RY-01): os índices próprios, com a versão da fórmula.
    { id => 'indices', label => 'Índices do EduMaps', fonte => 'indices_edumaps',
      descricao => 'Os seis índices de 0 a 10 do EduMaps (infraestrutura, capacidade de atendimento, capacitação docente, diversidade discente, capacidade gestora e sustentabilidade), calculados a partir do Censo Escolar, e as partes dos índices de diversidade, de capacidade de atendimento, de capacidade gestora, de infraestrutura e de sustentabilidade (as da capacitação docente estão no bloco Docência), com a versão da fórmula em versao_indice. Notas de versões diferentes não são comparáveis.',
      colunas => _indices_colunas() },
    { id => 'inse', label => 'Nível socioeconômico (INSE)', fonte => 'inse',
      descricao => 'INSE médio dos alunos e o nível (I a VIII), na edição mais recente do SAEB.',
      colunas => [
        ['inse_media',         'x.media_inse', "INSE médio dos alunos da escola. $INSE_VAZIO", 1],
        ['inse_classificacao', 'x.inse_classificacao', "Nível do INSE (I a VIII). $INSE_VAZIO", 0],
      ] },
    # #491 (RJ-03): a folha do SIOPE agregada por escola, sem nomes nem CPF.
    { id => 'remuneracao', label => 'Remuneração (SIOPE)', fonte => 'siope', usa_ano_siope => 1,
      descricao => 'Profissionais do magistério (no ano e por mês), salário médio mensal, carga horária média, salário para 40 horas, auxiliares e assistentes educacionais e gasto com pessoal da escola no ano escolhido, com a parte paga pelo Fundeb (70% e 30%) e por outras fontes, '
        . 'da folha que o município declara ao SIOPE. Só a rede municipal e só os municípios em que o SIOPE detalha a folha por escola; sem nomes nem CPF.',
      colunas => [
        ['prof_magisterio', 'f.prof_magisterio',
          "Profissionais do magistério pagos no ano, contados pela pessoa (CPF mascarado e nome: o CPF mascarado sozinho junta pessoas diferentes). "
          . 'Não é o número de docentes: conta todo mundo que recebeu no ano, inclusive quem esteve na escola só parte dele (compare com prof_magisterio_mes e qt_docentes). '
          . $SIOPE_VAZIO, 1],
        # #512 (QZ-03): pessoas por mês, comparável aos docentes do Censo.
        ['prof_magisterio_mes', 'f.prof_magisterio_mes',
          "Média de profissionais do magistério por mês com folha (pessoas pagas em cada mês, somadas e divididas pelos meses de meses_folha). É o número mais perto dos docentes do Censo (qt_docentes), mas ainda inclui quem está na escola sem dar aula (coordenação, apoio). $SIOPE_VAZIO", 1],
        ['salario_medio_magisterio', 'f.salario_medio',
          "Salário total médio por mês de um profissional do magistério, em reais, sem dezembro (que traz o 13º). Soma os vínculos da pessoa na escola no mês. $SIOPE_VAZIO $SEM_MAGISTERIO", 1],
        ['carga_horaria_media_magisterio', 'f.carga_media',
          "Carga horária semanal média de um profissional do magistério por mês, em horas, sem dezembro. Soma os vínculos da pessoa na escola no mês. $SIOPE_VAZIO", 1],
        ['salario_40h_magisterio', 'CASE WHEN cm.suspeita THEN NULL ELSE f.salario_40h END',
          "Salário médio do magistério convertido para 40 horas semanais (salário ÷ carga × 40), em reais, sem dezembro e sem os meses sem carga horária. $SIOPE_VAZIO $SEM_MAGISTERIO", 1],
        # #563 (QQ-01 da P6): o salário base (vencimento), sobre o qual vale o piso.
        ['salario_base_40h_magisterio', 'CASE WHEN cm.suspeita THEN NULL ELSE f.salario_base_40h END',
          "Salário base (vencimento, sem gratificações nem adicionais) médio por mês de um profissional do magistério, convertido para 40 horas semanais (base ÷ carga × 40), em reais, sem dezembro. É sobre o salário base que vale o piso do magistério; salario_40h_magisterio é o salário total. $SIOPE_VAZIO $SEM_MAGISTERIO", 1],
        ['piso_magisterio_ano', 'CASE WHEN f.cod_inep IS NOT NULL THEN f.piso END',
          "O piso salarial nacional do magistério do ano da folha, por 40 horas semanais, usado em prof_magisterio_base_abaixo_piso (2024: R\$ 4.580,57; 2025: R\$ 4.867,77; 2026: R\$ 5.130,63, Portaria MEC nº 82/2026). Vazio: ano sem piso cadastrado, ou escola sem folha", 1],
        ['prof_magisterio_base_abaixo_piso', 'CASE WHEN cm.suspeita THEN NULL ELSE f.abaixo_piso END',
          "Profissionais do magistério da escola com o salário base para 40 horas abaixo do piso do ano no mês típico (a mediana dos meses da pessoa, sem dezembro), entre quem recebeu 3 meses ou mais na escola no ano: um mês de admissão ou de desconto, os pagamentos avulsos e as rescisões não contam. Não é a verificação legal do piso: complementos, jornada, licenças e reajuste pago com atraso mudam a leitura. Quem trabalha em mais de uma escola conta em cada uma: a soma das escolas pode passar do número de pessoas da rede. Vazio: ano sem piso cadastrado, ou escola sem folha", 1],
        # #572 (QI-02 da P3): a carga mais comum do município e o aviso.
        ['carga_comum_municipio', 'CASE WHEN f.cod_inep IS NOT NULL THEN cm.carga END',
          "Carga horária mais comum dos profissionais do magistério do município no ano (toda a folha, sem dezembro). Quando a maioria dos pagamentos tem carga abaixo de 20, a carga não parece estar em horas semanais (aulas ou jornada parcial): então salario_40h_magisterio, salario_base_40h_magisterio e prof_magisterio_base_abaixo_piso ficam vazios, e vale o salário sem conversão (salario_medio_magisterio). $SIOPE_VAZIO", 1],
        # #512 (QZ-02): na educação infantil, quem está com as crianças pode
        # estar na folha como auxiliar ou assistente educacional, não no
        # magistério.
        ['aux_educacional', 'f.aux_educacional',
          "Auxiliares e assistentes educacionais pagos no ano (categoria \"$AUX_EDUCACIONAL\" do SIOPE, entre os outros profissionais da educação), contados pela pessoa. Em creches, pode ser quem trabalha com as crianças quando a folha não tem ninguém no magistério. $SIOPE_VAZIO", 1],
        ['aux_educacional_mes', 'f.aux_educacional_mes',
          "Média de auxiliares e assistentes educacionais por mês com folha. $SIOPE_VAZIO", 1],
        ['salario_medio_aux_educacional', 'f.salario_aux',
          "Salário total médio por mês de um auxiliar ou assistente educacional, em reais, sem dezembro. Soma os vínculos da pessoa na escola no mês. Vazio também quando a escola não tem auxiliares na folha. $SIOPE_VAZIO", 1],
        ['gasto_pessoal_ano', 'f.gasto_ano',
          "Soma do salário total de todos os profissionais da escola no ano (magistério e demais), em reais, com o 13º. Com menos de 12 meses (veja meses_folha), é só o gasto desses meses. $SIOPE_VAZIO", 1],
        # #553 (QS-01 da P5): o gasto do ano por fonte de recurso.
        ['gasto_fundeb_70_ano', 'f.gasto_fundeb_70',
          "Parte do gasto_pessoal_ano paga com a parcela de 70% do Fundeb, em reais, como o município declara ao SIOPE em cada pagamento. $FONTE_SOMA $SIOPE_VAZIO", 1],
        ['gasto_fundeb_30_ano', 'f.gasto_fundeb_30',
          "Parte do gasto_pessoal_ano paga com a parcela de 30% do Fundeb, em reais. $FONTE_SOMA $SIOPE_VAZIO", 1],
        ['gasto_outras_fontes_ano', 'f.gasto_outras',
          "Parte do gasto_pessoal_ano paga com outras fontes (fora do Fundeb), em reais. $FONTE_SOMA $SIOPE_VAZIO", 1],
        ['meses_folha', 'f.meses',
          "Meses do ano com folha da escola no SIOPE (de 1 a 12). $SIOPE_VAZIO", 1],
        ['meses_folha_incompletos', 'CASE WHEN f.cod_inep IS NOT NULL THEN mi.meses END',
          "Meses do ano em que a folha do município veio pela metade: menos categorias de profissionais que o habitual do ano, ou menos da metade dos registros de um mês típico (ex.: \"set, out\"). Nesses meses o gasto e as médias por mês ficam abaixo do real. Sem carga registrada, pode ser a declaração do município ao SIOPE ou a carga; com a carga registrada (a data está em Fontes e metodologia), os dados são os da planilha baixada nessa data, e a falta está na fonte, não na carga. Vazio: nenhum mês incompleto, ou escola sem folha", 0],
        # #561 (QM-01 da P4): para anualizar sem os meses incompletos.
        ['meses_completos', 'f.meses_completos',
          "Meses do ano com folha da escola fora dos meses incompletos do município (veja meses_folha_incompletos). Sem mês incompleto, igual a meses_folha. $SIOPE_VAZIO", 1],
        ['gasto_pessoal_meses_completos', 'f.gasto_completos',
          "O gasto_pessoal_ano só dos meses completos (meses_completos), em reais. Para anualizar sem os meses incompletos: gasto_pessoal_meses_completos × 12 ÷ meses_completos. Dezembro, com o 13º, entra quando está completo. Sem mês incompleto, igual a gasto_pessoal_ano. $SIOPE_VAZIO", 1],
        # #1122 (rodada EQ, EQ-02): a equipe da escola no mês de referência
        # da rede (analytics.folha_equipe_escola e folha_mes_ref, #1116/#1120)
        ['folha_equipe_mes', 'eq.mes',
          "Mês de referência da equipe da escola na folha (1 a 12): o mais recente do ano com a maior parte da folha do município em escola, fora janeiro (nas férias, os temporários ainda não foram contratados). $SIOPE_VAZIO", 1],
        ['folha_equipe_pessoas', 'eq.pessoas',
          "Pessoas da escola na folha no mês de referência (folha_equipe_mes), contadas uma vez (o SIOPE repete a pessoa em linhas por fonte). Todas as funções: magistério, auxiliares, apoio e administração. $SIOPE_VAZIO", 1],
        ['folha_equipe_pct_temporarios', 'round(100.0 * eq.temporarios / NULLIF(eq.pessoas, 0), 1)',
          "Parte da equipe da escola com vínculo temporário no mês de referência, em %. Quem tem dois vínculos na escola conta nos dois. $SIOPE_VAZIO", 1],
        ['folha_equipe_em_outra_escola', 'eq.multi_escola',
          "Pessoas da equipe que, no mês de referência, estão também em outra escola da mesma rede. $SIOPE_VAZIO", 1],
        # #1139 (rodada BE, BE-01): a parte de efetivos da rede (estratégia
        # 18.1 do PNE, #1121), repetida em cada escola municipal (D-BE-1)
        ['rede_folha_pct_magisterio_efetivos', 'CASE WHEN NOT ef.incerto THEN round(100.0 * ef.magisterio_efetivos / NULLIF(ef.magisterio, 0), 1) END',
          "Da rede municipal (a mesma em todas as escolas dela): parte do magistério da folha com vínculo efetivo no mês de referência da rede (folha_equipe_mes), em %, pessoas contadas uma vez. A estratégia 18.1 do PNE pede 90%. Cedidos e comissionados contam como não efetivos. Vazio também com rede_folha_vinculo_incerto = 1. $SIOPE_VAZIO", 1],
        ['rede_folha_pct_nao_docentes_efetivos', 'CASE WHEN NOT ef.incerto THEN round(100.0 * ef.nao_docentes_efetivos / NULLIF(ef.nao_docentes, 0), 1) END',
          "Da rede municipal: parte dos profissionais não docentes da folha com vínculo efetivo no mês de referência, em %. A estratégia 18.1 do PNE pede 50%. Vazio também com rede_folha_vinculo_incerto = 1. $SIOPE_VAZIO", 1],
        ['rede_folha_vinculo_incerto', 'CASE WHEN ef.incerto THEN 1 WHEN ef.cod6 IS NOT NULL THEN 0 END',
          "Da rede municipal: 1 quando a rede declarou ao SIOPE a maior parte da folha do mês sem vínculo legível (outros, cedido, comissionado), e as duas partes de efetivos ficam vazias, sem número que pareça medida; 0 quando o vínculo é legível. $SIOPE_VAZIO", 1],
      ] },
    { id => 'porte', label => 'Porte do município', fonte => 'ibge_populacao',
      descricao => 'População estimada do município, a classe de tamanho do IBGE e as crianças na idade da creche e da pré-escola (Censo Demográfico).',
      colunas => [
        ['populacao_municipio', 'pm.populacao_estimada', 'População estimada do município', 1],
        ['porte_municipio', EduMaps::Porte->case_sql('pm.populacao_estimada'), 'Classe de tamanho da população do IBGE (ex.: 10_20mil = de 10 mil a 20 mil habitantes)', 0],
        # #533 (QP-01 da P2): a idade da creche e da pré-escola, do Censo
        # Demográfico (outra fonte e outro ano que a estimativa acima).
        ['populacao_0_3', 'pi.populacao_0_3',
          "Crianças de 0 a 3 anos no município, a idade da creche, contadas no Censo Demográfico (ano em ano_populacao_idade). $TAXA_ATENDIMENTO", 1, 'ibge_populacao_idade'],
        ['populacao_4_5', 'pi.populacao_4_5',
          "Crianças de 4 e 5 anos no município, a idade da pré-escola, contadas no Censo Demográfico (ano em ano_populacao_idade). $TAXA_ATENDIMENTO", 1, 'ibge_populacao_idade'],
      ] },
    # #696 (épico #689): o contexto do IDEB. O setor censitário da escola e o
    # território (Censo 2022, analytics.escola_territorio), mais os fatores dos
    # alunos que a base não tinha: a raça na matrícula, a distorção idade-série
    # por etapa e o índice de infraestrutura do contexto. Com o INSE (bloco
    # inse), a licenciatura (docencia) e o IDEB (desempenho), a base refaz a
    # síntese do contexto do IDEB (edumapsr::contexto_ideb_sintese).
    { id => 'contexto', label => 'Contexto do IDEB (território do setor e alunos)', fonte => 'ibge_setores',
      descricao => 'O setor censitário do Censo 2022 onde fica a escola e os indicadores dele (renda, cor, analfabetismo, saneamento), a raça na matrícula, a distorção idade-série e o índice de infraestrutura usados no contexto do IDEB.',
      colunas => [
        ['codigo_setor', 'ts.codigo_setor', "Setor censitário do Censo 2022 que contém a coordenada da escola. $SETOR_VAZIO", 0],
        ['motivo_sem_setor', 'ts.motivo_sem_setor', 'Por que a escola ficou sem setor: sem_coordenada (o Censo Escolar não tem a coordenada) ou fora_do_municipio (a coordenada cai fora dos setores do município da escola). Vazio: a escola tem setor, ou não foi materializada', 0],
        ['setor_celula_suprimida', "CASE WHEN ts.setor_suprimido THEN 1 WHEN ts.setor_suprimido IS NOT NULL THEN 0 END", 'O setor tem alguma célula suprimida pelo IBGE por sigilo (1 = sim). As variáveis afetadas ficam vazias, nunca zero', 1],
        ['renda_media_responsavel_setor', 'ts.renda_media', "Rendimento nominal médio mensal do responsável pelo domicílio no setor (R\$). A renda per capita não é publicada por setor no Censo 2022. $SETOR_VAZIO", 1],
        ['pct_branca_setor', 'ts.pct_branca', "Proporção (0 a 1) de pessoas brancas entre as de cor declarada no setor. $SETOR_VAZIO", 1],
        ['pct_preta_setor', 'ts.pct_preta', "Proporção (0 a 1) de pessoas pretas entre as de cor declarada no setor. $SETOR_VAZIO", 1],
        ['pct_parda_setor', 'ts.pct_parda', "Proporção (0 a 1) de pessoas pardas entre as de cor declarada no setor. $SETOR_VAZIO", 1],
        ['pct_indigena_setor', 'ts.pct_indigena', "Proporção (0 a 1) de pessoas indígenas entre as de cor declarada no setor. $SETOR_VAZIO", 1],
        ['pct_analfabeto_15mais_setor', 'ts.pct_analfabeto_15mais', "Proporção (0 a 1) de pessoas de 15 anos ou mais que não sabem ler e escrever no setor. $SETOR_VAZIO", 1],
        ['pct_esgoto_inadequado_setor', 'ts.pct_esgoto_inadequado', "Proporção (0 a 1) de domicílios com esgoto inadequado (fossa rudimentar, vala, rio/lago ou sem esgoto) no setor. $SETOR_VAZIO", 1],
        ['pct_agua_sem_rede_setor', 'ts.pct_agua_sem_rede', "Proporção (0 a 1) de domicílios sem água da rede geral no setor. $SETOR_VAZIO", 1],
        ['pct_brancos_matricula', 'mc.qt_mat_bas_branca::float8 / NULLIF(mc.qt_mat_bas_branca + mc.qt_mat_bas_preta + mc.qt_mat_bas_parda + mc.qt_mat_bas_amarela + mc.qt_mat_bas_indigena, 0)',
          'Proporção (0 a 1) de alunos brancos entre os de cor declarada na matrícula da escola (Censo Escolar). Vazio: nenhum aluno com cor declarada', 1, 'censo'],
        ['distorcao_ai', 'dz.ai', 'Distorção idade-série dos anos iniciais na escola (%, INEP), no ano mais próximo da edição do IDEB (ano em ano_distorcao). Vazio: a escola não tem a etapa ou não tem o indicador', 1, 'censo'],
        ['distorcao_af', 'dz.af', 'Distorção idade-série dos anos finais na escola (%, INEP), no ano mais próximo da edição do IDEB (ano em ano_distorcao). Vazio: a escola não tem a etapa ou não tem o indicador', 1, 'censo'],
        ['infraestrutura_contexto', 'ic.infra', 'Índice de infraestrutura do contexto do IDEB: a parte (0 a 1) de 5 itens que a escola tem (quadra, biblioteca ou sala de leitura, laboratório de informática, laboratório de ciências, internet para os alunos). Vazio: algum item sem resposta', 1, 'censo'],
      ] },
  ];
}

my %BLOCO = map { $_->{id} => $_ } @{ _blocos() };
sub ids_blocos ($class) { map { $_->{id} } grep { !$_->{fixo} } @{ _blocos() } }

# Catálogo público (sem as expressões SQL), para a tela.
sub catalogo ($class) {
  return [ map {
    my $b = $_;
    +{ id => $b->{id}, label => $b->{label}, descricao => $b->{descricao}, fonte => $b->{fonte},
       fixo => $b->{fixo} ? \1 : \0,
       colunas => [ map { +{ coluna => $_->[0], descricao => $_->[2] } } @{ $b->{colunas} } ] }
  } @{ _blocos() } ];
}

# Anos das bases: o Censo e o INSE mais recentes, as edições do IDEB e o ano
# da estimativa de população (catálogo de fontes).
sub anos ($class, $dbh) {
  my ($censo) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
  my ($inse)  = $dbh->selectrow_array('SELECT max(nu_ano_saeb) FROM clean.inse');
  my $ideb = $dbh->selectcol_arrayref('SELECT DISTINCT ano FROM clean.ideb_notas_escolas ORDER BY ano DESC');
  my $pop = eval { EduMaps::Fontes->versao($dbh, 'ibge_populacao')->{ibge_populacao}{periodo} };
  my $pop_idade = eval { EduMaps::Fontes->versao($dbh, 'ibge_populacao_idade')->{ibge_populacao_idade}{periodo} };
  # #696: os anos da distorção idade-série e o mais próximo de cada edição do IDEB
  my $dist = eval { $dbh->selectcol_arrayref('SELECT DISTINCT ano FROM clean.inep_distorcao_escola ORDER BY ano') } // [];
  my %dist_para;
  for my $ed (@$ideb) {
    my $melhor;
    for my $d (@$dist) { $melhor = $d if !defined $melhor || abs($d - $ed) < abs($melhor - $ed) || (abs($d - $ed) == abs($melhor - $ed) && $d > $melhor) }
    $dist_para{$ed} = 0 + $melhor if defined $melhor;
  }
  return {
    censo => defined $censo ? 0 + $censo : undef,
    inse  => defined $inse ? 0 + $inse : undef,
    ideb  => [ map { 0 + $_ } @$ideb ],
    populacao => $pop,
    populacao_idade => $pop_idade,
    indices => $class->indices_versao,
    distorcao => (@$dist ? 0 + $dist->[-1] : undef),
    distorcao_para => \%dist_para,
    %{ $class->anos_siope($dbh) },
  };
}

# Anos da folha do SIOPE com dado por escola (#491) e o padrão: o ano
# completo mais recente (12 meses em algum município); sem ano completo, o
# mais recente.
sub anos_siope ($class, $dbh) {
  my $rows = eval {
    $dbh->selectall_arrayref(q{
      SELECT ano, max(meses) AS meses FROM (   -- #947: da folha agregada
        SELECT ano, cod6, count(DISTINCT m3) AS meses
          FROM analytics.mv_folha_mes WHERE cod_inep <> 99999999
         GROUP BY 1, 2) x
       GROUP BY ano ORDER BY ano DESC
    });
  } // [];
  my @anos = map { 0 + $_->[0] } @$rows;
  my ($completo) = map { 0 + $_->[0] } grep { $_->[1] >= 12 } @$rows;
  return { siope => \@anos, siope_padrao => $completo // $anos[0] };
}

# #512 (QZ-01): cobertura da folha por município, para a tela da base e
# para /fontes. Um item por município com folha separada por escola, com o
# código IBGE, o nome e a UF (do Censo) e, por ano, os meses e as escolas.
# Município em que o SIOPE só traz o total da Secretaria fica com 0 escolas.
# Os meses são os das escolas: o mês em que só a Secretaria aparece não conta
# (Cuiabá 2026: julho e agosto só com o total da Secretaria).

# Meses incompletos por "<cod6>|<ano>"; com $cod6, só os desse município.
sub meses_incompletos ($class, $dbh, $cod6 = undef) {
  my $rows = eval { $dbh->selectall_arrayref($SQL_MESES, { Slice => {} }, $cod6, $cod6) } // [];
  my %por;
  for my $r (@$rows) {
    push @{ $por{"$r->{cod6}|$r->{ano}"} }, {
      mes => $r->{mes}, nome => $MESES[ $r->{mes} - 1 ],
      map { $_ => $r->{$_} } qw(registros categorias registros_habitual categorias_habitual),
    };
  }
  return \%por;
}

# #558 (QT-02 da P2): em cada mês, onde está a maior parte do valor
# declarado: nas escolas ou no código da Secretaria (99999999, sem escola).
# Cuiabá 2026: janeiro e fevereiro por escola; de março em diante, quase tudo
# na Secretaria. Chave "<cod6>|<ano>" => { escola => [meses], secretaria => [meses] }.
sub meses_por_lugar ($class, $dbh, $cod6 = undef) {
  my $rows = eval {
    $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $cod6, $cod6);
      SELECT cod6, ano::int AS ano, mes,   -- #947: da folha agregada
             coalesce(sum(total) FILTER (WHERE cod_inep <> 99999999), 0)::float8 AS escolas,
             coalesce(sum(total) FILTER (WHERE cod_inep = 99999999), 0)::float8 AS secretaria
        FROM analytics.mv_folha_mes
       WHERE (?::text IS NULL OR cod6 = ?)
       GROUP BY 1, 2, 3
       ORDER BY 1, 2, 3
      SQL
  } // [];
  my %por;
  for my $r (grep { defined $_->{mes} } @$rows) {
    my $x = $por{"$r->{cod6}|$r->{ano}"} //= { escola => [], secretaria => [] };
    push @{ $x->{ $r->{escolas} >= $r->{secretaria} ? 'escola' : 'secretaria' } }, $r->{mes};
  }
  return \%por;
}

# #571 (QI-01 da P3): o salário do magistério da rede inteira (escolas e o
# total da Secretaria), por município e ano: por pessoa e mês, sem dezembro
# (13º), a mediana do salário total e do base, e a carga mais comum. Sem
# conversão para 40 horas (B1): a carga pode não estar em horas (#572).
# Chave "<cod6>|<ano>".
# $cod6: um código de 6 dígitos ou um arrayref deles (#591: a cobertura de
# uma UF calcula só os municípios dela, não todos).
sub salario_rede ($class, $dbh, $cod6 = undef) {
  my $lista = ref $cod6 ? $cod6 : defined $cod6 ? [$cod6] : undef;
  my $PISO_VALUES = join ', ', map { sprintf '(%d, %.2f)', $_, $PISO_MAGISTERIO{$_}{valor} } sort keys %PISO_MAGISTERIO;
  # #595: as contas vêm pré-calculadas de analytics.mv_salario_rede (as
  # medianas do mês) e analytics.mv_salario_rede_md (quantas pessoas com
  # cada mediana do base por 40 h e meses pagos, #575), atualizadas no fim
  # de cada carga do SIOPE. Aqui só a comparação com o piso do ano.
  my $rows = eval {
    $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, ($lista) x 6);
      WITH piso (ano, valor) AS (VALUES $PISO_VALUES)
      , d AS (
        SELECT d.*, piso.valor AS piso, (d.md < piso.valor AND d.meses >= $MESES_MIN_PISO) AS ab,
               -- #605 (QD-01 da P2): a diferença mensal até o piso proporcional
               -- à carga, por pessoa, em centavos como na lista do ano
               round((piso.valor * d.carga / 40)::numeric, 2) - round((d.md * d.carga / 40)::numeric, 2) AS dif
          FROM analytics.mv_salario_rede_md d JOIN piso ON piso.ano = d.ano
         WHERE (?::text[] IS NULL OR d.cod6 = ANY(?::text[]))
      )
      , cont AS (
        SELECT cod6, ano, max(piso) AS piso,
               coalesce(sum(n) FILTER (WHERE ab), 0)::int AS abaixo,
               coalesce(sum(n) FILTER (WHERE ab AND NOT esc), 0)::int AS abaixo_sec,
               -- #597 (QB-01 da P2): por situação da pessoa no ano
               coalesce(sum(n) FILTER (WHERE ab AND situacao = 'efetivo'), 0)::int AS ab_efetivo,
               coalesce(sum(n) FILTER (WHERE ab AND situacao = 'temporario'), 0)::int AS ab_temporario,
               coalesce(sum(n) FILTER (WHERE ab AND situacao = 'outros'), 0)::int AS ab_outros,
               sum(dif * n) FILTER (WHERE ab) AS dif,
               coalesce(sum(dif * n) FILTER (WHERE ab AND situacao = 'efetivo'), 0) AS dif_efetivo,
               coalesce(sum(dif * n) FILTER (WHERE ab AND situacao = 'temporario'), 0) AS dif_temporario,
               coalesce(sum(dif * n) FILTER (WHERE ab AND situacao = 'outros'), 0) AS dif_outros
          FROM d GROUP BY 1, 2
      )
      -- #597: o perfil de quem fica abaixo: a carga mais comum (empate: a
      -- menor) e a mediana do salário base mensal, pessoa a pessoa. #606
      -- (QD-03 da P2): a mediana só de quem tem essa carga (com cargas
      -- variadas, a de todos podia ficar acima do piso proporcional), e a
      -- base do mês típico (#607: base por 40 h x carga / 40, como na lista)
      , cg AS (
        SELECT DISTINCT ON (cod6, ano) cod6, ano, carga, n
          FROM (SELECT cod6, ano, carga, sum(n)::int AS n FROM d WHERE ab AND carga IS NOT NULL GROUP BY 1, 2, 3) x
         ORDER BY cod6, ano, n DESC, carga
      )
      , bs AS (
        SELECT d.cod6, d.ano, percentile_cont(0.5) WITHIN GROUP (ORDER BY round((d.md * d.carga / 40)::numeric, 2)) AS base
          FROM d JOIN cg ON cg.cod6 = d.cod6 AND cg.ano = d.ano AND cg.carga = d.carga
          CROSS JOIN LATERAL generate_series(1, d.n)
         WHERE d.ab
         GROUP BY 1, 2
      )
      -- #604 (QD-02 da P2): o volume do magistério no ano (toda a folha,
      -- sem dezembro), os pagos só no total da Secretaria e os meses, para
      -- comparar com o ano anterior; sem o piso (vale para todo ano)
      , vol AS (
        SELECT cod6, ano, sum(n)::int AS mag, coalesce(sum(n) FILTER (WHERE NOT esc), 0)::int AS so_sec,
               max(meses)::int AS meses_ano,
               -- #655 (QG-08 da P5): a base da contagem do piso (quem recebeu 3 meses ou mais)
               coalesce(sum(n) FILTER (WHERE meses >= $MESES_MIN_PISO), 0)::int AS elegiveis
          FROM analytics.mv_salario_rede_md
         WHERE (?::text[] IS NULL OR cod6 = ANY(?::text[]))
         GROUP BY 1, 2
      )
      SELECT r.cod6, r.ano, r.pessoas, r.total, r.base, r.carga, r.suspeita,
             vol.mag, vol.so_sec, vol.meses_ano, vol.elegiveis,
             cont.piso::float8 AS piso, cont.abaixo, cont.abaixo_sec,
             cont.ab_efetivo, cont.ab_temporario, cont.ab_outros,
             cg.carga::float8 AS ab_carga, cg.n AS ab_carga_n, round(bs.base::numeric, 2)::float8 AS ab_base,
             cont.dif::float8 AS dif, cont.dif_efetivo::float8 AS dif_efetivo,
             cont.dif_temporario::float8 AS dif_temporario, cont.dif_outros::float8 AS dif_outros
        FROM analytics.mv_salario_rede r
        LEFT JOIN cont ON cont.cod6 = r.cod6 AND cont.ano = r.ano
        LEFT JOIN cg ON cg.cod6 = r.cod6 AND cg.ano = r.ano
        LEFT JOIN bs ON bs.cod6 = r.cod6 AND bs.ano = r.ano
        LEFT JOIN vol ON vol.cod6 = r.cod6 AND vol.ano = r.ano
       WHERE (?::text[] IS NULL OR r.cod6 = ANY(?::text[]))
      SQL
  } // [];
  my %r = map { ("$_->{cod6}|$_->{ano}" => {
    _vol => { mag => $_->{mag}, so_sec => $_->{so_sec}, meses => $_->{meses_ano} },
    pessoas => $_->{pessoas}, total => $_->{total}, base => $_->{base}, carga_comum => $_->{carga},
    carga_suspeita => ($_->{suspeita} ? \1 : \0),
    # #575 (QH-01 da P5): abaixo do piso na rede inteira (com a Secretaria);
    # sem piso cadastrado ou com a carga fora de horas (#572), sem contagem
    piso => $_->{piso},
    ((defined $_->{piso} && !$_->{suspeita})
      ? (abaixo_piso => $_->{abaixo} // 0, abaixo_piso_so_secretaria => $_->{abaixo_sec} // 0,
         # #655 (QG-08 da P5): a proporção, sobre a mesma base da contagem
         piso_base => $_->{elegiveis} // 0,
         abaixo_piso_pct => ($_->{elegiveis} ? 0 + sprintf('%.1f', 100 * ($_->{abaixo} // 0) / $_->{elegiveis}) : undef),
         # #597 (QB-01 da P2): por situação e o perfil de quem fica abaixo
         abaixo_piso_situacao => { efetivo => $_->{ab_efetivo} // 0, temporario => $_->{ab_temporario} // 0,
                                   outros => $_->{ab_outros} // 0 },
         # #605 (QD-01 da P2): quanto falta por mês para pôr todos no piso
         # proporcional à carga, no total e por situação (sem 13º nem encargos)
         abaixo_piso_diferenca_mensal => 0 + sprintf('%.2f', $_->{dif} // 0),
         abaixo_piso_diferenca_situacao => { efetivo => 0 + sprintf('%.2f', $_->{dif_efetivo} // 0),
           temporario => 0 + sprintf('%.2f', $_->{dif_temporario} // 0), outros => 0 + sprintf('%.2f', $_->{dif_outros} // 0) },
         abaixo_piso_perfil => ($_->{abaixo} ? {
           carga => $_->{ab_carga}, pessoas_carga => $_->{ab_carga_n}, base => $_->{ab_base},
           piso_proporcional => (defined $_->{ab_carga} && $_->{ab_carga} > 0
             ? 0 + sprintf('%.2f', $_->{piso} * $_->{ab_carga} / 40) : undef),
         } : undef))
      : (abaixo_piso => undef, abaixo_piso_so_secretaria => undef, piso_base => undef, abaixo_piso_pct => undef,
         abaixo_piso_situacao => undef, abaixo_piso_perfil => undef,
         abaixo_piso_diferenca_mensal => undef, abaixo_piso_diferenca_situacao => undef)),
  }) } @$rows;
  for my $k (keys %r) {
    my ($c6, $ano) = split /\|/, $k;
    $r{$k}{comparacao_ano_anterior} = _comparacao_ano($r{$k}, $r{ "$c6|" . ($ano - 1) }, $ano - 1);
  }
  delete $_->{_vol} for values %r;
  return \%r;
}

# #604 (QD-02 da P2): a folha do ano se compara à do ano anterior? De um ano
# para o outro, o município pode mudar a forma de declarar ao SIOPE (passar a
# declarar no total da Secretaria quem vinha nas escolas, ou quem não vinha),
# e a contagem abaixo do piso salta sem que a rede tenha mudado. Não compara:
# o magistério declarado cresce 50% ou mais, ou cai um terço ou mais (só com
# o ano tão completo quanto o anterior: um ano em curso tem menos gente), ou a
# parte dos pagos só no total da Secretaria muda 20 pontos ou mais. Sem o ano
# anterior: undef.
our $QUEBRA_RAZAO = 1.5;
our $QUEBRA_PONTOS = 20;
sub _comparacao_ano ($at, $ant, $ano_ant) {
  return undef unless $ant && $ant->{_vol}{mag} && $at->{_vol}{mag};
  my ($v, $w) = ($at->{_vol}, $ant->{_vol});
  my $pct  = 100 * $v->{so_sec} / $v->{mag};
  my $pct0 = 100 * $w->{so_sec} / $w->{mag};
  my $razao = $v->{mag} / $w->{mag};
  my @motivos;
  push @motivos, 'magisterio'
    if $razao >= $QUEBRA_RAZAO || ($razao <= 1 / $QUEBRA_RAZAO && ($v->{meses} // 0) >= ($w->{meses} // 0));
  push @motivos, 'secretaria' if abs($pct - $pct0) >= $QUEBRA_PONTOS;
  return {
    ano_anterior => 0 + $ano_ant, comparavel => (@motivos ? \0 : \1), motivos => \@motivos,
    magisterio => $v->{mag}, magisterio_anterior => $w->{mag},
    so_secretaria => $v->{so_sec}, so_secretaria_anterior => $w->{so_sec},
    pct_so_secretaria => 0 + sprintf('%.0f', $pct), pct_so_secretaria_anterior => 0 + sprintf('%.0f', $pct0),
    abaixo_piso_anterior => $ant->{abaixo_piso},
  };
}

# #564 (QQ-02 da P6): a data de cada carga registrada da folha, por
# "<cod6>|<ano>" => "AAAA-MM-DD". #576 (QH-02 da P5): com a carga
# registrada, os dados são os da planilha baixada nessa data (a folha e o
# registro trocam na mesma transação): um mês incompleto já veio assim.
sub cargas_folha ($class, $dbh) {
  my %carga;
  my ($manifesto) = eval { $dbh->selectrow_array(
    q{SELECT raw_manifest::text FROM clean.import_metadata WHERE table_name = 'clean.remuneracao_municipal'}) };
  for my $e (@{ (eval { Mojo::JSON::decode_json($manifesto // '[]') }) // [] }) {
    next unless ref $e eq 'HASH' && $e->{cod_municipio} && $e->{ano};
    $carga{"$e->{cod_municipio}|$e->{ano}"} = substr($e->{baixado_em} // '', 0, 10) || undef;
  }
  return \%carga;
}

# #598 (QB-02 da P2): a marca "abaixo do piso no ano" de cada pessoa de uma
# lista da folha (as do mês $mes no código $cod_inep), com a regra da
# contagem da rede (salario_rede): a mediana do base por 40 h nos meses da
# pessoa em toda a folha do município (escolas e Secretaria), sem dezembro,
# e só com 3 meses ou mais. Devolve "<cpf>|<nome>" => { base_40h, abaixo }.
# Vazio (sem marca): ano sem piso ou carga que não parece em horas (#572).
# Por consulta, sobre a folha: a marca tem CPF e não pode ir para analytics.
sub piso_pessoas ($class, $dbh, $cod6, $ano, $mes, $cod_inep) {
  my $piso = $class->piso_magisterio($ano) // return {};
  my $sal = $class->salario_rede($dbh, "$cod6")->{"$cod6|$ano"} // return {};
  return {} if $sal->{carga_suspeita} && ${ $sal->{carga_suspeita} };
  my $rows = eval {
    # #610: sem escola (undef), a lista do mês da rede inteira
    $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ano, $mes, $cod_inep, $cod_inep, "$cod6", $ano, "$cod6");
      WITH lista AS (
        SELECT DISTINCT cpf, nome_profissional FROM clean.remuneracao_municipal
         WHERE ano = ? AND mes = ? AND (?::text IS NULL OR cod_inep::text = ?) AND cod_municipio::text = ?
           AND tipo = 'Profissionais do magistério'
      ), pm AS (
        SELECT r.cpf, r.nome_profissional, left(r.mes, 3) AS m,
               sum(r.salario_base) AS b, sum(r.carga_horaria) AS ch
          FROM clean.remuneracao_municipal r JOIN lista USING (cpf, nome_profissional)
         WHERE r.ano = ? AND r.cod_municipio::text = ?
           AND r.tipo = 'Profissionais do magistério' AND left(r.mes, 3) <> 'Dez'
         GROUP BY 1, 2, 3
      )
      SELECT cpf, nome_profissional, count(*)::int AS meses,
             percentile_cont(0.5) WITHIN GROUP (ORDER BY b / ch * 40) AS md
        FROM pm WHERE ch > 0 AND b IS NOT NULL
       GROUP BY 1, 2
      SQL
  } // [];
  return { map { ("$_->{cpf}|$_->{nome_profissional}" => {
    base_40h => 0 + sprintf('%.2f', $_->{md}),
    abaixo   => ($_->{meses} >= $MESES_MIN_PISO && $_->{md} < $piso) ? 1 : 0,
  }) } @$rows };
}

# #601 (QC-01 da P2): a lista do ano de quem fica abaixo do piso na rede
# municipal, uma linha por pessoa, com a regra da contagem (salario_rede):
# a mediana do base por 40 h nos meses da pessoa em toda a folha do
# município, sem dezembro, 3 meses ou mais. A situação é a do ano (a dos
# mais meses; empate: a do último mês, como na #597). Por consulta, sobre a
# folha: tem nome e CPF mascarado, e não vai para analytics.
# Devolve { erro => '...' } sem piso no ano, com a carga fora de horas ou
# sem folha; senão { piso, total, pessoas => [...] }.
our @PISO_LISTA_COLUNAS = (
  ['nome', 'Nome do profissional, como o município declarou ao SIOPE', 0],
  ['cpf_mascarado', 'CPF como o SIOPE publica (seis dígitos do meio)', 0],
  ['situacao', 'Situação no ano: efetivo, temporario ou outros (a dos mais meses; empate: a do último mês)', 0],
  ['carga_comum', 'Carga horária mais comum dos meses da pessoa', 1],
  ['base_mensal_tipica', 'Salário base mensal no mês típico, na carga mais comum: base_40h x carga_comum / 40, em reais (#607: a mesma mediana da base por 40 h)', 1],
  ['base_40h', 'Salário base para 40 horas no mês típico (mediana dos meses), em reais: o que se compara com o piso', 1],
  ['piso_ano', 'Piso nacional do magistério do ano, por 40 horas', 1],
  ['piso_proporcional', 'Piso do ano proporcional à carga mais comum: piso_ano x carga_comum / 40, em reais', 1],
  ['diferenca_mensal', 'Quanto falta por mês para o piso proporcional: piso_proporcional - base_mensal_tipica, em reais. Sem 13º, férias, encargos nem gratificações; não é o custo legal da adequação', 1],
  ['meses', 'Meses pagos no ano, sem dezembro', 1],
  ['secretaria', '"sim" quando recebeu algum mês no total da Secretaria (sem escola)', 0],
  ['inep_escolas', 'Códigos INEP das escolas em que recebeu no ano, separados por ";"', 0],
  ['escolas', 'Nomes das escolas, como o SIOPE traz, separados por ";"', 0],
);

sub abaixo_piso_lista ($class, $dbh, $cod6, $ano) {
  my $piso = $class->piso_magisterio($ano) // return { erro => "Sem piso cadastrado para $ano" };
  my $sal = $class->salario_rede($dbh, "$cod6")->{"$cod6|$ano"}
    // return { erro => "Sem folha do magistério do município em $ano" };
  return { erro => 'A carga horária deste município não parece estar em horas semanais: a conta por 40 horas não vale (#572)' }
    if $sal->{carga_suspeita} && ${ $sal->{carga_suspeita} };
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, ("$cod6", $ano) x 2);
    WITH pm AS (
      SELECT cpf, nome_profissional, left(mes, 3) AS m, sum(salario_base) AS b, sum(carga_horaria) AS ch
        FROM clean.remuneracao_municipal
       WHERE cod_municipio::text = ? AND ano = ? AND tipo = 'Profissionais do magistério' AND left(mes, 3) <> 'Dez'
       GROUP BY 1, 2, 3
    ), pp AS (
      SELECT cpf, nome_profissional, count(*)::int AS meses,
             percentile_cont(0.5) WITHIN GROUP (ORDER BY b / ch * 40) AS md,
             mode() WITHIN GROUP (ORDER BY ch) AS carga
        FROM pm WHERE ch > 0 AND b IS NOT NULL
       GROUP BY 1, 2
      HAVING count(*) >= $MESES_MIN_PISO AND percentile_cont(0.5) WITHIN GROUP (ORDER BY b / ch * 40) < $piso
    ), linhas AS (
      SELECT r.cpf, r.nome_profissional, r.cod_inep, r.escola,
             CASE r.situacao WHEN 'Efetivo' THEN 'efetivo' WHEN 'Temporário' THEN 'temporario' ELSE 'outros' END AS sit,
             array_position(ARRAY['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov'], left(r.mes, 3)) AS mn
        FROM clean.remuneracao_municipal r JOIN pp USING (cpf, nome_profissional)
       WHERE r.cod_municipio::text = ? AND r.ano = ? AND r.tipo = 'Profissionais do magistério' AND left(r.mes, 3) <> 'Dez'
    ), ps AS (
      SELECT DISTINCT ON (cpf, nome_profissional) cpf, nome_profissional, sit
        FROM (SELECT cpf, nome_profissional, sit, count(DISTINCT mn) AS n, max(mn) AS ult FROM linhas GROUP BY 1, 2, 3) x
       ORDER BY cpf, nome_profissional, n DESC, ult DESC NULLS LAST, sit
    ), lg AS (
      SELECT cpf, nome_profissional, bool_or(cod_inep = 99999999) AS sec,
             array_agg(DISTINCT cod_inep::text) FILTER (WHERE cod_inep <> 99999999) AS ineps,
             array_agg(DISTINCT escola) FILTER (WHERE cod_inep <> 99999999 AND escola IS NOT NULL) AS nomes
        FROM linhas GROUP BY 1, 2
    )
    SELECT pp.nome_profissional AS nome, pp.cpf, coalesce(ps.sit, 'outros') AS situacao, pp.carga::float8 AS carga,
           round((pp.md * pp.carga / 40)::numeric, 2)::float8 AS base, round(pp.md::numeric, 2)::float8 AS base_40h, pp.meses,
           round(($piso * pp.carga / 40)::numeric, 2)::float8 AS piso_prop,
           (round(($piso * pp.carga / 40)::numeric, 2) - round((pp.md * pp.carga / 40)::numeric, 2))::float8 AS dif,
           coalesce(lg.sec, false) AS sec, lg.ineps, lg.nomes
      FROM pp LEFT JOIN ps USING (cpf, nome_profissional) LEFT JOIN lg USING (cpf, nome_profissional)
     ORDER BY pp.nome_profissional, pp.cpf
    SQL
  # #605 (QD-01 da P2): o total do que falta por mês, e por situação
  my (%dif, $dif);
  for (@$rows) { $dif += $_->{dif}; $dif{ $_->{situacao} } += $_->{dif} }
  return {
    piso => $piso, total => scalar @$rows,
    comparacao_ano_anterior => $sal->{comparacao_ano_anterior},   # #604
    diferenca_mensal => 0 + sprintf('%.2f', $dif // 0),
    diferenca_situacao => { map { ($_ => 0 + sprintf('%.2f', $dif{$_} // 0)) } qw(efetivo temporario outros) },
    pessoas => [ map { +{
      nome => $_->{nome}, cpf_mascarado => $_->{cpf}, situacao => $_->{situacao},
      # #607 (QD-04 da P2): a base mensal do mês típico, da mesma mediana
      # da base por 40 h; a linha fecha: piso_proporcional - base = diferença
      carga_comum => $_->{carga}, base_mensal_tipica => $_->{base}, base_40h => $_->{base_40h},
      piso_proporcional => $_->{piso_prop}, diferenca_mensal => $_->{dif},
      meses => $_->{meses}, secretaria => ($_->{sec} ? \1 : \0),
      inep_escolas => [ sort @{ $_->{ineps} // [] } ], escolas => [ sort @{ $_->{nomes} // [] } ],
    } } @$rows ],
  };
}

sub abaixo_piso_csv ($class, $lista) {
  my @cab = map { $_->[0] } @PISO_LISTA_COLUNAS;
  my @num = map { $_->[2] } @PISO_LISTA_COLUNAS;
  my @linhas = map { [
    @$_{qw(nome cpf_mascarado situacao carga_comum base_mensal_tipica base_40h)}, $lista->{piso},
    @$_{qw(piso_proporcional diferenca_mensal meses)},
    (${ $_->{secretaria} } ? 'sim' : ''), join(';', @{ $_->{inep_escolas} }), join(';', @{ $_->{escolas} }),
  ] } @{ $lista->{pessoas} };
  return $class->csv(\@cab, \@linhas, \@num);
}

# #589 (P1-FL-03): o salário do magistério de uma escola com a mesma conta
# da rede (salario_rede): por pessoa e mês, sem dezembro, a mediana do total
# e do base e a carga mais comum, sem conversão para 40 horas.
sub salario_escola ($class, $dbh, $cod_inep, $ano) {
  my $r = eval {
    $dbh->selectrow_hashref(<<~"SQL", undef, $cod_inep, $ano);
      WITH pm AS (
        SELECT left(mes, 3) AS m, cpf, nome_profissional,
               sum(salario_total) AS t, sum(salario_base) AS b, sum(carga_horaria) AS ch
          FROM clean.remuneracao_municipal
         WHERE tipo = '$MAGISTERIO' AND left(mes, 3) <> 'Dez' AND cod_inep = ? AND ano = ?
         GROUP BY 1, 2, 3
      )
      SELECT count(DISTINCT (cpf, nome_profissional))::int AS pessoas,
             round(percentile_cont(0.5) WITHIN GROUP (ORDER BY t))::float8 AS total,
             round(percentile_cont(0.5) WITHIN GROUP (ORDER BY b))::float8 AS base,
             (mode() WITHIN GROUP (ORDER BY ch))::float8 AS carga_comum
        FROM pm
      SQL
  };
  return undef unless $r && $r->{pessoas};
  return $r;
}

sub cobertura_siope ($class, $dbh, $uf = undef) {
  my $rows = eval {
    $dbh->selectall_arrayref(q{
      SELECT m.co_municipio::text AS codigo_ibge, m.no_municipio AS municipio, m.sg_uf AS uf,
             r.ano::int AS ano,
             -- meses com folha das escolas; só a Secretaria: os meses dela
             COALESCE(NULLIF(count(DISTINCT r.m3) FILTER (WHERE r.cod_inep <> 99999999), 0),
                      count(DISTINCT r.m3))::int AS meses,
             (count(DISTINCT r.cod_inep) FILTER (WHERE r.cod_inep <> 99999999))::int AS escolas
        FROM analytics.mv_folha_mes r   -- #947: da folha agregada
        JOIN (SELECT DISTINCT co_municipio, no_municipio, sg_uf FROM clean.censo_escolas) m
          ON left(m.co_municipio::text, 6) = r.cod6
       WHERE (?::text IS NULL OR m.sg_uf = ?)
       GROUP BY 1, 2, 3, 4
       ORDER BY 3, 2, 4 DESC
    }, { Slice => {} }, $uf, $uf);
  } // [];
  my $inc = $class->meses_incompletos($dbh);
  my $lugar = $class->meses_por_lugar($dbh);
  my $salario = $class->salario_rede($dbh, [ map { substr($_->{codigo_ibge}, 0, 6) } @$rows ]);   # #571; #591: só os da cobertura
  my %carga = %{ $class->cargas_folha($dbh) };   # #564
  my (@lista, %por);
  for my $r (@$rows) {
    my $m = $por{ $r->{codigo_ibge} } //= do {
      push @lista, { map { $_ => $r->{$_} } qw(codigo_ibge municipio uf) };
      $lista[-1]{anos} = [];
      $lista[-1];
    };
    push @{ $m->{anos} }, { map { $_ => $r->{$_} } qw(ano meses escolas) };
    my $chave = substr($r->{codigo_ibge}, 0, 6) . "|$r->{ano}";
    # #557: os meses com a folha pela metade
    $m->{anos}[-1]{incompletos} = $inc->{$chave} // [];
    $m->{anos}[-1]{carga} = $carga{$chave};   # #564: undef = carga não registrada
    $m->{anos}[-1]{salario_magisterio} = $salario->{$chave};   # #571: a rede inteira
    # #558 (QT-02 da P2): os meses por escola e os da Secretaria, pela maior
    # parte do valor. "meses" conta só os por escola (o mês com um centavo
    # numa escola e o resto na Secretaria não é folha por escola); sem
    # nenhum, os meses da Secretaria, como antes.
    my $l = $lugar->{$chave} // { escola => [], secretaria => [] };
    $m->{anos}[-1]{meses_escola}     = $l->{escola};
    $m->{anos}[-1]{meses_secretaria} = $l->{secretaria};
    $m->{anos}[-1]{meses} = scalar @{ $l->{escola} } || scalar @{ $l->{secretaria} } || $r->{meses}
      if $r->{escolas};
  }
  return \@lista;
}

# #554 (QS-02 da P5): o fechamento da folha de cada município e ano da UF.
# A base tem uma linha por escola do Censo em funcionamento, e a soma delas
# não dá o total declarado: falta a folha da Secretaria (código 99999999,
# sem escola) e a de escolas que o SIOPE declara e a lista do Censo não tem
# (código novo, escola fechada). As quatro somas fecham: escolas_base +
# secretaria + fora_total = total. Chave: "<codigo_ibge de 6 dígitos>|<ano>".
sub fechamento_folha ($class, $dbh, $uf, $ano_censo) {
  my $rows = eval {
    $dbh->selectall_arrayref(q{
      WITH mun AS (
        SELECT DISTINCT left(co_municipio::text, 6) AS cod6
          FROM clean.censo_escolas WHERE sg_uf = ?
      ), lista AS (
        SELECT co_entidade FROM clean.censo_escolas
         WHERE nu_ano_censo = ? AND tp_situacao_funcionamento = 1 AND sg_uf = ?
      )
      SELECT r.cod6, r.ano::int AS ano,
             CASE WHEN r.cod_inep = 99999999 THEN 'secretaria'
                  WHEN l.co_entidade IS NOT NULL THEN 'base'
                  ELSE 'fora' END AS parte,
             CASE WHEN r.cod_inep = 99999999 OR l.co_entidade IS NOT NULL THEN NULL
                  ELSE r.cod_inep::text END AS inep,
             max(r.escola) AS escola,
             round(sum(r.total))::float8 AS valor,
             -- #579 (QG-01 da P6): a folha inteira por fonte
             coalesce(sum(r.f70), 0)::float8 AS f70,
             coalesce(sum(r.f30), 0)::float8 AS f30,
             coalesce(sum(r.fo), 0)::float8 AS fo
        FROM analytics.mv_folha_mes r   -- #947: da folha agregada
        JOIN mun m ON m.cod6 = r.cod6
        LEFT JOIN lista l ON l.co_entidade = r.cod_inep
       GROUP BY 1, 2, 3, 4
       ORDER BY 1, 2, 3, valor DESC
    }, { Slice => {} }, $uf, $ano_censo, $uf);
  } // [];
  my %f;
  for my $r (@$rows) {
    my $x = $f{"$r->{cod6}|$r->{ano}"} //= { total => 0, escolas_base => 0, secretaria => 0, fora_total => 0, fora => [],
                                             por_fonte => { fundeb_70 => 0, fundeb_30 => 0, outras => 0 } };
    $x->{total} += $r->{valor};
    # #579: a divisão por fonte da folha inteira (escolas, Secretaria e fora da lista)
    $x->{por_fonte}{fundeb_70} += $r->{f70};
    $x->{por_fonte}{fundeb_30} += $r->{f30};
    $x->{por_fonte}{outras}    += $r->{fo};
    if    ($r->{parte} eq 'base')       { $x->{escolas_base} += $r->{valor} }
    elsif ($r->{parte} eq 'secretaria') { $x->{secretaria}   += $r->{valor} }
    else {
      $x->{fora_total} += $r->{valor};
      push @{ $x->{fora} }, { inep => $r->{inep}, escola => $r->{escola}, valor => $r->{valor} };
    }
  }
  for my $x (values %f) { $_ = 0 + sprintf('%.0f', $_) for values %{ $x->{por_fonte} } }
  return \%f;
}

# #580 (QG-02 da P6): a folha por município, num arquivo: uma linha por
# município e ano com folha na UF, com o que a tela da base diz em frases
# (cobertura, fechamento, fontes, salário e piso da rede, carga). Cada
# coluna: [nome, descrição, numérica?].
our @FOLHA_MUNICIPIO_COLUNAS = (
  ['codigo_ibge', 'Código IBGE do município', 0],
  ['municipio', 'Município', 0],
  ['uf', 'UF', 0],
  ['ano', 'Ano (exercício) da folha do SIOPE', 1],
  ['meses_por_escola', 'Meses em que a maior parte do valor declarado está nas escolas (de 1 a 12). Sem nenhum, os meses da Secretaria', 1],
  ['meses_lista_escola', 'Os meses por escola (1 a 12, separados por vírgula)', 0],
  ['meses_lista_secretaria', 'Os meses em que a maior parte do valor está no total da Secretaria, sem escola (1 a 12)', 0],
  ['meses_incompletos', 'Meses com a folha pela metade (menos categorias que o habitual do ano ou menos da metade dos registros de um mês típico). Com a carga registrada, a falta está na própria planilha do SIOPE', 0],
  ['escolas_com_folha', 'Escolas com folha no ano, como o SIOPE declara (pode incluir escola fora da lista do Censo)', 1],
  ['total_declarado', 'Total da folha declarada ao SIOPE no ano, em reais (escolas, Secretaria e fora da lista)', 1],
  ['total_escolas_base', 'Parte do total nas escolas da lista do Censo (as da base de análise), em reais', 1],
  ['total_secretaria', 'Parte do total no código da Secretaria (99999999), sem escola, em reais', 1],
  ['total_fora_lista', 'Parte do total em escolas que o SIOPE declara e a lista do Censo não tem, em reais', 1],
  ['fundeb_70', 'Parte do total paga com a parcela de 70% do Fundeb, em reais. Não é a verificação do mínimo legal: essa conta usa a receita do Fundeb, que não está na base', 1],
  ['fundeb_30', 'Parte do total paga com a parcela de 30% do Fundeb, em reais', 1],
  ['outras_fontes', 'Parte do total paga com outras fontes, em reais', 1],
  ['magisterio_pessoas', 'Profissionais do magistério pagos no ano em toda a folha (escolas e Secretaria), contados pela pessoa', 1],
  ['salario_total_mediana', 'Mediana do salário total por pessoa e mês do magistério, sem dezembro e sem conversão para 40 horas, em reais', 1],
  ['salario_base_mediana', 'Mediana do salário base (vencimento) por pessoa e mês do magistério, sem dezembro, em reais', 1],
  ['carga_comum', 'Carga horária mais comum do magistério no ano', 1],
  ['carga_nao_parece_horas', '"sim" quando a maioria dos pagamentos tem carga abaixo de 20: a carga não parece estar em horas semanais, e as contas por 40 horas não valem', 0],
  ['piso_ano', 'O piso nacional do magistério do ano, por 40 horas semanais. Vazio: ano sem piso cadastrado', 1],
  ['abaixo_piso_rede', 'Profissionais do magistério de toda a folha com o salário base para 40 horas abaixo do piso no mês típico, entre quem recebeu 3 meses ou mais. Não é a verificação legal do piso. Vazio: sem piso ou com a carga fora de horas', 1],
  ['abaixo_piso_so_secretaria', 'Desses, os que estão só no total da Secretaria (o total da Secretaria pode ter pagamentos parciais)', 1],
  ['abaixo_piso_efetivos', 'Dos abaixo do piso, os efetivos, pela situação declarada ao SIOPE (a dos mais meses da pessoa no ano; empate: a do último mês)', 1],
  ['abaixo_piso_temporarios', 'Dos abaixo do piso, os temporários, pela mesma regra', 1],
  ['abaixo_piso_outros', 'Dos abaixo do piso, os de outra situação (outros, cedidos ou sem situação), pela mesma regra', 1],
  ['abaixo_piso_carga_comum', 'Carga horária mais comum de quem fica abaixo do piso (a de cada pessoa é a dos mais meses)', 1],
  ['abaixo_piso_base_mediana', 'Mediana do salário base mensal no mês típico de quem fica abaixo do piso e tem a carga mais comum (abaixo_piso_carga_comum), em reais (a de cada pessoa é a base por 40 h do mês típico x a carga / 40)', 1],
  ['abaixo_piso_diferenca_mensal', 'Quanto falta por mês para pôr todos os abaixo do piso no piso proporcional à carga de cada um, em reais. Sem 13º, férias, encargos nem gratificações; não é o custo legal da adequação', 1],
  ['comparavel_ano_anterior', '"não" quando a folha do magistério do ano não se compara à do ano anterior: o magistério declarado cresceu 50% ou mais ou caiu um terço ou mais (com o ano tão completo quanto o anterior), ou a parte dos pagos só no total da Secretaria mudou 20 pontos ou mais. Pode ser uma mudança na forma de declarar ao SIOPE, e não na rede. Vazio: sem o ano anterior', 0],
  ['data_carga', 'Data em que a planilha do SIOPE foi baixada. Vazio: carga feita antes do registro', 0],
  ['sha256_planilha', 'SHA-256 da planilha do SIOPE baixada nessa carga', 0],
);

sub folha_municipios ($class, $dbh, $uf) {
  my $cob  = $class->cobertura_siope($dbh, $uf);
  my $fech = $class->fechamento_folha($dbh, $uf, $class->anos($dbh)->{censo});
  my %arq;
  my ($manifesto) = eval { $dbh->selectrow_array(
    q{SELECT raw_manifest::text FROM clean.import_metadata WHERE table_name = 'clean.remuneracao_municipal'}) };
  for my $e (@{ (eval { Mojo::JSON::decode_json($manifesto // '[]') }) // [] }) {
    next unless ref $e eq 'HASH' && $e->{cod_municipio} && $e->{ano};
    $arq{"$e->{cod_municipio}|$e->{ano}"} = $e;
  }
  my @abrev = qw(jan fev mar abr mai jun jul ago set out nov dez);
  my @linhas;
  for my $m (@$cob) {
    for my $a (@{ $m->{anos} }) {
      my $k = substr($m->{codigo_ibge}, 0, 6) . "|$a->{ano}";
      my $f = $fech->{$k} // {};
      my $s = $a->{salario_magisterio} // {};
      my $e = $arq{$k} // {};
      push @linhas, [
        $m->{codigo_ibge}, $m->{municipio}, $m->{uf}, $a->{ano}, $a->{meses},
        join(',', @{ $a->{meses_escola} // [] }), join(',', @{ $a->{meses_secretaria} // [] }),
        join(', ', map { $abrev[ $_->{mes} - 1 ] } @{ $a->{incompletos} // [] }),
        $a->{escolas}, $f->{total}, $f->{escolas_base}, $f->{secretaria}, $f->{fora_total},
        @{ $f->{por_fonte} // {} }{qw(fundeb_70 fundeb_30 outras)},
        $s->{pessoas}, $s->{total}, $s->{base}, $s->{carga_comum},
        ($s->{carga_suspeita} && ${ $s->{carga_suspeita} } ? 'sim' : ''),
        $s->{piso}, $s->{abaixo_piso}, $s->{abaixo_piso_so_secretaria},
        @{ $s->{abaixo_piso_situacao} // {} }{qw(efetivo temporario outros)},
        @{ $s->{abaixo_piso_perfil} // {} }{qw(carga base)}, $s->{abaixo_piso_diferenca_mensal},
        ($s->{comparacao_ano_anterior} ? (${ $s->{comparacao_ano_anterior}{comparavel} } ? 'sim' : 'não') : undef),
        (defined $e->{baixado_em} ? substr($e->{baixado_em}, 0, 10) : undef), $e->{sha256},
      ];
    }
  }
  my @cab = map { $_->[0] } @FOLHA_MUNICIPIO_COLUNAS;
  my @num = map { $_->[2] } @FOLHA_MUNICIPIO_COLUNAS;
  return (\@cab, \@linhas, \@num);
}

# #696 (épico #689): a síntese do contexto do IDEB de todas as redes da UF
# (analytics.contexto_ideb_redes, #695): uma linha por rede, etapa e fator.
our @CONTEXTO_REDES_COLUNAS = (
  ['codigo_ibge', 'Código IBGE do município (a rede municipal)', 0],
  ['municipio', 'Nome do município', 0],
  ['uf', 'UF', 0],
  ['porte_municipio', 'Classe de tamanho da população do IBGE', 0],
  ['etapa', 'Etapa do IDEB: anos_iniciais ou anos_finais', 0],
  ['fator', 'O fator comparado com o IDEB das escolas da rede (renda_media, pct_preta, pct_analfabeto_15mais, pct_esgoto_inadequado, inse, pct_brancos_matricula, distorcao, pct_doc_licenciatura, infraestrutura)', 0],
  ['n_escolas', 'Escolas da rede com IDEB e com o fator', 1],
  ['rho_spearman', 'Correlação de Spearman entre o fator e o IDEB das escolas da rede (−1 a +1)', 1],
  ['pearson', 'Correlação de Pearson', 1],
  ['ic95_inferior', 'Limite inferior do intervalo de 95% do ρ (bootstrap de 1.000 reamostragens das escolas)', 1],
  ['ic95_superior', 'Limite superior do intervalo de 95% do ρ', 1],
  ['tipo', 'positiva | negativa | nula (o intervalo cruza o zero) | sem_dado | sem_variacao', 0],
  ['direcao_esperada', 'Direção que a literatura espera: 1 (sobe com o IDEB) ou -1 (desce)', 1],
  ['edicao_ideb', 'Edição do IDEB', 1],
  ['rho_parcial_inse', 'Correlação parcial de Spearman do fator com o IDEB, controlando o INSE da escola (o fator além do nível socioeconômico, #707). Vazio para o próprio INSE ou sem o mínimo de escolas', 1],
  ['ic95_parcial_inferior', 'Limite inferior do intervalo de 95% da correlação parcial', 1],
  ['ic95_parcial_superior', 'Limite superior do intervalo de 95% da correlação parcial', 1],
  ['n_escolas_parcial', 'Escolas da rede com o fator, o IDEB e o INSE', 1],
  ['tipo_parcial', 'resiste (o intervalo não cruza o zero, mesmo sinal) | some (cruza o zero) | inverte | nula_antes (a relação simples já era nula) | sem_dado', 0],
  ['no_limite', 'O intervalo de 95% do ρ encosta no zero (uma ponta a menos de 0,03): o tipo pode mudar com outra reamostragem. sim ou não (#708)', 0],
  ['no_limite_parcial', 'O intervalo de 95% da parcial encosta no zero. sim ou não (#708)', 0],
  ['versao_contexto', 'Versão do método do contexto do IDEB', 0],
  ['calculado_em', 'Quando a síntese da rede foi calculada', 0],
);

sub contexto_redes ($class, $dbh, $uf) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', undef, $uf, $EduMaps::Model::ContextoIdeb::VERSAO_REDES);
    SELECT codigo_ibge, municipio, uf, porte, etapa, fator, n, rho::float8, pearson::float8, ic_inf::float8, ic_sup::float8,
           tipo, esperado, edicao_ideb, rho_parcial::float8, ic_parcial_inf::float8, ic_parcial_sup::float8, n_parcial, tipo_parcial,
           CASE WHEN no_limite THEN 'sim' WHEN no_limite IS NOT NULL THEN 'não' END,
           CASE WHEN no_limite_parcial THEN 'sim' WHEN no_limite_parcial IS NOT NULL THEN 'não' END,
           versao, to_char(computado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD HH24:MI')
      FROM analytics.contexto_ideb_redes
     WHERE uf = ? AND versao = ?
     ORDER BY municipio, codigo_ibge, etapa, fator
    SQL
  return ([ map { $_->[0] } @CONTEXTO_REDES_COLUNAS ], $rows, [ map { $_->[2] } @CONTEXTO_REDES_COLUNAS ]);
}

# #782 (DS-05 da P4): o dinheiro da educação de todos os municípios da UF
# num exercício, uma linha por rede municipal. Sai dos mesmos modelos das
# telas (comparação de redes e página pública do município), para os números
# serem os mesmos. Cada bloco só com o dado do próprio exercício: sem ele, as
# colunas ficam vazias (ausência, nunca zero). A base pública é uma UF e um
# exercício por vez (decisão de 2026-11-16); a série fica para a assinatura.
our @DINHEIRO_MUNICIPIO_COLUNAS = (
  # [coluna, descrição, numérica, fonte]
  ['codigo_ibge', 'Código IBGE do município (a rede municipal)', 0, 'IBGE'],
  ['municipio', 'Nome do município', 0, 'IBGE'],
  ['uf', 'UF', 0, 'IBGE'],
  ['porte_municipio', 'Classe de tamanho da população do IBGE', 0, 'IBGE'],
  ['amazonia_legal', 'O município está na Amazônia Legal (lista do IBGE): sim ou não', 0, 'IBGE'],
  ['matriculas_rede', 'Matrículas da rede municipal no Censo Escolar (escolas municipais em funcionamento): o denominador do "por aluno"', 1, 'Censo Escolar (INEP)'],
  ['exercicio', 'O exercício (ano) de todos os blocos da linha', 1, ''],
  ['mde_pct', 'Percentual aplicado em manutenção e desenvolvimento do ensino (MDE) declarado no exercício fechado (mínimo legal 25%)', 1, 'SICONFI, RREO Anexo 14 (Tesouro Nacional)'],
  ['mde_marca', 'cumpre | na_margem (até 1 ponto acima do mínimo) | abaixo | fora_do_plausivel (fora de 0 a 60%: erro de declaração, não conta como abaixo) | nao_declarado; vazio: a UF sem os mínimos fechados no exercício', 0, 'Método dos mínimos do EduMaps (a versão em metodo_minimos)'],
  ['fundeb70_pct', 'Percentual do Fundeb aplicado na remuneração dos profissionais da educação (mínimo legal 70%)', 1, 'SICONFI, RREO Anexo 14 (Tesouro Nacional)'],
  ['fundeb70_marca', 'cumpre | na_margem | abaixo | fora_do_plausivel (fora de 0 a 150%) | nao_declarado; vazio: a UF sem os mínimos fechados no exercício', 0, 'Método dos mínimos do EduMaps (a versão em metodo_minimos)'],
  ['metodo_minimos', 'Versão citável do método dos mínimos', 0, 'EduMaps (/fontes)'],
  # #906 (FU-01): o Fundeb do exercício, com a mesma regra da página do município
  ['fundeb_exercicio', 'O Fundeb do exercício (R$): a receita realizada do DCA ou, sem ela, a base dos 70% declarada no RREO (o valor aplicado na remuneração sobre o percentual), que pode não incluir toda a complementação da União; vazio sem os dois', 1, 'SICONFI (DCA Anexo I-C ou RREO Anexo 14), método dos mínimos'],
  ['fundeb_origem', 'dca | base_declarada; vazio sem o Fundeb', 0, 'Método dos mínimos do EduMaps (a versão em metodo_minimos)'],
  ['complementacao_uniao', 'A complementação da União ao Fundeb no exercício (R$): o DCA ou, sem ele, os repasses da CGU', 1, 'SICONFI (DCA) ou CGU'],
  ['parte_uniao_fundeb_pct', 'A complementação sobre o Fundeb do exercício (%), só com a receita do DCA (a base declarada pode não incluir toda a complementação)', 1, 'EduMaps'],
  ['repasse_federal_total', 'Transferências da União ao município na função Educação no ano (R$; o snapshot mais recente de cada período)', 1, 'CGU, Portal da Transparência'],
  ['repasse_federal_por_aluno', 'O repasse federal do ano dividido pelas matrículas da rede municipal (R$)', 1, 'CGU e Censo Escolar'],
  ['complementacao_fundeb_por_aluno', 'A complementação da União ao Fundeb (programa FUNDEB) por matrícula da rede municipal (R$)', 1, 'CGU e Censo Escolar'],
  ['repasse_vs_mediana_porte_pct', 'Diferença do repasse por aluno para a mediana das redes do mesmo porte na UF (%; vazio com menos de 3 redes no porte)', 1, 'EduMaps'],
  ['programas_sem_registro', 'Programas contínuos (PNAE, PNATE, PDDE, FUNDEB) sem nenhum registro no ano, entre anos com registro: lacuna no dado, não prova de corte', 0, 'CGU, Portal da Transparência'],
  ['execucao_bimestre', 'Último bimestre carregado da execução no exercício (6 = exercício fechado; antes disso, ano em curso, sem alerta)', 1, 'SICONFI, RREO Anexo 02 (Tesouro Nacional)'],
  ['dotacao_atualizada', 'Dotação atualizada da função Educação (R$)', 1, 'SICONFI, RREO Anexo 02'],
  ['empenhado', 'Valor empenhado na função Educação (R$)', 1, 'SICONFI, RREO Anexo 02'],
  ['pago', 'Valor pago na função Educação (R$; vazio sem o DCA)', 1, 'SICONFI, DCA Anexo I-E'],
  ['pct_pago', 'Pago sobre a dotação atualizada (%)', 1, 'EduMaps'],
  ['alertas_execucao', 'Quantas linhas (a Educação ou uma subfunção) têm alerta de execução baixa (pago abaixo do limite da dotação) ou nula (dotação sem empenho), no exercício fechado', 1, 'Método execucao-v1 do EduMaps'],
  ['metodo_execucao', 'Versão citável do método da execução', 0, 'EduMaps (/fontes)'],
  ['escolas_municipais', 'Escolas municipais em funcionamento (Censo Escolar mais recente)', 1, 'Censo Escolar (INEP)'],
  ['escolas_com_dado_fnde', 'Delas, com a prestação de contas do PDDE consultada no FNDE', 1, 'FNDE, PDDE Info'],
  ['escolas_pendencia_uex', 'Escolas com pendência da UEx (a associação da escola) na prestação de contas do PDDE', 1, 'FNDE, PDDE Info'],
  ['escolas_pendencia_eex', 'Escolas com pendência da EEx/EM (a prefeitura ou secretaria) na prestação de contas do PDDE', 1, 'FNDE, PDDE Info'],
);

# Os exercícios dos mínimos da UF (os fechados) e o padrão, para a tela.
sub dinheiro_exercicios ($class, $dbh, $uf) {
  require EduMaps::Model::Redes;
  require EduMaps::Model::MinimosEducacao;
  my (undef, $redes) = EduMaps::Model::Redes->redes_municipais_uf($dbh, $uf);
  my $min = EduMaps::Model::MinimosEducacao->redes($dbh, $redes);
  return { exercicio => $min->{exercicio}, exercicios => $min->{exercicios} };
}

sub dinheiro_municipios ($class, $dbh, $uf, $exercicio = undef, $limite = undef) {
  require EduMaps::Model::Redes;
  require EduMaps::Model::MinimosEducacao;
  require EduMaps::Model::ExecucaoEducacao;
  require EduMaps::Model::PddePrestacao;
  my $E = 'EduMaps::Model::ExecucaoEducacao';
  $limite //= $EduMaps::Model::ExecucaoEducacao::LIMITE_PAGO;
  my (undef, $redes) = EduMaps::Model::Redes->redes_municipais_uf($dbh, $uf);
  my $min = EduMaps::Model::MinimosEducacao->redes($dbh, $redes, $exercicio);
  $exercicio //= $min->{exercicio};
  my @cab = map { $_->[0] } @DINHEIRO_MUNICIPIO_COLUNAS;
  my @num = map { $_->[2] } @DINHEIRO_MUNICIPIO_COLUNAS;
  return (\@cab, [], \@num, undef) unless defined $exercicio;
  # cada bloco só no próprio exercício (os modelos caem no padrão sem dado)
  my %min = ($min->{exercicio} // 0) == $exercicio ? map { ($_->{codigo_ibge} => $_) } @{ $min->{redes} } : ();
  my $rep = EduMaps::Model::Redes->repasse_federal($dbh, $uf, $exercicio);
  my $rep_ok = ($rep->{ano} // 0) == $exercicio;
  my %rep = map { ($_->{codigo_ibge} => $_) } @{ $rep->{redes} };
  my %lac;
  push @{ $lac{ $_->{codigo_ibge} } }, $_->{programa} for grep { $_->{ano} == $exercicio } @{ $rep->{lacunas} // [] };
  # as pendências no FNDE, das escolas municipais em funcionamento (as da
  # página pública do município, #779), numa consulta só
  my $esc = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $uf);
    SELECT co_municipio::text AS codigo_ibge, co_entidade::bigint AS cod_inep FROM clean.censo_escolas
     WHERE sg_uf = ? AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1
       AND nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas)
    SQL
  my $pend = EduMaps::Model::PddePrestacao->_pendencias($dbh, [ map { $_->{cod_inep} } @$esc ]);
  my %f;
  for my $e (@$esc) {
    my $n = $f{ $e->{codigo_ibge} } //= { escolas => 0, com_dado => 0, uex => 0, eex => 0 };
    $n->{escolas}++;
    my $x = $pend->{ $e->{cod_inep} } or next;
    $n->{com_dado}++;
    $n->{uex}++ if $x->{uex};
    $n->{eex}++ if $x->{eex};
  }
  my @linhas;
  for my $r (sort { $a->{municipio} cmp $b->{municipio} || $a->{codigo_ibge} cmp $b->{codigo_ibge} } @$redes) {
    my $c = "$r->{codigo_ibge}";
    my $m = $min{$c};
    my $p = $rep_ok ? $rep{$c} : undef;
    my $x = $E->por_ente($dbh, sprintf('%07d', $c), $exercicio, $limite);
    my $t = $x ? $x->{total} : undef;
    my $fn = $f{$c} // { escolas => 0, com_dado => 0, uex => 0, eex => 0 };
    push @linhas, [
      $c, $r->{municipio}, $uf, $r->{porte},
      (($rep{$c} && ${ $rep{$c}{amazonia_legal} }) ? 'sim' : 'não'),
      $r->{matriculas}, $exercicio,
      ($m ? ($m->{mde}{pct}, $m->{mde}{marca}, $m->{fundeb_70}{pct}, $m->{fundeb_70}{marca}) : (undef, undef, undef, undef)),
      $EduMaps::Model::MinimosEducacao::METODO,
      ($m && $m->{fundeb} ? @{ $m->{fundeb} }{qw(valor origem complementacao parte_uniao_pct)} : (undef, undef, undef, undef)),
      ($p ? @$p{qw(repasse_total repasse_por_aluno complementacao_fundeb_por_aluno repasse_vs_mediana_porte)} : (undef) x 4),
      ($rep_ok && $lac{$c} ? join(', ', @{ $lac{$c} }) : undef),
      ($x ? $x->{bimestre} : undef),
      ($t ? @$t{qw(dotacao_atualizada empenhado pago pct_pago)} : (undef) x 4),
      ($x ? scalar @{ $x->{alertas} } : undef),
      $EduMaps::Model::ExecucaoEducacao::METODO,
      @$fn{qw(escolas com_dado uex eex)},
    ];
  }
  return (\@cab, \@linhas, \@num, $exercicio);
}

sub dinheiro_municipios_dicionario ($class) {
  return ([qw(coluna descricao fonte)], [ map { [ @$_[0, 1, 3] ] } @DINHEIRO_MUNICIPIO_COLUNAS ]);
}

sub contexto_redes_dicionario ($class) {
  return ([qw(coluna descricao fonte)],
    [ map { [ $_->[0], $_->[1], 'Contexto do IDEB do EduMaps' ] } @CONTEXTO_REDES_COLUNAS ]);
}

sub folha_municipios_dicionario ($class) {
  return ([qw(coluna descricao fonte)],
    [ map { [ $_->[0], $_->[1], 'Folha de pagamento da educação (SIOPE) (FNDE)' ] } @FOLHA_MUNICIPIO_COLUNAS ]);
}

# #512 (QZ-01): o ano padrão da folha para a UF: o último ano com 12 meses
# em algum município da UF com escolas; sem ano completo, o mais recente com
# escolas; UF sem folha por escola: undef.
sub siope_padrao_uf ($class, $cobertura) {
  my %meses;
  for my $m (@$cobertura) {
    for my $a (grep { $_->{escolas} > 0 } @{ $m->{anos} }) {
      $meses{ $a->{ano} } = $a->{meses} if ($meses{ $a->{ano} } // 0) < $a->{meses};
    }
  }
  my @anos = sort { $b <=> $a } keys %meses;
  my ($completo) = grep { $meses{$_} >= 12 } @anos;
  return defined $completo ? 0 + $completo : @anos ? 0 + $anos[0] : undef;
}

# #512 (QZ-01): escolas do recorte com folha, por ano.
sub contar_folha ($class, $dbh, $recorte) {
  my $anos = $class->anos($dbh);
  return {} unless defined $anos->{censo};
  my ($where, @b) = _where($recorte, $anos->{censo});
  my $rows = eval {
    $dbh->selectall_arrayref(qq{
      SELECT r.ano, count(DISTINCT e.co_entidade)
        FROM clean.censo_escolas e
        JOIN analytics.folha_escola_ano r ON r.cod_inep = e.co_entidade   -- #963: não a folha inteira
       WHERE $where
       GROUP BY 1
    }, undef, @b);
  } // [];
  return { map { ($_->[0] => 0 + $_->[1]) } @$rows };
}

# Recorte: { uf (obrigatória), codigo_ibge?, rede? } → (sql, binds) do WHERE.
sub _where ($recorte, $ano_censo) {
  my $uf = $recorte->{uf} // croak 'UF obrigatória';
  croak "UF inválida: $uf" unless grep { $_ eq $uf } @UFS;
  my @w = ('e.nu_ano_censo = ?', 'e.tp_situacao_funcionamento = 1', 'e.sg_uf = ?');
  my @b = ($ano_censo, $uf);
  if (defined $recorte->{codigo_ibge}) {
    push @w, 'e.co_municipio = ?';
    push @b, 0 + $recorte->{codigo_ibge};
  }
  if (defined $recorte->{rede}) {
    my $deps = $REDE_SQL{ $recorte->{rede} } or croak "Rede inválida: $recorte->{rede}";
    push @w, 'e.tp_dependencia IN (' . join(',', @$deps) . ')';
  }
  return (join(' AND ', @w), @b);
}

sub contar ($class, $dbh, $recorte) {
  my $anos = $class->anos($dbh);
  return 0 unless defined $anos->{censo};
  my ($where, @b) = _where($recorte, $anos->{censo});
  my ($n) = $dbh->selectrow_array("SELECT count(*) FROM clean.censo_escolas e WHERE $where", undef, @b);
  return 0 + $n;
}

# Descrição de ano_ideb (#444, BA-01): o IDEB é cruzado com o Censo mais
# recente (o único carregado), e o dicionário diz. #514 (QY-01): a ressalva
# vale sempre que os anos forem diferentes, inclusive na edição mais recente
# do IDEB (2023 contra o Censo 2025), não só numa edição antiga.
sub _anos_por_extenso ($n) {
  my %ext = (1 => 'um ano', 2 => 'dois anos', 3 => 'três anos', 4 => 'quatro anos');
  return $ext{$n} // "$n anos";
}

sub descricao_ano_ideb ($class, $anos, $ano_ideb) {
  my $censo = $anos->{censo};
  return 'Edição do IDEB/SAEB'
    if !defined $ano_ideb || !defined $censo || $ano_ideb == $censo;
  my $dist = abs($censo - $ano_ideb);
  my $quando = $censo > $ano_ideb ? 'depois' : 'antes';
  my $texto = "Edição do IDEB/SAEB ($ano_ideb), cruzada com o Censo Escolar $censo ("
    . _anos_por_extenso($dist) . " $quando): a lista de escolas, a infraestrutura e a docência são de $censo";
  return $texto . ', e as escolas fechadas depois de ' . $ano_ideb . ' não entram. '
    . "Num modelo, o que vem do Censo foi medido depois do IDEB" if $censo > $ano_ideb;
  return $texto;
}

# #514 (QY-01): o INSE sai do questionário do SAEB; com o IDEB na base, diz
# se a edição é a mesma.
sub descricao_ano_inse ($class, $anos, $ano_ideb, $com_ideb) {
  my $inse = $anos->{inse};
  return 'Edição do SAEB do INSE' unless $com_ideb && defined $inse && defined $ano_ideb;
  return "Edição do SAEB do INSE ($inse), a mesma do IDEB" if $inse == $ano_ideb;
  return "Edição do SAEB do INSE ($inse), diferente da edição do IDEB ($ano_ideb): "
    . 'o INSE só existe na edição mais recente carregada';
}

# Colunas e blocos efetivos, na ordem do catálogo, mais as colunas de versão.
sub colunas ($class, $blocos, $anos, $ano_ideb, $ano_siope = undef) {
  my %quer = map { $_ => 1 } @$blocos;
  my @b = grep { $_->{fixo} || $quer{ $_->{id} } } @{ _blocos() };
  my @versao = (['ano_censo', $anos->{censo}, 'Ano do Censo Escolar', 'censo']);
  push @versao, ['ano_ideb', $ano_ideb, $class->descricao_ano_ideb($anos, $ano_ideb), 'ideb'] if $quer{desempenho};
  push @versao, ['ano_inse', $anos->{inse}, $class->descricao_ano_inse($anos, $ano_ideb, $quer{desempenho}), 'inse'] if $quer{inse};
  push @versao, ['ano_populacao', $anos->{populacao}, 'Ano da estimativa de população', 'ibge_populacao'] if $quer{porte};
  push @versao, ['ano_populacao_idade', $anos->{populacao_idade},
    'Ano do Censo Demográfico da população por idade (populacao_0_3 e populacao_4_5), anterior ao das matrículas', 'ibge_populacao_idade'] if $quer{porte};
  push @versao, ['versao_indice', $anos->{indices}, 'Versão da fórmula dos índices do EduMaps (o histórico está em Fontes e metodologia)', 'indices_edumaps'] if $quer{indices};
  push @versao, ['ano_siope', $ano_siope, 'Ano (exercício) da folha do SIOPE', 'siope'] if $quer{remuneracao};
  if ($quer{contexto}) {   # #696
    push @versao, ['ano_setores', 2022, 'Ano do Censo Demográfico dos setores censitários', 'ibge_setores'];
    push @versao, ['ano_distorcao', $anos->{distorcao_para}{ $ano_ideb // '' } // $anos->{distorcao}, 'Ano da distorção idade-série (o mais próximo da edição do IDEB)', 'censo'];
    push @versao, ['versao_contexto', $EduMaps::Model::ContextoIdeb::VERSAO_REDES, 'Versão do método do contexto do IDEB (o histórico está em Fontes e metodologia)', 'contexto_ideb_edumaps'];
  }
  return (\@b, \@versao);
}

# Linhas da base: (cabeçalho, linhas como arrays, números como números).
sub linhas ($class, $dbh, $recorte, $blocos, $ano_ideb = undef, $ano_siope = undef) {
  my $anos = $class->anos($dbh);
  return ([], []) unless defined $anos->{censo};
  my ($bl, $versao) = $class->colunas($blocos, $anos, $ano_ideb, $ano_siope);
  my %tem = map { $_->{id} => 1 } @$bl;

  my ($where, @wb) = _where($recorte, $anos->{censo});
  my @sel = map { my $b = $_; map { "$_->[1] AS \"$_->[0]\"" } @{ $b->{colunas} } } @$bl;
  my @num = map { my $b = $_; map { $_->[3] } @{ $b->{colunas} } } @$bl;

  my ($joins, @jb) = ('');
  if ($tem{docencia}) {
    $joins .= ' LEFT JOIN clean.censo_docentes d ON d.co_entidade = e.co_entidade AND d.nu_ano_censo = e.nu_ano_censo';
  }
  if ($tem{desempenho}) {
    my @piv;
    for my $e (@ETAPAS) {
      for my $m (@MEDIDAS_IDEB) {
        push @piv, "max($m->[1]) FILTER (WHERE etapa = '$e->[1]')::float8 AS $m->[0]_$e->[0]";
      }
    }
    $joins .= ' LEFT JOIN (SELECT id_escola, ' . join(', ', @piv)
      . ' FROM clean.ideb_notas_escolas WHERE ano = ? AND sg_uf = ? GROUP BY id_escola) i ON i.id_escola = e.co_entidade';
    push @jb, $ano_ideb, $recorte->{uf};
  }
  if ($tem{inse}) {
    $joins .= ' LEFT JOIN clean.inse x ON x.id_escola = e.co_entidade AND x.nu_ano_saeb = ?';
    push @jb, $anos->{inse} // -1;
  }
  if ($tem{matriculas}) {
    $joins .= ' LEFT JOIN clean.censo_matriculas mm ON mm.co_entidade = e.co_entidade AND mm.nu_ano_censo = e.nu_ano_censo';
  }
  if ($tem{indices}) {
    $joins .= ' LEFT JOIN clean.mv_escolas_scores s ON s.co_entidade = e.co_entidade AND s.nu_ano_censo = e.nu_ano_censo'
            . ' LEFT JOIN clean.censo_matriculas mt ON mt.co_entidade = e.co_entidade AND mt.nu_ano_censo = e.nu_ano_censo'
            . ' LEFT JOIN clean.censo_gestor gs ON gs.co_entidade = e.co_entidade AND gs.nu_ano_censo = e.nu_ano_censo';
  }
  if ($tem{remuneracao}) {
    $joins .= " LEFT JOIN ($SQL_FOLHA) f ON f.cod_inep = e.co_entidade";
    push @jb, $class->piso_magisterio($ano_siope // -1),   # #563: o piso do ano (ou vazio)
              $ano_siope // -1;                              # #963: o ano da folha
    # #572 (QI-02 da P3): a carga mais comum do município no ano e se ela não
    # parece em horas (as contas por 40 horas ficam vazias). Códigos de 6
    # dígitos e números vêm do banco; validados antes de entrar no SQL.
    my $sal = $class->salario_rede($dbh);
    my @cm;
    for my $k (sort keys %$sal) {
      my ($c6, $a) = split /\|/, $k;
      next unless defined $ano_siope && $a == $ano_siope && $c6 =~ /^\d{6}$/;
      my $carga = $sal->{$k}{carga_comum};
      push @cm, sprintf("('%s', %s, %s)", $c6, (defined $carga && $carga =~ /^[\d.]+$/ ? $carga : 'NULL'),
        (${ $sal->{$k}{carga_suspeita} } ? 'true' : 'false'));
    }
    $joins .= ' LEFT JOIN (' . (@cm ? 'VALUES ' . join(', ', @cm)
                                    : 'SELECT NULL::text, NULL::float8, NULL::boolean WHERE false')
            . ') AS cm(cod6, carga, suspeita) ON cm.cod6 = left(e.co_municipio::text, 6)';
    # #557: os meses incompletos do município no ano da folha
    $joins .= " LEFT JOIN (SELECT cod6, string_agg((ARRAY['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'])[mes], ', ' ORDER BY mes) AS meses FROM ($SQL_MESES) q WHERE ano = ? GROUP BY cod6) mi"
            . ' ON mi.cod6 = left(e.co_municipio::text, 6)';
    push @jb, undef, undef, $ano_siope // -1;
    # #1122 (EQ-02): a equipe da escola no mês de referência da rede
    $joins .= ' LEFT JOIN (SELECT q.cod_inep, q.mes, q.pessoas, q.temporarios, q.multi_escola'
            . ' FROM analytics.folha_equipe_escola q JOIN analytics.folha_mes_ref m ON m.cod6 = q.cod6 AND m.ano = q.ano AND m.mes = q.mes'
            . ' WHERE q.ano = ? AND q.cod_inep <> 99999999) eq ON eq.cod_inep = e.co_entidade';
    push @jb, $ano_siope // -1;
    # #1139 (BE-01): os efetivos da rede no mês de referência; só a escola municipal
    $joins .= ' LEFT JOIN (SELECT r.cod6, r.magisterio, r.magisterio_efetivos, r.nao_docentes, r.nao_docentes_efetivos,'
            . ' (r.pessoas > 0 AND 2 * r.sem_vinculo > r.pessoas) AS incerto'
            . ' FROM analytics.folha_efetivos_rede r JOIN analytics.folha_mes_ref m ON m.cod6 = r.cod6 AND m.ano = r.ano AND m.mes = r.mes'
            . ' WHERE r.ano = ?) ef ON ef.cod6 = left(e.co_municipio::text, 6) AND e.tp_dependencia = 3';
    push @jb, $ano_siope // -1;
  }
  if ($tem{contexto}) {   # #696
    my $ano_dist = $anos->{distorcao_para}{ $ano_ideb // '' } // $anos->{distorcao} // -1;
    $joins .= ' LEFT JOIN analytics.escola_territorio ts ON ts.co_entidade = e.co_entidade AND ts.nu_ano_censo = e.nu_ano_censo'
            . ' LEFT JOIN clean.censo_matriculas mc ON mc.co_entidade = e.co_entidade AND mc.nu_ano_censo = e.nu_ano_censo'
            . " LEFT JOIN (SELECT cod_inep, max(distorcao) FILTER (WHERE etapa = 'ai')::float8 AS ai, max(distorcao) FILTER (WHERE etapa = 'af')::float8 AS af"
            . ' FROM clean.inep_distorcao_escola WHERE ano = ? GROUP BY cod_inep) dz ON dz.cod_inep = e.co_entidade'
            . ' LEFT JOIN LATERAL (SELECT avg(valor)::float8 AS infra FROM analytics.escola_indicadores_meta'
            . " WHERE cod_inep = e.co_entidade AND codigo IN ('infra_quadra','infra_biblioteca','infra_lab_informatica','infra_lab_ciencias','infra_internet_alunos')"
            . ' HAVING count(*) = 5) ic ON true';
    push @jb, $ano_dist;
  }
  if ($tem{porte}) {
    $joins .= ' LEFT JOIN clean.populacao_municipal pm ON pm.codigo_ibge = e.co_municipio::text'
            . ' LEFT JOIN clean.populacao_idade pi ON pi.codigo_ibge = e.co_municipio::text'
            . ' AND pi.ano = (SELECT max(ano) FROM clean.populacao_idade)';
  }

  my $sql = 'SELECT ' . join(', ', @sel) . " FROM clean.censo_escolas e $joins WHERE $where"
          . ' ORDER BY e.no_municipio, e.no_entidade, e.co_entidade';
  my $rows = $dbh->selectall_arrayref($sql, undef, @jb, @wb);

  my @cab = ((map { my $b = $_; map { $_->[0] } @{ $b->{colunas} } } @$bl), map { $_->[0] } @$versao);
  my @v = map { $_->[1] } @$versao;
  my @out = map {
    my $r = $_;
    [ (map { $num[$_] && defined $r->[$_] ? 0 + $r->[$_] : $r->[$_] } 0 .. $#$r), @v ]
  } @$rows;
  return (\@cab, \@out, [ @num, map { $_->[0] =~ /^versao_/ ? 0 : 1 } @$versao ]);   # #696: versao_contexto também é texto
}

# Nome da fonte no dicionário: "nome (órgão)"; base própria sem o órgão
# repetido (#467, RZ-02: era "Índices do EduMaps (EduMaps)").
sub _fonte_nome ($f) { $f->{proprio} ? $f->{nome} : "$f->{nome} ($f->{orgao})" }

# Dicionário: uma linha por coluna da base, com a fonte e o link oficial.
sub dicionario ($class, $dbh, $blocos, $ano_ideb = undef, $ano_siope = undef) {
  my $anos = $class->anos($dbh);
  my ($bl, $versao) = $class->colunas($blocos, $anos, $ano_ideb, $ano_siope);
  my %fonte = map { $_->{id} => $_ } @EduMaps::Fontes::CATALOGO;
  my %ano = (censo => $anos->{censo}, ideb => $ano_ideb, inse => $anos->{inse}, ibge_populacao => $anos->{populacao},
             ibge_populacao_idade => $anos->{populacao_idade},
             indices_edumaps => $anos->{censo}, siope => $ano_siope,
             ibge_setores => 2022, contexto_ideb_edumaps => $EduMaps::Model::ContextoIdeb::VERSAO_REDES);   # #696
  my @linhas;
  for my $b (@$bl) {
    for my $c (@{ $b->{colunas} }) {
      # Coluna de outra fonte que a do bloco (#533: a população por idade no Porte).
      my $id = $c->[4] // $b->{fonte};
      my $f = $fonte{$id};
      push @linhas, [ $c->[0], $c->[2], $b->{label}, _fonte_nome($f), $ano{$id}, $f->{url} ];
    }
  }
  for my $v (@$versao) {
    my $f = $fonte{ $v->[3] };
    push @linhas, [ $v->[0], $v->[2], 'Versão dos dados', _fonte_nome($f), $v->[1], $f->{url} ];
  }
  return ([qw(coluna descricao bloco fonte ano url_fonte)], \@linhas);
}

# CSV para o Excel em PT-BR: ';', BOM, CRLF e vírgula decimal nos números.
sub csv ($class, $cab, $linhas, $num = []) {
  my $q = sub ($v) {
    return '' unless defined $v;
    $v = "$v";
    return $v =~ /[";\n\r]/ ? '"' . ($v =~ s/"/""/gr) . '"' : $v;
  };
  # Inteiro sai inteiro (população de 12 milhões não vira 1,2e+07).
  my $n = sub ($v) {
    return undef unless defined $v;
    return sprintf('%d', $v) if $v == int($v) && abs($v) < 1e15;
    return sprintf('%.6g', $v) =~ s/\./,/r;
  };
  # Coordenada (#452): 6 casas fixas (cerca de 0,1 m); 6 dígitos
  # significativos cortariam -10,123456 em -10,1235 (cerca de 11 m).
  my $coord = sub ($v) { defined $v ? sprintf('%.6f', $v) =~ s/\./,/r : undef };
  my @out = (join ';', map { $q->($_) } @$cab);
  for my $l (@$linhas) {
    push @out, join ';', map {
      my $f = $num->[$_] // 0;
      $q->($f eq 'coord' ? $coord->($l->[$_]) : $f ? $n->($l->[$_]) : $l->[$_])
    } 0 .. $#$l;
  }
  return "\x{FEFF}" . join("\r\n", @out) . "\r\n";
}

1;
