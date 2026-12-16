package EduMaps::Model::IdebInse;
use Mojo::Base -strict, -signatures;
use utf8;

# #825 (GE-01, PR 2): o IDEB da rede contra o esperado pelo INSE. Entre as
# redes da UF (a municipal ou a estadual de cada município), a reta de
# mínimos quadrados do IDEB médio contra o INSE médio, por etapa. O resíduo,
# em pontos do IDEB, diz quanto a rede está acima ou abaixo do que o nível
# socioeconômico dos seus alunos sugere.
#
# * Cada rede é um ponto, sem peso: a pergunta é sobre a rede, não sobre o
#   aluno.
# * O IDEB da rede é o oficial do INEP (clean.ideb_redes, #921); sem ele, a
#   média das escolas. O INSE é a média das escolas da rede que têm IDEB na
#   etapa, na edição mais recente da UF, e INSE (a edição mais recente de cada
#   escola).
# * Entra a rede com $MIN_ESCOLAS escolas com os dois; a reta, com $MIN_REDES
#   redes.
# * O resíduo NÃO é efeito da gestão: o INSE é um controle só, e o que sobra
#   mistura a gestão com tudo o que o INSE não mede.

our $MIN_ESCOLAS = 3;
our $MIN_REDES   = 10;
our @HISTORICO = (
  { versao => 'ideb-inse-uf-v2', data => '2026-12-16', mudou => 'O IDEB de cada rede é o oficial do INEP (divulgado por município e rede), não mais a média das escolas; a média só onde o INEP não divulga a rede. O INSE segue a média das escolas da rede com IDEB e INSE, e a regra de entrada (3 escolas) e a da reta (10 redes) não mudam (#921).' },
  { versao => 'ideb-inse-uf-v1', data => '2026-12-10', mudou => 'A reta de mínimos quadrados do IDEB médio das redes da UF contra o INSE médio das mesmas escolas, por etapa e por rede (municipal ou estadual); o resíduo em pontos do IDEB; a rede com 3 escolas ou mais com IDEB e INSE; a reta com 10 redes ou mais (#825).' },
);
our $VERSAO = $HISTORICO[0]{versao};

my %ETAPA = (anos_iniciais => 'fundamental_i', anos_finais => 'fundamental_ii', medio => 'ensino_medio');
my %REDE  = (municipal => 'municipal%', estadual => 'estadual%');
my %CACHE;

# A reta e o resíduo de cada município, sem banco (os testes chamam direto).
# $pontos: { cod => { ideb, inse, escolas } }.
sub ajustar ($class, $pontos) {
  my @c = sort grep { ($pontos->{$_}{escolas} // 0) >= $MIN_ESCOLAS } keys %$pontos;
  my $n = @c;
  my $r = { versao => $VERSAO, n => $n, min_escolas => $MIN_ESCOLAS, min_redes => $MIN_REDES, municipios => {} };
  return $r if $n < $MIN_REDES;
  my ($sx, $sy) = (0, 0);
  for (@c) { $sx += $pontos->{$_}{inse}; $sy += $pontos->{$_}{ideb} }
  my ($mx, $my) = ($sx / $n, $sy / $n);
  my ($sxx, $sxy, $syy) = (0, 0, 0);
  for (@c) {
    my ($dx, $dy) = ($pontos->{$_}{inse} - $mx, $pontos->{$_}{ideb} - $my);
    $sxx += $dx * $dx; $sxy += $dx * $dy; $syy += $dy * $dy;
  }
  return $r unless $sxx > 0;
  my $b = $sxy / $sxx;
  my $a = $my - $b * $mx;
  my $sse = 0;
  for my $cod (@c) {
    my $p = $pontos->{$cod};
    my $esp = $a + $b * $p->{inse};
    my $res = $p->{ideb} - $esp;
    $sse += $res * $res;
    $r->{municipios}{$cod} = { ideb => _n($p->{ideb}, 2), inse => _n($p->{inse}, 2), esperado => _n($esp, 2),
                               residuo => _n($res, 2), escolas => $p->{escolas},
                               (defined $p->{origem} ? (origem => $p->{origem}) : ()) };
  }
  $r->{a} = _n($a, 4);
  $r->{b} = _n($b, 4);
  $r->{r2} = $syy > 0 ? _n(1 - $sse / $syy, 3) : undef;
  return $r;
}

sub _n ($v, $c) { defined $v ? 0 + sprintf("%.${c}f", $v) : undef }

# Os pontos da UF e a reta. undef se a etapa ou a rede não valem.
sub calcular ($class, $dbh, $uf, $etapa, $rede = 'municipal') {
  my $et = $ETAPA{$etapa // ''} or return undef;
  my $filtro = $REDE{$rede // ''} or return undef;
  return undef if $etapa eq 'medio' && $rede ne 'estadual';
  my $k = join '|', $uf, $etapa, $rede, $MIN_ESCOLAS, $MIN_REDES;
  my $c = $CACHE{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  my ($ed) = $dbh->selectrow_array(
    'SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = ? AND sg_uf = ? AND ideb_observado IS NOT NULL', undef, $et, $uf);
  my %p;
  if ($ed) {
    my $rows = $dbh->selectall_arrayref(<<~'SQL', undef, $et, $ed, $uf, $filtro);
      WITH i AS (SELECT DISTINCT ON (id_escola) id_escola, media_inse
                   FROM clean.inse WHERE media_inse IS NOT NULL ORDER BY id_escola, nu_ano_saeb DESC),
      e AS (SELECT n.id_escola, min(n.co_municipio)::text AS cod, avg(n.ideb_observado) AS ideb
              FROM clean.ideb_notas_escolas n
             WHERE n.etapa = ? AND n.ano = ? AND n.sg_uf = ? AND n.rede ILIKE ? AND n.ideb_observado IS NOT NULL
             GROUP BY n.id_escola)
      SELECT e.cod, avg(e.ideb)::float, avg(i.media_inse)::float, count(*)::int
        FROM e JOIN i ON i.id_escola = e.id_escola
       GROUP BY e.cod
      SQL
    %p = map { ($_->[0] => { ideb => $_->[1], inse => $_->[2], escolas => $_->[3], origem => 'media_escolas' }) } @$rows;
    # #921: o IDEB oficial da rede no lugar da média das escolas.
    if (%p && $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')})) {
      my $of = $dbh->selectall_arrayref(<<~'SQL', undef, $rede, $et, $ed, $uf);
        SELECT codigo_ibge::text, ideb_observado::float FROM clean.ideb_redes
         WHERE rede = ? AND etapa = ? AND ano = ? AND sg_uf = ? AND ideb_observado IS NOT NULL
        SQL
      for (@$of) {
        next unless $p{ $_->[0] };
        @{ $p{ $_->[0] } }{qw(ideb origem)} = ($_->[1], 'inep');
      }
    }
  }
  my $r = $class->ajustar(\%p);
  $r->{edicao} = $ed ? 0 + $ed : undef;
  $r->{etapa} = $etapa;
  $r->{rede} = $rede;
  $CACHE{$k} = [time, $r];
  return $r;
}

1;
