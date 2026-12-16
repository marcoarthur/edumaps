use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;

# #925 (IO-04): o IDEB da rede na analytics.mv_rede_escolas é o oficial do INEP
# (clean.ideb_redes) na última edição da rede; a média das escolas só sem ele,
# com a origem por etapa.

my $t   = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
skip_all 'sem clean.ideb_redes' unless $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')});

my ($def) = $dbh->selectrow_array(q{SELECT definition FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_rede_escolas'});
like $def, qr/ideb_redes/, 'a MV lê o IDEB oficial';

my $orig = $dbh->selectall_arrayref(q{SELECT DISTINCT ideb_origem_fund_i FROM analytics.mv_rede_escolas WHERE ideb_fund_i IS NOT NULL});
ok !(grep { !defined $_->[0] || $_->[0] !~ /^(inep|media_escolas)$/ } @$orig), 'toda rede com IDEB diz a origem';

my $dif = $dbh->selectall_arrayref(<<~'SQL');
  SELECT m.co_municipio, m.rede FROM analytics.mv_rede_escolas m
    JOIN clean.ideb_redes r ON r.codigo_ibge = m.co_municipio::int AND r.rede = m.rede
                            AND r.etapa = 'fundamental_i'
                            -- a última edição da rede NA ETAPA (ano_ideb é o maior entre as etapas)
                            AND r.ano = (SELECT max(n.ano) FROM clean.ideb_notas_escolas n
                                          WHERE n.co_municipio = m.co_municipio::int AND lower(n.rede) = m.rede
                                            AND n.etapa = 'fundamental_i' AND n.ideb_observado IS NOT NULL)
   WHERE m.ideb_origem_fund_i = 'inep' AND m.ideb_fund_i IS DISTINCT FROM r.ideb_observado
   LIMIT 5
  SQL
is $dif, [], 'origem inep: o valor é o oficial da edição';

$t->get_ok('/api/network/3550308/summary')->status_is(200);
my $rows = $t->tx->res->json;
$rows = $rows->{data} if ref $rows eq 'HASH';
my ($com) = grep { defined $_->{ideb_fund_i} } @{ $rows // [] };
SKIP: {
  skip 'sem IDEB na base', 1 unless $com;
  like $com->{ideb_origem_fund_i}, qr/^(inep|media_escolas)$/, 'o resumo das redes traz a origem';
}

done_testing;
