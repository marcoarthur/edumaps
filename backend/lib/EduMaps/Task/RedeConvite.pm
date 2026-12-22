package EduMaps::Task::RedeConvite;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;
use EduMaps::Channel::Email;
use EduMaps::Util::MinionFila qw(minion_fila);

# ============================================================================
# E-MAIL DO CONVITE DA ESCOLA PELA REDE (#1042, OE-01)
# ============================================================================
#
# Task Minion `rede_convite_email [{gestor_id, rede_id}]`. O convite em lote (e
# o "reenviar por e-mail") só enfileira. Como no e-mail da senha (#336), o
# TOKEN NASCE AQUI, dentro do job: os argumentos ficam gravados no banco
# (minion_jobs) e levam só os ids. O histórico do canal grava o corpo com o
# token mascarado; o convite guarda se o e-mail saiu ou falhou.

our $TASK = 'rede_convite_email';

sub register ($self, $app, @args) {
  $app->minion->add_task($TASK => \&_run);
  $app->helper(rede_convite_enfileirar => sub ($c, $gestor_id, $rede_id) {
    $c->app->minion->enqueue($TASK => [{ gestor_id => $gestor_id + 0, rede_id => $rede_id + 0 }] => {
      attempts => 1, queue => minion_fila($c->app, $TASK),
    });
  });
  # O e-mail da plataforma está pronto para mandar convites?
  $app->helper(rede_convite_email_pronto => sub ($c) { _pronto($c->app->model('Canal')->email_config) });
}

sub _pronto ($cfg) {
  my $base = $cfg->{public_base_url} // '';
  return $cfg->{enabled} && $cfg->{smtp_host} && $cfg->{from} && $base =~ m{^https?://} ? 1 : 0;
}

sub _run ($job, $args = {}) {
  my $app = $job->app;
  my ($id, $rede) = ref $args eq 'HASH' ? @$args{qw(gestor_id rede_id)} : ();
  return $job->finish({ parado => 'sem_ids' })
    unless defined $id && $id =~ /^\d+\z/ && defined $rede && $rede =~ /^\d+\z/;
  my $r = eval { enviar($app, $id, $rede) } // { ok => 0, error => ($@ || 'falha desconhecida') };
  # Log sem e-mail nem token.
  $app->log->warn("rede_convite_email: falha no envio (gestor $id)") unless $r->{ok};
  return $job->finish({ ok => $r->{ok} ? 1 : 0 });
}

# Gera o link e envia. Exposto para teste (sem worker).
sub enviar ($app, $gestor_id, $rede_id) {
  my $pesq = $app->model('Pesquisa');
  my $cfg  = $app->model('Canal')->email_config;
  unless (_pronto($cfg)) {
    $pesq->rede_convite_email_marcar($gestor_id, 0, 'o e-mail da plataforma não está configurado');
    return { ok => 0, error => 'e-mail ou URL pública não configurados' };
  }
  (my $base = $cfg->{public_base_url}) =~ s{/+$}{};
  my $c = eval { $pesq->rede_convite_para_email($rede_id, $gestor_id) };
  return { ok => 0, error => 'conta fora da rede ou senha já definida' } unless $c;
  my $link  = "$base/rede/convite/$c->{token}";
  my $corpo = corpo($c->{gestor}{nome}, $c->{escola}, $link);
  my $mail = EduMaps::Channel::Email->new(
    config         => $cfg,
    enabled        => 1,
    schema         => $pesq->schema,
    log            => $app->log,
    smtp_transport => $app->build_controller->canais_smtp,
  );
  my $r = eval {
    $mail->send_message({
      to              => $c->{gestor}{email},
      operacao        => 'alerta',
      assunto         => 'Convite da secretaria de educação para o EduMaps',
      corpo           => $corpo,
      corpo_historico => ($corpo =~ s/\Q$c->{token}\E/******/gr),
    });
  } // { ok => 0, error => ($@ || 'falha no envio') };
  $pesq->rede_convite_email_marcar($gestor_id, $r->{ok}, $r->{ok} ? undef : 'o servidor de e-mail recusou o envio');
  return $r;
}

# #1049 (CV-04): qual secretaria convidou (a rede da escola), para o e-mail
# não parecer golpe.
sub quem_convidou ($e) {
  my $dep = $e->{tp_dependencia} // 0;
  return "A secretaria municipal de educação de $e->{no_municipio} ($e->{sg_uf})" if $dep == 3 && $e->{no_municipio} && $e->{sg_uf};
  return "A secretaria estadual de educação ($e->{sg_uf})" if $dep == 2 && $e->{sg_uf};
  return 'A secretaria de educação';
}

sub corpo ($nome, $escola, $link) {
  my $e = $escola // {};   # a linha de rede_escola (no_entidade, no_municipio, sg_uf)
  my $mun = $e->{no_municipio} && $e->{sg_uf} ? "$e->{no_municipio} ($e->{sg_uf})" : $e->{no_municipio};
  my $onde = join ', ', grep { defined && length } ($e->{no_entidade}, $mun);
  return join "\n",
    "Olá, $nome.",
    '',
    quem_convidou($e) . ' convidou você para usar o EduMaps como gestor(a)' . ($onde ? " da escola $onde." : '.'),
    'A sua conta já está confirmada pela rede. Para criar a senha, abra o link abaixo:',
    '',
    $link,
    '',
    'O link vale por 7 dias e só pode ser usado uma vez. Se ele vencer, peça à secretaria um convite novo.',
    'Se você não é a pessoa da gestão desta escola, ignore este e-mail.';
}

1;
