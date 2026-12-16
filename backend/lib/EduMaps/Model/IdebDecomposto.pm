package EduMaps::Model::IdebDecomposto;
use Mojo::Base -strict, -signatures;
use utf8;

# #871 (épico #689): onde o IDEB perde. O IDEB é N × P (Fernandes, 2007,
# INEP, Texto para Discussão nº 26):
#   N  a nota padronizada do SAEB (0 a 10; nota_media);
#   P  o indicador de rendimento (0 a 1; indicador_rendimento), que cai com a
#      reprovação e o abandono.
# Sem reprovação nem abandono (P = 1), o IDEB seria N: o fluxo tira N × (1 − P).
#
# O caso (desde a ideb-decomposto-v1):
#   aprendizado  o fluxo tira menos de $LIMIAR_FLUXO ponto: o IDEB é quase
#                todo aprendizado;
#   fluxo        tira $LIMIAR_FLUXO ou mais, e N está na mediana das escolas
#                da mesma rede no município, ou acima (ou não há a mediana);
#   os_dois      tira $LIMIAR_FLUXO ou mais, e N está abaixo da mediana.
# Sem o SAEB (sem N), não decompõe: diz que falta e mostra o P.

# v2 (#928, 2026-12-16): a série da rede usa N, P e o IDEB oficiais da rede
# (clean.ideb_redes); a mediana das escolas só onde o INEP não divulga a rede.
our $VERSAO       = 'ideb-decomposto-v2';
our @HISTORICO = (
  { versao => 'ideb-decomposto-v2', data => '2026-12-16', mudou => 'A série da rede usa a nota padronizada, o rendimento e o IDEB oficiais da rede (INEP), e não a escola mediana de cada edição.' },
  { versao => 'ideb-decomposto-v1', data => '2026-12-12', mudou => 'IDEB = N × P por escola, o caso (aprendizado, fluxo, os dois) e a série das medianas da rede.' },
);
our $LIMIAR_FLUXO = 0.3;
our $MIN_MUNICIPIO = 3;    # escolas para a mediana do município

our %ETAPA = (fundamental_i => 'anos iniciais', fundamental_ii => 'anos finais', ensino_medio => 'ensino médio');
my %REDE = (Municipal => 'municipais', Estadual => 'estaduais', Federal => 'federais', Privada => 'privadas');
our @ORDEM = qw(fundamental_i fundamental_ii ensino_medio);

our $MIN_REDE    = 15;   # escolas com IDEB por rede, na leitura entre as redes (#882)
our $LIMIAR_REDE  = 0.5;  # o fluxo que "derruba" o IDEB da escola mediana (#882)
our $AVISO_COMPOSICAO = 1.5;   # razão entre a maior e a menor contagem de escolas da série (#881)
our %ETAPA_CONTEXTO = (anos_iniciais => 'fundamental_i', anos_finais => 'fundamental_ii', medio => 'ensino_medio');
my %REDE_IDEB = (municipal => 'Municipal', estadual => 'Estadual');

sub _num ($v, $casas = 2) { my $s = sprintf("%.${casas}f", $v); $s =~ tr/./,/; $s }
sub _sinal ($v) { my $s = sprintf('%+.1f', $v); $s =~ tr/./,/; $s =~ s/^-/−/; $s eq '+0,0' || $s eq '−0,0' ? '0,0' : $s }
sub _mediana (@v) {
  @v = sort { $a <=> $b } grep { defined } @v or return undef;
  my $m = int(@v / 2);
  @v % 2 ? $v[$m] : ($v[$m - 1] + $v[$m]) / 2;
}

# #881: quanto da variação do IDEB veio da nota e quanto do rendimento. Para
# o produto, a conta é exata: N1·P1 − N0·P0 = ΔN·(P0+P1)/2 + ΔP·(N0+N1)/2.
sub contribuicoes ($class, $n0, $p0, $n1, $p1) {
  return { nota => ($n1 - $n0) * ($p0 + $p1) / 2, rendimento => ($p1 - $p0) * ($n0 + $n1) / 2 };
}

# A frase da série (a escola ou a mediana da rede). $s: [{ano, n, p}] em ordem.
sub frase_serie ($class, $s, $quem = 'a escola') {
  return undef unless @$s >= 2;
  my ($i, $f) = @$s[0, -1];
  my $c = $class->contribuicoes(@$i{qw(n p)}, @$f{qw(n p)});
  my $ini = sprintf('De %d a %d, %s foi de %s para %s na nota padronizada e de %s para %s no rendimento.',
                    $i->{ano}, $f->{ano}, $quem, _num($i->{n}), _num($f->{n}), _num($i->{p}), _num($f->{p}));
  my ($an, $ap) = (abs $c->{nota}, abs $c->{rendimento});
  return "$ini Na conta do IDEB (N × P), as duas partes quase não mudaram o índice." if $an < 0.05 && $ap < 0.05;
  my $mais = $an >= $ap ? 'da nota (o aprendizado)' : 'do rendimento (a aprovação)';
  return sprintf('%s Na conta do IDEB (N × P), a nota mudou o índice em %s e o rendimento em %s: a variação veio mais %s.',
                 $ini, _sinal($c->{nota}), _sinal($c->{rendimento}), $mais);
}
sub _pontos ($v) { my $s = _num($v, 1); $s . ($s eq '1,0' || $s =~ /^0,/ ? ' ponto' : ' pontos') }

# A decomposição de uma linha (função pura). Undef sem P ou sem IDEB.
sub decompor ($class, $n, $p, $ideb) {
  return undef unless defined $p && defined $n && defined $ideb;
  return { n => 0 + $n, p => 0 + $p, ideb => 0 + $ideb, sem_fluxo => 0 + $n, perda_fluxo => $n * (1 - $p) };
}

sub caso ($class, $d, $mediana_n = undef) {
  return 'aprendizado' if $d->{perda_fluxo} < $LIMIAR_FLUXO;
  return defined $mediana_n && $d->{n} < $mediana_n ? 'os_dois' : 'fluxo';
}

# A frase do caso. $m = { n, p, escolas, rede } (a mediana do município) ou undef.
sub frase ($class, $etapa, $ano, $d, $caso, $m = undef) {
  my $e = $ETAPA{$etapa} // $etapa;
  my $cmp = '';
  if ($m) {
    my $pos = $d->{n} < $m->{n} ? 'abaixo da' : 'na ou acima da';
    $cmp = sprintf(', %s mediana das %d escolas %s do município (%s)', $pos, $m->{escolas}, $REDE{ $m->{rede} } // lc $m->{rede}, _num($m->{n}));
  }
  my $ini = sprintf('IDEB de %s em %d: %s.', $e, $ano, _num($d->{ideb}, 1));
  return "$ini " . sprintf('O fluxo tira só %s: quase todos são aprovados (rendimento %s). O IDEB é quase todo aprendizado: a nota padronizada do SAEB é %s%s.',
                           _pontos($d->{perda_fluxo}), _num($d->{p}), _num($d->{n}), $cmp)
    if $caso eq 'aprendizado';
  return "$ini " . sprintf('A reprovação ou o abandono tiram %s (rendimento %s): sem eles, o IDEB seria %s. O aprendizado (nota padronizada %s) está%s.',
                           _pontos($d->{perda_fluxo}), _num($d->{p}), _num($d->{sem_fluxo}, 1), _num($d->{n}),
                           $m ? substr($cmp, 1) : ' sem a comparação com o município')
    if $caso eq 'fluxo';
  return "$ini " . sprintf('O IDEB perde nos dois: a reprovação ou o abandono tiram %s (rendimento %s), e o aprendizado (nota padronizada %s) está%s.',
                           _pontos($d->{perda_fluxo}), _num($d->{p}), _num($d->{n}), substr($cmp, 1));
}

# Para a escola: uma entrada por etapa com IDEB, na última edição com IDEB
# observado. $semelhantes: os INEP das escolas semelhantes do painel.
sub para_escola ($class, $dbh, $inep, $semelhantes = []) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT etapa, ano, rede, co_municipio, nota_media AS n, indicador_rendimento AS p, ideb_observado AS ideb
      FROM clean.ideb_notas_escolas WHERE id_escola = ? ORDER BY etapa, ano DESC
    SQL
  my @out;
  for my $etapa (@ORDEM) {
    my @l = grep { $_->{etapa} eq $etapa } @$rows or next;
    my ($ult) = grep { defined $_->{ideb} } @l;
    # a edição mais nova com rendimento e sem o IDEB (sem SAEB)
    my ($sem) = grep { defined $_->{p} && !defined $_->{ideb} && (!$ult || $_->{ano} > $ult->{ano}) } @l;
    next unless $ult || $sem;
    my %r = (etapa => $etapa, rotulo => $ETAPA{$etapa});
    # #881: a série de N e P da etapa, da edição mais antiga à mais nova
    my @serie = map { +{ ano => 0 + $_->{ano}, n => 0 + $_->{n}, p => 0 + $_->{p}, ideb => 0 + $_->{ideb} } }
                sort { $a->{ano} <=> $b->{ano} } grep { defined $_->{n} && defined $_->{p} && defined $_->{ideb} } @l;
    if (@serie >= 2) { $r{serie} = \@serie; $r{frase_serie} = $class->frase_serie(\@serie) }
    if ($sem) {
      $r{sem_saeb} = { ano => 0 + $sem->{ano}, p => 0 + $sem->{p},
        frase => sprintf('Em %d não há o IDEB de %s (sem o SAEB da escola): o rendimento foi %s.', $sem->{ano}, $ETAPA{$etapa}, _num($sem->{p})) };
    }
    if ($ult and my $d = $class->decompor(@$ult{qw(n p ideb)})) {
      my $m = $dbh->selectrow_hashref(<<~'SQL', undef, @$ult{qw(co_municipio rede etapa ano)});
        SELECT count(*) AS escolas, percentile_cont(0.5) WITHIN GROUP (ORDER BY nota_media) AS n,
               percentile_cont(0.5) WITHIN GROUP (ORDER BY indicador_rendimento) AS p
          FROM clean.ideb_notas_escolas
         WHERE co_municipio = ? AND rede = ? AND etapa = ? AND ano = ?
           AND nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL AND ideb_observado IS NOT NULL
        SQL
      $m = $m && $m->{escolas} >= $MIN_MUNICIPIO ? { escolas => 0 + $m->{escolas}, n => 0 + $m->{n}, p => 0 + $m->{p}, rede => $ult->{rede} } : undef;
      my $caso = $class->caso($d, $m ? $m->{n} : undef);
      my $sim = @$semelhantes ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $semelhantes, $etapa, $ult->{ano}) : [];
        SELECT id_escola, no_escola AS nome, nota_media AS n, indicador_rendimento AS p, ideb_observado AS ideb
          FROM clean.ideb_notas_escolas
         WHERE id_escola = ANY(?) AND etapa = ? AND ano = ? AND ideb_observado IS NOT NULL
         ORDER BY ideb_observado DESC
        SQL
      %r = (%r, ano => 0 + $ult->{ano}, %$d, caso => $caso, municipio => $m,
            semelhantes => [ map { +{ id_escola => 0 + $_->{id_escola}, nome => $_->{nome}, ideb => 0 + $_->{ideb},
                                      n => defined $_->{n} ? 0 + $_->{n} : undef, p => defined $_->{p} ? 0 + $_->{p} : undef } } @$sim ],
            frase => $class->frase($etapa, $ult->{ano}, $d, $caso, $m));
    }
    elsif ($ult) {
      # IDEB sem N ou sem P: não decompõe
      %r = (%r, ano => 0 + $ult->{ano}, ideb => 0 + $ult->{ideb},
            frase => sprintf('IDEB de %s em %d: %s. Sem a nota padronizada ou o rendimento da edição, o IDEB não é decomposto.', $ETAPA{$etapa}, $ult->{ano}, _num($ult->{ideb}, 1)));
    }
    push @out, \%r;
  }
  return { versao => $VERSAO, fonte => 'IDEB e SAEB (INEP), por escola', etapas => \@out };
}

# #880: as escolas da rede por caso, na última edição com IDEB decomposto
# da rede (as escolas do município da rede pedida), e a série das medianas
# (#881). $etapa e $rede como no contexto do IDEB (anos_finais, municipal).
sub para_rede ($class, $dbh, $codigo_ibge, $etapa, $rede = 'municipal') {
  my $et = $ETAPA_CONTEXTO{$etapa} // return undef;
  my $rd = $REDE_IDEB{$rede} // return undef;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $codigo_ibge, $rd, $et);
    SELECT id_escola, no_escola AS nome, ano, nota_media AS n, indicador_rendimento AS p, ideb_observado AS ideb
      FROM clean.ideb_notas_escolas WHERE co_municipio = ? AND rede = ? AND etapa = ?
    SQL
  my @dec_all = grep { defined $_->{n} && defined $_->{p} && defined $_->{ideb} } @$rows;
  my ($ano) = sort { $b <=> $a } map { $_->{ano} } @dec_all or return undef;
  my @ult = grep { $_->{ano} == $ano && defined $_->{ideb} } @$rows;
  my @dec = grep { $_->{ano} == $ano } @dec_all;
  my $med = @dec >= $MIN_MUNICIPIO ? _mediana(map { $_->{n} } @dec) : undef;
  my @esc = sort { $b->{perda_fluxo} <=> $a->{perda_fluxo} || $a->{id_escola} <=> $b->{id_escola} } map {
    my $d = $class->decompor(@$_{qw(n p ideb)});
    +{ id_escola => 0 + $_->{id_escola}, nome => $_->{nome}, %$d, caso => $class->caso($d, $med) };
  } @dec;
  my %cont = (aprendizado => 0, fluxo => 0, os_dois => 0);
  $cont{ $_->{caso} }++ for @esc;
  my $e = $ETAPA{$et};
  my $rot = $rede eq 'municipal' ? 'municipais' : 'estaduais';
  my $pesa = $cont{fluxo} + $cont{os_dois};
  my $frase = sprintf('Nos %s de %d, %d escola%s %s com o IDEB decomposto: o fluxo (a reprovação e o abandono) tira %s ou mais em %d.',
    ($e eq 'ensino médio' ? 'anos do ensino médio' : $e), $ano, scalar @esc, (@esc == 1 ? '' : 's'), $rot, _pontos($LIMIAR_FLUXO), $pesa);
  $frase .= sprintf(' Em %d dessas, a nota também está abaixo da mediana da rede (%s).', $cont{os_dois}, _num($med)) if $cont{os_dois} && defined $med;
  $frase .= sprintf(' Nas outras %d, o IDEB é quase todo aprendizado.', $cont{aprendizado}) if $cont{aprendizado} && $pesa;
  $frase .= ' Onde o fluxo pesa, o que muda o IDEB é a aprovação e a permanência dos alunos; onde não pesa, é o aprendizado.' if $pesa;
  $frase = sprintf('Nos %s de %d, o fluxo tira menos de %s em todas as %d escolas %s: o IDEB da rede é quase todo aprendizado.',
                   ($e eq 'ensino médio' ? 'anos do ensino médio' : $e), $ano, _pontos($LIMIAR_FLUXO), scalar @esc, $rot) unless $pesa;
  return {
    versao => $VERSAO, fonte => 'IDEB e SAEB (INEP), por escola', etapa => $etapa, rede => $rede, ano => 0 + $ano,
    limiar => $LIMIAR_FLUXO, mediana_n => $med, contagem => \%cont, escolas => \@esc,
    sem_decompor => scalar(@ult) - scalar(@dec), frase => $frase,
    serie => $class->serie_rede($dbh, $codigo_ibge, $et, $rede, \@dec_all),
  };
}

# #928 (ideb-decomposto-v2): a série da rede, com N, P e o IDEB oficiais da
# rede (clean.ideb_redes), nas edições em que o INEP divulga os três. Sem
# nenhuma edição oficial (rede que o INEP não divulga), a série das medianas
# das escolas (#881), marcada com origem 'mediana_escolas'. $rows: as linhas
# decompostas das escolas da rede, para a reserva.
sub serie_rede ($class, $dbh, $codigo_ibge, $etapa, $rede, $rows) {
  my $of = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $codigo_ibge, $rede, $etapa);
    SELECT ano, nota_media AS n, indicador_rendimento AS p, ideb_observado AS ideb
      FROM clean.ideb_redes
     WHERE codigo_ibge = ? AND rede = ? AND etapa = ?
       AND nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL AND ideb_observado IS NOT NULL
     ORDER BY ano
    SQL
  return $class->serie_medianas($rows, $rede) unless @$of;
  my @s = map { +{ ano => 0 + $_->{ano}, n => 0 + $_->{n}, p => 0 + $_->{p}, ideb => 0 + $_->{ideb} } } @$of;
  my %r = (origem => 'inep', fonte => 'IDEB da rede (INEP), com a nota padronizada e o indicador de rendimento', edicoes => \@s);
  $r{frase} = $class->frase_serie(\@s, "a rede $rede") if @s >= 2;
  return \%r;
}

# #881: as medianas de N e P por edição, com o número de escolas de cada uma
# (a reserva da série da rede desde a v2).
sub serie_medianas ($class, $rows, $rede = 'municipal') {
  my %por;
  push @{ $por{ $_->{ano} } }, $_ for @$rows;
  my @s = map { my $l = $por{$_}; +{ ano => 0 + $_, escolas => scalar @$l, n => _mediana(map { $_->{n} } @$l),
                                     p => _mediana(map { $_->{p} } @$l), ideb => _mediana(map { $_->{ideb} } @$l) } } sort { $a <=> $b } keys %por;
  my %r = (origem => 'mediana_escolas', fonte => 'IDEB e SAEB (INEP), a escola mediana de cada edição: o INEP não divulga esta rede', edicoes => \@s);
  return \%r unless @s >= 2;
  $r{frase} = $class->frase_serie(\@s, sprintf('a escola mediana da rede %s', $rede));
  my ($min, $max) = (sort { $a <=> $b } map { $_->{escolas} } @s)[0, -1];
  $r{aviso} = sprintf('O número de escolas com IDEB muda de uma edição para outra (de %d a %d), pela participação no SAEB: as medianas não comparam sempre as mesmas escolas.', $min, $max)
    if $max > $AVISO_COMPOSICAO * $min;
  return \%r;
}

# #882: as redes municipais (da UF ou do país) pelo quanto o fluxo tira do
# IDEB da escola mediana, na última edição da etapa, com 15 escolas ou mais.
sub entre_redes ($class, $dbh, $etapa, $uf = undef, %o) {
  my $et = $ETAPA_CONTEXTO{$etapa} // return undef;
  my ($ano) = $o{ano} // $dbh->selectrow_array(
    'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND ideb_observado IS NOT NULL AND indicador_rendimento IS NOT NULL AND nota_media IS NOT NULL', undef, $et);
  return undef unless $ano;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $LIMIAR_FLUXO, $et, $ano, $uf, $uf, $MIN_REDE);
    SELECT co_municipio AS codigo_ibge, max(no_municipio) AS municipio, max(sg_uf) AS uf, count(*) AS escolas,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY nota_media * (1 - indicador_rendimento)) AS perda,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY nota_media) AS n,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY indicador_rendimento) AS p,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY ideb_observado) AS ideb,
           count(*) FILTER (WHERE nota_media * (1 - indicador_rendimento) >= ?::numeric) AS escolas_fluxo
      FROM clean.ideb_notas_escolas
     WHERE rede = 'Municipal' AND etapa = ? AND ano = ? AND (?::text IS NULL OR sg_uf = ?)
       AND ideb_observado IS NOT NULL AND nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL
     GROUP BY co_municipio HAVING count(*) >= ?
     ORDER BY 5 DESC, 1
    SQL
  my @r = map { +{ codigo_ibge => "$_->{codigo_ibge}", municipio => $_->{municipio}, uf => $_->{uf}, escolas => 0 + $_->{escolas},
                   perda => 0 + sprintf('%.2f', $_->{perda}), n => 0 + sprintf('%.2f', $_->{n}), p => 0 + sprintf('%.3f', $_->{p}),
                   ideb => 0 + sprintf('%.1f', $_->{ideb}), escolas_fluxo => 0 + $_->{escolas_fluxo} } } @$rows;
  my $acima = grep { $_->{perda} >= $LIMIAR_REDE } @r;
  my $onde = defined $uf ? "de $uf" : 'do país';
  my $e = $ETAPA{$et};
  my $frase = @r
    ? sprintf('Nos %s de %d, em %d das %d redes municipais %s com %d escolas ou mais com IDEB, o fluxo (a reprovação e o abandono) tira %s ou mais do IDEB da escola mediana.',
              $e, $ano, $acima, scalar @r, $onde, $MIN_REDE, _pontos($LIMIAR_REDE))
    : sprintf('Nenhuma rede municipal %s tem %d escolas ou mais com IDEB nos %s de %d.', $onde, $MIN_REDE, $e, $ano);
  return { versao => $VERSAO, fonte => 'IDEB e SAEB (INEP), por escola', etapa => $etapa, uf => $uf, ano => 0 + $ano,
           min_escolas => $MIN_REDE, limiar => $LIMIAR_REDE, limiar_escola => $LIMIAR_FLUXO,
           n_redes => scalar @r, redes_acima => 0 + $acima, redes => \@r, frase => $frase,
           aviso => 'O fluxo depende também da rede (a política de aprovação, o transporte, a distorção idade-série), não só da escola. A ordem é descritiva, não uma nota das redes.' };
}

1;
