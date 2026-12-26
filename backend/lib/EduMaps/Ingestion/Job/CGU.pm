package EduMaps::Ingestion::Job::CGU;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;

use Mojo::File qw(path);
use POSIX qw(strftime);
use Text::CSV;
use Time::Piece;
use EduMaps::Ingestion::Job::SICONFI;

use utf8;

has job_name    => 'CGU';
has description => 'Ingestão CGU: transferências federais para educação (ZIP mensal oficial, função 12) por município';
has schedule    => 'monthly';

# =====================================================================
# CGU — Transferências (#238, P2 da #156)
#
# Fonte: o ZIP mensal oficial do Portal da Transparência, sem chave de API
#   {base_url}/{AAAAMM}_Transferencias.zip
# CSV latin1, separador ';', valor com vírgula decimal (ex.: "2417878,87"),
# estornos negativos. Uma linha por (favorecido, ação, ...) no mês.
#
# Escopo (decisão do developer, 2026-10-13):
#   - só CÓDIGO FUNÇÃO = 12 (Educação);
#   - transferências às PREFEITURAS ("Administração Pública Municipal"):
#     o município sai do CNPJ do favorecido (mapa CNPJ -> cod_ibge do
#     SICONFI /entes, 5570/5570 com CNPJ) e, se o CNPJ não for o da
#     prefeitura (fundo municipal, secretaria), do código SIAFI;
#   - PDDE (ação 0515) às UEx (associações de escola, CNPJ próprio):
#     município pelo CÓDIGO MUNICÍPIO SIAFI e, quando a UEx não traz SIAFI
#     (ou o DF, fora do de-para), pelo CNPJ da própria UEx — dados abertos
#     da Receita Federal, com cache em clean.cnpj_municipio (#240);
#   - estados e entidades fora do PDDE: fora do escopo (tabela municipal),
#     contados — não somem em silêncio.
#
# O CSV traz o código SIAFI do município, não o IBGE. O de-para SIAFI ->
# IBGE é DERIVADO dos próprios arquivos: as linhas de prefeitura (qualquer
# função) trazem o SIAFI e o CNPJ da prefeitura, e o CNPJ casa com o IBGE
# pelo SICONFI. Sem tabela externa.
#
# O que não resolve vai para um relatório de órfãos (cgu_orfaos.csv) com o
# motivo e o valor — o mesmo contrato do BrazilCrime/RENAVAM (#155).
# =====================================================================

use constant TABELA => 'clean.transferencia_educ';
use constant TABELA_UEX => 'clean.pdde_uex';   # #713: o PDDE por UEx
use constant FUNCAO_EDUCACAO => '12';
use constant TIPO_MUNICIPAL  => 'Administração Pública Municipal';
use constant ACAO_PDDE       => '0515';

# programa por código de ação orçamentária; ação de educação fora da lista
# entra como ACAO_<código> (não se descarta transferência real).
my %PROGRAMA_POR_ACAO = (
  '00SB' => 'FUNDEB',                       # complementação da União
  '0969' => 'PNATE',                        # transporte escolar
  '0E53' => 'CAMINHO_DA_ESCOLA',            # aquisição de veículos
  '0515' => 'PDDE',                         # dinheiro direto na escola
  '12KU' => 'PROINFANCIA',                  # escolas de educação infantil
  '20RP' => 'INFRAESTRUTURA_EDUC_BASICA',
  '0509' => 'APOIO_EDUC_BASICA',
  # Medido na carga de 2025 (#238): as ações abaixo caíam no fallback
  # ACAO_<código>, e a 00PI sozinha somava R$ 3,86 bi em 5.537 municípios.
  '00PI' => 'PNAE',                         # alimentação escolar
  '00OW' => 'MANUTENCAO_EDUC_INFANTIL',     # apoio à manutenção da ed. infantil
  '00SU' => 'PROINFANCIA',                  # implantação de escolas de ed. infantil
);

my %COL = (
  ano_mes   => 'ANO / MÊS',
  tipo_fav  => 'TIPO FAVORECIDO',
  uf        => 'UF',
  siafi     => 'CÓDIGO MUNICÍPIO SIAFI',
  funcao    => 'CÓDIGO FUNÇÃO',
  acao      => 'AÇÃO',
  nome_acao => 'NOME AÇÃO',
  cnpj      => 'CÓDIGO FAVORECIDO',
  nome_fav  => 'NOME FAVORECIDO',
  valor     => 'VALOR TRANSFERIDO',
);

has base_url => 'https://dadosabertos-download.cgu.gov.br/PortalDaTransparencia/saida/transferencias';
has fonte_url => 'https://portaldatransparencia.gov.br/download-de-dados/transferencias';

# Downloads inteiros que chegaram truncados (o servidor da CGU fecha a
# conexão a meio) são detectados por `unzip -t` e baixados de novo.
has tentativas_zip => 3;

# #1068: a tabela acumula anos (cada carga substitui só os seus meses); o
# manifesto também, para `/fontes` listar os arquivos de todos os anos.
has acumula_manifesto => 1;

has dir_trabalho => sub ($self) {
  return ($self->config->{dir_trabalho} // 'data/ingestao') . '/cgu';
};

# Municípios do SICONFI /entes (esfera M), com cnpj e cod_ibge. Injetável
# nos testes; na execução reaproveita o fetch (com cache) do job SICONFI.
has entes => sub ($self) {
  my $sic = EduMaps::Ingestion::Job::SICONFI->new(
    log => $self->log, config => $self->config, allowlist => $self->allowlist,
  );
  return $sic->_fetch_entes;
};

# Resolve o município do CNPJ de uma UEx (cache clean.cnpj_municipio + API
# BrasilAPI/Minha Receita). Injetável nos testes (stub sem rede).
has cnpj_provider => sub ($self) {
  require EduMaps::Data::CnpjMunicipio;
  my $dbh = eval { $self->app->schema->storage->dbh };
  return EduMaps::Data::CnpjMunicipio->new(
    log       => $self->log,
    allowlist => $self->allowlist,
    ua        => $self->ua,
    dbh       => $dbh,
  );
};

sub tabelas ($self, $args = {}) { return (TABELA, TABELA_UEX) }

# ---------------------------------------------------------------------
# Run
#
# Args: ano=AAAA (default: o último ano completo); meses=1,2 (default 1..12)
# ---------------------------------------------------------------------
sub run ($self, $args = {}) {
  my $ano = $args->{ano} // (localtime)[5] + 1900 - 1;
  die "CGU: ano inválido: $ano\n" unless $ano =~ /^\d{4}$/;
  my @meses = $self->arg_lista($args, 'meses');
  @meses = (1 .. 12) unless @meses;
  for (@meses) { die "CGU: mês inválido: $_\n" unless /^\d{1,2}$/ && $_ >= 1 && $_ <= 12 }
  my @ref = map { sprintf('%04d%02d', $ano, $_) } @meses;

  return $self->_dry_run_sanidade(\@ref) if $self->dry_run;

  $self->log_info(sprintf('CGU: transferências %s (%d mês(es)), função %s', $ano, scalar @ref, FUNCAO_EDUCACAO));

  my @leituras;
  for my $aaaamm (@ref) {
    my $csv = $self->obter_csv($aaaamm);
    push @leituras, $self->ler_csv($csv);
  }

  # O de-para SIAFI -> IBGE é derivado ANTES de resolver os CNPJs das UEx:
  # só as UEx cujo SIAFI não mapeia precisam do CNPJ (as demais resolvem pelo
  # SIAFI). Sem este filtro a primeira carga consulta ~4,6x mais CNPJs do que
  # o necessário (medido na carga de 2025: 113.729 candidatos para ~24,5 mil
  # úteis) — horas de API jogadas fora.
  my $entes = $self->entes;
  my $siafi = $self->_mapa_siafi(\@leituras, $entes);
  my $uex   = $self->_mapa_cnpj_uex(\@leituras, $siafi->{ibge_por_siafi});

  my $res = $self->resolver(\@leituras, $entes, $uex, $siafi);
  $self->registrar_orfaos($res->{orfaos});

  my $rows = $res->{linhas};
  die "CGU: nenhuma transferência de educação resolvida para município ($ano)\n" unless @$rows;

  my $dt_snapshot = strftime('%Y-%m-%d', localtime);
  my $n = $self->carregar($rows, $dt_snapshot);
  $self->registrar_acoes(\@leituras, $dt_snapshot);   # #744

  my $e = $res->{estatisticas};
  my %por_prog;
  $por_prog{ $_->{programa} }++ for @$rows;
  $self->upsert_metadata(
    TABELA,
    'CGU Portal da Transparência — Transferências (ZIP mensal {AAAAMM}_Transferencias.zip)',
    $self->fonte_url,
    'CC-BY-4.0 (CGU)',
    $n,
    sprintf('Função 12 (Educação), %s, meses %s. %d municípios; linhas (município×programa×mês) por programa: %s. '
      . 'Município pelo CNPJ da prefeitura (SICONFI /entes) ou pelo código SIAFI (de-para derivado dos próprios arquivos: %d códigos). '
      . 'PDDE às UEx agregado por município (SIAFI ou CNPJ da própria UEx: %d/%d CNPJs resolvidos). '
      . 'Fora do escopo (estados, entidades fora do PDDE): %d linhas. '
      . 'Órfãos: %d linhas (R$ %.2f) — ver cgu_orfaos.csv.',
      $ano, join(',', @meses), $e->{municipios},
      join(', ', map { "$_=$por_prog{$_}" } sort keys %por_prog),
      $e->{siafi_mapeados}, $e->{uex_cnpj_resolvidos}, $e->{uex_cnpj_total},
      $e->{fora_do_escopo}, $e->{orfaos_linhas}, $e->{orfaos_valor}),
  );
  $self->log_info("CGU: $n linhas carregadas em " . TABELA . " (dt_snapshot $dt_snapshot)");

  # #713: o PDDE por UEx, uma linha por repasse
  my $nu = $self->carregar_uex($res->{uex}, \@ref);
  # A tabela acumula anos (cada carga substitui só os seus meses): o total vem do banco.
  my $total_uex = eval { ($self->app->schema->storage->dbh->selectrow_array('SELECT count(*) FROM clean.pdde_uex'))[0] } // $nu;
  $self->upsert_metadata(
    TABELA_UEX,
    'CGU Portal da Transparência — Transferências (ZIP mensal {AAAAMM}_Transferencias.zip), PDDE (ação 0515) às UEx',
    $self->fonte_url,
    'CC-BY-4.0 (CGU)',
    $total_uex,
    sprintf('PDDE por UEx (associação da escola), uma linha por repasse. Última carga: %s, meses %s, %d linhas, %d UEx; %d linhas sem município resolvido '
      . '(codigo_ibge nulo, origem_municipio = nao_resolvido). Município pelo SIAFI ou pelo CNPJ da UEx. Estornos negativos.',
      $ano, join(',', @meses), $nu, $e->{uex_distintas}, $e->{uex_nao_resolvidas}),
  );
  $self->log_info("CGU: $nu linhas carregadas em " . TABELA_UEX);
  return $n;
}

# #713: grava o PDDE por UEx. Os meses carregados são substituídos por inteiro
# (idempotente: recarregar um mês não duplica).
sub carregar_uex ($self, $rows, $meses) {
  my $dbh = $self->app->schema->storage->dbh;
  my $n = 0;
  $dbh->begin_work;
  eval {
    $dbh->do('DELETE FROM clean.pdde_uex WHERE ano_mes = ANY(?)', undef, [ map { "$_" } @$meses ]);
    my $sth = $dbh->prepare(<<~'SQL');
      INSERT INTO clean.pdde_uex
        (cnpj_uex, nome_uex, codigo_ibge, uf, codigo_siafi, acao, nome_acao, ano_mes, valor, origem_municipio)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      SQL
    for my $r (@{ $rows // [] }) {
      $sth->execute(@{$r}{qw(cnpj_uex nome_uex codigo_ibge uf codigo_siafi acao nome_acao ano_mes valor origem_municipio)});
      $n++;
    }
    $dbh->commit;
  };
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "CGU: carga do PDDE por UEx falhou, nada gravado: $err";
  }
  return $n;
}

# Dry-run honesto: valida as URLs no allowlist e faz UMA requisição de
# sanidade (HEAD do primeiro ZIP). Nada é baixado nem gravado.
sub _dry_run_sanidade ($self, $ref) {
  my $url = $self->url_zip($ref->[0]);
  $self->exigir_allowlist($url);
  $self->exigir_allowlist(EduMaps::Ingestion::Job::SICONFI->new->base_url . '/entes');
  my $res = $self->run_with_retry(sub {
    my $tx = $self->ua->head($url);
    die(($tx->error->{message} // 'erro') . "\n") if $tx->error;
    return $tx->result;
  }, "HEAD $url");
  $self->log_info(sprintf('[DRY-RUN] CGU: %d ZIP(s) planejados (%s..%s); sanidade %s -> HTTP %s, %s bytes. Nada baixado nem gravado.',
    scalar @$ref, $ref->[0], $ref->[-1], $url, $res->code, $res->headers->content_length // '?'));
  return 0;
}

sub url_zip ($self, $aaaamm) { return $self->base_url . "/${aaaamm}_Transferencias.zip" }

# ---------------------------------------------------------------------
# Download (raw preservado) + validação do ZIP + extração do CSV
# ---------------------------------------------------------------------
sub obter_csv ($self, $aaaamm) {
  my $url = $self->url_zip($aaaamm);
  my $zip;
  for my $t (1 .. $self->tentativas_zip) {
    $zip = $self->download_file($url, undef, {}, tabelas => [TABELA]);
    last if $self->zip_integro($zip);
    $self->log->warn("[CGU] ZIP truncado/corrompido ($zip), tentativa $t/" . $self->tentativas_zip . ' — baixando de novo');
    unlink $zip;
    die "CGU: ZIP $aaaamm corrompido após " . $self->tentativas_zip . " tentativas ($url)\n"
      if $t == $self->tentativas_zip;
  }
  return $self->extrair_csv($zip);
}

# `unzip -t` lê o diretório central e o CRC de cada membro: um download
# truncado falha aqui (e não vira "arquivo existente" a reaproveitar).
sub zip_integro ($self, $zip) {
  return 0 unless -f $zip && -s $zip;
  my $rc = system('unzip', '-tqq', "$zip");
  return $rc == 0 ? 1 : 0;
}

sub extrair_csv ($self, $zip) {
  my $lista = `unzip -Z1 "$zip" 2>/dev/null`;
  my ($membro) = grep { /\.csv$/i } split /\n/, $lista;
  die "CGU: nenhum CSV dentro de $zip\n" unless $membro;
  my $dir = path($self->dir_trabalho);
  $dir->make_path;
  my $saida = $dir->child(path($membro)->basename);
  unless (-f $saida && (stat($saida))[9] >= (stat($zip))[9]) {
    my $rc = system('unzip', '-o', '-qq', "$zip", $membro, '-d', "$dir");
    die "CGU: unzip falhou (rc=$rc) para $membro\n" if $rc;
  }
  return "$saida";
}

# ---------------------------------------------------------------------
# Leitura de um CSV mensal
#
# Devolve {
#   educ        => [ {ano_mes, tipo, uf, siafi, cnpj, acao, nome_fav, valor}, ... ]  (função 12)
#   siafi_cnpj  => { siafi => { cnpj => n } }   (linhas de prefeitura, qualquer função)
#   linhas      => n,
# }
# ---------------------------------------------------------------------
sub ler_csv ($self, $arquivo) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', auto_diag => 1 });
  open my $fh, '<:encoding(latin1)', $arquivo or die "CGU: não abriu $arquivo: $!\n";
  my $header = $csv->getline($fh) or die "CGU: CSV vazio: $arquivo\n";
  $header->[0] =~ s/^\x{FEFF}//;
  my %idx = map { $header->[$_] => $_ } 0 .. $#$header;
  my @falta = grep { !exists $idx{ $COL{$_} } } sort keys %COL;
  die sprintf("CGU: colunas obrigatórias ausentes em %s: %s\n", $arquivo, join(', ', map { $COL{$_} } @falta))
    if @falta;

  my (@educ, %siafi_cnpj);
  my $linhas = 0;
  while (my $r = $csv->getline($fh)) {
    $linhas++;
    my %v = map { $_ => _limpo($r->[ $idx{ $COL{$_} } ]) } keys %COL;

    if ($v{tipo_fav} eq TIPO_MUNICIPAL && length $v{siafi} && length $v{cnpj}) {
      $siafi_cnpj{ $v{siafi} }{ $v{cnpj} }++;
    }
    next unless $v{funcao} eq FUNCAO_EDUCACAO;

    $v{valor} = _valor($v{valor});
    push @educ, {
      ano_mes => $v{ano_mes}, tipo => $v{tipo_fav}, uf => $v{uf},
      siafi => $v{siafi}, cnpj => $v{cnpj}, acao => $v{acao}, nome_acao => $v{nome_acao},
      nome_fav => $v{nome_fav}, valor => $v{valor},
    };
  }
  close $fh;
  $self->log_info(sprintf('CGU: %s — %d linhas, %d de educação', path($arquivo)->basename, $linhas, scalar @educ));
  return { educ => \@educ, siafi_cnpj => \%siafi_cnpj, linhas => $linhas };
}

sub _limpo ($s) { $s //= ''; $s =~ s/^\s+|\s+$//g; return $s }

# "2417878,87" -> 2417878.87; "-1.234,50" -> -1234.5 (o arquivo não usa
# separador de milhar, mas aceitar não custa).
sub _valor ($s) {
  return 0 unless defined $s && length $s;
  $s =~ s/\.//g;
  $s =~ s/,/./;
  die "CGU: valor não numérico: '$s'\n" unless $s =~ /^-?\d+(?:\.\d+)?$/;
  return 0 + $s;
}

sub programa_da_acao ($self, $acao) {
  return $PROGRAMA_POR_ACAO{$acao} // "ACAO_$acao";
}

# #744 (DM-02): o nome oficial de cada ação da função 12 vista nos arquivos
# (coluna NOME AÇÃO), para a tela mostrar o nome no lugar de ACAO_XXXX.
# Devolve { acao => nome } (o nome mais frequente de cada ação).
sub nomes_das_acoes ($self, $leituras) {
  my %n;
  for my $l (@$leituras) {
    $n{ $_->{acao} }{ $_->{nome_acao} }++ for grep { length($_->{acao} // '') && length($_->{nome_acao} // '') } @{ $l->{educ} };
  }
  my %out;
  for my $acao (keys %n) {
    my $c = $n{$acao};
    ($out{$acao}) = sort { $c->{$b} <=> $c->{$a} || $a cmp $b } keys %$c;
  }
  return \%out;
}

sub registrar_acoes ($self, $leituras, $dt) {
  my $nomes = $self->nomes_das_acoes($leituras);
  return 0 unless %$nomes;
  my $dbh = $self->app->schema->storage->dbh;
  return 0 unless eval { $dbh->selectrow_array("SELECT to_regclass('clean.cgu_acao_nome')") };
  my $sth = $dbh->prepare(q{INSERT INTO clean.cgu_acao_nome (acao, nome_acao, programa, visto_em) VALUES (?, ?, ?, ?)
    ON CONFLICT (acao) DO UPDATE SET nome_acao = EXCLUDED.nome_acao, programa = EXCLUDED.programa, visto_em = EXCLUDED.visto_em});
  $sth->execute($_, $nomes->{$_}, $self->programa_da_acao($_), $dt) for sort keys %$nomes;
  return scalar keys %$nomes;
}

# ---------------------------------------------------------------------
# De-para SIAFI -> IBGE, derivado das linhas de prefeitura (qualquer
# função): a prefeitura traz o SIAFI e o CNPJ, e o CNPJ está no /entes do
# SICONFI com o IBGE. Devolve { ibge_por_siafi => {...}, conflitos => n }.
#
# É derivado ANTES de resolver os CNPJs das UEx de propósito: uma UEx cujo
# SIAFI já mapeia é resolvida pelo SIAFI, e o CNPJ dela não precisa ser
# consultado (ver _mapa_cnpj_uex).
# ---------------------------------------------------------------------
sub _mapa_siafi ($self, $leituras, $entes) {
  my %ibge_por_cnpj;
  for my $e (@$entes) {
    next unless defined $e->{cod_ibge};
    (my $cnpj = $e->{cnpj} // '') =~ s/\D//g;
    $ibge_por_cnpj{$cnpj} = sprintf('%07d', $e->{cod_ibge}) if length $cnpj;
  }

  my %votos;
  for my $l (@$leituras) {
    while (my ($siafi, $cnpjs) = each %{ $l->{siafi_cnpj} }) {
      while (my ($cnpj, $n) = each %$cnpjs) {
        my $cod = $ibge_por_cnpj{$cnpj} or next;
        $votos{$siafi}{$cod} += $n;
      }
    }
  }

  my (%ibge_por_siafi, $conflitos);
  for my $siafi (keys %votos) {
    # Se um SIAFI apontar para mais de um IBGE (não deveria), vence o mais
    # frequente e o conflito é registado no log.
    my @c = sort { $votos{$siafi}{$b} <=> $votos{$siafi}{$a} || $a cmp $b } keys %{ $votos{$siafi} };
    $conflitos++ if @c > 1;
    $ibge_por_siafi{$siafi} = $c[0];
  }
  $self->log->warn("[CGU] $conflitos código(s) SIAFI com mais de um IBGE — escolhido o mais frequente")
    if $conflitos;
  return { ibge_por_siafi => \%ibge_por_siafi, conflitos => $conflitos // 0 };
}

# ---------------------------------------------------------------------
# CNPJs das UEx do PDDE (não-estaduais) -> município, via provedor
# (cache + API). Cobre as UEx sem SIAFI e o DF, ausente do de-para.
#
# $ibge_por_siafi filtra os candidatos: UEx cujo SIAFI já mapeia é resolvida
# pelo SIAFI (o CNPJ dela nunca é consultado no resolver), então consultá-la
# é desperdício. Sem o filtro a primeira carga consultava TODAS as UEx — na
# carga de 2025, 113.729 CNPJs para ~24,5 mil úteis (~4,6x).
# ---------------------------------------------------------------------
sub _mapa_cnpj_uex ($self, $leituras, $ibge_por_siafi = {}) {
  my %cand;
  for my $l (@$leituras) {
    for my $r (@{ $l->{educ} }) {
      next unless $r->{acao} eq ACAO_PDDE && $r->{tipo} !~ /Estadual/;
      next if length $r->{siafi} && $ibge_por_siafi->{ $r->{siafi} };
      $cand{ $r->{cnpj} } = 1 if length $r->{cnpj};
    }
  }
  return {} unless %cand;
  my $resolvidos = $self->cnpj_provider->municipio_por_cnpj([ sort keys %cand ]);
  my $n_ok = grep { !$_->{nao_encontrado} } values %$resolvidos;
  $self->log_info(sprintf('CGU: %d/%d CNPJs de UEx resolvidos por CNPJ', $n_ok, scalar keys %cand));
  return $resolvidos;
}

# ---------------------------------------------------------------------
# Resolução município + agregação (município × programa × mês)
#
# $leituras: lista de retornos de ler_csv; $entes: [{cod_ibge, cnpj, ente}]
# $cnpj_uex: { cnpj => { codigo_ibge, municipio, fonte } | { nao_encontrado } }
#            para as UEx do PDDE (provedor CNPJ + cache); {} quando não há.
# $siafi_mapa: { ibge_por_siafi => {...}, conflitos => n } — o que o run já
#              derivou. Quando ausente (chamada isolada), é derivado aqui.
# ---------------------------------------------------------------------
sub resolver ($self, $leituras, $entes, $cnpj_uex = {}, $siafi_mapa = undef) {
  my (%ibge_por_cnpj, %nome_por_ibge);
  for my $e (@$entes) {
    next unless defined $e->{cod_ibge};
    my $cod = sprintf('%07d', $e->{cod_ibge});
    $nome_por_ibge{$cod} = $e->{ente};
    (my $cnpj = $e->{cnpj} // '') =~ s/\D//g;
    $ibge_por_cnpj{$cnpj} = $cod if length $cnpj;
  }

  # UEx resolvidas por CNPJ: o nome do município vem da própria API, o que
  # cobre o DF (5300108), ausente do /entes (esfera M).
  my $uex_resolvidos = 0;
  for my $c (keys %$cnpj_uex) {
    my $i = $cnpj_uex->{$c};
    next if $i->{nao_encontrado};
    $uex_resolvidos++;
    $nome_por_ibge{ $i->{codigo_ibge} } //= $i->{municipio} if $i->{municipio};
  }

  # De-para SIAFI -> IBGE derivado das linhas de prefeitura. Vem pronto do
  # run (para o _mapa_cnpj_uex já ter filtrado os candidatos pelo SIAFI);
  # quando chamado isolado, deriva aqui.
  my $mapa       = $siafi_mapa // $self->_mapa_siafi($leituras, $entes);
  my $ibge_por_siafi = $mapa->{ibge_por_siafi};
  my $conflitos  = $mapa->{conflitos};

  my (%agg, %orfaos, @uex);
  my ($fora, $orf_linhas, $orf_valor) = (0, 0, 0);
  for my $l (@$leituras) {
    for my $r (@{ $l->{educ} }) {
      my ($cod, $motivo);
      if ($r->{tipo} eq TIPO_MUNICIPAL) {
        $cod = $ibge_por_cnpj{ $r->{cnpj} } // $ibge_por_siafi->{ $r->{siafi} };
        $motivo = length $r->{siafi} ? 'municipio_nao_resolvido' : 'municipio_sem_cnpj_nem_siafi'
          unless $cod;
      }
      elsif ($r->{acao} eq ACAO_PDDE && $r->{tipo} !~ /Estadual/) {
        my $info = $cnpj_uex->{ $r->{cnpj} };
        my $origem;
        if (length $r->{siafi} && $ibge_por_siafi->{ $r->{siafi} }) { $cod = $ibge_por_siafi->{ $r->{siafi} }; $origem = 'siafi' }
        elsif ($info && !$info->{nao_encontrado}) { $cod = $info->{codigo_ibge}; $origem = 'cnpj' }
        # #713: o repasse por UEx, inclusive o não resolvido (fica com o município nulo)
        push @uex, { cnpj_uex => $r->{cnpj}, nome_uex => $r->{nome_fav}, codigo_ibge => $cod, uf => $r->{uf},
                     codigo_siafi => (length $r->{siafi} ? $r->{siafi} : undef), acao => $r->{acao},
                     nome_acao => $r->{nome_acao}, ano_mes => $r->{ano_mes}, valor => $r->{valor},
                     origem_municipio => $origem // 'nao_resolvido' };
        unless ($cod) {
          if    (length $r->{siafi})                { $motivo = 'pdde_siafi_sem_correspondencia' }
          elsif ($info && $info->{nao_encontrado})  { $motivo = 'pdde_cnpj_nao_resolvido' }
          else                                      { $motivo = 'pdde_sem_siafi' }
        }
      }
      else {
        $fora++;    # estados e entidades fora do PDDE: fora do escopo
        next;
      }

      if (!$cod) {
        $orf_linhas++;
        $orf_valor += $r->{valor};
        my $k = join "\x1F", $motivo, $r->{uf}, $r->{siafi}, $r->{cnpj}, $r->{acao};
        my $o = $orfaos{$k} //= {
          motivo => $motivo, uf => $r->{uf}, siafi => $r->{siafi}, cnpj => $r->{cnpj},
          acao => $r->{acao}, favorecido => $r->{nome_fav}, linhas => 0, valor => 0,
        };
        $o->{linhas}++;
        $o->{valor} += $r->{valor};
        next;
      }
      $agg{$cod}{ $self->programa_da_acao($r->{acao}) }{ $r->{ano_mes} } += $r->{valor};
    }
  }

  my @linhas;
  for my $cod (sort keys %agg) {
    for my $prog (sort keys %{ $agg{$cod} }) {
      for my $am (sort keys %{ $agg{$cod}{$prog} }) {
        my ($ini, $fim) = _periodo($am);
        push @linhas, {
          codigo_ibge => $cod, nome_municipio => $nome_por_ibge{$cod},
          programa => $prog, valor_transferido => 0 + sprintf('%.2f', $agg{$cod}{$prog}{$am}),
          data_inicio => $ini, data_fim => $fim,
        };
      }
    }
  }

  return {
    linhas => \@linhas,
    uex    => \@uex,   # #713
    orfaos => [ sort { $b->{valor} <=> $a->{valor} || $a->{motivo} cmp $b->{motivo} } values %orfaos ],
    ibge_por_siafi => $ibge_por_siafi,
    estatisticas => {
      municipios     => scalar(keys %agg),
      siafi_mapeados => scalar(keys %$ibge_por_siafi),
      siafi_conflitos => $conflitos // 0,
      uex_cnpj_resolvidos   => $uex_resolvidos,
      uex_cnpj_total        => scalar(keys %$cnpj_uex),
      fora_do_escopo => $fora,
      orfaos_linhas  => $orf_linhas,
      orfaos_valor   => $orf_valor,
      uex_linhas     => scalar @uex,
      uex_distintas  => scalar(keys %{ { map { ($_->{cnpj_uex} => 1) } @uex } }),
      uex_nao_resolvidas => scalar(grep { $_->{origem_municipio} eq 'nao_resolvido' } @uex),
    },
  };
}

# "202502" -> ("2025-02-01", "2025-02-28")
sub _periodo ($aaaamm) {
  die "CGU: ANO / MÊS inválido: '$aaaamm'\n" unless $aaaamm =~ /^(\d{4})(\d{2})$/;
  my $t = Time::Piece->strptime("$1-$2-01", '%Y-%m-%d');
  return ($t->ymd, sprintf('%04d-%02d-%02d', $1, $2, $t->month_last_day));
}

# ---------------------------------------------------------------------
# Órfãos: relatório CSV + log (nada some em silêncio)
# ---------------------------------------------------------------------
sub registrar_orfaos ($self, $orfaos) {
  my $total = 0;
  $total += $_->{linhas} for @$orfaos;
  unless (@$orfaos) {
    $self->log_info('CGU: nenhum órfão');
    return 0;
  }
  my $dir = path($self->dir_trabalho);
  $dir->make_path;
  my $destino = $dir->child('cgu_orfaos.csv');
  my $csv = Text::CSV->new({ binary => 1, auto_diag => 1, eol => "\n" });
  open my $fh, '>:encoding(utf8)', "$destino" or die "CGU: não abriu $destino: $!\n";
  my @cols = qw(motivo uf siafi cnpj acao favorecido linhas valor);
  $csv->print($fh, \@cols);
  for my $o (@$orfaos) {
    $csv->print($fh, [ (map { $o->{$_} } qw(motivo uf siafi cnpj acao favorecido linhas)), sprintf('%.2f', $o->{valor}) ]);
  }
  close $fh or die "CGU: não fechou $destino: $!\n";
  my %por_motivo;
  $por_motivo{ $_->{motivo} } += $_->{linhas} for @$orfaos;
  $self->log->warn(sprintf('[CGU] Órfãos: %d linhas em %d grupos (%s). Relatório: %s',
    $total, scalar @$orfaos, join(', ', map { "$_=$por_motivo{$_}" } sort keys %por_motivo), $destino));
  return $total;
}

# ---------------------------------------------------------------------
# Carga (idempotente na PK)
# ---------------------------------------------------------------------
sub carregar ($self, $rows, $dt_snapshot) {
  return 0 unless $rows && @$rows;
  my $dbh = $self->app->schema->storage->dbh;
  my $sql = <<'SQL';
INSERT INTO clean.transferencia_educ
  (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
VALUES (?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (codigo_ibge, programa, data_inicio, data_fim, dt_snapshot)
DO UPDATE SET valor_transferido = EXCLUDED.valor_transferido,
              nome_municipio    = EXCLUDED.nome_municipio
SQL
  # O snapshot de um período é substituído por inteiro: uma re-execução no
  # mesmo dia com outro mapa de programas (ex.: ACAO_00PI -> PNAE) não pode
  # deixar a chave antiga para trás somando em dobro.
  my ($ini) = sort map { $_->{data_inicio} } @$rows;
  my ($fim) = reverse sort map { $_->{data_fim} } @$rows;
  my $n = 0;
  $dbh->begin_work;
  eval {
    $dbh->do(q{DELETE FROM clean.transferencia_educ
                WHERE dt_snapshot = ? AND data_inicio >= ? AND data_fim <= ?},
      undef, $dt_snapshot, $ini, $fim);
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(@{$r}{qw(codigo_ibge nome_municipio programa valor_transferido data_inicio data_fim)}, $dt_snapshot);
      $n++;
    }
    $dbh->commit;
  };
  # Capturar $@ antes do eval de rollback (armadilha medida na #165).
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "CGU: carga falhou, nada gravado: $err";
  }
  return $n;
}

1;
