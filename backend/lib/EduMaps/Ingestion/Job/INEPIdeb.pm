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
#   perl ingestion_runner.pl --job=INEPIdeb --arg partes=redes       # só o IDEB das redes (#915)
#
# #915: a planilha por município (divulgacao_<etapa>_municipios_<edição>.zip,
# ~25 MB, ~8 MB no ensino médio) traz o IDEB oficial de cada rede
# (municipal, estadual, pública, federal), com a série inteira, e vai para
# clean.ideb_redes, substituída inteira.
# =============================================================================

has job_name    => 'INEPIdeb';
has description => 'Ingestão INEP: IDEB, notas do SAEB e aprovação por escola e por rede (município), por etapa';
has schedule    => 'biennial';

use constant {
  TAB_IDEB    => 'clean.ideb_notas_escolas',
  TAB_REDES   => 'clean.ideb_redes',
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
use constant MV_MUNICIPIOS => 'analytics.mv_municipios_consolidado';   # #920: lê clean.ideb_redes
use constant MV_REDES      => 'analytics.mv_rede_escolas';             # #925: idem

our @COLS = qw(id_escola sg_uf co_municipio no_municipio no_escola rede ano etapa
  aprovacao_si_4 aprovacao_1 aprovacao_2 aprovacao_3 aprovacao_4 indicador_rendimento
  nota_matematica nota_portugues nota_media ideb_observado ideb_projecao);

# #915: a rede como o INEP a divulga, na planilha por município.
our %REDE = (Municipal => 'municipal', Estadual => 'estadual', 'Pública' => 'publica', Federal => 'federal');

our @COLS_REDES = qw(codigo_ibge sg_uf no_municipio rede etapa ano
  aprovacao_si_4 aprovacao_1 aprovacao_2 aprovacao_3 aprovacao_4 indicador_rendimento
  nota_matematica nota_portugues nota_media ideb_observado ideb_projecao);

# Partes da carga: as escolas (os anos pedidos) e as redes por município
# (#915; a série inteira da edição). Padrão: as duas.
sub partes ($self, $args = {}) {
  my %p = map { $_ => 1 } grep { length } split /\s*,\s*/, ($args->{partes} // 'escolas,redes');
  my @fora = grep { !/^(escolas|redes)$/ } keys %p;
  die "partes=$args->{partes}: use escolas, redes ou escolas,redes\n" if @fora || !%p;
  return \%p;
}

sub tabelas ($self, $args = {}) {
  my $p = eval { $self->partes($args) } // { escolas => 1, redes => 1 };
  return ((($p->{escolas}) ? TAB_IDEB : ()), (($p->{redes}) ? TAB_REDES : ()));
}

sub edicao ($self, $args = {}) {
  my $e = $args->{edicao} // EDICAO;
  die "edicao=$e: use o ano ímpar de uma edição do IDEB (2023, 2025…)\n"
    unless $e =~ /^\d{4}$/ && $e % 2 && $e >= 2019;
  return $e + 0;
}

sub url_ideb ($self, $arquivo, $edicao) { URL_BASE . "/divulgacao_${arquivo}_escolas_$edicao.zip" }
sub url_redes ($self, $arquivo, $edicao) { URL_BASE . "/divulgacao_${arquivo}_municipios_$edicao.zip" }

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
  my $ed     = $self->edicao($args);
  my @anos   = $self->anos($args);
  my $partes = $self->partes($args);
  return $self->_dry_run_ideb($ed, $partes) if $self->dry_run;

  my $dir = path($self->config->{dir_trabalho} // 'data/ingestao');
  $dir->make_path;
  my $n = 0;
  $n += $self->_carga_escolas($args, $dir, $ed, \@anos) if $partes->{escolas};
  $n += $self->_carga_redes($args, $dir, $ed) if $partes->{redes};
  return $n;
}

sub _csv_do_zip ($self, $args, $dir, $url, $tab, $nome) {
  my $zip = $self->_obter_zip($args, $url, $tab);
  my $csv = $dir->child($nome);
  $self->xlsx_para_csv($self->extrair_xlsx($zip, $dir), "$csv");
  return "$csv";
}

sub _carga_escolas ($self, $args, $dir, $ed, $anos) {
  my (@linhas, %lidas);
  for my $arq (@ARQUIVOS) {
    my $csv = $self->_csv_do_zip($args, $dir, $self->url_ideb($arq, $ed), TAB_IDEB, "inep_ideb_${arq}_$ed.csv");
    my $r = $self->ler_ideb($csv, $ETAPA{$arq}, $anos);
    push @linhas, @{ $r->{linhas} };
    $lidas{$arq} = $r->{escolas};
  }
  my $n = $self->carregar_ideb(\@linhas, $anos);
  my $total = $self->app->schema->storage->dbh->selectrow_array('SELECT count(*) FROM ' . TAB_IDEB);
  $self->upsert_metadata(TAB_IDEB, "divulgacao_<etapa>_escolas_$ed.zip (anos iniciais, anos finais, ensino médio)",
    URL_BASE . '/', EduMaps::Ingestion::Job::INEPIndicadores::LICENCA, $total,
    sprintf('Resultados do IDEB por escola (INEP), edição %d; anos substituídos: %s (%d linhas escola × etapa × ano). '
      . 'Escolas nos arquivos: %s. "-" = NULL (#154). Loader: job INEPIdeb (#913).',
      $ed, join(',', @$anos), $n, join(', ', map { "$_: $lidas{$_}" } @ARQUIVOS)));
  $self->atualizar_mvs;
  $self->log_info(sprintf('IDEB: %d linhas dos anos %s (edição %d); tabela com %d', $n, join(',', @$anos), $ed, $total));
  return $n;
}

# #915: o IDEB oficial da rede, com a série inteira da edição (a planilha
# por município é a versão do INEP para todos os anos dela).
sub _carga_redes ($self, $args, $dir, $ed) {
  my (@linhas, %lidas);
  for my $arq (@ARQUIVOS) {
    my $csv = $self->_csv_do_zip($args, $dir, $self->url_redes($arq, $ed), TAB_REDES, "inep_ideb_municipios_${arq}_$ed.csv");
    my $r = $self->ler_redes($csv, $ETAPA{$arq}, $ed);
    push @linhas, @{ $r->{linhas} };
    $lidas{$arq} = $r->{redes};
  }
  my $n = $self->carregar_redes(\@linhas);
  $self->upsert_metadata(TAB_REDES, "divulgacao_<etapa>_municipios_$ed.zip (anos iniciais, anos finais, ensino médio)",
    URL_BASE . '/', EduMaps::Ingestion::Job::INEPIndicadores::LICENCA, $n,
    sprintf('IDEB oficial da rede por município (INEP), edição %d, série %d–%d; redes municipal, estadual, pública e federal. '
      . 'Linhas município × rede nos arquivos: %s. "-" e "ND" = NULL. Loader: job INEPIdeb (#915).',
      $ed, ANO_INICIAL, $ed, join(', ', map { "$_: $lidas{$_}" } @ARQUIVOS)));
  # #920/#925: o IDEB do município e o das redes (as MVs) vêm desta tabela.
  my $dbh = $self->app->schema->storage->dbh;
  for my $mv (MV_REDES, MV_MUNICIPIOS) {
    $self->log_info("REFRESH MATERIALIZED VIEW $mv");
    $dbh->do("REFRESH MATERIALIZED VIEW $mv");
  }
  $self->log_info(sprintf('IDEB das redes: %d linhas (edição %d)', $n, $ed));
  return $n;
}

# -----------------------------------------------------------------------------
# Leitura. Devolve { linhas => [...], escolas => n }.
# -----------------------------------------------------------------------------
sub ler_ideb ($self, $csv_path, $etapa, $anos) {
  my $csv = Text::CSV->new({ binary => 1, auto_diag => 1 });
  open my $fh, '<:encoding(UTF-8)', $csv_path or die "Não leu $csv_path: $!\n";
  my %idx = %{ _cabecalho($csv, $fh, $etapa, $csv_path) };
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
      my %l = _medidas($num, $a, "$etapa $id") or next;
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

# As medidas de um ano na linha; () quando não há aprovação, nota nem IDEB.
sub _medidas ($num, $a, $onde) {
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
  return () unless defined $l{aprovacao_si_4} || defined $l{nota_matematica} || defined $l{ideb_observado};
  die "IDEB ($onde $a): indicador de rendimento fora de 0–1: $l{indicador_rendimento}\n"
    if defined $l{indicador_rendimento} && $l{indicador_rendimento} > 1;
  return %l;
}

# Cabeçalho de códigos (a linha que começa com SG_UF): { coluna => índice }.
sub _cabecalho ($csv, $fh, $rotulo, $csv_path) {
  while (my $r = $csv->getline($fh)) {
    next unless defined $r->[0] && $r->[0] =~ /^\s*SG_UF\s*$/;
    return { map { my $h = $r->[$_] // ''; $h =~ s/^\s+|\s+$//g; length $h ? ($h => $_) : () } 0 .. $#$r };
  }
  die "IDEB ($rotulo): linha de cabeçalho (SG_UF) não encontrada em $csv_path\n";
}

# #915: a planilha por município. Uma linha por município × rede, com a
# série 2005–edição. Devolve { linhas => [...], redes => n }.
sub ler_redes ($self, $csv_path, $etapa, $ed) {
  my $csv = Text::CSV->new({ binary => 1, auto_diag => 1 });
  open my $fh, '<:encoding(UTF-8)', $csv_path or die "Não leu $csv_path: $!\n";
  my $idx = _cabecalho($csv, $fh, "redes $etapa", $csv_path);
  my @anos = grep { $_ % 2 } ANO_INICIAL .. $ed;
  my @falta = grep { !exists $idx->{$_} } (qw(SG_UF CO_MUNICIPIO NO_MUNICIPIO REDE),
    "VL_OBSERVADO_$ed", "VL_NOTA_MEDIA_$ed", "VL_INDICADOR_REND_$ed", "VL_APROVACAO_${ed}_SI_4");
  die sprintf("IDEB (redes %s): faltam colunas: %s\n", $etapa, join(', ', @falta)) if @falta;

  my (@linhas, %visto);
  my $redes = 0;
  while (my $r = $csv->getline($fh)) {
    my $cod = $r->[ $idx->{CO_MUNICIPIO} ] // '';
    $cod =~ s/^\s+|\s+$//g;
    next unless length $cod && $cod =~ /^\d+$/;    # rodapé e notas
    die "IDEB (redes $etapa): código de município inválido '$cod'\n" unless $cod =~ /^\d{7}$/;
    my $nome_rede = $r->[ $idx->{REDE} ] // '';
    $nome_rede =~ s/^\s+|\s+$//g;
    my $rede = $REDE{$nome_rede} // die "IDEB (redes $etapa): rede desconhecida '$nome_rede' em $cod\n";
    die "IDEB (redes $etapa): $cod $rede repetida\n" if $visto{"$cod|$rede"}++;
    $redes++;
    my $txt = sub ($c) { my $v = $r->[ $idx->{$c} ] // ''; $v =~ s/^\s+|\s+$//g; length $v ? $v : undef };
    my $num = sub ($c) { exists $idx->{$c} ? _valor($r->[ $idx->{$c} ], "redes $etapa $cod $rede $c") : undef };
    for my $a (@anos) {
      my %l = _medidas($num, $a, "redes $etapa $cod $rede") or next;
      push @linhas, { %l, codigo_ibge => $cod + 0, sg_uf => $txt->('SG_UF'), no_municipio => $txt->('NO_MUNICIPIO'),
        rede => $rede, etapa => $etapa, ano => $a + 0 };
    }
  }
  close $fh;
  $self->log_info(sprintf('IDEB redes %s: %d município × rede, %d linhas', $etapa, $redes, scalar @linhas));
  return { linhas => \@linhas, redes => $redes };
}

# "-", vazio e "ND", "ND*", "ND**", "ND***" (resultado não divulgado, as
# notas da planilha) -> undef. Número como está (o Postgres arredonda na
# coluna), com vírgula ou ponto, ou em notação científica; o "*" no fim (média calculada pela avaliação
# estadual, por extravio de provas, nota "(*)" da planilha) sai e o valor fica.
sub _valor ($v, $onde) {
  return undef unless defined $v;
  $v =~ s/^\s+|\s+$//g;
  return undef if $v eq '' || $v eq '-' || $v eq '--' || $v =~ /^ND\**$/;
  $v =~ tr/,/./;
  $v =~ s/\*$//;
  # A planilha das redes traz alguns valores em notação científica
  # ("2.7385E-2", o rendimento de uma rede estadual em 2007).
  die "IDEB: valor não numérico em $onde: '$v'\n" unless $v =~ /^\d+(?:\.\d+)?(?:[eE][-+]?\d+)?$/;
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

# #915: a tabela das redes é substituída inteira (a série da edição).
sub carregar_redes ($self, $linhas) {
  my $dbh = $self->app->schema->storage->dbh;
  my $tab = TAB_REDES;
  my $n = 0;
  my $ok = eval {
    $self->app->schema->storage->txn_do(sub {
      $dbh->do("DELETE FROM $tab");
      for (my $i = 0; $i < @$linhas; $i += LOTE_IDEB) {
        my $fim = $i + LOTE_IDEB - 1;
        $fim = $#$linhas if $fim > $#$linhas;
        my @lote = @{$linhas}[ $i .. $fim ];
        my $ph = '(' . join(', ', ('?') x @COLS_REDES) . ')';
        $dbh->do("INSERT INTO $tab (" . join(', ', @COLS_REDES) . ') VALUES ' . join(',', ($ph) x @lote),
          undef, map { my $l = $_; map { $l->{$_} } @COLS_REDES } @lote);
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

sub _dry_run_ideb ($self, $ed, $partes = { escolas => 1, redes => 1 }) {
  my @urls = ((map { $self->url_ideb($_, $ed) } $partes->{escolas} ? @ARQUIVOS : ()),
              (map { $self->url_redes($_, $ed) } $partes->{redes} ? @ARQUIVOS : ()));
  for my $url (@urls) {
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
