package EduMaps::Model::Territorio;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(decode_json);
use List::Util ();

# #690 (épico #689, o contexto do IDEB): leitura da escola no território
# (analytics.escola_territorio, versão `contexto-v1`). A materialização é da
# task `refresh_escola_territorio` (analytics.refresh_escola_territorio());
# este modelo nunca escreve.
#
# O setor é a leitura do TGI (o setor censitário que contém a escola). A área
# de influência arealizada continua em clean.escola_entorno_socioeconomico e
# entra aqui como alternativa: onde não foi calculada, `area.calculada` é
# falso (#154: ausência não é zero).

our $VERSAO = 'contexto-v1';
our @INDICADORES = qw(renda_media pct_branca pct_preta pct_parda pct_indigena
                      pct_analfabeto_15mais pct_esgoto_inadequado pct_agua_sem_rede);
our $RAIO_AREA = 1000;   # o raio do bloco B do IVET (influencia-v1)

sub _num ($v) { defined $v ? 0 + $v : undef }

sub _linha ($r) {
  return {
    co_entidade      => "$r->{co_entidade}",
    ano_censo        => 0 + $r->{nu_ano_censo},
    codigo_ibge      => $r->{codigo_ibge},
    codigo_setor     => $r->{codigo_setor},
    motivo_sem_setor => $r->{motivo_sem_setor},
    setor_suprimido  => defined $r->{setor_suprimido} ? ($r->{setor_suprimido} ? \1 : \0) : undef,
    situacao_setor   => $r->{situacao_setor},
    pop_total        => _num($r->{pop_total}),
    (map { ($_ => _num($r->{$_})) } @INDICADORES),
    versao           => $r->{versao},
  };
}

# A escola no território: o setor e os indicadores (ano mais recente
# materializado) e a área de influência, quando calculada. undef: a escola
# não foi materializada.
sub escola ($class, $dbh, $co_entidade) {
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $co_entidade);
    SELECT * FROM analytics.escola_territorio WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  return undef unless $r;
  my $l = _linha($r);
  my $a = $dbh->selectrow_hashref(<<~'SQL', undef, $co_entidade, $RAIO_AREA);
    SELECT raio_m, cobertura_pct, renda_resp_media, pct_preto_pardo, pct_analfabeto, pct_esgoto_inadequado, pct_agua_sem_rede, versao
      FROM clean.escola_entorno_socioeconomico
     WHERE co_entidade = ? AND raio_m = ?
     ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  $l->{area} = $a
    ? { calculada => \1, raio_m => 0 + $a->{raio_m}, cobertura_pct => _num($a->{cobertura_pct}),
        renda_media => _num($a->{renda_resp_media}), pct_preto_pardo => _num($a->{pct_preto_pardo}),
        pct_analfabeto_15mais => _num($a->{pct_analfabeto}), pct_esgoto_inadequado => _num($a->{pct_esgoto_inadequado}),
        pct_agua_sem_rede => _num($a->{pct_agua_sem_rede}), versao => $a->{versao} }
    : { calculada => \0, raio_m => $RAIO_AREA };
  return $l;
}

# As escolas da rede municipal (dependência 3) de um município, com o setor
# e os indicadores: a base da síntese da #691. Ano: o mais recente
# materializado para o município.
sub rede ($class, $dbh, $codigo_ibge, $ano = undef) {
  ($ano) = $dbh->selectrow_array(
    'SELECT max(nu_ano_censo) FROM analytics.escola_territorio WHERE codigo_ibge = ?', undef, "$codigo_ibge")
    unless defined $ano;
  return { ano_censo => undef, versao => $VERSAO, escolas => [], resumo => { escolas => 0 } } unless defined $ano;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$codigo_ibge", $ano);
    SELECT t.*
      FROM analytics.escola_territorio t
      JOIN clean.censo_escolas e ON e.co_entidade = t.co_entidade AND e.nu_ano_censo = t.nu_ano_censo
     WHERE t.codigo_ibge = ? AND t.nu_ano_censo = ? AND e.tp_dependencia = 3
     ORDER BY t.co_entidade
    SQL
  my @esc = map { _linha($_) } @$rows;
  my %motivo;
  $motivo{ $_->{motivo_sem_setor} }++ for grep { $_->{motivo_sem_setor} } @esc;
  return {
    ano_censo => 0 + $ano, versao => $VERSAO, escolas => \@esc,
    resumo => { escolas => scalar @esc, com_setor => scalar(grep { $_->{codigo_setor} } @esc), sem_setor => \%motivo },
  };
}

# #693 (épico #689): o mapa da rede no território. Os setores do município
# (polígonos simplificados) coloridos por um indicador, em 5 classes pelos
# quintis do município, e as escolas da rede municipal com a classe do IDEB
# da etapa (abaixo da média da rede / na média ou acima / sem IDEB), como nos
# mapas do TGI. Acima de $LIMITE_SETORES setores (as capitais grandes), só os
# setores onde há escola da rede, com `recorte = setores_das_escolas`.
our $LIMITE_SETORES = 5000;
our %ETAPA_IDEB = (anos_iniciais => 'fundamental_i', anos_finais => 'fundamental_ii', medio => 'ensino_medio');
# #826: a dependência da rede do mapa (a municipal, sem pedir, ou a estadual).
our %TP_REDE = (municipal => 3, estadual => 2);
my $COR_TOTAL = 'c.cor_branca + c.cor_preta + c.cor_amarela + c.cor_parda + c.cor_indigena';
my $AGUA_TOTAL = 'c.dom_agua_rede + c.dom_agua_poco_profundo + c.dom_agua_poco_raso + c.dom_agua_nascente + c.dom_agua_carro_pipa + c.dom_agua_chuva + c.dom_agua_rio + c.dom_agua_outra';
our %INDICADOR_SQL = (
  renda_media           => 'c.rend_media::float',
  pct_preta             => "c.cor_preta::float / NULLIF($COR_TOTAL, 0)",
  pct_analfabeto_15mais => 'c.alf_nao_sabe_15mais::float / NULLIF(c.alf_sabe_15mais + c.alf_nao_sabe_15mais, 0)',
  pct_esgoto_inadequado => '(c.dom_esgoto_fossa_rudimentar + c.dom_esgoto_vala + c.dom_esgoto_rio + c.dom_esgoto_inexistente)::float'
                         . ' / NULLIF(c.dom_esgoto_rede + c.dom_esgoto_fossa_septica_rede + c.dom_esgoto_fossa_septica + c.dom_esgoto_fossa_rudimentar'
                         . ' + c.dom_esgoto_vala + c.dom_esgoto_rio + c.dom_esgoto_outra + c.dom_esgoto_inexistente, 0)',
  pct_agua_sem_rede     => "(($AGUA_TOTAL) - c.dom_agua_rede)::float / NULLIF($AGUA_TOTAL, 0)",
);
my %CACHE_MAPA;

# #827 (GE-03): as divisões do IBGE no mapa da rede (analytics.mv_divisao_municipio).
# A área ganha cor com $MINIMO_AREA escolas com IDEB ou mais; a cor é a parte
# delas abaixo da média da rede, em quebras fixas de 20 pontos.
our $MINIMO_AREA = 8;
our @NIVEIS = qw(distrito subdistrito bairro);
our %ROTULO_NIVEL = (distrito => 'Distritos', subdistrito => 'Subdistritos', bairro => 'Bairros');
our %COLUNA_NIVEL = (distrito => 'cd_dist', subdistrito => 'cd_subdist', bairro => 'cd_bairro');

# O quantil p (interpolação linear) de uma lista ordenada.
sub _quantil ($p, @v) {
  return undef unless @v;
  my $k = ($#v) * $p;
  my ($f, $c) = (int $k, int($k) + ($k > int $k ? 1 : 0));
  return $v[$f] + ($v[$c] - $v[$f]) * ($k - $f);
}

sub mapa ($class, $dbh, $codigo_ibge, $etapa, $indicador, $rede = 'municipal', $nivel = undef) {
  my $k = join '|', $codigo_ibge, $etapa, $indicador, $LIMITE_SETORES, $rede, $nivel // '', $MINIMO_AREA;
  my $c = $CACHE_MAPA{$k};
  return $c->[1] if $c && time - $c->[0] < 600;

  my ($censo, $uf) = $dbh->selectrow_array(
    'SELECT nu_ano_censo, sg_uf FROM clean.censo_escolas WHERE co_municipio = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $codigo_ibge);
  return undef unless $censo;
  my ($edicao) = $dbh->selectrow_array(
    'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND ideb_observado IS NOT NULL',
    undef, $ETAPA_IDEB{$etapa}, $uf);

  my $escolas = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ETAPA_IDEB{$etapa}, $edicao, $censo, $codigo_ibge, $TP_REDE{$rede});
    SELECT e.co_entidade::text AS co_entidade, e.no_entidade AS escola, e.latitude::float AS lat, e.longitude::float AS lon,
           i.ideb, t.codigo_setor, t.motivo_sem_setor, t.renda_media::float AS renda_media, t.pct_preta::float AS pct_preta,
           t.pct_analfabeto_15mais::float AS pct_analfabeto_15mais, t.pct_esgoto_inadequado::float AS pct_esgoto_inadequado,
           t.pct_agua_sem_rede::float AS pct_agua_sem_rede,
           EXISTS (SELECT 1 FROM clean.escola_influencia b WHERE b.co_entidade = e.co_entidade AND b.raio_m = 1000) AS area_1km,
           d.cd_dist, d.cd_subdist, d.cd_bairro
      FROM clean.censo_escolas e
      LEFT JOIN LATERAL (SELECT avg(ideb_observado)::float AS ideb FROM clean.ideb_notas_escolas
                          WHERE id_escola = e.co_entidade AND etapa = ? AND ano = ? AND ideb_observado IS NOT NULL) i ON true
      LEFT JOIN analytics.escola_territorio t ON t.co_entidade = e.co_entidade AND t.nu_ano_censo = e.nu_ano_censo
      LEFT JOIN clean.setor_divisao d ON d.codigo_setor = t.codigo_setor
     WHERE e.nu_ano_censo = ? AND e.co_municipio = ? AND e.tp_dependencia = ? AND e.tp_situacao_funcionamento = 1
     ORDER BY e.co_entidade
    SQL
  my @com = grep { defined $_->{ideb} } @$escolas;
  my $media = @com ? (List::Util::sum0(map { $_->{ideb} } @com) / @com) : undef;
  for my $e (@$escolas) {
    # a classe pela média sem arredondar (o arredondamento é só da exibição)
    $e->{classe} = !defined $e->{ideb} ? 'sem_ideb' : $e->{ideb} < $media ? 'abaixo' : 'media_ou_acima';
    $e->{ideb} = defined $e->{ideb} ? 0 + sprintf('%.1f', $e->{ideb}) : undef;
    $e->{area_1km} = $e->{area_1km} ? \1 : \0;
  }
  # #827: o IDEB em quintis da rede (1 = o quinto mais baixo); no corte, a
  # escola fica na classe de baixo.
  my @ideb_ord = sort { $a <=> $b } map { $_->{ideb} } @com;
  my @cortes_ideb = map { _quantil($_, @ideb_ord) } (0.2, 0.4, 0.6, 0.8);
  for my $e (@$escolas) {
    next unless defined $e->{ideb};
    my $i = 1; $i++ while $i <= 4 && $e->{ideb} > $cortes_ideb[$i - 1];
    $e->{quintil} = $i;
  }
  my $divisoes = _divisoes($dbh, $codigo_ibge, $escolas, $nivel);

  my ($n_setores) = $dbh->selectrow_array(
    'SELECT count(*) FROM clean.malha_setor_censitario WHERE codigo_ibge = ?', undef, "$codigo_ibge");
  my $recorte = $n_setores > $LIMITE_SETORES ? 'setores_das_escolas' : 'municipio';
  my @setores_esc = do { my %u; grep { defined && !$u{$_}++ } map { $_->{codigo_setor} } @$escolas };
  my $expr = $INDICADOR_SQL{$indicador};
  my $filtro = $recorte eq 'municipio' ? 'm.codigo_ibge = ?' : 'm.codigo_setor = ANY(?)';
  my $setores = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $recorte eq 'municipio' ? "$codigo_ibge" : \@setores_esc);
    SELECT m.codigo_setor, ($expr) AS valor,
           ST_AsGeoJSON(ST_SimplifyPreserveTopology(m.geometry, 0.0001), 5) AS geom
      FROM clean.malha_setor_censitario m
      LEFT JOIN clean.censo2022_setor c ON c.codigo_setor = m.codigo_setor
     WHERE $filtro
    SQL
  my @vals = sort { $a <=> $b } grep { defined } map { $_->{valor} } @$setores;
  my @cortes = map { _quantil($_, @vals) } (0.2, 0.4, 0.6, 0.8);
  my $classe = sub ($v) {
    return undef unless defined $v && @vals;
    my $i = 1; $i++ while $i <= 4 && $v > $cortes[$i - 1]; return $i;
  };
  my $r = {
    codigo_ibge => "$codigo_ibge", etapa => $etapa, indicador => $indicador, rede => $rede, versao => $VERSAO,
    edicao_ideb => (defined $edicao ? 0 + $edicao : undef), media_ideb => (defined $media ? 0 + sprintf('%.2f', $media) : undef),
    recorte => $recorte, n_setores_municipio => 0 + $n_setores, limite_setores => $LIMITE_SETORES,
    cortes => [ map { defined $_ ? 0 + sprintf('%.4f', $_) : undef } @cortes ],
    cortes_ideb => [ map { defined $_ ? 0 + sprintf('%.2f', $_) : undef } @cortes_ideb ],
    divisoes => $divisoes,
    escolas => $escolas,
    resumo => {
      abaixo => scalar(grep { $_->{classe} eq 'abaixo' } @$escolas),
      media_ou_acima => scalar(grep { $_->{classe} eq 'media_ou_acima' } @$escolas),
      sem_ideb => scalar(grep { $_->{classe} eq 'sem_ideb' } @$escolas),
      sem_setor => scalar(grep { !$_->{codigo_setor} } @$escolas),
    },
    setores => { type => 'FeatureCollection', features => [ map { {
      type => 'Feature', geometry => decode_json($_->{geom}),
      properties => { codigo_setor => $_->{codigo_setor}, valor => (defined $_->{valor} ? 0 + sprintf('%.4f', $_->{valor}) : undef),
                      classe => $classe->($_->{valor}) },
    } } @$setores ] },
  };
  delete @{$_}{qw(cd_dist cd_subdist cd_bairro)} for @$escolas;
  $CACHE_MAPA{$k} = [time, $r];
  return $r;
}

# #827: os níveis de divisão do município, com as contagens, e as áreas do
# nível escolhido (ou do padrão: o que tem mais áreas com cor; no empate, o
# de menos áreas). undef quando o município não se divide.
sub _divisoes ($dbh, $codigo_ibge, $escolas, $pedido) {
  my $areas = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$codigo_ibge");
    SELECT nivel, codigo, nome, n_setores, setores_municipio, geojson
      FROM analytics.mv_divisao_municipio WHERE codigo_ibge = ? ORDER BY nivel, nome
    SQL
  return divisoes_das_areas($areas, $escolas, $pedido);
}

# A conta, sem banco (os testes chamam direto): $areas são as linhas da MV;
# cada escola traz cd_dist, cd_subdist e cd_bairro, o ideb e a classe.
sub divisoes_das_areas ($areas, $escolas, $pedido = undef) {
  return undef unless @$areas;
  my (%por_nivel, @niveis);
  push @{ $por_nivel{$_->{nivel}} }, $_ for @$areas;
  for my $nv (grep { $por_nivel{$_} } @NIVEIS) {
    my $col = $COLUNA_NIVEL{$nv};
    my %conta;
    for my $e (@$escolas) {
      my $cod = $e->{$col} // next;
      my $c = $conta{$cod} //= { n_escolas => 0, n_ideb => 0, abaixo => 0 };
      $c->{n_escolas}++;
      next unless defined $e->{ideb};
      $c->{n_ideb}++;
      $c->{abaixo}++ if $e->{classe} eq 'abaixo';
    }
    my @lista;
    for my $ar (@{ $por_nivel{$nv} }) {
      my $c = $conta{$ar->{codigo}} // { n_escolas => 0, n_ideb => 0, abaixo => 0 };
      my $cor = $c->{n_ideb} >= $MINIMO_AREA;
      my $prop = $c->{n_ideb} ? $c->{abaixo} / $c->{n_ideb} : undef;
      push @lista, { %$ar, %$c, prop_abaixo => (defined $prop ? 0 + sprintf('%.4f', $prop) : undef),
                     colorida => $cor ? \1 : \0,
                     classe => ($cor ? List::Util::min(5, 1 + int($prop * 5)) : undef) };
    }
    my $cobertos = List::Util::sum0(map { $_->{n_setores} } @lista);
    push @niveis, { nivel => $nv, rotulo => $ROTULO_NIVEL{$nv}, n_areas => scalar(@lista),
                    n_coloridas => scalar(grep { ${ $_->{colorida} } } @lista),
                    cobertura => 0 + sprintf('%.3f', $cobertos / ($lista[0]{setores_municipio} || 1)),
                    _areas => \@lista };
  }
  my ($padrao) = sort { $b->{n_coloridas} <=> $a->{n_coloridas} || $a->{n_areas} <=> $b->{n_areas} } @niveis;
  my ($escolhido) = grep { defined $pedido && $_->{nivel} eq $pedido } @niveis;
  $escolhido //= $padrao;
  my $col = $COLUNA_NIVEL{ $escolhido->{nivel} };
  my %nome = map { $_->{codigo} => $_->{nome} } @{ $escolhido->{_areas} };
  $_->{area} = defined $_->{$col} ? $nome{ $_->{$col} } : undef for @$escolas;
  my $features = [ map { {
    type => 'Feature', geometry => decode_json($_->{geojson}),
    properties => { codigo => $_->{codigo}, nome => $_->{nome}, n_escolas => $_->{n_escolas}, n_ideb => $_->{n_ideb},
                    abaixo => $_->{abaixo}, prop_abaixo => $_->{prop_abaixo}, colorida => $_->{colorida}, classe => $_->{classe} },
  } } @{ $escolhido->{_areas} } ];
  delete $_->{_areas} for @niveis;
  return { nivel => $escolhido->{nivel}, padrao => $padrao->{nivel}, minimo => $MINIMO_AREA,
           niveis => \@niveis, areas => { type => 'FeatureCollection', features => $features } };
}

1;
