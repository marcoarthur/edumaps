package EduMaps::Model::Territorio;
use Mojo::Base -strict, -signatures;
use utf8;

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

1;
