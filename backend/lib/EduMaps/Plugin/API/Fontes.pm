package EduMaps::Plugin::API::Fontes;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

# Fontes e metodologia (#428): catálogo público, sem login.
sub register ($self, $app, @args) {
  $app->routes->get('/api/fontes')->to('fontes#index')->name('fontes');
  # #1091: a versão do eduBR (o motor dos relatórios) que roda no serviço
  # analítico, diante do pino do EduMaps.
  $app->routes->get('/api/fontes/motor')->to('fontes#motor')->name('fontes_motor');
}

1;
