package EduMaps::Ingestion::Job::CensoEscolasSerie;
use Mojo::Base 'EduMaps::Ingestion::Job::CensoMatriculasSerie', -signatures;
use utf8;

# ============================================================================
# A série das escolas para a conferência do Censo (#1030, OP-04)
# ============================================================================
#
# Lê o mesmo arquivo por escola dos microdados do Censo Escolar
# (`microdados_ed_basica_AAAA.csv`) e grava, de UMA edição, a infraestrutura,
# as salas, os computadores para alunos, os docentes e as turmas em
# clean.censo_escolas_serie. A leitura e a gravação são as da série das
# matrículas (#773): só a tabela e as colunas mudam.
#
#   perl ingestion_runner.pl --job=CensoEscolasSerie --arg ano=2024 \
#     --arg csv=raw/censo_escolar/2024/microdados_ed_basica_2024.csv

has job_name    => 'CensoEscolasSerie';
has description => 'Censo Escolar (INEP): infraestrutura, docentes e turmas por escola, uma edição por vez (#1030)';
has schedule    => 'manual';

our @COLUNAS = qw(
  TP_SITUACAO_FUNCIONAMENTO IN_AGUA_POTAVEL IN_ENERGIA_INEXISTENTE IN_ESGOTO_INEXISTENTE
  IN_BANHEIRO IN_BANHEIRO_PNE IN_COZINHA IN_ALIMENTACAO IN_BIBLIOTECA IN_SALA_LEITURA
  IN_BIBLIOTECA_SALA_LEITURA IN_LABORATORIO_CIENCIAS IN_LABORATORIO_INFORMATICA
  IN_QUADRA_ESPORTES IN_REFEITORIO IN_PATIO_COBERTO IN_INTERNET IN_INTERNET_ALUNOS
  IN_BANDA_LARGA IN_ACESSIBILIDADE_INEXISTENTE IN_ACESSIBILIDADE_RAMPAS
  QT_SALAS_UTILIZADAS QT_DESKTOP_ALUNO QT_COMP_PORTATIL_ALUNO
  QT_DOC_BAS QT_TUR_BAS QT_TUR_INF QT_TUR_FUND QT_TUR_MED QT_TUR_EJA
);

sub tabela  ($self) { 'clean.censo_escolas_serie' }
sub colunas ($self) { @COLUNAS }
sub resumo  ($self) { 'infraestrutura, salas, computadores, docentes e turmas' }

1;
