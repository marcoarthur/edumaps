package EduMaps::Plugin::API::BaseAnalise;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

# Base de análise (#439): exportação pública, sem login, uma UF por vez.
sub register ($self, $app, @args) {
  my $r = $app->routes;
  $r->get('/api/base-analise')->to('base_analise#index')->name('base_analise');
  $r->get('/api/base-analise/csv')->to('base_analise#csv')->name('base_analise_csv');
  $r->get('/api/base-analise/dicionario')->to('base_analise#dicionario')->name('base_analise_dicionario');
  # #580 (QG-02 da P6): a folha por município
  $r->get('/api/base-analise/folha-municipios.csv')->to('base_analise#folha_municipios')->name('base_analise_folha_municipios');
  $r->get('/api/base-analise/folha-municipios-dicionario.csv')->to('base_analise#folha_municipios_dicionario')->name('base_analise_folha_municipios_dicionario');
  # #696 (épico #689): a síntese do contexto do IDEB de todas as redes da UF
  $r->get('/api/base-analise/contexto-ideb-redes.csv')->to('base_analise#contexto_redes')->name('base_analise_contexto_redes');
  $r->get('/api/base-analise/contexto-ideb-redes-dicionario.csv')->to('base_analise#contexto_redes_dicionario')->name('base_analise_contexto_redes_dicionario');
  # #782 (DS-05): o dinheiro da educação dos municípios da UF num exercício
  $r->get('/api/base-analise/dinheiro-municipios.csv')->to('base_analise#dinheiro_municipios')->name('base_analise_dinheiro_municipios');
  $r->get('/api/base-analise/dinheiro-municipios-dicionario.csv')->to('base_analise#dinheiro_municipios_dicionario')->name('base_analise_dinheiro_municipios_dicionario');
}

1;
