package EduMaps::Model::IdebEsperado;
use Mojo::Base -strict, -signatures;
use utf8;

# #697 (épico #689, RF-006): onde a escola foge do esperado pelo contexto.
# Só com login de rede (D5, decidido pelo developer em 2026-12-12).
#
# O modelo (ideb-esperado-v1): MQO do IDEB observado pelo INSE da escola e
# pela localização (rural = 1), por UF, etapa e tipo de rede, na última
# edição com IDEB da UF. As variáveis do território (renda, analfabetismo,
# esgoto do setor) quase não acrescentam ao INSE (SP, anos iniciais,
# municipal: R² 0,33 com elas e 0,35 sem) e tiram escolas da amostra (o
# esgoto vem suprimido em muitos setores).
#
# A faixa: resíduo > +1 RMSE: acima; < −1 RMSE: abaixo; senão: dentro. A
# lista nunca é ordenada pelo resíduo. A diferença não é efeito da escola.

our $VERSAO      = 'ideb-esperado-v1';
our @VARIAVEIS   = qw(inse rural);
our $MIN_ESCOLAS = 30;     # escolas na UF para ajustar o modelo
our $R2_FRACO    = 0.15;   # abaixo disso, o contexto explica pouco
our %ETAPA = (fundamental_i => 'anos iniciais', fundamental_ii => 'anos finais', ensino_medio => 'ensino médio');
our @ORDEM = qw(fundamental_i fundamental_ii ensino_medio);
our %REDE  = (3 => 'Municipal', 2 => 'Estadual');
our %FAIXA = (acima => 'acima do esperado', dentro => 'dentro do esperado', abaixo => 'abaixo do esperado');
our $AVISO = 'A diferença não é efeito da escola: o modelo só vê o nível socioeconômico dos alunos e a localização, e não '
           . 'vê o que mais difere entre as escolas. A faixa não é uma nota da escola nem uma ordem entre elas.';
my %CACHE;   # "uf|etapa|rede" => [epoch, modelo]

sub _n ($v, $c = 2) { defined $v ? 0 + sprintf("%.${c}f", $v) : undef }
sub _num ($v, $c = 2) { my $s = sprintf("%.${c}f", $v); $s =~ tr/./,/; $s }

# MQO (função pura). $pontos: [{ y, x => [...] }]. Devolve undef sem
# escolas suficientes ou com a matriz singular.
sub ajustar ($class, $pontos, $min = $MIN_ESCOLAS) {
  my $n = @$pontos;
  return undef unless $n >= $min;
  my $k = 1 + @{ $pontos->[0]{x} };
  return undef unless $n > $k;
  my @A = map { [ (0) x $k ] } 1 .. $k;
  my @b = (0) x $k;
  for my $p (@$pontos) {
    my @z = (1, @{ $p->{x} });
    for my $i (0 .. $k - 1) {
      $b[$i] += $z[$i] * $p->{y};
      $A[$i][$_] += $z[$i] * $z[$_] for 0 .. $k - 1;
    }
  }
  # Gauss-Jordan com pivô parcial
  for my $c (0 .. $k - 1) {
    my ($m) = sort { abs($A[$b][$c]) <=> abs($A[$a][$c]) } $c .. $k - 1;
    return undef if abs($A[$m][$c]) < 1e-12;
    @A[$c, $m] = @A[$m, $c];
    @b[$c, $m] = @b[$m, $c];
    my $piv = $A[$c][$c];
    $_ /= $piv for @{ $A[$c] };
    $b[$c] /= $piv;
    for my $r (0 .. $k - 1) {
      next if $r == $c;
      my $f = $A[$r][$c] or next;
      $A[$r][$_] -= $f * $A[$c][$_] for 0 .. $k - 1;
      $b[$r] -= $f * $b[$c];
    }
  }
  my $media = 0;
  $media += $_->{y} for @$pontos;
  $media /= $n;
  my ($sse, $sst) = (0, 0);
  for my $p (@$pontos) {
    my $e = $class->prever(\@b, $p->{x});
    $sse += ($p->{y} - $e)**2;
    $sst += ($p->{y} - $media)**2;
  }
  return { coef => \@b, n => $n, r2 => ($sst > 0 ? 1 - $sse / $sst : undef), rmse => sqrt($sse / ($n - $k)) };
}

sub prever ($class, $coef, $x) {
  my $e = $coef->[0];
  $e += $coef->[ $_ + 1 ] * $x->[$_] for 0 .. $#$x;
  return $e;
}

sub faixa ($class, $residuo, $rmse) {
  return $residuo > $rmse ? 'acima' : $residuo < -$rmse ? 'abaixo' : 'dentro';
}

# As escolas da UF (a etapa, o tipo de rede, a última edição) com o IDEB e
# as variáveis do modelo; as sem INSE ficam de fora (marcadas).
sub _escolas_uf ($class, $dbh, $uf, $etapa, $rede) {
  my ($ano) = $dbh->selectrow_array(
    'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND rede = ? AND ideb_observado IS NOT NULL',
    undef, $etapa, $uf, $rede);
  return (undef, []) unless $ano;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $uf, $etapa, $ano, $rede);
    SELECT i.id_escola, i.co_municipio, i.no_escola AS nome, i.ideb_observado::float AS ideb,
           n.media_inse::float AS inse, (c.tp_localizacao = 2)::int AS rural
      FROM clean.ideb_notas_escolas i
      LEFT JOIN LATERAL (SELECT media_inse FROM clean.inse WHERE id_escola = i.id_escola AND media_inse IS NOT NULL
                          ORDER BY nu_ano_saeb DESC LIMIT 1) n ON true
      LEFT JOIN LATERAL (SELECT tp_localizacao FROM clean.censo_escolas WHERE co_entidade = i.id_escola
                          ORDER BY nu_ano_censo DESC LIMIT 1) c ON true
     WHERE i.sg_uf = ? AND i.etapa = ? AND i.ano = ? AND i.rede = ? AND i.ideb_observado IS NOT NULL
    SQL
  return ($ano, $rows);
}

# O modelo da UF (em cache por 10 minutos).
sub modelo ($class, $dbh, $uf, $etapa, $rede, %o) {
  my $min = $o{min} // $MIN_ESCOLAS;
  my $k = "$uf|$etapa|$rede|$min";
  my $c = $o{sem_cache} ? undef : $CACHE{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my ($ano, $rows) = $class->_escolas_uf($dbh, $uf, $etapa, $rede);
  my @ok = grep { my $r = $_; !grep { !defined $r->{$_} } @VARIAVEIS } @$rows;
  # a variável sem variação na UF (ex.: nenhuma escola rural na etapa) sai
  # do ajuste; senão a matriz fica singular
  my @vars = grep { my $v = $_; my %d = map { ($_->{$v} => 1) } @ok; keys %d > 1 } @VARIAVEIS;
  my $aj = $ano && @vars ? $class->ajustar([ map { +{ y => $_->{ideb}, x => [ @$_{@vars} ] } } @ok ], $min) : undef;
  $aj->{variaveis} = \@vars if $aj;
  my %mun;
  $mun{ $_->{co_municipio} }++ for @$rows;
  my $m = { uf => $uf, etapa => $etapa, rede => $rede, ano => ($ano ? 0 + $ano : undef), n_uf => scalar @$rows, n_modelo => scalar @ok,
            ajuste => $aj, escolas => {}, municipios => \%mun };
  if ($aj) {
    for my $r (@$rows) {
      my $e = { id_escola => 0 + $r->{id_escola}, co_municipio => 0 + $r->{co_municipio}, nome => $r->{nome}, ideb => _n($r->{ideb}, 1) };
      if (grep { !defined $r->{$_} } @VARIAVEIS) { $e->{motivo} = 'sem o INSE da escola' }
      else {
        my $esp = $class->prever($aj->{coef}, [ @$r{@vars} ]);
        my $res = $r->{ideb} - $esp;
        %$e = (%$e, inse => _n($r->{inse}), rural => 0 + $r->{rural}, esperado => _n($esp, 1), diferenca => _n($res, 1),
               faixa => $class->faixa($res, $aj->{rmse}));
      }
      $m->{escolas}{ $e->{id_escola} } = $e;
    }
  }
  $CACHE{$k} = [time, $m] unless $o{sem_cache};
  return $m;
}

# Para a conta de rede: por vínculo (tp_dependencia, co_municipio, sg_uf) e
# por etapa, as escolas da rede no município com a faixa, em ordem
# alfabética, e o modelo da UF (R², erro, escolas).
sub para_rede ($class, $dbh, $vinculos, %o) {
  my @redes;
  for my $v (@$vinculos) {
    my $rede = $REDE{ $v->{tp_dependencia} } or next;
    my @etapas;
    for my $etapa (@ORDEM) {
      my $m = $class->modelo($dbh, $v->{uf}, $etapa, $rede, %o);
      next unless $m->{ano};
      my @esc = sort { lc $a->{nome} cmp lc $b->{nome} || $a->{id_escola} <=> $b->{id_escola} }
                grep { $_->{co_municipio} == $v->{co_municipio} } values %{ $m->{escolas} };
      next unless $m->{municipios}{ $v->{co_municipio} };
      my $aj = $m->{ajuste};
      my %r = (etapa => $etapa, rotulo => $ETAPA{$etapa}, ano => $m->{ano});
      if (!$aj) {
        $r{sem_modelo} = sprintf('O modelo precisa de %d escolas %s com IDEB e INSE em %s; há %d.',
                                 $o{min} // $MIN_ESCOLAS, ($rede eq 'Municipal' ? 'municipais' : 'estaduais'), $v->{uf}, $m->{n_modelo});
        push @etapas, \%r;
        next;
      }
      my %cont = (acima => 0, dentro => 0, abaixo => 0);
      $cont{ $_->{faixa} }++ for grep { $_->{faixa} } @esc;
      my $sem = grep { $_->{motivo} } @esc;
      %r = (%r, escolas => \@esc, contagem => \%cont, sem_dado => 0 + $sem,
            modelo => { r2 => _n($aj->{r2}, 2), erro => _n($aj->{rmse}, 2), escolas => $aj->{n}, uf => $v->{uf}, variaveis => $aj->{variaveis},
                        coef => { constante => _n($aj->{coef}[0], 3), map { ($aj->{variaveis}[$_] => _n($aj->{coef}[ $_ + 1 ], 3)) } 0 .. $#{ $aj->{variaveis} } } },
            frase => sprintf('%s de %d, %s, %d escola%s da rede %s dentro do esperado, %d acima e %d abaixo.',
                             ($etapa eq 'ensino_medio' ? 'No ensino médio' : "Nos $ETAPA{$etapa}"), $m->{ano},
                             ((grep { $_ eq 'rural' } @{ $aj->{variaveis} }) ? 'pelo nível socioeconômico dos alunos e pela localização' : 'pelo nível socioeconômico dos alunos'),
                             $cont{dentro}, ($cont{dentro} == 1 ? '' : 's'), ($cont{dentro} == 1 ? 'está' : 'estão'),
                             $cont{acima}, $cont{abaixo}));
      $r{frase} .= sprintf(' O modelo, ajustado com %d escolas da UF, explica %d%% das diferenças de IDEB (erro de %s ponto).',
                           $aj->{n}, int(100 * ($aj->{r2} // 0) + 0.5), _num($aj->{rmse}, 1));
      $r{aviso_fraco} = sprintf('Em %s, o contexto explica pouco das diferenças de IDEB (R² %s): a faixa diz pouco sobre cada escola.',
                                $v->{uf}, _num($aj->{r2})) if defined $aj->{r2} && $aj->{r2} < $R2_FRACO;
      push @etapas, \%r;
    }
    push @redes, { tp_dependencia => 0 + $v->{tp_dependencia}, co_municipio => 0 + $v->{co_municipio}, municipio => $v->{municipio},
                   uf => $v->{uf}, rede => lc $rede, etapas => \@etapas };
  }
  return { versao => $VERSAO, fonte => 'IDEB e INSE (INEP); localização do Censo Escolar', variaveis => [@VARIAVEIS],
           faixas => \%FAIXA, aviso => $AVISO, redes => \@redes };
}

1;
