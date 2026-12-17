# t/04-api/gestor/mural_reuniao.t
# #958 (épico #962): as deliberações das reuniões no Mural (MP-01).
#   * a ata, a pauta, o local e o link nunca vão; vão o título, a data e as
#     deliberações escritas para o Mural;
#   * só a reunião realizada, com as deliberações, publica;
#   * "aprovada pelo conselho escolar em dd/mm/aaaa"; data futura ou inválida: 400;
#   * a deliberação com dado pessoal não publica (422); 403 de outra escola;
#   * a página pública mostra o texto publicado.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(encode_json);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_reuniao_publica ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_reuniao_publica')});

my $A     = '60958001';
my $B     = '60958002';
my $EMAIL = sprintf 'mural.reu.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.reu.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Reunida', 3, 9995801, 'Vila Reunião', 'ZZ', 1), (2005, ?, 'Outra Reunida', 3, 9995801, 'Vila Reunião', 'ZZ', 1)}, {}, $A, $B);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Reu', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

my $reu = sub ($titulo, $status) {
  $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status, onde_label, onde_link, pauta_texto, ata_texto)
                          VALUES (?, ?, ?, '2005-03-10 19:00-03', ?, 'Sala 3', 'https://meet.exemplo/abc', 'Pauta com o caso do aluno Pedro',
                                  'Ata: a mãe do Pedro, Ana, telefone 98765-4321, pediu...') RETURNING id}, {}, $A, $gid, $titulo, $status);
};
my $r1 = $reu->('Reunião do conselho escolar de março', 'realizada');
my $r2 = $reu->('Reunião de pais agendada', 'agendada');
my $U  = "/api/gestor/$A/mural/reuniao/$r1";

subtest 'sem as deliberações, não publica; a ata nunca vai' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/deliberações/);
  my $c = $t->tx->res->json->{previa}{conteudo};
  is [ @{$c}{qw(titulo data)} ], [ 'Reunião do conselho escolar de março', '2005-03-10' ];
  unlike encode_json($c), qr/Pedro|Ana|98765|Sala 3|meet\.exemplo|Pauta/, 'nem ata, nem pauta, nem local, nem link';
  $t->get_ok("/api/gestor/$A/mural/reuniao/$r2", $auth)->json_like('/previa/motivo', qr/realizada/);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/reuniao/total', 1, 'só a realizada conta');
};

subtest 'os campos' => sub {
  $t->put_ok("$U/campos", $authB, json => { deliberacoes => 'Aprovado o calendário de 2005.' })->status_is(403);
  $t->put_ok("$U/campos", $auth, json => { deliberacoes => 'curto' })->status_is(400);
  $t->put_ok("$U/campos", $auth, json => { deliberacoes => 'Aprovado o calendário de 2005.', conselho_aprovou_em => '2999-01-01' })->status_is(400)
    ->json_like('/error', qr/futuro/);
  $t->put_ok("$U/campos", $auth, json => { deliberacoes => 'Aprovado o calendário de 2005.', conselho_aprovou_em => '2005-02-31' })->status_is(400)
    ->json_like('/error', qr/inválida/);
  $t->put_ok("$U/campos", $auth, json => { deliberacoes => "Contato: diretora\@escola.org\nAprovado o calendário." })->status_is(200)
    ->json_is('/previa/pode', 0)->json_has('/previa/problemas/0');
  $t->post_ok("$U/publicar", $auth)->status_is(422, 'dado pessoal na deliberação não publica');
  $t->put_ok("$U/campos", $auth, json => { deliberacoes => "1. Aprovado o calendário de 2005.\n2. A festa junina será no dia 18/06.",
                                           conselho_aprovou_em => '2005-03-10' })
    ->status_is(200)->json_is('/previa/pode', 1)
    ->json_is('/previa/conteudo/conselho', 'Aprovada pelo conselho escolar em 10/03/2005')
    ->json_like('/previa/conteudo/deliberacoes', qr/festa junina/);
};

subtest 'publicar e a página' => sub {
  $t->post_ok("$U/publicar", $auth)->status_is(200);
  $t->get_ok("/mural/$A?tipo=reuniao")->status_is(200)->element_count_is('article', 1)
    ->content_like(qr/A festa junina será no dia 18\/06\./)
    ->content_like(qr/Aprovada pelo conselho escolar em 10\/03\/2005/)
    ->content_unlike(qr/Pedro|98765|meet\.exemplo/);
};

done_testing;
