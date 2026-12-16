package EduMaps::Ingestion::Job::ReceitaAssociacoes;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;

use Mojo::File qw(path curfile);
use Mojo::JSON qw(to_json);
use Text::CSV;
use Unicode::Normalize qw(NFD);
use YAML::XS ();
use utf8;

# =============================================================================
# As associações do entorno da escola (#932, rodada OS)
# =============================================================================
#
# Fonte: o CNPJ aberto da Receita Federal (decisão do developer, 2026-12-16;
# o Mapa das OSCs/Ipea proíbe o uso comercial, OS-01). Edição mensal num
# compartilhamento público (Nextcloud) da RFB:
#   https://arquivos.receitafederal.gov.br/  → redireciona para o compartilhamento;
#   WebDAV: public.php/webdav/Dados/Cadastros/CNPJ/AAAA-MM/ (usuário = token).
# O job não baixa (são ~7 GB, com permissão do developer): lê os ZIPs de um
# diretório (arg dir=). Arquivos: Empresas0..9, Estabelecimentos0..9 e
# Municipios. CSV latin1, `;`, entre aspas, SEM cabeçalho.
#
# Localização: o CNEFE 2022 do IBGE (arg cnefe=, um ZIP por UF, 11_RO.zip…),
# lido em fluxo, uma UF por vez, guardando só o que as associações pedem:
#   1. o endereço: CEP + número casam com o CNEFE → o ponto e o NV_GEO_COORD;
#   2. sem casamento: o centro do CEP (a média dos pontos do CEP no CNEFE);
#   3. sem CEP no CNEFE: sem ponto (fica no município).
#
# Quem entra (share/associacoes.yml, associacoes-vN): natureza jurídica de
# associação ou fundação privada, situação ativa (02), CNAE principal ou
# secundária numa área (cultura e arte, esporte, educação); fora as caixas
# escolares e os CNPJs das UEx do PDDE (OS-04).
#
# Só o institucional (OS-06): o telefone, o e-mail, os sócios, o logradouro e
# o número não são gravados.
#
# Args (--arg): dir=<ZIPs da Receita> (obrigatório), cnefe=<ZIPs do CNEFE>
# (sem ele, ninguém tem ponto), edicao=AAAA-MM (padrão: o nome do dir),
# uf=XX (recorte, teste).
# =============================================================================

has stall_timeout => 7200;
has job_name    => 'ReceitaAssociacoes';
has description => 'Associações do entorno: CNPJ aberto da Receita Federal, localizado pelo CNEFE 2022 (IBGE)';
has schedule    => 'manual';

use constant {
  TAB      => 'clean.associacoes',
  TAB_MUN  => 'clean.receita_municipio',
  URL      => 'https://arquivos.receitafederal.gov.br/ (Dados/Cadastros/CNPJ)',
  URL_CNEFE => 'https://ftp.ibge.gov.br/Cadastro_Nacional_de_Enderecos_para_Fins_Estatisticos/Censo_Demografico_2022/Arquivos_CNEFE/CSV/UF/',
  LICENCA  => 'Dados abertos (Receita Federal, Decreto 8.777/2016); CNEFE 2022: público (IBGE)',
  LOTE     => 2000,
};

our %COD_UF = (RO => 11, AC => 12, AM => 13, RR => 14, PA => 15, AP => 16, TO => 17, MA => 21, PI => 22,
               CE => 23, RN => 24, PB => 25, PE => 26, AL => 27, SE => 28, BA => 29, MG => 31, ES => 32,
               RJ => 33, SP => 35, PR => 41, SC => 42, RS => 43, MS => 50, MT => 51, GO => 52, DF => 53);

# As colunas do Estabelecimentos (layout da RFB)
use constant {
  E_BASICO => 0, E_ORDEM => 1, E_DV => 2, E_FANTASIA => 4, E_SITUACAO => 5, E_INICIO => 10,
  E_CNAE => 11, E_CNAE_SEC => 12, E_NUMERO => 15, E_BAIRRO => 17, E_CEP => 18, E_UF => 19, E_MUN => 20,
};

sub lista ($self) {
  state %cache;
  # Pelo arquivo do módulo: o app do runner de ingestão não tem home
  my $arq = curfile->dirname->dirname->dirname->dirname->dirname->child('share', 'associacoes.yml')->to_string;
  return $cache{$arq} //= do {
    my $y = YAML::XS::LoadFile($arq);
    my %area_de;
    for my $a (keys %{ $y->{areas} }) { push @{ $area_de{$_} }, $a for keys %{ $y->{areas}{$a}{cnaes} } }
    +{ %$y, area_de => \%area_de };
  };
}

sub tabelas ($self, $args = {}) { (TAB, TAB_MUN) }

# Os brutos (~11 GB) ficam onde foram baixados, sem cópia no raw_dir (dobraria
# o disco): o manifesto registra o caminho, o SHA-256 e o tamanho.
sub registrar_no_lugar ($self, $arquivo, $url) {
  return if $self->dry_run;
  $self->_registrar_raw($url, path($arquivo)->to_abs, 1, [TAB]);
}

# As áreas de uma entidade pelas CNAEs (a principal e as secundárias).
sub areas ($self, @cnaes) {
  my $a = $self->lista->{area_de};
  my %s = map { ($_ => 1) } map { @{ $a->{$_} // [] } } grep { length } @cnaes;
  return [ sort keys %s ];
}

# O número do endereço só casa se for número de verdade.
sub numero ($self, $n) {
  $n //= '';
  $n =~ s/^\s+|\s+$//g;
  return undef unless $n =~ /^0*(\d+)/;
  my $v = 0 + $1;
  return $v > 0 ? $v : undef;
}

sub cep ($self, $c) { ($c // '') =~ s/\D//gr =~ /^(\d{8})$/ ? $1 : undef }

# O nome do município sem acento, maiúsculo, só letras e números.
sub nome_norm ($self, $s) {
  $s = NFD($s // '');
  $s =~ s/\p{Mn}//g;
  $s = uc $s;
  $s =~ s/[^A-Z0-9]+/ /g;
  $s =~ s/^\s+|\s+$//g;
  return $s;
}

sub _csv { Text::CSV->new({ binary => 1, sep_char => ';', allow_loose_quotes => 1 }) }

sub _membros ($zip) {
  my @m = grep { length } split /\n/, `unzip -Z1 "$zip" 2>/dev/null`;
  die "Nada dentro de $zip\n" unless @m;
  return $m[0];
}

sub _abrir ($zip) {
  my $m = _membros($zip);
  open my $fh, '-|', 'unzip', '-p', $zip, $m or die "unzip -p $zip: $!\n";
  binmode $fh, ':encoding(latin1)';
  return $fh;
}

# Empresas: só as naturezas da lista. Devolve { basico => [razao, natureza] }.
sub ler_empresas ($self, $fh, $emp = {}) {
  my $nat = $self->lista->{naturezas};
  my $pre = join '|', map { quotemeta } keys %$nat;
  $pre = qr/;"(?:$pre)";/;
  my $csv = _csv();
  # ~60 milhões de linhas: o filtro barato (a natureza na linha) antes do parse
  while (my $l = <$fh>) {
    next unless $l =~ $pre;
    $csv->parse($l =~ s/\r?\n\z//r) or next;
    my $r = [ $csv->fields ];
    next unless $nat->{ $r->[2] // '' };
    $emp->{ $r->[0] } = [ $r->[1], $r->[2] ];
  }
  return $emp;
}

# Estabelecimentos: ativos, de empresa da lista, com área, sem as caixas
# escolares e sem as UEx. Chama $cb com cada linha convertida.
sub ler_estabelecimentos ($self, $fh, $emp, $uex, $uf, $cb) {
  my $L = $self->lista;
  my $fora = $L->{excluir_cnae_principal} // {};
  my $csv = _csv();
  my %c = (lidas => 0, uex => 0);
  # O filtro barato: o CNPJ básico (a 1ª coluna) de empresa da lista
  while (my $l = <$fh>) {
    next unless $l =~ /^"(\d{8})"/ && $emp->{$1};
    $csv->parse($l =~ s/\r?\n\z//r) or next;
    my $r = [ $csv->fields ];
    my $e = $emp->{ $r->[E_BASICO] } or next;
    next unless ($r->[E_SITUACAO] // '') eq '02';
    next if $uf && ($r->[E_UF] // '') ne $uf;
    next if $fora->{ $r->[E_CNAE] // '' };
    my @sec = grep { length } split /,/, $r->[E_CNAE_SEC] // '';
    my $areas = $self->areas($r->[E_CNAE], @sec);
    next unless @$areas;
    my $cnpj = $r->[E_BASICO] . $r->[E_ORDEM] . $r->[E_DV];
    if ($uex->{$cnpj}) { $c{uex}++; next }
    my $ini = $r->[E_INICIO] // '';
    $cb->({
      cnpj => $cnpj, razao_social => $e->[0], natureza_juridica => $e->[1],
      nome_fantasia => (($r->[E_FANTASIA] // '') =~ /\S/ ? $r->[E_FANTASIA] : undef),
      cnae_principal => $r->[E_CNAE], cnaes => [ $r->[E_CNAE], @sec ], areas => $areas,
      data_inicio => ($ini =~ /^(\d{4})(\d\d)(\d\d)$/ && $1 > 1800 ? "$1-$2-$3" : undef),
      bairro => (($r->[E_BAIRRO] // '') =~ /\S/ ? $r->[E_BAIRRO] : undef),
      cep => $self->cep($r->[E_CEP]), numero => $self->numero($r->[E_NUMERO]),
      sigla_uf => $r->[E_UF], municipio_receita => $r->[E_MUN],
    });
    $c{lidas}++;
  }
  return \%c;
}

# O de-para do município: o SIAFI das UEx (o mesmo código) e, sem ele, o nome
# na UF. $pares: { codigo_receita => uf }; $nomes: { codigo_receita => nome }.
sub resolver_municipios ($self, $dbh, $pares, $nomes) {
  my %siafi = map { @$_ } @{ $dbh->selectall_arrayref(
    q{SELECT DISTINCT codigo_siafi, codigo_ibge FROM clean.pdde_uex WHERE codigo_siafi IS NOT NULL AND codigo_ibge IS NOT NULL}) };
  my %por_nome;
  for (@{ $dbh->selectall_arrayref('SELECT sigla_uf, nome_municipio, codigo_ibge FROM clean.malha_municipio') }) {
    push @{ $por_nome{ $_->[0] }{ $self->nome_norm($_->[1]) } }, $_->[2];
  }
  my %m;
  for my $cod (keys %$pares) {
    my $uf = $pares->{$cod};
    my $nome = $nomes->{$cod} // '';
    if (my $i = $siafi{$cod}) { $m{$cod} = { codigo_ibge => $i, origem => 'siafi' } }
    elsif ((my $l = $por_nome{$uf}{ $self->nome_norm($nome) }) && @{ $por_nome{$uf}{ $self->nome_norm($nome) } } == 1) {
      $m{$cod} = { codigo_ibge => $l->[0], origem => 'nome' };
    }
    else { $m{$cod} = { codigo_ibge => undef, origem => 'nao_resolvido' } }
    @{ $m{$cod} }{qw(nome sigla_uf)} = ($nome, $uf);
  }
  return \%m;
}

# Lê o CNEFE de uma UF em fluxo e guarda o que as entidades pedem: o ponto de
# cada CEP+número pedido (o de melhor NV_GEO_COORD) e a soma dos pontos de
# cada CEP pedido (o centro).
sub ler_cnefe ($self, $fh, $quer_cep, $quer_end, $pontos, $centros) {
  my $csv = _csv();
  my $cab = $csv->getline($fh) or return 0;
  $cab->[0] =~ s/^\x{FEFF}//;
  my %i = map { $cab->[$_] => $_ } 0 .. $#$cab;
  my @falta = grep { !defined $i{$_} } qw(CEP NUM_ENDERECO LATITUDE LONGITUDE NV_GEO_COORD);
  die "CNEFE: faltam colunas @falta\n" if @falta;
  my $n = 0;
  while (my $r = $csv->getline($fh)) {
    my $cep = $r->[ $i{CEP} ] // '';
    next unless $quer_cep->{$cep};
    my ($lat, $lon) = @$r[ $i{LATITUDE}, $i{LONGITUDE} ];
    next unless defined $lat && $lat =~ /^-?\d+(\.\d+)?$/ && defined $lon && $lon =~ /^-?\d+(\.\d+)?$/;
    my $c = $centros->{$cep} //= [0, 0, 0];
    $c->[0] += $lat; $c->[1] += $lon; $c->[2]++;
    if (defined(my $num = $self->numero($r->[ $i{NUM_ENDERECO} ]))) {
      my $k = "$cep|$num";
      if ($quer_end->{$k}) {
        my $nv = 0 + ($r->[ $i{NV_GEO_COORD} ] || 9);
        $pontos->{$k} = [ 0 + $lat, 0 + $lon, $nv ] if !$pontos->{$k} || $nv < $pontos->{$k}[2];
      }
    }
    $n++;
  }
  return $n;
}

# Ponto de cada linha: o do endereço, o centro do CEP ou nenhum.
sub localizar ($self, $rows, $pontos, $centros) {
  my %c = (endereco => 0, cep => 0, sem => 0);
  for my $r (@$rows) {
    my $k = defined $r->{cep} && defined $r->{numero} ? "$r->{cep}|$r->{numero}" : undef;
    if ($k && (my $p = $pontos->{$k})) {
      @$r{qw(lat lon nv_geo_coord localizacao)} = (@$p, 'endereco');
    }
    elsif (defined $r->{cep} && (my $ce = $centros->{ $r->{cep} })) {
      @$r{qw(lat lon nv_geo_coord localizacao)} = ($ce->[0] / $ce->[2], $ce->[1] / $ce->[2], undef, 'cep');
    }
    else { $c{sem}++; next }
    $c{ $r->{localizacao} }++;
  }
  return \%c;
}

sub run ($self, $args = {}) {
  my $dir = $args->{dir} or die "ReceitaAssociacoes: informe dir=<diretório dos ZIPs da Receita>\n";
  die "dir: $dir não existe\n" unless -d $dir;
  my $edicao = $args->{edicao} // path($dir)->basename;
  die "edicao: esperado AAAA-MM, recebido '$edicao'\n" unless $edicao =~ /^\d{4}-\d{2}$/;
  my $uf = $args->{uf} ? uc $args->{uf} : undef;
  my $dbh = $self->app->schema->storage->dbh;
  my $V = $self->lista->{versao};

  my @emp = sort glob("$dir/Empresas*.zip");
  my @est = sort glob("$dir/Estabelecimentos*.zip");
  die "dir: faltam Empresas*.zip ou Estabelecimentos*.zip em $dir\n" unless @emp && @est;
  return { dry_run => 1, empresas => scalar @emp, estabelecimentos => scalar @est } if $self->dry_run;
  $self->registrar_no_lugar($_, URL) for @emp, @est;

  my %emp;
  for my $z (@emp) { my $fh = _abrir($z); $self->ler_empresas($fh, \%emp); close $fh; $self->log_info("$z: " . scalar(keys %emp) . ' empresas da lista até aqui') }

  my %uex = map { ($_->[0] => 1) } @{ $dbh->selectall_arrayref(q{SELECT DISTINCT regexp_replace(cnpj_uex, '\D', '', 'g') FROM clean.pdde_uex}) };
  my (@rows, %tot);
  for my $z (@est) {
    my $fh = _abrir($z);
    my $c = $self->ler_estabelecimentos($fh, \%emp, \%uex, $uf, sub ($r) { push @rows, $r });
    close $fh;
    $tot{$_} += $c->{$_} for keys %$c;
    $self->log_info("$z: $c->{lidas} entidades ($c->{uex} UEx fora)");
  }
  %emp = ();
  die "ReceitaAssociacoes: nenhuma entidade lida\n" unless @rows;

  # O município
  my %nomes;
  if (my ($mz) = glob("$dir/Municipios*.zip")) {
    my $fh = _abrir($mz); my $csv = _csv();
    while (my $r = $csv->getline($fh)) { $nomes{ $r->[0] } = $r->[1] }
    close $fh;
  }
  my %pares = map { ($_->{municipio_receita} => $_->{sigla_uf}) } @rows;
  my $mun = $self->resolver_municipios($dbh, \%pares, \%nomes);
  $_->{codigo_ibge} = $mun->{ $_->{municipio_receita} }{codigo_ibge} for @rows;

  # A localização pelo CNEFE, uma UF por vez
  my (%pontos, %centros, $loc);
  if (my $cdir = $args->{cnefe}) {
    my %por_uf;
    push @{ $por_uf{ $_->{sigla_uf} } }, $_ for grep { defined $_->{cep} } @rows;
    for my $sg (sort keys %por_uf) {
      my $cod = $COD_UF{$sg} or next;
      my ($z) = glob("$cdir/${cod}_*.zip") or do { $self->log_info("CNEFE: sem o ZIP de $sg"); next };
      my %qc = map { ($_->{cep} => 1) } @{ $por_uf{$sg} };
      my %qe = map { ("$_->{cep}|$_->{numero}" => 1) } grep { defined $_->{numero} } @{ $por_uf{$sg} };
      my $fh = _abrir($z);
      my $n = $self->ler_cnefe($fh, \%qc, \%qe, \%pontos, \%centros);
      close $fh;
      $self->log_info("CNEFE $sg: $n endereços dos CEPs pedidos");
    }
    $self->registrar_no_lugar($_, URL_CNEFE) for glob("$cdir/*.zip");
  }
  $loc = $self->localizar(\@rows, \%pontos, \%centros);

  $self->app->schema->storage->txn_do(sub {
    $dbh->do('DELETE FROM ' . TAB . ($uf ? ' WHERE sigla_uf = ?' : ''), undef, ($uf ? ($uf) : ()));
    $dbh->do('DELETE FROM ' . TAB_MUN . ($uf ? ' WHERE sigla_uf = ?' : ''), undef, ($uf ? ($uf) : ()));
    my @m = map { +{ codigo_receita => $_, %{ $mun->{$_} } } } sort keys %$mun;
    $dbh->do(q{INSERT INTO clean.receita_municipio (codigo_receita, nome, sigla_uf, codigo_ibge, origem)
               SELECT codigo_receita, nome, sigla_uf, codigo_ibge, origem
                 FROM jsonb_to_recordset(?::jsonb) AS x(codigo_receita text, nome text, sigla_uf text, codigo_ibge text, origem text)
               ON CONFLICT (codigo_receita) DO UPDATE SET nome = EXCLUDED.nome, sigla_uf = EXCLUDED.sigla_uf,
                 codigo_ibge = EXCLUDED.codigo_ibge, origem = EXCLUDED.origem},
             undef, to_json(\@m)) if @m;
    my @cols = qw(cnpj razao_social nome_fantasia natureza_juridica cnae_principal data_inicio bairro cep sigla_uf codigo_ibge localizacao);
    for (my $i = 0; $i < @rows; $i += LOTE) {
      my $j = $i + LOTE - 1; $j = $#rows if $j > $#rows;
      my $json = to_json([ map { my $r = $_; +{ (map { $_ => $r->{$_} } @cols, qw(cnaes areas lat lon nv_geo_coord)) } } @rows[$i .. $j] ]);
      $dbh->do(qq{
        INSERT INTO clean.associacoes (@{[ join ', ', @cols ]}, cnaes, areas, geom, nv_geo_coord, edicao, versao)
        SELECT @{[ join ', ', map { "x.$_" } @cols ]}, x.cnaes, x.areas,
               CASE WHEN x.lat IS NULL THEN NULL ELSE ST_SetSRID(ST_MakePoint(x.lon, x.lat), 4674) END,
               x.nv_geo_coord, ?, ?
          FROM jsonb_to_recordset(?::jsonb) AS x(cnpj text, razao_social text, nome_fantasia text, natureza_juridica text,
               cnae_principal text, data_inicio date, bairro text, cep text, sigla_uf text, codigo_ibge text, localizacao text,
               cnaes text[], areas text[], lat float8, lon float8, nv_geo_coord smallint)
        ON CONFLICT (cnpj) DO NOTHING}, undef, $edicao, $V, $json);
    }
  });

  my %orig; $orig{ $_->{origem} }++ for values %$mun;
  my $nota = sprintf('Edição %s da Receita; lista %s.%s %d entidades (%d UEx do PDDE fora). Localização pelo CNEFE 2022: %d pelo endereço, %d pelo centro do CEP, %d sem ponto. Municípios da Receita: %d pelo SIAFI, %d pelo nome, %d sem o código IBGE.',
    $edicao, $V, ($uf ? " Recorte UF=$uf." : ''), scalar(@rows), $tot{uex} // 0, $loc->{endereco}, $loc->{cep}, $loc->{sem},
    $orig{siafi} // 0, $orig{nome} // 0, $orig{nao_resolvido} // 0);
  $self->log_info($nota);
  $self->upsert_metadata(TAB, "Empresas*.zip + Estabelecimentos*.zip ($edicao) + CNEFE 2022 por UF", URL . ' ; ' . URL_CNEFE, LICENCA, scalar(@rows), $nota);
  $self->upsert_metadata(TAB_MUN, "Municipios.zip ($edicao)", URL, LICENCA, scalar(keys %$mun), 'De-para TOM/SIAFI → IBGE (#932).');
  return scalar @rows;
}

1;
