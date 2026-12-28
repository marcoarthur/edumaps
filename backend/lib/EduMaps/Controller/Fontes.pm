package EduMaps::Controller::Fontes;
use Mojo::Base 'EduMaps::Controller::Base', -signatures;
use EduMaps::Fontes;
use Mojo::UserAgent;

# GET /api/fontes — catálogo público das fontes (#428). Cache de 10 min por
# processo: anos e cargas mudam com uma carga nova, não a cada pedido.
my ($CACHE, $CACHE_EM) = (undef, 0);

sub index ($self) {
  if (!$CACHE || time - $CACHE_EM > 600) {
    $CACHE    = EduMaps::Fontes->resolver($self->app->schema->storage->dbh);
    $CACHE_EM = time;
  }
  $self->res->headers->cache_control('public, max-age=600');
  $self->render(json => $CACHE);
}

# GET /api/fontes/motor — a versão do eduBR que o serviço analítico usa
# (#1091), lida do /health dele: { edubr => {versao, commit, tag_fixada,
# commit_fixado, confere}, edumaps_analytics }. O pino é
# analysis/edumapsr/inst/edubr.lock. Timeout curto (a página de fontes não
# espera o serviço) e cache de 10 min, como o catálogo; fora do ar, 503.
my ($MOTOR, $MOTOR_EM) = (undef, 0);

sub motor ($self) {
  if (!$MOTOR || time - $MOTOR_EM > 600) {
    my $url = $self->app->analytics->url . '/health';
    my $h = eval {
      my $res = Mojo::UserAgent->new(connect_timeout => 2, inactivity_timeout => 3, request_timeout => 4)
        ->get($url)->result;
      $res->is_success ? $res->json : undef;
    };
    my $edubr = ref $h eq 'HASH' ? $h->{edubr} : undef;
    unless (ref $edubr eq 'HASH') {
      $self->res->headers->cache_control('no-store');
      return $self->render(json => { error => 'O serviço analítico não respondeu agora.' }, status => 503);
    }
    $MOTOR = {
      edubr => { map { $_ => $edubr->{$_} } qw(versao commit tag_fixada commit_fixado confere) },
      edumaps_analytics => $h->{edumaps_analytics},
    };
    $MOTOR_EM = time;
  }
  $self->res->headers->cache_control('public, max-age=600');
  $self->render(json => $MOTOR);
}

1;
