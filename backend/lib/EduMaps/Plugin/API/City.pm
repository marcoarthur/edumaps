package EduMaps::Plugin::API::City;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

has city_path => '/api/city';
has analytic_path => '/api/analytics';

sub register ($self, $app, @args) {
  my $r = $app->routes;
  my $api = $r->under($self->city_path);

  my $check = [codigo_ibge => qr/\d{7}/];

  $api->get('/:codigo_ibge/details' => $check)->to('city#details')->name('city_details');
  $api->get('/:codigo_ibge/schools' => $check)->to('city#schools')->name('city_schools');
  $api->get('/:codigo_ibge/osm_features' => $check)->to('city#osm_features')->name('city_osm_features');
  $api->get('/:codigo_ibge/payroll' => $check)->to('city#payroll')->name('city_payroll');
  $api->get('/:codigo_ibge/payroll/overall' => $check)->to('city#overall_payroll')->name('city_overall_payroll');
  $api->get('/:codigo_ibge/payroll/details' => $check)->to('city#payroll_details')->name('city_payroll_details');
  # #601 (QC-01 da P2): a lista do ano dos abaixo do piso na rede (JSON ou CSV)
  $api->get('/:codigo_ibge/piso' => $check)->to('city#piso')->name('city_piso');
  # #614 (QF-01 da P2): o painel financeiro da rede municipal pelo município
  $api->get('/:codigo_ibge/finance' => $check)->to('city#finance')->name('city_finance');
  $api->get('/:codigo_ibge/finance/anos' => $check)->to('city#finance_anos')->name('city_finance_anos');
  # #722: o dinheiro da educação no município (página pública, só dado público)
  $api->get('/:codigo_ibge/dinheiro' => $check)->to('city#dinheiro')->name('city_dinheiro');
  $api->get('/:codigo_ibge/dinheiro.csv' => $check)->to('city#dinheiro_csv')->name('city_dinheiro_csv');
  $api->get('/:codigo_ibge/payroll/rede' => $check)->to('city#payroll_rede')->name('city_payroll_rede');
  $api->get('/search/:name')->to('city#search_by_name')->name('city_search_by_name');
  $api->get('/detail/:name')->to('city#detail_by_name')->name('city_detail_by_name');
  $api->get('/suggestions')->to('city#search_suggestions')->name('city_search_suggestions');

  # ------------------------------------------------------------
  # Grupo /api/analytics
  # ------------------------------------------------------------
  my $analytics = $r->under($self->analytic_path);
  $analytics->get('/city/:codigo_ibge/details' => $check)
  ->to('city#analytic_details')->name('city_analytic_details');

  $analytics->get('/cities/search')
  ->to('city#search_for_complete')->name('search_analityc_cities');

  $analytics->get('/cities/markers')
  ->to('city#search_in_bbox')->name('search_markers');

  $analytics->get('/city/search')
  ->to('city#search_analytic')->name('search_analytic');

  $analytics->get('/city/similar_to')->to('city#similar_cities')->name('similars');
}

1;
