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
  is $r->{versao}, 'ideb-inse-uf-v1', 'a versão';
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

done_testing;
