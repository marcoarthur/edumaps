# #1068 (TR-02): o job que carrega a tabela aos pedaços (a CGU, ano a ano)
# junta o manifesto ao que já estava gravado; os outros jobs substituem.
# Contra o banco (o upsert de clean.import_metadata é SQL).
use Mojo::Base -strict, -signatures;
use Test2::V0;
use utf8;
use lib qw(t/lib lib);
use Mojo::Log;
use Mojo::JSON qw(decode_json);
use EduMaps::Schema;
use EduMaps::Ingestion::Job::Base;
use EduMaps::Ingestion::Job::CGU;

my $sch = eval { EduMaps::Schema->go };
skip_all 'sem banco disponível (rode com EDUMAPS_DB_HOST=127.0.0.1)' unless $sch;
my $dbh = $sch->storage->dbh;
{ package T1068App; sub new { bless { s => $_[1] }, $_[0] } sub schema { $_[0]{s} } }
my $app = T1068App->new($sch);
my $LOG = Mojo::Log->new(level => 'fatal');
my $TAB = 'clean.teste_manifesto_1068';
my $limpa = sub { $dbh->do('DELETE FROM clean.import_metadata WHERE table_name = ?', undef, $TAB) };
$limpa->();

my $ent = sub ($mes, $sha) { +{ url => "https://exemplo.test/${mes}_Transferencias.zip", sha256 => $sha, bytes => 10, caminho => "/raw/$mes.zip" } };
my $carga = sub ($acumula, @ents) {
  my $j = EduMaps::Ingestion::Job::Base->new(app => $app, log => $LOG, acumula_manifesto => $acumula);
  @{ $j->raw_manifest } = @ents;
  $j->upsert_metadata($TAB, 'f', 'https://exemplo.test/', 'CC-BY-4.0 (teste)', 1, 'n');
};
my $urls = sub { [ map { $_->{url} =~ m{/(\d+)_} ? "$1:$_->{sha256}" : '?' }
  @{ decode_json(($dbh->selectrow_array('SELECT raw_manifest::text FROM clean.import_metadata WHERE table_name = ?', undef, $TAB))[0]) } ] };

subtest 'acumula: os anos se somam; o mês recarregado é substituído' => sub {
  $carga->(1, $ent->('202501', 'a'), $ent->('202502', 'b'));
  $carga->(1, $ent->('202401', 'c'));
  is $urls->(), [ '202401:c', '202501:a', '202502:b' ], 'a carga de 2024 não apaga os arquivos de 2025';
  $carga->(1, $ent->('202502', 'B'));
  is $urls->(), [ '202401:c', '202501:a', '202502:B' ], 'o mês recarregado troca só o seu arquivo';
};

subtest 'sem acumular (o padrão): a carga substitui' => sub {
  $carga->(0, $ent->('202601', 'd'));
  is $urls->(), ['202601:d'], 'só os arquivos da última carga';
};

subtest 'a CGU acumula' => sub {
  ok( EduMaps::Ingestion::Job::CGU->new(app => $app, log => $LOG)->acumula_manifesto, 'acumula_manifesto ligado' );
};

$limpa->();
done_testing;
