package EduMaps::Plugin::LimiteConsulta;
use utf8;
use Mojo::Base 'Mojolicious::Plugin', -signatures;

# #949 (LX-04): limite de tempo por consulta nos pedidos web.
#
# O banco não tem statement_timeout. Quando o cliente desiste (o navegador,
# o nginx), a consulta continua rodando, e o mesmo pedido repetido empilha
# cópias dela até derrubar as outras telas (rodada LX, load 19 no LXC).
#
# O limite vale só no pedido web: o plugin faz SET statement_timeout na
# conexão do app antes do dispatch e RESET no fim. Os jobs do Minion (carga,
# análise, relatórios), que são longos por natureza, não passam pelo
# dispatch e seguem sem limite. A consulta que passa do limite é cancelada
# pelo Postgres e o pedido responde 503 com uma mensagem clara.
#
# Configuração: `limite_consulta_web` (segundos) no edu_maps.conf, ou
# EDUMAPS_LIMITE_CONSULTA_WEB no ambiente (vale mais que o conf). 0 desliga.
# Padrão: 120 s (a base de análise por escola de MT leva 106 s no LXC).

our $PADRAO = 120;

sub segundos ($app) {
  my $v = $ENV{EDUMAPS_LIMITE_CONSULTA_WEB} // $app->config->{limite_consulta_web} // $PADRAO;
  return ($v =~ /^\d+(?:\.\d+)?$/) ? 0 + $v : $PADRAO;
}

# O erro do Postgres para o cancelamento por tempo (SQLSTATE 57014).
sub e_tempo_esgotado ($e) {
  return 0 unless defined $e;
  my $msg = ref $e && eval { $e->can('message') } ? $e->message : "$e";
  return $msg =~ /canceling statement due to statement timeout/ ? 1 : 0;
}

sub register ($self, $app, $conf = {}) {
  $app->hook(around_dispatch => sub ($next, $c) {
    my $s   = segundos($app);
    my $dbh = $s > 0 ? eval { $app->schema->storage->dbh } : undef;
    if ($dbh) {
      my $ms = int($s * 1000);
      eval { $dbh->do("SET statement_timeout = $ms"); 1 } or $dbh = undef;
    }
    my $ok = eval { $next->(); 1 };
    my $err = $@;
    # RESET mesmo se o pedido morreu: a conexão é reusada por timers e,
    # nos testes, pelos jobs executados no mesmo processo.
    eval { $dbh->do('RESET statement_timeout'); 1 } if $dbh;
    die $err unless $ok;
  });

  # A exceção de tempo esgotado vira 503 com JSON, não a página de erro 500.
  $app->hook(before_render => sub ($c, $args) {
    return unless ($args->{template} // '') eq 'exception';
    return unless e_tempo_esgotado($c->stash('exception'));
    $args->{status} = 503;
    $args->{json}   = {
      erro     => 'tempo_esgotado',
      mensagem => 'A consulta passou do tempo limite e foi interrompida. Tente de novo em instantes ou com um recorte menor.',
      limite_s => segundos($app),
    };
    $c->res->headers->header('Retry-After' => 30);
  });

  return $self;
}

1;
