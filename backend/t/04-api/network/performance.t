# t/04-api/network/performance.t
# Testes de integração para API da rede de escolas (performance / markers)
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');

my $path = "/api/network/3550308";

subtest '[API Network] performance - validações' => sub {
  # rede inválida
  $t->get_ok($path . '/performance?rede=nao_existe')->status_is(400);

  # etapa inválida
  $t->get_ok($path . '/performance?etapa=inexistente')->status_is(400);

  # desde fora do range
  $t->get_ok($path . '/performance?desde=1900')->status_is(400);

  # município sem dados
  $t->get_ok('/api/network/9999999/performance')->status_is(404);
};

subtest '[API Network] performance - contrato' => sub {
  my $tx = $t->get_ok($path . '/performance')->status_is(200)->tx;
  my $json = $tx->res->json;

  ok(ref($json) eq 'ARRAY', 'Resposta é um array');
  ok($json->@* >= 1, 'Possui resultados');

  for my $perf ($json->@*) {
    ok(exists $perf->{rede}, 'Campo rede presente');
    ok(exists $perf->{etapa}, 'Campo etapa presente');
    ok(exists $perf->{ano}, 'Campo ano presente');
    ok(exists $perf->{numero_escolas}, 'Campo numero_escolas presente');
    ok(exists $perf->{ideb_medio}, 'Campo ideb_medio presente');
  }
};

subtest '[API Network] performance - filtros' => sub {
  my $tx = $t->get_ok(
    $path . '/performance?rede=estadual&etapa=fundamental_ii&desde=2015'
  )->status_is(200)->tx;
  my $json = $tx->res->json;

  ok($json->@* >= 1, 'Possui resultados filtrados');
  is($json->[0]{rede}, 'Estadual', 'Rede filtrada');
  is($json->[0]{etapa}, 'fundamental_ii', 'Etapa filtrada');
};

subtest '[API Network] markers - GeoJSON' => sub {
  my $tx = $t->get_ok($path . '/markers?rede=municipal')->status_is(200)->tx;
  my $json = $tx->res->json;

  is($json->{type}, 'FeatureCollection', 'É FeatureCollection');
  ok(ref($json->{features}) eq 'ARRAY', 'Possui features');
};

# #479 (RP-03): numero_escolas conta só as escolas com IDEB, as da média.
subtest '[API Network] performance - numero_escolas com IDEB (#479)' => sub {
  my $dbh = $t->app->schema->storage->dbh;
  my $json = $t->get_ok($path . '/performance')->status_is(200)->tx->res->json;
  my ($p) = grep { defined $_->{ideb_medio} } $json->@*;
  SKIP: {
    skip 'sem IDEB no município', 1 unless $p;
    my ($n) = $dbh->selectrow_array(q{SELECT count(ideb_observado) FROM clean.ideb_notas_escolas
      WHERE co_municipio = 3550308 AND rede = ? AND etapa = ? AND ano = ?}, undef, @$p{qw(rede etapa ano)});
    is $p->{numero_escolas}, $n, "$p->{rede} · $p->{etapa} · $p->{ano}: $n escolas com IDEB";
  }
};

# #919 (IO-01): o IDEB da rede é o oficial do INEP (clean.ideb_redes); a média
# das escolas só sem ele, e sempre em ideb_media_escolas.
subtest '[API Network] performance - o IDEB oficial da rede (#919)' => sub {
  my $dbh = $t->app->schema->storage->dbh;
  skip_all 'sem clean.ideb_redes' unless $dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')});
  my $json = $t->get_ok($path . '/performance')->status_is(200)->tx->res->json;
  my ($p) = grep { defined $_->{ideb_medio} && $_->{rede} =~ /^(Municipal|Estadual)$/ } $json->@*;
  skip_all 'sem IDEB no município' unless $p;
  my @k = (3550308, lc $p->{rede}, $p->{etapa}, $p->{ano});
  my ($of, $n, $ap, $mt) = $dbh->selectrow_array(q{SELECT ideb_observado, nota_media, aprovacao_si_4, nota_matematica
    FROM clean.ideb_redes WHERE codigo_ibge = ? AND rede = ? AND etapa = ? AND ano = ?}, undef, @k);
  my $inseri = !defined $of;
  if ($inseri) {   # a base de fixtures não tem o oficial: valores do teste
    ($of, $n, $ap, $mt) = (1.2, 1.31, 91.5, undef);
    $dbh->do(q{INSERT INTO clean.ideb_redes (codigo_ibge, sg_uf, rede, etapa, ano, ideb_observado, nota_media, aprovacao_si_4)
      VALUES (?, 'SP', ?, ?, ?, ?, ?, ?)}, undef, @k, $of, $n, $ap);
  }
  my ($q) = grep { $_->{rede} eq $p->{rede} && $_->{etapa} eq $p->{etapa} && $_->{ano} == $p->{ano} }
    $t->get_ok($path . '/performance')->tx->res->json->@*;
  is $q->{ideb_origem}, 'inep', 'a origem';
  is $q->{ideb_medio}, sprintf('%.1f', $of), "o oficial ($q->{rede} · $q->{etapa} · $q->{ano})";
  ok defined $q->{ideb_media_escolas}, 'a média das escolas segue ao lado';
  # #928 (CR-03): as partes vêm da mesma fonte do IDEB
  is $q->{nota_media}, (defined $n ? sprintf('%.2f', $n) : undef), 'a nota padronizada oficial';
  is $q->{aprovacao_media}, (defined $ap ? sprintf('%.2f', $ap) : undef), 'a aprovação oficial';
  is $q->{nota_matematica}, (defined $mt ? sprintf('%.2f', $mt) : undef), 'a matemática oficial (undef se o INEP não divulga)';
  ok exists $q->{nota_media_escolas} && exists $q->{aprovacao_media_escolas}, 'as médias das escolas ao lado';
  my ($sem) = grep { $_->{ideb_origem} eq 'media_escolas' } $json->@*;
  if ($sem) {
    is $sem->{ideb_medio}, $sem->{ideb_media_escolas}, 'sem o oficial: a média das escolas';
    is $sem->{nota_media}, $sem->{nota_media_escolas}, '…e as partes também';
  }
  $dbh->do(q{DELETE FROM clean.ideb_redes WHERE codigo_ibge = ? AND rede = ? AND etapa = ? AND ano = ?}, undef, @k) if $inseri;
};

done_testing;