package EduMaps::Ingestion::Job::SICONFI;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;

use Mojo::File qw(path);
use Mojo::JSON qw(encode_json decode_json);
use Mojo::UserAgent;
use File::Path qw(make_path);
use POSIX qw(strftime);
use Time::HiRes ();

use utf8;

has job_name => 'SICONFI';
has description => 'Ingestão SICONFI (receitas RREO; despesas e FUNDEB via DCA) via API DataLake do Tesouro';
has schedule => 'monthly';

# API DataLake do Tesouro (verificada na #165). O host real está dentro do
# spec — sem o prefixo ords/cdwhprd/siconfi/tt/ tudo devolve 404 de Azure
# Static Web Apps. Parâmetro do exercício é `an_exercicio` (não
# `exercicio`) — o esqueleto original usava o nome errado e a API
# respondia "sucesso" com count=0.
has base_url => 'https://apidatalake.tesouro.gov.br/ords/cdwhprd/siconfi/tt';
has ua       => sub { Mojo::UserAgent->new(max_redirects => 5) };

# 1 requisição por segundo (limite declarado no spec; testes passam 0)
has throttle => 1.0;
# Base parte de 3; manter leve: uma página que falha não deve abortar a
# carga inteira de um município por um 429/5xx pontual.
has max_retries => 2;

# Cache local de /entes (chave de tudo: é o cod_ibge que casa com a malha)
has entes_cache_file =>
  sub { path($ENV{TMPDIR} // '/tmp')->child('siconfi_entes.json') };

# ---------------------------------------------------------------------
# Receita do RREO — fonte: RREO-Anexo 01 (Balanço Orçamentário)
#
# O endpoint devolve TODOS os anexos do RREO de uma vez. Vários anexos
# temáticos (03, 06, 14, ...) também trazem linhas de receita, mas com
# rótulos de coluna PRÓPRIOS ('RECEITAS REALIZADAS (a)', 'PREVISÃO
# ATUALIZADA' sem o "(a)", 'PREVISÃO ATUALIZADA 2025', ...) que colidiriam
# na PK com as do Anexo 01 — e o Anexo 06/14 expõe o detalhamento RPPS
# (ReceitaDeContribuicoesDosSegurados*, ReceitaPatrimonialRPPSBruta*, ...)
# que não é a classificação econômica de receita. A fonte autoritativa é o
# Anexo 01; por isso filtra-se por `anexo` e, dentro dele, por coluna.
#
# O mesmo Anexo 01 traz as linhas de DESPESA (DOTAÇÃO*, DESPESAS*) — saem
# pela allowlist de coluna. De cada par orçamento/execução entra UMA coluna
# por classificação:
#
#   'estimativa' <- 'PREVISÃO ATUALIZADA (a)'  (a previsão corrente)
#   'realizada'  <- 'Até o Bimestre (c)'       (a execução acumulada)
#
# 'PREVISÃO INICIAL' e 'No Bimestre (b)' ficam de fora DELIBERADAMENTE:
# caem na mesma PK (codigo_ibge + exercicio + tipo_receita + coluna_receita
# + classificacao + dt_snapshot) que a atualizada/até-o-bimestre, e o
# ON CONFLICT ficaria à mercê da ordem dos itens da API. Percentuais
# ('% (b/a)', '% (c/a)') e 'SALDO (a-c)' não são valor monetário de linha.
my %COLUNA_CLASSIFICACAO = (
  'PREVISÃO ATUALIZADA (a)' => 'estimativa',
  'Até o Bimestre (c)'      => 'realizada',
);

# ---------------------------------------------------------------------
# tipo_receita por cod_conta — SÓ as folhas do RREO-Anexo 01
#
# Linhas de total/subtotal (ReceitasExcetoIntraOrcamentarias,
# ReceitaTributaria, ReceitasCorrentes, TransferenciasCorrentes,
# OutrasReceitasCorrentes, ReceitasDeOperacoesDeCredito, AlienacaoDeBens,
# ReceitaPatrimonial, ReceitaDeServicos, ...) ficam de fora: guardar o
# agregado E os filhos duplica qualquer soma posterior.
#
# 'fundeb' é preenchido a partir do DCA (Anexo I-C, fase 2 da #193): o
# endpoint RREO não expõe a linha detalhada 1.7.5.x (transferências do
# FUNDEB vêm agregadas dentro de TransferenciasCorrentes*) — nunca
# adivinhar pelo nome da conta. Detalhe no bloco do DCA abaixo.
#
# Chave não mapeada => warning no log e linha ignorada (o loader não
# inventa classificação) — por isso o mapeamento é uma allowlist explícita.
# Totais/subtotais reconhecidos (%AGREGADO) saem em silêncio; só o que não
# é folha nem agregado conhecido vira warning.
my %TIPO_POR_CONTA = (
  # --- própria: tributos, contribuições, patrimônio, serviços, multas ---
  Impostos                                    => 'propria',
  ImpostosIntra                               => 'propria',
  Taxas                                       => 'propria',
  TaxasIntra                                  => 'propria',
  ContribuicaoDeMelhoria                       => 'propria',
  ContribuicoesSociais                         => 'propria',
  ContribuicoesSociaisIntra                    => 'propria',
  ContribuicaoDeIluminacaoPublica              => 'propria',
  ReceitasImobiliarias                         => 'propria',
  ReceitasImobiliariasIntra                    => 'propria',
  ExploracaoDeRecursosNaturais                 => 'propria',
  ExploracaoDoPatrimonioIntangivel             => 'propria',
  ReceitasDeValoresMobiliarios                 => 'propria',
  ReceitasDeValoresMobiliariosIntra            => 'propria',
  OutrasReceitasPatrimoniais                   => 'propria',
  BensDireitosEValoresIncorporadosAoPatrimonioPublico => 'propria',
  ServicosAdministrativosEComerciaisGerais     => 'propria',
  ServicosAdministrativosEComerciaisGeraisIntra => 'propria',
  ServicosEAtividadesFinanceiras               => 'propria',
  OutrosServicos                               => 'propria',
  OutrosServicosIntra                          => 'propria',
  MultasEJurosDeMora                           => 'propria',
  MultasEJurosDeMoraIntra                      => 'propria',
  IndenizacoesERestituicoes                    => 'propria',
  IndenizacoesERestituicoesIntra               => 'propria',
  ReceitaDaCessaoDeDireitos                    => 'propria',
  ReceitaDeConcessoesEPermissoes               => 'propria',
  ReceitasCorrentesDiversas                    => 'propria',
  ReceitasCorrentesDiversasIntra               => 'propria',
  # --- transferência: intergovernamentais correntes e de capital ---
  TransferenciasCorrentesDaUniaoEDeSuasEntidades => 'transferencia',
  TransferenciasCorrentesDosEstadosEDoDistritoFederalEDeSuasEntidades => 'transferencia',
  TransferenciasCorrentesDeInstituicoesPrivadas => 'transferencia',
  TransferenciasCorrentesDeOutrasInstituicoesPublicas => 'transferencia',
  TransferenciasCorrentesDosMunicipiosEDeSuasEntidadesIntra => 'transferencia',
  OutrasTransferenciasCorrentes                => 'transferencia',
  # 1.7.5 — filha de TransferenciasCorrentes (não é agregada)
  TransferenciasCorrentesDoExterior            => 'transferencia',
  TransferenciasDeCapitalDaUniaoEDeSuasEntidades => 'transferencia',
  TransferenciasDeCapitalDosEstadosEDoDistritoFederalEDeSuasEntidades => 'transferencia',
  TransferenciasDeCapitalDeInstituicoesPrivadas => 'transferencia',
  TransferenciasdeCapitalDosMunicipiosEDeSuasEntidadesIntra => 'transferencia',
  # --- outros: capital próprio (crédito, alienação, amortização, ...) ---
  OperacoesDeCreditoInternas                   => 'outros',
  OperacoesDeCreditoExternas                   => 'outros',
  AlienacaoDeBensImoveis                       => 'outros',
  AlienacaoDeBensImoveisIntra                  => 'outros',
  AlienacaoDeBensMoveis                        => 'outros',
  AlienacaoDeBensMoveisIntra                   => 'outros',
  AmortizacoesDeEmprestimos                    => 'outros',
  MultasEJurosDeMoraDasReceitasDeCapital       => 'outros',
  SaldoDeExerciciosAnterioresUtilizadosParaCreditosAdicionais => 'outros',
  SuperavitFinanceiro                          => 'outros',
);

# Totais/subtotais do Anexo 01 reconhecidos e descartados de propósito
# (guardar o agregado E os filhos duplica qualquer soma). Não geram
# warning — o warning fica reservado para chave realmente desconhecida.
my %AGREGADO = map { $_ => 1 } qw(
  ReceitasExcetoIntraOrcamentarias ReceitasIntraOrcamentarias
  ReceitasIntraOrcamentariasTotal SubtotalDasReceitas TotalReceitas
  TotalReceitasComDeficit ReceitasCorrentes ReceitasCorrentesIntra
  ReceitasDeCapital ReceitasDeCapitalIntra ReceitaTributaria
  ReceitaTributariaIntra ReceitaDeContribuicoes ReceitaDeContribuicoesIntra
  ReceitaPatrimonial ReceitaPatrimonialIntra ReceitaDeServicos
  ReceitaDeServicosIntra TransferenciasCorrentes TransferenciasCorrentesIntra
  TransferenciasDeCapital TransferenciasDeCapitalIntra OutrasReceitasCorrentes
  OutrasReceitasCorrentesIntra OutrasReceitasDeCapital
  OutrasReceitasDeCapitalIntra RREO1OutrasReceitasDeCapital
  RREO1OutrasReceitasDeCapitalIntra AlienacaoDeBens AlienacaoDeBensIntra
  ReceitasDeOperacoesDeCredito
);

# Só o RREO-Anexo 01 (Balanço Orçamentário) tem a classificação econômica
# de receita que interessa. Tolerante à variante sem zero (Anexo 1).
sub _anexo_receita ($anexo) {
  return defined $anexo && $anexo =~ /\bAnexo 0?1$/ ? 1 : 0;
}

# ---------------------------------------------------------------------
# Tabelas (#231): o Runner registra o estado da tentativa nelas.
#
# O FUNDEB entra em clean.siconfi_receita, mas vem de OUTRA fonte (DCA
# Anexo I-C) e de outra execução (--arg dca). Antes ele gravava a metadata
# na linha de clean.siconfi_receita, apagando a proveniência do RREO. Agora
# tem a sua própria linha em import_metadata: 'clean.siconfi_receita#fundeb'
# (tabela#recorte — não é uma tabela física; é a proveniência do recorte
# tipo_receita='fundeb' dentro dela).
# ---------------------------------------------------------------------
use constant {
  TAB_RECEITA => 'clean.siconfi_receita',
  TAB_DESPESA => 'clean.siconfi_despesa',
  TAB_FUNDEB  => 'clean.siconfi_receita#fundeb',
  TAB_EXECUCAO => 'clean.siconfi_execucao_educacao',
  TAB_MINIMOS  => 'clean.siconfi_minimos_educacao',
};

sub tabelas ($self, $args = {}) {
  return (TAB_MINIMOS) if $args->{minimos};                  # #721
  return (TAB_EXECUCAO, TAB_MINIMOS) if $args->{execucao};
  return $args->{dca} ? (TAB_DESPESA, TAB_FUNDEB) : (TAB_RECEITA);
}

# ---------------------------------------------------------------------
# Run
#
# Args (via `ingestion_runner.pl --arg`): cod_ibge | uf=SP,RJ | todos;
# exercicio, nr_periodo, dca, max_municipios, dt_snapshot.
#
# --dry-run (honesto, #231): resolve a lista de municípios (/entes, com
# cache) e faz UMA requisição de sanidade (o primeiro município), mapeando
# sem gravar. Não percorre a malha: 645 municípios de SP a 1 req/s não são
# um "teste".
# ---------------------------------------------------------------------
sub run ($self, $args = {}) {
  return $self->run_execucao($args) if $args->{execucao} || $args->{minimos};
  $self->{_carga} = {};
  $self->{_rreo_simplificado} = 0;
  $self->{_populacao} = {};
  my @cod = $self->_municipios_alvo($args);
  my $total = 0;

  # strict_zero: município único morre com count==0 (falso sucesso). Na
  # malha, demonstrativo ainda não publicado é comum (medido 2026-10-13:
  # municípios pequenos de SP sem RREO 2026/2) e é avisado e pulado — RREO e
  # DCA com a mesma regra; antes, o primeiro município sem RREO abortava a
  # malha inteira. Malha sem NENHUM município com dado morre (abaixo).
  my $malha = @cod > 1 || $args->{uf} || $args->{todos};

  if ($self->dry_run && @cod > 1) {
    # Amostra: o município mais populoso da seleção (o mais provável de ter
    # publicado o demonstrativo), e não o primeiro da lista.
    my $pop = $self->{_populacao} // {};
    my ($amostra) = sort { ($pop->{$b} // 0) <=> ($pop->{$a} // 0) || $a cmp $b } @cod;
    $self->log_info(sprintf('[DRY-RUN] SICONFI: %d municípios planejados (%s); sanidade com 1 (%s, o mais populoso)',
      scalar @cod, ($args->{dca} ? 'DCA' : 'RREO'), $amostra));
    @cod = ($amostra);
  }

  for my $i (0 .. $#cod) {
    $self->_throttle if $i > 0;
    if ($args->{dca}) {
      $total += $self->ingest_municipio_dca(%$args, cod_ibge => $cod[$i],
        ($malha ? (strict_zero => 0) : ()));
    }
    else {
      $total += $self->ingest_municipio_receita(%$args, cod_ibge => $cod[$i],
        ($malha ? (strict_zero => 0) : ()));
    }
  }
  die sprintf("SICONFI: nenhum dos %d município(s) alvo devolveu dado (%s, exercício %s) — malha vazia NÃO é sucesso\n",
      scalar @cod, ($args->{dca} ? 'DCA' : 'RREO'), $args->{exercicio} // (localtime)[5] + 1900)
    if $malha && @cod && !$total;

  $self->_registrar_metadata($args, scalar @cod);
  $self->log_info(($self->dry_run ? '[DRY-RUN] ' : '') . "SICONFI: $total linhas no total da execução");
  return $total;
}

sub _municipios_alvo ($self, $args) {
  return (sprintf('%07d', $args->{cod_ibge})) if $args->{cod_ibge};

  my @ufs = map { uc } $self->arg_lista($args, 'uf');
  if (@ufs || $args->{todos}) {
    my %uf = map { $_ => 1 } @ufs;
    my $entes = $self->_fetch_entes;
    my @sel = grep { !@ufs || $uf{ uc($_->{uf} // '') } } @$entes;
    $self->{_populacao} = { map { sprintf('%07d', $_->{cod_ibge}) => ($_->{populacao} // 0) } @sel };
    my @cod = map { sprintf('%07d', $_->{cod_ibge}) } @sel;
    my $max = $args->{max_municipios} // scalar @cod;
    @cod = @cod[0 .. $max - 1] if $max < @cod;
    $self->log_info('SICONFI: ' . scalar(@cod) . ' municípios a carregar (uf=' . (@ufs ? join(',', @ufs) : '*') . ')');
    die 'SICONFI: nenhum município casou uf=' . join(',', @ufs) . "\n" unless @cod;
    return @cod;
  }

  # Fase 1 (escopo mínimo da #165): São Paulo quando nada é pedido
  return ('3550308');
}

# Soma da EXECUÇÃO por tabela (#231): o row_count do import_metadata é o
# total carregado na execução, e não o do último município (antes, cada
# _load_* fazia o upsert com a contagem do seu município).
sub _contar ($self, $tabela, $n) {
  $self->{_carga}{$tabela}{linhas} += $n;
  $self->{_carga}{$tabela}{municipios}++ if $n;
  return $n;
}

sub _registrar_metadata ($self, $args, $n_alvo) {
  my $c = $self->{_carga} // {};
  my $ex = $args->{exercicio} // (localtime)[5] + 1900;
  my %meta = (
    TAB_RECEITA() => [
      'API Tesouro Nacional SICONFI receitas (RREO)',
      $self->base_url . '/rreo',
      "Ingestão #165. classificacao: 'estimativa' = PREVISÃO ATUALIZADA (a); 'realizada' = Até o Bimestre (c). Exercício %s, período %s.",
      [ $ex, $args->{nr_periodo} // 2 ],
    ],
    TAB_DESPESA() => [
      'API Tesouro Nacional SICONFI despesas por função (DCA-Anexo I-E)',
      $self->base_url . '/dca',
      "Ingestão #193. classificacao: 'realizada'. Granularidade: linha de função (subfuncao=0). Exercício %s.",
      [ $ex ],
    ],
    TAB_FUNDEB() => [
      'API Tesouro Nacional SICONFI receitas FUNDEB (DCA-Anexo I-C)',
      $self->base_url . '/dca',
      "Ingestão #193. Linhas tipo_receita='fundeb' de clean.siconfi_receita: 1.7.5.1.00.0.0 (FUNDEB) e 1.7.1.5.00.0.0 (Complementação da União). Exercício %s.",
      [ $ex ],
    ],
  );
  for my $t (sort keys %$c) {
    my $linhas = $c->{$t}{linhas} or next;
    my ($file, $url, $nota, $p) = @{ $meta{$t} };
    $self->upsert_metadata($t, $file, $url, 'Domínio público (Tesouro Nacional)', $linhas,
      sprintf($nota, @$p) . sprintf(' Execução: %d linhas de %d município(s) com dado, de %d alvo(s).',
        $linhas, $c->{$t}{municipios} // 0, $n_alvo)
      . ($t eq TAB_RECEITA && $self->{_rreo_simplificado}
        ? sprintf(' %d município(s) via RREO Simplificado (LRF art. 63).', $self->{_rreo_simplificado}) : ''));
  }
}

# ---------------------------------------------------------------------
# Receita (RREO) de um município
# ---------------------------------------------------------------------
sub ingest_municipio_receita ($self, %args) {
  my $cod_ibge = $args{cod_ibge} or die "cod_ibge e obrigatorio\n";
  my $exercicio = $args{exercicio} // (localtime)[5] + 1900;
  my $periodo   = $args{nr_periodo} // 2;              # RREO bimestre
  my $dt_snapshot = $args{dt_snapshot} // strftime('%Y-%m-%d', localtime);

  my $rows = $self->_fetch_rreo(
    exercicio   => $exercicio,
    nr_periodo  => $periodo,
    id_ente     => $cod_ibge,
    dt_snapshot => $dt_snapshot,
    strict_zero => $args{strict_zero} // 1,
  );
  return 0 unless $rows;

  return $self->_load_receita($rows);
}

# ---------------------------------------------------------------------
# RREO: /rreo
# params da API: an_exercicio, nr_periodo, co_tipo_demonstrativo,
# id_ente (= cod_ibge, obrigatório e não vem no /entes)
#
# #234: municípios com menos de 50 mil habitantes podem publicar o
# "RREO Simplificado" (LRF art. 63). Com co_tipo_demonstrativo=RREO eles
# devolvem 0 itens — medido 2026-10-13: ~metade da malha 2025/6 pulada.
# O Anexo 01 do simplificado tem as mesmas colunas e cod_conta, então
# cai-se para ele quando o RREO completo vem vazio.
# ---------------------------------------------------------------------
use constant DEMONSTRATIVOS_RREO => ('RREO', 'RREO Simplificado');

# Desempenho da malha (#234): o loader só usa o Anexo 01, e a API filtra
# por no_anexo (689 itens de 4042 em SP 2025/6). Com páginas de 5000 (a API
# aceita), um município custa 1 GET em vez de ~5 — a 1 req/s, a malha
# nacional cai de ~10 h para ~2 h. A paginação por hasMore continua.
use constant ANEXO_RECEITA => 'RREO-Anexo 01';
use constant LIMITE_PAGINA => 5000;

sub _fetch_rreo ($self, %args) {
  my $cod_ibge = delete $args{id_ente} // delete $args{cod_ibge};
  die "id_ente (cod_ibge) e obrigatorio\n" unless defined $cod_ibge;
  my $exercicio = delete $args{exercicio} // (localtime)[5] + 1900;
  my $periodo   = delete $args{nr_periodo} // 2;
  my $dt_snapshot = delete $args{dt_snapshot};
  my $strict = delete $args{strict_zero} // 1;

  $self->exigir_allowlist($self->base_url . '/rreo');
  my @items;
  my @demonstrativos = DEMONSTRATIVOS_RREO;
  for my $i (0 .. $#demonstrativos) {
    $self->_throttle if $i > 0;
    @items = $self->_paginas_rreo({
      an_exercicio          => $exercicio,
      nr_periodo            => $periodo,
      co_tipo_demonstrativo => $demonstrativos[$i],
      no_anexo              => ANEXO_RECEITA,
      id_ente               => $cod_ibge,
      limit                 => LIMITE_PAGINA,
      offset                => 0,
      %args,
    });
    if (@items) {
      $self->{_rreo_simplificado}++ if $i > 0;
      last;
    }
  }

  # Armadilha crítica: HTTP 200 com count==0 é falso sucesso. Município
  # que devia ter RREO devolvendo lista vazia é erro de parâmetro/dado —
  # não pode passar como carga concluída.
  if (@items == 0) {
    my $msg = sprintf("SICONFI /rreo devolveu 0 itens para cod_ibge=%s (exercicio=%s periodo=%s; RREO e RREO Simplificado)",
      $cod_ibge, $exercicio, $periodo);
    die $msg . " — HTTP 200 com count==0 NAO e sucesso; conferir parametros (an_exercicio e o nome correto)\n"
      if $strict;
    $self->log->warn('[' . $self->job_name . "] $msg — RREO provavelmente ainda nao publicado (pulado)");
    return undef;
  }

  return $self->_map_receitas($cod_ibge, $exercicio, \@items, $dt_snapshot);
}

# Todas as páginas de um /rreo (um demonstrativo).
sub _paginas_rreo ($self, $p) {
  my %p = %$p;
  my $cod_ibge = $p{id_ente};
  my @items;
  my ($page, $max_pages) = (0, 500);

  while ($page++ < $max_pages) {
    my $tx = $self->run_with_retry(sub {
      my $t = $self->ua->get($self->base_url . '/rreo' => form => { %p });
      die sprintf("SICONFI /rreo: HTTP %d (offset=%d)", $t->res->code, $p{offset})
        unless $t->res->code == 200;
      return $t;
    }, "rreo $cod_ibge offset=$p{offset}");

    my $json = $tx->res->json;
    last unless $json && ref($json) eq 'HASH' && $json->{items} && @{$json->{items}};
    push @items, @{$json->{items}};

    # `count` é POR PÁGINA (limit=2 => count=2), não o total — a
    # paginação decide-se por hasMore (sinal autoritativo). A página curta
    # é só um fallback para respostas sem o campo.
    last if defined $json->{hasMore} && !$json->{hasMore};
    # Fallback apenas para respostas sem o campo hasMore — uma página curta
    # com hasMore=true não pode ser tratada como fim.
    last if !defined $json->{hasMore} && @{$json->{items}} < $p{limit};
    $p{offset} += $p{limit};
    $self->_throttle;
  }
  return @items;
}

# ---------------------------------------------------------------------
# Mapeamento RREO -> clean.siconfi_receita
# ---------------------------------------------------------------------
sub _map_receitas ($self, $cod_ibge, $exercicio, $items, $dt_snapshot) {
  $dt_snapshot //= strftime('%Y-%m-%d', localtime);
  my @out;
  my %ignorados;

  for my $it (@$items) {
    next unless defined $it->{coluna} && defined $it->{valor};
    # só o Anexo 01: os anexos temáticos repetem receita com outros rótulos
    next unless _anexo_receita($it->{anexo});
    my $class = $COLUNA_CLASSIFICACAO{$it->{coluna}};
    next unless $class;    # % / SALDO / despesa / previsão inicial saem

    my $tipo = $TIPO_POR_CONTA{$it->{cod_conta}};
    unless ($tipo) {
      # Total/subtotal conhecido sai em silêncio; linha desconhecida avisa.
      $ignorados{$it->{cod_conta}}++ unless $AGREGADO{$it->{cod_conta}};
      next;
    }

    push @out, {
      codigo_ibge       => sprintf('%07d', $cod_ibge),
      exercicio         => $exercicio + 0,
      tipo_receita      => $tipo,
      # A API devolve cod_conta como CHAVE (ex.: 'Impostos'), não como o
      # código numérico 1.1.1.1.01 da API antiga — aqui é exatamente isto
      # que distingue as linhas (e é o que o comentário do schema chama
      # de "código da coluna SICONFI").
      coluna_receita    => $it->{cod_conta},
      descricao_receita => $it->{conta} // undef,
      # ORDS devolve número JSON; `+ 0` normaliza NV. String com vírgula
      # não é esperada neste endpoint (verificado) — se aparecer, o teste
      # de mapeamento denuncia.
      valor             => $it->{valor} + 0,
      classificacao     => $class,
      dt_snapshot       => $dt_snapshot,
    };
  }

  if (keys %ignorados) {
    $self->log->warn('[' . $self->job_name . "] cod_contas receita nao mapeados (ignorados): "
      . join(', ', sort keys %ignorados));
  }

  return \@out;
}

# ---------------------------------------------------------------------
# Load idempotente em clean.siconfi_receita
# ---------------------------------------------------------------------
sub _load_receita ($self, $rows) {
  return 0 if !$rows || !@$rows;
  if ($self->dry_run) {
    $self->log_info('[DRY-RUN] Carregaria ' . scalar(@$rows) . ' linhas em clean.siconfi_receita');
    return scalar @$rows;
  }

  my $dbh = $self->app->schema->storage->dbh;
  my $sql = <<'SQL';
INSERT INTO clean.siconfi_receita
  (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita,
   valor, classificacao, dt_snapshot)
VALUES (?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (codigo_ibge, exercicio, tipo_receita, coluna_receita,
             classificacao, dt_snapshot)
DO UPDATE SET valor = EXCLUDED.valor,
              descricao_receita = EXCLUDED.descricao_receita
SQL

  my $loaded = 0;
  $dbh->begin_work;
  eval {
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(
        $r->{codigo_ibge}, $r->{exercicio}, $r->{tipo_receita},
        $r->{coluna_receita}, $r->{descricao_receita}, $r->{valor},
        $r->{classificacao}, $r->{dt_snapshot},
      );
      $loaded++;
    }
    $dbh->commit;
  };
  # CAPTURAR $@ ANTES do eval de rollback: o eval interno limpa $@, e o
  # erro original se perde (medido — a falha vindo do rollback abortava o
  # processo com a mensagem vazia, impossível de diagnosticar).
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "SICONFI _load_receita falhou: $err";
  }

  $self->log_info("SICONFI: $loaded linhas em clean.siconfi_receita");
  return $self->_contar(TAB_RECEITA, $loaded);
}

# ---------------------------------------------------------------------
# DCA (demonstrações contábeis anuais, DCASP) — fase 2 (#193)
# ---------------------------------------------------------------------
#
# A pergunta da #193 ("FUNDEB detalhado sai pelo /rreo ou pelo /dca//rgf?")
# foi respondida com medição (2026-10-08): só o /dca. O RREO não traz
# anexo de ensino (2023-2025 medidos) e o /rgf devolve 0. No DCA:
#
#   Anexo I-E  despesa por função/subfunção — códigos numéricos no texto
#              da conta ('12 - Educação', '12.361 - Ensino Fundamental') e
#              colunas Empenhadas/Liquidadas/Pagas (o Anexo 02 do RREO só
#              tem nomes e não tem 'pagas').
#   Anexo I-C  demonstrativo da receita — classificador numérico
#              (1.7.5.1.00.0.0 = FUNDEB; 1.7.1.5.00.0.0 = Complementação
#              da União ao FUNDEB).
#
# `run` com `dca => 1` carrega despesa e FUNDEB de um só fetch por
# município. O exercício é o ANUAL FECHADO (não há bimestre).

# ---------------------------------------------------------------------
# DCA de um município: despesa (I-E) + FUNDEB (I-C) em uma passada
# ---------------------------------------------------------------------
sub ingest_municipio_dca ($self, %args) {
  my $cod_ibge = $args{cod_ibge} or die "cod_ibge e obrigatorio\n";
  my $exercicio = $args{exercicio} // (localtime)[5] + 1900;
  my $dt_snapshot = $args{dt_snapshot} // strftime('%Y-%m-%d', localtime);

  my $items = $self->_fetch_dca(
    id_ente     => $cod_ibge,
    exercicio   => $exercicio,
    strict_zero => $args{strict_zero} // 1,
  );
  return 0 unless $items;

  my $despesas = $self->_map_despesas($cod_ibge, $exercicio, $items, $dt_snapshot);
  my $fundeb   = $self->_map_fundeb($cod_ibge, $exercicio, $items, $dt_snapshot);

  my $n1 = $self->_load_despesa($despesas);
  my $n2 = $self->_load_fundeb($fundeb);
  $self->log_info("SICONFI: $n1 linhas em clean.siconfi_despesa, $n2 em clean.siconfi_receita (fundeb) — $cod_ibge/$exercicio");
  return $n1 + $n2;
}

# ---------------------------------------------------------------------
# DCA: /dca
# params da API: an_exercicio, id_ente (= cod_ibge), limit/offset.
# Sem co_tipo_demonstracao: o default devolve o DCASP anual completo
# (anexos I-AB, I-C, I-D, I-E, I-F, I-G, I-HI). Paginação por hasMore,
# igual ao /rreo.
# strict_zero=1 (município único): count==0 morre, como na fase 1.
# strict_zero=0 (iteração da malha): município que ainda não publicou o
# DCA anual é avisado e pulado — não aborta a carga inteira.
# ---------------------------------------------------------------------
sub _fetch_dca ($self, %args) {
  my $cod_ibge = delete $args{id_ente} // delete $args{cod_ibge};
  die "id_ente (cod_ibge) e obrigatorio\n" unless defined $cod_ibge;
  my $exercicio = delete $args{exercicio} // (localtime)[5] + 1900;
  my $strict = delete $args{strict_zero} // 1;

  my %p = (
    an_exercicio => $exercicio,
    id_ente      => $cod_ibge,
    limit        => LIMITE_PAGINA,
    offset       => 0,
    %args,
  );

  $self->exigir_allowlist($self->base_url . '/dca');
  my @items;
  my ($page, $max_pages) = (0, 500);

  while ($page++ < $max_pages) {
    my $tx = $self->run_with_retry(sub {
      my $t = $self->ua->get($self->base_url . '/dca' => form => { %p });
      die sprintf("SICONFI /dca: HTTP %d (offset=%d)", $t->res->code, $p{offset})
        unless $t->res->code == 200;
      return $t;
    }, "dca $cod_ibge offset=$p{offset}");

    my $json = $tx->res->json;
    last unless $json && ref($json) eq 'HASH' && $json->{items} && @{$json->{items}};
    push @items, @{$json->{items}};

    # `count` é POR PÁGINA (limit=2 => count=2), não o total — a
    # paginação decide-se por hasMore (sinal autoritativo).
    last if defined $json->{hasMore} && !$json->{hasMore};
    # Fallback apenas para respostas sem o campo hasMore — uma página curta
    # com hasMore=true não pode ser tratada como fim.
    last if !defined $json->{hasMore} && @{$json->{items}} < $p{limit};
    $p{offset} += $p{limit};
    $self->_throttle;
  }

  if (@items == 0) {
    my $msg = sprintf("SICONFI /dca devolveu 0 itens para cod_ibge=%s (exercicio=%s) — DCA anual provavelmente ainda nao publicado",
      $cod_ibge, $exercicio);
    if ($strict) {
      die $msg . " (HTTP 200 com count==0 NAO e sucesso)\n";
    }
    $self->log->warn('[' . $self->job_name . "] $msg (pulado)");
    return undef;
  }

  return \@items;
}

# ---------------------------------------------------------------------
# Despesa: DCA-Anexo I-E (execução das despesas por função)
#           -> clean.siconfi_despesa
#
# A linha de FUNÇÃO traz o código no texto da conta ('12 - Educação'); os
# descendentes ('12.361 - Ensino Fundamental') e os buckets sintéticos
# ('FU12 - Demais Subfunções') ficam de fora DELIBERADAMENTE: medido no
# SP 2024, a soma das subfunções não fecha com o total oficial da função
# (diff ~8%) — guardar filhos E pai duplicaria qualquer soma, e guardar só
# os filhos distorceria o total da função 12 que o esforço fiscal usa.
# A linha de função vira subfuncao = 0 (total oficial do demonstrativo).
#
# Colunas: Empenhadas -> valor_empenhado; Liquidadas -> valor_liquidado;
# Pagas -> valor_pago. Inscrições de restos a pagar e colunas não mapeadas
# saem (não são gasto executado da função).
# ---------------------------------------------------------------------
my %COLUNA_DESPESA = (
  'Despesas Empenhadas' => 'valor_empenhado',
  'Despesas Liquidadas' => 'valor_liquidado',
  'Despesas Pagas'      => 'valor_pago',
);

sub _map_despesas ($self, $cod_ibge, $exercicio, $items, $dt_snapshot) {
  $dt_snapshot //= strftime('%Y-%m-%d', localtime);
  my %by;
  my %desconhecidas;

  for my $it (@$items) {
    next unless ($it->{anexo} // '') eq 'DCA-Anexo I-E';
    next unless defined $it->{coluna} && defined $it->{valor};
    my $slot = $COLUNA_DESPESA{$it->{coluna}};
    unless ($slot) {
      $desconhecidas{$it->{coluna}}++
        unless $it->{coluna} =~ /Restos a Pagar/;
      next;
    }
    my $conta = $it->{conta} // '';
    my ($funcode) = $conta =~ /^(\d{2}) - / or next;
    my $descricao = $conta;
    $descricao =~ s/^\d{2} - //;
    $by{$funcode}{$slot}      = $it->{valor} + 0;
    $by{$funcode}{descricao}  = $descricao;
  }

  if (keys %desconhecidas) {
    $self->log->warn('[' . $self->job_name . '] colunas despesa nao mapeadas no DCA I-E (ignoradas): '
      . join(', ', sort keys %desconhecidas));
  }

  my @out;
  for my $f (sort keys %by) {
    push @out, {
      codigo_ibge       => sprintf('%07d', $cod_ibge),
      exercicio         => $exercicio + 0,
      funcao            => $f + 0,
      subfuncao         => 0,              # linha de função (total oficial)
      descricao_despesa => $by{$f}{descricao},
      valor_empenhado   => $by{$f}{valor_empenhado},
      valor_liquidado   => $by{$f}{valor_liquidado},
      valor_pago        => $by{$f}{valor_pago},
      classificacao     => 'realizada',
      dt_snapshot       => $dt_snapshot,
    };
  }

  return \@out;
}

# ---------------------------------------------------------------------
# FUNDEB: DCA-Anexo I-C (demonstrativo da receita) -> clean.siconfi_receita
#
# Só as duas contas do FUNDEB, identificadas pelo classificador numérico
# (chave robusta — nada de de-para por nome):
#   1.7.5.1.00.0.0  FUNDEB (transferências dos estados)
#   1.7.1.5.00.0.0  Complementação da União ao FUNDEB
# Ambas viram tipo_receita='fundeb'. FNDE / Salário-Educação / convênios
# (1.7.1.4.x, 1.7.2.4.51) NÃO entram: já estão contidos no agregado
# 'transferencia' do RREO (fase 1) e entrariam DUAS vezes no total.
#
# Valor = 'Receitas Brutas Realizadas'; as colunas de dedução saem.
# ---------------------------------------------------------------------
my %FUNDEB_CONTA = map { $_ => 1 } qw(
  1.7.5.1.00.0.0
  1.7.1.5.00.0.0
);

sub _map_fundeb ($self, $cod_ibge, $exercicio, $items, $dt_snapshot) {
  $dt_snapshot //= strftime('%Y-%m-%d', localtime);
  my @out;

  for my $it (@$items) {
    next unless ($it->{anexo} // '') eq 'DCA-Anexo I-C';
    next unless ($it->{coluna} // '') eq 'Receitas Brutas Realizadas';
    my $cod = $it->{cod_conta} // '';
    $cod =~ s/^RO//;                # ORDS prefixa 'RO' nos itens de receita
    next unless $FUNDEB_CONTA{$cod};
    my $descricao = $it->{conta} // '';
    $descricao =~ s/^[0-9.]+ - //;  # tira o código do texto

    push @out, {
      codigo_ibge       => sprintf('%07d', $cod_ibge),
      exercicio         => $exercicio + 0,
      tipo_receita      => 'fundeb',
      coluna_receita    => $cod,
      descricao_receita => $descricao,
      valor             => $it->{valor} + 0,
      classificacao     => 'realizada',
      dt_snapshot       => $dt_snapshot,
    };
  }

  return \@out;
}

# ---------------------------------------------------------------------
# Load idempotente em clean.siconfi_despesa (PK da fase 2 #193:
# codigo_ibge + exercicio + funcao + subfuncao + classificacao + snapshot)
# ---------------------------------------------------------------------
sub _load_despesa ($self, $rows) {
  return 0 if !$rows || !@$rows;
  if ($self->dry_run) {
    $self->log_info('[DRY-RUN] Carregaria ' . scalar(@$rows) . ' linhas em clean.siconfi_despesa');
    return scalar @$rows;
  }

  my $dbh = $self->app->schema->storage->dbh;
  my $sql = <<'SQL';
INSERT INTO clean.siconfi_despesa
  (codigo_ibge, exercicio, funcao, subfuncao, descricao_despesa,
   valor_empenhado, valor_liquidado, valor_pago, classificacao, dt_snapshot)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (codigo_ibge, exercicio, funcao, subfuncao, classificacao,
             dt_snapshot)
DO UPDATE SET descricao_despesa = EXCLUDED.descricao_despesa,
              valor_empenhado  = EXCLUDED.valor_empenhado,
              valor_liquidado  = EXCLUDED.valor_liquidado,
              valor_pago       = EXCLUDED.valor_pago
SQL

  my $loaded = 0;
  $dbh->begin_work;
  eval {
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(
        $r->{codigo_ibge}, $r->{exercicio}, $r->{funcao}, $r->{subfuncao},
        $r->{descricao_despesa}, $r->{valor_empenhado}, $r->{valor_liquidado},
        $r->{valor_pago}, $r->{classificacao}, $r->{dt_snapshot},
      );
      $loaded++;
    }
    $dbh->commit;
  };
  # CAPTURAR $@ ANTES do eval de rollback (mesma armadilha medida na #165)
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "SICONFI _load_despesa falhou: $err";
  }

  $self->log_info("SICONFI: $loaded linhas em clean.siconfi_despesa");
  return $self->_contar(TAB_DESPESA, $loaded);
}

# ---------------------------------------------------------------------
# Load idempotente do FUNDEB em clean.siconfi_receita
# ---------------------------------------------------------------------
sub _load_fundeb ($self, $rows) {
  return 0 if !$rows || !@$rows;
  if ($self->dry_run) {
    $self->log_info('[DRY-RUN] Carregaria ' . scalar(@$rows) . ' linhas em clean.siconfi_receita (fundeb)');
    return scalar @$rows;
  }

  my $dbh = $self->app->schema->storage->dbh;
  my $sql = <<'SQL';
INSERT INTO clean.siconfi_receita
  (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita,
   valor, classificacao, dt_snapshot)
VALUES (?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (codigo_ibge, exercicio, tipo_receita, coluna_receita,
             classificacao, dt_snapshot)
DO UPDATE SET valor = EXCLUDED.valor,
              descricao_receita = EXCLUDED.descricao_receita
SQL

  my $loaded = 0;
  $dbh->begin_work;
  eval {
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(
        $r->{codigo_ibge}, $r->{exercicio}, $r->{tipo_receita},
        $r->{coluna_receita}, $r->{descricao_receita}, $r->{valor},
        $r->{classificacao}, $r->{dt_snapshot},
      );
      $loaded++;
    }
    $dbh->commit;
  };
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "SICONFI _load_fundeb falhou: $err";
  }

  $self->log_info("SICONFI: $loaded linhas FUNDEB em clean.siconfi_receita");
  return $self->_contar(TAB_FUNDEB, $loaded);
}

# ---------------------------------------------------------------------
# /entes -> cache local (chave de iteração da malha)
# ---------------------------------------------------------------------
sub _fetch_entes ($self) {
  my $cache = $self->entes_cache_file;
  if (-f $cache && -M $cache < 7) {
    my $cached = eval { decode_json(path($cache)->slurp) };
    return $cached if $cached && ref($cached) eq 'ARRAY' && @$cached;
  }

  $self->exigir_allowlist($self->base_url . '/entes');
  my @todos;
  my %p = (limit => 1000, offset => 0);
  my ($page, $max_pages) = (0, 50);

  while ($page++ < $max_pages) {
    my $tx = $self->run_with_retry(sub {
      my $t = $self->ua->get($self->base_url . '/entes' => form => { %p });
      die "SICONFI /entes: HTTP " . $t->res->code unless $t->res->code == 200;
      return $t;
    }, "entes offset=$p{offset}");

    my $json = $tx->res->json;
    last unless $json && $json->{items} && @{$json->{items}};
    push @todos, @{$json->{items}};
    last if defined $json->{hasMore} && !$json->{hasMore};
    # Fallback apenas para respostas sem o campo hasMore — uma página curta
    # com hasMore=true não pode ser tratada como fim.
    last if !defined $json->{hasMore} && @{$json->{items}} < $p{limit};
    $p{offset} += $p{limit};
    $self->_throttle;
  }

  # Só municípios (a malha do projeto é municipal)
  @todos = grep { ($_->{esfera} // '') eq 'M' } @todos;

  make_path(path($cache)->dirname);
  path($cache)->spew(encode_json(\@todos));
  $self->log_info('SICONFI: /entes cache atualizado com ' . scalar(@todos) . ' municípios');

  return \@todos;
}

# No máximo uma requisição a cada `throttle` segundos (o limite do spec).
# Conta o tempo desde a última chamada: a própria latência da API (1 a 2 s)
# já cumpre o intervalo, e a carga do país não dorme à toa (#720).
sub _throttle ($self) {
  my $t = $self->throttle;
  return unless $t > 0;
  my $agora = Time::HiRes::time();
  my $falta = $t - ($agora - ($self->{_ultimo_throttle} // 0));
  Time::HiRes::sleep($falta) if $falta > 0;
  $self->{_ultimo_throttle} = Time::HiRes::time();
}

# =====================================================================
# #720: a execução orçamentária da educação por subfunção
#         -> clean.siconfi_execucao_educacao
#
# RREO Anexo 02 (bimestral; o "RREO Simplificado" no município pequeno):
# dotação, empenhado e liquidado até o bimestre. As linhas vêm só pelo
# NOME (cod_conta 'RREO2TotalDespesas'; 'RREO2TotalDespesasIntra' é o
# bloco intraorçamentário e fica de fora). As subfunções típicas da
# educação têm nome próprio; as outras vêm como 'FU12 - <nome>', e a
# 'FU12 - Demais Subfunções' fecha a soma com o total (medido: Taubaté
# 2024, R$ 884,9 mi nos dois).
#
# DCA Anexo I-E (anual): o pago, só no 6º bimestre. A 'Demais' do RREO
# pode juntar subfunções que o DCA lista à parte, então o pago dela é o
# resíduo: o total da Educação menos as subfunções que o RREO separa.
#
# Args: cod_ibge (7 dígitos, ou 2 para a UF; lista) | uf=SP,MT (os
# municípios E o estado) | todos; exercicio (lista); nr_periodo.
# Exercício fechado: o 6º bimestre. Ano em curso: o último bimestre
# publicado (tenta o esperado pela data e o anterior).
# =====================================================================
use constant ANEXO_EXECUCAO => 'RREO-Anexo 02';
use constant ANEXO_MINIMOS  => 'RREO-Anexo 14';   # #721

my %SUBFUNCAO_EDU = (
  'Educação'                     => 0,
  'Ensino Fundamental'           => 361,
  'Ensino Médio'                 => 362,
  'Ensino Profissional'          => 363,
  'Ensino Superior'              => 364,
  'Educação Infantil'            => 365,
  'Educação de Jovens e Adultos' => 366,
  'Educação Especial'            => 367,
  'Educação Básica'              => 368,
);
# 'FU12 - <nome>': as subfunções de outras funções usadas na educação
my %SUBFUNCAO_FU12 = (
  'Administração Geral'          => 122,
  'Formação de Recursos Humanos' => 128,
  'Alimentação e Nutrição'       => 306,
  'Demais Subfunções'            => 999,
);
my %NOME_SUBFUNCAO = (
  (reverse %SUBFUNCAO_EDU), 122 => 'Administração Geral', 128 => 'Formação de Recursos Humanos',
  306 => 'Alimentação e Nutrição', 999 => 'Demais subfunções',
);
my @COLUNA_EXECUCAO = (
  [ qr/^DOTAÇÃO INICIAL/                               => 'dotacao_inicial' ],
  [ qr/^DOTAÇÃO ATUALIZADA/                            => 'dotacao_atualizada' ],
  [ qr/^DESPESAS EMPENHADAS ATÉ O BIMESTRE/            => 'empenhado' ],
  [ qr/^DESPESAS LIQUIDADAS ATÉ O BIMESTRE/            => 'liquidado' ],
  [ qr/^INSCRITAS EM RESTOS A PAGAR NÃO PROCESSADOS/   => 'rp_nao_processados' ],
);
my @CAMPOS_EXECUCAO = qw(dotacao_inicial dotacao_atualizada empenhado liquidado rp_nao_processados);

my %UF_IBGE = (
  RO => 11, AC => 12, AM => 13, RR => 14, PA => 15, AP => 16, TO => 17, MA => 21, PI => 22,
  CE => 23, RN => 24, PB => 25, PE => 26, AL => 27, SE => 28, BA => 29, MG => 31, ES => 32,
  RJ => 33, SP => 35, PR => 41, SC => 42, RS => 43, MS => 50, MT => 51, GO => 52, DF => 53,
);

sub run_execucao ($self, $args) {
  $self->{_carga} = {};
  my @entes = $self->_entes_execucao($args);
  my $ano_corrente = (localtime)[5] + 1900;
  my @anos = $self->arg_lista($args, 'exercicio');
  @anos = ($ano_corrente - 1) unless @anos;
  die "SICONFI execucao: exercicio invalido (@anos)\n" if grep { !/^\d{4}$/ } @anos;
  my $malha = @entes > 1;
  @entes = ($entes[0]) if $self->dry_run && $malha;

  my ($total, $n) = (0, 0);
  for my $ano (@anos) {
    for my $ente (@entes) {
      $self->_throttle if $n++;
      my %p = (ente => $ente, exercicio => $ano, nr_periodo => $args->{nr_periodo},
        dt_snapshot => $args->{dt_snapshot}, strict_zero => ($malha ? 0 : 1));
      my $linhas = eval {
        $args->{minimos} ? $self->ingest_ente_minimos(%p) : $self->ingest_ente_execucao(%p);
      };
      if (my $err = $@) {
        die $err unless $malha;
        # Na malha, um ente com erro (HTTP 5xx persistente) é avisado e
        # pulado: não derruba a carga do país.
        $self->log->warn('[' . $self->job_name . "] execucao $ente/$ano falhou (pulado): $err");
        next;
      }
      $total += $linhas;
    }
  }
  die sprintf("SICONFI execucao: nenhum dos %d ente(s) devolveu dado (exercício %s) — malha vazia NÃO é sucesso\n",
      scalar @entes, join(',', @anos))
    if @entes && !$total;

  if (my $l = $self->{_carga}{ TAB_EXECUCAO() }) {
    $self->upsert_metadata(TAB_EXECUCAO, 'API Tesouro Nacional SICONFI: RREO Anexo 02 e DCA Anexo I-E',
      $self->base_url . '/rreo', 'Domínio público (Tesouro Nacional)', $l->{linhas},
      sprintf('Ingestão #720. Execução da educação por subfunção; pago do DCA só no 6º bimestre. Exercício %s. %d linhas de %d ente(s) com dado, de %d alvo(s).',
        join(',', @anos), $l->{linhas}, $l->{municipios} // 0, scalar @entes));
  }
  if (my $l = $self->{_carga}{ TAB_MINIMOS() }) {
    $self->upsert_metadata(TAB_MINIMOS, 'API Tesouro Nacional SICONFI: RREO Anexo 14 (demonstrativo simplificado)',
      $self->base_url . '/rreo', 'Domínio público (Tesouro Nacional)', $l->{linhas},
      sprintf('Ingestão #721. Mínimos legais da educação (MDE, Fundeb 70%%, VAAT) declarados no Anexo 14; pct nulo = não declarado. Exercício %s. %d linhas de %d ente(s).',
        join(',', @anos), $l->{linhas}, $l->{municipios} // 0));
  }
  $self->log_info(($self->dry_run ? '[DRY-RUN] ' : '') . "SICONFI execucao: $total linhas");
  return $total;
}

# Os 27 estados primeiro (poucos e grandes), depois os municípios.
sub _entes_execucao ($self, $args) {
  my @cod = $self->arg_lista($args, 'cod_ibge');
  if (@cod) {
    die "SICONFI execucao: cod_ibge tem 2 (UF) ou 7 dígitos (@cod)\n" if grep { !/^(\d{2}|\d{7})$/ } @cod;
    return @cod;
  }
  my @ufs = map { uc } $self->arg_lista($args, 'uf');
  die "SICONFI execucao: informe cod_ibge, uf ou todos\n" unless @ufs || $args->{todos};
  die 'SICONFI execucao: UF desconhecida: ' . join(',', grep { !$UF_IBGE{$_} } @ufs) . "\n"
    if grep { !$UF_IBGE{$_} } @ufs;
  my %uf = map { $_ => 1 } @ufs;
  my @estados = map { $UF_IBGE{$_} } (@ufs ? @ufs : sort keys %UF_IBGE);
  my @mun = map { sprintf('%07d', $_->{cod_ibge}) }
    grep { !@ufs || $uf{ uc($_->{uf} // '') } } @{ $self->_fetch_entes };
  my $max = $args->{max_municipios};
  @mun = @mun[0 .. $max - 1] if defined $max && $max < @mun;
  $self->log_info(sprintf('SICONFI execucao: %d estado(s) e %d município(s)', scalar @estados, scalar @mun));
  return (@estados, @mun);
}

# Os bimestres a tentar: o 6º no exercício fechado; no ano em curso, o
# esperado pela data (o RREO sai até 30 dias depois do bimestre) e o
# anterior.
sub _bimestres_execucao ($self, $exercicio, $periodo = undef, $hoje = undef) {
  return ($periodo) if $periodo;
  my @t = $hoje ? @$hoje : (localtime)[5, 4];
  my ($ano, $mes) = ($t[0] + 1900, $t[1] + 1);
  return (6) if $exercicio < $ano;
  return () if $exercicio > $ano;
  my $b = int(($mes - 1) / 2);   # o último bimestre já encerrado
  return () if $b < 1;
  return grep { $_ >= 1 } ($b, $b - 1);
}

sub ingest_ente_execucao ($self, %a) {
  my $ente = $a{ente} or die "ente e obrigatorio\n";
  my $ex = $a{exercicio} or die "exercicio e obrigatorio\n";
  my $dt = $a{dt_snapshot} // strftime('%Y-%m-%d', localtime);
  my ($bim, $items, $simpl);
  my $i = 0;
  for my $b ($self->_bimestres_execucao($ex, $a{nr_periodo})) {
    $self->_throttle if $i++;
    ($items, $simpl) = $self->_rreo_anexo02($ente, $ex, $b);
    if ($items) { $bim = $b; last }
  }
  unless ($bim) {
    my $msg = "SICONFI execucao: sem RREO Anexo 02 para $ente/$ex (RREO e RREO Simplificado)";
    die "$msg\n" if $a{strict_zero};
    $self->log->warn('[' . $self->job_name . "] $msg (pulado)");
    return 0;
  }
  my $rows = $self->_map_execucao($ente, $ex, $bim, $items, $simpl, $dt);
  return 0 unless @$rows;
  if ($bim == 6) {
    $self->_throttle;
    my $dca = $self->_fetch_dca(id_ente => $ente, exercicio => $ex, strict_zero => 0, no_anexo => 'DCA-Anexo I-E');
    $self->_aplicar_pago($rows, $dca) if $dca;
  }
  my $n = $self->_load_execucao($rows);
  # #721: os mínimos do mesmo bimestre e do mesmo demonstrativo (Anexo 14)
  $self->_throttle;
  my @m = $self->_paginas_rreo({
    an_exercicio => $ex, nr_periodo => $bim, co_tipo_demonstrativo => ($simpl ? 'RREO Simplificado' : 'RREO'),
    no_anexo => ANEXO_MINIMOS, id_ente => $ente, limit => LIMITE_PAGINA, offset => 0,
  });
  $n += $self->_load_minimos($self->_map_minimos($ente, $ex, $bim, \@m, $simpl, $dt)) if @m;
  return $n;
}

# Modo `minimos` (#721): só o Anexo 14, no último bimestre publicado — para
# completar os entes já carregados sem refazer a execução.
sub ingest_ente_minimos ($self, %a) {
  my $ente = $a{ente} or die "ente e obrigatorio\n";
  my $ex = $a{exercicio} or die "exercicio e obrigatorio\n";
  my $dt = $a{dt_snapshot} // strftime('%Y-%m-%d', localtime);
  my $i = 0;
  for my $b ($self->_bimestres_execucao($ex, $a{nr_periodo})) {
    $self->_throttle if $i++;
    my ($items, $simpl) = $self->_rreo_anexo($ente, $ex, $b, ANEXO_MINIMOS);
    return $self->_load_minimos($self->_map_minimos($ente, $ex, $b, $items, $simpl, $dt)) if $items;
  }
  my $msg = "SICONFI minimos: sem RREO Anexo 14 para $ente/$ex (RREO e RREO Simplificado)";
  die "$msg\n" if $a{strict_zero};
  $self->log->warn('[' . $self->job_name . "] $msg (pulado)");
  return 0;
}

sub _rreo_anexo02 ($self, $ente, $ex, $bim) { return $self->_rreo_anexo($ente, $ex, $bim, ANEXO_EXECUCAO) }

# Um anexo do RREO: o completo e, vazio, o Simplificado. (itens, simplificado)
sub _rreo_anexo ($self, $ente, $ex, $bim, $anexo) {
  $self->exigir_allowlist($self->base_url . '/rreo');
  my @dem = DEMONSTRATIVOS_RREO;
  for my $i (0 .. $#dem) {
    $self->_throttle if $i > 0;
    my @items = $self->_paginas_rreo({
      an_exercicio => $ex, nr_periodo => $bim, co_tipo_demonstrativo => $dem[$i],
      no_anexo => $anexo, id_ente => $ente, limit => LIMITE_PAGINA, offset => 0,
    });
    return (\@items, $i > 0 ? 1 : 0) if @items;
  }
  return;
}

# ---------------------------------------------------------------------
# #721: os mínimos legais da educação — RREO Anexo 14 (demonstrativo
# simplificado). O Anexo 08 (MDE) não está na API (é gerado pelo SIOPE).
# Os indicadores vêm pelo cod_conta (prefixo); de cada um, o '% Aplicado
# Até o Bimestre', o 'Valor Apurado Até o Bimestre' e o '% Mínimo a
# Aplicar no Exercício' (só registro: há ente que declara 0,15). Os quatro
# indicadores sempre viram linha: pct nulo = consultado e não declarado.
# ---------------------------------------------------------------------
my @CONTA_MINIMOS = (
  [ qr/^MinimoAnualDasReceitasDeImpostosNaManutencaoEDesenvolvimentoDoEnsino/ => 'mde' ],
  [ qr/^MinimoAnualDoFUNDEBNaRemuneracao/                                    => 'fundeb_70' ],
  [ qr/^ComplementacaoDaUniaoAoFUNDEBEducacaoInfantil/                       => 'vaat_infantil' ],
  [ qr/^ComplementacaoDaUniaoAoFUNDEBEmDespesasDeCapital/                    => 'vaat_capital' ],
);
my %COLUNA_MINIMOS = (
  '% Aplicado Até o Bimestre'        => 'pct_aplicado',
  'Valor Apurado Até o Bimestre'     => 'valor_apurado',
  '% Mínimo a Aplicar no Exercício'  => 'minimo_declarado',
);

sub _map_minimos ($self, $ente, $ex, $bim, $items, $simpl, $dt) {
  my %by = map {
    $_->[1] => { ente => $ente, esfera => (length $ente == 2 ? 'E' : 'M'), exercicio => $ex, bimestre => $bim,
                 indicador => $_->[1], simplificado => $simpl, dt_snapshot => $dt }
  } @CONTA_MINIMOS;
  for my $it (@$items) {
    next unless ($it->{anexo} // '') eq ANEXO_MINIMOS && defined $it->{valor};
    my ($ind) = map { $_->[1] } grep { ($it->{cod_conta} // '') =~ $_->[0] } @CONTA_MINIMOS;
    my $col = $COLUNA_MINIMOS{ $it->{coluna} // '' };
    next unless $ind && $col;
    $by{$ind}{$col} //= 0 + $it->{valor};
  }
  return [ map { $by{ $_->[1] } } @CONTA_MINIMOS ];
}

sub _load_minimos ($self, $rows) {
  return 0 unless $rows && @$rows;
  if ($self->dry_run) {
    $self->log_info('[DRY-RUN] Carregaria ' . scalar(@$rows) . ' linhas em ' . TAB_MINIMOS);
    return scalar @$rows;
  }
  my $dbh = $self->app->schema->storage->dbh;
  my @cols = qw(ente esfera exercicio bimestre indicador pct_aplicado valor_apurado minimo_declarado simplificado dt_snapshot);
  my $sql = sprintf('INSERT INTO clean.siconfi_minimos_educacao (%s) VALUES (%s)
ON CONFLICT (ente, exercicio, bimestre, indicador) DO UPDATE SET %s',
    join(', ', @cols), join(', ', ('?') x @cols),
    join(', ', map { "$_ = EXCLUDED.$_" } grep { !/^(ente|exercicio|bimestre|indicador)$/ } @cols));
  my $n = 0;
  $dbh->begin_work;
  eval {
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(map { $_ eq 'simplificado' ? ($r->{$_} ? 1 : 0) : $r->{$_} } @cols);
      $n++;
    }
    $dbh->commit;
  };
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "SICONFI _load_minimos falhou: $err";
  }
  return $self->_contar(TAB_MINIMOS, $n);
}

sub _subfuncao_execucao ($conta) {
  return $SUBFUNCAO_EDU{$conta} if exists $SUBFUNCAO_EDU{$conta};
  my ($nome) = $conta =~ /^FU12 - (.+)$/ or return;
  return $SUBFUNCAO_FU12{$nome} // 999;
}

sub _map_execucao ($self, $ente, $ex, $bim, $items, $simpl, $dt) {
  my (%by, %desconhecidas);
  for my $it (@$items) {
    next unless ($it->{cod_conta} // '') eq 'RREO2TotalDespesas';
    my $conta = $it->{conta} // '';
    my $cod = _subfuncao_execucao($conta);
    next unless defined $cod;
    my ($slot) = map { $_->[1] } grep { ($it->{coluna} // '') =~ $_->[0] } @COLUNA_EXECUCAO;
    next unless $slot && defined $it->{valor};
    $desconhecidas{$conta}++ if $cod == 999 && $conta ne 'FU12 - Demais Subfunções';
    my $r = $by{$cod} //= {
      ente => $ente, esfera => (length $ente == 2 ? 'E' : 'M'), exercicio => $ex, bimestre => $bim,
      subfuncao => $cod, nome => $NOME_SUBFUNCAO{$cod}, simplificado => $simpl, dt_snapshot => $dt,
    };
    # A 999 junta 'Demais' e as 'FU12 - ...' sem código conhecido: soma.
    # As outras aparecem uma vez; se repetir, fica a primeira.
    if ($cod == 999) { $r->{$slot} = ($r->{$slot} // 0) + $it->{valor} }
    else             { $r->{$slot} //= 0 + $it->{valor} }
  }
  $self->log->warn('[' . $self->job_name . "] execucao $ente/$ex: subfunções FU12 sem código somadas em 'Demais': "
    . join(', ', sort keys %desconhecidas)) if %desconhecidas;
  return [ map { $by{$_} } sort { $a <=> $b } keys %by ];
}

sub _aplicar_pago ($self, $rows, $items) {
  my %pago;
  for my $it (@$items) {
    next unless ($it->{anexo} // '') eq 'DCA-Anexo I-E' && ($it->{coluna} // '') eq 'Despesas Pagas';
    my $conta = $it->{conta} // '';
    if    ($conta =~ /^12 - /)          { $pago{0} = 0 + $it->{valor} }
    elsif ($conta =~ /^12\.(\d{3}) - /) { $pago{0 + $1} = 0 + $it->{valor} }
  }
  return unless exists $pago{0};
  my $separadas = 0;
  for my $r (@$rows) {
    next if $r->{subfuncao} == 999;
    $r->{pago} = $pago{ $r->{subfuncao} };
    $separadas += $r->{pago} // 0 if $r->{subfuncao};
  }
  for my $r (grep { $_->{subfuncao} == 999 } @$rows) {
    $r->{pago} = $pago{0} - $separadas;
  }
}

sub _load_execucao ($self, $rows) {
  return 0 unless $rows && @$rows;
  if ($self->dry_run) {
    $self->log_info('[DRY-RUN] Carregaria ' . scalar(@$rows) . ' linhas em ' . TAB_EXECUCAO);
    return scalar @$rows;
  }
  my $dbh = $self->app->schema->storage->dbh;
  my @cols = (qw(ente esfera exercicio bimestre subfuncao nome), @CAMPOS_EXECUCAO, qw(pago simplificado dt_snapshot));
  my $sql = sprintf('INSERT INTO clean.siconfi_execucao_educacao (%s) VALUES (%s)
ON CONFLICT (ente, exercicio, bimestre, subfuncao) DO UPDATE SET %s',
    join(', ', @cols), join(', ', ('?') x @cols),
    join(', ', map { "$_ = EXCLUDED.$_" } grep { !/^(ente|exercicio|bimestre|subfuncao)$/ } @cols));
  my $n = 0;
  $dbh->begin_work;
  eval {
    my $sth = $dbh->prepare($sql);
    for my $r (@$rows) {
      $sth->execute(map { $_ eq 'simplificado' ? ($r->{$_} ? 1 : 0) : $r->{$_} } @cols);
      $n++;
    }
    $dbh->commit;
  };
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "SICONFI _load_execucao falhou: $err";
  }
  return $self->_contar(TAB_EXECUCAO, $n);
}

1;