# t/05-tasks/censo_escolas_serie.t
# #1030 (OP-04): a carga da série das escolas (infraestrutura, salas,
# computadores, docentes e turmas), do mesmo arquivo por escola dos microdados
# do Censo Escolar. Reaproveita a leitura da série das matrículas (#773).
# Edição 1992: nenhum outro teste usa, e fica abaixo das edições reais (as
# duas mais recentes são as da conferência).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::Log;
use File::Temp qw(tempdir);
use Encode qw(encode);
use EduMaps::Ingestion::Job::CensoEscolasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $tem = $dbh->selectrow_array("SELECT to_regclass('clean.censo_escolas_serie')");
plan skip_all => 'clean.censo_escolas_serie ausente' unless $tem;

my $ANO = 1992;
my $limpar = sub { $dbh->do('DELETE FROM clean.censo_escolas_serie WHERE nu_ano_censo = ?', {}, $ANO) };
$limpar->();
END { $limpar->() if $dbh && $tem }

my @COL = @EduMaps::Ingestion::Job::CensoEscolasSerie::COLUNAS;
my $dir = tempdir(CLEANUP => 1);
my $f = "$dir/ok.csv";
open my $fh, '>:raw', $f or die $!;
my %v = (TP_SITUACAO_FUNCIONAMENTO => 1, IN_AGUA_POTAVEL => 1, IN_ENERGIA_INEXISTENTE => 0, QT_SALAS_UTILIZADAS => 12,
         QT_DOC_BAS => 30, QT_TUR_BAS => 18, IN_INTERNET => '');
print $fh encode('latin-1', join(';', 'NU_ANO_CENSO', 'NO_ENTIDADE', 'CO_ENTIDADE', @COL) . "\n"
  . join(';', $ANO, 'ESCOLA CONFERÊNCIA', 60103101, map { $v{$_} // 0 } @COL) . "\n");
close $fh;

my $job = sub { EduMaps::Ingestion::Job::CensoEscolasSerie->new(log => Mojo::Log->new(level => 'fatal'), app => $t->app) };

subtest 'carrega a edição na série das escolas' => sub {
  is $job->()->run({ ano => $ANO, csv => $f, aceitar_parcial => 1 }), 1, 'uma escola';
  my $r = $dbh->selectrow_hashref('SELECT * FROM clean.censo_escolas_serie WHERE nu_ano_censo = ? AND co_entidade = 60103101', {}, $ANO);
  is [ @$r{qw(in_agua_potavel in_energia_inexistente qt_salas_utilizadas qt_doc_bas qt_tur_bas in_internet)} ],
     [ 1, 0, 12, 30, 18, undef ], 'as colunas; vazio é nulo';
  is $job->()->run({ ano => $ANO, csv => $f, aceitar_parcial => 1 }), 1, 'idempotente';
  my ($n, $desc) = $dbh->selectrow_array(q{SELECT row_count_loaded, notes FROM clean.import_metadata WHERE table_name = 'clean.censo_escolas_serie'});
  is $n, 1, 'o registro da carga';
  like $desc, qr/infraestrutura, salas, computadores, docentes e turmas/, 'o resumo da série das escolas';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.censo_matriculas_serie WHERE nu_ano_censo = ?', {}, $ANO), 0, 'a série das matrículas não foi tocada';
};

subtest 'aborta sem as colunas' => sub {
  my $sem = "$dir/sem.csv";
  open my $s, '>:raw', $sem or die $!;
  print $s "NU_ANO_CENSO;CO_ENTIDADE;QT_DOC_BAS\n$ANO;60103102;5\n";
  close $s;
  like dies { $job->()->run({ ano => $ANO, csv => $sem, aceitar_parcial => 1 }) }, qr/Colunas ausentes.*IN_AGUA_POTAVEL/, 'coluna faltando';
};

done_testing;
