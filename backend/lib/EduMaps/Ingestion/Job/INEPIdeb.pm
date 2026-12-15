package EduMaps::Ingestion::Job::INEPIdeb;
use Mojo::Base 'EduMaps::Ingestion::Job::INEPIndicadores', -signatures;
use utf8;

use Mojo::File qw(path);
use Text::CSV;

# =============================================================================
# INEP — resultados do IDEB por escola (#913)
# =============================================================================
#
# Fonte medida em 2026-12-15, em
#   https://download.inep.gov.br/ideb/resultados/divulgacao_<etapa>_escolas_<edição>.zip
#     anos_iniciais (~112 MB), anos_finais (~80 MB), ensino_medio (~19 MB)
# Cada zip traz um .xlsx (e um .ods) com a SÉRIE INTEIRA (2005 até a edição),
# uma linha por escola (ID_ESCOLA). As 10 primeiras linhas são título e
# cabeçalho legível; a 11ª traz os códigos (SG_UF, CO_MUNICIPIO, …,
# VL_APROVACAO_<ano>_SI_4, VL_INDICADOR_REND_<ano>, VL_NOTA_MEDIA_<ano>,
# VL_OBSERVADO_<ano>, VL_PROJECAO_<ano> até 2021). "-" = sem dado. A edição
# 2025 tem 66.138 escolas nos anos iniciais, 48.005 nos finais e 22.171 no
# ensino médio.
#
# O que entra: os anos pedidos (padrão: só a edição) em
# clean.ideb_notas_escolas, com o mesmo mapeamento da carga original
# (data_pipeline/deploy/ideb_notas_escolas.sql, ideb_anos_iniciais.sql e
# ideb_indicador_rendimento.sql): aprovacao_si_4 é o SI_4 ou, vazio, o SI;
# a projeção só existe até 2021. Escola × etapa × ano sem aprovação, nota nem
# IDEB não vira linha. Os anos pedidos são SUBSTITUÍDOS numa transação, e as
# MVs que leem a tabela são atualizadas depois.
#
# Leitura, TLS e allowlist: as do INEPIndicadores (#376), de quem herda.
# Licença: a do INEP segue não verificada (e-SIC pendente), como o Censo.
#
# Uso:
#   perl ingestion_runner.pl --job=INEPIdeb                          # edição 2025, ano 2025
#   perl ingestion_runner.pl --job=INEPIdeb --arg anos=2023,2025     # revisões do INEP
#   perl ingestion_runner.pl --job=INEPIdeb --arg dir_zip=/caminho   # zips já baixados
# =============================================================================

has job_name    => 'INEPIdeb';
has description => 'Ingestão INEP: IDEB, notas do SAEB e aprovação por escola e etapa';
has schedule    => 'biennial';

use constant {
  TAB_IDEB    => 'clean.ideb_notas_escolas',
  URL_BASE    => 'https://download.inep.gov.br/ideb/resultados',
  EDICAO      => 2025,
  ANO_INICIAL => 2005,
  LOTE_IDEB   => 500,
};

# Arquivo do INEP -> etapa da tabela.
our %ETAPA = (anos_iniciais => 'fundamental_i', anos_finais => 'fundamental_ii', ensino_medio => 'ensino_medio');
our @ARQUIVOS = qw(anos_iniciais anos_finais ensino_medio);

# MVs que leem a tabela, na ordem de dependência.
our @MVS = qw(clean.consistent_schools analytics.mv_rede_escolas analytics.mv_municipios_consolidado);

our @COLS = qw(id_escola sg_uf co_municipio no_municipio no_escola rede ano etapa
  aprovacao_si_4 aprovacao_1 aprovacao_2 aprovacao_3 aprovacao_4 indicador_rendimento
  nota_matematica nota_portugues nota_media ideb_observado ideb_projecao);

sub tabelas ($self, $args = {}) { return (TAB_IDEB) }

sub edicao ($self, $args = {}) {
  my $e = $args->{edicao} // EDICAO;
  die "edicao=$e: use o ano ímpar de uma edição do IDEB (2023, 2025…)\n"
    unless $e =~ /^\d{4}$/ && $e % 2 && $e >= 2019;
  return $e + 0;
}

sub url_ideb ($self, $arquivo, $edicao) { URL_BASE . "/divulgacao_${arquivo}_escolas_$edicao.zip" }

# Anos ímpares, dentro da série da edição. Padrão: só a edição.
sub anos ($self, $args) {
  my $ed = $self->edicao($args);
  my $spec = $args->{anos} // $ed;
  my %anos;
  for my $p (split /\s*,\s*/, "$spec") {
    next unless length $p;
    die "anos=$spec: use AAAA ou lista separada por vírgula\n" unless $p =~ /^\d{4}$/;
    die "anos=$spec: o IDEB é bienal (anos ímpares): $p\n" unless $p % 2;
    die sprintf("anos=%s: a edição %d cobre %d–%d (fora: %s)\n", $spec, $ed, ANO_INICIAL, $ed, $p)
      if $p < ANO_INICIAL || $p > $ed;
    $anos{$p} = 1;
  }
  die "anos=$spec: nenhum ano\n" unless %anos;
  return sort { $a <=> $b } keys %anos;
}

sub run ($self, $args = {}) {
  my $ed   = $self->edicao($args);
  my @anos = $self->anos($args);
  return $self->_dry_run_ideb($ed) if $self->dry_run;

  my $dir = path($self->config->{dir_trabalho} // 'data/ingestao');
  $dir->make_path;
  my (@linhas, %lidas);
  for my $arq (@ARQUIVOS) {
    my $zip = $self->_obter_zip($args, $self->url_ideb($arq, $ed), TAB_IDEB);
    my $csv = $dir->child("inep_ideb_${arq}_$ed.csv");
    $self->xlsx_para_csv($self->extrair_xlsx($zip, $dir), "$csv");
    my $r = $self->ler_ideb("$csv", $ETAPA{$arq}, \@anos);
    push @linhas, @{ $r->{linhas} };
    $lidas{$arq} = $r->{escolas};
  }

  my $n = $self->carregar_ideb(\@linhas, \@anos);
  my $total = $self->app->schema->storage->dbh->selectrow_array('SELECT count(*) FROM ' . TAB_IDEB);
  $self->upsert_metadata(TAB_IDEB, "divulgacao_<etapa>_escolas_$ed.zip (anos iniciais, anos finais, ensino médio)",
    URL_BASE . '/', EduMaps::Ingestion::Job::INEPIndicadores::LICENCA, $total,
    sprintf('Resultados do IDEB por escola (INEP), edição %d; anos substituídos: %s (%d linhas escola × etapa × ano). '
      . 'Escolas nos arquivos: %s. "-" = NULL (#154). Loader: job INEPIdeb (#913).',
      $ed, join(',', @anos), $n, join(', ', map { "$_: $lidas{$_}" } @ARQUIVOS)));
  $self->atualizar_mvs;
  $self->log_info(sprintf('IDEB: %d linhas dos anos %s (edição %d); tabela com %d', $n, join(',', @anos), $ed, $total));
  return $n;
}

# -----------------------------------------------------------------------------
# Leitura. Devolve { linhas => [...], escolas => n }.
# -----------------------------------------------------------------------------
sub ler_ideb ($self, $csv_path, $etapa, $anos) {
  my $csv = Text::CSV->new({ binary => 1, auto_diag => 1 });
  open my $fh, '<:encoding(UTF-8)', $csv_path or die "Não leu $csv_path: $!\n";
  my %idx;
  while (my $r = $csv->getline($fh)) {
    next unless defined $r->[0] && $r->[0] =~ /^\s*SG_UF\s*$/;
    %idx = map { my $h = $r->[$_] // ''; $h =~ s/^\s+|\s+$//g; length $h ? ($h => $_) : () } 0 .. $#$r;
    last;
  }
  die "IDEB ($etapa): linha de cabeçalho (SG_UF) não encontrada em $csv_path\n" unless %idx;
  my @falta = grep { !exists $idx{$_} } (qw(SG_UF CO_MUNICIPIO NO_MUNICIPIO ID_ESCOLA NO_ESCOLA REDE),
    map { my $a = $_; ("VL_APROVACAO_${a}_SI_4", (map { "VL_APROVACAO_${a}_$_" } 1 .. 4),
      "VL_INDICADOR_REND_$a", "VL_NOTA_MATEMATICA_$a", "VL_NOTA_PORTUGUES_$a", "VL_NOTA_MEDIA_$a", "VL_OBSERVADO_$a") } @$anos);
  die sprintf("IDEB (%s): faltam colunas: %s\n", $etapa, join(', ', @falta)) if @falta;

  my (@linhas, %visto);
  my $escolas = 0;
  while (my $r = $csv->getline($fh)) {
    my $id = $r->[ $idx{ID_ESCOLA} ] // '';
    $id =~ s/^\s+|\s+$//g;
    next unless length $id && $id =~ /^\d+$/;    # rodapé e notas
    die "IDEB ($etapa): código de escola inválido '$id'\n" unless $id =~ /^\d{8}$/;
    die "IDEB ($etapa): escola $id repetida\n" if $visto{$id}++;
    $escolas++;
    my $txt = sub ($c) { my $v = $r->[ $idx{$c} ] // ''; $v =~ s/^\s+|\s+$//g; length $v ? $v : undef };
    my $num = sub ($c) { exists $idx{$c} ? _valor($r->[ $idx{$c} ], "$etapa $id $c") : undef };
    for my $a (@$anos) {
      my %l = (
        aprovacao_si_4       => $num->("VL_APROVACAO_${a}_SI_4") // $num->("VL_APROVACAO_${a}_SI"),
        (map { ("aprovacao_$_" => $num->("VL_APROVACAO_${a}_$_")) } 1 .. 4),
        indicador_rendimento => $num->("VL_INDICADOR_REND_$a"),
        nota_matematica      => $num->("VL_NOTA_MATEMATICA_$a"),
        nota_portugues       => $num->("VL_NOTA_PORTUGUES_$a"),
        nota_media           => $num->("VL_NOTA_MEDIA_$a"),
        ideb_observado       => $num->("VL_OBSERVADO_$a"),
        ideb_projecao        => $num->("VL_PROJECAO_$a"),
      );
      next unless defined $l{aprovacao_si_4} || defined $l{nota_matematica} || defined $l{ideb_observado};
      die "IDEB ($etapa $id $a): indicador de rendimento fora de 0–1: $l{indicador_rendimento}\n"
        if defined $l{indicador_rendimento} && $l{indicador_rendimento} > 1;
      push @linhas, {
        %l,
        id_escola => $id + 0, ano => $a + 0, etapa => $etapa,
        sg_uf => $txt->('SG_UF'), co_municipio => $txt->('CO_MUNICIPIO'), no_municipio => $txt->('NO_MUNICIPIO'),
        no_escola => $txt->('NO_ESCOLA'), rede => $txt->('REDE'),
      };
    }
  }
  close $fh;
  $self->log_info(sprintf('IDEB %s: %d escolas, %d linhas (escola × ano)', $etapa, $escolas, scalar @linhas));
  return { linhas => \@linhas, escolas => $escolas };
}

# "-", vazio e "ND", "ND*", "ND**", "ND***" (resultado não divulgado, as
# notas da planilha) -> undef. Número como está (o Postgres arredonda na
# coluna), com vírgula ou ponto; o "*" no fim (média calculada pela avaliação
# estadual, por extravio de provas, nota "(*)" da planilha) sai e o valor fica.
sub _valor ($v, $onde) {
  return undef unless defined $v;
  $v =~ s/^\s+|\s+$//g;
  return undef if $v eq '' || $v eq '-' || $v eq '--' || $v =~ /^ND\**$/;
  $v =~ tr/,/./;
  $v =~ s/\*$//;
  die "IDEB: valor não numérico em $onde: '$v'\n" unless $v =~ /^\d+(?:\.\d+)?$/;
  return 0 + $v;
}

# -----------------------------------------------------------------------------
# Carga: os anos pedidos são SUBSTITUÍDOS (nas três etapas) numa transação.
# -----------------------------------------------------------------------------
sub carregar_ideb ($self, $linhas, $anos) {
  my $dbh = $self->app->schema->storage->dbh;
  my $tab = TAB_IDEB;
  my $n = 0;
  my $ok = eval {
    $self->app->schema->storage->txn_do(sub {
      $dbh->do("DELETE FROM $tab WHERE ano = ANY(?::int[])", undef, $anos);
      for (my $i = 0; $i < @$linhas; $i += LOTE_IDEB) {
        my $fim = $i + LOTE_IDEB - 1;
        $fim = $#$linhas if $fim > $#$linhas;
        my @lote = @{$linhas}[ $i .. $fim ];
        my $ph = '(' . join(', ', ('?') x @COLS) . ')';
        $dbh->do("INSERT INTO $tab (" . join(', ', @COLS) . ') VALUES ' . join(',', ($ph) x @lote),
          undef, map { my $l = $_; map { $l->{$_} } @COLS } @lote);
        $n += @lote;
      }
    });
    1;
  };
  die "IDEB: carga de $tab falhou, nada gravado: $@" unless $ok;
  return $n;
}

sub atualizar_mvs ($self) {
  my $dbh = $self->app->schema->storage->dbh;
  for my $mv (@MVS) {
    $self->log_info("REFRESH MATERIALIZED VIEW $mv");
    $dbh->do("REFRESH MATERIALIZED VIEW $mv");
  }
  return scalar @MVS;
}

sub _dry_run_ideb ($self, $ed) {
  for my $arq (@ARQUIVOS) {
    my $url = $self->url_ideb($arq, $ed);
    $self->exigir_allowlist($url);
    my $res = $self->run_with_retry(sub {
      my $tx = $self->ua->head($url);
      die(($tx->error->{message} // 'erro') . "\n") if $tx->error;
      return $tx->result;
    }, "HEAD $url");
    $self->log_info(sprintf('[DRY-RUN] %s -> HTTP %d, %s bytes', $url, $res->code, $res->headers->content_length // '?'));
  }
  my $v = `ogr2ogr --version 2>/dev/null`;
  die "[DRY-RUN] ogr2ogr ausente: a leitura do xlsx exige gdal-bin (Rex deploy_minion_dev)\n" unless $v;
  $self->log_info("[DRY-RUN] IDEB: edição $ed; nada baixado nem gravado");
  return 0;
}

1;
