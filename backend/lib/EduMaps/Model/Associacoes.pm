package EduMaps::Model::Associacoes;
use Mojo::Base -strict, -signatures;
use utf8;

# #932, #939, #936, #989: as associações de cultura, esporte e educação em
# volta da escola (CNPJ aberto da Receita Federal localizado pelo CNEFE,
# associacoes-v1), pela distância e sem nota. É a lista do cartão da oficina
# (assessor) e a busca das Relações institucionais (#989). Só o institucional:
# nome, razão social, área, bairro, distância e desde quando (OS-06).
#
# entorno() devolve undef sem a carga. Senão:
#   { escola_sem_ponto, perto (até 30, a até 3 km), total (a até 3 km),
#     longe (até 5, de 3 a 20 km, só com menos de três perto),
#     municipio_total, municipio (até 30 pelo nome, só sem o ponto), edicao }
# A lista dos 3 km nunca é completada com quem está longe: "longe" vem à parte.
# A caixa (&&) usa o índice espacial; 0,04° e 0,25° cobrem 3 e 20 km em
# qualquer latitude do Brasil (#939: 688 ms → 9 ms).
# %o (#989): q (parte do nome, sem acento) e area (cultura, esporte, educacao)
# filtram todas as listas e os totais.

our $RAIO_M  = 3000;
our $LONGE_M = 20000;
our $MAX     = 30;   # a busca do cartão percorre estas; o cartão mostra 10
our $MIN     = 3;    # os três orçamentos (Res. 15/2021, Art. 23)
our %AREAS   = (cultura => 'cultura e arte', esporte => 'esporte', educacao => 'educação');

sub _existe ($dbh) {
  return $dbh->selectrow_array(q{SELECT to_regclass('clean.associacoes') IS NOT NULL})
    && $dbh->selectrow_array('SELECT EXISTS (SELECT 1 FROM clean.associacoes)');
}

sub linha ($class, $r) {
  +{ %$r, area => join(', ', map { $AREAS{$_} // $_ } @{ $r->{areas} }),
     aproximada => ($r->{localizacao} // '') eq 'cep' ? 1 : 0 };
}

my $COLS = q{a.cnpj, coalesce(a.nome_fantasia, a.razao_social) AS nome, a.razao_social, a.areas, a.localizacao,
             a.bairro, to_char(a.data_inicio, 'YYYY') AS desde, a.edicao};

# O filtro do nome e da área: (sql, binds).
sub _filtro (%o) {
  my (@w, @b);
  my $q = $o{q} // '';
  $q =~ s/^\s+|\s+$//g;
  if (length $q) {
    $q =~ s/([%_\\])/\\$1/g;
    push @w, q{contrib.unaccent(lower(coalesce(a.nome_fantasia, '') || ' ' || a.razao_social)) LIKE '%' || contrib.unaccent(lower(?)) || '%'};
    push @b, $q;
  }
  if (defined $o{area} && exists $AREAS{ $o{area} }) {
    push @w, '? = ANY(a.areas)';
    push @b, $o{area};
  }
  return ((join '', map { " AND $_" } @w), @b);
}

sub entorno ($class, $dbh, $inep, %o) {
  return undef unless _existe($dbh);
  my ($F, @fb) = _filtro(%o);
  my $L = sub ($rows) { [ map { $class->linha($_) } @$rows ] };
  my ($mun) = $dbh->selectrow_array(
    'SELECT co_municipio::text FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $inep);
  my ($edicao) = $dbh->selectrow_array('SELECT max(edicao) FROM clean.associacoes');
  my $mun_total = defined $mun
    ? 0 + $dbh->selectrow_array("SELECT count(*) FROM clean.associacoes a WHERE a.codigo_ibge = ?$F", undef, $mun, @fb) : 0;
  my $tem_ponto = $dbh->selectrow_array('SELECT 1 FROM clean.escolas WHERE codigo_inep = ? AND geometry IS NOT NULL', undef, $inep);
  my %r = (escola_sem_ponto => $tem_ponto ? 0 : 1, municipio_total => $mun_total, edicao => $edicao,
           perto => [], total => 0, longe => [], municipio => []);
  unless ($tem_ponto) {
    $r{municipio} = $L->($dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $mun, @fb, $MAX)) if defined $mun;
      SELECT $COLS FROM clean.associacoes a WHERE a.codigo_ibge = ?$F ORDER BY 2, a.cnpj LIMIT ?
      SQL
    return \%r;
  }
  # O raio primeiro (o índice espacial), num CTE materializado, e só depois o
  # nome e a área: com o filtro junto, o planejador trocava o índice por uma
  # varredura da tabela (LXC, a escola mais densa de São Paulo: 687 → 63 ms).
  my $RAIO = sub ($expand, $longe = 0) {
    'WITH e AS (SELECT geometry AS p, geometry::geography AS g FROM clean.escolas WHERE codigo_inep = ? AND geometry IS NOT NULL LIMIT 1), '
    . "a AS MATERIALIZED (SELECT a.*, round(ST_Distance(a.geom::geography, e.g))::int AS distancia_m FROM clean.associacoes a, e "
    . "WHERE a.geom && ST_Expand(e.p, $expand) AND ST_DWithin(a.geom::geography, e.g, ?)"
    . ($longe ? ' AND NOT ST_DWithin(a.geom::geography, e.g, ?)' : '') . ') ';
  };
  $r{perto} = $L->($dbh->selectall_arrayref($RAIO->(0.04) . "SELECT $COLS, a.distancia_m FROM a WHERE true$F ORDER BY distancia_m, a.cnpj LIMIT ?",
    { Slice => {} }, $inep, $RAIO_M, @fb, $MAX));
  $r{total} = 0 + $dbh->selectrow_array($RAIO->(0.04) . "SELECT count(*) FROM a WHERE true$F", undef, $inep, $RAIO_M, @fb);
  if ($r{total} < $MIN) {
    $r{longe} = $L->($dbh->selectall_arrayref($RAIO->(0.25, 1) . "SELECT $COLS, a.distancia_m FROM a WHERE true$F ORDER BY distancia_m, a.cnpj LIMIT 5",
      { Slice => {} }, $inep, $LONGE_M, $RAIO_M, @fb));
  }
  return \%r;
}

# A associação da base pelo CNPJ (14 dígitos), com a área, ou undef.
sub por_cnpj ($class, $dbh, $cnpj) {
  return undef unless defined $cnpj && $cnpj =~ /^\d{14}$/ && _existe($dbh);
  my $r = $dbh->selectrow_hashref(qq{SELECT $COLS, a.natureza_juridica, a.versao FROM clean.associacoes a WHERE a.cnpj = ?}, undef, $cnpj);
  return $r ? $class->linha($r) : undef;
}

1;
