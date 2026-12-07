# t/05-tasks/censo_matriculas_serie.t
# #773 (DR-04 da P3): a carga da série das matrículas por escola, a partir do
# arquivo por escola dos microdados do Censo Escolar (latin-1, ";"). Edição
# 1991: nenhum outro teste usa. Fica ABAIXO das edições reais: uma edição
# acima mudaria as "três últimas" dos testes que rodam em paralelo (#790).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::Log;
use File::Temp qw(tempdir);
use Encode qw(encode);
use EduMaps::Ingestion::Job::CensoMatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $tem = $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $tem;

my $ANO = 1991;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE nu_ano_censo = ?', {}, $ANO);
};
$limpar->();
END { $limpar->() if $dbh && $tem }

my @COL = @EduMaps::Ingestion::Job::CensoMatriculasSerie::COLUNAS;
my $dir = tempdir(CLEANUP => 1);
sub arquivo ($nome, $cab, @linhas) {
  my $f = "$dir/$nome";
  open my $fh, '>:raw', $f or die $!;
  print $fh encode('latin-1', join(';', @$cab) . "\n" . join('', map { join(';', @$_) . "\n" } @linhas));
  close $fh;
  return $f;
}
my @cab = ('NU_ANO_CENSO', 'NO_ENTIDADE', 'CO_ENTIDADE', @COL, 'TP_DEPENDENCIA', 'CO_MUNICIPIO');
my $ok = arquivo('ok.csv', \@cab,
  [ $ANO, 'ESCOLA SÃO JOÃO', 60091001, 120, 40, 15, 25, 80, 80, 0, '', '', '', 0, 3, 3554102 ],
  [ $ANO, 'ESCOLA B',        60091002, 30,  30, 30, 0,  0,  0,  0, 0,  0,  0,  0, 4, 3554102 ]);

my $job = sub { EduMaps::Ingestion::Job::CensoMatriculasSerie->new(log => Mojo::Log->new(level => 'fatal'), app => $t->app) };

subtest 'carrega a edição, com o vazio como nulo' => sub {
  is $job->()->run({ ano => $ANO, csv => $ok, aceitar_parcial => 1 }), 2, 'duas escolas';
  my $r = $dbh->selectrow_hashref('SELECT * FROM clean.censo_matriculas_serie WHERE nu_ano_censo = ? AND co_entidade = 60091001', {}, $ANO);
  is [ @$r{qw(qt_mat_bas qt_mat_inf qt_mat_fund qt_mat_med)} ], [120, 40, 80, undef], 'as colunas; vazio é nulo, não zero';
  is [ @$r{qw(tp_dependencia co_municipio)} ], [3, 3554102], '#789: a rede e o município da edição';
  is $job->()->run({ ano => $ANO, csv => $ok, aceitar_parcial => 1 }), 2, 'idempotente';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.censo_matriculas_serie WHERE nu_ano_censo = ?', {}, $ANO), 2, 'sem duplicar';
  my ($n) = $dbh->selectrow_array(q{SELECT row_count_loaded FROM clean.import_metadata WHERE table_name = 'clean.censo_matriculas_serie'});
  is $n, 2, 'o registro da carga';
};

subtest 'aborta antes de gravar' => sub {
  like dies { $job->()->run({ ano => 1990, csv => $ok, aceitar_parcial => 1 }) }, qr/Ano 1991 no arquivo, esperado 1990/, 'ano trocado';
  my $sem = arquivo('sem.csv', [ 'NU_ANO_CENSO', 'CO_ENTIDADE', 'QT_MAT_BAS' ], [ $ANO, 60091003, 10 ]);
  like dies { $job->()->run({ ano => $ANO, csv => $sem, aceitar_parcial => 1 }) }, qr/Colunas ausentes/, 'coluna faltando';
  like dies { $job->()->run({ ano => $ANO, csv => $ok }) }, qr/Só 2 escolas/, 'arquivo parcial sem aceitar_parcial';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.censo_matriculas_serie WHERE nu_ano_censo = ? AND co_entidade = 60091003', {}, $ANO), 0, 'nada gravado';
};

done_testing;
