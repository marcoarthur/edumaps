package EduMaps::Model::Mural::Rede;
use Mojo::Base -strict, -signatures;
use utf8;
use Time::Piece ();
use constant ONE_DAY => 86_400;   # segundos (sem Time::Seconds, fora do cpanfile)
use List::Util ();
use Mojo::JSON ();

# #961 (épico #962, MP-05): a secretaria e o Mural das suas escolas.
#
#   * ver: o Mural de todas as escolas da rede (o painel e o feed do
#     território), com login, inclusive o que está fora do ar;
#   * suspender: uma escola ou a rede inteira. Tira tudo do ar e não apaga
#     nada; retomar devolve o que estava publicado;
#   * o modo período eleitoral: a rede liga, com as datas, e o Mural das suas
#     escolas sai do ar no período, inclusive o que já estava publicado (Lei
#     9.504/1997, art. 73, VI, "b"; se o Mural é publicidade institucional
#     fica a confirmar com o jurídico). O produto lembra quando o período se
#     aproxima (proxima_eleicao); não liga sozinho.
#
# A rede é a chave de clean.rede_vinculos: (tp_dependencia, co_municipio). A
# escola pertence à rede do seu Censo mais recente.

our $LEMBRAR_DIAS = 90;    # o lembrete aparece 90 dias antes do período sugerido
our $POR_PAGINA   = 20;

my $HOJE_SQL = q{(now() AT TIME ZONE 'America/Sao_Paulo')::date};

sub _data_br ($v) { defined $v && $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : undef }

sub hoje ($class, $dbh) { ($dbh->selectrow_array("SELECT ${HOJE_SQL}::text"))[0] }

# ---------------------------------------------------------------------------
# A eleição: o produto lembra, não liga
# ---------------------------------------------------------------------------

# A próxima eleição da esfera da rede, a partir de $hoje (AAAA-MM-DD):
# municipal (rede municipal, anos múltiplos de 4: 2024, 2028) ou geral
# (rede estadual: 2026, 2030). 1º turno no primeiro domingo de outubro; o
# período sugerido vai de três meses antes do 1º turno ao último domingo de
# outubro (o 2º turno, onde houver). A rede confere e ajusta as datas.
sub proxima_eleicao ($class, $dep, $hoje) {
  my ($y) = $hoje =~ /^(\d{4})/;
  my $resto = $dep == 3 ? 0 : 2;
  $y++ while $y % 4 != $resto;
  for (1 .. 2) {
    my $out1 = Time::Piece->strptime("$y-10-01", '%Y-%m-%d');
    my $turno1 = $out1 + ONE_DAY * ((7 - $out1->_wday) % 7);
    my $out31 = Time::Piece->strptime("$y-10-31", '%Y-%m-%d');
    my $turno2 = $out31 - ONE_DAY * $out31->_wday;
    my $inicio = sprintf '%04d-07-%02d', $y, $turno1->mday;
    if ($turno2->ymd ge $hoje) {
      return {
        ano => 0 + $y, esfera => ($dep == 3 ? 'municipal' : 'estadual e federal'),
        primeiro_turno => $turno1->ymd, inicio => $inicio, fim => $turno2->ymd,
      };
    }
    $y += 4;
  }
  return undef;
}

# ---------------------------------------------------------------------------
# Fora do ar
# ---------------------------------------------------------------------------

# undef (no ar) ou { motivo => 'suspensa'|'eleitoral', texto, ate? }.
sub fora_do_ar ($class, $dbh, $inep) {
  return undef unless defined $inep && $inep =~ /^\d{1,8}$/;
  my $r = $dbh->selectrow_hashref(<<~"SQL", undef, $inep, $inep);
    WITH e AS (
      SELECT tp_dependencia, co_municipio FROM clean.censo_escolas
       WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    )
    SELECT EXISTS (SELECT 1 FROM clean.mural_suspensoes s, e
                    WHERE s.retomada_em IS NULL AND s.tp_dependencia = e.tp_dependencia
                      AND s.co_municipio = e.co_municipio AND (s.cod_inep IS NULL OR s.cod_inep = ?)) AS suspensa,
           (SELECT max(p.fim)::text FROM clean.mural_periodos_eleitorais p, e
             WHERE p.cancelado_em IS NULL AND p.tp_dependencia = e.tp_dependencia
               AND p.co_municipio = e.co_municipio AND $HOJE_SQL BETWEEN p.inicio AND p.fim) AS eleitoral_ate
    SQL
  return undef unless $r;
  return { motivo => 'suspensa',
           texto  => 'O Mural desta escola está suspenso pela secretaria de educação. Nada foi apagado.' } if $r->{suspensa};
  if (defined $r->{eleitoral_ate}) {
    my $ate = _data_br($r->{eleitoral_ate});
    return { motivo => 'eleitoral', ate => $ate,
             texto  => "O Mural desta escola está fora do ar no período eleitoral, até $ate, por decisão da secretaria de educação "
                     . '(Lei 9.504/1997, art. 73, VI, "b"). Nada foi apagado.' };
  }
  return undef;
}

# ---------------------------------------------------------------------------
# O painel da rede e o feed do território
# ---------------------------------------------------------------------------

sub _suspensoes ($dbh, $chaves) {
  my %s;
  for my $k (@$chaves) {
    my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, @$k);
      SELECT s.id, s.cod_inep, s.motivo, s.suspensa_em::text AS suspensa_em, g.nome AS suspensa_por
        FROM clean.mural_suspensoes s LEFT JOIN clean.gestores g ON g.id = s.suspensa_por
       WHERE s.retomada_em IS NULL AND s.tp_dependencia = ? AND s.co_municipio = ?
      SQL
    $s{"$k->[0]:$k->[1]"}{ $_->{cod_inep} // 'rede' } = $_ for @$rows;
  }
  return \%s;
}

sub _periodos ($dbh, $dep, $mun) {
  $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $dep, $mun);
    SELECT p.id, p.inicio::text AS inicio, p.fim::text AS fim, p.definido_em::text AS definido_em, g.nome AS definido_por,
           ($HOJE_SQL BETWEEN p.inicio AND p.fim) AS vigente
      FROM clean.mural_periodos_eleitorais p LEFT JOIN clean.gestores g ON g.id = p.definido_por
     WHERE p.cancelado_em IS NULL AND p.tp_dependencia = ? AND p.co_municipio = ? AND p.fim >= $HOJE_SQL
     ORDER BY p.inicio
    SQL
}

# $vinculos: rede_vinculos_ativos; $escolas: rede_escolas (cod_inep, nome,
# co_municipio, dependencia...). $hoje só para os testes do lembrete.
sub painel ($class, $dbh, $vinculos, $escolas, $hoje = undef) {
  $hoje //= $class->hoje($dbh);
  my @chaves = map { [ 0 + $_->{tp_dependencia}, 0 + $_->{co_municipio} ] } @$vinculos;
  my $susp = _suspensoes($dbh, \@chaves);
  my @redes;
  for my $v (@$vinculos) {
    my ($dep, $mun) = (0 + $v->{tp_dependencia}, 0 + $v->{co_municipio});
    my $per = _periodos($dbh, $dep, $mun);
    $_->{vigente} = $_->{vigente} ? \1 : \0 for @$per;
    my $el  = $class->proxima_eleicao($dep, $hoje);
    my $lembrete;
    if ($el && !grep { $_->{inicio} le $el->{fim} && $_->{fim} ge $el->{inicio} } @$per) {
      my $avisar = (Time::Piece->strptime($el->{inicio}, '%Y-%m-%d') - ONE_DAY * $LEMBRAR_DIAS)->ymd;
      $lembrete = sprintf 'A eleição %s de %d é em %s (1º turno). O período eleitoral sugerido começa em %s: '
        . 'se a rede entende que o Mural é publicidade institucional, ligue o modo período eleitoral.',
        $el->{esfera}, $el->{ano}, _data_br($el->{primeiro_turno}), _data_br($el->{inicio})
        if $hoje ge $avisar;
    }
    my $s = $susp->{"$dep:$mun"}{rede};
    push @redes, {
      tp_dependencia => $dep, co_municipio => $mun, dependencia => $v->{dependencia}, municipio => $v->{municipio}, uf => $v->{uf},
      suspensa  => $s ? { motivo => $s->{motivo}, em => $s->{suspensa_em}, por => $s->{suspensa_por} } : undef,
      periodos  => $per,
      proxima_eleicao => $el,
      lembrete  => $lembrete,
    };
  }
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  my %pub = map { ($_->[0] => 0 + $_->[1]) } @{ $dbh->selectall_arrayref(
    q{SELECT cod_inep, count(*) FROM clean.mural_entradas WHERE cod_inep = ANY(?) AND estado = 'publicado' GROUP BY 1},
    undef, \@ineps) };
  my %chave = map { ($_->[0] => [ @$_[1, 2] ]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, \@ineps) };
    SELECT DISTINCT ON (co_entidade) co_entidade, tp_dependencia, co_municipio
      FROM clean.censo_escolas WHERE co_entidade = ANY(?) ORDER BY co_entidade, nu_ano_censo DESC
    SQL
  my %eleit = map { ("$_->{tp_dependencia}:$_->{co_municipio}" => (grep { ${ $_->{vigente} } } @{ $_->{periodos} }) ? 1 : 0) } @redes;
  my @esc = map {
    my $k = join ':', @{ $chave{ $_->{cod_inep} } // [ 0, 0 ] };
    my $se = $susp->{$k}{ $_->{cod_inep} };
    my $fora = $se ? 'suspensa' : $susp->{$k}{rede} ? 'rede_suspensa' : $eleit{$k} ? 'eleitoral' : undef;
    my ($dep, $mun) = @{ $chave{ $_->{cod_inep} } // [ 0, 0 ] };
    +{ cod_inep => 0 + $_->{cod_inep}, nome => $_->{nome}, municipio => $_->{municipio},
       tp_dependencia => 0 + $dep, co_municipio => 0 + $mun,
       publicados => $pub{ $_->{cod_inep} } // 0,
       suspensa => $se ? { motivo => $se->{motivo}, em => $se->{suspensa_em}, por => $se->{suspensa_por} } : undef,
       fora_do_ar => $fora };
  } @$escolas;
  return {
    redes => \@redes, escolas => \@esc,
    totais => { escolas => scalar @esc, com_mural => scalar(grep { $_->{publicados} } @esc),
                publicados => List::Util::sum0(map { $_->{publicados} } @esc),
                fora_do_ar => scalar(grep { defined $_->{fora_do_ar} } @esc) },
  };
}

# O feed do território: as entradas publicadas das escolas da rede, a mais
# recente primeiro, inclusive as que estão fora do ar (a rede vê tudo).
sub territorio ($class, $dbh, $escolas, $pagina = 1) {
  $pagina = 1 unless defined $pagina && $pagina =~ /^\d+$/ && $pagina > 0;
  my %nome = map { ($_->{cod_inep} => $_->{nome}) } @$escolas;
  my @ineps = map { 0 + $_ } keys %nome;
  my ($total) = $dbh->selectrow_array(
    q{SELECT count(*) FROM clean.mural_entradas WHERE cod_inep = ANY(?) AND estado = 'publicado'}, undef, \@ineps);
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@ineps, $POR_PAGINA, ($pagina - 1) * $POR_PAGINA);
    SELECT cod_inep, tipo, conteudo::text AS conteudo, publicado_em::text AS publicado_em
      FROM clean.mural_entradas WHERE cod_inep = ANY(?) AND estado = 'publicado'
     ORDER BY publicado_em DESC, id DESC LIMIT ? OFFSET ?
    SQL
  my @ent = map {
    my $c = eval { Mojo::JSON::decode_json($_->{conteudo}) } // {};
    +{ cod_inep => 0 + $_->{cod_inep}, escola => $nome{ $_->{cod_inep} }, tipo => $_->{tipo},
       rotulo => ($EduMaps::Model::Mural::TIPOS{ $_->{tipo} } // {})->{rotulo} // $_->{tipo},
       titulo => $c->{titulo}, publicado_em => $_->{publicado_em} };
  } @$rows;
  return { pagina => 0 + $pagina, por_pagina => $POR_PAGINA, total => 0 + $total, entradas => \@ent };
}

# ---------------------------------------------------------------------------
# Suspender, retomar, o período eleitoral
# ---------------------------------------------------------------------------

# undef (ok) ou [status, erro].
sub suspender ($class, $dbh, $gid, $dep, $mun, $inep, $motivo) {
  $motivo = '' unless defined $motivo && !ref $motivo;
  $motivo =~ s/^\s+|\s+$//g;
  return [ 400, 'Escreva o motivo da suspensão (10 a 500 caracteres).' ] if length $motivo < 10 || length $motivo > 500;
  my $ok = eval {
    $dbh->do(q{INSERT INTO clean.mural_suspensoes (tp_dependencia, co_municipio, cod_inep, motivo, suspensa_por) VALUES (?, ?, ?, ?, ?)},
      undef, $dep, $mun, $inep, $motivo, $gid);
    1;
  };
  return [ 409, defined $inep ? 'O Mural desta escola já está suspenso.' : 'O Mural da rede já está suspenso.' ] unless $ok;
  return undef;
}

sub retomar ($class, $dbh, $gid, $dep, $mun, $inep) {
  my $n = $dbh->do(<<~'SQL', undef, $gid, $dep, $mun, $inep, $inep);
    UPDATE clean.mural_suspensoes SET retomada_em = now(), retomada_por = ?
     WHERE retomada_em IS NULL AND tp_dependencia = ? AND co_municipio = ?
       AND ((?::bigint IS NULL AND cod_inep IS NULL) OR cod_inep = ?)
    SQL
  return $n > 0 ? undef : [ 404, 'Não há suspensão ativa.' ];
}

# Liga o modo período eleitoral (substitui o período ainda não encerrado).
sub periodo_definir ($class, $dbh, $gid, $dep, $mun, $inicio, $fim) {
  for ($inicio, $fim) {
    return [ 400, 'Informe o início e o fim (AAAA-MM-DD).' ] unless defined $_ && !ref $_ && /^\d{4}-\d{2}-\d{2}$/;
  }
  my $ok = eval { ($dbh->selectrow_array('SELECT ?::date <= ?::date', undef, $inicio, $fim))[0] };
  return [ 400, 'Data inexistente.' ] if $@;
  return [ 400, 'O fim não pode ser antes do início.' ] unless $ok;
  my ($dias, $passado) = $dbh->selectrow_array("SELECT ?::date - ?::date, ?::date < $HOJE_SQL", undef, $fim, $inicio, $fim);
  return [ 400, 'O período não pode passar de 200 dias.' ] if $dias > 200;
  return [ 400, 'O período já terminou.' ] if $passado;
  $dbh->begin_work;
  $dbh->do(<<~"SQL", undef, $gid, $dep, $mun);
    UPDATE clean.mural_periodos_eleitorais SET cancelado_em = now(), cancelado_por = ?
     WHERE cancelado_em IS NULL AND tp_dependencia = ? AND co_municipio = ? AND fim >= $HOJE_SQL
    SQL
  $dbh->do(q{INSERT INTO clean.mural_periodos_eleitorais (tp_dependencia, co_municipio, inicio, fim, definido_por) VALUES (?, ?, ?, ?, ?)},
    undef, $dep, $mun, $inicio, $fim, $gid);
  $dbh->commit;
  return undef;
}

sub periodo_cancelar ($class, $dbh, $gid, $dep, $mun) {
  my $n = $dbh->do(<<~"SQL", undef, $gid, $dep, $mun);
    UPDATE clean.mural_periodos_eleitorais SET cancelado_em = now(), cancelado_por = ?
     WHERE cancelado_em IS NULL AND tp_dependencia = ? AND co_municipio = ? AND fim >= $HOJE_SQL
    SQL
  return $n > 0 ? undef : [ 404, 'Não há período eleitoral ligado.' ];
}

1;
