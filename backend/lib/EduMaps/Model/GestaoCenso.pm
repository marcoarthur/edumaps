package EduMaps::Model::GestaoCenso;
use Mojo::Base -base, -signatures;
use utf8;

# #992 (rodada PD, PD-02 e PD-05): "a gestão da escola no Censo". O que o
# Censo Escolar registrou sobre os gestores da escola (a formação continuada
# em gestão de 80 h ou mais, nenhum curso de 80 h, a pós-graduação e a via de
# acesso ao cargo), ao lado da mesma rede no município e na UF.
#
# Descritivo, nunca nota: o dado é da escola na data de referência do Censo
# (maio), pode ser de quem dirigia a escola antes e, com mais de um gestor, é
# da equipe. Só o gestor da própria escola vê a escola; a conta de rede vê só
# o agregado, e o agregado com menos de $MIN_GESTORES gestores não aparece
# (95% das escolas municipais têm um gestor só: o número seria o de uma
# pessoa).

our $MIN_GESTORES = 5;

# [chave, rótulo, expressão da contagem sobre clean.censo_gestor g]
our @ITENS = (
  [ formacao_gestao => 'Com formação continuada em gestão escolar (80 h ou mais)', 'g.qt_gest_bas_espec_gestao' ],
  [ nenhum_curso    => 'Sem nenhum curso de formação continuada de 80 h ou mais', 'g.qt_gest_bas_espec_nenhum' ],
  [ pos_graduacao   => 'Com pós-graduação (especialização, mestrado ou doutorado)',
    'CASE WHEN g.qt_gest_bas_esco_sup_pos_nenhum IS NULL THEN NULL ELSE g.qt_gest_bas - g.qt_gest_bas_esco_sup_pos_nenhum END' ],
);

# A via de acesso ao cargo, como o Censo pergunta. Só a escola pública: na
# privada, o gestor é escolhido pela mantenedora.
our @ACESSO = (
  [ indicacao        => 'Indicação ou escolha da gestão',                 'g.qt_gest_bas_acesso_cargo_indic' ],
  [ selecao          => 'Processo seletivo e nomeação',                    'g.qt_gest_bas_acesso_cargo_sel' ],
  [ selecao_eleicao  => 'Processo seletivo e eleição com a comunidade',    'g.qt_gest_bas_acesso_cargo_p_sel' ],
  [ eleicao          => 'Eleição com a comunidade',                        'g.qt_gest_bas_acesso_cargo_eleic' ],
  [ concurso         => 'Concurso público para o cargo',                   'g.qt_gest_bas_acesso_cargo_conca' ],
  [ outro            => 'Outro critério',                                  'g.qt_gest_bas_acesso_cargo_outro' ],
);

our %DEPENDENCIA = (1 => 'federal', 2 => 'estadual', 3 => 'municipal', 4 => 'privada');

# O último Censo com gestores da escola, ou da rede no município: nunca o
# máximo global (uma escola de teste num ano qualquer não muda o das outras).
sub _ano_escola ($dbh, $inep) {
  $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_gestor WHERE co_entidade = ?', undef, $inep);
}
sub _ano_rede ($dbh, $dep, $mun) {
  $dbh->selectrow_array(<<~'SQL', undef, $dep, $mun);
    SELECT max(g.nu_ano_censo) FROM clean.censo_gestor g
      JOIN clean.censo_escolas e ON e.co_entidade = g.co_entidade AND e.nu_ano_censo = g.nu_ano_censo
     WHERE e.tp_dependencia = ? AND e.co_municipio = ?
    SQL
}

sub _soma_cols (@defs) { join ', ', 'sum(g.qt_gest_bas) AS gestores', 'count(*) AS escolas', map { "sum($_->[2]) AS $_->[0]" } @defs }

sub _pct ($n, $total) { defined $n && $total ? 0 + sprintf('%.1f', 100 * $n / $total) : undef }

# A soma da mesma rede num recorte (o município ou a UF) do ano.
sub _agregado ($dbh, $ano, $dep, $campo, $valor) {
  my @defs = (@ITENS, @ACESSO);
  my $r = $dbh->selectrow_hashref(<<~"SQL", undef, $ano, $dep, $valor);
    SELECT @{[ _soma_cols(@defs) ]}
      FROM clean.censo_gestor g
      JOIN clean.censo_escolas e ON e.co_entidade = g.co_entidade AND e.nu_ano_censo = g.nu_ano_censo
     WHERE g.nu_ano_censo = ? AND e.tp_dependencia = ? AND e.$campo = ? AND g.qt_gest_bas > 0
    SQL
  return undef unless $r && $r->{gestores};
  return $r;
}

sub _recorte ($agr) {
  # #999 (GM-07): suprimida, a rede diz só quantas escolas têm gestor no
  # Censo (público por escola no INEP); nunca os gestores nem a proporção.
  return { suprimido => 1, escolas => 0 + $agr->{escolas} } if $agr && $agr->{gestores} < $MIN_GESTORES;
  return undef unless $agr;
  return { gestores => 0 + $agr->{gestores}, escolas => 0 + $agr->{escolas} };
}

sub _linhas ($defs, $escola, $mun, $uf) {
  my @out;
  for my $d (@$defs) {
    my ($k, $rot) = @$d;
    my $l = { chave => $k, rotulo => $rot };
    $l->{escola} = defined $escola->{$k} ? 0 + $escola->{$k} : undef if $escola;
    $l->{rede}   = _pct($mun->{$k}, $mun->{gestores}) if $mun && $mun->{gestores} >= $MIN_GESTORES;
    $l->{uf}     = _pct($uf->{$k}, $uf->{gestores})   if $uf  && $uf->{gestores}  >= $MIN_GESTORES;
    push @out, $l;
  }
  return \@out;
}

sub _aviso ($ano) {
  "O Censo Escolar $ano registrou estes dados para a escola, na data de referência (a última quarta-feira de maio). "
  . 'Podem ser de quem dirigia a escola antes e, com mais de um gestor, são da equipe gestora. '
  . 'A rede é a mesma rede (municipal, estadual…) no município; a UF, a mesma rede em toda a UF. Não é nota nem avaliação.';
}

# A escola: { ano, aviso, escola => { gestores, diretores }, rede, uf, itens, acesso } ou
# { ano, sem_registro, aviso } quando o Censo não registrou gestor.
sub para_escola ($class, $dbh, $inep) {
  my $ano = _ano_escola($dbh, $inep)
    or return { sem_registro => 1, aviso => 'O Censo Escolar não registrou gestores para a escola.' };
  my @defs = (@ITENS, @ACESSO);
  my $esc = $dbh->selectrow_hashref(<<~"SQL", undef, $ano, $inep);
    SELECT e.tp_dependencia, e.co_municipio, e.no_municipio, e.sg_uf, g.qt_gest_bas_diretor AS diretores,
           @{[ _soma_cols(@defs) ]}
      FROM clean.censo_gestor g
      JOIN clean.censo_escolas e ON e.co_entidade = g.co_entidade AND e.nu_ano_censo = g.nu_ano_censo
     WHERE g.nu_ano_censo = ? AND g.co_entidade = ?
     GROUP BY 1, 2, 3, 4, 5
    SQL
  return { ano => 0 + $ano, sem_registro => 1,
           aviso => "O Censo Escolar $ano não registrou gestores para a escola." } unless $esc && $esc->{gestores};
  my $dep = $esc->{tp_dependencia};
  my $mun = _agregado($dbh, $ano, $dep, co_municipio => $esc->{co_municipio});
  my $uf  = _agregado($dbh, $ano, $dep, sg_uf => $esc->{sg_uf});
  my $publica = $dep != 4;
  return {
    ano    => 0 + $ano,
    aviso  => _aviso($ano),
    escola => { gestores => 0 + $esc->{gestores}, diretores => defined $esc->{diretores} ? 0 + $esc->{diretores} : undef },
    rede   => { %{ _recorte($mun) // {} }, nome => "rede $DEPENDENCIA{$dep} de $esc->{no_municipio}" },
    uf     => { %{ _recorte($uf) // {} }, nome => "rede $DEPENDENCIA{$dep} de $esc->{sg_uf}" },
    itens  => _linhas(\@ITENS, $esc, $mun, $uf),
    ($publica ? (acesso => [ grep { $_->{escola} || defined $_->{rede} && $_->{rede} > 0 || defined $_->{uf} && $_->{uf} > 0 } @{ _linhas(\@ACESSO, $esc, $mun, $uf) } ]) : ()),
  };
}

# A rede: o agregado de cada vínculo (rede no município), com a UF ao lado.
# Nunca a escola. $vinculos: [{ tp_dependencia, co_municipio, ... }].
sub para_rede ($class, $dbh, $vinculos) {
  my (@redes, %anos);
  for my $v (@{ $vinculos // [] }) {
    my ($dep, $mun) = (0 + $v->{tp_dependencia}, 0 + $v->{co_municipio});
    my $ano = _ano_rede($dbh, $dep, $mun) or next;
    $anos{$ano} = 1;
    my ($nome, $uf_sigla) = $dbh->selectrow_array(
      'SELECT no_municipio, sg_uf FROM clean.censo_escolas WHERE co_municipio = ? AND nu_ano_censo = ? LIMIT 1', undef, $mun, $ano);
    next unless defined $uf_sigla;
    my $m = _agregado($dbh, $ano, $dep, co_municipio => $mun);
    my $u = _agregado($dbh, $ano, $dep, sg_uf => $uf_sigla);
    push @redes, {
      tp_dependencia => $dep, co_municipio => $mun, ano => 0 + $ano,
      nome  => "rede $DEPENDENCIA{$dep} de $nome",
      rede  => _recorte($m) // { gestores => 0, escolas => 0 },
      uf    => { %{ _recorte($u) // {} }, nome => "rede $DEPENDENCIA{$dep} de $uf_sigla" },
      itens => _linhas(\@ITENS, undef, $m, $u),
      ($dep != 4 ? (acesso => _linhas(\@ACESSO, undef, $m, $u)) : ()),
    };
  }
  my ($ano) = sort { $b <=> $a } keys %anos;
  return {
    ano   => defined $ano ? 0 + $ano : undef,
    aviso => 'O Censo Escolar' . (defined $ano ? " $ano" : '') . ", na data de referência (maio). A proporção é dos gestores da rede, nunca de uma escola; "
           . "com menos de $MIN_GESTORES gestores, o número não aparece, para não expor uma pessoa. Não é nota nem avaliação.",
    redes => \@redes,
  };
}

1;
