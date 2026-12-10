package EduMaps::Ingestion::Job::NormasPddeEmbed;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
use utf8;

# ============================================================================
# O embedding dos trechos das normas do PDDE (#839, épico #837, peça 2)
# ============================================================================
#
# Os trechos de clean.norma_trecho sem embedding vão ao serviço analítico
# (POST /normas/embed, o bge-m3 local ou remoto) em lotes; o vetor volta
# com o nome do modelo, gravado ao lado (vetores de modelos diferentes não
# se comparam: a busca só usa os do modelo da pergunta).
#
# O texto mandado ao modelo leva a norma e o dispositivo na frente
# ("Resolução CD/FNDE nº 15/2021, Art. 4º, § 2º, II: …"): o trecho sozinho
# não diz de que norma é.
#
#   perl ingestion_runner.pl --job=NormasPddeEmbed                 # os que faltam
#   perl ingestion_runner.pl --job=NormasPddeEmbed --arg refazer=1 # todos de novo
#   perl ingestion_runner.pl --job=NormasPddeEmbed --arg so=res-cd-fnde-24-2025

has job_name    => 'NormasPddeEmbed';
has description => 'Normas do PDDE: o embedding (bge-m3) dos trechos, pelo serviço analítico (#839)';
has schedule    => 'manual';

our $LOTE = 64;

sub tabelas ($self, $args = {}) { return ('clean.norma_trecho') }

has analytics => sub ($self) {
  require EduMaps::Analytics::Client;
  return EduMaps::Analytics::Client->new(
    url     => $self->config->{analytics_url} // $ENV{ANALYTICS_URL} // 'http://analytic:8000',
    timeout => 900, cache_enabled => 0, source_version => 'normas');
};

# Os embeddings de um lote (injetável nos testes)
sub embed ($self, $textos) { $self->analytics->run_normas_embed($textos) }

# O texto que vai ao modelo
sub texto_para_embed ($class, $t) {
  my $nome = sprintf('%s nº %s/%s', $t->{tipo} // 'Resolução CD/FNDE', $t->{numero}, $t->{ano});
  return "$nome, $t->{dispositivo}: $t->{texto}";
}

sub run ($self, $args = {}) {
  my $dbh = $self->app->schema->storage->dbh;
  my @so  = $self->arg_lista($args, 'so');
  my $where = $args->{refazer} ? 'TRUE' : 't.embedding IS NULL';
  $where .= sprintf(' AND t.norma_id IN (%s)', join ',', map { $dbh->quote($_) } @so) if @so;
  my $trechos = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} });
    SELECT t.norma_id, t.ordem, t.dispositivo, t.texto, n.tipo, n.numero, n.ano
      FROM clean.norma_trecho t JOIN clean.norma n ON n.id = t.norma_id
     WHERE $where
     ORDER BY t.norma_id, t.ordem
    SQL
  unless (@$trechos) {
    $self->log_info('nenhum trecho sem embedding');
    return { trechos => 0 };
  }
  return { trechos => scalar @$trechos, dry_run => 1 } if $self->dry_run;

  my $sth = $dbh->prepare(q{UPDATE clean.norma_trecho SET embedding = ?::vector, embedding_modelo = ?
                             WHERE norma_id = ? AND ordem = ?});
  my ($n, %modelos, $motivo) = (0);
  while (my @lote = splice @$trechos, 0, $LOTE) {
    my $r = $self->embed([ map { $self->texto_para_embed($_) } @lote ]);
    my $v = $r->{vetores} // [];
    die sprintf("o serviço devolveu %d vetores para %d trechos\n", scalar @$v, scalar @lote) unless @$v == @lote;
    die "o serviço não disse o modelo do embedding\n" unless $r->{modelo};
    $modelos{ $r->{modelo} }++;
    $motivo //= $r->{motivo};
    $dbh->begin_work;
    $sth->execute('[' . join(',', @{ $v->[$_] }) . ']', $r->{modelo}, $lote[$_]{norma_id}, $lote[$_]{ordem}) for 0 .. $#lote;
    $dbh->commit;
    $n += @lote;
    $self->log_info("$n trechos com embedding ($r->{modelo})");
  }
  my @m = sort keys %modelos;
  $self->log_error("mais de um modelo na mesma carga: @m") if @m > 1;
  # sem import_metadata: a procedência dos trechos é a do NormasPdde; o
  # modelo de cada vetor fica na própria linha (embedding_modelo)
  $self->log_info(sprintf('%d trechos com embedding (%s; %s)', $n, join(', ', @m), $motivo // ''));
  return { trechos => $n, modelos => \@m };
}

1;
