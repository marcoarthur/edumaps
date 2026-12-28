package EduMaps::Model::Mercado;
use Mojo::Base 'EduMaps::Model::Base', -signatures;
use utf8;
use List::Util ();
use Mojo::JSON ();
use EduMaps::Model::Rank::School ();   # #637: a versão citável dos índices
use EduMaps::Model::MatriculasSerie ();   # #807: a geração da cidade

=head1 NAME

EduMaps::Model::Mercado - o mercado em volta da escola (#429, AN-10 da P3)

=head1 DESCRIPTION

"Quantas crianças em idade escolar há em volta da unidade, e quem as
atende?" Leitura pública, por raio (500 m, 1 km ou 2 km, os da camada
C<influencia-v1>), calculada na hora:

=over

=item * a demanda: os setores do Censo 2022 que tocam o raio, cada um
ponderado pela parte da área dele dentro do raio (a mesma arealização da
C<escola_entorno_socioeconomico>); crianças por faixa de idade, população e
renda do responsável. Setor com a célula suprimida pelo IBGE fica sem idade
e é contado à parte (#154: ausência não é zero);

=item * a oferta: as escolas em funcionamento no raio (Censo Escolar mais
recente), por rede, com as matrículas por etapa; as privadas com parceria
com o poder público à parte (conveniadas);

=item * os concorrentes: as escolas privadas do raio, uma a uma, com a
distância, as matrículas por etapa, a categoria e a marca de conveniada; e
quantas privadas do município não têm coordenada (ficam fora do mapa).

=back

O raio ignora barreiras (rio, rodovia) e os alunos atravessam o raio: a
oferta e a demanda lado a lado não são uma taxa de atendimento.

=cut

our @RAIOS = (500, 1000, 2000);
our $SERIE_EDICOES = 3;   # #773: as edições do Censo na série dos concorrentes
our $SERIE_BASE_MIN = 30; # #773: abaixo disso, a variação só em alunos, sem %
# #637 (QM-01 da P3): os índices do EduMaps na lista dos concorrentes
our @INDICES = qw(infraestrutura capacitacao_docente capacidade_gestora capacidade_atendimento diversidade_discente sustentabilidade);
my %REDE = (1 => 'federal', 2 => 'estadual', 3 => 'municipal', 4 => 'privada');
my @ETAPAS = qw(creche pre_escola anos_iniciais anos_finais medio eja);
# #800 (DU-04 da P3): as etapas da série do raio e a coluna de cada uma
our @ETAPAS_SERIE = qw(creche pre_escola anos_iniciais anos_finais medio);
my %COL_SERIE = (creche => 'qt_mat_inf_cre', pre_escola => 'qt_mat_inf_pre', anos_iniciais => 'qt_mat_fund_ai',
                 anos_finais => 'qt_mat_fund_af', medio => 'qt_mat_med');
my $SEL_ETAPAS = join ', ', map { "coalesce($COL_SERIE{$_},0) AS $_" } @ETAPAS_SERIE;
my $MAT = q{coalesce(m.qt_mat_inf_cre,0) AS creche, coalesce(m.qt_mat_inf_pre,0) AS pre_escola,
            coalesce(m.qt_mat_fund_ai,0) AS anos_iniciais, coalesce(m.qt_mat_fund_af,0) AS anos_finais,
            coalesce(m.qt_mat_med,0) AS medio, coalesce(m.qt_mat_eja,0) AS eja, coalesce(m.qt_mat_bas,0) AS total};

sub _dbh ($self) { $self->schema->storage->dbh }

sub em_volta ($self, $cod_inep, $raio) {
  my $dbh = $self->_dbh;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE co_entidade = ?', undef, $cod_inep);
  return { erro => 'escola_inexistente' } unless $ano;
  my $e = $dbh->selectrow_hashref(<<~'SQL', undef, $cod_inep, $ano);
    SELECT co_entidade::text AS cod_inep, no_entidade AS escola, tp_dependencia, co_municipio::text AS co_municipio,
           no_municipio AS municipio, sg_uf AS uf,
           nullif(trim(nu_cnpj_mantenedora::text), '') AS cnpj_mantenedora,
           no_bairro AS bairro, ST_Y(geometry) AS latitude, ST_X(geometry) AS longitude
      FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = ?
    SQL
  my $escola = { %$e, rede => $REDE{ $e->{tp_dependencia} // 0 } };
  delete $escola->{$_} for qw(tp_dependencia cnpj_mantenedora);   # o CNPJ só serve para ligar as unidades
  return { erro => 'sem_coordenada', escola => $escola } unless defined $e->{latitude};

  my $r = $self->_leitura($e->{latitude}, $e->{longitude}, $raio, $ano,
    co_municipio => $e->{co_municipio}, excluir => "$cod_inep", cnpj => $e->{cnpj_mantenedora});
  return { escola => $escola, %$r };
}

# #909 (PV-01): o CNPJ da mantenedora serve para ligar unidades só se for um
# CNPJ de verdade: 14 dígitos, não todos iguais, e os dois dígitos
# verificadores certos. O Censo traz 99999999999999 para milhares de escolas.
sub cnpj_valido ($class, $c) {
  return 0 unless defined $c && $c =~ /^\d{14}$/ && $c !~ /^(\d)\1{13}$/;
  my @d = split //, $c;
  for my $n (12, 13) {
    my @p = $n == 12 ? (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2) : (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
    my $s = 0;
    $s += $d[$_] * $p[$_] for 0 .. $n - 1;
    my $r = $s % 11;
    return 0 unless $d[$n] == ($r < 2 ? 0 : 11 - $r);
  }
  return 1;
}

# #634 (fase 2 da #429): a mesma leitura em volta de um ponto livre do mapa
# ("vale abrir aqui?"). Sem escola de referência: sem a linha dos índices
# nem as unidades da mesma mantenedora. O ponto precisa cair num município.
# #1088 (MV-02): com a escola ($cod_inep, opcional), o ponto é o lugar que o
# mantenedor marcou para ela (a escola sem coordenada no Censo): ela sai dos
# concorrentes e as unidades da mesma mantenedora ficam à parte, como no
# mercado da escola.
sub em_volta_ponto ($self, $lat, $lon, $raio, $cod_inep = undef) {
  my $dbh = $self->_dbh;
  my $mun = $dbh->selectrow_hashref(<<~'SQL', undef, $lon, $lat);
    SELECT codigo_ibge, nome_municipio, sigla_uf FROM clean.malha_municipio
     WHERE ST_Contains(geometry, ST_SetSRID(ST_MakePoint(?, ?), 4674)) LIMIT 1
    SQL
  return { erro => 'fora_do_brasil' } unless $mun;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
  my $e = defined $cod_inep ? $dbh->selectrow_hashref(<<~'SQL', undef, $cod_inep) : undef;
    SELECT co_entidade::text AS cod_inep, no_entidade AS escola, tp_dependencia,
           co_municipio::text AS co_municipio, nullif(trim(nu_cnpj_mantenedora::text), '') AS cnpj_mantenedora,
           geometry IS NOT NULL AS tem_coordenada
      FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  my $r = $self->_leitura($lat, $lon, $raio, $ano, co_municipio => $mun->{codigo_ibge},
    ($e ? (excluir => $e->{cod_inep}, cnpj => $e->{cnpj_mantenedora}) : ()));
  return {
    ponto     => { latitude => 0 + $lat, longitude => 0 + $lon },
    municipio => { codigo_ibge => $mun->{codigo_ibge}, nome => $mun->{nome_municipio}, uf => $mun->{sigla_uf} },
    ($e ? (escola => {
      cod_inep => $e->{cod_inep}, escola => $e->{escola}, rede => $REDE{ $e->{tp_dependencia} // 0 },
      co_municipio => $e->{co_municipio},
      tem_coordenada => $e->{tem_coordenada} ? \1 : \0,
      # o ponto marcado cai em outro município que o do Censo
      mesmo_municipio => ($e->{co_municipio} eq "$mun->{codigo_ibge}") ? \1 : \0,
    }) : ()),
    %$r,
  };
}

# A leitura em volta de um ponto (#429, #634): a demanda, a oferta e os
# concorrentes. %o: co_municipio (as privadas sem coordenada), excluir (a
# escola do centro), cnpj (a mantenedora dela, #636).
sub _leitura ($self, $lat, $lon, $raio, $ano, %o) {
  my $dbh = $self->_dbh;
  my $ponto = 'ST_SetSRID(ST_MakePoint($1, $2), 4674)';

  # A demanda: setores ponderados pela área dentro do raio
  my $d = $dbh->selectrow_hashref(<<~"SQL", undef, $lon, $lat, $raio);
    WITH b AS (
      SELECT ST_Buffer(($ponto)::geography, \$3)::geometry AS g
    ), s AS (
      SELECT c.*, ST_Area(ST_Intersection(b.g, m.geometry)::geography)
                  / NULLIF(ST_Area(m.geometry::geography), 0) AS f
        FROM b JOIN clean.malha_setor_censitario m ON ST_Intersects(b.g, m.geometry)
        JOIN clean.censo2022_setor c ON c.codigo_setor = m.codigo_setor
    )
    SELECT count(*)::int AS setores,
           (count(*) FILTER (WHERE idade_0_4 IS NULL))::int AS setores_sem_idade,
           sum(pop_total * f)::float AS pop_total,
           sum(idade_0_4 * f)::float AS idade_0_4, sum(idade_5_9 * f)::float AS idade_5_9,
           sum(idade_10_14 * f)::float AS idade_10_14, sum(idade_15_19 * f)::float AS idade_15_19,
           (sum(rend_media * rend_resp_count * f) FILTER (WHERE rend_media IS NOT NULL)
             / NULLIF(sum(rend_resp_count * f) FILTER (WHERE rend_media IS NOT NULL), 0))::float AS renda_media,
           (sum(rend_mediana * rend_resp_count * f) FILTER (WHERE rend_mediana IS NOT NULL)
             / NULLIF(sum(rend_resp_count * f) FILTER (WHERE rend_mediana IS NOT NULL), 0))::float AS renda_mediana
      FROM s
    SQL

  # A oferta e os concorrentes: escolas em funcionamento no raio
  my ($ano_mat) = $dbh->selectrow_array(
    'SELECT coalesce(max(nu_ano_censo) FILTER (WHERE nu_ano_censo <= ?), max(nu_ano_censo)) FROM clean.censo_matriculas', undef, $ano);
  my $esc = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $lon, $lat, $raio, $ano, $ano_mat);
    WITH c AS (SELECT $ponto AS g, ($ponto)::geography AS p)
    SELECT e.co_entidade::text AS cod_inep, e.no_entidade AS escola, e.tp_dependencia, e.no_bairro AS bairro,
           nullif(trim(e.nu_cnpj_mantenedora::text), '') AS cnpj_mantenedora,
           (e.in_poder_publico_parceria = 1) AS conveniada,
           CASE e.tp_categoria_escola_privada WHEN 1 THEN 'Particular' WHEN 2 THEN 'Comunitária'
             WHEN 3 THEN 'Confessional' WHEN 4 THEN 'Filantrópica' END AS categoria,
           ST_Y(e.geometry) AS latitude, ST_X(e.geometry) AS longitude,
           round(ST_Distance(e.geometry::geography, c.p))::int AS distancia_m,
           $MAT
      FROM clean.censo_escolas e CROSS JOIN c
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = \$5
     WHERE e.nu_ano_censo = \$4 AND e.tp_situacao_funcionamento = 1 AND e.geometry IS NOT NULL
       -- a caixa em graus usa o índice GiST (raio/50.000 graus: folga de mais de 2x
       -- até 60° de latitude); a distância exata, em metros, vem da geografia
       AND e.geometry && ST_Expand(c.g, \$3 / 50000.0)
       AND ST_DWithin(e.geometry::geography, c.p, \$3)
     ORDER BY distancia_m
    SQL

  my %oferta;
  for my $x (@$esc) {
    my $rede = $REDE{ $x->{tp_dependencia} // 0 } // 'outra';
    my $k = $rede eq 'privada' && $x->{conveniada} ? 'privada_conveniada' : $rede;
    my $of = $oferta{$k} //= { rede => $k, escolas => 0, map { ($_ => 0) } @ETAPAS, 'total' };
    $of->{escolas}++;
    $of->{$_} += $x->{$_} // 0 for @ETAPAS, 'total';
  }
  my @ordem = qw(municipal estadual federal privada privada_conveniada outra);
  my $excluir = $o{excluir} // '';
  # #636 (QM-02 da P3): as privadas da mesma mantenedora (pelo CNPJ declarado
  # ao Censo) não são concorrentes; ficam à parte. O CNPJ não sai na resposta.
  # #909 (PV-01): só o CNPJ válido liga unidades; o fictício (99999999999999,
  # declarado por milhares de escolas) ou com o dígito errado não liga
  my $cnpj = __PACKAGE__->cnpj_valido($o{cnpj}) ? $o{cnpj} : undef;
  my $mesma = sub ($x) { defined $cnpj && defined $x->{cnpj_mantenedora} && $x->{cnpj_mantenedora} eq $cnpj };
  # #637: os índices da escola do centro e das privadas do raio (a última
  # materialização) e as matrículas de outras modalidades (o total fecha)
  my $sc = $dbh->selectall_hashref(
    'SELECT co_entidade::text AS cod_inep, ' . join(', ', map { "round(score_${_}::numeric, 2)::float AS ${_}" } @INDICES)
    . ' FROM clean.mv_escolas_scores WHERE nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.mv_escolas_scores) AND co_entidade = ANY(?::bigint[])',
    'cod_inep', undef, [ grep { length } $excluir, map { $_->{cod_inep} } grep { ($_->{tp_dependencia} // 0) == 4 } @$esc ]);
  my $ind = sub ($c) { my $r = $sc->{$c}; $r ? { map { ($_ => $r->{$_}) } @INDICES } : undef };
  # #773 (DR-04 da P3): a série das matrículas (o total da educação básica)
  # nas edições até a corrente, e a variação da primeira à última. Sem a
  # edição inicial: variação nula com o motivo, nunca +100%.
  my @eds = defined $ano_mat ? ($ano_mat - $SERIE_EDICOES + 1 .. $ano_mat) : ();
  my %serie;
  if (@eds && $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')")) {
    my $sr = $dbh->selectall_arrayref(
      "SELECT co_entidade::text AS c, nu_ano_censo AS a, qt_mat_bas AS t, $SEL_ETAPAS FROM clean.censo_matriculas_serie
        WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo BETWEEN ? AND ?", { Slice => {} },
      [ map { $_->{cod_inep} } grep { $_->{cod_inep} ne ($o{excluir} // '') } @$esc ], $eds[0], $eds[-1]);   # #791: e as públicas
    # #800: o total e as etapas de cada edição
    $serie{ $_->{c} }{ $_->{a} } = $_ for @$sr;
  }
  my $evolucao = sub ($c) {
    my $s = $serie{$c} // {};
    my @l = map { my $r = $s->{$_}; +{ ano => 0 + $_, total => ($r ? $r->{t} : undef),
                                       map { my $e = $_; ($e => ($r ? 0 + $r->{$e} : undef)) } @ETAPAS_SERIE } } @eds;
    my ($ini, $fim) = map { $_ ? $_->{t} : undef } ($s->{ $eds[0] }, $s->{ $eds[-1] });
    # base pequena (menos de $SERIE_BASE_MIN alunos na primeira edição): só a
    # diferença em alunos; o percentual (14 → 70 = +400%) enganaria
    my $var = $self->_variacao($eds[0], $eds[-1], $ini, $fim);
    # #800: a variação de cada etapa, com as mesmas regras
    my %ve = map { my $e = $_; ($e => $self->_variacao($eds[0], $eds[-1], map { $_ ? $_->{$e} : undef } ($s->{ $eds[0] }, $s->{ $eds[-1] }))) } @ETAPAS_SERIE;
    return (matriculas_serie => \@l, variacao => $var, variacao_etapas => \%ve,
            ($var ? () : (variacao_motivo => (!defined $ini || !$ini ? 'sem_edicao_anterior' : 'sem_edicao_atual'))));
  };
  my $limpa = sub ($x) { my %c = %$x; $c{conveniada} = $c{conveniada} ? \1 : \0; delete @c{qw(tp_dependencia cnpj_mantenedora)};
    $c{outras} = ($c{total} // 0) - List::Util::sum0(map { $c{$_} // 0 } qw(creche pre_escola anos_iniciais anos_finais medio));
    $c{indices} = $ind->($c{cod_inep}); %c = (%c, $evolucao->($c{cod_inep})) if @eds; \%c };
  my @privadas = grep { ($_->{tp_dependencia} // 0) == 4 && $_->{cod_inep} ne $excluir } @$esc;
  my @concorrentes = map { $limpa->($_) } grep { !$mesma->($_) } @privadas;
  my @mesma        = map { $limpa->($_) } grep {  $mesma->($_) } @privadas;
  # #781 (DS-04 da P3): o total por edição em duas linhas, os concorrentes
  # e o mercado privado do raio inteiro (com a mesma mantenedora), e o que é
  # entrada e saída de escola. Escola sem a edição soma zero nela; as que
  # pararam ou fecharam no período (com coordenada no Censo) ficam fora das
  # somas e são contadas à parte, com as matrículas da edição inicial.
  my $totais = @eds ? $self->_totais_serie(\@eds, \@concorrentes, \@mesma,
    $self->_fechadas_no_raio($lon, $lat, $raio, $ano, $eds[0], $excluir)) : undef;
  # #791 (DT-04 da P3): as públicas do raio por edição (o total e uma linha por
  # rede), com a mesma regra das privadas: as que pararam ou fecharam ficam
  # fora das somas e são contadas à parte.
  if ($totais) {
    my %pub;
    push @{ $pub{ $REDE{ $_->{tp_dependencia} // 0 } // 'outra' } }, +{ $evolucao->($_->{cod_inep}) }
      for grep { ($_->{tp_dependencia} // 0) != 4 && $_->{cod_inep} ne $excluir } @$esc;
    my $fech = $self->_fechadas_no_raio($lon, $lat, $raio, $ano, $eds[0], $excluir, 1);
    $totais->{publicas} = {
      %{ $self->_linha_serie(\@eds, map { @$_ } values %pub) },
      redes => [ map { +{ rede => $_, %{ $self->_linha_serie(\@eds, @{ $pub{$_} }) } } } grep { $pub{$_} } qw(municipal estadual federal outra) ],
      fecharam => $self->_fecharam($fech),
    };
  }
  # #1088: sem a escola do centro (a sem coordenada cujo lugar foi marcado)
  my ($sem_coord) = $dbh->selectrow_array(<<~'SQL', undef, $o{co_municipio} // '', $ano, $excluir);
    SELECT count(*)::int FROM clean.censo_escolas
     WHERE co_municipio::text = ? AND nu_ano_censo = ? AND tp_dependencia = 4
       AND tp_situacao_funcionamento = 1 AND geometry IS NULL AND co_entidade::text <> ?
    SQL

  my $r0 = sub ($v) { defined $v ? 0 + sprintf('%.0f', $v) : undef };
  return {
    raio_m        => 0 + $raio,
    raios         => [@RAIOS],
    ano_censo     => 0 + $ano,
    ano_matriculas => (defined $ano_mat ? 0 + $ano_mat : undef),
    demanda       => {
      setores           => $d->{setores} // 0,
      setores_sem_idade => $d->{setores_sem_idade} // 0,
      pop_total         => $r0->($d->{pop_total}),
      (map { ($_ => $r0->($d->{$_})) } qw(idade_0_4 idade_5_9 idade_10_14 idade_15_19)),
      renda_media       => $r0->($d->{renda_media}),
      renda_mediana     => $r0->($d->{renda_mediana}),
    },
    oferta        => [ grep { defined } map { $oferta{$_} } @ordem ],
    escolas_no_raio => scalar @$esc,
    concorrentes  => \@concorrentes,
    edicoes_serie => [ map { 0 + $_ } @eds ],   # #773
    totais_serie  => $totais,                   # #781
    mesma_mantenedora => \@mesma,   # #636
    # #637: os índices da escola do centro (a linha de referência) e a versão
    indices_escola => (length $excluir ? $ind->($excluir) : undef),
    indices_versao => $EduMaps::Model::Rank::School::INDICES_VERSAO,
    # as públicas do raio, para o mapa (o nome, a rede, a posição e a distância)
    publicas      => [ map { { cod_inep => $_->{cod_inep}, escola => $_->{escola}, rede => $REDE{ $_->{tp_dependencia} // 0 } // 'outra',
                                 latitude => $_->{latitude}, longitude => $_->{longitude}, distancia_m => $_->{distancia_m} } }
                       grep { ($_->{tp_dependencia} // 0) != 4 && $_->{cod_inep} ne $excluir } @$esc ],
    privadas_sem_coordenada => $sem_coord // 0,
    # #807 (DV-01): a geração da pré-escola da cidade, com as edições já nascidas
    geracao       => EduMaps::Model::MatriculasSerie->geracao($dbh, $o{co_municipio}),
  };
}

# #781: a variação de uma série de totais com as regras da #773 (sem a
# edição inicial, nula; base pequena, só em alunos)
sub _variacao ($self, $de, $ate, $ini, $fim) {
  return undef unless defined $ini && defined $fim && $ini > 0;
  return { de => 0 + $de, ate => 0 + $ate, n => $fim - $ini,
           pct => ($ini >= $SERIE_BASE_MIN ? 0 + sprintf('%.1f', 100 * ($fim - $ini) / $ini) : undef),
           ($ini < $SERIE_BASE_MIN ? (base_pequena => \1) : ()) };
}

# #781/#791: a soma por edição de um conjunto de escolas (com matriculas_serie)
# #800: e a soma de cada etapa, com a variação dela (variacao_etapas)
sub _linha_serie ($self, $eds, @esc) {
  my @serie = map { my $a = $_; my @ed = grep { $_->{ano} == $a } map { @{ $_->{matriculas_serie} // [] } } @esc;
    +{ ano => 0 + $a, total => List::Util::sum0(map { $_->{total} // 0 } @ed),
      (map { my $e = $_; ($e => List::Util::sum0(map { $_->{$e} // 0 } @ed)) } @ETAPAS_SERIE),
      escolas => scalar grep { my $x = $_; grep { $_->{ano} == $a && defined $_->{total} && $_->{total} > 0 } @{ $x->{matriculas_serie} // [] } } @esc } } @$eds;
  return { serie => \@serie, variacao => $self->_variacao($eds->[0], $eds->[-1], $serie[0]{total}, $serie[-1]{total}),
           variacao_etapas => { map { my $e = $_; ($e => $self->_variacao($eds->[0], $eds->[-1], $serie[0]{$e}, $serie[-1]{$e})) } @ETAPAS_SERIE } };
}

# #781/#791: as que pararam ou fecharam, com as matrículas da edição inicial;
# #800: e as dessa edição por etapa
sub _fecharam ($self, $fech) {
  return { escolas => scalar(@$fech), matriculas => List::Util::sum0(map { $_->{total} } @$fech),
           etapas => { map { my $e = $_; ($e => List::Util::sum0(map { $_->{$e} // 0 } @$fech)) } @ETAPAS_SERIE },
           # as que tinham a etapa na edição inicial
           escolas_etapas => { map { my $e = $_; ($e => scalar grep { ($_->{$e} // 0) > 0 } @$fech) } @ETAPAS_SERIE } };
}

sub _totais_serie ($self, $eds, $conc, $mesma, $fechadas) {
  my $linha = sub (@esc) { $self->_linha_serie($eds, @esc) };
  my $tem = sub ($x, $a) { List::Util::any { $_->{ano} == $a && ($_->{total} // 0) > 0 } @{ $x->{matriculas_serie} // [] } };
  my @todas = (@$conc, @$mesma);
  return {
    concorrentes => $linha->(@$conc),
    mercado      => $linha->(@todas),
    # escolas de hoje sem matrículas na edição inicial (abriram ou não constavam)
    entraram     => scalar(grep { !$tem->($_, $eds->[0]) && $tem->($_, $eds->[-1]) } @todas),
    fecharam     => $self->_fecharam($fechadas),
  };
}

# #781: as privadas do raio que pararam ou fecharam (situação 2 ou 3 no
# Censo corrente) e tinham matrículas na edição inicial da série. Só as com
# coordenada: as sem posição não entram no raio (conta por baixo).
# #791: $publicas = 1 conta as públicas (rede 1, 2 ou 3) em vez das privadas.
sub _fechadas_no_raio ($self, $lon, $lat, $raio, $ano, $ed0, $excluir, $publicas = 0) {
  my $rede = $publicas ? 'e.tp_dependencia IN (1, 2, 3)' : 'e.tp_dependencia = 4';
  my $dbh = $self->_dbh;
  return [] unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
  return $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $lon, $lat, $raio, $ano, $ed0, $excluir // '');
    WITH c AS (SELECT ST_SetSRID(ST_MakePoint(\$1, \$2), 4674) AS g)
    SELECT e.co_entidade::text AS cod_inep, s.qt_mat_bas AS total, $SEL_ETAPAS
      FROM clean.censo_escolas e CROSS JOIN c
      JOIN clean.censo_matriculas_serie s ON s.co_entidade = e.co_entidade AND s.nu_ano_censo = \$5
     WHERE e.nu_ano_censo = \$4 AND $rede AND e.tp_situacao_funcionamento IN (2, 3)
       AND e.geometry IS NOT NULL AND e.geometry && ST_Expand(c.g, \$3 / 50000.0)
       AND ST_DWithin(e.geometry::geography, c.g::geography, \$3)
       AND s.qt_mat_bas > 0 AND e.co_entidade::text <> \$6
    SQL
}

# #634: a camada guia do mapa da cidade: os setores do Censo 2022 na caixa
# visível, com o valor da camada (crianças da faixa por km² ou a renda do
# responsável). Geometria simplificada; caixa grande demais → erro (o mapa
# pede para aproximar). São Paulo tem 27 mil setores.
our %CAMADAS = (idade_0_4 => 1, idade_5_9 => 1, idade_10_14 => 1, idade_15_19 => 1, renda => 1);
our $MAX_SETORES = 3000;

sub setores_na_caixa ($self, $oeste, $sul, $leste, $norte, $camada) {
  my $dbh = $self->_dbh;
  my $caixa = 'ST_MakeEnvelope(?, ?, ?, ?, 4674)';
  my ($n) = $dbh->selectrow_array(
    "SELECT count(*) FROM clean.malha_setor_censitario WHERE geometry && $caixa", undef, $oeste, $sul, $leste, $norte);
  return { erro => 'caixa_grande', setores => 0 + $n, maximo => $MAX_SETORES } if $n > $MAX_SETORES;
  my $valor = $camada eq 'renda'
    ? 'c.rend_media'
    : "c.$camada / NULLIF(ST_Area(m.geometry::geography) / 1e6, 0)";
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $oeste, $sul, $leste, $norte);
    SELECT m.codigo_setor AS setor, ($valor)::float AS valor,
           ST_AsGeoJSON(ST_SimplifyPreserveTopology(m.geometry, 0.0001), 5) AS geojson
      FROM clean.malha_setor_censitario m
      LEFT JOIN clean.censo2022_setor c ON c.codigo_setor = m.codigo_setor
     WHERE m.geometry && $caixa
    SQL
  return {
    camada  => $camada,
    unidade => ($camada eq 'renda' ? 'reais' : 'por_km2'),
    setores => [ map { { setor => $_->{setor}, valor => (defined $_->{valor} ? 0 + sprintf('%.1f', $_->{valor}) : undef),
                         geometria => Mojo::JSON::decode_json($_->{geojson}) } } @$rows ],
  };
}

# #641 (QM-03 da P3): a oferta no mapa guia. As escolas em funcionamento da
# caixa visível que oferecem a etapa da camada (0–4: creche e pré-escola;
# 5–9: anos iniciais; 10–14: anos finais; 15–19: ensino médio), com as
# matrículas da etapa; na camada da renda, as privadas com o total.
our %ETAPA_CAMADA = (
  idade_0_4   => 'coalesce(m.qt_mat_inf_cre,0) + coalesce(m.qt_mat_inf_pre,0)',
  idade_5_9   => 'coalesce(m.qt_mat_fund_ai,0)',
  idade_10_14 => 'coalesce(m.qt_mat_fund_af,0)',
  idade_15_19 => 'coalesce(m.qt_mat_med,0)',
  renda       => 'coalesce(m.qt_mat_bas,0)',
);
our $MAX_ESCOLAS = 2000;

sub escolas_na_caixa ($self, $oeste, $sul, $leste, $norte, $camada) {
  my $dbh = $self->_dbh;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
  my ($ano_mat) = $dbh->selectrow_array(
    'SELECT coalesce(max(nu_ano_censo) FILTER (WHERE nu_ano_censo <= ?), max(nu_ano_censo)) FROM clean.censo_matriculas', undef, $ano);
  my $mat = $ETAPA_CAMADA{$camada};
  my $so_privadas = $camada eq 'renda' ? 'AND e.tp_dependencia = 4' : '';
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ano_mat, $ano, $oeste, $sul, $leste, $norte);
    SELECT e.co_entidade::text AS cod_inep, e.no_entidade AS escola, e.tp_dependencia,
           (e.in_poder_publico_parceria = 1) AS conveniada,
           ST_Y(e.geometry) AS latitude, ST_X(e.geometry) AS longitude, ($mat)::int AS matriculas
      FROM clean.censo_escolas e
      JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
     WHERE e.nu_ano_censo = ? AND e.tp_situacao_funcionamento = 1 AND e.geometry IS NOT NULL
       AND e.geometry && ST_MakeEnvelope(?, ?, ?, ?, 4674) AND ($mat) > 0 $so_privadas
     ORDER BY 7 DESC
    SQL
  return { erro => 'caixa_grande', escolas => scalar @$rows, maximo => $MAX_ESCOLAS } if @$rows > $MAX_ESCOLAS;
  return {
    camada  => $camada,
    escolas => [ map { { cod_inep => $_->{cod_inep}, escola => $_->{escola}, matriculas => $_->{matriculas},
                         latitude => $_->{latitude}, longitude => $_->{longitude},
                         rede => (($_->{tp_dependencia} // 0) == 4 ? 'privada' : 'publica'),
                         conveniada => ($_->{conveniada} ? \1 : \0) } } @$rows ],
  };
}

# #645 (QV-03 da P6): "quantas crianças moram longe de uma escola com a
# etapa?". Para o município, as crianças da faixa da camada nos setores cujo
# ponto representativo fica a mais de 1 km (e de 2 km) da escola mais
# próxima com a etapa (0–4: creche; 5–9: anos iniciais; 10–14: anos finais;
# 15–19: médio), contando as escolas do entorno do município (a criança
# atravessa a divisa). Distância geográfica exata; as escolas da caixa do
# município numa tabela temporária com índice. São Paulo (27 mil setores)
# leva ~5 s: o resultado fica em cache no processo.
our %ETAPA_LONGE = (idade_0_4 => 'qt_mat_inf_cre', idade_5_9 => 'qt_mat_fund_ai',
                    idade_10_14 => 'qt_mat_fund_af', idade_15_19 => 'qt_mat_med');
our %ROTULO_LONGE = (idade_0_4 => 'creche', idade_5_9 => 'anos iniciais',
                     idade_10_14 => 'anos finais', idade_15_19 => 'ensino médio');
my %CACHE_LONGE;

sub longe_da_oferta ($self, $ibge, $camada) {
  my $col = $ETAPA_LONGE{$camada} or return { erro => 'camada' };
  my $dbh = $self->_dbh;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
  my ($ano_mat) = $dbh->selectrow_array(
    'SELECT coalesce(max(nu_ano_censo) FILTER (WHERE nu_ano_censo <= ?), max(nu_ano_censo)) FROM clean.censo_matriculas', undef, $ano);
  my $chave = join '|', $ibge, $camada, $ano, $ano_mat;
  return $CACHE_LONGE{$chave} if $CACHE_LONGE{$chave};

  my $mun = $dbh->selectrow_hashref('SELECT nome_municipio AS nome, sigla_uf AS uf FROM clean.malha_municipio WHERE codigo_ibge = ? AND geometry IS NOT NULL', undef, "$ibge");
  return { erro => 'municipio' } unless $mun;

  my $r;
  $dbh->begin_work;
  eval {
    $dbh->do(<<~"SQL", undef, $ano_mat, $ano, "$ibge");
      CREATE TEMP TABLE _mercado_esc ON COMMIT DROP AS
        SELECT e.geometry AS g FROM clean.censo_escolas e
          JOIN clean.censo_matriculas mm ON mm.co_entidade = e.co_entidade AND mm.nu_ano_censo = ?
         WHERE e.nu_ano_censo = ? AND e.tp_situacao_funcionamento = 1 AND e.geometry IS NOT NULL
           AND coalesce(mm.$col, 0) > 0
           AND e.geometry && (SELECT ST_Expand(geometry, 0.05) FROM clean.malha_municipio WHERE codigo_ibge = ?)
      SQL
    $dbh->do('CREATE INDEX ON _mercado_esc USING gist (g)');
    $dbh->do('ANALYZE _mercado_esc');
    my ($n_esc, $n_mun) = $dbh->selectrow_array(
      'SELECT count(*), count(*) FILTER (WHERE ST_Contains((SELECT geometry FROM clean.malha_municipio WHERE codigo_ibge = ?), g)) FROM _mercado_esc',
      undef, "$ibge");
    my $setores = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, "$ibge");
      WITH s AS (
        SELECT m.codigo_setor, c.$camada AS v, ST_PointOnSurface(m.geometry) AS p
          FROM clean.malha_setor_censitario m JOIN clean.censo2022_setor c ON c.codigo_setor = m.codigo_setor
         WHERE m.codigo_ibge = ?
      )
      SELECT codigo_setor, v::float AS v,
             EXISTS (SELECT 1 FROM _mercado_esc WHERE g && ST_Expand(s.p, 1000 / 50000.0)
                       AND ST_DWithin(g::geography, s.p::geography, 1000)) AS perto1,
             EXISTS (SELECT 1 FROM _mercado_esc WHERE g && ST_Expand(s.p, 2000 / 50000.0)
                       AND ST_DWithin(g::geography, s.p::geography, 2000)) AS perto2
        FROM s
      SQL
    # #1087 (MV-01): as escolas do município com a etapa (a mesma regra) sem
    # coordenada no Censo: a conta não as vê, e o número vira um teto
    my ($n_sem) = $dbh->selectrow_array(<<~"SQL", undef, $ano_mat, $ano, "$ibge");
      SELECT count(*) FROM clean.censo_escolas e
        JOIN clean.censo_matriculas mm ON mm.co_entidade = e.co_entidade AND mm.nu_ano_censo = ?
       WHERE e.nu_ano_censo = ? AND e.tp_situacao_funcionamento = 1 AND e.geometry IS NULL
         AND coalesce(mm.$col, 0) > 0 AND e.co_municipio::text = ?
      SQL
    $dbh->commit;
    my ($tot, $l1, $l2, $sem) = (0, 0, 0, 0);
    my @longe;
    for my $x (@$setores) {
      if (!defined $x->{v}) { $sem++; next }
      $tot += $x->{v};
      if (!$x->{perto1}) { $l1 += $x->{v}; push @longe, $x->{codigo_setor} if $x->{v} > 0 }
      $l2 += $x->{v} if !$x->{perto2};
    }
    my $pct = sub ($v) { $tot > 0 ? 0 + sprintf('%.1f', 100 * $v / $tot) : undef };
    $r = {
      codigo_ibge => "$ibge", municipio => $mun->{nome}, uf => $mun->{uf},
      camada => $camada, etapa => $ROTULO_LONGE{$camada},
      escolas_etapa => 0 + $n_mun, escolas_entorno => $n_esc - $n_mun,   # as do município e as de fora dele na conta
      escolas_sem_coordenada => 0 + $n_sem,   # #1087: fora da conta
      teto => $n_sem ? \1 : \0,              # #1087: com escola fora, o número é um teto
      total => 0 + sprintf('%.0f', $tot), longe_1km => 0 + sprintf('%.0f', $l1), longe_2km => 0 + sprintf('%.0f', $l2),
      pct_1km => $pct->($l1), pct_2km => $pct->($l2),
      setores => scalar @$setores, setores_sem_dado => $sem,
      setores_longe => \@longe,
    };
    1;
  } or do { my $err = $@; eval { $dbh->rollback }; die $err };
  return $CACHE_LONGE{$chave} = $r;
}

1;
