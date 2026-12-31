# t/04-api/gestor/mural_consulta.t
# #959 (épico #962): o resultado agregado das pesquisas no Mural (MP-03).
#   * mínimo de 10 respostas; rascunho não publica;
#   * a opção com menos de 3 respostas vai para "outras"; "outras" com menos
#     de 3 mostra só "menos de 3";
#   * a resposta livre nunca vai;
#   * a metodologia: o texto padrão e o do gestor; 403 de outra escola;
#   * a página pública mostra as contagens e os percentuais.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(encode_json);
use EduMaps::Model::Mural::Consulta;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_consulta_publica ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_consulta_publica')});

my $A     = '60959001';
my $B     = '60959002';
my $EMAIL = sprintf 'mural.cons.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.cons.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.gestor_pesquisas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Consulta', 3, 9995901, 'Vila Consulta', 'ZZ', 1), (2005, ?, 'Outra Consulta', 3, 9995901, 'Vila Consulta', 'ZZ', 1)}, {}, $A, $B);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Cons', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas (cod_inep, gestor_id, titulo, status)
                                    VALUES (?, ?, 'O que a escola deve priorizar em 2006?', 'publicada') RETURNING id}, {}, $A, $gid);
my $perg = sub ($ordem, $texto, $tipo, $ops) {
  $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas_perguntas (pesquisa_id, ordem, texto, tipo, opcoes)
                          VALUES (?, ?, ?, ?, ?::jsonb) RETURNING id}, {}, $pid, $ordem, $texto, $tipo, $ops ? encode_json($ops) : undef);
};
my $q1 = $perg->(1, 'O horário de entrada está bom?', 'unica', [ { id => 'a', label => 'Sim' }, { id => 'b', label => 'Não' }, { id => 'c', label => 'Tanto faz' } ]);
my $q2 = $perg->(2, 'O que melhorar?', 'multipla', [ map { { id => $_, label => "Opção $_" } } qw(d e f g) ]);
my $q3 = $perg->(3, 'Sugestões', 'texto', undef);

# 12 respostas. Q1: a=7, b=4, c=1. Q2: d=10, e=2, f=2. Q3: texto com dado pessoal.
my $responder = sub ($i) {
  my ($rid) = $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas_respostas (pesquisa_id, identificador_dispositivo, respondida_em)
                                      VALUES (?, ?, ?) RETURNING id}, {}, $pid, "disp-$i", sprintf('2005-04-%02d 10:00-03', 1 + $i % 9));
  my $o1 = $i < 7 ? 'a' : $i < 11 ? 'b' : 'c';
  my @o2 = ($i < 10 ? ('d') : (), $i < 2 ? ('e') : (), ($i == 2 || $i == 3) ? ('f') : ());
  $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, opcao_id) VALUES (?, ?, ?)}, {}, $rid, $q1, $o1);
  $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, opcao_id) VALUES (?, ?, ?)}, {}, $rid, $q2, $_) for @o2;
  $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, valor_texto) VALUES (?, ?, ?)},
    {}, $rid, $q3, "Sou a mãe do Lucas, liguem 98765-432$i");
};
$responder->($_) for 0 .. 8;
my $U = "/api/gestor/$A/mural/consulta/$pid";

subtest 'mínimo de 10 respostas' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/pelo menos 10 respostas para ir ao Mural \(tem 9\)/)
    ->json_is('/previa/conteudo/perguntas', [], 'abaixo do mínimo, nem o agregado');
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/consulta/total', 0);
};

$responder->($_) for 9 .. 11;

subtest 'o agregado' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 1)
    ->json_is('/previa/conteudo/total_respostas', 12)
    ->json_is('/previa/conteudo/metodologia', $EduMaps::Model::Mural::Consulta::METODOLOGIA_PADRAO)
    ->json_like('/previa/conteudo/periodo', qr{^\d\d/04/2005 a \d\d/04/2005$});
  my $ps = $t->tx->res->json->{previa}{conteudo}{perguntas};
  is scalar @$ps, 2, 'a pergunta de texto não vai';
  is $ps->[0]{opcoes}, [ { opcao => 'Sim', n => 7, pct => 58.3 }, { opcao => 'Não', n => 4, pct => 33.3 } ];
  is $ps->[0]{outras}, { menos_de => 3 }, '"outras" com menos de 3: sem o número';
  is $ps->[1]{opcoes}, [ { opcao => 'Opção d', n => 10, pct => 100 } ];
  is $ps->[1]{outras}, { n => 4, pct => 40 }, 'e=2 e f=2 viram "outras" (4)';
  is $ps->[1]{respondentes}, 10;
  unlike encode_json($t->tx->res->json->{previa}), qr/Lucas|98765/, 'a resposta livre nunca vai';
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/consulta/total', 1);
};

subtest 'a metodologia' => sub {
  $t->put_ok("$U/campos", $authB, json => { metodologia => 'Questionário enviado às famílias.' })->status_is(403);
  $t->put_ok("$U/campos", $auth, json => { metodologia => 'curta' })->status_is(400);
  $t->put_ok("$U/campos", $auth, json => { metodologia => 'Questionário enviado às famílias pelo grupo da turma.' })
    ->status_is(200)->json_is('/previa/conteudo/metodologia', 'Questionário enviado às famílias pelo grupo da turma.');
};

subtest 'publicar e a página' => sub {
  $t->post_ok("$U/publicar", $auth)->status_is(200);
  $t->get_ok("/mural/$A?tipo=consulta")->status_is(200)->element_count_is('article', 1)
    ->content_like(qr/Sim: 7 \(58,3%\)/)
    ->content_like(qr/Outras opções: menos de 3 respostas/)
    ->content_like(qr/Outras opções: 4 \(40%\)/)
    ->content_like(qr/Respostas/)
    ->content_unlike(qr/Lucas|98765|Sugestões/);
};

subtest 'rascunho não publica' => sub {
  $dbh->do(q{UPDATE clean.gestor_pesquisas SET status = 'rascunho' WHERE id = ?}, {}, $pid);
  $t->get_ok($U, $auth)->json_like('/previa/motivo', qr/rascunho/);
};

subtest '#1164: os resultados da diretora contam as famílias, como o Mural' => sub {
  my $r = $t->get_ok("/api/gestor/pesquisas/$pid/resultados", $auth)->status_is(200)->tx->res->json;
  my ($m) = grep { $_->{tipo} eq 'multipla' } @{ $r->{perguntas} };
  is $m->{n_respondidas}, 10, 'a múltipla: 10 famílias responderam (14 marcas)';
  my %pct = map { $_->{id} => $_->{pct} } @{ $m->{opcoes} };
  is $pct{d}, 100, 'd: 10 de 10 famílias';
  is $pct{e}, 20, 'e: 2 de 10 famílias';
  my ($u) = grep { $_->{tipo} eq 'unica' } @{ $r->{perguntas} };
  is $u->{n_respondidas}, $r->{n_respostas}, 'a única: uma marca por resposta, o mesmo número';
};

done_testing;
