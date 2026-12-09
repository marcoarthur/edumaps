package EduMaps::Model::MatriculasSerie;
use Mojo::Base -strict, -signatures;
use utf8;

# #780 (DS-03 da P1/P2): a evolução das matrículas da escola e da rede, nas
# edições do Censo Escolar em clean.censo_matriculas_serie (#773). As mesmas
# regras do mercado: sem +100% para a escola sem a edição inicial, sem
# percentual de base pequena (menos de $BASE_MIN alunos na primeira edição).

our $EDICOES  = 3;
our $BASE_MIN = 30;
our @ETAPAS = (
  [ total         => 'qt_mat_bas',     'Educação básica (total)' ],
  [ creche        => 'qt_mat_inf_cre', 'Creche' ],
  [ pre_escola    => 'qt_mat_inf_pre', 'Pré-escola' ],
  [ anos_iniciais => 'qt_mat_fund_ai', 'Anos iniciais' ],
  [ anos_finais   => 'qt_mat_fund_af', 'Anos finais' ],
  [ medio         => 'qt_mat_med',     'Ensino médio' ],
  [ eja           => 'qt_mat_eja',     'EJA' ],
  [ especial      => 'qt_mat_esp',     'Educação especial' ],
);
our $FONTE = 'Censo Escolar (INEP): matrículas da educação básica por escola';

sub _tem ($dbh) { $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')") }

sub edicoes ($class, $dbh) {
  return [] unless _tem($dbh);
  my ($max) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_matriculas_serie');
  return defined $max ? [ map { 0 + $_ } ($max - $EDICOES + 1 .. $max) ] : [];
}

# { de, ate, n, pct | undef, base_pequena? } ou undef (com o motivo)
sub variacao ($class, $ini, $fim, $de, $ate) {
  return (undef, 'sem_edicao_anterior') unless defined $ini && $ini > 0;
  return (undef, 'sem_edicao_atual') unless defined $fim;
  my %v = (de => 0 + $de, ate => 0 + $ate, n => $fim - $ini,
           pct => ($ini >= $BASE_MIN ? 0 + sprintf('%.1f', 100 * ($fim - $ini) / $ini) : undef));
  $v{base_pequena} = \1 if $ini < $BASE_MIN;
  return (\%v, undef);
}

# As etapas a partir das somas por ano ({ano => {etapa => soma, n_etapa => escolas}}):
# [{ etapa, rotulo, anos => [{ano, total}], variacao }]. Etapa sem matrícula em
# nenhuma edição fica de fora, menos o total.
sub _etapas ($class, $rows, $eds) {
  my @out;
  for my $e (@ETAPAS) {
    my ($k, undef, $rot) = @$e;
    my @anos = map { my $r = $rows->{$_}; +{ ano => 0 + $_, total => ($r && $r->{"n_$k"} ? $r->{$k} : undef) } } @$eds;
    next if $k ne 'total' && !grep { $_->{total} } @anos;   # etapa que a escola/rede não oferece
    my ($v, $motivo) = $class->variacao($anos[0]{total}, $anos[-1]{total}, $eds->[0], $eds->[-1]);
    push @out, { etapa => $k, rotulo => $rot, anos => \@anos, variacao => $v, ($v ? () : (variacao_motivo => $motivo)) };
  }
  return \@out;
}

sub _somas { join ', ', map { "sum($_->[1])::int AS $_->[0], count($_->[1])::int AS n_$_->[0]" } @ETAPAS }

# A série por etapa de um conjunto de escolas
sub _por_etapa ($class, $dbh, $ineps, $eds) {
  my $rows = $dbh->selectall_hashref(
    "SELECT nu_ano_censo AS ano, ${\ _somas()} FROM clean.censo_matriculas_serie
      WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo BETWEEN ? AND ? GROUP BY 1", 'ano', undef,
    $ineps, $eds->[0], $eds->[-1]);
  return $class->_etapas($rows, $eds);
}

# #789 (DT-02): as redes do município, pela rede e pelo município da escola EM
# CADA edição (a que fechou ou mudou de rede conta onde estava). Só com a rede
# carregada em todas as edições: antes da recarga, a edição antiga não tem a
# coluna e a soma sairia errada.
our @REDES = (
  [ 3 => municipal => 'Rede municipal' ],
  [ 2 => estadual  => 'Rede estadual' ],
  [ 4 => privada   => 'Escolas privadas' ],
  [ 1 => federal   => 'Rede federal' ],
);
our %REDE_DE = map { ($_->[0] => $_) } @REDES;
our $AVISO_REDES = 'O Censo Escolar conta as matrículas de cada escola; não segue o aluno. Uma rede que perde ao '
  . 'lado de outra que ganha é uma coincidência no período, não prova que os alunos mudaram de rede. A mudança '
  . 'no número de crianças da cidade não aparece aqui.';

sub _rede_carregada ($class, $dbh, $eds) {
  my ($n) = $dbh->selectrow_array(
    'SELECT count(DISTINCT nu_ano_censo) FROM clean.censo_matriculas_serie
      WHERE nu_ano_censo = ANY(?::int[]) AND tp_dependencia IS NOT NULL', undef, $eds);
  return $n == @$eds;
}

# #790 (DT-03): a rede de UMA dependência (a municipal, por padrão) de cada
# município, na primeira e na última edição, pela rede e pelo município da
# escola em cada edição. { disponivel, motivo?, edicoes, base_min, fonte,
# redes => { codigo_ibge => { de_total, ate_total, variacao | variacao_motivo } } }
# #799 (DU-03): as etapas da comparação de redes (as do mercado, #800)
our @ETAPAS_REDES = qw(creche pre_escola anos_iniciais anos_finais medio);
my %ROTULO = map { ($_->[0] => $_->[2]) } @ETAPAS;

# Uma etapa da rede: { de, ate, variacao | variacao_motivo }. Sem matrícula na
# etapa na primeira edição: "sem_etapa" (nem na última) ou "abriu_etapa".
sub _etapa_rede ($class, $r0, $r1, $e, $eds) {
  my ($ini, $fim) = (($r0 ? $r0->{$e} : undef), ($r1 ? $r1->{$e} : undef));
  my %x = (de => $ini, ate => $fim);
  if ($r0 && $r1 && !($ini // 0)) { $x{variacao_motivo} = ($fim // 0) > 0 ? 'abriu_etapa' : 'sem_etapa'; return \%x }
  my ($v, $m) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
  $v ? ($x{variacao} = $v) : ($x{variacao_motivo} = $m);
  return \%x;
}

sub por_municipio ($class, $dbh, $codigos, $tp = 3) {
  my $eds = $class->edicoes($dbh);
  my @cod = map { 0 + $_ } @$codigos;
  my %out = (edicoes => $eds, base_min => $BASE_MIN, fonte => $FONTE, redes => {});
  return { %out, disponivel => \0, motivo => 'sem_serie' } unless @$eds && @cod;
  return { %out, disponivel => \0, motivo => 'serie_sem_rede' } unless $class->_rede_carregada($dbh, $eds);
  # #799 (DU-03): e as etapas, na mesma consulta
  my %col = map { ($_->[0] => $_->[1]) } @ETAPAS;
  my $somas = join ', ', map { "sum($col{$_})::int AS $_" } @ETAPAS_REDES;
  my $rows = $dbh->selectall_arrayref(
    "SELECT co_municipio AS c, nu_ano_censo AS a, sum(qt_mat_bas)::int AS total, $somas FROM clean.censo_matriculas_serie
      WHERE co_municipio = ANY(?::int[]) AND tp_dependencia = ? AND nu_ano_censo IN (?, ?) GROUP BY 1, 2",
    { Slice => {} }, \@cod, $tp, $eds->[0], $eds->[-1]);
  my %t;
  $t{ $_->{c} }{ $_->{a} } = $_ for @$rows;
  for my $c (@cod) {
    my ($r0, $r1) = ($t{$c}{ $eds->[0] }, $t{$c}{ $eds->[-1] });
    my ($ini, $fim) = map { $_ ? $_->{total} : undef } $r0, $r1;
    my ($v, $motivo) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
    my %et = map { my $e = $_; ($e => $class->_etapa_rede($r0, $r1, $e, $eds)) } @ETAPAS_REDES;
    $out{redes}{$c} = { de_total => $ini, ate_total => $fim, ($v ? (variacao => $v) : (variacao_motivo => $motivo)), etapas => \%et };
  }
  # #808 (DV-02): na creche e na pré, a geração do município ao lado da rede
  my $g = $class->_geracao_por_municipio($dbh, \@cod, $eds);
  if (%$g) {
    for my $c (keys %$g) {
      my $r = $out{redes}{$c} or next;
      for my $e (keys %{ $g->{$c} }) {
        my $x = $r->{etapas}{$e} or next;
        $x->{geracao} = $g->{$c}{$e};
        my ($vr, $vg) = ($x->{variacao}, $g->{$c}{$e}{variacao});
        $x->{alem_geracao_pp} = 0 + sprintf('%.1f', $vr->{pct} - $vg->{pct}) if $vr && $vg && defined $vr->{pct} && defined $vg->{pct};
      }
    }
    our ($FONTE_NASCIDOS, $AVISO_NASCIDOS, $ALEM_GERACAO_PP);   # declaradas adiante
    $out{nascidos} = { fonte => $FONTE_NASCIDOS, aviso => $AVISO_NASCIDOS, alem_pp => $ALEM_GERACAO_PP };
  }
  return { %out, etapas => [ map { +{ etapa => $_, rotulo => $ROTULO{$_} } } @ETAPAS_REDES ], disponivel => \1 };
}

# { disponivel, municipios => [{codigo_ibge, nome}], edicoes, redes => [{rede, rotulo, propria, etapas}], aviso }
# A última linha é o total do município (todas as redes).
sub municipio_redes ($class, $dbh, $municipios, $proprias = [], $eds = undef) {
  $eds //= $class->edicoes($dbh);
  my @mun = map { 0 + $_ } @$municipios;
  my %out = (edicoes => $eds, redes => [], aviso => $AVISO_REDES, fonte => $FONTE, base_min => $BASE_MIN, municipios => []);
  return { %out, disponivel => \0, motivo => 'sem_serie' } unless @$eds && @mun;
  return { %out, disponivel => \0, motivo => 'serie_sem_rede' } unless $class->_rede_carregada($dbh, $eds);
  $out{municipios} = [ map { +{ codigo_ibge => 0 + $_->[0], nome => $_->[1] } } @{ $dbh->selectall_arrayref(
    'SELECT codigo_ibge::int, nome_municipio FROM clean.malha_municipio WHERE codigo_ibge::int = ANY(?::int[]) ORDER BY 2',
    undef, \@mun) } ];
  my $sth = $dbh->prepare(
    "SELECT tp_dependencia AS tp, nu_ano_censo AS ano, ${\ _somas()} FROM clean.censo_matriculas_serie
      WHERE co_municipio = ANY(?::int[]) AND nu_ano_censo BETWEEN ? AND ? GROUP BY GROUPING SETS ((1, 2), (2))");
  $sth->execute(\@mun, $eds->[0], $eds->[-1]);
  my %por;
  while (my $r = $sth->fetchrow_hashref) { $por{ $r->{tp} // 'total' }{ $r->{ano} } = $r }
  my %prop = map { (0 + $_ => 1) } @$proprias;
  for my $rd (@REDES) {
    my ($tp, $k, $rot) = @$rd;
    next unless $por{$tp} && grep { $_->{total} } values %{ $por{$tp} };
    push @{ $out{redes} }, { rede => $k, rotulo => $rot, propria => ($prop{$tp} ? \1 : \0), etapas => $class->_etapas($por{$tp}, $eds) };
  }
  push @{ $out{redes} }, { rede => 'total', rotulo => 'Total do município', propria => \0, etapas => $class->_etapas($por{total} // {}, $eds) }
    if $por{total};
  # #801 (DU-05): as crianças da idade da creche e da pré-escola (SINASC)
  if (my $n = $class->nascidos($dbh, \@mun, $eds)) { $out{nascidos} = $n }
  return { %out, disponivel => \1 };
}

# #801 (DU-05 da P2/P6): as crianças da idade de cada etapa em cada edição,
# pelos nascidos vivos do SINASC (clean.sinasc_nascidos) no(s) município(s),
# na coorte escolar (a idade em 31 de março da edição): a creche (0 a 3
# anos) de abril de Y-4 a março de Y; a pré-escola (4 e 5) de abril de Y-6 a
# março de Y-4. Um ano só conta com os 27 arquivos (UFs) carregados; sem
# algum ano da coorte, o total da edição fica nulo.
our %COORTE = (creche => [4, 0], pre_escola => [6, 4]);   # [anos antes do início, do fim]
our $FONTE_NASCIDOS = 'SINASC (DATASUS): nascidos vivos por município de residência da mãe';
our $AVISO_NASCIDOS = 'O nascido vivo é contado no município de residência da mãe no nascimento; não é o morador de hoje: '
  . 'as crianças mudam de cidade, e algumas morrem. É a ordem de grandeza da geração, não a população da idade.';
our $UFS_SINASC = 27;
our $ALEM_GERACAO_PP = 5;   # #808: "perde mais de 5 pontos além da geração"

# #808 (DV-02) e #819 (DW-02): a geração (creche e pré-escola) de cada
# município, lida da analytics.mv_criancas_idade (#818: a mesma regra do
# painel e do Assistente; só as coortes completas):
#   * a variação entre a primeira e a última edição do Censo (#808);
#   * `futura` (#819): da última edição do Censo à última edição cujas
#     crianças já nasceram (`ja_nascida`), com o ano e o preliminar. Na
#     creche quase nunca há (a coorte inclui o ano corrente):
#     `futura_motivo = 'nascendo'`.
# { codigo_ibge => { etapa => {de, ate, variacao | variacao_motivo, futura
# | futura_motivo} } }; sem a MV, {}.
sub _geracao_por_municipio ($class, $dbh, $cod, $eds) {
  return {} unless @$eds && @$cod && $dbh->selectrow_array("SELECT to_regclass('analytics.mv_criancas_idade')");
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { 0 + $_ } @$cod ], $eds->[0], $eds->[-1]);
    SELECT codigo_ibge, etapa, edicao, total, preliminar, ja_nascida
      FROM analytics.mv_criancas_idade
     WHERE codigo_ibge = ANY(?::int[]) AND completo AND (edicao IN (?, ?) OR ja_nascida)
    SQL
  my %t;
  $t{ $_->{codigo_ibge} }{ $_->{etapa} }{ $_->{edicao} } = $_ for @$rows;
  my %g;
  for my $c (keys %t) {
    for my $e (keys %{ $t{$c} }) {
      my $x = $t{$c}{$e};
      my ($r0, $r1) = ($x->{ $eds->[0] }, $x->{ $eds->[-1] });
      my ($de, $ate) = map { $_ ? 0 + $_->{total} : undef } $r0, $r1;
      my ($v, $m) = $class->variacao($de, $ate, $eds->[0], $eds->[-1]);
      my %o = (de => $de, ate => $ate, ($v ? (variacao => $v) : (variacao_motivo => $m)));
      my ($fut) = sort { $b <=> $a } grep { $x->{$_}{ja_nascida} } keys %$x;
      if ($fut && defined $ate) {
        my ($vf, $mf) = $class->variacao($ate, $x->{$fut}{total}, $eds->[-1], $fut);
        $o{futura} = { de => $ate, ate => 0 + $x->{$fut}{total}, ano => 0 + $fut,
                       ($vf ? (variacao => $vf) : (variacao_motivo => $mf)),
                       ($x->{$fut}{preliminar} ? (preliminar => \1) : ()) };
      } else {
        $o{futura_motivo} = 'nascendo';
      }
      $g{$c}{$e} = \%o;
    }
  }
  return \%g;
}

# A cobertura do SINASC por ano de nascimento: { ano => {arquivos,
# preliminar} } e "a coorte de a0 a a1 está completa?" (todas as UFs). ()
# sem a tabela ou vazia.
sub _cobertura_sinasc ($class, $dbh) {
  return () unless $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
  my %anos = map { ($_->[0] => { arquivos => $_->[1], preliminar => $_->[2] }) } @{ $dbh->selectall_arrayref(
    q{SELECT substring(arquivo from 5 for 4)::int, count(DISTINCT arquivo)::int, bool_or(preliminar)
        FROM clean.sinasc_nascidos GROUP BY 1}) };
  return () unless %anos;
  return (\%anos, sub ($a0, $a1) { !grep { ($anos{$_}{arquivos} // 0) < $UFS_SINASC } $a0 .. $a1 });
}

sub _soma_coorte ($a0, $a1) {
  sprintf('sum(nascidos) FILTER (WHERE make_date(ano, mes, 1) BETWEEN make_date(%d, 4, 1) AND make_date(%d, 3, 1))::int', $a0, $a1);
}

sub nascidos ($class, $dbh, $municipios, $eds) {
  return undef unless @$eds && @$municipios;
  my ($cob, $completo) = $class->_cobertura_sinasc($dbh) or return undef;
  my %anos = %$cob;
  my (@cols, @chaves);
  for my $e (sort keys %COORTE) {
    my ($ini, $fim) = @{ $COORTE{$e} };
    # #807 (DV-01): as edições seguintes cuja coorte já nasceu (todas as UFs
    # em cada ano de nascimento). Na creche, a coorte inclui o ano corrente e
    # quase nunca está completa: a lista sai vazia ("ainda nascendo").
    my @fut;
    for (my $y = $eds->[-1] + 1; @fut < 10 && $completo->($y - $ini, $y - $fim); $y++) { push @fut, $y }
    for my $y (@$eds, @fut) {
      push @chaves, [ $e, $y, $y - $ini, $y - $fim, $y > $eds->[-1] ];
      push @cols, _soma_coorte($y - $ini, $y - $fim);
    }
  }
  my @v = $dbh->selectrow_array(
    'SELECT ' . join(', ', @cols) . ' FROM clean.sinasc_nascidos WHERE codigo_ibge = ANY(?::int[])', undef, [ map { 0 + $_ } @$municipios ]);
  my %et;
  for my $i (0 .. $#chaves) {
    my ($e, $y, $a0, $a1, $fut) = @{ $chaves[$i] };
    my $pre = grep { $anos{$_} && $anos{$_}{preliminar} } $a0 .. $a1;
    push @{ $et{$e}{ $fut ? 'proximas' : 'anos' } }, { ano => 0 + $y, total => ($completo->($a0, $a1) ? ($v[$i] // 0) : undef),
      nascidos_de => "$a0-04", nascidos_ate => "$a1-03", ($pre ? (preliminar => \1) : ()) };
  }
  for my $e (keys %et) {
    my $a = $et{$e}{anos};
    my ($v, $m) = $class->variacao($a->[0]{total}, $a->[-1]{total}, $eds->[0], $eds->[-1]);
    $v ? ($et{$e}{variacao} = $v) : ($et{$e}{variacao_motivo} = $m);
    $et{$e}{preliminar} = (grep { $_->{preliminar} } @$a) ? \1 : \0;
    my $p = $et{$e}{proximas} //= [];
    if (@$p) {
      my ($vp, $mp) = $class->variacao($a->[-1]{total}, $p->[-1]{total}, $eds->[-1], $p->[-1]{ano});
      $vp ? ($et{$e}{variacao_proximas} = $vp) : ($et{$e}{variacao_proximas_motivo} = $mp);
    } else {
      $et{$e}{proximas_motivo} = 'nascendo';
    }
  }
  return { fonte => $FONTE_NASCIDOS, aviso => $AVISO_NASCIDOS, etapas => \%et };
}

# #807 (DV-01): a geração da pré-escola da cidade (o município da escola ou
# do ponto), para o mercado: as edições do Censo e as seguintes já nascidas.
# undef sem o SINASC carregado. { municipio, fonte, aviso, etapa, anos,
# proximas, variacao, variacao_proximas, preliminar }
sub geracao ($class, $dbh, $municipio) {
  return undef unless $municipio;
  my $eds = $class->edicoes($dbh);
  my $n = $class->nascidos($dbh, [ 0 + $municipio ], $eds) or return undef;
  my $e = $n->{etapas}{pre_escola} or return undef;
  my ($nome) = $dbh->selectrow_array('SELECT nome_municipio FROM clean.malha_municipio WHERE codigo_ibge::int = ?', undef, 0 + $municipio);
  return { municipio => { codigo_ibge => 0 + $municipio, nome => $nome }, fonte => $n->{fonte}, aviso => $n->{aviso},
           etapa => 'pre_escola', %$e };
}

sub escola ($class, $dbh, $inep) {
  my $eds = $class->edicoes($dbh);
  return { edicoes => [], etapas => [], fonte => $FONTE } unless @$eds;
  return { cod_inep => 0 + $inep, edicoes => $eds, etapas => $class->_por_etapa($dbh, [ 0 + $inep ], $eds), fonte => $FONTE,
           base_min => $BASE_MIN, rede => $class->rede_da_escola($dbh, $inep, $eds),
           geracao => $class->geracao_da_escola($dbh, $inep, $eds) };   # #809
}

# #809 (DV-03 da P1/P6): as crianças da idade (creche e pré-escola) do
# município da escola (o da edição mais recente), com as edições seguintes já
# nascidas na pré (#807). undef sem o município ou sem o SINASC.
# { municipio => {codigo_ibge, nome}, fonte, aviso, etapas => {creche, pre_escola} }
sub geracao_da_escola ($class, $dbh, $inep, $eds) {
  my ($mun) = $dbh->selectrow_array(
    'SELECT co_municipio FROM clean.censo_matriculas_serie WHERE co_entidade = ? AND co_municipio IS NOT NULL
      ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return undef unless $mun;
  my $n = $class->nascidos($dbh, [ 0 + $mun ], $eds) or return undef;
  my ($nome) = $dbh->selectrow_array('SELECT nome_municipio FROM clean.malha_municipio WHERE codigo_ibge::int = ?', undef, 0 + $mun);
  return { municipio => { codigo_ibge => 0 + $mun, nome => $nome }, %$n };
}

# #789 (DT-02): a variação, por etapa, da rede da escola no município dela (a
# rede e o município da edição mais recente da escola). undef sem a rede.
sub rede_da_escola ($class, $dbh, $inep, $eds) {
  my ($tp, $mun) = $dbh->selectrow_array(
    'SELECT tp_dependencia, co_municipio FROM clean.censo_matriculas_serie
      WHERE co_entidade = ? AND tp_dependencia IS NOT NULL AND co_municipio IS NOT NULL
      ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return undef unless $tp && $REDE_DE{$tp};
  my $m = $class->municipio_redes($dbh, [$mun], [$tp], $eds);
  return undef unless ${ $m->{disponivel} };
  my ($r) = grep { $_->{rede} eq $REDE_DE{$tp}[1] } @{ $m->{redes} };
  return undef unless $r;
  my $nome = $m->{municipios}[0] ? $m->{municipios}[0]{nome} : undef;
  return { rede => $r->{rede}, rotulo => lc($r->{rotulo}) . (defined $nome ? " de $nome" : ''), municipio => $nome,
           etapas => [ map { +{ etapa => $_->{etapa}, variacao => $_->{variacao},
                                ($_->{variacao} ? () : (variacao_motivo => $_->{variacao_motivo})) } } @{ $r->{etapas} } ] };
}

# A rede: a série somada e as escolas que mais ganharam e perderam alunos
# (o total, da primeira à última edição; só as que têm as duas edições).
# #789: e as outras redes do(s) município(s) da rede (outras_redes).
sub rede ($class, $dbh, $escolas, $n_destaque = 5) {
  my $eds = $class->edicoes($dbh);
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  return { edicoes => [], etapas => [], ganharam => [], perderam => [], fonte => $FONTE } unless @$eds && @ineps;
  my %tp_de = (Municipal => 3, Estadual => 2);
  my %mun = map { ($_->{co_municipio} => 1) } grep { $_->{co_municipio} } @$escolas;
  my %prop = map { ($tp_de{ $_->{dependencia} } => 1) } grep { $_->{dependencia} && $tp_de{ $_->{dependencia} } } @$escolas;
  my %nome = map { ((0 + $_->{cod_inep}) => $_->{nome}) } @$escolas;
  my $tot = $dbh->selectall_arrayref(
    'SELECT co_entidade, nu_ano_censo, qt_mat_bas FROM clean.censo_matriculas_serie
      WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo IN (?, ?)', undef, \@ineps, $eds->[0], $eds->[-1]);
  my %t;
  $t{ $_->[0] }{ $_->[1] } = $_->[2] for @$tot;
  my @var;
  for my $i (@ineps) {
    my ($ini, $fim) = ($t{$i}{ $eds->[0] }, $t{$i}{ $eds->[-1] });
    next unless defined $ini && defined $fim;
    my ($v) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
    push @var, { cod_inep => $i, nome => $nome{$i}, de => $ini, ate => $fim, variacao => $v } if $v;
  }
  my @desc = sort { $b->{variacao}{n} <=> $a->{variacao}{n} || $a->{nome} cmp $b->{nome} } @var;
  my @gan = grep { $_->{variacao}{n} > 0 } @desc;
  my @per = reverse grep { $_->{variacao}{n} < 0 } @desc;
  return { edicoes => $eds, etapas => $class->_por_etapa($dbh, \@ineps, $eds), n_escolas => scalar @ineps,
           ganharam => [ @gan[ 0 .. ($#gan < $n_destaque - 1 ? $#gan : $n_destaque - 1) ] ],
           perderam => [ @per[ 0 .. ($#per < $n_destaque - 1 ? $#per : $n_destaque - 1) ] ],
           fonte => $FONTE, base_min => $BASE_MIN,
           (%mun ? (outras_redes => $class->municipio_redes($dbh, [ sort keys %mun ], [ keys %prop ], $eds)) : ()) };
}

# #798 (DU-02 da P1/P2): as escolas públicas a até $raio metros da escola, com
# a variação de cada uma por etapa, para a pergunta "as vizinhas ganharam os
# alunos que a escola perdeu?". A vizinha é a escola com geometria no Censo
# Escolar em qualquer edição (a que fechou entra) e com matrícula na série na
# primeira ou na última edição. A que fechou conta como perda de todos os
# alunos da etapa; a que abriu, como ganho, sem +100%.
our @RAIOS_VIZINHAS = (500, 1000, 2000);
our %REDE_PUBLICA = (1 => 'federal', 2 => 'estadual', 3 => 'municipal');
our $AVISO_VIZINHAS = 'O Censo Escolar conta as matrículas de cada escola; não segue o aluno. A escola que perde ao '
  . 'lado de vizinhas que ganham é uma coincidência no período, não prova que os alunos mudaram de escola. A distância '
  . 'é em linha reta e ignora rio, rodovia e o transporte escolar.';

# Uma etapa da vizinha: { de, ate, n, variacao | variacao_motivo } ou undef
# (sem a etapa nas duas edições).
sub _etapa_vizinha ($class, $r0, $r1, $e, $eds) {
  my ($ini, $fim) = (($r0 ? $r0->{$e} : undef) // 0, ($r1 ? $r1->{$e} : undef) // 0);
  return undef unless $ini > 0 || $fim > 0;
  my %x = (de => ($r0 ? $ini : undef), ate => ($r1 ? $fim : undef), n => $fim - $ini);
  if    (!$r1)      { $x{variacao_motivo} = 'fechou' }
  elsif (!$r0)      { $x{variacao_motivo} = 'abriu' }
  elsif ($ini == 0) { $x{variacao_motivo} = 'abriu_etapa' }
  else {
    my ($v) = $class->variacao($ini, $fim, $eds->[0], $eds->[-1]);
    $x{variacao} = $v;
  }
  return \%x;
}

sub vizinhas ($class, $dbh, $inep, $raio = 1000) {
  my $eds = $class->edicoes($dbh);
  my %out = (cod_inep => 0 + $inep, raio_m => 0 + $raio, raios => [@RAIOS_VIZINHAS], edicoes => $eds, base_min => $BASE_MIN,
             fonte => $FONTE, aviso => $AVISO_VIZINHAS, etapas => [], escolas => []);
  return { %out, disponivel => \0, motivo => 'sem_serie' } unless @$eds;
  my ($lon, $lat) = $dbh->selectrow_array(
    'SELECT ST_X(geometry), ST_Y(geometry) FROM clean.censo_escolas WHERE co_entidade = ? AND geometry IS NOT NULL
      ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return { %out, disponivel => \0, motivo => 'sem_localizacao' } unless defined $lon;
  my %col = map { ($_->[0] => $_->[1]) } @ETAPAS;
  my $cols = join ', ', map { "s.$col{$_->[0]} AS $_->[0]" } @ETAPAS;
  # a caixa em graus usa o índice GiST (como no mercado); a distância, a geografia
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $lon, $lat, $raio, 0 + $inep, $eds->[0], $eds->[-1]);
    WITH c AS (SELECT ST_SetSRID(ST_MakePoint(\$1, \$2), 4674) AS g),
    v AS (
      SELECT DISTINCT ON (e.co_entidade) e.co_entidade, e.no_entidade, e.tp_dependencia,
             round(ST_Distance(e.geometry::geography, c.g::geography))::int AS distancia_m
        FROM clean.censo_escolas e CROSS JOIN c
       WHERE e.geometry IS NOT NULL AND e.co_entidade <> \$4
         AND e.geometry && ST_Expand(c.g, \$3 / 50000.0)
         AND ST_DWithin(e.geometry::geography, c.g::geography, \$3)
       ORDER BY e.co_entidade, e.nu_ano_censo DESC)
    SELECT v.co_entidade, v.no_entidade, v.tp_dependencia, v.distancia_m, s.nu_ano_censo AS ano, $cols
      FROM v JOIN clean.censo_matriculas_serie s ON s.co_entidade = v.co_entidade AND s.nu_ano_censo IN (\$5, \$6)
     WHERE v.tp_dependencia IN (1, 2, 3)
     ORDER BY v.distancia_m, v.co_entidade
    SQL
  my (%esc, @ordem);
  for my $r (@$rows) {
    my $x = $esc{ $r->{co_entidade} } //= do {
      push @ordem, $r->{co_entidade};
      +{ cod_inep => 0 + $r->{co_entidade}, nome => $r->{no_entidade}, rede => $REDE_PUBLICA{ $r->{tp_dependencia} },
         distancia_m => 0 + $r->{distancia_m}, anos => {} };
    };
    $x->{anos}{ $r->{ano} } = $r;
  }
  # a própria escola, para a frase
  my $p = $dbh->selectall_hashref(
    "SELECT s.nu_ano_censo AS ano, $cols FROM clean.censo_matriculas_serie s WHERE s.co_entidade = ? AND s.nu_ano_censo IN (?, ?)",
    'ano', undef, 0 + $inep, $eds->[0], $eds->[-1]);
  my %res = map { ($_->[0] => { etapa => $_->[0], rotulo => $_->[2], escolas => 0, ganharam => 0, perderam => 0,
                                 n_ganharam => 0, n_perderam => 0 }) } @ETAPAS;
  for my $i (@ordem) {
    my $x = $esc{$i};
    my ($r0, $r1) = map { $x->{anos}{$_} } $eds->[0], $eds->[-1];
    delete $x->{anos};
    $x->{situacao} = !$r1 ? 'fechou' : !$r0 ? 'abriu' : undef;
    my %et;
    for my $e (map { $_->[0] } @ETAPAS) {
      my $v = $class->_etapa_vizinha($r0, $r1, $e, $eds) or next;
      $et{$e} = $v;
      my $s = $res{$e};
      $s->{escolas}++;
      if    ($v->{n} > 0) { $s->{ganharam} += $v->{n};  $s->{n_ganharam}++ }
      elsif ($v->{n} < 0) { $s->{perderam} -= $v->{n};  $s->{n_perderam}++ }
    }
    $x->{etapas} = \%et;
  }
  my ($p0, $p1) = map { $p->{$_} } $eds->[0], $eds->[-1];
  for my $e (map { $_->[0] } @ETAPAS) {
    $res{$e}{escola} = $class->_etapa_vizinha($p0, $p1, $e, $eds);
  }
  return { %out, disponivel => \1, escolas => [ map { $esc{$_} } @ordem ],
           etapas => [ map { $res{ $_->[0] } } grep { $res{ $_->[0] }{escolas} || $res{ $_->[0] }{escola} } @ETAPAS ] };
}

1;
