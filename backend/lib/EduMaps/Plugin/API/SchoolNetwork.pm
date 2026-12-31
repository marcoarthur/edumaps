package EduMaps::Plugin::API::SchoolNetwork;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

has network_path => '/api/network';

sub register ($self, $app, @args) {
  my $r = $app->routes;
  my $api = $r->under($self->network_path);

  my $check = [codigo_ibge => qr/\d{7}/];

  $api->get('/:codigo_ibge/summary' => $check)->to('school_network#summary')->name('network_summary');
  $api->get('/:codigo_ibge/schools' => $check)->to('school_network#schools')->name('network_schools');
  $api->get('/:codigo_ibge/performance' => $check)->to('school_network#performance')->name('network_performance');
  $api->get('/:codigo_ibge/markers' => $check)->to('school_network#markers')->name('network_markers');

  $api->get('/:codigo_ibge/profile' => $check)->to('school_network#network_profile')->name('network_profile');
  # #643 (QG-03 da P5): a lista das creches conveniadas com a prefeitura
  $api->get('/:codigo_ibge/conveniadas' => $check)->to('school_network#conveniadas')->name('network_conveniadas');

  # #648 (QG-04 da P5): comparar as redes municipais da UF
  $r->get('/api/redes/comparar')->to('school_network#comparar')->name('redes_comparar');
  # #797 (DU-01): as prefeituras da UF com o PDDE retido pela pendência da prefeitura
  $r->get('/api/redes/pdde-retido')->to('school_network#pdde_retido')->name('redes_pdde_retido');
  # #1117 (BP-02): o indício de acúmulo na folha, só as contagens de cada rede da UF
  $r->get('/api/redes/acumulo')->to('school_network#acumulo')->name('redes_acumulo');
  $r->get('/api/redes/efetivos')->to('school_network#efetivos')->name('redes_efetivos');   # #1121
  # #825 (GE-01): o mapa da UF (os municípios por um indicador) e a malha dela
  $r->get('/api/redes/mapa-uf')->to('school_network#mapa_uf')->name('redes_mapa_uf');
  $r->get('/api/redes/mapa-uf/malha')->to('school_network#mapa_uf_malha')->name('redes_mapa_uf_malha');
  # #714: as UEx do município sem escola ligada (dado público da CGU).
  $r->get('/api/redes/:codigo_ibge/pdde/uex-nao-ligadas' => $check)->to('school_network#pdde_uex_nao_ligadas')->name('redes_pdde_uex_nao_ligadas');
  # #691 (épico #689): o que pesa no IDEB da rede
  $r->get('/api/redes/:codigo_ibge/contexto-ideb' => $check)->to('school_network#contexto_ideb')->name('redes_contexto_ideb');
  # #695: a rede entre as redes da UF
  $r->get('/api/redes/:codigo_ibge/contexto-ideb/entre-redes' => $check)->to('school_network#contexto_ideb_entre_redes')->name('redes_contexto_ideb_entre_redes');
  # #880/#881 (épico #689): onde o IDEB perde, por escola da rede, e a série das medianas
  $r->get('/api/redes/:codigo_ibge/ideb-decomposto' => $check)->to('school_network#ideb_decomposto')->name('redes_ideb_decomposto');
  # #882: as redes municipais pelo quanto o fluxo tira do IDEB (público)
  $r->get('/api/ideb-decomposto/redes')->to('school_network#ideb_decomposto_redes')->name('ideb_decomposto_redes');
  # #693: o mapa da rede no território
  $r->get('/api/redes/:codigo_ibge/territorio' => $check)->to('school_network#territorio')->name('redes_territorio');
}

1;