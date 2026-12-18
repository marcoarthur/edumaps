# t/04-api/rede/mural.t
# #961 (épico #962, MP-05): a rede e o Mural das suas escolas.
#   * ver: o painel (as escolas, o publicado, o estado) e o feed do território;
#   * suspender uma escola ou a rede: tudo sai do ar (a página, a API, o painel
#     do gestor) e nada é apagado; retomar devolve;
#   * o modo período eleitoral: as datas, a validação e o fora do ar;
#   * a próxima eleição e o lembrete (o produto lembra, não liga);
#   * 401 sem sessão, 403 para o gestor e para a rede/escola fora do vínculo.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::Mural::Rede;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_suspensoes ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_suspensoes')});

my $MUN = 9996101;
my $OUT = 9996102;
my %E   = (A => '60961001', B => '60961002', C => '60961003');
my $REDE  = sprintf 'mural.rede.%d@edumaps.test', $$;
my $GEST  = sprintf 'mural.rede.gestor.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ values %E ];
  $dbh->do('DELETE FROM clean.mural_suspensoes WHERE co_municipio IN (?, ?)', {}, $MUN, $OUT);
  $dbh->do('DELETE FROM clean.mural_periodos_eleitorais WHERE co_municipio IN (?, ?)', {}, $MUN, $OUT);
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $REDE, $GEST ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Mural A', 3, ?, 'Vila Mural', 'ZZ', 1), (2005, ?, 'Escola Mural B', 3, ?, 'Vila Mural', 'ZZ', 1),
                  (2005, ?, 'Escola de Fora', 3, ?, 'Outra Vila', 'ZZ', 1)}, {}, $E{A}, $MUN, $E{B}, $MUN, $E{C}, $OUT);

# A gestora da escola A publica uma reunião no Mural.
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $E{A}, nome => 'Gestora A', email => $GEST, senha => $SENHA })->status_is(200);
my $tg = $t->post_ok('/api/gestor/login', json => { email => $GEST, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $HG = { Authorization => "Bearer $tg" };
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $GEST);
my ($reu) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status)
                                    VALUES (?, ?, 'Conselho de março', '2005-03-10 19:00-03', 'realizada') RETURNING id}, {}, $E{A}, $gid);
$dbh->do(q{INSERT INTO clean.mural_reuniao_publica (reuniao_id, deliberacoes) VALUES (?, 'Aprovado o calendário escolar.')}, {}, $reu);
$t->post_ok("/api/gestor/$E{A}/mural/reuniao/$reu/publicar", $HG)->status_is(200);

# A conta da rede (municipal, $MUN).
my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Mural', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };
my $hoje = EduMaps::Model::Mural::Rede->hoje($dbh);
my ($ontem, $daqui10, $daqui300) = $dbh->selectrow_array(q{SELECT (?::date - 1)::text, (?::date + 10)::text, (?::date + 300)::text}, {}, $hoje, $hoje, $hoje);

my $no_ar   = sub ($i) { $t->get_ok("/mural/$E{$i}")->status_is(200)->element_count_is('article', 1)->element_exists_not('.fora-do-ar') };
my $fora    = sub ($i, $re) { $t->get_ok("/mural/$E{$i}")->status_is(200)->element_count_is('article', 0)->text_like('.fora-do-ar', $re) };
my $corpo   = sub (%x) { { tp_dependencia => 3, co_municipio => $MUN, %x } };

subtest 'acesso' => sub {
  $t->get_ok('/api/rede/mural')->status_is(401);
  $t->get_ok('/api/rede/mural', $HG)->status_is(403, 'o gestor da escola não é a rede');
  $t->post_ok('/api/rede/mural/suspender', $H, json => { tp_dependencia => 3, co_municipio => $OUT, motivo => 'Fora do vínculo da conta.' })->status_is(403);
  $t->post_ok('/api/rede/mural/suspender', $H, json => $corpo->(cod_inep => $E{C}, motivo => 'Escola de outra rede.'))->status_is(403);
};

subtest 'ver: o painel e o feed do território' => sub {
  my $p = $t->get_ok('/api/rede/mural', $H)->status_is(200)->tx->res->json;
  is [ sort map { $_->{cod_inep} } @{ $p->{escolas} } ], [ sort map { 0 + $_ } @E{qw(A B)} ], 'só as escolas da rede';
  my ($a) = grep { $_->{cod_inep} == $E{A} } @{ $p->{escolas} };
  is [ @{$a}{qw(publicados suspensa fora_do_ar tp_dependencia co_municipio)} ], [ 1, undef, undef, 3, $MUN ];
  is $p->{totais}, { escolas => 2, com_mural => 1, publicados => 1, fora_do_ar => 0, pedidos_retirada => 0, imagens_na_fila => 0 };
  is $p->{redes}[0]{suspensa}, undef;
  ok $p->{redes}[0]{proxima_eleicao}{ano} >= 2028, 'a próxima eleição municipal';
  $t->get_ok('/api/rede/mural/feed', $H)->status_is(200)->json_is('/total', 1)
    ->json_is('/entradas/0/escola', 'Escola Mural A')->json_is('/entradas/0/titulo', 'Conselho de março')->json_is('/entradas/0/rotulo', 'Reunião');
  $no_ar->('A');
};

subtest 'suspender e retomar uma escola' => sub {
  $t->post_ok('/api/rede/mural/suspender', $H, json => $corpo->(cod_inep => $E{A}, motivo => 'curto'))->status_is(400);
  $t->post_ok('/api/rede/mural/suspender', $H, json => $corpo->(cod_inep => $E{A}, motivo => 'Conteúdo em revisão pela secretaria.'))
    ->status_is(200)->json_is('/totais/fora_do_ar', 1);
  my ($a) = grep { $_->{cod_inep} == $E{A} } @{ $t->tx->res->json->{escolas} };
  is $a->{fora_do_ar}, 'suspensa';
  is $a->{suspensa}{motivo}, 'Conteúdo em revisão pela secretaria.';
  is $a->{suspensa}{por}, 'Rede Mural';
  $fora->('A', qr/suspenso pela secretaria/);
  $t->content_unlike(qr/Conteúdo em revisão/, 'o motivo é interno');
  is $t->tx->res->headers->cache_control, 'no-cache', 'sem cópia em cache';
  $t->get_ok("/api/school/$E{A}/mural")->status_is(200)->json_is('/fora_do_ar/motivo', 'suspensa')->json_is('/entradas', []);
  $t->get_ok("/api/gestor/$E{A}/mural", $HG)->status_is(200)->json_is('/fora_do_ar/motivo', 'suspensa');
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.mural_entradas WHERE cod_inep = ? AND estado = 'publicado'}, {}, $E{A}), 1, 'nada apagado';
  $t->get_ok('/api/rede/mural/feed', $H)->json_is('/total', 1, 'a rede continua vendo');
  $t->get_ok("/mural/$E{B}")->status_is(200)->element_exists_not('.fora-do-ar', 'a outra escola segue no ar');
  $t->post_ok('/api/rede/mural/suspender', $H, json => $corpo->(cod_inep => $E{A}, motivo => 'De novo, a mesma escola.'))->status_is(409);
  $t->post_ok('/api/rede/mural/retomar', $H, json => $corpo->(cod_inep => $E{A}))->status_is(200)->json_is('/totais/fora_do_ar', 0);
  $no_ar->('A');
  $t->post_ok('/api/rede/mural/retomar', $H, json => $corpo->(cod_inep => $E{A}))->status_is(404);
};

subtest 'suspender a rede inteira' => sub {
  $t->post_ok('/api/rede/mural/suspender', $H, json => $corpo->(motivo => 'Revisão geral do Mural da rede.'))
    ->status_is(200)->json_is('/totais/fora_do_ar', 2)->json_is('/redes/0/suspensa/motivo', 'Revisão geral do Mural da rede.');
  $fora->('A', qr/suspenso/);
  $fora->('B', qr/suspenso/);
  $t->post_ok('/api/rede/mural/retomar', $H, json => $corpo->())->status_is(200)->json_is('/redes/0/suspensa', undef);
  $no_ar->('A');
};

subtest 'o modo período eleitoral' => sub {
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => $daqui10, fim => $ontem))->status_is(400)->json_like('/error', qr/antes do início/);
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => $ontem, fim => $daqui300))->status_is(400)->json_like('/error', qr/200 dias/);
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => '2005-07-01', fim => '2005-10-30'))->status_is(400)->json_like('/error', qr/terminou/);
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => '2027-02-30', fim => '2027-03-30'))->status_is(400);
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => $ontem, fim => $daqui10))->status_is(200)
    ->json_is('/redes/0/periodos/0/inicio', $ontem)->json_is('/redes/0/periodos/0/vigente', 1)->json_is('/totais/fora_do_ar', 2);
  my $ate = join '/', reverse split /-/, $daqui10;
  $fora->('A', qr/período eleitoral, até \Q$ate\E/);
  $t->get_ok("/api/school/$E{B}/mural")->json_is('/fora_do_ar/motivo', 'eleitoral');
  # Redefinir substitui o período em curso.
  $t->put_ok('/api/rede/mural/periodo', $H, json => $corpo->(inicio => $daqui10, fim => $daqui10))->status_is(200)
    ->json_is('/redes/0/periodos', [ { %{ $t->tx->res->json->{redes}[0]{periodos}[0] }, inicio => $daqui10, fim => $daqui10, vigente => 0 } ]);
  $no_ar->('A');
  $t->delete_ok('/api/rede/mural/periodo', $H, json => $corpo->())->status_is(200)->json_is('/redes/0/periodos', []);
  $t->delete_ok('/api/rede/mural/periodo', $H, json => $corpo->())->status_is(404);
};

subtest 'a próxima eleição e o lembrete' => sub {
  my $R = 'EduMaps::Model::Mural::Rede';
  is $R->proxima_eleicao(3, '2024-03-01'), { ano => 2024, esfera => 'municipal', primeiro_turno => '2024-10-06', inicio => '2024-07-06', fim => '2024-10-27' };
  is $R->proxima_eleicao(2, '2026-05-01'), { ano => 2026, esfera => 'estadual e federal', primeiro_turno => '2026-10-04', inicio => '2026-07-04', fim => '2026-10-25' };
  is $R->proxima_eleicao(2, '2026-12-17')->{ano}, 2030, 'passado o 2º turno, a próxima';
  is $R->proxima_eleicao(3, '2026-12-17')->{primeiro_turno}, '2028-10-01';
  my $v = [ { tp_dependencia => 3, co_municipio => $MUN, dependencia => 'Municipal', municipio => 'Vila Mural', uf => 'ZZ' } ];
  is $R->painel($dbh, $v, [], '2028-01-10')->{redes}[0]{lembrete}, undef, 'longe do período: sem lembrete';
  like $R->painel($dbh, $v, [], '2028-05-01')->{redes}[0]{lembrete}, qr/eleição municipal de 2028 é em 01\/10\/2028.*começa em 01\/07\/2028/;
};

done_testing;
