# t/osm_vias_separadas.t
# #1044 (rodada OE, OE-03): as vias vêm numa consulta própria, só no raio da
# medida (500 m) e só as ruas (way). Se ela falha, a busca dos equipamentos
# fica e a confiabilidade fica "não medida". Overpass simulado (sem rede).
use Mojo::Base -strict, -signatures;
use Test2::V0;
use utf8;
use lib qw(./lib);
use EduMaps::Schema;
use EduMaps::Model::OSM;

{
  package Test::OSM::Vias;
  use Mojo::Base 'EduMaps::Services::OSM', -signatures;
  our ($FIXTURE, $FALHA_VIAS, @QL) = (undef, 0);
  sub new($class, %args) { $class->SUPER::new(%args, offline => 1, fixture => $FIXTURE) }
  sub run($self) {
    my $ql = $self->query->to_ql;
    push @QL, $ql;
    die "Overpass: Inactivity timeout\n" if $FALHA_VIAS && $ql =~ /way\["highway"\]/;
    return $self->SUPER::run;
  }
}

my $sch = eval { EduMaps::Schema->go };
skip_all 'sem banco disponível (rode com EDUMAPS_DB_HOST=127.0.0.1)' unless $sch;
my $dbh = $sch->storage->dbh;
my $e = $dbh->selectrow_hashref(q{SELECT co_entidade, nu_ano_censo, latitude, longitude FROM clean.censo_escolas
  WHERE latitude IS NOT NULL AND longitude IS NOT NULL AND geometry IS NOT NULL ORDER BY co_entidade LIMIT 1});
skip_all 'sem escola no censo local' unless $e;
my ($lat, $lon) = (0 + $e->{latitude}, 0 + $e->{longitude});

# uma biblioteca e uma rua de ~200 m ao lado da escola (ids fora do OSM real)
$Test::OSM::Vias::FIXTURE = { version => 0.6, generator => 'teste-1044', elements => [
  { type => 'node', id => 9104401, lat => $lat, lon => $lon, tags => { amenity => 'library', name => 'Biblioteca São João 1044' } },
  { type => 'node', id => 9104402, lat => $lat + 0.0005, lon => $lon - 0.001 },
  { type => 'node', id => 9104403, lat => $lat + 0.0005, lon => $lon + 0.001 },
  { type => 'way', id => 9104404, nodes => [ 9104402, 9104403 ], tags => { highway => 'residential' } },
] };

$dbh->begin_work;
my $model = EduMaps::Model::OSM->new(schema => $sch, service_class => 'Test::OSM::Vias', cache_ttl_days => 30);
my $busca = sub (%o) { $model->osm_for_school(co_entidade => $e->{co_entidade}, raio => 1000, refresh => 1, %o) };

subtest 'com as vias: duas consultas, a das vias só de ruas e em 500 m' => sub {
  @Test::OSM::Vias::QL = ();
  my $r = $busca->(profiles => [ 'educacao', 'malha_viaria' ]);
  is scalar @Test::OSM::Vias::QL, 2, 'duas consultas ao Overpass';
  unlike $Test::OSM::Vias::QL[0], qr/highway/, 'a dos equipamentos sem as vias';
  like $Test::OSM::Vias::QL[1], qr/way\["highway"\]\(around:500,/, 'a das vias: só ways, em 500 m';
  is $r->{profiles}, [ 'educacao', 'malha_viaria' ], 'a seleção registra a medida';
  ok $r->{vias_digest} && $r->{vias_digest} ne $r->{digest}, 'o digest próprio das vias';
  ok !$r->{vias_falhou}, 'sem falha';
  my $c = $model->iv_mobilidade_completude_malha(co_entidade => $e->{co_entidade});
  is $c->{extraido}, 1, 'a confiabilidade medida pela seleção (a tela)';
  ok $c->{valor} > 0, "com densidade ($c->{valor} m/km²)";
  is $c->{digest}, $r->{vias_digest}, '…com o digest das vias';
  my $c2 = $model->iv_mobilidade_completude_malha(co_entidade => $e->{co_entidade}, nu_ano_censo => $r->{nu_ano_censo},
    digest => $r->{vias_digest}, profiles => $r->{profiles});
  is $c2->{valor}, $c->{valor}, 'o caminho do job dá o mesmo valor';
  # o nome com acento: o banco devolve texto já decodificado (pg_enable_utf8);
  # antes o decode_json (que espera bytes) dava 500 no status do entorno
  my $gj = $model->school_pois_geojson($e->{co_entidade}, $r->{nu_ano_censo});
  ok( (grep { ($_->{properties}{nome} // '') eq 'Biblioteca São João 1044' } @{ $gj->{features} }), 'o nome com acento no GeoJSON');
  my $sum = $model->school_pois_summary($e->{co_entidade}, $r->{nu_ano_censo});
  ok !grep({ ($_->{categoria} // $_->{category} // '') =~ /highway/ } @{ $sum->{resumo} // [] }), 'a rua não entra no resumo dos equipamentos';
};

subtest 'a consulta das vias falha: a busca fica, a medida não' => sub {
  local $Test::OSM::Vias::FALHA_VIAS = 1;
  @Test::OSM::Vias::QL = ();
  my $r = $busca->(profiles => [ 'educacao', 'malha_viaria' ]);
  ok $r->{related} >= 1, 'os equipamentos relacionados';
  ok $r->{vias_falhou}, 'a falha das vias avisada';
  is $r->{profiles}, ['educacao'], 'a seleção sem a medida';
  my $c = $model->iv_mobilidade_completude_malha(co_entidade => $e->{co_entidade});
  is [ @$c{qw(extraido valor)} ], [ 0, undef ], 'a confiabilidade "não medida"';
};

subtest 'sem as vias: uma consulta só' => sub {
  @Test::OSM::Vias::QL = ();
  my $r = $busca->(profiles => ['educacao']);
  is scalar @Test::OSM::Vias::QL, 1, 'uma consulta';
  ok !exists $r->{vias_digest}, 'sem o digest das vias';
};

$dbh->rollback;
done_testing;
