# t/02-models/envio_telegram.t
# #1032 (rodada OP, OP-06), fase 1: o envio para as listas da escola pelo
# Telegram, pelo bot público da instalação. Só recebe quem confirmou o
# telefone pelo Telegram (tem o chat_id); sem repetir o chat; a saída da
# lista é do canal do envio; o chat some ao concluir. Bot falso injetado:
# nenhuma mensagem sai de verdade.
use lib qw(t/lib lib);
use Imports;
use ConfigSnapshot;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Digest::SHA qw(sha256_hex);

{
  package EnvioTelegramTest::Bot;
  use Mojo::Base -base, -signatures;
  our @ENVIADOS;
  has 'config';
  has 'ua';
  sub send_text ($self, $text, $opts = {}) {
    push @ENVIADOS, { text => $text, chat => $opts->{chat_id} };
    return $opts->{chat_id} eq '333' ? { ok => 0, error => 'Forbidden: bot was blocked by the user' }
                                     : { ok => 1, status => 200 };
  }
}

$ENV{EDUMAPS_CONFIG_MASTER_KEY} = 'chave-mestra-de-teste-12345';   # só de teste: cifra o token falso
my $t = Test::Mojo->new('EduMaps');
my $dbh = $t->app->schema->storage->dbh;
ConfigSnapshot::guardar($dbh, q{%});
$t->app->log->level('fatal');
skip_all('canal_envio_destinatarios.telegram_chat_id ausente')
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.canal_envio_destinatarios'::regclass
                                   AND attname = 'telegram_chat_id' AND NOT attisdropped});

my $M      = $t->app->model('Canal');
my $INEP   = '60104001';
my $SECRET = $t->app->secrets->[0];
my $P      = sprintf '%04d', $$ % 10000;
my $BOT    = 'EnvioTelegramTest::Bot';

my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.canal_mensagens WHERE cod_inep = ? AND referente_tipo IN ('envio', 'envio_teste')}, {}, $INEP);
  $dbh->do('DELETE FROM clean.canal_envios WHERE cod_inep = ?', {}, $INEP);
  $dbh->do(q{DELETE FROM clean.canal_lista_membros m USING clean.canal_listas l WHERE m.lista_id = l.id AND l.cod_inep = ?}, {}, $INEP);
  $dbh->do('DELETE FROM clean.canal_listas WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.contatos WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.gestores WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ?', {}, $INEP);
};
$limpar->();
END { $limpar->() if $dbh }

$dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, 'Escola Telegram')}, {}, $INEP);
$t->post_ok('/api/gestor/pesquisas/perfil', json => {
  cod_inep => $INEP, nome => 'Gestora Tg', email => "tg.$P\@edumaps.test", senha => 'senha123' })->status_is(200);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE cod_inep = ?', {}, $INEP);
my %l;
$l{A} = $M->criar_lista(cod_inep => $INEP, gestor_id => $gid, nome => 'Pais do 8º', coleta => 'telefone')->{id};
$l{B} = $M->criar_lista(cod_inep => $INEP, gestor_id => $gid, nome => 'Pais do 9º', coleta => 'telefone')->{id};

# quem: 1 confirmou pelo Telegram (nas duas listas), 2 também, 3 também (o bot
# foi bloqueado), 4 confirmou pelo WhatsApp (sem chat), 5 saiu do Telegram
my %cid;
for my $m ([1, 'A', 111], [1, 'B', 111], [2, 'A', 222], [3, 'A', 333], [4, 'A', undef], [5, 'B', 555]) {
  my ($i, $lista, $chat) = @$m;
  $cid{$i} //= $dbh->selectrow_array(
    'INSERT INTO clean.contatos (cod_inep, gestor_id, nome, email) VALUES (?, ?, ?, ?) RETURNING id',
    {}, $INEP, $gid, "Pessoa $i", "p$i.$P\@exemplo.org");
  $dbh->do(q{INSERT INTO clean.canal_lista_membros (lista_id, contato_id, origem, confirmado_em, confirmado_via, telegram_chat_id)
             VALUES (?, ?, 'manual', now(), ?, ?)}, {}, $l{$lista}, $cid{$i}, ($chat ? 'telegram' : 'whatsapp'), $chat);
}
$dbh->do(q{INSERT INTO clean.canal_optouts (lista_id, canal, email_hash) VALUES (?, 'telegram', ?)}, {}, $l{B}, sha256_hex('tg:555'));

my $cfg = sub ($k, $v) { $M->config_put("canais.$k", $v, 'teste') };
$cfg->('telegram.enabled', 'false');

my $novo = sub (%x) {
  $M->envio_criar(cod_inep => $INEP, gestor_id => $gid, alvo_tipo => 'lista', alvo_id => $l{A},
                  canal => 'telegram', operacao => 'convite', assunto => 'Reunião de pais',
                  corpo => 'Quinta, 19h, no pátio.', %x);
};

subtest 'o canal no rascunho' => sub {
  my $e = $novo->();
  is $e->{canal}, 'telegram', 'criado pelo Telegram';
  is $M->envio_criar(cod_inep => $INEP, gestor_id => $gid, alvo_tipo => 'lista', alvo_id => $l{A},
                     canal => 'sms', operacao => 'aviso', assunto => 'x', corpo => 'x')->{status}, 400, 'canal inválido';
  my $em = $M->envio_criar(cod_inep => $INEP, gestor_id => $gid, alvo_tipo => 'lista', alvo_id => $l{A},
                           operacao => 'aviso', assunto => 'x', corpo => 'x');
  is $em->{canal}, 'email', 'sem canal, o e-mail de sempre';
  is $M->envio_atualizar($INEP, $em->{id}, canal => 'telegram')->{canal}, 'telegram', 'muda no rascunho';
};

subtest 'a prévia conta só quem tem o Telegram' => sub {
  my $e = $novo->(alvo_tipo => 'segmento', alvo_id => $M->segmento_criar(
    cod_inep => $INEP, gestor_id => $gid, nome => 'Os dois', criterios => { listas => [ $l{A}, $l{B} ] })->{id});
  my $p = $M->envio_previa($INEP, $e->{id});
  is $p->{estimativa}, { destinatarios => 3, ignorados_optout => 1, ignorados_duplicado => 1, sem_canal => 1 },
     '1, 2 e 3; a 5 saiu; a 1 está nas duas listas; a 4 não tem Telegram';
  like $p->{texto}, qr/Você recebe esta mensagem porque/, 'o rodapé fala em mensagem';
  is $M->envio_teste(cod_inep => $INEP, id => $e->{id}, gestor_id => $gid)->{motivo}, 'teste_so_email', 'sem teste no Telegram';
};

my $e;
subtest 'o disparo pede o bot ligado' => sub {
  $e = $novo->();
  is $M->envio_disparar(cod_inep => $INEP, id => $e->{id}, secret => $SECRET)->{motivo}, 'telegram_indisponivel', 'desligado';
  ok !$M->envio_limites($INEP)->{telegram_disponivel}, 'os limites dizem';
  $cfg->('telegram.enabled', 'true');
  $cfg->('telegram.token', "123:TESTE$P");
  ok $M->envio_limites($INEP)->{telegram_disponivel}, 'ligado';
  is $M->envio_disparar(cod_inep => $INEP, id => $e->{id}, secret => $SECRET)->{status}, 'enviando', 'disparado (o SMTP não importa)';
  is $dbh->selectcol_arrayref('SELECT telegram_chat_id FROM clean.canal_envio_destinatarios WHERE envio_id = ? ORDER BY 1', {}, $e->{id}),
     [ 111, 222, 333 ], 'os chats fixados';
};

subtest 'o lote envia pelo bot, com o nome da escola e o link de saída' => sub {
  @EnvioTelegramTest::Bot::ENVIADOS = ();
  my $r = $M->envio_processar_lote($e->{id}, secret => $SECRET, telegram_bot_class => $BOT);
  is $r->{fim}, 'concluido', 'concluído';
  is [ map { $_->{chat} } @EnvioTelegramTest::Bot::ENVIADOS ], [ 111, 222, 333 ], 'um por chat';
  like $EnvioTelegramTest::Bot::ENVIADOS[0]{text}, qr/\AEscola Telegram: Reunião de pais\n\nQuinta, 19h, no pátio\./, 'a escola e o assunto no topo';
  like $EnvioTelegramTest::Bot::ENVIADOS[0]{text}, qr{/privacidade/sair/[0-9a-f]{32}}, 'o link de saída';
  my $d = $M->envio_detalhe($INEP, $e->{id});
  is [ @{ $d->{contadores} }{qw(enviados falhas)} ], [ 2, 1 ], 'o bot bloqueado é falha';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.canal_envio_destinatarios WHERE envio_id = ? AND telegram_chat_id IS NOT NULL', {}, $e->{id}),
     0, 'o chat some ao concluir';
  my $lista = $M->envio_destinatarios($INEP, $e->{id});
  ok !grep({ defined $_->{email} } @{ $lista->{items} }), 'a lista de destinatários não mostra e-mail';
};

subtest 'a saída é do Telegram' => sub {
  my ($did) = $dbh->selectrow_array(q{SELECT d.id FROM clean.canal_envio_destinatarios d
    WHERE d.envio_id = ? AND d.email_hash = ?}, {}, $e->{id}, sha256_hex('tg:222'));
  my $tok = $M->envio_token_saida($did, $SECRET);
  is $M->sair_por_token($tok)->{ja_saiu}, 0, 'saiu';
  is $dbh->selectrow_array(q{SELECT canal FROM clean.canal_optouts WHERE lista_id = ? AND email_hash = ?}, {}, $l{A}, sha256_hex('tg:222')),
     'telegram', 'gravada no canal do envio';
  is $M->envio_previa($INEP, $novo->()->{id})->{estimativa}{ignorados_optout}, 1, 'o próximo envio não alcança';
};

done_testing;
