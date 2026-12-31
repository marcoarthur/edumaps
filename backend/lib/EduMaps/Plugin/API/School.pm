package EduMaps::Plugin::API::School;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

has school_path => '/api/school';
has analytic_path => '/api/analytics';

sub register ($self, $app, @args) {
  my $r = $app->routes;
  my $api = $r->under($self->school_path);

  my $check = [cod_inep => qr/\d{8}/];

  $api->get('/:cod_inep/panel/info' =>$check)->to('school#panel_info')->name('panel_school_info');

  $api->get('/:cod_inep/profile' => $check)->to('school#profile')->name('school_profile');

  $api->get('/:cod_inep/ivet' => $check)->to('school#ivet')->name('school_ivet');

  $api->get('/:cod_inep/isocrona' => $check)->to('school#isocrona')->name('school_isocrona');
  # #780 (DS-03): a evolução das matrículas da escola, pública
  $api->get('/:cod_inep/matriculas' => $check)->to('school#matriculas')->name('school_matriculas');
  # #798 (DU-02): as escolas públicas vizinhas na mesma etapa, pública
  $api->get('/:cod_inep/matriculas/vizinhas' => $check)->to('school#matriculas_vizinhas')->name('school_matriculas_vizinhas');
  # #429 (AN-10 da P3): o mercado em volta da escola, público
  # #953 (épico #962): o Mural Público da Escola, sem login (só o publicado).
  $api->get('/:cod_inep/mural' => $check)->to('gestor_mural#feed')->name('school_mural');
  # #954: a página pública do Mural, em HTML renderizado no servidor (indexável,
  # MP-08). Fora de /api: o nginx encaminha /mural/ ao backend.
  $r->get('/mural/:cod_inep' => $check)->to('mural_publico#pagina')->name('mural_pagina');
  # #957: contestar uma entrada (formulário HTML, sem login)
  $r->post('/mural/:cod_inep/contestar' => $check)->to('mural_publico#contestar')->name('mural_contestar');
  # #956: o arquivo da versão atual de um documento publicado (com o arquivo público)
  # #980: a imagem no ar (a capa) e o pedido de retirada (sem login)
  $r->get('/mural/:cod_inep/imagem/:id' => [ @$check, id => qr/\d+/ ])->to('mural_publico#imagem')->name('mural_imagem');
  $r->post('/mural/:cod_inep/imagem/:id/retirada' => [ @$check, id => qr/\d+/ ])->to('mural_publico#retirada')->name('mural_imagem_retirada');
  $r->get('/mural/:cod_inep/documento/:id' => [ @$check, id => qr/\d+/ ])->to('mural_publico#documento')->name('mural_documento');
  $api->get('/:cod_inep/mercado' => $check)->to('school#mercado')->name('school_mercado');
  # #634 (fase 2 da #429): o mercado em volta de um ponto do mapa e a camada guia
  $r->get('/api/mercado/setores')->to('school#mercado_setores')->name('mercado_setores');
  # #641 (QM-03 da P3): a oferta da etapa no mapa guia
  $r->get('/api/mercado/escolas')->to('school#mercado_escolas')->name('mercado_escolas');
  # #645 (QV-03 da P6): as crianças longe de uma escola com a etapa
  $r->get('/api/mercado/longe/:codigo_ibge' => [codigo_ibge => qr/\d{7}/])->to('school#mercado_longe')->name('mercado_longe');
  $r->get('/api/mercado/municipio/:codigo_ibge' => [codigo_ibge => qr/\d{7}/])->to('school#mercado_municipio')->name('mercado_municipio');
  $r->get('/api/mercado')->to('school#mercado_ponto')->name('mercado_ponto');

  $api->get('/:cod_inep/evolution' => $check)->to('school#evolution')->name('school_evolution');

  $api->get('/:cod_inep/info' => $check)->to('school#info')->name('school_info');

  $api->get('/:cod_inep/payroll' => $check)->to('school#payroll')->name('school_payroll');

  # #1122 (EQ-02): a equipe da escola na folha, só contagens
  $api->get('/:cod_inep/equipe' => $check)->to('school#equipe')->name('school_equipe');

  $api->get('/:cod_inep/payroll/last' => $check)->to('school#payroll_last')->name('school_last_payroll');

  # #585 (QE-01 da P2): a folha detalhada do total da Secretaria do município
  $api->get('/:cod_inep/payroll/secretaria' => $check)->to('school#payroll_secretaria')->name('school_payroll_secretaria');
  $api->get('/:cod_inep/payroll/rede' => $check)->to('school#payroll_rede')->name('school_payroll_rede');   # #610

  $api->get('/:cod_inep/finance' => $check)->to('school#finance')->name('school_finance');

  $api->get('/:cod_inep/grades' => $check)->to('school#grades')->name('school_grades');

  $api->get('/:cod_inep/full_grades' => $check)->to('school#full_grades')->name('school_full_grades');

  $api->get('/:cod_inep/professionals' => $check)->to('school#professionals')->name('school_professionals');

  $api->get('/search')->to('school#search')->name('school_search');

  $api->get('/suggestions')->to('school#search_suggestion')->name('school_search_suggestion');

  $api->get('/search/pageable')->to('school#search_pageable')->name('school_search_pageable');

  $api->get('/geo/search')->to('school#search_nearby')->name('school_nearby');

  $api->get('/cluster')->to('school#cluster_schools')->name('school_city_cluster');

  $api->get('/:cod_inep/cover' => $check)->to('school#cover')->name('school_gis_cover');

  $api->get('/scores')->to('school#scores')->name('school_scores');
}

1;
