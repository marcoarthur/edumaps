package EduMaps::Model::MapaUf;
use Mojo::Base -strict, -signatures;
use utf8;

# #825 (GE-01, especialista em análise geoespacial): o mapa da UF. Os
# municípios coloridos por um indicador de demanda, de desempenho ou de
# dinheiro, para o núcleo de avaliação de uma Secretaria Estadual ver o padrão
# regional que a tabela da comparação de redes não mostra.
#
# A classificação é declarada e devolvida com os cortes e o n de cada classe:
#   * as VARIAÇÕES (a geração, a matrícula, o "além da geração") em escala
#     divergente com quebras FIXAS em torno de zero, para que "perde" e
#     "ganha" não dependam da UF;
#   * os NÍVEIS (o IDEB da rede) em quintis da UF;
#   * o PDDE retido pela parte do devido que ficou sem pagamento, e o
#     município sem pendência da prefeitura numa classe própria (não é
#     "sem dado").
# A classe 1 é sempre a crítica: a maior queda, o quintil mais baixo, a maior
# parte retida. A concentração regional conta, por região geográfica
# intermediária do IBGE (2017), os municípios na classe crítica.
#
# #826 (GE-02): a rede é uma dimensão do mapa. A estadual tem o IDEB (com o
# ensino médio, a etapa dela) e a matrícula; a geração, o "além da geração" e
# o PDDE são do município e da prefeitura, e ficam só na rede municipal.

use EduMaps::Model::Redes;
use EduMaps::Model::MatriculasSerie;
use EduMaps::Model::IdebInse;

our $VERSAO = 'mapa-uf-v5';
our @HISTORICO = (
  { versao => 'mapa-uf-v5', data => '2026-12-30', mudou => 'O magistério efetivo da rede municipal, da folha do SIOPE no mês de referência (método efetivos-v1), em classes fixas pela referência do PNE: menos de 30%, de 30% a 50%, de 50% a 70%, de 70% a 90% e 90% ou mais. A rede de vínculo incerto fica sem dado (#1133).' },
  { versao => 'mapa-uf-v4', data => '2026-12-15', mudou => 'O IDEB da rede é o oficial do INEP (divulgado por município e rede), não mais a média das escolas; a média só onde o INEP não divulga a rede, com a marca "média das escolas" (#915).' },
  { versao => 'mapa-uf-v3', data => '2026-12-10', mudou => 'O IDEB da rede contra o esperado pelo INSE (método ideb-inse-uf-v1), nas duas redes: o resíduo em pontos do IDEB, em escala divergente com quebras fixas de −0,6, −0,2, +0,2 e +0,6 (#825).' },
  { versao => 'mapa-uf-v2', data => '2026-12-10', mudou => 'A rede estadual: o IDEB das escolas estaduais (anos iniciais, anos finais e ensino médio) e a matrícula da rede estadual por município, com as mesmas classes e a mesma regra de concentração. A geração, o "além da geração" e o PDDE seguem só na rede municipal (#826).' },
  { versao => 'mapa-uf-v1', data => '2026-12-10', mudou => 'O mapa da UF: as variações em escala divergente com quebras fixas (−15, −5, +5 e +15%; −5, −1, +1 e +5 pp no "além da geração"), o IDEB da rede em quintis da UF, o PDDE retido pela parte do devido sem pagamento (75, 50 e 25%) e o "sem pendência" numa classe própria. A concentração: a região intermediária do IBGE (2017) com a parte dos municípios na classe crítica 1,5 vez a da UF ou mais, com ao menos 3 municípios (#825).' },
);
our $MIN_CONCENTRACAO = 3;      # municípios da região na classe crítica para a frase
our $RAZAO_CONCENTRACAO = 1.5;  # a parte da região contra a da UF
our $MIN_QUINTIS      = 5;    # municípios com dado para haver quintis
our @QUEBRAS_PCT  = (-15, -5, 5, 15);
our @QUEBRAS_PP   = (-5, -1, 1, 5);
our @QUEBRAS_PDDE = (75, 50, 25);
our @QUEBRAS_PNE  = (30, 50, 70, 90);   # #1133: % do magistério efetivo; 90 é a referência do PNE (estratégia 18.1)
our @QUEBRAS_IDEB = (-0.6, -0.2, 0.2, 0.6);   # o resíduo do IDEB contra o INSE, em pontos   # % do devido sem pagamento, da classe 1 à 3

our $FONTE_IDEB = 'IDEB (INEP): o IDEB oficial da rede municipal, divulgado por município, na edição mais recente da UF (a média das escolas municipais só onde o INEP não divulga a rede)';

# As redes do mapa; a municipal é a padrão. `padrao` é o indicador sem pedir.
our @REDES = qw(municipal estadual);
our %REDE = (
  municipal => { tp => 3, rotulo => 'Rede municipal', padrao => 'geracao_futura' },
  estadual  => { tp => 2,     rotulo => 'Rede estadual',  padrao => 'ideb' },
);
our $FONTE_PDDE = 'PDDE Info (FNDE): o devido e o pago às escolas com pendência da prefeitura (pdde-retido-v2)';
our $FONTE_EFETIVOS = 'Folha de pagamento da educação declarada pelo município ao SIOPE (FNDE), no mês de referência (efetivos-v1)';

my @ETAPAS_MAT = qw(total creche pre_escola anos_iniciais anos_finais);
our %ROTULO_ETAPA = (total => 'Todas as etapas', creche => 'Creche', pre_escola => 'Pré-escola',
  anos_iniciais => 'Anos iniciais', anos_finais => 'Anos finais', medio => 'Ensino médio');

# A ordem é a do seletor da tela.
our @INDICADORES = (
  { id => 'geracao_futura', rotulo => 'As crianças da pré-escola até o último ano nascido', escala => 'divergente', unidade => 'pct',
    etapas => ['pre_escola'], fonte => $EduMaps::Model::MatriculasSerie::FONTE_NASCIDOS,
    explica => 'A variação das crianças da idade da pré-escola (4 e 5 anos) da edição mais recente do Censo até o último ano em que elas já nasceram.' },
  { id => 'geracao', rotulo => 'As crianças da idade (a geração)', escala => 'divergente', unidade => 'pct',
    etapas => [qw(creche pre_escola)], fonte => $EduMaps::Model::MatriculasSerie::FONTE_NASCIDOS,
    explica => 'A variação das crianças da idade da etapa entre a primeira e a última edição do Censo da série.' },
  { id => 'matriculas', rotulo => 'A matrícula da rede municipal', escala => 'divergente', unidade => 'pct',
    etapas => [@ETAPAS_MAT], fonte => $EduMaps::Model::MatriculasSerie::FONTE,
    redes => [@REDES], etapas_rede => { estadual => [qw(total anos_iniciais anos_finais medio)] },
    explica => 'A variação da matrícula da rede municipal entre a primeira e a última edição do Censo da série.' },
  { id => 'alem_geracao', rotulo => 'A matrícula além da geração', escala => 'divergente', unidade => 'pp',
    etapas => [qw(creche pre_escola)], fonte => $EduMaps::Model::MatriculasSerie::FONTE,
    explica => 'A variação da matrícula menos a das crianças da idade, em pontos percentuais: abaixo de zero, a rede perdeu mais alunos do que a geração encolheu.' },
  { id => 'ideb', rotulo => 'O IDEB da rede municipal', escala => 'quintis', unidade => 'ideb',
    etapas => [qw(anos_iniciais anos_finais)], fonte => $FONTE_IDEB,
    redes => [@REDES], etapas_rede => { estadual => [qw(anos_iniciais anos_finais medio)] },
    explica => 'O IDEB oficial da rede municipal (o que o INEP divulga por município, calculado com os alunos da rede), em quintis das redes da UF. Onde o INEP não divulga a rede, a média das escolas municipais. É o resultado, sem o ajuste pelo nível socioeconômico dos alunos.' },
  { id => 'ideb_inse', rotulo => 'O IDEB da rede municipal contra o esperado pelo INSE', escala => 'divergente', unidade => 'ideb',
    etapas => [qw(anos_iniciais anos_finais)], fonte => "IDEB e INSE (INEP), na reta das redes da UF ($EduMaps::Model::IdebInse::VERSAO)",
    redes => [@REDES], etapas_rede => { estadual => [qw(anos_iniciais anos_finais medio)] },
    explica => 'Quanto o IDEB oficial da rede municipal (a média das escolas municipais onde o INEP não divulga a rede) está acima ou abaixo do que o nível socioeconômico (INSE) das escolas municipais sugere, em pontos do IDEB, pela reta das redes da UF. Não é efeito da gestão: o INSE é um controle só, e o resíduo mistura a gestão com tudo o que o INSE não mede.' },
  { id => 'pdde_retido', rotulo => 'O PDDE retido sem pagamento', escala => 'pdde', unidade => 'pct',
    etapas => [], fonte => $FONTE_PDDE,
    explica => 'A parte do PDDE devido às escolas com pendência da prefeitura que ficou sem pagamento no exercício. A tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.' },
  # #1133 (rodada MF): os efetivos da folha (D-MF-1 a D-MF-3)
  { id => 'magisterio_efetivo', rotulo => 'O magistério efetivo da rede municipal', escala => 'pne', unidade => 'pct',
    etapas => [], fonte => $FONTE_EFETIVOS,
    explica => 'A parte do magistério da rede municipal com vínculo efetivo na folha que o município declarou ao SIOPE, no mês de referência. A referência da estratégia 18.1 do PNE é de 90%; a classe mostra a distância dela, não diz se a rede cumpre. A folha declarada não é o quadro de pessoal: cedidos e comissionados contam como não efetivos. A rede que declarou a maior parte da folha sem vínculo fica sem dado.' },
);
$_->{redes} //= ['municipal'] for @INDICADORES;
our %INDICADOR = map { ($_->{id} => $_) } @INDICADORES;

sub rede ($class, $r = undef) { defined $r && length $r ? ($REDE{$r} ? $r : undef) : 'municipal' }

# O indicador, na rede: os textos da rede municipal viram os da estadual.
sub indicador ($class, $id, $rede = 'municipal') {
  my $ind = $INDICADOR{ $id // '' } or return undef;
  return $ind if $rede eq 'municipal';
  return { %$ind, map { my $t = $ind->{$_}; ($_ => _na_rede($t, $rede)) } qw(rotulo explica fonte) };
}

sub _na_rede ($t, $rede) {
  return $t if $rede eq 'municipal';
  $t =~ s/rede municipal/rede estadual/g;
  $t =~ s/escolas municipais/escolas estaduais/g;
  $t =~ s/das redes da UF/das redes estaduais nos municípios da UF/g;
  return $t;
}

sub na_rede ($class, $ind, $rede) { scalar grep { $_ eq $rede } @{ $ind->{redes} } }

sub etapas ($class, $ind, $rede = 'municipal') { ($ind->{etapas_rede} // {})->{$rede} // $ind->{etapas} }

# A etapa pedida, a padrão do indicador (a primeira) ou undef se inválida.
sub etapa ($class, $ind, $etapa = undef, $rede = 'municipal') {
  my @e = @{ $class->etapas($ind, $rede) };
  return undef unless @e || !defined $etapa;
  return $e[0] unless defined $etapa && length $etapa;
  return (grep { $_ eq $etapa } @e) ? $etapa : undef;
}

# Os municípios da UF com a região (sem a geometria).
sub municipios ($class, $dbh, $uf) {
  $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $uf);
    SELECT codigo_ibge, municipio, cd_rgint, nm_rgint
      FROM analytics.mv_malha_uf WHERE sigla_uf = ? ORDER BY municipio
    SQL
}

# O GeoJSON dos municípios da UF, em texto (a malha é estática: cache do
# processo). undef se a UF não tem malha.
my %MALHA;
sub malha ($class, $dbh, $uf) {
  return $MALHA{$uf} if exists $MALHA{$uf};
  my ($n, $txt) = $dbh->selectrow_array(<<~'SQL', undef, $uf);
    SELECT count(*),
           '{"type":"FeatureCollection","features":['
           || coalesce(string_agg(json_build_object(
                'type', 'Feature', 'id', codigo_ibge,
                'properties', json_build_object('codigo_ibge', codigo_ibge, 'municipio', municipio, 'regiao', nm_rgint),
                'geometry', geojson::json)::text, ',' ORDER BY codigo_ibge), '')
           || ']}'
      FROM analytics.mv_malha_uf WHERE sigla_uf = ?
    SQL
  return $MALHA{$uf} = $n ? $txt : undef;
}

# ---------------------------------------------------------------- classes

# Escala divergente: as quebras (q1 < q2 < q3 < q4) dão 5 classes; a 1 é a
# queda mais forte. As quebras pertencem à classe de fora (−5 é "queda", +5 é
# "alta").
sub classe_divergente ($class, $v, $q) {
  return undef unless defined $v;
  return 1 if $v <= $q->[0];
  return 2 if $v <= $q->[1];
  return 3 if $v <  $q->[2];
  return 4 if $v <  $q->[3];
  return 5;
}

# Quintis: os cortes dos valores; classe 1 até o 1º corte.
sub cortes_quintis ($class, @v) {
  return undef if @v < $MIN_QUINTIS;
  [ map { 0 + sprintf('%.2f', EduMaps::Model::Redes::_quantil($_, @v)) } (0.2, 0.4, 0.6, 0.8) ];
}

sub classe_quintil ($class, $v, $c) {
  return undef unless defined $v && $c;
  my $k = 1;
  $k++ for grep { $v > $_ } @$c;
  return $k;
}

# PDDE: a parte sem pagamento (%); 5 = sem pendência da prefeitura.
sub classe_pdde ($class, $pct, $tem_pendencia = 1) {
  return 5 unless $tem_pendencia;
  return undef unless defined $pct;
  return 1 if $pct >= $QUEBRAS_PDDE[0];
  return 2 if $pct >= $QUEBRAS_PDDE[1];
  return 3 if $pct >= $QUEBRAS_PDDE[2];
  return 4;
}

# #1133: o magistério efetivo (%), em classes fixas; 1 é a crítica (menos de 30%).
sub classe_pne ($class, $pct) {
  return undef unless defined $pct;
  my $k = 1;
  $k++ for grep { $pct >= $_ } @QUEBRAS_PNE;
  return $k;
}

sub _br ($v, $casas = 0) {
  my $s = sprintf("%.${casas}f", abs $v);
  $s =~ s/\./,/;
  return ($v < 0 ? '−' : '') . $s;
}

# Os textos da legenda, da classe 1 à 5.
sub textos ($class, $escala, $unidade, $cortes = undef) {
  if ($escala eq 'divergente') {
    my ($a, $b) = $unidade eq 'pp' ? (5, 1) : (15, 5);
    return [ '0,6 ponto ou mais abaixo do esperado', 'de 0,2 a 0,6 ponto abaixo', 'entre −0,2 e +0,2 ponto',
             'de 0,2 a 0,6 ponto acima', '0,6 ponto ou mais acima do esperado' ] if $unidade eq 'ideb';
    my $u = $unidade eq 'pp' ? ' pp' : '%';
    return $unidade eq 'pp'
      ? [ "$a$u ou mais abaixo", "de $b$u a $a$u abaixo", "entre −$b$u e +$b$u", "de $b$u a $a$u acima", "$a$u ou mais acima" ]
      : [ "queda de $a$u ou mais", "queda de $b$u a $a$u", "entre −$b$u e +$b$u", "alta de $b$u a $a$u", "alta de $a$u ou mais" ];
  }
  if ($escala eq 'quintis') {
    return [ map { "${_}º quintil" } 1 .. 5 ] unless $cortes;
    my @c = map { _br($_, 1) } @$cortes;
    return [ "1º quintil (até $c[0])", "2º quintil ($c[0] a $c[1])", "3º quintil ($c[1] a $c[2])",
             "4º quintil ($c[2] a $c[3])", "5º quintil (acima de $c[3])" ];
  }
  if ($escala eq 'pne') {
    my @q = @QUEBRAS_PNE;
    return [ "menos de $q[0]% efetivo", "de $q[0]% a $q[1]% efetivo", "de $q[1]% a $q[2]% efetivo",
             "de $q[2]% a $q[3]% efetivo", "$q[3]% ou mais efetivo (a referência do PNE)" ];
  }
  return [ "$QUEBRAS_PDDE[0]% ou mais sem pagamento", "de $QUEBRAS_PDDE[1]% a $QUEBRAS_PDDE[0]% sem pagamento",
           "de $QUEBRAS_PDDE[2]% a $QUEBRAS_PDDE[1]% sem pagamento", "menos de $QUEBRAS_PDDE[2]% sem pagamento",
           'sem pendência da prefeitura' ];
}

# A concentração regional, por região geográfica intermediária do IBGE: a
# parte dos municípios de cada região (com dado) na classe crítica (1),
# contra a parte da UF. A região de maior parte (com ao menos
# $MIN_CONCENTRACAO municípios na classe) é a "concentração" se a parte dela
# chega a $RAZAO_CONCENTRACAO vezes a da UF; abaixo disso, a classe crítica
# está espalhada. Contar só os municípios favoreceria as regiões grandes: em
# SP, São José do Rio Preto (100 municípios) tinha o maior número na queda da
# geração e a mesma parte da UF.
sub concentracao ($class, $municipios) {
  my (%crit, %total, %nome);
  my ($n, $n_crit) = (0, 0);
  for my $m (@$municipios) {
    next unless defined $m->{cd_rgint} && defined $m->{classe};
    $n++;
    $total{ $m->{cd_rgint} }++;
    $nome{ $m->{cd_rgint} } = $m->{nm_rgint};
    next unless $m->{classe} == 1;
    $crit{ $m->{cd_rgint} }++;
    $n_crit++;
  }
  return undef unless $n;
  my $pct = sub ($a, $b) { $b ? 0 + sprintf('%.1f', 100 * $a / $b) : undef };
  my @regioes = sort { $b->{pct} <=> $a->{pct} || $b->{n_critica} <=> $a->{n_critica} || $a->{regiao} cmp $b->{regiao} }
    map { +{ cd_rgint => $_, regiao => $nome{$_}, n => $total{$_}, n_critica => $crit{$_} // 0,
             pct => $pct->($crit{$_} // 0, $total{$_}) } } keys %total;
  my $pct_uf = $pct->($n_crit, $n);
  my ($top) = grep { $_->{n_critica} >= $MIN_CONCENTRACAO } @regioes;
  my $razao = $top && $pct_uf ? 0 + sprintf('%.1f', $top->{pct} / $pct_uf) : undef;
  return {
    n => $n, n_critica => $n_crit, pct_uf => $pct_uf,
    regioes => \@regioes,
    destaque => ($top && $razao >= $RAZAO_CONCENTRACAO ? { %$top, razao => $razao } : undef),
    espalhada => ($n_crit && !($top && $razao >= $RAZAO_CONCENTRACAO) ? \1 : \0),
    razao_minima => $RAZAO_CONCENTRACAO, min_municipios => $MIN_CONCENTRACAO,
  };
}

# ---------------------------------------------------------------- valores

# { cod => valor } e o período, do indicador na etapa.
sub _valores ($class, $dbh, $uf, $ind, $etapa, $cods, $rede = 'municipal') {
  my $id = $ind->{id};
  if ($id eq 'ideb') {
    my ($ideb, $edicao) = EduMaps::Model::Redes->ideb_redes($dbh, $uf, $rede);
    my %v; my %extra;
    for my $c (@$cods) {
      my $x = $ideb->{$c} && $ideb->{$c}{$etapa} or next;
      $v{$c} = $x->{ideb};
      $extra{$c} = { escolas => $x->{escolas} };
    }
    return (\%v, { edicao => $edicao->{$etapa} }, \%extra);
  }
  if ($id eq 'ideb_inse') {
    my $r = EduMaps::Model::IdebInse->calcular($dbh, $uf, $etapa, $rede);
    my (%v, %extra);
    for my $c (@$cods) {
      my $m = $r->{municipios}{$c} or next;
      $v{$c} = $m->{residuo};
      $extra{$c} = { %$m };
    }
    my %reta = map { ($_ => $r->{$_}) } qw(versao n a b r2 min_escolas min_redes edicao);
    return (\%v, { edicao => $r->{edicao}, reta => \%reta }, \%extra);
  }
  if ($id eq 'magisterio_efetivo') {
    require EduMaps::Model::FolhaEfetivos;
    my $r = EduMaps::Model::FolhaEfetivos->uf($dbh, $uf);
    my (%v, %extra, %meses);
    for my $l (@{ $r->{redes} // [] }) {
      my $c = $l->{codigo_ibge};
      $v{$c} = $l->{pct_magisterio};
      $extra{$c} = { magisterio => $l->{magisterio}, magisterio_efetivos => $l->{magisterio_efetivos},
                     mes => $l->{mes}, vinculo_incerto => $l->{vinculo_incerto} };
      $meses{"$l->{mes_nome}"}++ if $l->{mes_nome};
    }
    # o mês mais comum entre as redes (cada rede usa o seu mês de referência)
    my ($mes) = sort { $meses{$b} <=> $meses{$a} } keys %meses;
    return (\%v, { ano => $r->{ano}, ($mes ? (mes => $mes) : ()), metodo => $r->{metodo} }, \%extra);
  }
  if ($id eq 'pdde_retido') {
    require EduMaps::Model::PddePrestacao;
    my $r = EduMaps::Model::PddePrestacao->retido_uf($dbh, $uf);
    my (%v, %extra, %pend);
    for my $l (@{ $r->{redes} // [] }) {
      $pend{ $l->{codigo_ibge} } = 1;
      $v{ $l->{codigo_ibge} } = $l->{devido} ? 0 + sprintf('%.1f', 100 * $l->{sem_pagar} / $l->{devido}) : undef;
      $extra{ $l->{codigo_ibge} } = { sem_pagar => $l->{sem_pagar}, devido => $l->{devido}, escolas => $l->{escolas} };
    }
    return (\%v, { exercicio => $r->{exercicio} }, \%extra, \%pend);
  }
  my $ms = EduMaps::Model::MatriculasSerie->por_municipio($dbh, $cods, $REDE{$rede}{tp});
  my (%v, %extra, %periodo);
  for my $c (@$cods) {
    my $r = $ms->{redes}{ 0 + $c } or next;
    my $e = $etapa eq 'total' ? undef : ($r->{etapas} // {})->{$etapa};
    my ($val, $var);
    if ($id eq 'matriculas') {
      $var = $etapa eq 'total' ? $r->{variacao} : ($e // {})->{variacao};
      $val = $var ? $var->{pct} : undef;
      $extra{$c} = { de => ($etapa eq 'total' ? $r->{de_total} : ($e // {})->{de}),
                     ate => ($etapa eq 'total' ? $r->{ate_total} : ($e // {})->{ate}) };
    }
    elsif ($id eq 'geracao') {
      my $g = ($e // {})->{geracao} // {};
      $var = $g->{variacao};
      $val = $var ? $var->{pct} : undef;
      $extra{$c} = { de => $g->{de}, ate => $g->{ate} };
    }
    elsif ($id eq 'geracao_futura') {
      my $f = (($e // {})->{geracao} // {})->{futura};
      $var = $f ? $f->{variacao} : undef;
      $val = $var ? $var->{pct} : undef;
      $extra{$c} = { de => $f->{de}, ate => $f->{ate}, preliminar => $f->{preliminar} } if $f;
    }
    elsif ($id eq 'alem_geracao') {
      $val = ($e // {})->{alem_geracao_pp};
      $var = ($e // {})->{variacao};
    }
    $v{$c} = $val;
    @periodo{qw(de ate)} = @{$var}{qw(de ate)} if $var && defined $var->{de} && !defined $periodo{de};
  }
  return (\%v, \%periodo, \%extra);
}

# O mapa: os municípios da UF com o valor e a classe, a legenda e a
# concentração. undef se a UF não tem malha.
sub mapa ($class, $dbh, %o) {
  my ($uf, $ind) = ($o{uf}, $o{indicador});
  my $etapa = $o{etapa};
  my $rede = $o{rede} // 'municipal';
  my $mun = $class->municipios($dbh, $uf);
  return undef unless @$mun;
  my @cods = map { $_->{codigo_ibge} } @$mun;
  my ($v, $periodo, $extra, $pend) = $class->_valores($dbh, $uf, $ind, $etapa, \@cods, $rede);

  my $cortes;
  if ($ind->{escala} eq 'quintis') {
    $cortes = $class->cortes_quintis(grep { defined } map { $v->{$_} } @cods);
  }
  my $quebras = $ind->{escala} ne 'divergente' ? undef
              : $ind->{unidade} eq 'pp'   ? \@QUEBRAS_PP
              : $ind->{unidade} eq 'ideb' ? \@QUEBRAS_IDEB
              :                             \@QUEBRAS_PCT;
  my $reta = delete $periodo->{reta};

  my @linhas = map {
    my $c = $_->{codigo_ibge};
    my $val = $v->{$c};
    my $k = $ind->{escala} eq 'divergente' ? $class->classe_divergente($val, $quebras)
          : $ind->{escala} eq 'quintis'    ? $class->classe_quintil($val, $cortes)
          : $ind->{escala} eq 'pne'        ? $class->classe_pne($val)
          :                                  $class->classe_pdde($val, $pend->{$c});
    +{ %$_, valor => $val, classe => $k, %{ $extra->{$c} // {} } }
  } @$mun;

  my %n; $n{ $_->{classe} // 'sem' }++ for @linhas;
  my $txt = $class->textos($ind->{escala}, $ind->{unidade}, $cortes);
  return {
    uf => $uf, versao => $VERSAO, rede => $rede, rotulo_rede => $REDE{$rede}{rotulo},
    indicador => $ind->{id}, rotulo => $ind->{rotulo}, explica => $ind->{explica},
    escala => $ind->{escala}, unidade => $ind->{unidade}, fonte => $ind->{fonte},
    etapa => $etapa, rotulo_etapa => (defined $etapa ? $ROTULO_ETAPA{$etapa} : undef),
    periodo => $periodo,
    quebras => ($ind->{escala} eq 'pne' ? \@QUEBRAS_PNE : $quebras), cortes => $cortes,
    (($ind->{escala} eq 'pne') ? (aviso => $EduMaps::Model::FolhaEfetivos::AVISO) : ()),
    ($reta ? (reta => $reta) : ()),
    (($reta && !defined $reta->{r2}) ? (aviso => "Menos de $reta->{min_redes} redes com $reta->{min_escolas} escolas com IDEB e INSE: sem a reta.") : ()),
    (($ind->{escala} eq 'quintis' && !$cortes) ? (aviso => "Menos de $MIN_QUINTIS municípios com dado: sem quintis.") : ()),
    classes => [ map { +{ classe => $_, texto => $txt->[ $_ - 1 ], n => $n{$_} // 0 } } 1 .. 5 ],
    sem_dado => $n{sem} // 0,
    n_municipios => scalar @linhas,
    concentracao => $class->concentracao(\@linhas),
    municipios => \@linhas,
  };
}

# O catálogo da rede para o seletor da tela.
sub catalogo ($class, $rede = 'municipal') {
  [ map { my $i = $class->indicador($_->{id}, $rede);
          +{ id => $i->{id}, rotulo => $i->{rotulo}, escala => $i->{escala},
             etapas => [ map { +{ id => $_, rotulo => $ROTULO_ETAPA{$_} } } @{ $class->etapas($i, $rede) } ] } }
    grep { $class->na_rede($_, $rede) } @INDICADORES ];
}

# As redes para o seletor da tela.
sub redes ($class) { [ map { +{ id => $_, rotulo => $REDE{$_}{rotulo} } } @REDES ] }

1;
