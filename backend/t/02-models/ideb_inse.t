use Mojo::Base -strict, -signatures;
use Test::More;
use lib qw(t/lib lib);
use utf8;
use EduMaps::Model::IdebInse;

# #825 (PR 2): a reta do IDEB contra o INSE e o resíduo, num conjunto conhecido.
my $M = 'EduMaps::Model::IdebInse';

subtest 'a reta e o resíduo' => sub {
  # 10 redes na reta IDEB = 1 + 1 × INSE, menos duas: a 9 (+0,5) e a 10 (−0,5)
  my %p = map { ("C$_" => { inse => 4 + $_ / 10, ideb => 5 + $_ / 10, escolas => 5 }) } 1 .. 10;
  $p{C9}{ideb} += 0.5;
  $p{C10}{ideb} -= 0.5;
  my $r = $M->ajustar(\%p);
  is $r->{n}, 10, 'as 10 redes';
  is $r->{versao}, 'ideb-inse-uf-v2', 'a versão';
  # conferido fora (Python): b 0,9394, a 1,2758, R² 0,594
  my ($a, $b) = @{$r}{qw(a b)};
  ok abs($b - 0.9394) < 1e-4, "a inclinação ($b)";
  ok abs($a - 1.2758) < 1e-4, "o intercepto ($a)";
  my $soma = 0; $soma += $_->{residuo} for values %{ $r->{municipios} };
  ok abs($soma) < 0.02, 'os resíduos somam zero';
  ok $r->{municipios}{C9}{residuo} > 0.3, 'a rede acima da reta tem resíduo positivo';
  ok $r->{municipios}{C10}{residuo} < -0.3, 'a de baixo, negativo';
  is $r->{municipios}{C9}{esperado} + $r->{municipios}{C9}{residuo}, $r->{municipios}{C9}{ideb}, 'o IDEB é o esperado mais o resíduo';
  is $r->{r2}, 0.594, 'o R²';
  is $r->{municipios}{C9}{residuo}, 0.52, 'o resíduo da rede 9';
};

subtest 'os mínimos' => sub {
  my %p = map { ("C$_" => { inse => 4 + $_ / 10, ideb => 5 + $_ / 10, escolas => 5 }) } 1 .. 10;
  is $M->ajustar(\%p)->{r2}, 1, 'na reta exata, R² 1';
  $p{C1}{escolas} = 2;
  my $r = $M->ajustar(\%p);
  is $r->{n}, 9, 'a rede com 2 escolas fica fora';
  ok !defined $r->{r2}, 'com 9 redes, sem a reta';
  ok !%{ $r->{municipios} }, 'e sem resíduo';
  my %plano = map { ("C$_" => { inse => 5, ideb => 5 + $_ / 10, escolas => 5 }) } 1 .. 10;
  ok !defined $M->ajustar(\%plano)->{b}, 'INSE igual em todas: sem a reta';
};

# #921 (ideb-inse-uf-v2): o IDEB de cada rede é o oficial do INEP; sem ele, a
# média das escolas. UF ZQ, municípios 6009201..6009210 e escolas 600920NK
# (N = 0..9, K = 1..3), só deste arquivo.
subtest 'calcular: o IDEB oficial no ponto da rede (#921)' => sub {
  require Test::Mojo;
  my $t   = Test::Mojo->new('EduMaps');
  my $dbh = $t->app->schema->storage->dbh;
  plan skip_all => 'sem clean.ideb_redes' unless $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')});
  my $limpar = sub {
    $dbh->do(q{DELETE FROM clean.ideb_notas_escolas WHERE sg_uf = 'ZQ'});
    $dbh->do(q{DELETE FROM clean.ideb_redes WHERE sg_uf = 'ZQ'});
    $dbh->do(q{DELETE FROM clean.inse WHERE id_escola BETWEEN 60092000 AND 60092099});
  };
  $limpar->();
  for my $n (0 .. 9) {
    my $mun = 6009201 + $n;
    for my $k (1 .. 3) {
      my $id = 60092000 + 10 * $n + $k;
      $dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
                 VALUES (?, 'ZQ', ?, 'Municipal', 2025, 'fundamental_i', ?)}, undef, $id, $mun, 4 + 0.2 * $n);
      $dbh->do(q{INSERT INTO clean.inse (nu_ano_saeb, id_escola, media_inse) VALUES (2023, ?, ?)}, undef, $id, 4 + 0.1 * $n);
    }
  }
  # Só a primeira rede tem o oficial: 6,5 (a média das escolas dá 4,0).
  $dbh->do(q{INSERT INTO clean.ideb_redes (codigo_ibge, sg_uf, rede, etapa, ano, ideb_observado) VALUES (6009201, 'ZQ', 'municipal', 'fundamental_i', 2025, 6.5)});
  my $r = EduMaps::Model::IdebInse->calcular($dbh, 'ZQ', 'anos_iniciais', 'municipal');
  is $r->{versao}, 'ideb-inse-uf-v2', 'a versão';
  is $r->{n}, 10, 'as 10 redes';
  is $r->{municipios}{6009201}{ideb}, 6.5, 'a rede com o oficial: o IDEB do INEP';
  is $r->{municipios}{6009201}{origem}, 'inep', 'e a origem';
  is $r->{municipios}{6009202}{ideb}, 4.2, 'sem o oficial: a média das escolas';
  is $r->{municipios}{6009202}{origem}, 'media_escolas', 'e a origem';
  ok $r->{municipios}{6009201}{residuo} > 1, 'o oficial acima da reta vira resíduo positivo';
  $limpar->();
};

done_testing;
