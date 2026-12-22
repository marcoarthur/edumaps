# t/04-api/rede/convites_lote.t
# #1042 (rodada OE, OE-01): a secretaria convida as escolas da rede em lote.
#   POST /api/rede/escolas/convites/previa        a prévia por linha
#   POST /api/rede/escolas/convites               cria as contas e enfileira o e-mail
#   POST /api/rede/contas-escolas/:id/convite-email   reenviar por e-mail
# SMTP simulado (helper canais_smtp); o job `rede_convite_email` roda por
# perform_jobs numa fila só deste teste.
use lib qw(t/lib lib);
use Imports;
use ConfigSnapshot;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
ConfigSnapshot::guardar($t->app->schema->storage->dbh, q{canais.email.%});
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'migration rede_convites_email não aplicada' unless $dbh->selectrow_array(
  q{SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.rede_convites'::regclass AND attname = 'email_enviado_em'});

my @enviados;
my $smtp_ok = 1;
$t->app->helper(canais_smtp => sub {
  sub ($cfg, $to, $from, $envelope) { push @enviados, { to => $to, envelope => $envelope }; { ok => $smtp_ok } };
});
my $FILA = "teste_convite_lote_$$";
$t->app->config->{minion_filas}{rede_convite_email} = $FILA;
my $minion = $t->app->minion;
$minion->stats;   # cria as tabelas do Minion num banco novo (o de fixtures)
my $roda = sub { $minion->perform_jobs_in_foreground({ queues => [$FILA] }) };
my $BASE = 'https://edumaps.teste.example';

my ($ANO, $UF, $MUN, $OUT) = (2005, 'AC', 9910421, 9910422);
my %I = map { ($_ => 60104200 + $_) } 1 .. 9;   # 6 é de outro município
my %EMAIL = map { ($_ => sprintf 'lote.%s.%d@edumaps.test', $_, $$) } qw(rede outra a b c d existe);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do(q{DELETE FROM clean.canal_mensagens WHERE canal = 'email' AND destinatario LIKE ?}, {}, "lote.%.$$\@edumaps.test");
  $dbh->do('DELETE FROM clean.gestores WHERE email LIKE ? OR cod_inep = ANY(?)', {}, "lote.%.$$\@edumaps.test", [ values %I ]);
  $dbh->do('DELETE FROM minion_jobs WHERE queue = ?', {}, $FILA);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
  no_municipio, sg_uf, tp_situacao_funcionamento) VALUES (?, ?, ?, 3, ?, ?, ?, 1)});
$censo->execute($ANO, $I{$_}, "Escola $_ do lote", ($_ == 6 ? $OUT : $MUN), ($_ == 6 ? 'Outra Vila' : 'Vila do Lote'), $UF) for 1 .. 9;

my $pm = $t->app->model('Pesquisa');
my $login = sub ($email) { +{ Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $email, senha => 'senha123' })->tx->res->json->{token} } };
my %H;
for my $k (qw(rede outra)) {
  my $c = $pm->rede_conta_criar(undef, { nome => "Conta $k", email => $EMAIL{$k}, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $k eq 'outra' ? $OUT : $MUN);
  $H{$k} = $login->($EMAIL{$k});
}
# a escola 3 tem conta a confirmar; a 4, confirmada
for my $k (3, 4) {
  my $e = sprintf 'lote.esc%d.%d@edumaps.test', $k, $$;
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $I{$k}, nome => "Diretora $k", email => $e, senha => 'senha123' })->status_is(200);
}
my ($g4) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE cod_inep = ?', {}, $I{4});
$t->put_ok("/api/rede/contas-escolas/$g4", $H{rede}, json => { situacao => 'confirmada' })->status_is(200);

my $texto = join "\n",
  'INEP;Nome;E-mail;Cargo',
  "$I{1};Ana Diretora;$EMAIL{a};Diretora",
  "$I{2}\tBia Gestora\t$EMAIL{b}",
  "$I{1};Outra Pessoa;outra.$$\@edumaps.test",
  "$I{5};Caio Lima;$EMAIL{a}",
  "6010;Xx;x.$$\@edumaps.test",
  "$I{6};Fora da Rede;fora.$$\@edumaps.test",
  "$I{3};Ced Souza;$EMAIL{c}",
  "$I{4};Dan Silva;$EMAIL{d}",
  "$I{7};Al;al.$$\@edumaps.test",
  "$I{8},Eva Souza,sem-arroba",
  '',
  "$I{9};Gil Souza;$EMAIL{rede}";

subtest 'a prévia: por linha, o que convida e por que fica de fora' => sub {
  my $p = $t->post_ok('/api/rede/escolas/convites/previa', $H{rede}, json => { texto => $texto })->status_is(200)->tx->res->json;
  ok $p->{cabecalho_ignorado}, 'o cabeçalho é ignorado';
  is [ map { [ $_->{linha}, $_->{situacao}, $_->{motivo} ] } @{ $p->{linhas} } ], [
    [2, 'convidar', undef], [3, 'convidar', undef], [4, 'fora', 'escola_repetida'], [5, 'fora', 'email_repetido'],
    [6, 'fora', 'inep_invalido'], [7, 'fora', 'fora_da_rede'], [8, 'fora', 'escola_a_confirmar'],
    [9, 'fora', 'escola_confirmada'], [10, 'fora', 'nome_invalido'], [11, 'fora', 'email_invalido'],
    [13, 'fora', 'email_ja_tem_conta'],
  ], 'cada linha com o motivo; a linha em branco não conta';
  is $p->{totais}, { linhas => 11, convidar => 2, fora => 9 }, 'os totais';
  is $p->{linhas}[0]{escola}, 'Escola 1 do lote', 'o nome da escola pelo Censo';
  like $p->{linhas}[6]{rotulo}, qr/confirme-a na lista/, 'o motivo em palavras';
  ok !exists $p->{linhas}[0]{_dig}, 'sem campo interno';
  my $o = $t->post_ok('/api/rede/escolas/convites/previa', $H{outra}, json => { texto => $texto })->status_is(200)->tx->res->json;
  is [ map { $_->{linha} } grep { $_->{situacao} eq 'convidar' } @{ $o->{linhas} } ], [7], 'a outra rede só convida a escola dela';
  $t->post_ok('/api/rede/escolas/convites/previa', $H{rede}, json => { texto => "  \n " })->status_is(400);
  $t->post_ok('/api/rede/escolas/convites/previa', $H{rede}, json => { texto => join "\n", map { "$I{1};Ana;a$_\@x.com" } 1 .. 501 })->status_is(400)
    ->json_like('/error' => qr/500 linhas/);
  $t->post_ok('/api/rede/escolas/convites/previa', json => { texto => $texto })->status_is(401);
};

subtest 'sem o e-mail da plataforma: não convida' => sub {
  $dbh->do(q{DELETE FROM app_config.items WHERE key LIKE 'canais.email.%'});
  my $p = $t->post_ok('/api/rede/escolas/convites/previa', $H{rede}, json => { texto => $texto })->status_is(200)->tx->res->json;
  ok !$p->{email_pronto}, 'a prévia avisa';
  $t->post_ok('/api/rede/escolas/convites', $H{rede}, json => { texto => $texto })->status_is(409);
  is $dbh->selectrow_array('SELECT count(*) FROM clean.gestores WHERE email = ANY(?)', {}, [ @EMAIL{qw(a b)} ]), 0, 'nenhuma conta criada';
};

my $cfgm = $t->app->model('AppConfig');
$cfgm->config_put('canais.email.enabled', 'true', 'teste');
$cfgm->config_put('canais.email.smtp_host', 'smtp.teste.example', 'teste');
$cfgm->config_put('canais.email.from', 'nao-responda@teste.example', 'teste');
$cfgm->config_put('canais.email.public_base_url', $BASE, 'teste');

my %gid;
subtest 'convidar: as contas confirmadas e o e-mail com o link' => sub {
  my $r = $t->post_ok('/api/rede/escolas/convites', $H{rede}, json => { texto => $texto })->status_is(201)->tx->res->json;
  is $r->{totais}, { linhas => 11, convidadas => 2, fora => 9 }, 'duas convidadas';
  is [ map { $_->{situacao} } @{ $r->{linhas} }[0, 1] ], ['convidada', 'convidada'], 'por linha';
  %gid = map { ($_ => scalar $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL{$_})) } qw(a b);
  is $dbh->selectrow_array(q{SELECT situacao FROM clean.gestor_confirmacoes WHERE gestor_id = ?}, {}, $gid{a}), 'confirmada', 'a conta nasce confirmada';
  my $jobs = $dbh->selectall_arrayref(q{SELECT args::text FROM minion_jobs WHERE queue = ?}, {}, $FILA);
  is scalar(@$jobs), 2, 'um e-mail por conta';
  unlike $jobs->[0][0], qr/[A-Za-z0-9_-]{43}|edumaps\.test/, 'o job leva só os ids';

  @enviados = (); $roda->();
  is [ sort map { $_->{to} } @enviados ], [ sort @EMAIL{qw(a b)} ], 'os dois e-mails saíram';
  my ($env) = grep { $_->{to} eq $EMAIL{a} } @enviados;
  my ($tok) = $env->{envelope} =~ m{\Q$BASE\E/rede/convite/([A-Za-z0-9_-]{43})};
  ok $tok, 'o link do convite no e-mail';
  like $env->{envelope}, qr/Escola 1 do lote/, 'com o nome da escola';
  $t->get_ok("/api/rede/convite/$tok")->status_is(200)->json_is('/situacao', 'valido');
  my $hist = $dbh->selectrow_array(q{SELECT corpo FROM clean.canal_mensagens WHERE canal = 'email' AND destinatario = ? ORDER BY id DESC LIMIT 1}, {}, $EMAIL{a});
  unlike $hist // '', qr/\Q$tok\E/, 'o histórico do canal sem o token';

  my $l = $t->get_ok('/api/rede/contas-escolas', $H{rede})->status_is(200)->tx->res->json;
  my ($e1) = grep { $_->{cod_inep} == $I{1} } @{ $l->{escolas} };
  ok $e1->{contas}[0]{convite_email_em}, 'a lista diz quando o e-mail saiu';
  ok !$e1->{contas}[0]{convite_email_falhou}, 'sem falha';

  my $de_novo = $t->post_ok('/api/rede/escolas/convites', $H{rede}, json => { texto => $texto })->status_is(201)->tx->res->json;
  is $de_novo->{totais}{convidadas}, 0, 'colar de novo não duplica';
  is $de_novo->{linhas}[0]{motivo}, 'escola_convidada', 'a escola já convidada fica de fora';
};

subtest 'reenviar por e-mail; a falha do SMTP fica registrada' => sub {
  $smtp_ok = 0;
  $t->post_ok("/api/rede/contas-escolas/$gid{a}/convite-email", $H{rede})->status_is(202);
  @enviados = (); $roda->();
  is scalar(@enviados), 1, 'tentou enviar';
  my $l = $t->get_ok('/api/rede/contas-escolas', $H{rede})->tx->res->json;
  my ($e1) = grep { $_->{cod_inep} == $I{1} } @{ $l->{escolas} };
  ok $e1->{contas}[0]{convite_email_falhou}, 'a falha aparece na lista';
  $smtp_ok = 1;
  $t->post_ok("/api/rede/contas-escolas/$gid{a}/convite-email", $H{rede})->status_is(202);
  @enviados = (); $roda->();
  $l = $t->get_ok('/api/rede/contas-escolas', $H{rede})->tx->res->json;
  ($e1) = grep { $_->{cod_inep} == $I{1} } @{ $l->{escolas} };
  ok !$e1->{contas}[0]{convite_email_falhou} && $e1->{contas}[0]{convite_email_em}, 'o reenvio saiu';
  $t->post_ok("/api/rede/contas-escolas/$gid{a}/convite-email", $H{outra})->status_is(404);
  $t->post_ok("/api/rede/contas-escolas/$g4/convite-email", $H{rede})->status_is(409);
};

subtest 'o convite vencido e o reenvio em lote (#1048)' => sub {
  $dbh->do(q{UPDATE clean.rede_convites SET expira_em = NOW() - interval '1 day'
              WHERE gestor_id = ? AND usado_em IS NULL AND invalidado_em IS NULL}, {}, $gid{b});
  my $l = $t->get_ok('/api/rede/contas-escolas', $H{rede})->status_is(200)->tx->res->json;
  ok $l->{email_pronto}, 'a lista diz que o e-mail da plataforma está pronto';
  is $l->{totais}{convites_vencidos}, 1, 'um convite vencido nos totais';
  my ($e2) = grep { $_->{cod_inep} == $I{2} } @{ $l->{escolas} };
  ok $e2->{contas}[0]{convite_vencido}, 'a conta da escola 2: vencido';
  like $e2->{contas}[0]{convite_expira_em}, qr/^\d{4}-\d\d-\d\d/, '…com a data em que venceu';
  my ($e1) = grep { $_->{cod_inep} == $I{1} } @{ $l->{escolas} };
  ok !$e1->{contas}[0]{convite_vencido}, 'a da escola 1 segue válida';

  $t->post_ok('/api/rede/contas-escolas/convites-vencidos/reenviar', $H{outra})->status_is(202)->json_is('/enfileirados', 0, 'a outra rede não reenvia as desta');
  $t->post_ok('/api/rede/contas-escolas/convites-vencidos/reenviar', $H{rede})->status_is(202)->json_is('/enfileirados', 1);
  @enviados = (); $roda->();
  is [ map { $_->{to} } @enviados ], [ $EMAIL{b} ], 'só a vencida recebe';
  $l = $t->get_ok('/api/rede/contas-escolas', $H{rede})->tx->res->json;
  is $l->{totais}{convites_vencidos}, 0, 'depois do reenvio, nenhum vencido';
  $t->post_ok('/api/rede/contas-escolas/convites-vencidos/reenviar')->status_is(401);

  $cfgm->config_put('canais.email.enabled', 'false', 'teste');
  $t->post_ok('/api/rede/contas-escolas/convites-vencidos/reenviar', $H{rede})->status_is(409);
  ok !$t->get_ok('/api/rede/contas-escolas', $H{rede})->tx->res->json->{email_pronto}, 'sem o e-mail, a lista avisa';
  $cfgm->config_put('canais.email.enabled', 'true', 'teste');
};

subtest 'LGPD: a lista colada não fica guardada' => sub {
  my $n = $dbh->selectrow_array(q{SELECT count(*) FROM clean.gestores WHERE email = ? OR nome = 'Outra Pessoa'}, {}, "outra.$$\@edumaps.test");
  is $n, 0, 'as linhas de fora não viram conta';
  my $aud = $dbh->selectrow_array(q{SELECT count(*) FROM clean.rede_auditoria WHERE detalhes::text LIKE ?}, {}, "%fora.$$%");
  is $aud, 0, 'nem entram na auditoria';
};

done_testing;
