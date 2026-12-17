# t/04-api/network/escolas_sem_folha.t
# #675 (QG-17 da P5): as escolas municipais do Censo sem nenhuma linha na
# folha do SIOPE no ano, no painel da rede: a contagem, a parte das
# matrículas, o aviso a partir de 20% e a lista.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Redes;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

my $UF  = 'TO';
my $ANO = 2025;
my $MUN = '6006561';
my $INEP = '60065611';      # com folha, 60 alunos
my $INEP_SEM = '60065612';  # sem folha, 40 alunos
my $INEP_ZERO = '60065613'; # sem folha e sem matrícula

sub limpar {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ?', {}, substr($MUN, 0, 6));
  for my $e ($INEP, $INEP_SEM, $INEP_ZERO) {
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $e);
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $e);
  }
}
limpar();
END { if ($dbh) { limpar(); $dbh->do('SELECT analytics.refresh_salario_rede()') } }   # #947

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas WHERE sg_uf = ?', {}, $UF);
$censo //= 2025;
my %MAT = ($INEP => 60, $INEP_SEM => 40);
for my $e ($INEP, $INEP_SEM, $INEP_ZERO) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
            VALUES (?, ?, ?, 3, ?, ?, ?, 1)', {}, $censo, $e, "Escola $e", $MUN, 'Rede Teste H', $UF);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)', {}, $censo, $e, $MAT{$e})
    if $MAT{$e};
}
$dbh->do('INSERT INTO clean.remuneracao_municipal
   (ano, mes, nome_profissional, cpf, cod_inep, escola, cod_municipio, rede, categoria, tipo, salario_total,
    salario_fundeb_max, salario_fundeb_min, salario_outros)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', {},
  $ANO, 'Janeiro', 'HEL', 'xxx.HEL.656-xx', $INEP, "Escola $INEP", substr($MUN, 0, 6), 'Municipal', 'Docente',
  'Profissionais do magistério', 1000, 1000, 0, 0);
$dbh->do('SELECT analytics.refresh_salario_rede()');   # #947: a folha agregada

subtest 'o modelo' => sub {
  my $x = EduMaps::Model::Redes->escolas_sem_folha($dbh, $UF, $ANO, [ substr($MUN, 0, 6) ])->{ substr($MUN, 0, 6) };
  is [ @$x{qw(escolas com_folha matriculas matriculas_sem pct aviso_pct)}, ${ $x->{aviso} } ], [3, 1, 100, 40, 40, 20, 1],
     '1 de 3 escolas com folha; 40 de 100 matrículas sem folha (40%, acima de 20%)';
  is [ map { [ @$_{qw(cod_inep matriculas)} ] } @{ $x->{lista} } ], [ [$INEP_SEM, 40], [$INEP_ZERO, 0] ], 'a lista, da maior matrícula para a menor';
  my $R = 'EduMaps::Model::Redes';
  is $R->escolas_sem_folha($dbh, $UF, $ANO - 50, [ substr($MUN, 0, 6) ]), {}, 'ano sem folha: nada';
};

subtest 'o painel da rede' => sub {
  my $p = $t->get_ok("/api/city/$MUN/finance?ano=$ANO")->status_is(200)->tx->res->json;
  my $x = $p->{escolas_sem_folha};
  is [ @$x{qw(escolas com_folha pct)}, ${ $x->{aviso} }, scalar @{ $x->{lista} } ], [3, 1, 40, 1, 2], 'a mesma conta no painel';
  is $x->{lista}[0]{escola}, "Escola $INEP_SEM", 'o nome da escola sem folha';
  my $e = $t->get_ok("/api/school/$INEP/finance?ano=$ANO")->tx->res->json;
  ok !defined $e->{escolas_sem_folha}, 'no painel da escola, nada';
};

done_testing;
