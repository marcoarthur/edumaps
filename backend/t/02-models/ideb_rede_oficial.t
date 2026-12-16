use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use lib 't/lib';
use EduMaps::Model::Redes;

# #915 (IB-01): o "IDEB da rede" é o oficial do INEP (clean.ideb_redes),
# não a média das escolas; a média só onde o INEP não divulga a rede.
# UF ZQ e municípios 6009151/6009161, só deste arquivo.

my $t   = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
skip_all 'sem clean.ideb_redes (change ideb_redes_oficial)' unless $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')});

my $UF = 'ZQ';
my %MUN = (A => 6009151, B => 6009161, C => 6009171);
my @ESC = ([60091511, 'A', 5.0], [60091512, 'A', 6.0], [60091611, 'B', 4.4], [60091711, 'C', 4.0]);

my $limpar = sub {
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE sg_uf = ?', {}, $UF);
  $dbh->do('DELETE FROM clean.ideb_redes WHERE sg_uf = ?', {}, $UF);
};
$limpar->();

my $ins = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
                          VALUES (?, ?, ?, 'Municipal', ?, 'fundamental_i', ?)});
for my $ano (2023, 2025) {
  $ins->execute($_->[0], $UF, $MUN{ $_->[1] }, $ano, $_->[2] + ($ano == 2025 ? 0.2 : 0)) for @ESC;
}
# O oficial só de A: 5,8 em 2025 (a média das escolas daria 5,7) e 5,4 em 2023.
$dbh->do(q{INSERT INTO clean.ideb_redes (codigo_ibge, sg_uf, rede, etapa, ano, ideb_observado) VALUES
           (?, ?, 'municipal', 'fundamental_i', 2025, 5.8), (?, ?, 'municipal', 'fundamental_i', 2023, 5.4),
           (?, ?, 'estadual', 'fundamental_i', 2025, 9.9), (?, ?, 'municipal', 'fundamental_i', 2025, 4.5)},
         {}, $MUN{A}, $UF, $MUN{A}, $UF, $MUN{A}, $UF, $MUN{C}, $UF);   # C: o oficial só em 2025

subtest 'a edição mais recente: o oficial; sem ele, a média das escolas' => sub {
  my ($ideb, $ed) = EduMaps::Model::Redes->ideb_redes($dbh, $UF);
  is $ed->{anos_iniciais}, 2025, 'a edição';
  is $ideb->{ $MUN{A} }{anos_iniciais},
    { ideb => 5.8, escolas => 2, origem => 'inep', anterior => { ano => 2023, ideb => 5.4, origem => 'inep' }, variacao => 0.4 },
    'A: o IDEB oficial, não a média (5,7); #916: +0,4 desde 2023, oficial com oficial';
  is $ideb->{ $MUN{B} }{anos_iniciais},
    { ideb => 4.6, escolas => 1, origem => 'media_escolas', anterior => { ano => 2023, ideb => 4.4, origem => 'media_escolas' }, variacao => 0.2 },
    'B: sem o oficial, a média das escolas, marcada; a variação da média com a média';
  is $ideb->{ $MUN{C} }{anos_iniciais}{anterior}{origem}, 'media_escolas', 'C: a anterior só com a média';
  is $ideb->{ $MUN{C} }{anos_iniciais}{variacao}, undef, '#916: o oficial contra a média não vira variação';
};

subtest 'uma edição anterior e a rede estadual' => sub {
  my $v = EduMaps::Model::Redes->ideb_rede_edicao($dbh, $UF, 'fundamental_i', 2023, 'municipal');
  is $v->{ $MUN{A} }{ideb}, 5.4, 'A em 2023: o oficial';
  is $v->{ $MUN{B} }{origem}, 'media_escolas', 'B em 2023: a média';
  my $e = EduMaps::Model::Redes->ideb_rede_edicao($dbh, $UF, 'fundamental_i', 2025, 'estadual');
  is $e->{ $MUN{A} }, { ideb => 9.9, escolas => 0, origem => 'inep' }, 'a rede estadual tem o seu oficial (sem escolas estaduais na base, 0)';
  ok !exists $e->{ $MUN{B} }, 'B sem rede estadual';
};

$limpar->();
done_testing;
