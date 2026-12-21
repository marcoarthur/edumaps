# t/04-api/gestor/pedidos_rede.t
# #1031 (rodada OP, OP-05): os pedidos da rede à escola. A rede pede um
# documento ou uma confirmação, com prazo e motivo; a escola (só a conta
# confirmada pela rede) responde com um texto e, se pedido, um documento dela.
# A rede vê o estado por escola e baixa só o documento anexado; o conselho vê
# os totais; o prazo entra no calendário dos dois lados.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Path qw(make_path remove_tree);
use EduMaps::Model::PedidosRede;
use EduMaps::Model::Calendario;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.rede_pedidos ausente (migrations não aplicadas)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.rede_pedidos') IS NOT NULL});

my $M     = 'EduMaps::Model::PedidosRede';
my $MUN   = 9910311;
my $OUT   = 9910312;
my $A     = '60103201';    # conta confirmada pela rede
my $B     = '60103202';    # conta ainda não confirmada
my $C     = '60103203';    # outra rede
my $P     = sprintf '%04d', $$ % 10000;
my $EA    = "ped.a.$P\@edumaps.test";
my $EB    = "ped.b.$P\@edumaps.test";
my $REDE  = "ped.rede.$P\@edumaps.test";
my $SENHA = 'senha123';
my @I     = ($A, $B, $C);
my $BASE  = $t->app->config->{upload_dir} // './var/uploads';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.rede_pedidos WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.escola_documentos WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?, ?)', {}, $EA, $EB, $REDE);
  remove_tree("$BASE/$A/pedidos-teste");
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2005, ?, ?, 3, ?, 'Vila 1031', 'ZZ', 1)});
$censo->execute($A, 'Escola Pedido A', $MUN);
$censo->execute($B, 'Escola Pedido B', $MUN);
$censo->execute($C, 'Escola de Outra Rede', $OUT);

# as contas das escolas e a da rede (com ela, a confirmação passa a ser exigida)
for ([ $A, $EA ], [ $B, $EB ]) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $_->[0], nome => 'Gestor Pedido', email => $_->[1], senha => $SENHA })->status_is(200);
}
my $pm = $t->app->model('Pesquisa');
my $cr = $pm->rede_conta_criar(undef, { nome => 'Rede Pedidos', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($cr->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $cr->{conta}{id}, 3, $MUN);
my $rid = $cr->{conta}{id};
my ($ga) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EA);
$pm->rede_conta_escola_decidir($rid, $ga, 'confirmada');
my $tok = sub ($e) { $t->post_ok('/api/gestor/login', json => { email => $e, senha => $SENHA })->tx->res->json->{token} };
my $HA = { Authorization => 'Bearer ' . $tok->($EA) };
my $HB = { Authorization => 'Bearer ' . $tok->($EB) };
my $HR = { Authorization => 'Bearer ' . $tok->($REDE) };

# um documento da escola A (e um arquivo de verdade, para a rede baixar)
make_path("$BASE/$A/pedidos-teste");
open my $fh, '>', "$BASE/$A/pedidos-teste/ata.txt" or die $!; print $fh "ata do conselho\n"; close $fh;
my ($doc) = $dbh->selectrow_array(q{INSERT INTO clean.escola_documentos (cod_inep, nome) VALUES (?, 'Ata do conselho') RETURNING id}, {}, $A);
$dbh->do(q{INSERT INTO clean.escola_documentos_versoes (documento_id, versao, caminho, nome_original, tamanho, sha1)
  VALUES (?, 1, ?, 'ata.txt', 16, 'x')}, {}, $doc, "$A/pedidos-teste/ata.txt");
my ($doc_b) = $dbh->selectrow_array(q{INSERT INTO clean.escola_documentos (cod_inep, nome) VALUES (?, 'Doc da B') RETURNING id}, {}, $B);

subtest 'a situação (pura)' => sub {
  is $M->situacao('2094-03-10', '2094-03-10', '2094-03-20'), 'respondido', 'no próprio dia do prazo';
  is $M->situacao('2094-03-11', '2094-03-10', '2094-03-20'), 'respondido_com_atraso', 'depois';
  is $M->situacao(undef, '2094-03-10', '2094-03-11'), 'atrasado', 'sem resposta e o prazo passou';
  is $M->situacao(undef, '2094-03-10', '2094-03-10'), 'pendente', 'no dia do prazo ainda é pendente';
};

my ($pid, $pid2);
subtest 'a rede cria o pedido' => sub {
  $t->post_ok('/api/rede/pedidos', json => { titulo => 'x' })->status_is(401);
  $t->post_ok('/api/rede/pedidos', $HA, json => { titulo => 'x' })->status_is(403);
  my %ok = (titulo => 'Ata do conselho escolar', motivo => 'A prestação ao conselho do Fundeb pede a ata de cada escola.',
            espera => 'documento', prazo => '2094-03-20', escolas => 'todas');
  $t->post_ok('/api/rede/pedidos', $HR, json => { %ok, motivo => '' })->status_is(400)->json_like('/error' => qr/motivo/);
  $t->post_ok('/api/rede/pedidos', $HR, json => { %ok, espera => 'acao' })->status_is(400);
  $t->post_ok('/api/rede/pedidos', $HR, json => { %ok, prazo => '2001-01-01' })->status_is(400)->json_like('/error' => qr/antes de hoje/);
  $t->post_ok('/api/rede/pedidos', $HR, json => { %ok, escolas => [ $C ] })->status_is(400)->json_like('/error' => qr/não é desta rede/);
  $t->post_ok('/api/rede/pedidos', $HR, json => \%ok)->status_is(201);
  $pid = $t->tx->res->json->{id};
  is $dbh->selectcol_arrayref('SELECT cod_inep FROM clean.rede_pedidos_escolas WHERE pedido_id = ? ORDER BY 1', {}, $pid), [ $A, $B ], 'as duas escolas da rede';
  $t->post_ok('/api/rede/pedidos', $HR, json => { %ok, titulo => 'Confirmar o número de turmas', espera => 'confirmacao', escolas => [ $A ], prazo => '2094-04-10' })->status_is(201);
  $pid2 = $t->tx->res->json->{id};
};

subtest 'a escola confirmada vê e responde' => sub {
  $t->get_ok("/api/gestor/$A/pedidos", $HA)->status_is(200)->json_is('/confirmada' => 1);
  my $j = $t->tx->res->json;
  is [ map { $_->{id} } @{ $j->{pedidos} } ], [ $pid, $pid2 ], 'os dois, pelo prazo';
  is $j->{pedidos}[0]{motivo}, 'A prestação ao conselho do Fundeb pede a ata de cada escola.', 'com o motivo';
  is $j->{resumo}{pendentes}, 2, 'dois pendentes';
  $t->get_ok("/api/gestor/$B/pedidos", $HA)->status_is(403);
  $t->post_ok("/api/gestor/$A/pedidos/$pid/responder", $HA, json => { resposta => 'Segue a ata.' })->status_is(400)
    ->json_like('/error' => qr/pediu um documento/);
  $t->post_ok("/api/gestor/$A/pedidos/$pid/responder", $HA, json => { resposta => 'Segue a ata.', documento_id => $doc_b })->status_is(400)
    ->json_like('/error' => qr/não é da escola/);
  $t->post_ok("/api/gestor/$A/pedidos/$pid/responder", $HA, json => { resposta => 'Segue a ata.', documento_id => $doc })->status_is(200);
  $t->post_ok("/api/gestor/$A/pedidos/$pid2/responder", $HA, json => { resposta => 'São 12 turmas.' })->status_is(200);
  $t->post_ok("/api/gestor/$A/pedidos/999999999/responder", $HA, json => { resposta => 'x' })->status_is(404);
};

subtest 'a conta não confirmada vê só que há pedidos' => sub {
  $t->get_ok("/api/gestor/$B/pedidos", $HB)->status_is(200)->json_is('/confirmada' => 0)->json_is('/abertos' => 1)->json_is('/pedidos' => []);
  $t->post_ok("/api/gestor/$B/pedidos/$pid/responder", $HB, json => { resposta => 'x' })->status_is(403);
};

subtest 'a rede vê o estado por escola' => sub {
  my $esc = $pm->rede_escolas($rid);
  my $r = $M->rede($dbh, [ [ 3, $MUN ] ], $esc, hoje => '2094-03-21');
  my ($p) = grep { $_->{id} == $pid } @{ $r->{pedidos} };
  is [ map { [ $_->{cod_inep}, $_->{situacao}, $_->{sem_conta} ] } @{ $p->{escolas} } ],
     [ [ 0 + $B, 'atrasado', 1 ], [ 0 + $A, 'respondido', 0 ] ], 'a B atrasada e sem conta confirmada, primeiro; a A respondeu';
  is [ @{ $p->{totais} }{qw(escolas respondido atrasado sem_conta)} ], [ 2, 1, 1, 1 ], 'os totais';
  is $p->{escolas}[1]{documento}{nome}, 'ata.txt', 'o documento anexado';
  is [ @{ $r->{resumo} }{qw(abertos escolas_sem_resposta atrasadas)} ], [ 1, 1, 1 ], 'o resumo';
  $t->get_ok('/api/rede/pedidos', $HR)->status_is(200);
  ok scalar(grep { $_->{id} == $pid } @{ $t->tx->res->json->{pedidos} }), 'pela rota';
};

subtest 'a rede baixa só o documento anexado' => sub {
  $t->get_ok("/api/rede/pedidos/$pid/escolas/$A/documento", $HR)->status_is(200)->content_is("ata do conselho\n");
  $t->get_ok("/api/rede/pedidos/$pid/escolas/$B/documento", $HR)->status_is(404);
  $t->get_ok("/api/rede/pedidos/$pid/escolas/$A/documento", $HA)->status_is(403);
};

subtest 'mudar o prazo e cancelar' => sub {
  $t->put_ok("/api/rede/pedidos/$pid/prazo", $HR, json => { prazo => '2094-03-31' })->status_is(200);
  my ($pz, $orig) = $dbh->selectrow_array('SELECT prazo::text, prazo_original::text FROM clean.rede_pedidos WHERE id = ?', {}, $pid);
  is [ $pz, $orig ], [ '2094-03-31', '2094-03-20' ], 'o prazo original fica guardado';
  $t->post_ok("/api/rede/pedidos/$pid2/cancelar", $HR)->status_is(200);
  $t->get_ok("/api/gestor/$A/pedidos", $HA)->status_is(200);
  is [ map { $_->{id} } @{ $t->tx->res->json->{pedidos} } ], [ $pid ], 'o cancelado some para a escola';
  $t->post_ok("/api/gestor/$A/pedidos/$pid2/responder", $HA, json => { resposta => "x" })->status_is(409)->json_like("/error" => qr/cancelou/);
  $t->put_ok("/api/rede/pedidos/$pid2/prazo", $HR, json => { prazo => '2094-05-01' })->status_is(409);
};

subtest 'o conselho: só os totais' => sub {
  my $c = $M->conselho($dbh, [ [ 3, $MUN ] ], 2094, hoje => '2094-04-05');
  is [ @$c{qw(pedidos escolas_pedidas respondido atrasado pendente)} ], [ 1, 2, 1, 1, 0 ], 'um pedido (o cancelado fora), duas escolas';
  $t->get_ok('/api/rede/pedidos/conselho?ano=2094', $HR)->status_is(200)->json_is('/pedidos' => 1)->json_hasnt('/titulo');
  $t->get_ok('/api/rede/pedidos/conselho?ano=x', $HR)->status_is(400);
};

subtest 'o calendário dos dois lados' => sub {
  my ($p) = EduMaps::Model::Calendario->periodo($dbh, '2094-03-01', '2094-04-30', '2094-03-25');
  my $e = EduMaps::Model::Calendario->escola($dbh, $A, $p);
  my ($i) = grep { $_->{id} eq "pedido-$pid" } @{ $e->{itens} };
  is [ @$i{qw(tipo data situacao link)} ], [ 'pedido', '2094-03-31', 'feito', '/gestor/pedidos' ], 'na escola: respondido é feito';
  my $eb = EduMaps::Model::Calendario->escola($dbh, $B, $p, sem_apontes => 1);
  ok !grep({ $_->{tipo} eq 'pedido' } @{ $eb->{itens} }, @{ $eb->{atrasados} }), 'a conta não confirmada não vê no calendário';
  my $eb2 = EduMaps::Model::Calendario->escola($dbh, $B, $p);
  my ($ib) = grep { $_->{id} eq "pedido-$pid" } @{ $eb2->{itens} };
  is $ib->{situacao}, 'vence_em_breve', 'sem resposta, vence em breve';
  my $r = EduMaps::Model::Calendario->rede($dbh, [ [ 3, $MUN ] ], $pm->rede_escolas($rid), $p);
  my ($ir) = grep { $_->{id} eq "pedido-$pid" } @{ $r->{itens} };
  is [ @$ir{qw(situacao link detalhe)} ], [ 'vence_em_breve', '/rede/pedidos', '1 de 2 escolas sem resposta.' ], 'na rede: quantas faltam';
};

done_testing;
