package EduMaps::Model::ContextoIdeb;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0 max);
use EduMaps::Porte;

# #691 (épico #689): o que pesa no IDEB da rede. Para uma rede municipal e uma
# etapa, a associação do IDEB das escolas com fatores do território (#690),
# dos alunos e da gestão e estrutura, medida DENTRO da rede (nunca juntando
# municípios). É a síntese do TGI de Epifânio (2025, Figura 34) para qualquer
# rede. Método: docs/analises/contexto-do-ideb.md §6 (contexto-v2).
#
# * Spearman (postos médios nos empates) na tela; Pearson junto, para o CSV.
# * Intervalo de 95% por bootstrap (1.000 reamostragens das escolas, semente
#   fixa por rede e etapa: a resposta se repete). O bootstrap reamostra os
#   pares de POSTOS da amostra original (aproximação usual, O(n) por
#   reamostragem).
# * "nula": o intervalo cruza o zero. Senão positiva/negativa, com a força
#   fraca (|ρ| < 0,3), moderada (< 0,5) ou forte.
# * Mínimo de 15 escolas com IDEB na etapa; abaixo, sem coeficiente.
# * Associação não é causa; a correlação é entre escolas, não entre alunos.

our $VERSAO     = 'contexto-v2';
# #696: o histórico da versão citável (o mais recente primeiro), em Fontes.
our @HISTORICO = (
  { versao => 'contexto-v2', data => '2026-12-01', mudou => 'A síntese de correlações por rede e etapa (Spearman, intervalo de 95% por bootstrap, tipo e direção esperada), os extremos e a comparação entre as redes da UF (#691, #694, #695).' },
  { versao => 'contexto-v1', data => '2026-12-01', mudou => 'A escola no setor censitário do Censo 2022, com os indicadores do setor e a supressão por variável (#690).' },
);
our $MIN_ESCOLAS = 15;
our $REPS       = 1000;
our %ETAPA      = (anos_iniciais => ['fundamental_i', 'ai'], anos_finais => ['fundamental_ii', 'af']);
our @INFRA      = qw(infra_quadra infra_biblioteca infra_lab_informatica infra_lab_ciencias infra_internet_alunos);
my %CACHE;   # "ibge|etapa" => [epoch, dados]

# Os fatores, na ordem da tela: grupo, rótulo, direção esperada pela
# literatura (+1/−1) e a chave na linha da escola. Os do INEP que faltam
# (#698) entram como "dado a carregar".
our @FATORES = (
  { id => 'renda_media',           grupo => 'territorio', rotulo => 'Renda média do responsável no setor',        esperado => 1 },
  { id => 'pct_preta',             grupo => 'territorio', rotulo => '% de pessoas pretas no setor',               esperado => -1 },
  { id => 'pct_analfabeto_15mais', grupo => 'territorio', rotulo => '% de analfabetos (15 anos ou mais) no setor', esperado => -1 },
  { id => 'pct_esgoto_inadequado', grupo => 'territorio', rotulo => '% de domicílios com esgoto inadequado no setor', esperado => -1 },
  { id => 'inse',                  grupo => 'alunos',     rotulo => 'Nível socioeconômico (INSE) da escola',     esperado => 1 },
  { id => 'pct_brancos_matricula', grupo => 'alunos',     rotulo => '% de alunos brancos na matrícula',          esperado => 1 },
  { id => 'distorcao',             grupo => 'alunos',     rotulo => 'Distorção idade-série da etapa',            esperado => -1 },
  { id => 'pct_doc_licenciatura',  grupo => 'gestao',     rotulo => '% de docentes com licenciatura',            esperado => 1 },
  { id => 'infraestrutura',        grupo => 'gestao',     rotulo => 'Infraestrutura (parte de 5 itens)',         esperado => 1 },
);
our @A_CARREGAR = (
  { id => 'ird', grupo => 'gestao', rotulo => 'Regularidade docente (IRD)' },
  { id => 'ied', grupo => 'gestao', rotulo => 'Esforço docente (IED)' },
  { id => 'icg', grupo => 'gestao', rotulo => 'Complexidade de gestão (ICG)' },
  { id => 'atu', grupo => 'gestao', rotulo => 'Média de alunos por turma (ATU)' },
  { id => 'had', grupo => 'gestao', rotulo => 'Média de horas-aula diárias (HAD)' },
);
our %GRUPOS = (territorio => 'O território', alunos => 'Os alunos', gestao => 'A gestão e a estrutura');

# --- estatística ------------------------------------------------------------

# Postos médios (empates recebem a média dos postos), 1..n.
sub postos (@v) {
  my @i = sort { $v[$a] <=> $v[$b] } 0 .. $#v;
  my @r;
  my $k = 0;
  while ($k < @i) {
    my $j = $k;
    $j++ while $j + 1 < @i && $v[ $i[$j + 1] ] == $v[ $i[$k] ];
    my $m = ($k + $j) / 2 + 1;
    $r[ $i[$_] ] = $m for $k .. $j;
    $k = $j + 1;
  }
  return @r;
}

sub pearson ($x, $y) {
  my $n = @$x;
  return undef if $n < 3;
  my $mx = sum0(@$x) / $n;
  my $my = sum0(@$y) / $n;
  my ($sxy, $sxx, $syy) = (0, 0, 0);
  for my $i (0 .. $n - 1) {
    my ($dx, $dy) = ($x->[$i] - $mx, $y->[$i] - $my);
    $sxy += $dx * $dy; $sxx += $dx * $dx; $syy += $dy * $dy;
  }
  return undef unless $sxx > 0 && $syy > 0;
  return $sxy / sqrt($sxx * $syy);
}

sub spearman ($x, $y) { pearson([ postos(@$x) ], [ postos(@$y) ]) }

# Gerador determinístico (xorshift32), sem mexer no srand global.
sub _gerador ($semente) {
  my $s = ($semente % 4294967295) || 2463534242;
  return sub ($n) {
    $s ^= ($s << 13) & 0xFFFFFFFF; $s ^= $s >> 17; $s ^= ($s << 5) & 0xFFFFFFFF;
    return $s % $n;
  };
}

sub _semente ($texto) {
  my $h = 5381;
  $h = (($h * 33) + ord $_) % 4294967291 for split //, $texto;
  return $h;
}

# Intervalo de 95% por bootstrap dos pares de postos.
sub intervalo ($rx, $ry, $semente, $reps = $REPS) {
  my $n = @$rx;
  my $sorteia = _gerador($semente);
  my @r;
  for (1 .. $reps) {
    my (@a, @b);
    for (1 .. $n) { my $k = $sorteia->($n); push @a, $rx->[$k]; push @b, $ry->[$k] }
    my $c = pearson(\@a, \@b);
    push @r, $c if defined $c;
  }
  return [undef, undef] if @r < $reps / 2;
  @r = sort { $a <=> $b } @r;
  return [ $r[ int(0.025 * @r) ], $r[ int(0.975 * @r) - 1 ] ];
}

sub forca ($rho) { my $a = abs $rho; $a < 0.3 ? 'fraca' : $a < 0.5 ? 'moderada' : 'forte' }

sub _r2 ($v) { defined $v ? 0 + sprintf('%.2f', $v) : undef }

# --- dados --------------------------------------------------------------------

# As escolas da rede municipal com IDEB na edição mais recente da etapa na UF,
# com os fatores. Devolve (edição, anos, [linhas]).
sub escolas ($class, $dbh, $codigo_ibge, $etapa) {
  my ($etapa_ideb, $etapa_dist) = @{ $ETAPA{$etapa} };
  my ($uf) = $dbh->selectrow_array(
    'SELECT sg_uf FROM clean.censo_escolas WHERE co_municipio = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $codigo_ibge);
  return (undef, {}, []) unless $uf;
  my ($edicao) = $dbh->selectrow_array(
    'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND ideb_observado IS NOT NULL',
    undef, $etapa_ideb, $uf);
  my ($censo) = $dbh->selectrow_array(
    'SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE co_municipio = ?', undef, $codigo_ibge);
  return (undef, {}, []) unless $edicao && $censo;
  # A distorção do ano da edição, ou o mais próximo disponível.
  my ($ano_dist) = $dbh->selectrow_array(
    'SELECT ano FROM clean.inep_distorcao_escola WHERE etapa = ? GROUP BY ano ORDER BY abs(ano - ?), ano DESC LIMIT 1',
    undef, $etapa_dist, $edicao);
  my ($ano_terr) = $dbh->selectrow_array(
    'SELECT max(nu_ano_censo) FROM analytics.escola_territorio WHERE codigo_ibge = ?', undef, "$codigo_ibge");
  my $infra_in = join ',', map { $dbh->quote($_) } @INFRA;

  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ano_terr, $etapa_dist, $ano_dist, $censo, $censo, $etapa_ideb, $edicao, $censo, $codigo_ibge);
    SELECT e.co_entidade, max(e.no_entidade) AS escola, avg(i.ideb_observado)::float AS ideb,
           max(t.renda_media)::float AS renda_media, max(t.pct_preta)::float AS pct_preta,
           max(t.pct_analfabeto_15mais)::float AS pct_analfabeto_15mais,
           max(t.pct_esgoto_inadequado)::float AS pct_esgoto_inadequado,
           max(n.media_inse)::float AS inse,
           max(d.distorcao)::float AS distorcao,
           max(m.qt_mat_bas_branca::float / nullif(m.qt_mat_bas_branca + m.qt_mat_bas_preta + m.qt_mat_bas_parda
                                                     + m.qt_mat_bas_amarela + m.qt_mat_bas_indigena, 0)) AS pct_brancos_matricula,
           max(doc.qt_doc_bas_esco_sup_grad_licen::float / nullif(doc.qt_doc_bas, 0)) AS pct_doc_licenciatura,
           max(f.infra)::float AS infraestrutura
      FROM clean.censo_escolas e
      JOIN clean.ideb_notas_escolas i ON i.id_escola = e.co_entidade
      LEFT JOIN analytics.escola_territorio t ON t.co_entidade = e.co_entidade AND t.nu_ano_censo = ?
      LEFT JOIN LATERAL (SELECT media_inse FROM clean.inse WHERE id_escola = e.co_entidade AND media_inse IS NOT NULL
                          ORDER BY nu_ano_saeb DESC LIMIT 1) n ON true
      LEFT JOIN clean.inep_distorcao_escola d ON d.cod_inep = e.co_entidade AND d.etapa = ? AND d.ano = ?
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
      LEFT JOIN clean.censo_docentes doc ON doc.co_entidade = e.co_entidade AND doc.nu_ano_censo = ?
      LEFT JOIN LATERAL (SELECT avg(valor) AS infra, count(*) AS itens FROM analytics.escola_indicadores_meta
                          WHERE cod_inep = e.co_entidade AND codigo IN ($infra_in)
                         HAVING count(*) = ${\ scalar @INFRA }) f ON true
     WHERE i.etapa = ? AND i.ano = ? AND i.ideb_observado IS NOT NULL
       AND e.nu_ano_censo = ? AND e.co_municipio = ? AND e.tp_dependencia = 3
     GROUP BY e.co_entidade
     ORDER BY e.co_entidade
    SQL
  my ($ano_inse) = $dbh->selectrow_array('SELECT max(nu_ano_saeb) FROM clean.inse');
  my %anos = (ideb => 0 + $edicao, censo_escolar => 0 + $censo, censo_demografico => 2022,
              inse => (defined $ano_inse ? 0 + $ano_inse : undef),
              distorcao => (defined $ano_dist ? 0 + $ano_dist : undef), territorio => (defined $ano_terr ? 0 + $ano_terr : undef));
  return ($edicao, \%anos, $rows);
}

# --- síntese --------------------------------------------------------------------

sub sintese ($class, $dbh, $codigo_ibge, $etapa, %o) {
  my $k = "$codigo_ibge|$etapa";
  my $c = $o{sem_cache} ? undef : $CACHE{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my ($edicao, $anos, $rows) = $class->escolas($dbh, $codigo_ibge, $etapa);
  return undef unless defined $edicao;
  my $n = @$rows;
  my $base = {
    codigo_ibge => "$codigo_ibge", etapa => $etapa, versao => $VERSAO, anos => $anos,
    n_escolas => $n, min_escolas => $MIN_ESCOLAS,
    grupos => [ map { { id => $_, rotulo => $GRUPOS{$_} } } qw(territorio alunos gestao) ],
    avisos => [
      'Associação não é causa: o IDEB e os fatores podem variar juntos por motivos que a base não mede.',
      'A correlação é entre escolas, não entre alunos: ela não descreve cada estudante (falácia ecológica).',
      'Os anos dos dados são diferentes; cada fator diz o seu.',
    ],
  };
  $base->{extremos} = extremos($rows);   # #694: descritivo, vale também para rede pequena
  if ($n < $MIN_ESCOLAS) {
    $base->{rede_pequena} = \1;
    $base->{fatores} = [];
    $base->{leitura} = "Rede pequena demais para esta leitura: $n escolas com IDEB nesta etapa (o mínimo é $MIN_ESCOLAS).";
    $CACHE{$k} = [time, $base] unless $o{sem_cache};
    return $base;
  }
  $base->{rede_pequena} = \0;
  my $ano_de = { renda_media => 'censo_demografico', pct_preta => 'censo_demografico', pct_analfabeto_15mais => 'censo_demografico',
                 pct_esgoto_inadequado => 'censo_demografico', inse => 'inse', distorcao => 'distorcao',
                 pct_brancos_matricula => 'censo_escolar', pct_doc_licenciatura => 'censo_escolar', infraestrutura => 'censo_escolar' };
  my @fatores;
  for my $f (@FATORES) {
    my @par = grep { defined $_->{ $f->{id} } } @$rows;
    my %o = (%$f, n => scalar @par, ano => ($ano_de->{ $f->{id} } ? $anos->{ $ano_de->{ $f->{id} } } : undef));
    if (@par < $MIN_ESCOLAS) {
      push @fatores, { %o, tipo => 'sem_dado', rho => undef, pearson => undef, ic95 => [undef, undef] };
      next;
    }
    my @x = map { $_->{ $f->{id} } } @par;
    my @y = map { $_->{ideb} } @par;
    my @rx = postos(@x);
    my @ry = postos(@y);
    my $rho = pearson(\@rx, \@ry);
    if (!defined $rho) {
      push @fatores, { %o, tipo => 'sem_variacao', rho => undef, pearson => undef, ic95 => [undef, undef] };
      next;
    }
    my $ic = intervalo(\@rx, \@ry, _semente("$codigo_ibge|$etapa|$f->{id}"));
    my $tipo = (!defined $ic->[0] || ($ic->[0] <= 0 && $ic->[1] >= 0)) ? 'nula' : $rho > 0 ? 'positiva' : 'negativa';
    push @fatores, {
      %o, tipo => $tipo, rho => _r2($rho), pearson => _r2(pearson(\@x, \@y)), ic95 => [ _r2($ic->[0]), _r2($ic->[1]) ],
      forca => ($tipo eq 'nula' ? undef : forca($rho)),
      confirma => ($tipo eq 'nula' ? undef : (($rho > 0 ? 1 : -1) == $f->{esperado} ? \1 : \0)),
    };
  }
  push @fatores, map { { %$_, tipo => 'a_carregar', n => 0, rho => undef, pearson => undef, ic95 => [undef, undef] } } @A_CARREGAR;
  $base->{fatores} = \@fatores;
  $base->{itens_infraestrutura} = _itens($rows, $dbh, $codigo_ibge, $etapa);
  $base->{leitura} = leitura(\@fatores);
  $CACHE{$k} = [time, $base] unless $o{sem_cache};
  return $base;
}

# A correlação de cada item de infraestrutura (para o CSV, #696).
sub _itens ($rows, $dbh, $codigo_ibge, $etapa) {
  return [] unless @$rows;
  my %ideb = map { ($_->{co_entidade} => $_->{ideb}) } @$rows;
  my $vals = $dbh->selectall_arrayref(
    'SELECT cod_inep, codigo, valor::float FROM analytics.escola_indicadores_meta WHERE cod_inep = ANY(?) AND codigo = ANY(?)',
    undef, [ keys %ideb ], \@INFRA);
  my %por;
  push @{ $por{ $_->[1] } }, [ $_->[2], $ideb{ $_->[0] } ] for @$vals;
  return [ map {
    my @p = @{ $por{$_} // [] };
    { id => $_, n => scalar @p,
      rho => (@p >= $MIN_ESCOLAS ? _r2(spearman([ map { $_->[0] } @p ], [ map { $_->[1] } @p ])) : undef) }
  } @INFRA ];
}

# A frase de leitura, por regra: compara a mediana de |ρ| dos fatores com
# relação (não nula) entre os grupos.
sub leitura ($fatores) {
  my @sig = grep { $_->{tipo} eq 'positiva' || $_->{tipo} eq 'negativa' } @$fatores;
  return 'Nenhum dos fatores medidos acompanha o IDEB das escolas desta rede de forma clara.' unless @sig;
  my $med = sub ($g) {
    my @v = sort { $a <=> $b } map { abs $_->{rho} } grep { $_->{grupo} eq $g && defined $_->{rho} } @$fatores;
    return 0 unless @v;
    return @v % 2 ? $v[$#v / 2] : ($v[@v / 2 - 1] + $v[@v / 2]) / 2;
  };
  my $fora = max($med->('territorio'), $med->('alunos'));
  my $dentro = $med->('gestao');
  my $mais = join ', ', map { lcfirst $_->{rotulo} } (sort { abs($b->{rho}) <=> abs($a->{rho}) } @sig)[0 .. (@sig > 2 ? 1 : $#sig)];
  my $frase = $fora > $dentro
    ? 'O IDEB das escolas desta rede acompanha o território e o perfil dos alunos mais do que os fatores de gestão e estrutura medidos'
    : $dentro > $fora
      ? 'O IDEB das escolas desta rede acompanha os fatores de gestão e estrutura medidos tanto ou mais do que o território e o perfil dos alunos'
      : 'O IDEB das escolas desta rede acompanha o território, os alunos e a gestão em medida parecida';
  my @contra = grep { $_->{confirma} && !${ $_->{confirma} } } @sig;
  return "$frase. As relações mais fortes: $mais."
    . (@contra ? ' Contrária ao que a literatura espera: ' . join(', ', map { lcfirst $_->{rotulo} } @contra) . '.' : '');
}

# --- #694: os extremos da rede ------------------------------------------------

our $EXTREMOS_POR_LADO = 4;
our $EXTREMOS_MIN = 4;
# Como comparar os grupos em cada fator: a renda pela razão; os percentuais em
# pontos percentuais (proporções 0–1 × 100; a distorção do INEP já vem em %);
# o INSE em pontos de INSE.
our %MEDIDA = (
  renda_media => ['razao', 1, 'vezes'],
  inse        => ['diferenca', 1, 'pontos'],
  distorcao   => ['diferenca', 1, 'p.p.'],
  map { ($_ => ['diferenca', 100, 'p.p.']) }
    qw(pct_preta pct_analfabeto_15mais pct_esgoto_inadequado pct_brancos_matricula pct_doc_licenciatura infraestrutura),
);

sub _media (@v) { @v ? List::Util::sum0(@v) / @v : undef }

# As N escolas de maior e de menor IDEB (desempate pelo INEP) e a comparação
# dos grupos fator a fator. Sem quadro abaixo de $EXTREMOS_MIN escolas.
sub extremos ($rows) {
  my $n = @$rows;
  return { n_por_lado => 0, maiores => [], menores => [], comparacao => [],
           motivo => "São $n escolas com IDEB nesta etapa; o quadro precisa de $EXTREMOS_MIN ou mais." }
    if $n < $EXTREMOS_MIN;
  my $k = $n >= 2 * $EXTREMOS_POR_LADO ? $EXTREMOS_POR_LADO : int($n / 2);
  my @ord = sort { $b->{ideb} <=> $a->{ideb} || $a->{co_entidade} <=> $b->{co_entidade} } @$rows;
  my @menores_ord = sort { $a->{ideb} <=> $b->{ideb} || $a->{co_entidade} <=> $b->{co_entidade} } @$rows;
  my @maiores = @ord[0 .. $k - 1];
  my @menores = @menores_ord[0 .. $k - 1];
  my $linha = sub ($r) {
    return { co_entidade => "$r->{co_entidade}", escola => $r->{escola}, ideb => 0 + sprintf('%.1f', $r->{ideb}),
             map { ($_->{id} => (defined $r->{ $_->{id} } ? 0 + sprintf('%.4f', $r->{ $_->{id} }) : undef)) } @FATORES };
  };
  my @comp;
  for my $f (@FATORES) {
    my @a = grep { defined } map { $_->{ $f->{id} } } @maiores;
    my @b = grep { defined } map { $_->{ $f->{id} } } @menores;
    my ($ma, $mb) = (_media(@a), _media(@b));
    my ($medida, $escala, $unidade) = @{ $MEDIDA{ $f->{id} } };
    my $valor = !defined $ma || !defined $mb ? undef
      : $medida eq 'razao' ? ($mb > 0 ? $ma / $mb : undef)
      : ($ma - $mb) * $escala;
    push @comp, { id => $f->{id}, grupo => $f->{grupo}, rotulo => $f->{rotulo}, medida => $medida, unidade => $unidade,
                  media_maiores => (defined $ma ? 0 + sprintf('%.4f', $ma) : undef), n_maiores => scalar @a,
                  media_menores => (defined $mb ? 0 + sprintf('%.4f', $mb) : undef), n_menores => scalar @b,
                  valor => (defined $valor ? 0 + sprintf('%.2f', $valor) : undef) };
  }
  return { n_por_lado => $k, maiores => [ map { $linha->($_) } @maiores ], menores => [ map { $linha->($_) } @menores ],
           comparacao => \@comp };
}

# --- #695: a rede entre as redes ----------------------------------------------

# Calcula e grava (UPSERT) a síntese de todas as redes municipais da UF nas
# duas etapas, em analytics.contexto_ideb_redes. Redes abaixo do mínimo não
# entram (e as linhas antigas delas, nesta versão, saem). Devolve o número de
# linhas gravadas.
sub calcular_uf ($class, $dbh, $uf) {
  my $porte_case = EduMaps::Porte->case_sql('pm.populacao_estimada');
  my $redes = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $uf, $uf);
    SELECT e.co_municipio::text AS codigo_ibge, max(e.no_municipio) AS municipio, max($porte_case) AS porte
      FROM clean.censo_escolas e
      LEFT JOIN clean.populacao_municipal pm ON pm.codigo_ibge::text = e.co_municipio::text
     WHERE e.sg_uf = ? AND e.tp_dependencia = 3
       AND e.nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE sg_uf = ?)
     GROUP BY 1
    SQL
  my $ins = $dbh->prepare(<<~'SQL');
    INSERT INTO analytics.contexto_ideb_redes
      (codigo_ibge, uf, porte, municipio, etapa, fator, n, rho, pearson, ic_inf, ic_sup, tipo, esperado, edicao_ideb, versao, computado_em)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, now())
    ON CONFLICT (codigo_ibge, etapa, fator, versao) DO UPDATE SET
      uf = EXCLUDED.uf, porte = EXCLUDED.porte, municipio = EXCLUDED.municipio, n = EXCLUDED.n, rho = EXCLUDED.rho,
      pearson = EXCLUDED.pearson, ic_inf = EXCLUDED.ic_inf, ic_sup = EXCLUDED.ic_sup, tipo = EXCLUDED.tipo,
      esperado = EXCLUDED.esperado, edicao_ideb = EXCLUDED.edicao_ideb, computado_em = EXCLUDED.computado_em
    SQL
  my $n = 0;
  for my $r (@$redes) {
    for my $etapa (sort keys %ETAPA) {
      my $s = $class->sintese($dbh, $r->{codigo_ibge}, $etapa, sem_cache => 1);
      if (!$s || ${ $s->{rede_pequena} }) {
        $dbh->do('DELETE FROM analytics.contexto_ideb_redes WHERE codigo_ibge = ? AND etapa = ? AND versao = ?',
          undef, $r->{codigo_ibge}, $etapa, $VERSAO);
        next;
      }
      for my $f (grep { $_->{tipo} ne 'a_carregar' } @{ $s->{fatores} }) {
        $ins->execute($r->{codigo_ibge}, $uf, $r->{porte}, $r->{municipio}, $etapa, $f->{id}, $f->{n},
          $f->{rho}, $f->{pearson}, $f->{ic95}[0], $f->{ic95}[1], $f->{tipo}, $f->{esperado}, $s->{anos}{ideb}, $VERSAO);
        $n++;
      }
    }
  }
  return $n;
}

# A rede entre as redes da UF (ou do mesmo porte), fator a fator, lida da
# tabela pré-calculada. undef: a rede não existe; { calculado => false } se a
# UF ainda não foi calculada nesta versão.
sub entre_redes ($class, $dbh, $codigo_ibge, $etapa, %o) {
  my ($uf, $porte_rede, $municipio) = $dbh->selectrow_array(<<~"SQL", undef, $codigo_ibge);
    SELECT e.sg_uf, ${\ EduMaps::Porte->case_sql('pm.populacao_estimada') }, e.no_municipio
      FROM clean.censo_escolas e
      LEFT JOIN clean.populacao_municipal pm ON pm.codigo_ibge::text = e.co_municipio::text
     WHERE e.co_municipio = ? ORDER BY e.nu_ano_censo DESC LIMIT 1
    SQL
  return undef unless $uf;
  my $base = { codigo_ibge => "$codigo_ibge", municipio => $municipio, uf => $uf, etapa => $etapa, versao => $VERSAO,
               porte_rede => $porte_rede, filtro_porte => ($o{mesmo_porte} ? \1 : \0), min_escolas => $MIN_ESCOLAS };
  my ($calc) = $dbh->selectrow_array(
    'SELECT max(computado_em)::text FROM analytics.contexto_ideb_redes WHERE uf = ? AND etapa = ? AND versao = ?',
    undef, $uf, $etapa, $VERSAO);
  return { %$base, calculado => \0, motivo => "A comparação entre as redes de $uf ainda não foi calculada." } unless $calc;
  my @filtro = ($uf, $etapa, $VERSAO);
  my $sql_porte = '';
  if ($o{mesmo_porte}) { $sql_porte = ' AND porte IS NOT DISTINCT FROM ?'; push @filtro, $porte_rede }
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, @filtro);
    SELECT codigo_ibge, municipio, fator, rho::float AS rho, ic_inf::float AS ic_inf, ic_sup::float AS ic_sup, tipo, esperado
      FROM analytics.contexto_ideb_redes
     WHERE uf = ? AND etapa = ? AND versao = ?$sql_porte
     ORDER BY fator, rho
    SQL
  my %por;
  push @{ $por{ $_->{fator} } }, $_ for @$rows;
  my @fatores;
  for my $f (@FATORES) {
    my @r = grep { defined $_->{rho} } @{ $por{ $f->{id} } // [] };
    my @v = map { $_->{rho} } @r;   # já em ordem
    my $eu = (grep { $_->{codigo_ibge} eq "$codigo_ibge" } @r)[0];
    my @sig = grep { $_->{tipo} eq 'positiva' || $_->{tipo} eq 'negativa' } @r;
    my $q = sub ($p) { @v ? _r2(_quantil_lista($p, @v)) : undef };
    push @fatores, {
      id => $f->{id}, grupo => $f->{grupo}, rotulo => $f->{rotulo}, esperado => $f->{esperado},
      n_redes => scalar @r, mediana => $q->(0.5), p25 => $q->(0.25), p75 => $q->(0.75),
      parte_sinal_esperado => (@r ? _r2(scalar(grep { ($_->{rho} <=> 0) == $f->{esperado} } @r) / @r) : undef),
      parte_confirma => (@r ? _r2(scalar(grep { $_->{tipo} eq ($f->{esperado} > 0 ? 'positiva' : 'negativa') } @r) / @r) : undef),
      n_nulas => scalar(grep { $_->{tipo} eq 'nula' } @r),
      redes => [ map { { codigo_ibge => $_->{codigo_ibge}, municipio => $_->{municipio}, rho => _r2($_->{rho}), tipo => $_->{tipo} } } @r ],
      rede => ($eu ? { rho => _r2($eu->{rho}), tipo => $eu->{tipo},
                       percentil => _r2(scalar(grep { $_ < $eu->{rho} } @v) / @v) } : undef),
      fogem => [ map { { codigo_ibge => $_->{codigo_ibge}, municipio => $_->{municipio}, rho => _r2($_->{rho}) } }
                 grep { ($_->{rho} <=> 0) == -$f->{esperado} && $_->{tipo} ne 'nula' } @sig ],
    };
  }
  return { %$base, calculado => \1, calculado_em => $calc, n_redes => scalar(keys %{ { map { ($_->{codigo_ibge} => 1) } @$rows } }),
           fatores => \@fatores };
}

sub _quantil_lista ($p, @v) {
  my $k = $#v * $p;
  my $f = int $k;
  my $c = $f + ($k > $f ? 1 : 0);
  return $v[$f] + ($v[$c] - $v[$f]) * ($k - $f);
}

1;
