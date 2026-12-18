# t/04-api/gestor/mural_retirada_revisada.t
# #984 (rodada PE, PE-01 e PE-02): a revisão do pedido de retirada vale.
#   * o primeiro pedido tira a imagem do ar; a escola repõe e a imagem fica
#     revisada;
#   * o pedido seguinte vai à fila: a imagem fica no ar, e a escola e a rede
#     veem o pedido; a escola ou a rede mantêm (resolve) ou a rede retira;
#   * o aviso no cartão do Mural: as imagens fora do ar e as na fila;
#   * a imagem nova (outro arquivo) volta à regra do primeiro pedido.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Path qw(remove_tree);
use ImagemTeste qw(jpeg_com_gps);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level($ENV{DBG} ? 'error' : 'fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('mural_retirada_revisada ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.mural_imagens'::regclass AND attname = 'revisada_em'});

my $UPLOAD_DIR = "/tmp/edumaps_mural_revisada_test_$$";
$t->app->config->{upload_dir} = $UPLOAD_DIR;

my $A     = '60984001';
my $MUN   = 9998401;
my $EA    = sprintf 'mural.rev.a.%d@edumaps.test', $$;
my $REDE  = sprintf 'mural.rev.rede.%d@edumaps.test', $$;
my $SENHA = 'senha123';
# origem própria: o limite de pedidos é por origem em todas as escolas (-j4)
my $IP    = { 'X-Real-IP' => '192.0.2.84' };

my $limpar = sub {
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ?', {}, $A);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = 2005', {}, $A);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EA, $REDE ]);
  remove_tree($UPLOAD_DIR);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Revisada', 3, ?, 'Vila Revisão', 'ZZ', 1)}, {}, $A, $MUN);

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestora Revisão', email => $EA, senha => $SENHA })->status_is(200);
my $ta = $t->post_ok('/api/gestor/login', json => { email => $EA, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $HA = { Authorization => "Bearer $ta" };

my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Revisão', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tr = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $HR = { Authorization => "Bearer $tr" };
my $rede = sub (%x) { { tp_dependencia => 3, co_municipio => $MUN, cod_inep => $A, %x } };

my $capa = sub ($w) {
  $t->post_ok("/api/gestor/$A/mural/identidade/capa", $HA, form => {
    imagem => { content => jpeg_com_gps($w, 600), filename => 'f.jpg', 'Content-Type' => 'image/jpeg' },
    texto_alt => 'Fachada da escola, com o portão azul.', declaracao => 1 })->status_is(200)->tx->res->json->{capa}{id};
};
my $pedir = sub ($id, $motivo) { $t->post_ok("/mural/$A/imagem/$id/retirada", $IP, form => { motivo => $motivo }) };
my $pend  = sub { $t->get_ok("/api/gestor/$A/mural", $HA)->status_is(200)->tx->res->json->{imagens_pendentes} };
# envelhece só os pedidos desta escola (o limite é de 3 por dia por origem)
my $limpar_pedidos = sub {
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET criado_em = now() - interval '2 days'
              WHERE imagem_id IN (SELECT id FROM clean.mural_imagens WHERE cod_inep = ?)}, {}, $A);
};

my $ID = $capa->(800);

subtest 'o primeiro pedido tira do ar; a escola repõe e a imagem fica revisada' => sub {
  is $pend->(), { fora_do_ar => 0, na_fila => 0 };
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa/revisada', undef);
  $pedir->($ID, 'Quero conferir se a foto não mostra criança.')->status_is(302)->header_like(Location => qr/retirada=ok/);
  $t->get_ok("/mural/$A/imagem/$ID")->status_is(404);
  is $pend->(), { fora_do_ar => 1, na_fila => 0 }, 'o cartão do Mural avisa a imagem fora do ar';
  $t->post_ok("/api/gestor/$A/mural/imagens/$ID/repor", $HA)->status_is(200)
    ->json_is('/capa/retirada', undef)->json_is('/capa/revisada/pela', 'escola')->json_is('/capa/pedidos/0/decisao', 'repor');
  is $pend->(), { fora_do_ar => 0, na_fila => 0 };
  $t->post_ok("/api/gestor/$A/mural/imagens/$ID/repor", $HA)->status_is(409, 'no ar e sem pedido: nada a revisar');
};

subtest 'revisada: o pedido seguinte vai à fila, e a imagem fica no ar' => sub {
  $limpar_pedidos->();
  $pedir->($ID, 'Pedido de novo, para derrubar a foto.')->status_is(302)->header_like(Location => qr/retirada=revisada/);
  $t->get_ok("/mural/$A/imagem/$ID")->status_is(200, 'segue no ar');
  $t->get_ok("/mural/$A?retirada=revisada")->status_is(200)->element_exists('figure.capa')
    ->text_like('p.msg', qr/já revisou esta imagem/);
  is $pend->(), { fora_do_ar => 0, na_fila => 1 }, 'o cartão do Mural avisa o pedido na fila';
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa/retirada', undef)
    ->json_is('/capa/pedidos/0/aberto', 1)->json_is('/capa/pedidos/0/motivo', 'Pedido de novo, para derrubar a foto.');
  $t->get_ok('/api/rede/mural', $HR)->status_is(200)->json_is('/totais/imagens_na_fila', 1)->json_is('/totais/pedidos_retirada', 1);

  $t->post_ok("/api/gestor/$A/mural/imagens/$ID/repor", $HA)->status_is(200, 'a escola mantém')
    ->json_is('/capa/pedidos/0/decisao', 'manter')->json_is('/capa/pedidos/0/aberto', 0);
  is $pend->(), { fora_do_ar => 0, na_fila => 0 };
};

subtest 'a rede mantém, retira e repõe' => sub {
  $limpar_pedidos->();
  $pedir->($ID, 'Mais um pedido sobre a mesma foto.')->status_is(302)->header_like(Location => qr/retirada=revisada/);
  $t->post_ok("/api/rede/mural/imagens/$ID/repor", $HR, json => $rede->())->status_is(200, 'a rede mantém')
    ->json_is('/totais/imagens_na_fila', 0);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa/revisada/pela', 'rede');

  $limpar_pedidos->();
  $pedir->($ID, 'Outro pedido, que vai à fila.')->status_is(302);
  $t->post_ok("/api/rede/mural/imagens/$ID/retirar", $HR, json => $rede->(motivo => 'Mostra o prefeito na inauguração.'))->status_is(200);
  $t->get_ok("/mural/$A/imagem/$ID")->status_is(404, 'a rede segue podendo retirar');
  is $pend->(), { fora_do_ar => 1, na_fila => 0 };
  $t->post_ok("/api/gestor/$A/mural/imagens/$ID/repor", $HA)->status_is(403);
  $t->post_ok("/api/rede/mural/imagens/$ID/repor", $HR, json => $rede->())->status_is(200);
  $t->get_ok("/mural/$A/imagem/$ID")->status_is(200);
};

subtest 'a imagem nova volta à regra do primeiro pedido' => sub {
  $limpar_pedidos->();
  my $nova = $capa->(900);
  isnt $nova, $ID, 'outro arquivo, outra imagem';
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa/revisada', undef);
  $pedir->($nova, 'A foto nova mostra uma pessoa na janela.')->status_is(302)->header_like(Location => qr/retirada=ok/);
  $t->get_ok("/mural/$A/imagem/$nova")->status_is(404, 'sem revisão: sai do ar');
};

done_testing;
