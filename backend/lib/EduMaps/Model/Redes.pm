package EduMaps::Model::Redes;
use Mojo::Base -strict, -signatures;
use utf8;

use EduMaps::BaseAnalise;
use EduMaps::Porte;
use List::Util ();
use EduMaps::Model::IdebDecomposto ();

# #648 (QG-04 da P5): comparar as redes municipais de uma UF, lado a lado.
# Uma linha por rede municipal com folha do SIOPE no ano: a folha inteira
# (escolas, Secretaria e fora da lista do Censo) por aluno da rede municipal,
# a parte da receita do Fundeb (DCA) paga na remuneração pela parcela de 70%,
# o magistério abaixo do piso, o IDEB da rede por etapa (edição mais recente)
# e os avisos de comparação (meses pela metade, ano não comparável). O
# recorte é a UF, com filtro opcional de porte (população).
#
# Folha por aluno = folha inteira declarada ao SIOPE no ano ÷ matrículas da
# rede municipal no Censo mais recente. A folha inclui quem não está em sala
# (Secretaria, apoio) e a parte de educação infantil, que custa mais por
# aluno: é a conta do município, não o custo de uma vaga.

our %ETAPA_IDEB = (anos_iniciais => 'fundamental_i', anos_finais => 'fundamental_ii');

# #650 (QG-05 da P5): a declaração parcial provável. Rede com os meses
# declarados, mas com muito menos gente que o tamanho dela pede (Rosário
# Oeste 2025: 15 do magistério para 1.637 alunos), saía como o menor gasto
# da UF. A medida: alunos da rede municipal (Censo) por profissional do
# magistério pago no ano (toda a folha, analytics.mv_salario_rede). Marca
# acima de 2,5x a mediana das redes da UF com folha no ano; com menos de 10
# redes, acima de 30 (corte fixo).
our $PARCIAL_FATOR = 2.5;
# #663 (QG-11 da P5): a estimativa frágil. #667 (QG-13 da P5): pelo peso,
# o quanto a estimada soma à declarada, acima de 10%; os meses não decidem.
our $FRAGIL_MIN_PESO = 10;
# #675 (QG-17 da P5): o aviso das escolas municipais sem folha a partir desta
# parte das matrículas da rede.
our $SEM_FOLHA_AVISO_PCT = 20;
# #684 (QG-22 da P5): a persistência da entrega menor. As edições anteriores
# do IDEB lidas e o mínimo de edições com nota para dizer "persistente".
our $PERSIST_EDICOES = 3;
our $PERSIST_MIN_EDICOES = 2;
our $PARCIAL_MIN_REDES = 10;
our $PARCIAL_FIXO = 30;
my %CACHE_RAZOES;   # "uf|ano" => [epoch, dados]

sub _mediana (@v) {
  @v = sort { $a <=> $b } @v;
  return undef unless @v;
  return @v % 2 ? $v[$#v / 2] : ($v[@v / 2 - 1] + $v[@v / 2]) / 2;
}

# Alunos por profissional do magistério de cada rede municipal da UF no ano
# e o critério: { redes => { cod6 => { matriculas, magisterio, razao } },
# mediana, limite, n, base => 'uf'|'fixo' }. Cache de 10 min no processo.
sub razoes_uf ($class, $dbh, $uf, $ano) {
  my $k = "$uf|$ano";
  my $c = $CACHE_RAZOES{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my ($censo) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE sg_uf = ?', undef, $uf);
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $censo, $censo, $uf, $ano);
    WITH mat AS (
      SELECT left(e.co_municipio::text, 6) AS cod6, coalesce(sum(m.qt_mat_bas), 0)::int AS matriculas
        FROM clean.censo_escolas e
        LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
       WHERE e.nu_ano_censo = ? AND e.sg_uf = ? AND e.tp_dependencia = 3 AND e.tp_situacao_funcionamento = 1
       GROUP BY 1
    )
    SELECT mat.cod6, mat.matriculas, s.pessoas::int AS magisterio
      FROM mat JOIN analytics.mv_salario_rede s ON s.cod6 = mat.cod6 AND s.ano = ?
     WHERE s.pessoas > 0 AND mat.matriculas > 0
    SQL
  my %redes = map { ($_->{cod6} => { %$_, razao => $_->{matriculas} / $_->{magisterio} }) } @$rows;
  my $n = scalar keys %redes;
  my $med = _mediana(map { $_->{razao} } values %redes);
  my $base = $n >= $PARCIAL_MIN_REDES ? 'uf' : 'fixo';
  my $dados = {
    redes   => \%redes,
    n       => $n,
    mediana => (defined $med ? _num($med, 1) : undef),
    limite  => ($base eq 'uf' ? _num($PARCIAL_FATOR * $med, 1) : $PARCIAL_FIXO),
    base    => $base,
  };
  $CACHE_RAZOES{$k} = [time, $dados];
  return $dados;
}

# A marca de uma rede: undef ou { razao, mediana, limite, base, n }.
sub parcial ($class, $razoes, $cod6) {
  my $r = $razoes->{redes}{$cod6} or return undef;
  return undef unless $r->{razao} > $razoes->{limite};
  return { razao => _num($r->{razao}, 1), matriculas => $r->{matriculas}, magisterio => $r->{magisterio},
           map { ($_ => $razoes->{$_}) } qw(mediana limite base n) };
}

# #664 (QG-12 da P5): a parte do Fundeb a mostrar. A estimada (#618/#658)
# supõe o mês típico da parcela de 70% nos meses estimados, que podem ter
# sido pagos por outra fonte: quando ela passa de 100% e a declarada não,
# volta à declarada e a estimada fica como descartada. Devolve
# (parte, descartada ou undef).
sub fundeb_parte ($class, $estimada, $declarada) {
  return ($declarada, $estimada)
    if defined $estimada && defined $declarada && $estimada > 100 && $declarada <= 100;
  return ($estimada // $declarada, undef);
}

# A nota neutra da parte do Fundeb: 'acima_100', 'abaixo_50' ou undef.
sub fundeb_nota ($class, $parte) {
  return undef unless defined $parte;
  return $parte > 100 ? 'acima_100' : $parte < 50 ? 'abaixo_50' : undef;
}

# #658 (QG-09 da P5): a folha do ano com os meses pela metade (e os que
# faltam inteiros, até o último mês declarado) levados ao mês típico da
# rede: a mediana dos meses completos, sem dezembro (o 13º). A regra da
# parte do Fundeb (#618). Dezembro pela metade sobe só ao mês típico (sem o
# 13º): a estimativa é conservadora. $mes: { mês => valor }; devolve
# (total estimado, [meses estimados]) ou (undef, []) sem mês típico.
sub estimar_ano ($class, $mes, $incompletos) {
  my @m = grep { defined $mes->{$_} } 1 .. 12;
  return (undef, []) unless @m;
  my %est = map { ($_ => 1) } @$incompletos;
  $est{$_} = 1 for grep { !defined $mes->{$_} } 1 .. $m[-1];   # ausentes até o último declarado
  my @tipicos = map { $mes->{$_} } grep { !$est{$_} && $_ != 12 } @m;
  my $md = _mediana(@tipicos);
  my $total = 0; $total += $mes->{$_} for @m;
  return ($total, []) unless %est;
  return (undef, []) unless defined $md;
  $total += List::Util::max(0, $md - ($mes->{$_} // 0)) for keys %est;
  return ($total, [ sort { $a <=> $b } keys %est ]);
}

# #658/#659: a folha de cada mês dos municípios (código de 6 dígitos) no
# ano: { cod6 => { total => { mês => valor }, f70 => { mês => valor } } }.
# A total arredondada por mês: a comparação e o painel somam igual.
sub meses_folha ($class, $dbh, $cod6s, $ano) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', undef, $ano, [ map {"$_"} @$cod6s ]);
    SELECT cod_municipio::text,
           CASE left(mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
             WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8 WHEN 'Set' THEN 9
             WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS m,
           round(sum(salario_total))::float8, coalesce(sum(salario_fundeb_max), 0)::float8
      FROM clean.remuneracao_municipal
     WHERE ano = ? AND cod_municipio::text = ANY(?)
     GROUP BY 1, 2
    SQL
  my %mes;
  for (@$rows) { next unless defined $_->[1]; $mes{ $_->[0] }{total}{ $_->[1] } = $_->[2]; $mes{ $_->[0] }{f70}{ $_->[1] } = $_->[3] }
  return \%mes;
}

# #659 (QG-10 da P5): as matrículas da rede municipal no Censo mais recente
# da UF (escolas municipais em funcionamento), a mesma conta da comparação.
sub matriculas_rede ($class, $dbh, $codigo_ibge) {
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, "$codigo_ibge", "$codigo_ibge");
    WITH uf AS (SELECT max(sg_uf) AS uf FROM clean.censo_escolas WHERE co_municipio::text = ?),
         censo AS (SELECT max(e.nu_ano_censo) AS ano FROM clean.censo_escolas e JOIN uf ON e.sg_uf = uf.uf)
    SELECT (SELECT uf FROM uf) AS uf, coalesce(sum(m.qt_mat_bas), 0)::int AS matriculas
      FROM clean.censo_escolas e
      CROSS JOIN censo
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = censo.ano
     WHERE e.co_municipio::text = ? AND e.nu_ano_censo = censo.ano
       AND e.tp_dependencia = 3 AND e.tp_situacao_funcionamento = 1
    SQL
  return $r // { uf => undef, matriculas => 0 };
}

# #675 (QG-17 da P5): as escolas municipais em funcionamento no Censo mais
# recente da UF sem nenhuma linha na folha do SIOPE no ano, por rede
# (código de 6 dígitos): { cod6 => { escolas, com_folha, matriculas,
# matriculas_sem, pct, aviso, lista => [{ cod_inep, escola, matriculas }] } }.
sub escolas_sem_folha ($class, $dbh, $uf, $ano, $cod6s = undef) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $uf, $uf, $ano, $ano, ($cod6s ? [ map {"$_"} @$cod6s ] : undef) x 2);
    WITH censo AS (SELECT max(nu_ano_censo) AS ano FROM clean.censo_escolas WHERE sg_uf = ?),
         esc AS (
           SELECT left(e.co_municipio::text, 6) AS cod6, e.co_entidade, e.no_entidade, coalesce(m.qt_mat_bas, 0)::int AS mat
             FROM clean.censo_escolas e CROSS JOIN censo
             LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = censo.ano
            WHERE e.sg_uf = ? AND e.nu_ano_censo = censo.ano AND e.tp_dependencia = 3 AND e.tp_situacao_funcionamento = 1),
         fol AS (SELECT DISTINCT cod_municipio::text AS cod6, cod_inep FROM clean.remuneracao_municipal
                  WHERE ano = ? AND cod_inep IS NOT NULL)
    SELECT esc.cod6, esc.co_entidade, esc.no_entidade, esc.mat, (fol.cod_inep IS NOT NULL) AS com_folha
      FROM esc LEFT JOIN fol ON fol.cod6 = esc.cod6 AND fol.cod_inep = esc.co_entidade
     WHERE esc.cod6 IN (SELECT DISTINCT cod_municipio::text FROM clean.remuneracao_municipal WHERE ano = ?)
       AND (?::text[] IS NULL OR esc.cod6 = ANY(?::text[]))
    SQL
  my %r;
  for my $e (@$rows) {
    my $x = $r{ $e->{cod6} } //= { escolas => 0, com_folha => 0, matriculas => 0, matriculas_sem => 0, lista => [] };
    $x->{escolas}++; $x->{matriculas} += $e->{mat};
    if ($e->{com_folha}) { $x->{com_folha}++ }
    else { $x->{matriculas_sem} += $e->{mat}; push @{ $x->{lista} }, { cod_inep => "$e->{co_entidade}", escola => $e->{no_entidade}, matriculas => $e->{mat} } }
  }
  for my $x (values %r) {
    $x->{pct} = $x->{matriculas} ? _num(100 * $x->{matriculas_sem} / $x->{matriculas}, 1) : 0;
    $x->{aviso} = $x->{pct} >= $SEM_FOLHA_AVISO_PCT ? \1 : \0;
    $x->{aviso_pct} = $SEM_FOLHA_AVISO_PCT;
    @{ $x->{lista} } = sort { $b->{matriculas} <=> $a->{matriculas} } @{ $x->{lista} };
  }
  return \%r;
}

# #659: a folha por aluno da rede inteira num ano, a mesma da comparação:
# a folha declarada ao SIOPE (escolas, Secretaria e fora da lista) e a
# estimada (#658) sobre as matrículas da rede municipal. $incompletos: os
# meses pela metade (meses_incompletos). undef sem folha ou sem matrícula.
sub folha_por_aluno_rede ($class, $dbh, $codigo_ibge, $ano, $incompletos = []) {
  my $cod6 = substr("$codigo_ibge", 0, 6);
  my $mes = $class->meses_folha($dbh, [$cod6], $ano)->{$cod6} or return undef;
  my $mat = $class->matriculas_rede($dbh, $codigo_ibge);
  return undef unless $mat->{matriculas};
  my $decl = 0; $decl += $_ for values %{ $mes->{total} };
  return undef unless $decl > 0;
  my ($est, $meses) = $class->estimar_ano($mes->{total}, $incompletos);
  $est //= $decl;
  my $peso = $class->peso_estimativa($est, $decl);   # #667
  return {
    uf => $mat->{uf}, ano => 0 + $ano, matriculas => $mat->{matriculas},
    folha_total => _num($decl), folha_total_estimada => _num($est),
    folha_por_aluno => _num($est / $mat->{matriculas}),
    folha_por_aluno_declarada => _num($decl / $mat->{matriculas}),
    meses_estimados => $meses,
    peso_estimativa => $peso,   # #667
    estimativa_fragil => $class->estimativa_fragil($peso),
    fragil_min_peso => $FRAGIL_MIN_PESO,
  };
}

# #654: o quantil p (0 a 1) por interpolação linear, como no front.
sub _quantil ($p, @v) {
  @v = sort { $a <=> $b } @v;
  return undef unless @v;
  my $k = (@v - 1) * $p;
  my $f = int $k;
  my $c = $f + 1 > $#v ? $#v : $f + 1;
  return $v[$f] + ($v[$c] - $v[$f]) * ($k - $f);
}

# #654 (QG-07 da P5): "gasta mais e entrega menos que as semelhantes": a
# folha por aluno acima do 3º quartil das redes do mesmo porte na UF e o
# IDEB da etapa abaixo do 1º quartil delas; só em porte com 5 redes ou mais
# (sem as de declaração parcial).
our $GASTA_MIN_REDES = 5;

# #667: o peso da estimativa em % da declarada (uma casa) e a marca.
sub peso_estimativa ($class, $estimada, $declarada) {
  return undef unless defined $estimada && $declarada && $declarada > 0;
  my $p = _num(100 * ($estimada - $declarada) / $declarada, 1);
  return $p < 0 ? 0 : $p;
}

sub estimativa_fragil ($class, $peso) { defined $peso && $peso > $FRAGIL_MIN_PESO ? \1 : \0 }

sub _num ($v, $casas = 0) { defined $v ? 0 + sprintf("%.${casas}f", $v) : undef }

# #651: a UF inteira no ano (todas as redes, sem o filtro de porte), com
# cache de 10 min no processo: MT inteira leva ~4 s.
my %CACHE_UF;   # "uf|ano pedido" => [epoch, dados]

# As redes municipais da UF (escolas municipais em funcionamento no Censo
# mais recente da UF), com as matrículas, a população e o porte.
# (censo, [ {codigo_ibge, municipio, escolas, matriculas, populacao, porte} ])
sub redes_municipais_uf ($class, $dbh, $uf) {
  my ($censo) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE sg_uf = ?', undef, $uf);
  my $porte_case = EduMaps::Porte->case_sql('pm.populacao_estimada');
  my $redes = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $censo, $censo, $uf);
    SELECT e.co_municipio::text AS codigo_ibge, max(e.no_municipio) AS municipio,
           count(*)::int AS escolas, coalesce(sum(m.qt_mat_bas), 0)::int AS matriculas,
           max(pm.populacao_estimada)::int AS populacao, max($porte_case) AS porte
      FROM clean.censo_escolas e
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
      LEFT JOIN clean.populacao_municipal pm ON pm.codigo_ibge::text = e.co_municipio::text
     WHERE e.nu_ano_censo = ? AND e.sg_uf = ? AND e.tp_dependencia = 3 AND e.tp_situacao_funcionamento = 1
     GROUP BY 1
    SQL
  return ($censo, $redes);
}

# #723 (épico #712): o repasse federal por aluno das redes municipais da UF.
# A CGU (clean.transferencia_educ) só tem dinheiro da União; o programa
# 'FUNDEB' é a complementação da União (ação 00SB). Por aluno: o total do ano
# (o snapshot mais recente de cada período) dividido pelas matrículas da rede
# municipal no Censo. A mediana por porte é da UF inteira (redes com repasse
# e matrícula). Ano: o pedido, se houver dado; senão o último ano completo
# (anterior ao corrente) com dado; senão o mais recente.
# A marca da Amazônia Legal vem de clean.amazonia_legal (lista do IBGE).
my %CACHE_REPASSE;
our $REPASSE_MIN_REDES = 3;   # a comparação com a mediana do porte só com 3 redes ou mais (com 1, a rede se compara consigo)
sub repasse_federal ($class, $dbh, $uf, $ano_pedido = undef) {
  my $k = join '|', $uf, $ano_pedido // '';
  my $c = $CACHE_REPASSE{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my ($censo, $redes) = $class->redes_municipais_uf($dbh, $uf);
  my @cods = map { $_->{codigo_ibge} } @$redes;
  my $anos = @cods ? $dbh->selectcol_arrayref(<<~'SQL', undef, \@cods) : [];
    SELECT DISTINCT extract(year FROM data_inicio)::int FROM clean.transferencia_educ
     WHERE codigo_ibge = ANY(?) ORDER BY 1 DESC
    SQL
  my $corrente = (localtime)[5] + 1900;
  my ($pedido) = defined $ano_pedido ? grep { $_ == $ano_pedido } @$anos : ();
  my ($completo) = grep { $_ < $corrente } @$anos;
  my $ano = $pedido // $completo // $anos->[0];
  my %v = defined $ano ? map { ($_->{codigo_ibge} => $_) } @{ $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@cods, $ano) } : ();
    WITH ult AS (
      SELECT DISTINCT ON (codigo_ibge, programa, data_inicio, data_fim) codigo_ibge, programa, valor_transferido
        FROM clean.transferencia_educ
       WHERE codigo_ibge = ANY(?) AND extract(year FROM data_inicio) = ?
       ORDER BY codigo_ibge, programa, data_inicio, data_fim, dt_snapshot DESC
    )
    SELECT codigo_ibge, sum(valor_transferido)::float8 AS total,
           sum(valor_transferido) FILTER (WHERE programa = 'FUNDEB')::float8 AS complementacao
      FROM ult GROUP BY 1
    SQL
  my %amz = map { ($_ => 1) } @{ $dbh->selectcol_arrayref('SELECT codigo_ibge FROM clean.amazonia_legal') // [] };
  my ($edicao) = eval { $dbh->selectrow_array('SELECT max(edicao) FROM clean.amazonia_legal') };
  my @linhas;
  for my $r (@$redes) {
    my $x = $v{ $r->{codigo_ibge} };
    my $mat = $r->{matriculas};
    push @linhas, {
      codigo_ibge => $r->{codigo_ibge}, municipio => $r->{municipio}, porte => $r->{porte}, matriculas => $mat,
      amazonia_legal => ($amz{ $r->{codigo_ibge} } ? \1 : \0),
      repasse_total => ($x ? _num($x->{total}, 2) : undef),
      repasse_por_aluno => ($x && $mat ? _num($x->{total} / $mat) : undef),
      complementacao_fundeb_por_aluno => ($x && $mat ? _num(($x->{complementacao} // 0) / $mat) : undef),
    };
  }
  my (%tot, %comp);
  for my $l (grep { defined $_->{porte} && defined $_->{repasse_por_aluno} } @linhas) {
    push @{ $tot{ $l->{porte} } }, $l->{repasse_por_aluno};
    push @{ $comp{ $l->{porte} } }, $l->{complementacao_fundeb_por_aluno};
  }
  my %med = map { ($_ => { n => scalar @{ $tot{$_} }, repasse_por_aluno => _num(_mediana(@{ $tot{$_} })),
                           complementacao_fundeb_por_aluno => _num(_mediana(@{ $comp{$_} })) }) } keys %tot;
  for my $l (@linhas) {
    my $m = defined $l->{porte} ? $med{ $l->{porte} } : undef;
    $l->{repasse_vs_mediana_porte} = ($m && $m->{n} >= $REPASSE_MIN_REDES && $m->{repasse_por_aluno} && defined $l->{repasse_por_aluno})
      ? _num(100 * ($l->{repasse_por_aluno} / $m->{repasse_por_aluno} - 1), 1) : undef;
  }
  # #747 (DM-05): dentro × fora da Amazônia Legal, por porte: a mediana do
  # repasse total e da complementação por aluno de cada lado (só quando a
  # UF tem redes com repasse dos dois lados; lado com menos de
  # $REPASSE_MIN_REDES redes: "poucas redes", sem mediana).
  my %lado;
  for my $l (grep { defined $_->{porte} && defined $_->{repasse_por_aluno} } @linhas) {
    push @{ $lado{ $l->{porte} }{ ${ $l->{amazonia_legal} } ? 'dentro' : 'fora' } }, $l;
  }
  my $ambos = (grep { $_->{dentro} } values %lado) && (grep { $_->{fora} } values %lado);
  my @amz;
  if ($ambos) {
    my @ordem = map { $_->{id} } @{ EduMaps::Porte->lista };
    for my $porte (grep { $lado{$_} } @ordem) {   # na ordem do tamanho, não alfabética
      my %p = (porte => $porte);
      for my $lado (qw(dentro fora)) {
        my @b = @{ $lado{$porte}{$lado} // [] };
        $p{$lado} = { n => scalar @b,
          repasse_por_aluno => (@b >= $REPASSE_MIN_REDES ? _num(_mediana(map { $_->{repasse_por_aluno} } @b)) : undef),
          complementacao_fundeb_por_aluno => (@b >= $REPASSE_MIN_REDES ? _num(_mediana(map { $_->{complementacao_fundeb_por_aluno} } @b)) : undef) };
      }
      push @amz, \%p;
    }
  }
  # #772 (DR-03): os programas sem registro num ano, rede a rede (a regra de
  # ProgramasEducacao->lacunas), com o rótulo e o município
  require EduMaps::Model::ProgramasEducacao;
  my @lacunas;
  if (@cods) {
    my $pa = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@cods);
      SELECT DISTINCT codigo_ibge, programa, extract(year FROM data_inicio)::int AS ano
        FROM clean.transferencia_educ WHERE codigo_ibge = ANY(?)
      SQL
    my (%por, %nome);
    push @{ $por{ $_->{codigo_ibge} } }, $_ for @$pa;
    $nome{ $_->{codigo_ibge} } = $_->{municipio} for @$redes;
    for my $c (sort { $nome{$a} cmp $nome{$b} } keys %por) {
      push @lacunas, map { +{ codigo_ibge => $c, municipio => $nome{$c}, %$_ } }
        @{ EduMaps::Model::ProgramasEducacao->lacunas($por{$c}, $anos) };
    }
    EduMaps::Model::ProgramasEducacao->rotular($dbh, \@lacunas);
  }
  my $dados = {
    lacunas => \@lacunas, texto_lacuna => $EduMaps::Model::ProgramasEducacao::TEXTO_LACUNA,
    amazonia_por_porte => \@amz,
    denominador => 'Matrículas da rede municipal no Censo Escolar (escolas municipais em funcionamento), sem as creches e pré-escolas conveniadas; a complementação do Fundeb é distribuída pelas matrículas ponderadas do Fundeb, que as incluem.',
    ano => (defined $ano ? 0 + $ano : undef), anos => [ map { 0 + $_ } @$anos ], ano_censo => (defined $censo ? 0 + $censo : undef),
    redes => \@linhas, medianas_porte => \%med, min_redes_mediana => $REPASSE_MIN_REDES, amazonia_legal_edicao => (defined $edicao ? 0 + $edicao : undef),
    fonte => 'CGU, Portal da Transparência: transferências da União ao município (função Educação); matrículas da rede municipal no Censo Escolar; Amazônia Legal: lista do IBGE',
  };
  $CACHE_REPASSE{$k} = [ time, $dados ];
  return $dados;
}

# O IDEB da rede na edição mais recente de cada etapa na UF. Devolve
# ({ cod => { etapa => { ideb, escolas, origem } } }, { etapa => edição }).
# Também o mapa da UF (#825); com a rede estadual (#826), as escolas
# estaduais do município, com o ensino médio.
#
# #915 (IB-01): o IDEB é o OFICIAL da rede, o que o INEP divulga por
# município (clean.ideb_redes, origem 'inep'), calculado com os alunos da
# rede. A média simples das escolas difere dele em 0,3 ponto ou mais em
# 1.067 redes municipais (anos iniciais, 2025) e só entra onde o INEP não
# divulga a rede (origem 'media_escolas'). "escolas" é sempre o número de
# escolas da rede com IDEB na edição. #916: "anterior" ({ ano, ideb, origem })
# e "variacao" (pontos; undef se as origens diferem) desde a edição anterior.
# #929: "partes" ({ nota, rendimento, mais, nota_caiu, n, p }) quando as duas
# edições são oficiais e o INEP divulga N e P nas duas.
my %IDEB_REDE = (municipal => 'municipal%', estadual => 'estadual%');
sub ideb_redes ($class, $dbh, $uf, $rede = 'municipal') {
  $IDEB_REDE{$rede} or die "rede inválida: $rede";
  my %etapas = (%ETAPA_IDEB, ($rede eq 'estadual' ? (medio => 'ensino_medio') : ()));
  my (%ideb, %edicao);
  for my $etapa (sort keys %etapas) {
    my ($ed) = $dbh->selectrow_array(
      'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND ideb_observado IS NOT NULL',
      undef, $etapas{$etapa}, $uf);
    next unless $ed;
    $edicao{$etapa} = 0 + $ed;
    my $v = $class->ideb_rede_edicao($dbh, $uf, $etapas{$etapa}, $ed, $rede);
    $ideb{$_}{$etapa} = $v->{$_} for keys %$v;

    # #916 (IB-02): a variação desde a edição anterior da UF, em pontos. Só
    # com a MESMA origem nas duas edições (o oficial com o oficial, ou a
    # média com a média): misturar as duas contas inventaria variação.
    my ($ant) = $dbh->selectrow_array(
      'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND ano < ? AND ideb_observado IS NOT NULL',
      undef, $etapas{$etapa}, $uf, $ed);
    next unless $ant;
    my $va = $class->ideb_rede_edicao($dbh, $uf, $etapas{$etapa}, $ant, $rede);
    my ($np1, $np0) = map { $class->_np_oficial($dbh, $uf, $etapas{$etapa}, $_, $rede) } $ed, $ant;
    for my $c (keys %$v) {
      my ($x, $y) = ($v->{$c}, $va->{$c});
      next unless $y && defined $y->{ideb} && defined $x->{ideb};
      $x->{anterior} = { ano => 0 + $ant, ideb => $y->{ideb}, origem => $y->{origem} };
      my $d = $x->{origem} eq $y->{origem} ? _num($x->{ideb} - $y->{ideb}, 1) : undef;
      $x->{variacao} = defined $d && $d == 0 ? 0 : $d;   # sem "-0"
      # #929 (CR-02): de onde veio a variação, com N e P oficiais das duas
      # edições: ΔIDEB = ΔN·(P0+P1)/2 + ΔP·(N0+N1)/2 (a conta exata do
      # produto, sobre o N × P sem o arredondamento do IDEB publicado).
      next unless defined $x->{variacao} && $x->{origem} eq 'inep' && $np1->{$c} && $np0->{$c};
      my ($n1, $p1, $n0, $p0) = (@{ $np1->{$c} }, @{ $np0->{$c} });
      my $k = EduMaps::Model::IdebDecomposto->contribuicoes($n0, $p0, $n1, $p1);
      my ($kn, $kp) = map { my $z = _num($_, 2); $z == 0 ? 0 : $z } @$k{qw(nota rendimento)};
      $x->{partes} = { nota => $kn, rendimento => $kp, mais => (abs($k->{nota}) >= abs($k->{rendimento}) ? 'nota' : 'rendimento'),
                       nota_caiu => ($n1 < $n0 ? \1 : \0), n => [ 0 + $n0, 0 + $n1 ], p => [ 0 + $p0, 0 + $p1 ] };
    }
  }
  return (\%ideb, \%edicao);
}

# #929: N e P oficiais de cada rede da UF numa edição e etapa
# ({ cod => [n, p] }), só onde o INEP divulga os dois.
sub _np_oficial ($class, $dbh, $uf, $etapa_db, $ano, $rede) {
  return { map { ($_->[0] => [ $_->[1], $_->[2] ]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, $etapa_db, $ano, $uf, $rede) } };
    SELECT codigo_ibge::text, nota_media::float, indicador_rendimento::float
      FROM clean.ideb_redes
     WHERE etapa = ? AND ano = ? AND sg_uf = ? AND rede = ?
       AND nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL AND ideb_observado IS NOT NULL
    SQL
}

# #915: o IDEB de cada rede da UF numa edição e etapa: o oficial do INEP e,
# onde ele não existe, a média das escolas. { cod => { ideb, escolas, origem } }.
sub ideb_rede_edicao ($class, $dbh, $uf, $etapa_db, $ano, $rede = 'municipal') {
  my $filtro = $IDEB_REDE{$rede} or die "rede inválida: $rede";
  my %media = map { ($_->[0] => [ $_->[1], $_->[2] ]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, $etapa_db, $ano, $uf, $filtro) };
    SELECT co_municipio::text, avg(ideb_observado)::float, count(*)::int
      FROM clean.ideb_notas_escolas
     WHERE etapa = ? AND ano = ? AND sg_uf = ? AND rede ILIKE ? AND ideb_observado IS NOT NULL
     GROUP BY 1
    SQL
  my %oficial = map { ($_->[0] => $_->[1]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, $etapa_db, $ano, $uf, $rede) };
    SELECT codigo_ibge::text, ideb_observado::float
      FROM clean.ideb_redes
     WHERE etapa = ? AND ano = ? AND sg_uf = ? AND rede = ? AND ideb_observado IS NOT NULL
    SQL
  my %v;
  for my $c (keys %{ { %media, %oficial } }) {
    my $esc = $media{$c} ? $media{$c}[1] : 0;
    $v{$c} = defined $oficial{$c}
      ? { ideb => _num($oficial{$c}, 1), escolas => $esc, origem => 'inep' }
      : { ideb => _num($media{$c}[0], 1), escolas => $esc, origem => 'media_escolas' };
  }
  return \%v;
}

sub _uf ($class, $dbh, $uf, $ano_pedido) {
  my $k = join '|', $uf, $ano_pedido // '';
  my $c = $CACHE_UF{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my $cob = EduMaps::BaseAnalise->cobertura_siope($dbh, $uf);
  my %anos;
  for my $m (@$cob) { $anos{ $_->{ano} } = 1 for grep { $_->{escolas} > 0 || $_->{meses} } @{ $m->{anos} } }
  my @anos = sort { $b <=> $a } map { 0 + $_ } keys %anos;
  my $ano = $ano_pedido // EduMaps::BaseAnalise->siope_padrao_uf($cob) // $anos[0];

  my ($censo, $redes) = $class->redes_municipais_uf($dbh, $uf);
  my %rede = map { ($_->{codigo_ibge} => $_) } @$redes;

  # #677 (QG-18 da P5): o INSE da rede, a média do INSE das escolas
  # municipais (a edição mais recente de cada uma) ponderada pelas
  # matrículas, só nas escolas com INSE; com a cobertura.
  my %inse = map { ($_->{codigo_ibge} => $_) } @{ $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $censo, $censo, $uf) };
    WITH i AS (SELECT DISTINCT ON (id_escola) id_escola, media_inse
                 FROM clean.inse WHERE media_inse IS NOT NULL ORDER BY id_escola, nu_ano_saeb DESC)
    SELECT e.co_municipio::text AS codigo_ibge, count(*)::int AS escolas, count(i.media_inse)::int AS escolas_com,
           (sum(i.media_inse * coalesce(m.qt_mat_bas, 0)) / nullif(sum(coalesce(m.qt_mat_bas, 0)) FILTER (WHERE i.media_inse IS NOT NULL), 0))::float AS media
      FROM clean.censo_escolas e
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
      LEFT JOIN i ON i.id_escola = e.co_entidade
     WHERE e.nu_ano_censo = ? AND e.sg_uf = ? AND e.tp_dependencia = 3 AND e.tp_situacao_funcionamento = 1
     GROUP BY 1
    SQL

  my $fech = EduMaps::BaseAnalise->fechamento_folha($dbh, $uf, $censo);

  # A receita do Fundeb do DCA no mesmo ano (último snapshot de cada linha).
  my %receita = map { ($_->[0] => $_->[1]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, $ano, [ map { substr($_, 0, 6) } keys %rede ]) };
    SELECT left(codigo_ibge, 6), sum(valor)::float
      FROM (SELECT DISTINCT ON (codigo_ibge, coluna_receita) codigo_ibge, valor
              FROM clean.siconfi_receita
             WHERE tipo_receita = 'fundeb' AND classificacao = 'realizada' AND exercicio = ?
               AND left(codigo_ibge, 6) = ANY(?)
             ORDER BY codigo_ibge, coluna_receita, dt_snapshot DESC) r
     GROUP BY 1
    SQL

  my ($ideb_r, $edicao_r) = $class->ideb_redes($dbh, $uf);
  my %ideb = %$ideb_r;
  my %edicao = %$edicao_r;

  my ($manifesto) = eval { $dbh->selectrow_array(
    q{SELECT raw_manifest::text FROM clean.import_metadata WHERE table_name = 'clean.remuneracao_municipal'}) };
  my (%carga, %sha);
  for my $e (@{ (eval { Mojo::JSON::decode_json($manifesto // '[]') }) // [] }) {
    next unless ref $e eq 'HASH' && $e->{cod_municipio} && $e->{ano};
    $carga{"$e->{cod_municipio}|$e->{ano}"} = substr($e->{baixado_em}, 0, 10) if $e->{baixado_em};
    $sha{"$e->{cod_municipio}|$e->{ano}"} = $e->{sha256} if $e->{sha256};   # #663
  }

  # #658: a folha de cada mês por rede (a total e a da parcela de 70%)
  my %mes = defined $ano ? %{ $class->meses_folha($dbh, [ map { substr($_, 0, 6) } keys %rede ], $ano) } : ();

  my $razoes = defined $ano ? $class->razoes_uf($dbh, $uf, $ano) : { redes => {} };
  my $sem_folha = defined $ano ? $class->escolas_sem_folha($dbh, $uf, $ano) : {};   # #675
  my (@linhas, %com_folha);
  for my $m (@$cob) {
    my $r = $rede{ $m->{codigo_ibge} } or next;
    my ($y) = grep { $_->{ano} == $ano } @{ $m->{anos} } or next;
    my $cod6 = substr($m->{codigo_ibge}, 0, 6);
    my $f = $fech->{"$cod6|$ano"} or next;
    next unless $f->{total} > 0;
    $com_folha{ $m->{codigo_ibge} } = 1;
    my $s = $y->{salario_magisterio} // {};
    my $rec = $receita{$cod6};
    my $f70 = $f->{por_fonte}{fundeb_70};
    my @inc = map { $_->{mes} } @{ $y->{incompletos} // [] };
    my $comp = $s->{comparacao_ano_anterior};
    my $parte = $rec && $rec > 0 ? _num(100 * $f70 / $rec, 1) : undef;
    # #658: a estimada (os meses pela metade e os ausentes no mês típico)
    my ($tot_est, $est) = $class->estimar_ano($mes{$cod6}{total} // {}, \@inc);
    my ($f70_est) = $class->estimar_ano($mes{$cod6}{f70} // {}, \@inc);
    # #659: a declarada pela soma dos meses (a mesma do painel da rede)
    my $decl = 0; $decl += $_ for values %{ $mes{$cod6}{total} // {} };
    $decl ||= $f->{total};
    $tot_est //= $decl;
    $f70_est //= $f70;
    my $parte_est = $rec && $rec > 0 ? _num(100 * $f70_est / $rec, 1) : undef;
    my ($parte_mostra, $parte_desc) = $class->fundeb_parte($parte_est, $parte);   # #664
    push @linhas, {
      codigo_ibge    => $m->{codigo_ibge},
      municipio      => $m->{municipio},
      populacao      => $r->{populacao},
      porte          => $r->{porte},
      escolas        => $r->{escolas},
      matriculas     => $r->{matriculas},
      meses          => $y->{meses},
      meses_incompletos => \@inc,
      folha_total    => _num($f->{total}),
      parte_secretaria => ($f->{total} ? _num(100 * $f->{secretaria} / $f->{total}, 1) : undef),
      # #658: folha_por_aluno é a estimada (medianas, quartis, marca, gráfico); a declarada ao lado
      folha_total_estimada => _num($tot_est),
      folha_por_aluno => ($r->{matriculas} ? _num($tot_est / $r->{matriculas}) : undef),
      folha_por_aluno_declarada => ($r->{matriculas} ? _num($decl / $r->{matriculas}) : undef),
      meses_estimados => $est,
      fundeb_receita => _num($rec, 2),
      fundeb_parte_70 => $parte_mostra,   # #658: a estimada; #664: a declarada se a estimada passa de 100%
      fundeb_parte_70_declarada => $parte,
      fundeb_estimada_descartada => $parte_desc,
      fundeb_nota    => ($parte_desc ? 'estimativa_acima_100' : $class->fundeb_nota($parte_mostra)),   # #650/#664
      declaracao_parcial => $class->parcial($razoes, $cod6),   # #650
      magisterio     => $s->{pessoas},
      abaixo_piso    => $s->{abaixo_piso},
      abaixo_piso_pct => $s->{abaixo_piso_pct},   # #655
      piso_base      => $s->{piso_base},
      ideb           => { map { ($_ => $ideb{ $m->{codigo_ibge} }{$_}) } sort keys %ETAPA_IDEB },
      comparavel_ano_anterior => ($comp ? (${ $comp->{comparavel} } ? \1 : \0) : undef),
      data_carga     => $carga{"$cod6|$ano"},
      sha256_planilha => $sha{"$cod6|$ano"},   # #663
      inse           => do { my $x = $inse{ $m->{codigo_ibge} };   # #677
        $x ? { media => _num($x->{media}, 2), escolas_com => $x->{escolas_com}, escolas => $x->{escolas} } : undef },
      peso_estimativa => $class->peso_estimativa($tot_est, $decl),   # #667
      estimativa_fragil => $class->estimativa_fragil($class->peso_estimativa($tot_est, $decl)),   # #663/#667
      escolas_sem_folha => do { my $x = $sem_folha->{$cod6};   # #675
        $x ? { n => $x->{escolas} - $x->{com_folha}, escolas => $x->{escolas}, matriculas => $x->{matriculas_sem}, pct => $x->{pct}, aviso => $x->{aviso} } : undef },
    };
  }
  @linhas = sort { ($b->{folha_por_aluno} // -1) <=> ($a->{folha_por_aluno} // -1) } @linhas;

  # #651 (QG-06 da P5): a folha por aluno de cada rede contra a mediana das
  # redes do mesmo porte na UF (sem as de declaração parcial provável).
  my %por_porte;
  push @{ $por_porte{ $_->{porte} } }, $_->{folha_por_aluno}
    for grep { defined $_->{porte} && defined $_->{folha_por_aluno} && !$_->{declaracao_parcial} } @linhas;
  my %med_porte = map { ($_ => _mediana(@{ $por_porte{$_} })) } keys %por_porte;
  for my $l (@linhas) {
    my $md = defined $l->{porte} ? $med_porte{ $l->{porte} } : undef;
    next unless $md && defined $l->{folha_por_aluno};
    $l->{mediana_porte} = _num($md);
    $l->{redes_porte} = scalar @{ $por_porte{ $l->{porte} } };
    $l->{vs_mediana_porte} = $l->{declaracao_parcial} ? undef : _num(100 * ($l->{folha_por_aluno} / $md - 1), 1);
  }

  # #654: os quartis de cada porte (folha e IDEB por etapa) e a marca
  my %quartis;
  for my $porte (keys %por_porte) {
    my @base = grep { ($_->{porte} // '') eq $porte && defined $_->{folha_por_aluno} && !$_->{declaracao_parcial} } @linhas;
    my $q = sub (@v) { +{ n => scalar @v, p25 => _num(_quantil(0.25, @v), 2), med => _num(_quantil(0.5, @v), 2), p75 => _num(_quantil(0.75, @v), 2) } };
    $quartis{$porte} = {
      folha => $q->(map { $_->{folha_por_aluno} } @base),
      folha_declarada => $q->(map { $_->{folha_por_aluno_declarada} // $_->{folha_por_aluno} } @base),   # #663
      ideb  => { map { my $e = $_; ($e => $q->(grep { defined } map { $_->{ideb}{$e} ? $_->{ideb}{$e}{ideb} : undef } @base)) } sort keys %ETAPA_IDEB },
    };
  }
  for my $l (@linhas) {
    my $qp = defined $l->{porte} ? $quartis{ $l->{porte} } : undef;
    for my $e (sort keys %ETAPA_IDEB) {
      my $i = $l->{ideb}{$e} ? $l->{ideb}{$e}{ideb} : undef;
      my $qi = $qp ? $qp->{ideb}{$e} : undef;
      $l->{ideb_vs_mediana_porte}{$e} = (defined $i && $qi && $qi->{n} && !$l->{declaracao_parcial})
        ? _num($i - $qi->{med}, 1) : undef;
      $l->{gasta_mais_entrega_menos}{$e} = (defined $i && $qi && !$l->{declaracao_parcial} && defined $l->{folha_por_aluno}
          && $qp->{folha}{n} >= $GASTA_MIN_REDES && $qi->{n} >= $GASTA_MIN_REDES
          && $l->{folha_por_aluno} > $qp->{folha}{p75} && $i < $qi->{p25}) ? \1 : \0;
      # #663: a mesma marca com a folha declarada (a seleção depende da estimada?)
      my $fd = $l->{folha_por_aluno_declarada} // $l->{folha_por_aluno};
      $l->{gasta_mais_entrega_menos_declarada}{$e} = (defined $i && $qi && !$l->{declaracao_parcial} && defined $fd
          && $qp->{folha_declarada}{n} >= $GASTA_MIN_REDES && $qi->{n} >= $GASTA_MIN_REDES
          && $fd > $qp->{folha_declarada}{p75} && $i < $qi->{p25}) ? \1 : \0;
    }
  }

  # #677: o 1º quartil do INSE das redes com folha e INSE, e a marca
  my @iv = grep { defined } map { $_->{inse} && $_->{inse}{media} } @linhas;
  my $inse_q = { n => scalar @iv, p25 => _num(_quantil(0.25, @iv), 2), med => _num(_quantil(0.5, @iv), 2) };
  for my $l (@linhas) {
    next unless $l->{inse} && defined $l->{inse}{media};
    $l->{inse}{baixo} = defined $inse_q->{p25} && $l->{inse}{media} <= $inse_q->{p25} ? \1 : \0;
  }

  # #679 (QG-19 da P5): a mesma marca entre as redes do mesmo porte e da
  # mesma metade do INSE da UF (até a mediana ou acima); leitura de
  # sensibilidade, a regra principal não muda. undef: sem INSE, declaração
  # parcial, sem IDEB na etapa ou grupo com menos de 5 redes.
  my $metade = sub ($l) {
    return undef unless defined $inse_q->{med} && $l->{inse} && defined $l->{inse}{media};
    return $l->{inse}{media} <= $inse_q->{med} ? 'ate_mediana' : 'acima';
  };
  my %grupo;
  for my $l (@linhas) {
    my $m = $metade->($l);
    next unless defined $m && defined $l->{porte} && defined $l->{folha_por_aluno} && !$l->{declaracao_parcial};
    push @{ $grupo{"$l->{porte}|$m"} }, $l;
  }
  my %qg = map {
    my @b = @{ $grupo{$_} };
    ($_ => { folha => { n => scalar @b, p75 => _quantil(0.75, map { $_->{folha_por_aluno} } @b) },
             ideb  => { map { my $e = $_; my @v = grep { defined } map { $_->{ideb}{$e} ? $_->{ideb}{$e}{ideb} : undef } @b;
                              ($e => { n => scalar @v, p25 => _quantil(0.25, @v) }) } sort keys %ETAPA_IDEB } })
  } keys %grupo;
  for my $l (@linhas) {
    my $m = $metade->($l);
    my $g = defined $m && defined $l->{porte} && !$l->{declaracao_parcial} ? $qg{"$l->{porte}|$m"} : undef;
    for my $e (sort keys %ETAPA_IDEB) {
      my $i = $l->{ideb}{$e} ? $l->{ideb}{$e}{ideb} : undef;
      $l->{gasta_mais_entrega_menos_inse}{$e} = ($g && defined $i && defined $l->{folha_por_aluno}
          && $g->{folha}{n} >= $GASTA_MIN_REDES && $g->{ideb}{$e}{n} >= $GASTA_MIN_REDES)
        ? (($l->{folha_por_aluno} > $g->{folha}{p75} && $i < $g->{ideb}{$e}{p25}) ? \1 : \0) : undef;
    }
  }

  # #684 (QG-22 da P5): a entrega menor se repete? Para cada etapa, as
  # edições anteriores do IDEB na UF (até 3). Em cada uma, o IDEB da rede
  # (a mesma conta da atual) contra o 1º quartil das mesmas redes do porte
  # que entram nos quartis de hoje (com folha, sem declaração parcial),
  # com o mínimo de 5 redes com nota. Leitura de persistência: a seleção
  # não muda. Persistente: abaixo em todas as edições comparáveis, com 2
  # ou mais; undef com menos de 2.
  my %anteriores;
  for my $e (sort keys %ETAPA_IDEB) {
    next unless $edicao{$e};
    my $eds = $dbh->selectcol_arrayref(<<~'SQL', undef, $ETAPA_IDEB{$e}, $uf, $edicao{$e}, $PERSIST_EDICOES);
      SELECT DISTINCT ano FROM clean.ideb_notas_escolas
       WHERE etapa = ? AND sg_uf = ? AND ano < ? AND ideb_observado IS NOT NULL
       ORDER BY ano DESC LIMIT ?
      SQL
    for my $ed (sort { $a <=> $b } @$eds) {
      push @{ $anteriores{$e} }, 0 + $ed;
      my %v = %{ $class->ideb_rede_edicao($dbh, $uf, $ETAPA_IDEB{$e}, $ed, 'municipal') };   # #915: o oficial
      my %p25;
      for my $porte (keys %por_porte) {
        my @vals = grep { defined } map { $v{ $_->{codigo_ibge} } ? $v{ $_->{codigo_ibge} }{ideb} : undef }
                   grep { ($_->{porte} // '') eq $porte && defined $_->{folha_por_aluno} && !$_->{declaracao_parcial} } @linhas;
        $p25{$porte} = { n => scalar @vals, p25 => _num(_quantil(0.25, @vals), 2) };
      }
      for my $l (@linhas) {
        my $x = $v{ $l->{codigo_ibge} };
        my $q = defined $l->{porte} ? $p25{ $l->{porte} } : undef;
        my $ok = $x && $q && $q->{n} >= $GASTA_MIN_REDES && defined $q->{p25} && !$l->{declaracao_parcial};
        push @{ $l->{ideb_anteriores}{$e} }, {
          ano => 0 + $ed, ideb => ($x ? $x->{ideb} : undef), escolas => ($x ? $x->{escolas} : undef),
          origem => ($x ? $x->{origem} : undef),
          p25 => ($q ? $q->{p25} : undef), n => ($q ? $q->{n} : 0),
          abaixo => ($ok ? ($x->{ideb} < $q->{p25} ? \1 : \0) : undef),
        };
      }
    }
  }
  for my $l (@linhas) {
    for my $e (sort keys %ETAPA_IDEB) {
      my @c = grep { defined $_->{abaixo} } @{ $l->{ideb_anteriores}{$e} // [] };
      $l->{ideb_anteriores}{$e} //= [];
      $l->{entrega_persistente}{$e} = @c >= $PERSIST_MIN_EDICOES ? ((List::Util::all { ${ $_->{abaixo} } } @c) ? \1 : \0) : undef;
    }
  }

  my $dados = {
    anteriores => \%anteriores,
    inse => $inse_q,
    quartis => \%quartis,
    ano => (defined $ano ? 0 + $ano : undef), anos => \@anos, censo => $censo, edicao => \%edicao,
    razoes => $razoes, linhas => \@linhas, redes_mun => [ values %rede ], com_folha => \%com_folha,
  };
  $CACHE_UF{$k} = [time, $dados];
  return $dados;
}

# #790: quantas redes perderam e ganharam alunos (as com a variação) e a
# variação da soma (das redes com a primeira e a última edição).
# #808: o mínimo de alunos da rede inteira (o filtro "pelo menos 1.000" da tela)
our $MIN_ALUNOS_MATRICULAS = 1000;
# #819: "vai perder 15% ou mais das crianças até a última edição já nascida"
our $PERDE_FUTURA_PCT = 15;

sub resumo_matriculas ($class, $redes, $ms) {
  my @com = grep { $_->{variacao} } @$redes;
  my ($de, $ate) = (0, 0);
  for (grep { defined $_->{de} && defined $_->{ate} } @$redes) { $de += $_->{de}; $ate += $_->{ate} }
  my $eds = $ms->{edicoes} // [];
  my ($v) = @$eds ? EduMaps::Model::MatriculasSerie->variacao($de || undef, $ate, $eds->[0], $eds->[-1]) : ();
  # #799 (DU-03): o mesmo por etapa (a soma da UF e quantas perderam/ganharam)
  my %et;
  for my $e (@EduMaps::Model::MatriculasSerie::ETAPAS_REDES) {
    my @x = grep { $_ } map { $_->{etapas} ? $_->{etapas}{$e} : undef } @$redes;
    my @cv = grep { $_->{variacao} } @x;
    my ($d, $a) = (0, 0);
    for (grep { defined $_->{de} && defined $_->{ate} } @x) { $d += $_->{de}; $a += $_->{ate} }
    my ($ve) = @$eds ? EduMaps::Model::MatriculasSerie->variacao($d || undef, $a, $eds->[0], $eds->[-1]) : ();
    $et{$e} = { com_variacao => scalar @cv, perderam => scalar(grep { $_->{variacao}{n} < 0 } @cv),
                ganharam => scalar(grep { $_->{variacao}{n} > 0 } @cv), total => $ve };
    # #808 (DV-02): a geração somada e as redes que perdem além dela (entre as
    # de mil alunos ou mais na rede inteira, a regra do filtro da tela)
    my @g = grep { $_->{geracao} && defined $_->{geracao}{de} && defined $_->{geracao}{ate} } @x;
    next unless @g;
    my ($gd, $ga) = (0, 0);
    for (@g) { $gd += $_->{geracao}{de}; $ga += $_->{geracao}{ate} }
    my ($vg) = EduMaps::Model::MatriculasSerie->variacao($gd || undef, $ga, $eds->[0], $eds->[-1]);
    my @grandes = grep { (($_->{de} // $_->{ate} // 0) >= $MIN_ALUNOS_MATRICULAS) && $_->{etapas} && defined $_->{etapas}{$e}{alem_geracao_pp} } @$redes;
    $et{$e}{geracao} = $vg;
    $et{$e}{alem_geracao} = { redes => scalar @grandes, min_alunos => $MIN_ALUNOS_MATRICULAS,
      pp => $EduMaps::Model::MatriculasSerie::ALEM_GERACAO_PP,
      perdem => scalar(grep { $_->{etapas}{$e}{alem_geracao_pp} < -$EduMaps::Model::MatriculasSerie::ALEM_GERACAO_PP } @grandes) };
    # #819 (DW-02): a geração até a última edição já nascida (a soma da UF) e
    # as redes de mil alunos que perdem $PERDE_FUTURA_PCT% ou mais dela
    my @f = grep { $_->{geracao}{futura} } @g;
    if (@f) {
      my ($fd, $fa) = (0, 0);
      for (@f) { $fd += $_->{geracao}{futura}{de}; $fa += $_->{geracao}{futura}{ate} }
      my $ano = $f[0]{geracao}{futura}{ano};
      my ($vf) = EduMaps::Model::MatriculasSerie->variacao($fd || undef, $fa, $eds->[-1], $ano);
      my @gf = grep { (($_->{de} // $_->{ate} // 0) >= $MIN_ALUNOS_MATRICULAS) && $_->{etapas}{$e}{geracao}
                      && $_->{etapas}{$e}{geracao}{futura} && defined $_->{etapas}{$e}{geracao}{futura}{variacao}{pct} } @$redes;
      $et{$e}{geracao_futura} = $vf;
      $et{$e}{perde_futura} = { redes => scalar @gf, min_alunos => $MIN_ALUNOS_MATRICULAS, pct => $PERDE_FUTURA_PCT, ano => 0 + $ano,
        perdem => scalar(grep { $_->{etapas}{$e}{geracao}{futura}{variacao}{pct} <= -$PERDE_FUTURA_PCT } @gf) };
    }
  }
  return { redes => scalar @$redes, com_variacao => scalar @com,
           perderam => scalar(grep { $_->{variacao}{n} < 0 } @com), ganharam => scalar(grep { $_->{variacao}{n} > 0 } @com),
           total => $v, etapas => \%et };
}

sub comparar ($class, $dbh, %o) {
  my $uf = $o{uf};
  my $d = $class->_uf($dbh, $uf, $o{ano});
  my $no = sub ($x) { !defined $o{porte} || ($x->{porte} // '') eq $o{porte} };
  # #723: o repasse federal por aluno de TODAS as redes da UF (no ano da
  # folha, se houver dado) e a marca da Amazônia Legal também nas da folha
  my $rep = $class->repasse_federal($dbh, $uf, $o{ano_repasse} // $d->{ano});
  # #770 (DR-01): os mínimos legais declarados de TODAS as redes municipais da UF
  require EduMaps::Model::MinimosEducacao;
  my (undef, $redes_uf) = $class->redes_municipais_uf($dbh, $uf);
  my $min = EduMaps::Model::MinimosEducacao->redes($dbh, $redes_uf, $o{ano_minimos});
  # #790 (DT-03): a evolução das matrículas de TODAS as redes municipais da UF
  require EduMaps::Model::MatriculasSerie;
  my $ms = EduMaps::Model::MatriculasSerie->por_municipio($dbh, [ map { $_->{codigo_ibge} } @{ $rep->{redes} } ]);
  my $mat_de = sub ($c) { $ms->{redes}{ 0 + $c } // {} };
  my %amz = map { ($_->{codigo_ibge} => $_->{amazonia_legal}) } @{ $rep->{redes} };
  my %folha = map { ($_->{codigo_ibge} => $_->{folha_por_aluno}) } @{ $d->{linhas} };
  my @linhas = grep { $no->($_) } @{ $d->{linhas} };
  my @no_porte = grep { $no->($_) } @{ $d->{redes_mun} };
  my @sem = sort { $b->{matriculas} <=> $a->{matriculas} || $a->{municipio} cmp $b->{municipio} }
            map { +{ codigo_ibge => $_->{codigo_ibge}, municipio => $_->{municipio}, matriculas => $_->{matriculas} } }
            grep { !$d->{com_folha}{ $_->{codigo_ibge} } } @no_porte;
  my $mat_total = 0; $mat_total += $_->{matriculas} for @no_porte;
  my $mat_com = 0;   $mat_com += $_->{matriculas} for @linhas;
  my $razoes = $d->{razoes};
  my @mat_redes = map { my $m = $mat_de->($_->{codigo_ibge});
    +{ codigo_ibge => $_->{codigo_ibge}, municipio => $_->{municipio}, porte => $_->{porte},
       de => $m->{de_total}, ate => $m->{ate_total}, variacao => $m->{variacao},
       ($m->{variacao} ? () : (variacao_motivo => $m->{variacao_motivo})),
       etapas => $m->{etapas},   # #799
       repasse_por_aluno => $_->{repasse_por_aluno}, folha_por_aluno => $folha{ $_->{codigo_ibge} } } }
    grep { $no->($_) } @{ $rep->{redes} };

  return {
    uf         => $uf,
    ano        => $d->{ano},
    anos       => $d->{anos},
    porte      => $o{porte},
    portes     => EduMaps::Porte->lista,
    ano_censo  => (defined $d->{censo} ? 0 + $d->{censo} : undef),
    ideb_edicao => $d->{edicao},
    cobertura  => {
      redes_municipais => scalar @no_porte,
      com_folha        => scalar @linhas,
      ano_completo     => scalar(grep { $_->{meses} >= 12 && !@{ $_->{meses_incompletos} } } @linhas),
      matriculas       => $mat_total,
      matriculas_com_folha => $mat_com,
    },
    # #650: o critério da declaração parcial provável
    criterio_parcial => { map { ($_ => $razoes->{$_}) } qw(mediana limite base n) },
    # #654: o critério de "gasta mais e entrega menos" e os quartis dos portes mostrados
    criterio_gasta => { min_redes => $GASTA_MIN_REDES, fragil_min_peso => $FRAGIL_MIN_PESO,
      portes => { map { ($_ => $d->{quartis}{$_}) } grep { !defined $o{porte} || $_ eq $o{porte} } keys %{ $d->{quartis} } } },
    # #677 (QG-18 da P5): o INSE das redes da UF (1º quartil e mediana)
    criterio_inse => $d->{inse},
    # #679 (QG-19 da P5): a comparação com INSE parecido (o grupo)
    criterio_inse_parecido => { mediana => $d->{inse}{med}, min_redes => $GASTA_MIN_REDES },
    # #684 (QG-22 da P5): a persistência da entrega menor (as edições anteriores por etapa)
    criterio_persistencia => { edicoes => $d->{anteriores}, min_edicoes => $PERSIST_MIN_EDICOES, min_redes => $GASTA_MIN_REDES },
    redes      => [ map { +{ %$_, amazonia_legal => ($amz{ $_->{codigo_ibge} } // \0),
                                variacao_matriculas => $mat_de->($_->{codigo_ibge})->{variacao} } } @linhas ],   # #790
    sem_folha  => \@sem,
    repasse    => { %$rep, redes => [ map { +{ %$_, folha_por_aluno => $folha{ $_->{codigo_ibge} } } } grep { $no->($_) } @{ $rep->{redes} } ],
                    amazonia_por_porte => [ grep { $no->($_) } @{ $rep->{amazonia_por_porte} } ],
                    # #772: as lacunas das redes do porte mostrado
                    lacunas => do { my %ok = map { ($_->{codigo_ibge} => 1) } grep { $no->($_) } @{ $rep->{redes} };
                                    [ grep { $ok{ $_->{codigo_ibge} } } @{ $rep->{lacunas} } ] } },
    minimos    => { %$min, redes => [ grep { $no->($_) } @{ $min->{redes} } ] },
    matriculas => { %$ms, redes => \@mat_redes, resumo => $class->resumo_matriculas(\@mat_redes, $ms) },   # #790
  };
}

1;
