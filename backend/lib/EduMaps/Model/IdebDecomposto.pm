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
# O caso (ideb-decomposto-v1):
#   aprendizado  o fluxo tira menos de $LIMIAR_FLUXO ponto: o IDEB é quase
#                todo aprendizado;
#   fluxo        tira $LIMIAR_FLUXO ou mais, e N está na mediana das escolas
#                da mesma rede no município, ou acima (ou não há a mediana);
#   os_dois      tira $LIMIAR_FLUXO ou mais, e N está abaixo da mediana.
# Sem o SAEB (sem N), não decompõe: diz que falta e mostra o P.

our $VERSAO       = 'ideb-decomposto-v1';
our $LIMIAR_FLUXO = 0.3;
our $MIN_MUNICIPIO = 3;    # escolas para a mediana do município

our %ETAPA = (fundamental_i => 'anos iniciais', fundamental_ii => 'anos finais', ensino_medio => 'ensino médio');
my %REDE = (Municipal => 'municipais', Estadual => 'estaduais', Federal => 'federais', Privada => 'privadas');
our @ORDEM = qw(fundamental_i fundamental_ii ensino_medio);

sub _num ($v, $casas = 2) { my $s = sprintf("%.${casas}f", $v); $s =~ tr/./,/; $s }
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

1;
