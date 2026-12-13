package EduMaps::Task::DadosAbertosMonitor;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;
use DateTime;
use Time::HiRes qw(time);
use Mojo::JSON qw(encode_json);
use EduMaps::Model::DadosAbertosMonitor;
use EduMaps::Model::AppConfig;
use EduMaps::Bots::Notifier;
use EduMaps::Util::MinionFila qw(minion_fila);

# ============================================================================
# MONITORAMENTO DIÁRIO DO DADOS.GOV.BR (#885)
# ============================================================================
#
# Task Minion `dados_abertos_monitor` (o padrão autorreagendável da
# `planos_alertas`):
#
#   - DIÁRIA, às 03:00 de America/Sao_Paulo (fora do horário comercial);
#   - coleta os conjuntos novos ou atualizados desde a última execução
#     bem-sucedida, classifica e grava (EduMaps::Model::DadosAbertosMonitor);
#   - NÃO baixa nem carrega dado nenhum: só os metadados do catálogo;
#   - avisa pelo bot do Telegram (ação `admin_notification`, se o admin a
#     liberou) só quando há item com `avaliar_inclusao` (70 pontos ou mais);
#   - erro da API: registrado, o estado não avança, a cadeia segue;
#   - desligado (integrations.dados_gov.enabled = 0): não roda, segue a
#     cadeia (pode ser ligado depois sem reiniciar o worker);
#   - lock Minion `dados_abertos_monitor` — uma execução por vez;
#   - início: boot do worker e o helper `dados_abertos_monitor_start`.
#     `{manual => 1}` roda uma vez sem reagendar.

our $TASK       = 'dados_abertos_monitor';
our $HORA       = 3;
our $LOCK_TTL   = 3_600;
our $DELAY_LOCK = 900;
our $TZ         = 'America/Sao_Paulo';

sub register ($self, $app, @args) {
  $app->minion->add_task($TASK => \&_run);
  $app->helper(dados_abertos_monitor_start => sub ($c) { iniciar($c->app) });

  $app->minion->on(worker => sub ($minion, $worker) {
    $worker->once(wait => sub {
      my $ok = eval { iniciar($app); 1 };
      $app->log->warn("$TASK no boot do worker falhou: $@") unless $ok;
    });
  });
}

sub segundos_ate_proxima ($agora = undef) {
  $agora //= DateTime->now(time_zone => $TZ);
  $agora = $agora->clone->set_time_zone($TZ);
  my $alvo = $agora->clone->set(hour => $HORA, minute => 0, second => 0, nanosecond => 0);
  $alvo->add(days => 1) if $alvo <= $agora;
  return $alvo->epoch - $agora->epoch;
}

sub _agendado ($app) {
  my $jobs = $app->minion->jobs({ tasks => [$TASK], queues => [minion_fila($app, $TASK)],
                                  states => [qw(inactive active)] });
  while (my $j = $jobs->next) {
    return 1 unless ref $j->{args} eq 'ARRAY' && ref $j->{args}[0] eq 'HASH' && $j->{args}[0]{manual};
  }
  return 0;
}

sub iniciar ($app) {
  return { ok => 1, ja_ativo => 1 } if _agendado($app);
  my $id = $app->minion->enqueue($TASK => [{}] => {
    attempts => 1, queue => minion_fila($app, $TASK), delay => segundos_ate_proxima() });
  return { ok => 1, job_id => $id };
}

sub _run ($job, $estado = {}) {
  my $app    = $job->app;
  my $minion = $job->minion;
  $estado = {} unless ref $estado eq 'HASH';
  my $manual = $estado->{manual} ? 1 : 0;

  if (my $ant = $estado->{anterior}) {
    eval { my $j = $minion->job($ant); $j->remove if $j && $j->info->{state} eq 'finished'; };
  }

  my $guard = $minion->guard($TASK, $LOCK_TTL);
  unless ($guard) {
    return $job->finish({ parado => 'lock' }) if $manual;
    return $job->finish({ adiado => 'lock', proximo => _reagendar($job, $DELAY_LOCK) });
  }
  my $r = eval { executar($app) } // { status => 'erro', erro => ($@ || 'falha desconhecida') };
  undef $guard;

  return $job->finish($r) if $manual;
  return $job->finish({ %$r, items => undef, proximo => _reagendar($job, segundos_ate_proxima()) });
}

sub _reagendar ($job, $delay) {
  return $job->minion->enqueue($TASK => [{ anterior => $job->id }] => {
    attempts => 1, queue => $job->info->{queue}, delay => $delay });
}

# Uma execução completa: config, coleta/classificação, log estruturado e o
# aviso. Exposto para teste. %o: monitor (injeção), notifier (injeção).
sub executar ($app, %o) {
  my $t0  = time;
  my $cfg = EduMaps::Model::AppConfig->new(schema => $app->schema)->dados_gov_config;
  unless ($cfg->{enabled}) {
    $app->log->info(encode_json({ evento => $TASK, status => 'desligado' }));
    return { status => 'desligado' };
  }
  my $mon = $o{monitor} // EduMaps::Model::DadosAbertosMonitor->new(
    dbh => $app->schema->storage->dbh, api_key => $cfg->{api_key}, log => $app->log);
  my $r = $mon->executar;
  my $avaliar = grep { $_->{recommended_action} eq 'avaliar_inclusao' } @{ $r->{items} // [] };
  my $log = { evento => $TASK, status => $r->{status}, execucao => $r->{execution_id},
              novos => $r->{new_datasets_found} // 0, atualizados => $r->{updated_datasets_found} // 0,
              avaliar => 0 + $avaliar, consultas => $r->{consultas} // 0, segundos => sprintf('%.1f', time - $t0) + 0,
              ($r->{erro} ? (erro => $r->{erro}) : ()) };
  $r->{status} eq 'ok' ? $app->log->info(encode_json($log)) : $app->log->warn(encode_json($log));

  if ($r->{status} eq 'ok' && (my $md = EduMaps::Model::DadosAbertosMonitor->resumo_markdown($r))) {
    my $n = $o{notifier} // EduMaps::Bots::Notifier->new(schema => $app->schema, log => $app->log);
    $r->{notificado} = eval { $n->notify(admin_notification => $md) } ? 1 : 0;
  }
  return $r;
}

1;
