use Mojo::Base -strict, -signatures;
use Test2::V0;
use File::Temp ();
use lib qw(./lib);
use Mojo::URL;
use EduMaps::Services::OSM;
use EduMaps::Services::OSM::Query;

# Garante que falhas de rede/HTTP/fixture PROPAGAM (não virem um "sucesso"
# silencioso com 0 POIs). Regressão do bug em que o erro do Overpass era
# engolido (job "finished" com raw nulo e related 0).

my $q = EduMaps::Services::OSM::Query->new(
  target  => { type => 'around', lat => -23.5, lon => -46.6, raio => 800 },
  profile => 'equipamentos_publicos',
);

subtest 'offline sem fixture morre (die sincrono)' => sub {
  my $svc = EduMaps::Services::OSM->new(
    query   => $q,
    offline => 1,
    fixture => 't/fixtures/osm/nao-existe.json',
  );

  my $err = eval { $svc->run; 1 } ? undef : $@;
  ok $err, 'run morre quando a fixture nao existe';
  like $err, qr/fixture n/i, 'mensagem fala da fixture';
};

subtest 'erro do _request propaga pelo run e pelo run_p' => sub {
  {
    package Test::OSM::Failing;
    use Mojo::Base 'EduMaps::Services::OSM', -signatures;
    sub _request($self, $ql) {
      $self->_http_code(504);
      die "Overpass retornou HTTP 504: Gateway Timeout\n";
    }
  }

  # max_tentativas=1: o 504 é transitório, mas o teste não quer esperar o
  # backoff — verifica só que o erro propaga.
  my $err = eval { Test::OSM::Failing->new(query => $q, max_tentativas => 1, jitter => 0)->run; 1 } ? undef : $@;
  ok $err, 'run morre quando o _request falha (HTTP 504)';
  like $err, qr/HTTP 504/, 'erro HTTP propagado';

  my $perr;
  Test::OSM::Failing->new(query => $q, max_tentativas => 1, jitter => 0)->run_p->catch(sub { $perr = shift })->wait;
  ok $perr, 'run_p rejeita (nao engole)';
  like $perr, qr/HTTP 504/, 'run_p preserva a mensagem';
};

subtest 'falha de transporte propaga pelo run' => sub {
  my $svc = EduMaps::Services::OSM->new(
    query          => $q,
    timeout        => 3,
    max_tentativas => 1,
    jitter         => 0,
    overpass_url   => Mojo::URL->new('http://127.0.0.1:1/api/interpreter'),
  );

  my $err = eval { $svc->run; 1 } ? undef : $@;
  ok $err, 'run morre quando a conexao falha';
};

subtest '#1055: 200 com a página de erro (HTML) é falha passageira e passa ao próximo servidor' => sub {
  require Mojolicious;
  my $app = Mojolicious->new;
  $app->log->level('fatal');
  my @vistos;
  $app->routes->post('/quebrado/api/interpreter' => sub ($c) {
    push @vistos, 'quebrado';
    $c->render(data => '<html><body><p><strong style="color:#FF0000">Error</strong>: runtime error: open64: 2 No such file </p></body></html>',
      format => 'html');
  });
  $app->routes->post('/bom/api/interpreter' => sub ($c) {
    push @vistos, 'bom';
    $c->render(json => { elements => [ { type => 'node', id => 7, lat => -23.5, lon => -46.6, tags => { amenity => 'library', name => 'B' } } ] });
  });
  my $svc = EduMaps::Services::OSM->new(query => $q, max_tentativas => 1, jitter => 0, backoff_base => 0,
    lock_dir => File::Temp::tempdir(CLEANUP => 1));
  $svc->ua->server->app($app);
  my $base = $svc->ua->server->url;
  $svc->overpass_urls([ $base->clone->path('/quebrado/api/interpreter'), $base->clone->path('/bom/api/interpreter') ]);
  my $gj = $svc->run;
  is \@vistos, [qw(quebrado bom)], 'o quebrado, depois o bom';
  is scalar(@{ $gj->{features} }), 1, 'conclui pelo segundo';

  @vistos = ();
  $svc->overpass_urls([ $base->clone->path('/quebrado/api/interpreter') ]);
  like dies { $svc->run }, qr/^Overpass: falha persistente.*respondeu sem JSON: runtime error: open64/, 'o motivo do servidor no erro';
};

subtest 'offline com fixture (hashref) segue funcionando' => sub {
  my $svc = EduMaps::Services::OSM->new(
    query   => $q,
    offline => 1,
    fixture => {
      elements => [
        { type => 'node', id => 1, lat => -23.5, lon => -46.6,
          tags => { amenity => 'library', name => 'Biblioteca' } },
      ],
    },
  );

  my $gj = $svc->run;
  is $gj->{type}, 'FeatureCollection', 'FeatureCollection';
  is scalar(@{ $gj->{features} }), 1, 'uma feature';
  is $gj->{features}[0]{properties}{name}, 'Biblioteca', 'nome preservado';
};

done_testing;
