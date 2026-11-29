# t/04-api/network/conveniadas.t
# #643 (QG-03 da P5): a lista das creches conveniadas com a prefeitura: as
# privadas em funcionamento com parceria municipal (ou estadual e municipal)
# que têm creche ou pré-escola; as sem educação infantil contadas à parte.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

my $CO_MUN = '6006141';
my %I = (a => '60061401', b => '60061402', est => '60061403', semInf => '60061404', publica => '60061405', fechada => '60061406');

sub limpar {
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?)', {}, [values %I]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [values %I]);
}
limpar();
END { limpar() }

my ($ano) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($ano_mat) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_matriculas');
my $e = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, no_bairro, tp_dependencia, co_municipio,
  tp_situacao_funcionamento, in_poder_publico_parceria, tp_poder_publico_parceria, tp_categoria_escola_privada, geometry)
  VALUES (?, ?, ?, 'CENTRO', ?, ?, ?, ?, ?, ?, CASE WHEN ? THEN ST_SetSRID(ST_MakePoint(-20, -30), 4674) END)});
$e->execute($ano, @$_) for
  [$I{a},       'Creche A',      4, $CO_MUN, 1, 1, 1, 4, 1],   # municipal, com coordenada
  [$I{b},       'Creche B',      4, $CO_MUN, 1, 1, 3, 3, 0],   # estadual e municipal, sem coordenada
  [$I{est},     'Só Estado',     4, $CO_MUN, 1, 1, 2, 1, 1],   # só com o estado: fora
  [$I{semInf},  'Sem Infantil',  4, $CO_MUN, 1, 1, 1, 1, 1],   # conveniada sem creche/pré: à parte
  [$I{publica}, 'Pública',       3, $CO_MUN, 1, 1, 1, undef, 1], # pública com parceria: fora
  [$I{fechada}, 'Fechada',       4, $CO_MUN, 2, 1, 1, 1, 1];   # fora de funcionamento: fora
$dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre, qt_mat_inf_pre) VALUES (?, ?, ?, ?, ?)',
  {}, $ano_mat, @$_) for [$I{a}, 100, 60, 40], [$I{b}, 30, 30, 0], [$I{est}, 50, 50, 0], [$I{semInf}, 200, 0, 0], [$I{publica}, 80, 80, 0], [$I{fechada}, 10, 10, 0];

my $r = $t->get_ok("/api/network/$CO_MUN/conveniadas")->status_is(200)->tx->res->json;
is [ map { [ @$_{qw(escola esfera creche pre_escola categoria)}, !!$_->{tem_coordenada} ] } @{ $r->{escolas} } ],
   [['Creche A', 'Municipal', 60, 40, 'Filantrópica', !!1], ['Creche B', 'Estadual e municipal', 30, 0, 'Confessional', !!0]],
   'as conveniadas com a prefeitura com educação infantil, da maior para a menor';
is [ @$r{qw(sem_infantil sem_coordenada)} ], [1, 1], 'uma conveniada sem educação infantil; uma sem coordenada';
$t->get_ok('/api/network/6006149/conveniadas')->status_is(200)->json_is('/escolas', []);

done_testing;
