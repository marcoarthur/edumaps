package EduMaps::Ingestion::Job::SinascNascidos;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
use utf8;

# ============================================================================
# Os nascidos vivos do SINASC por município (#801, DU-05 da P2/P6)
# ============================================================================
#
# Para cada UF e ano, o arquivo DN<UF><ANO>.dbc do FTP do DATASUS (pasta
# DNRES: pela UF de residência da mãe; PRELIM para o ano ainda preliminar)
# é contado pelo serviço analítico (POST /sinasc/contagens), que baixa o
# microdado, devolve só a contagem por município (6 dígitos), ano e mês de
# nascimento e APAGA o arquivo. Aqui o código vira o de 7 dígitos da malha e
# as linhas do arquivo são trocadas numa transação (idempotente por arquivo:
# o consolidado de um ano troca o preliminar do mesmo nome).
#
# Exceção ao raw preservado (#231), decidida com o developer (2026-12-08): o
# microdado é registro de nascimento (dado de saúde) e não é guardado; o
# manifesto registra a URL, o md5 e o tamanho de cada arquivo lido.
#
#   perl ingestion_runner.pl --job=SinascNascidos                  # 2017-2024 + 2025 preliminar
#   perl ingestion_runner.pl --job=SinascNascidos --arg anos=2023 --arg preliminar= --arg uf=AC
#   perl ingestion_runner.pl --job=SinascNascidos --arg retomar=1          # pula os já carregados

has job_name    => 'SinascNascidos';
has description => 'SINASC (DATASUS): nascidos vivos por município de residência, ano e mês, só a contagem (#801)';
has schedule    => 'manual';

our $BASE = 'ftp://ftp.datasus.gov.br/dissemin/publicos/SINASC';
our @UFS  = qw(AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO);
our @ANOS_PADRAO = (2017 .. 2024);
our @PRELIM_PADRAO = (2025);

sub tabelas ($self, $args = {}) { return ('clean.sinasc_nascidos') }

sub url ($self, $uf, $ano, $preliminar = 0) {
  return $preliminar ? "$BASE/PRELIM/DNRES/DN$uf$ano.dbc" : "$BASE/1996_/Dados/DNRES/DN$uf$ano.dbc";
}

# O cliente do serviço analítico (o Runner não tem o helper do app web).
has analytics => sub ($self) {
  require EduMaps::Analytics::Client;
  return EduMaps::Analytics::Client->new(
    url     => $self->config->{analytics_url} // $ENV{ANALYTICS_URL} // 'http://analytic:8000',
    timeout => 1800, cache_enabled => 0, source_version => 'sinasc');
};

# A contagem de um arquivo (injetável nos testes)
sub contar ($self, $url) { $self->analytics->run_sinasc_contagens($url) }

# "2017-2024", "2019,2020" ou "" (nenhum)
sub _anos ($self, $v, $padrao) {
  return @$padrao unless defined $v;
  my @a;
  for my $p (grep { length } map { s/^\s+|\s+$//gr } split /,/, (ref $v eq 'ARRAY' ? join(',', @$v) : $v)) {
    if ($p =~ /^(\d{4})-(\d{4})$/) { push @a, $1 .. $2 }
    elsif ($p =~ /^\d{4}$/)       { push @a, $p }
    else { die "ano inválido: $p\n" }
  }
  return @a;
}

sub run ($self, $args = {}) {
  my @anos   = $self->_anos($args->{anos}, \@ANOS_PADRAO);
  my @prelim = $self->_anos($args->{preliminar}, \@PRELIM_PADRAO);
  my @ufs    = $self->arg_lista($args, 'uf');
  @ufs = @UFS unless @ufs;
  for my $u (@ufs) { die "UF inválida: $u\n" unless grep { $_ eq uc $u } @UFS }
  @ufs = map { uc } @ufs;
  my @arquivos = ((map { my $a = $_; map { [$_, $a, 0] } @ufs } @anos), (map { my $a = $_; map { [$_, $a, 1] } @ufs } @prelim));
  die "Nada a carregar (anos e preliminar vazios)\n" unless @arquivos;

  my $dbh = $self->app->schema->storage->dbh;
  my %mun = map { (substr($_, 0, 6) => 0 + $_) } @{ $dbh->selectcol_arrayref('SELECT codigo_ibge::text FROM clean.malha_municipio') };
  # --arg retomar=1: pula os arquivos já carregados (com a mesma marca de
  # preliminar), para retomar uma carga que caiu no meio (o FTP do DATASUS
  # às vezes recusa a conexão).
  my %feito = $args->{retomar}
    ? map { ("$_->[0]|$_->[1]" => 1) } @{ $dbh->selectall_arrayref('SELECT DISTINCT arquivo, preliminar::int FROM clean.sinasc_nascidos') }
    : ();
  my ($total, $nasc, %orfaos) = (0, 0);
  for my $f (@arquivos) {
    my ($uf, $ano, $pre) = @$f;
    my $url = $self->url($uf, $ano, $pre);
    $self->exigir_allowlist($url);
    my $nome = "DN$uf$ano.dbc";
    if ($feito{"$nome|$pre"}) { $self->log_info("$nome já carregado (retomar): pulando"); next }
    if ($self->dry_run) { $self->log_info("[DRY-RUN] contaria $url"); next }
    $self->log_info("contando $url");
    my $r = $self->run_with_retry(sub { $self->contar($url) }, "SINASC $nome");
    die "Resposta de outro arquivo: $r->{arquivo} (esperado $nome)\n" unless ($r->{arquivo} // '') eq $nome;
    my %c;
    for my $x (@{ $r->{contagens} // [] }) {
      my $cod = $mun{ $x->{codmunres} };
      unless ($cod) { $orfaos{ $x->{codmunres} } += $x->{nascidos}; next }
      $c{"$cod\t$x->{ano}\t$x->{mes}"} += $x->{nascidos};
    }
    $dbh->begin_work;
    eval {
      $dbh->do('DELETE FROM clean.sinasc_nascidos WHERE arquivo = ?', undef, $nome);
      $dbh->do('COPY clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos, preliminar) FROM STDIN');
      $dbh->pg_putcopydata(join("\t", $nome, $_, $c{$_}, $pre ? 't' : 'f') . "\n") for sort keys %c;
      $dbh->pg_putcopyend;
      $dbh->commit;
      1;
    } or do { my $e = $@; eval { $dbh->rollback }; die $e };
    my $n = 0; $n += $_ for values %c;
    $total += keys %c; $nasc += $n;
    push @{ $self->raw_manifest }, { url => $url, md5 => $r->{md5}, bytes => $r->{bytes}, registros => $r->{registros},
      sem_data => $r->{sem_data}, nascidos => $n, preliminar => ($pre ? \1 : \0), guardado => \0,
      tabelas => ['clean.sinasc_nascidos'] };
    $self->log_info(sprintf('%s: %d nascidos em %d linhas (%d registros, %d sem data ou município)',
      $nome, $n, scalar keys %c, $r->{registros} // 0, $r->{sem_data} // 0));
  }
  return 0 if $self->dry_run;
  my $orf = 0; $orf += $_ for values %orfaos;
  $self->log_info(sprintf('códigos de município fora da malha: %d nascidos (%s)', $orf, join(', ', sort keys %orfaos))) if $orf;
  $self->upsert_metadata(
    'clean.sinasc_nascidos',
    'DN<UF><ANO>.dbc (DNRES)',
    "$BASE/",
    undef,
    $total,
    sprintf('SINASC (DATASUS), nascidos vivos por município de residência da mãe, ano e mês: anos %s%s, %d arquivos, %d nascidos; %d nascidos com código fora da malha. Só a contagem; o microdado é apagado no serviço analítico (#801).',
      join(',', @anos) || '—', (@prelim ? ' e preliminar ' . join(',', @prelim) : ''), scalar @arquivos, $nasc, $orf),
  );
  return $total;
}

1;
