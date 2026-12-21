package EduMaps::Ingestion::Job::CensoMatriculasSerie;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
use utf8;

use Text::CSV;
use Digest::SHA ();

# ============================================================================
# A série das matrículas por escola (#773, DR-04 da P3)
# ============================================================================
#
# Lê o arquivo por escola dos microdados do Censo Escolar do INEP
# (`microdados_ed_basica_AAAA.csv`, latin-1, separado por ";") e grava as
# colunas principais de UMA edição em clean.censo_matriculas_serie. A
# clean.censo_matriculas (a edição corrente completa) não é tocada.
#
# O arquivo vem de fora (`--arg csv=...`): o servidor do INEP não manda o
# certificado intermediário, e o download é feito à mão com a verificação
# TLS ligada (ver o comentário da #773). Idempotente: apaga a edição e grava
# de novo, numa transação.
#
#   perl ingestion_runner.pl --job=CensoMatriculasSerie --arg ano=2024 \
#     --arg csv=raw/censo_escolar/2024/microdados_ed_basica_2024.csv

has job_name    => 'CensoMatriculasSerie';
has description => 'Censo Escolar (INEP): a série das matrículas por escola, uma edição por vez (#773)';
has schedule    => 'manual';

our @COLUNAS = qw(QT_MAT_BAS QT_MAT_INF QT_MAT_INF_CRE QT_MAT_INF_PRE QT_MAT_FUND QT_MAT_FUND_AI
                  QT_MAT_FUND_AF QT_MAT_MED QT_MAT_PROF QT_MAT_EJA QT_MAT_ESP);
# #789: a rede e o município da escola naquela edição (gravados ao lado)
our @REDE = qw(TP_DEPENDENCIA CO_MUNICIPIO);
use constant MINIMO_ESCOLAS => 150_000;

# #1030: a tabela, as colunas e o resumo da carga são métodos, para a série
# das escolas (CensoEscolasSerie) reaproveitar a leitura e a gravação.
sub tabela  ($self) { 'clean.censo_matriculas_serie' }
sub colunas ($self) { (@COLUNAS, @REDE) }
sub resumo  ($self) { 'colunas principais de matrícula, rede e município' }

sub tabelas ($self, $args = {}) { return ($self->tabela) }

sub url_origem ($self, $ano) { "https://download.inep.gov.br/dados_abertos/microdados_censo_escolar_$ano.zip" }

# Lê o CSV e devolve [[ano, co_entidade, @COLUNAS, @REDE], ...]. Aborta se faltar
# coluna, se o ano do arquivo não for o pedido ou se vier escola sem código.
sub ler ($self, $arquivo, $ano) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', auto_diag => 1 });
  open my $fh, '<:encoding(latin-1)', $arquivo or die "Não abriu $arquivo: $!\n";
  my $cab = $csv->getline($fh) or die "Arquivo vazio: $arquivo\n";
  my %i; @i{ map { uc } @$cab } = 0 .. $#$cab;
  my @colunas = $self->colunas;
  my @faltam = grep { !exists $i{$_} } ('NU_ANO_CENSO', 'CO_ENTIDADE', @colunas);
  die "Colunas ausentes em $arquivo: @faltam\n" if @faltam;
  my @linhas;
  while (my $r = $csv->getline($fh)) {
    my $a = $r->[ $i{NU_ANO_CENSO} ];
    die "Ano $a no arquivo, esperado $ano\n" unless defined $a && $a == $ano;
    my $ent = $r->[ $i{CO_ENTIDADE} ];
    die "Escola sem CO_ENTIDADE na linha " . ($. // '?') . "\n" unless defined $ent && $ent =~ /^\d+$/;
    push @linhas, [ 0 + $ano, 0 + $ent,
      map { my $v = $r->[ $i{$_} ]; (defined $v && $v =~ /^\d+$/) ? 0 + $v : undef } @colunas ];
  }
  close $fh;
  return \@linhas;
}

sub run ($self, $args = {}) {
  my $ano = $args->{ano} // die "Informe --arg ano=AAAA\n";
  die "ano inválido: $ano\n" unless $ano =~ /^\d{4}$/;
  my $arquivo = $args->{csv} // die "Informe --arg csv=<microdados_ed_basica_$ano.csv>\n";
  die "csv não existe: $arquivo\n" unless -f $arquivo;

  $self->log_info("Censo $ano: lendo $arquivo");
  my $linhas = $self->ler($arquivo, $ano);
  my $n = scalar @$linhas;
  die "Só $n escolas no arquivo (mínimo ${\ MINIMO_ESCOLAS})\n"
    if $n < MINIMO_ESCOLAS && !$self->config->{aceitar_parcial} && !$args->{aceitar_parcial};
  if ($self->dry_run) {
    $self->log_info("[DRY-RUN] gravaria $n escolas da edição $ano");
    return $n;
  }

  my $dbh = $self->app->schema->storage->dbh;
  my $tabela = $self->tabela;
  my $cols = join ', ', 'nu_ano_censo', 'co_entidade', map { lc } $self->colunas;
  $dbh->begin_work;
  eval {
    $dbh->do("DELETE FROM $tabela WHERE nu_ano_censo = ?", undef, $ano);
    $dbh->do("COPY $tabela ($cols) FROM STDIN");
    $dbh->pg_putcopydata(join("\t", map { $_ // '\N' } @$_) . "\n") for @$linhas;
    $dbh->pg_putcopyend;
    $dbh->commit;
    1;
  } or do { my $e = $@; eval { $dbh->rollback }; die $e };

  my $sha = Digest::SHA->new(256)->addfile($arquivo)->hexdigest;
  $self->upsert_metadata(
    $tabela,
    "microdados_ed_basica_$ano.csv",
    $self->url_origem($ano),
    undef,
    $n,
    sprintf('Edição %d do Censo Escolar (INEP), %d escolas, %s; sha256 do CSV %s.', $ano, $n, $self->resumo, $sha),
  );
  $self->log_info("Censo $ano: $n escolas gravadas em $tabela");
  return $n;
}

1;
