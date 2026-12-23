package EduMaps::Task::OSM;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use EduMaps::Task::OSM::Query;
use EduMaps::Services::OSM::Query;
use Minion::Task::Generator qw/task/;
use Syntax::Keyword::Try;
use EduMaps::Util::MinionFila qw(minion_fila);
require EduMaps::Model::OSM;

sub register ($self, $app, $config){
  $app->minion->add_task(query_osm => \&_query_osm);
  $app->minion->add_task(
    query_osm_school => task {
      sub   => \&_query_osm_school,
      roles => { '+Progress' => { log => $app->log } },
    }
  );
  $app->helper(get_osm => \&_enqueue_osm_task);
  $app->helper(get_osm_school => \&_enqueue_osm_school_task);
}

# #1049 (CV-03): a falha da busca em palavras, para a tela. A queda do
# serviço de mapas (Overpass: HTTP, rede, timeout) tem a frase própria; as
# outras perdem o "at <arquivo> line N" (o caminho do servidor não sai daqui).
our $FALHA_MAPAS = 'O serviço de mapas (OpenStreetMap) não respondeu agora. Se havia uma busca anterior, os equipamentos dela continuam; tente de novo mais tarde.';

# #1055 (AR-02): os servidores do Overpass do Painel de Configuração; sem a
# config (ou se ela falhar), o servidor de sempre.
sub overpass_urls ($app) {
  my $u = eval { $app->model('AppConfig')->osm_config->{overpass_urls} };
  return $u && @$u ? $u : [ $EduMaps::Services::OSM::OVERPASS_PADRAO ];
}

sub mensagem_falha ($err) {
  my $m = "$err";
  return $FALHA_MAPAS if $m =~ /Overpass|timeout|Bad Gateway|Service Unavailable|Gateway Time-?out|Falha na conex/i;
  $m =~ s/\s+at\s+\S+\s+line\s+\d+\.?//g;
  $m =~ s/\s+\z//;
  return length $m ? $m : 'A busca do entorno falhou. Tente de novo mais tarde.';
}

sub _query_osm($job, $city_id) {
  my $query = EduMaps::Task::OSM::Query->new(
    municipio     => $city_id,
    log           => $job->app->log,
    config        => $job->app->config,
    save_db       => 1,
    _minion_job   => $job,
  );

  my $geojson;
  try {
    $geojson = $query->from_osm;
  } catch($err) {
    $job->app->log->error("Error querying OSM for $city_id: $err");
    return $job->fail(mensagem_falha($err));
  }

  return $job->finish($geojson);
}

sub _query_osm_school($job, $args) {
  my $app  = $job->app;
  $args  //= {};

  my $co       = $args->{co_entidade};
  my $raio     = $args->{raio} // 1000;
  my $profiles = $args->{profiles} // ['equipamentos_publicos'];

  return $job->fail('co_entidade é obrigatório') unless defined $co;

  return $job->fail('raio deve ser um inteiro entre 100 e 10000 metros')
    unless $raio =~ /^\d+$/ && $raio >= 100 && $raio <= 10_000;

  return $job->fail('profiles deve ser uma lista')
    unless ref $profiles eq 'ARRAY' && @$profiles;

  for my $p (@$profiles) {
    return $job->fail("catálogo OSM inválido: $p")
      unless EduMaps::Services::OSM::Query->valid_profile($p);
  }

  my $model = EduMaps::Model::OSM->new(
    ( $app->config->{osm_cache_ttl_days}
      ? (cache_ttl_days => $app->config->{osm_cache_ttl_days}) : () ),
    ( $app->config->{osm_service_class}
      ? (service_class => $app->config->{osm_service_class}) : () ),
    ( defined $app->config->{osm_min_interval}
      ? (min_interval => $app->config->{osm_min_interval}) : () ),
    overpass_urls => overpass_urls($app),   # #1055
  );

  # Encaminha o progresso do Model/Service para as "notes" do job
  # (é o que o monitor_job transmite por SSE ao usuário).
  $model->on(progress => sub ($evt, $p) {
    $job->progress($p->{percent} // 0, $p->{message} // '');
  });

  $job->progress(2, 'Iniciando consulta OSM');

  my $res;
  try {
    $res = $model->osm_for_school(
      co_entidade => $co,
      raio        => 0 + $raio,
      profiles    => $profiles,
      (defined $args->{nu_ano_censo} ? (nu_ano_censo => 0 + $args->{nu_ano_censo}) : ()),
      (defined $args->{refresh} ? (refresh => $args->{refresh} ? 1 : 0) : ()),
    );
  } catch($err) {
    # #1049 (CV-03): o texto técnico fica no log; a tela recebe palavras
    $app->log->error("Error querying OSM POIs for school $co: $err");
    return $job->fail({ error => mensagem_falha($err) });
  }

  $job->progress(100, 'Concluído');

  # Indicador de qualidade do OSM (#131 e2): devolve a completude da malha
  # viária quando a extração pediu o perfil `malha_viaria` (sob demanda).
  my $completude;
  if (grep { $_ eq 'malha_viaria' } @$profiles) {
    # #1044: a medida usa a consulta própria das vias; se ela falhou, "não medida"
    $completude = $model->iv_mobilidade_completude_malha(
      co_entidade  => $co,
      nu_ano_censo => $res->{nu_ano_censo},
      digest       => $res->{vias_digest} // $res->{digest},
      profiles     => $res->{profiles},
    );
  }

  return $job->finish({
    co_entidade  => 0 + $co,
    nu_ano_censo => $res->{nu_ano_censo},
    raio         => $res->{raio},
    profiles     => $res->{profiles},
    digest       => $res->{digest},
    related      => $res->{related},
    updated_at   => $res->{updated_at},
    (defined $completude ? (completude_malha => $completude) : ()),
    ($res->{vias_falhou} ? (vias_falhou => 1) : ()),
  });
}

# Fila: `minion_filas.query_osm` no config (testes usam uma fila própria para
# o minion local não pegar o job); sem entrada, `default`.
sub _enqueue_osm_task($app, $cod_ibge) {
  return $app->minion->enqueue(
    query_osm => [$cod_ibge] => { attempts => 3, queue => minion_fila($app, 'query_osm') }
  );
}

sub _enqueue_osm_school_task($app, $args = {}) {
  return $app->minion->enqueue(
    query_osm_school => [$args] => {
      attempts => 3,
      queue    => $app->config->{osm_queue} // 'default',
      notes    => { co_entidade => $args->{co_entidade} },
    }
  );
}

1;
