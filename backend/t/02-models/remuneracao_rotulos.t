# t/02-models/remuneracao_rotulos.t — #1026: o tipo e o mês da folha do SIOPE
# com a letra perdida ("magistï¿½rio", "Marï¿½o") voltam ao rótulo, e o
# magistério volta a contar no salário da rede.
use Mojo::Base -strict;
use utf8;
use Test2::V0;
use Test::Mojo;

my $t   = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'sem clean.corrige_rotulos_remuneracao'
  unless $dbh->selectrow_array(q{SELECT to_regprocedure('clean.corrige_rotulos_remuneracao(text)') IS NOT NULL});

my $INEP = '60902601';
my $COD  = '609026';   # município fictício (não há UF 60)
my $limpa = sub { $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio = ?', {}, $COD) };
$limpa->();
END { $limpa->() if $dbh }

my $ins = $dbh->prepare(q{
  INSERT INTO clean.remuneracao_municipal
    (ano, mes, nome_profissional, cpf, cod_inep, cod_municipio, rede, categoria, tipo, salario_total)
  VALUES (2005, ?, 'Pessoa Teste', ?, ?, ?, 'Municipal', 'Docente', ?, 1000)});
$ins->execute('Marï¿½o',  'xxx.609.026-01', $INEP, $COD, 'Profissionais do magistï¿½rio');
$ins->execute('Abril',     'xxx.609.026-02', $INEP, $COD, 'Outros profissionais da educaï¿½ï¿½o');
$ins->execute("Mar\x{FFFD}o", 'xxx.609.026-03', $INEP, $COD, "Profissionais do magist\x{FFFD}rio");
$ins->execute('Maio',      'xxx.609.026-04', $INEP, $COD, 'Profissionais do magistério');

is $dbh->selectrow_array('SELECT clean.corrige_rotulos_remuneracao(?)', {}, $COD), 3, 'três linhas consertadas';
is $dbh->selectall_arrayref(
  'SELECT mes, tipo FROM clean.remuneracao_municipal WHERE cod_municipio = ? ORDER BY cpf', {}, $COD),
  [ ['Março', 'Profissionais do magistério'],
    ['Abril', 'Outros profissionais da educação'],
    ['Março', 'Profissionais do magistério'],
    ['Maio',  'Profissionais do magistério'] ],
  'o tipo e o mês com o rótulo certo; a linha sã fica como estava';
is $dbh->selectrow_array('SELECT clean.corrige_rotulos_remuneracao(?)', {}, $COD), 0, 'de novo: nada a consertar';

done_testing;
