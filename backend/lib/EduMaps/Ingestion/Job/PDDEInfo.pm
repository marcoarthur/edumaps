package EduMaps::Ingestion::Job::PDDEInfo;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;

use Mojo::File qw(path);
use EduMaps::Util::Xlsx;

use utf8;

# #729 (épico #712): o PDDE Info do FNDE.
#
#   * relatório por escola (escola/excelall), por ano × UF × rede (1 estadual,
#     2 municipal): INEP, CNPJ da UEx e da EEx, devido/ajuste/pago por
#     destinação, a data da ordem de pagamento -> clean.pdde_fnde_repasse;
#   * situação da prestação de contas (tpRelatorio=1), por ano × UF ×
#     programa (02 PDDE, 0A Equidade, 0B Qualidade) -> clean.pdde_fnde_prestacao.
#
# NÃO se carrega: a aba 2 do relatório por escola (contas bancárias e saldos)
# e a coluna de telefone. O leitor só abre a aba 1.
#
# Os arquivos vêm de `dir` (os xlsx já baixados: <dir>/escola/escola_<ano>_<UF>_rede<r>.xlsx,
# ou em partes escola_<ano>_<UF>_rede<r>_pNN.xlsx, e <dir>/prestacao/pc_<ano>_<UF>_<prog>.xlsx)
# e, se faltar algum, são baixados (allowlist fnde_pddeinfo; preservados no raw).
# O relatório da UF inteira demora demais nas UFs grandes: se o download falhar,
# o job baixa em lotes de 40 municípios (CO_MUNICIPIO_FNDE aceita uma lista).
# Carga idempotente por ano e UF.
#
# Args: ano=AAAA[,AAAA] (obrigatório); ufs=AC,AL (padrão: todas); dir=<caminho>.

has job_name    => 'PDDEInfo';
has description => 'Ingestão FNDE PDDE Info: o PDDE por escola (INEP e CNPJ da UEx) e a situação da prestação de contas';
has schedule    => 'manual';
has fonte_raw   => 'pddeinfo';
has pausa       => 5;    # segundos entre downloads (o servidor é lento)

use constant BASE => 'https://www.fnde.gov.br/pddeinfo/index.php';
use constant TAB_REPASSE  => 'clean.pdde_fnde_repasse';
use constant LOTE => 40;
use constant TAB_PRESTACAO => 'clean.pdde_fnde_prestacao';

our @UFS = qw(AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO);
our @REDES = (1, 2);
our @PROGRAMAS = qw(02 0A 0B);

sub tabelas ($self, $args = {}) { return (TAB_REPASSE, TAB_PRESTACAO) }

sub url_escola ($class, $ano, $uf, $rede, $municipios = '*') {
  return BASE . "/pddeinfo/escola/excelall?ano=$ano&CO_ESCOLA=&cnpj=&CO_ESFERA_ADM=$rede&SG_UF=$uf&CO_MUNICIPIO_FNDE=$municipios";
}

sub url_municipios ($class, $uf) { return BASE . "/pddeinfo/corp/get-municipio?sg_uf=$uf" }

sub url_prestacao ($class, $ano, $uf, $prog) {
  return BASE . "/situacaoprestacaoconta/situacaoprestacaoconta/excel?an_exercicio=$ano&cnpj=&co_escola=&programas=$prog"
    . "&sg_uf=$uf&esferaAdm=%271%27,%272%27&co_municipio_fnde=%2A&stEntidade%5B0%5D=2&stEntidade%5B1%5D=3"
    . "&stEntidade%5B2%5D=4&tpRelatorio=1";
}

# --------------------------------------------------------------------------
# Normalização
# --------------------------------------------------------------------------

sub _num ($v) {
  return undef unless defined $v;
  $v =~ s/^\s+|\s+$//g;
  return undef if $v eq '' || $v eq '-';
  if ($v =~ /,/) { $v =~ s/\.//g; $v =~ s/,/./ }    # "13.230,00"
  return $v =~ /^-?\d+(?:\.\d+)?$/ ? $v + 0 : undef;
}

sub _cnpj ($v) {
  return undef unless defined $v;
  (my $d = $v) =~ s/\D//g;
  return length($d) == 14 ? $d : undef;
}

sub _data ($v) {
  return undef unless defined $v && $v =~ m{^(\d{2})/(\d{2})/(\d{4})$};
  return "$3-$2-$1";
}

sub _sim ($v) { return undef unless defined $v; return $v =~ /^\s*S/i ? 1 : $v =~ /^\s*N/i ? 0 : undef }

sub _txt ($v) {
  return undef unless defined $v;
  $v =~ s/^\s+|\s+$//g;
  return length $v ? $v : undef;
}

# O índice de cada coluna pelo nome, a partir da linha do cabeçalho (a que
# contém $marca). Devolve (indice_da_linha, {nome => col}).
sub _cabecalho ($linhas, $marca) {
  for my $i (0 .. $#$linhas) {
    my $l = $linhas->[$i];
    next unless grep { defined && $_ eq $marca } @$l;
    my %c;
    for my $j (0 .. $#$l) { $c{ $l->[$j] } = $j if defined $l->[$j] && length $l->[$j] }
    return ($i, \%c);
  }
  die "PDDEInfo: cabeçalho '$marca' não encontrado\n";
}

# --------------------------------------------------------------------------
# Leitura
# --------------------------------------------------------------------------

# O relatório por escola: uma linha por (escola, destinação). As linhas de
# continuação trazem só a destinação e os valores: os dados da escola vêm da
# última linha com o código. "Subtotal" fica fora; o telefone não é lido.
sub ler_escola ($self, $arquivo, $ano) {
  my $l = EduMaps::Util::Xlsx->linhas($arquivo, aba => 1);
  my ($h, $c) = _cabecalho($l, 'Cod. Escola');
  my @exig = ('Cod. Escola', 'CNPJ UEx', 'Destinação', 'Valor Pago Total');
  for (@exig) { die "PDDEInfo: coluna '$_' ausente em $arquivo\n" unless exists $c->{$_} }
  my $g = sub ($r, $nome) { exists $c->{$nome} ? $r->[ $c->{$nome} ] : undef };

  my (%por, $escola);
  for my $i ($h + 1 .. $#$l) {
    my $r = $l->[$i];
    next unless @$r;
    if (my $cod = _txt($g->($r, 'Cod. Escola'))) {
      next unless $cod =~ /^\d{8}$/;
      $escola = {
        codigo_inep => $cod + 0,
        nome_escola => _txt($g->($r, 'Nome Escola')),
        uf          => _txt($g->($r, 'UF')),
        municipio   => _txt($g->($r, 'Município')),
        rede        => _txt($g->($r, 'Rede de Ensino')),
        cnpj_uex    => _cnpj($g->($r, 'CNPJ UEx')),
        nome_uex    => _txt($g->($r, 'Unidade Executora')),
        cnpj_eex    => _cnpj($g->($r, 'CNPJ EEx/EM')),
        # #717: a pendência atual e os dados cadastrais (texto do FNDE, público)
        pc_texto       => _txt($g->($r, 'Prestação de Contas')),
        cadastro_texto => _txt($g->($r, 'Dados Cadastrais - PDDEWeb')),
      };
    }
    next unless $escola;
    my $dest = _txt($g->($r, 'Destinação')) // next;
    next if $dest =~ /^Subtotal/i || $dest =~ /^Total/i;
    my ($prog) = $dest =~ m{^(.*?)\s*/};
    my %v = (
      devido_custeio => _num($g->($r, 'Vl Devido Custeio')),
      devido_capital => _num($g->($r, 'Vl Devido Capital')),
      ajuste_custeio => _num($g->($r, 'Vl Ajuste Custeio')),
      ajuste_capital => _num($g->($r, 'Vl Ajuste Capital')),
      final_devido   => _num($g->($r, 'Vl Final Devido Total')),
      pago_custeio   => _num($g->($r, 'Vl Pago Custeio')),
      pago_capital   => _num($g->($r, 'Vl Pago Capital')),
      pago_total     => _num($g->($r, 'Valor Pago Total')),
    );
    my $k = join "\x1F", $escola->{codigo_inep}, $dest;
    my $data = _data($g->($r, 'Data da Ordem de Pagamento'));
    if (my $x = $por{$k}) {    # a mesma destinação repetida: soma
      for (keys %v) { $x->{$_} = (defined $x->{$_} || defined $v{$_}) ? ($x->{$_} // 0) + ($v{$_} // 0) : undef }
      $x->{data_pagamento} = $data if defined $data && (!defined $x->{data_pagamento} || $data gt $x->{data_pagamento});
      next;
    }
    $por{$k} = { %$escola, ano => $ano + 0, destinacao => $dest, programa => _txt($prog // $dest), %v, data_pagamento => $data };
  }
  return [ map { $por{$_} } sort keys %por ];
}

# A situação da prestação de contas: uma linha por escola.
sub ler_prestacao ($self, $arquivo, $ano, $prog) {
  my $l = EduMaps::Util::Xlsx->linhas($arquivo, aba => 1);
  my ($h, $c) = _cabecalho($l, 'Código da Escola');
  for ('Código da Escola', 'Situação Prestação de Contas UEx') {
    die "PDDEInfo: coluna '$_' ausente em $arquivo\n" unless exists $c->{$_};
  }
  my $g = sub ($r, $nome) { exists $c->{$nome} ? $r->[ $c->{$nome} ] : undef };
  my %por;
  for my $i ($h + 1 .. $#$l) {
    my $r = $l->[$i];
    my $cod = _txt($g->($r, 'Código da Escola')) // next;
    next unless $cod =~ /^\d{8}$/;
    $por{$cod} = {
      ano            => $ano + 0,
      programa       => _txt($g->($r, 'Programa')) // $prog,
      codigo_inep    => $cod + 0,
      nome_escola    => _txt($g->($r, 'Nome da Escola')),
      uf             => _txt($g->($r, 'UF')),
      municipio      => _txt($g->($r, 'Município')),
      cnpj_uex       => _cnpj($g->($r, 'CNPJ da Executora')),
      situacao_uex   => _txt($g->($r, 'Situação Prestação de Contas UEx')),
      suspensao_uex  => _sim($g->($r, 'Suspensão de Pagamento UEx')),
      cnpj_eex       => _cnpj($g->($r, 'CNPJ EEx')),
      nome_eex       => _txt($g->($r, 'Entidade Executora - EEx')),
      situacao_eex   => _txt($g->($r, 'Situação Prestação de Contas EEx')),
      suspensao_eex  => _sim($g->($r, 'Suspensão de Pagamento EEx')),
      valor_previsto => _num($g->($r, 'Valor Total Previsto')),
    };
  }
  return [ map { $por{$_} } sort keys %por ];
}

# --------------------------------------------------------------------------
# Arquivos
# --------------------------------------------------------------------------

sub _arquivo ($self, $dir, $sub, $nome, $url) {
  if (defined $dir) {
    my $f = path($dir, $sub, $nome);
    return $self->preservar_raw("$f", $url) if -f $f && -s $f;
  }
  my $raw = $self->download_file($url, undef, {}, nome => $nome);
  sleep $self->pausa if $self->pausa;
  return $raw;
}

# Os arquivos do relatório por escola de ano × UF × rede: o da UF inteira ou
# as partes (_pNN); sem nada no `dir`, baixa a UF inteira e, se falhar, em lotes.
sub _arquivos_escola ($self, $dir, $ano, $uf, $rede) {
  my $base = "escola_${ano}_${uf}_rede${rede}";
  if (defined $dir) {
    my $inteiro = path($dir, 'escola', "$base.xlsx");
    return [ $self->preservar_raw("$inteiro", $self->url_escola($ano, $uf, $rede)) ] if -f $inteiro && -s $inteiro;
    my @partes = sort grep { -s } glob(path($dir, 'escola', "${base}_p*.xlsx")->to_string);
    return [ map { $self->preservar_raw($_, $self->url_escola($ano, $uf, $rede)) } @partes ] if @partes;
  }
  my $todo = eval { $self->download_file($self->url_escola($ano, $uf, $rede), undef, {}, nome => "$base.xlsx") };
  if ($todo) { sleep $self->pausa if $self->pausa; return [$todo] }
  $self->log_info("PDDEInfo: a UF inteira falhou ($ano $uf rede $rede), baixando em lotes: $@");
  my @mun = @{ $self->municipios($uf) };
  die "PDDEInfo: sem municípios para $uf\n" unless @mun;
  my @out;
  my $p = 0;
  while (my @lote = splice @mun, 0, LOTE) {
    $p++;
    push @out, $self->download_file($self->url_escola($ano, $uf, $rede, join(',', @lote)), undef, {},
      nome => sprintf('%s_p%02d.xlsx', $base, $p));
    sleep $self->pausa if $self->pausa;
  }
  return \@out;
}

# Os códigos FNDE dos municípios da UF (JSON com BOM).
sub municipios ($self, $uf) {
  my $res = $self->fetch_with_retry($self->url_municipios($uf));
  my $corpo = ref $res && $res->can('body') ? $res->body : "$res";
  return [ $corpo =~ /"CO_MUNICIPIO_FNDE"\s*:\s*"(\d+)"/g ];
}

# --------------------------------------------------------------------------
# Execução
# --------------------------------------------------------------------------

sub run ($self, $args = {}) {
  my @anos = $self->arg_lista($args, 'ano');
  die "PDDEInfo: informe ano=AAAA\n" unless @anos;
  for (@anos) { die "PDDEInfo: ano inválido: $_\n" unless /^\d{4}$/ }
  my @ufs = map { uc } $self->arg_lista($args, 'ufs');
  @ufs = @UFS unless @ufs;
  my %ok = map { $_ => 1 } @UFS;
  for (@ufs) { die "PDDEInfo: UF inválida: $_\n" unless $ok{$_} }
  my $dir = $args->{dir} // $self->config->{pddeinfo_dir} // $ENV{EDUMAPS_PDDEINFO_DIR};

  return 0 if $self->dry_run && do {
    $self->log_info("[DRY-RUN] PDDEInfo: anos @anos, UFs @ufs");
    $self->exigir_allowlist($self->url_escola($anos[0], $ufs[0], 2));
    1;
  };

  my %n = (repasse => 0, prestacao => 0, escolas => 0, sem_uex => 0);
  for my $ano (@anos) {
    for my $uf (@ufs) {
      my (@rep, @pc);
      for my $rede (@REDES) {
        push @rep, @{ $self->ler_escola($_, $ano) } for @{ $self->_arquivos_escola($dir, $ano, $uf, $rede) };
      }
      for my $prog (@PROGRAMAS) {
        my $f = $self->_arquivo($dir, 'prestacao', "pc_${ano}_${uf}_${prog}.xlsx", $self->url_prestacao($ano, $uf, $prog));
        push @pc, @{ $self->ler_prestacao($f, $ano, $prog) };
      }
      $self->carregar($ano, $uf, \@rep, \@pc);
      my %esc = map { $_->{codigo_inep} => 1 } @rep;
      $n{repasse}   += @rep;
      $n{prestacao} += @pc;
      $n{escolas}   += keys %esc;
      $n{sem_uex}   += grep { !defined $_->{cnpj_uex} } @rep;
      $self->log_info(sprintf 'PDDEInfo %s %s: %d repasses (%d escolas), %d situações', $ano, $uf, scalar @rep, scalar keys %esc, scalar @pc);
    }
  }

  my $dbh = $self->app->schema->storage->dbh;
  my ($tr) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_repasse');
  my ($tp) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_prestacao');
  my $nota = sprintf 'Última carga: anos %s, UFs %s. %d linhas de repasse (escola × destinação) de %d escolas; %d sem CNPJ de UEx. '
    . 'Não carregados: contas bancárias, saldos e telefone.', join(',', @anos), join(',', @ufs), $n{repasse}, $n{escolas}, $n{sem_uex};
  $self->upsert_metadata(TAB_REPASSE, 'FNDE PDDE Info — relatório por escola (escola/excelall, xlsx por ano × UF × rede)',
    BASE . '/pddeinfo/escola/consultar', 'Não declarada (consulta pública do FNDE, LAI)', $tr, $nota);
  $self->upsert_metadata(TAB_PRESTACAO, 'FNDE PDDE Info — situação da prestação de contas (xlsx por ano × UF × programa, por escola)',
    BASE . '/situacaoprestacaoconta/situacaoprestacaoconta/situacaoprestacaoconta', 'Não declarada (consulta pública do FNDE, LAI)', $tp,
    sprintf('Última carga: anos %s, UFs %s, programas %s. %d situações por escola.', join(',', @anos), join(',', @ufs), join(',', @PROGRAMAS), $n{prestacao}));
  return $n{repasse};
}

# Substitui o ano × UF nas duas tabelas, numa transação.
sub carregar ($self, $ano, $uf, $rep, $pc) {
  my $dbh = $self->app->schema->storage->dbh;
  $dbh->begin_work;
  eval {
    $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE ano = ? AND uf = ?', undef, $ano, $uf);
    my @cr = qw(ano codigo_inep nome_escola uf municipio rede cnpj_uex nome_uex cnpj_eex destinacao programa
                devido_custeio devido_capital ajuste_custeio ajuste_capital final_devido pago_custeio pago_capital
                pago_total data_pagamento pc_texto cadastro_texto);
    my $sr = $dbh->prepare('INSERT INTO clean.pdde_fnde_repasse (' . join(',', @cr) . ') VALUES (' . join(',', ('?') x @cr) . ')');
    $sr->execute(@{$_}{@cr}) for @$rep;

    $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE ano = ? AND uf = ?', undef, $ano, $uf);
    my @cp = qw(ano programa codigo_inep nome_escola uf municipio cnpj_uex situacao_uex suspensao_uex cnpj_eex
                nome_eex situacao_eex suspensao_eex valor_previsto);
    my $sp = $dbh->prepare('INSERT INTO clean.pdde_fnde_prestacao (' . join(',', @cp) . ') VALUES (' . join(',', ('?') x @cp) . ')'
      . ' ON CONFLICT (ano, programa, codigo_inep) DO UPDATE SET ' . join(', ', map { "$_ = EXCLUDED.$_" } grep { !/^(ano|programa|codigo_inep)$/ } @cp));
    $sp->execute(@{$_}{@cp}) for @$pc;
    $dbh->commit;
  };
  if (my $err = $@) {
    eval { $dbh->rollback };
    die "PDDEInfo: carga de $ano $uf falhou, nada gravado: $err";
  }
  return scalar @$rep;
}

1;
