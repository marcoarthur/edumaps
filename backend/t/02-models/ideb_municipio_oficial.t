use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;

# #920 (IO-02): o IDEB do município (analytics.mv_municipios_consolidado) é o
# IDEB oficial da rede pública, na edição mais recente; antes era o MAX entre
# as escolas, de todas as redes e edições.

my $t   = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
skip_all 'sem clean.ideb_redes' unless $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')});

my ($def) = $dbh->selectrow_array(q{SELECT definition FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_municipios_consolidado'});
like $def, qr/ideb_redes/, 'a MV lê o IDEB oficial';
unlike $def, qr/ideb_notas_escolas/, 'e não o IDEB das escolas';

my ($ed) = $dbh->selectrow_array(q{SELECT max(ano) FROM clean.ideb_redes WHERE rede = 'publica' AND ideb_observado IS NOT NULL});
SKIP: {
  skip 'sem o IDEB oficial carregado (base de fixtures)', 2 unless $ed;
  my $dif = $dbh->selectall_arrayref(<<~'SQL', undef, $ed);
    SELECT m.co_municipio FROM analytics.mv_municipios_consolidado m
      JOIN clean.ideb_redes r ON r.codigo_ibge = m.co_municipio::int AND r.rede = 'publica'
                              AND r.etapa = 'fundamental_i' AND r.ano = ?
     WHERE m.ideb_fund_i IS DISTINCT FROM r.ideb_observado
     LIMIT 5
    SQL
  is $dif, [], 'anos iniciais: igual ao oficial da rede pública em todos os municípios';
  my ($anos) = $dbh->selectall_arrayref(q{SELECT DISTINCT ano_ideb FROM analytics.mv_municipios_consolidado WHERE ano_ideb IS NOT NULL});
  is $anos, [[$ed]], 'ano_ideb é a edição';
}

done_testing;
