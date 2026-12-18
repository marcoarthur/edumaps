# t/04-api/rede/mural_fila.t
# #985 (rodada PE, PE-03): o quadro da rede em escala.
#   * o painel traz só a fila (as imagens fora do ar e as no ar com pedido
#     aberto, com a escola) e o número de imagens por escola;
#   * as demais imagens vêm por escola, sob demanda, numa rota que confere o
#     vínculo (403 para a escola de outra rede);
#   * o número de consultas não cresce com o número de imagens.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_imagens sem revisada_em (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = to_regclass('clean.mural_imagens') AND attname = 'revisada_em'});

my $MUN = 9998501;
my $OUT = 9998502;
my %E   = (A => '60985001', B => '60985002', C => '60985003');
my $REDE  = sprintf 'mural.fila.rede.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ values %E ];
  $dbh->do('DELETE FROM clean.mural_imagem_pedidos WHERE imagem_id IN (SELECT id FROM clean.mural_imagens WHERE cod_inep = ANY(?))', {}, $i);
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Fila A', 3, ?, 'Vila Fila', 'ZZ', 1), (2005, ?, 'Escola Fila B', 3, ?, 'Vila Fila', 'ZZ', 1),
                  (2005, ?, 'Escola de Fora', 3, ?, 'Outra Vila', 'ZZ', 1)}, {}, $E{A}, $MUN, $E{B}, $MUN, $E{C}, $OUT);

my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Fila', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

# As imagens entram direto no banco: o teste é do quadro, não do envio.
my $n_img = 0;
my $imagem = sub ($inep, $papel = 'galeria', %o) {
  $n_img++;
  my ($id) = $dbh->selectrow_array(<<~'SQL', {}, $inep, $papel, "teste/$inep/$n_img.jpg", "sha$n_img", $n_img, $o{retirada});
    INSERT INTO clean.mural_imagens (cod_inep, papel, caminho, mime, largura, altura, tamanho, sha1, texto_alt, declaracao, ordem,
                                     retirada_em, retirada_por, retirada_motivo)
    VALUES ($1, $2, $3, 'image/jpeg', 800, 600, 1000, $4, 'Pátio da escola com as árvores.', 'declaração de teste', $5,
            CASE WHEN $6::text IS NULL THEN NULL ELSE now() END, $6::text,
            CASE WHEN $6::text = 'rede' THEN 'Foto com o prefeito na inauguração.' END)
    RETURNING id
    SQL
  return $id;
};
my $pedido = sub ($id, $motivo, $ha = '1 hour') {
  $dbh->do(q{INSERT INTO clean.mural_imagem_pedidos (imagem_id, motivo, origem_hash, criado_em) VALUES (?, ?, 'teste985', now() - ?::interval)},
           {}, $id, $motivo, $ha);
};

# A: a capa no ar, uma da galeria fora do ar por pedido (o mais antigo) e uma
# no ar com pedido (revisada). B: uma retirada pela rede, sem pedido, e duas no ar.
my $capa_a = $imagem->($E{A}, 'capa');
my $ret_a  = $imagem->($E{A}, 'galeria', retirada => 'pedido');
$pedido->($ret_a, 'Aparece uma criança no canto da foto.', '3 hours');
my $rev_a  = $imagem->($E{A});
$dbh->do(q{UPDATE clean.mural_imagens SET revisada_em = now(), revisada_pela = 'escola' WHERE id = ?}, {}, $rev_a);
$pedido->($rev_a, 'Pedido novo sobre a foto revisada.', '2 hours');
$pedido->($rev_a, 'Mais um pedido sobre a mesma foto.', '1 hour');
my $ret_b = $imagem->($E{B}, 'galeria', retirada => 'rede');
$imagem->($E{B}) for 1 .. 2;
my $img_c = $imagem->($E{C});
$pedido->($img_c, 'Pedido numa escola de outra rede.');

subtest 'o painel traz a fila e a contagem por escola' => sub {
  my $p = $t->get_ok('/api/rede/mural', $H)->status_is(200)->tx->res->json;
  is [ map { $_->{id} } @{ $p->{fila} } ], [ $ret_a, $rev_a, $ret_b ], 'o pedido mais antigo primeiro; a retirada pela rede no fim';
  is $p->{fila}[0]{escola}, 'Escola Fila A';
  is $p->{fila}[0]{cod_inep}, $E{A};
  is $p->{fila}[0]{retirada}{por}, 'pedido';
  is [ map { $_->{motivo} } @{ $p->{fila}[1]{pedidos} } ], [ 'Mais um pedido sobre a mesma foto.', 'Pedido novo sobre a foto revisada.' ],
    'os pedidos abertos, o mais recente primeiro';
  is $p->{fila}[1]{revisada}{pela}, 'escola';
  is $p->{fila}[2]{retirada}{por}, 'rede';
  is $p->{fila}[2]{pedidos}, [];
  ok !(grep { $_->{id} == $img_c } @{ $p->{fila} }), 'a escola de outra rede não entra';
  my %esc = map { ($_->{cod_inep} => $_) } @{ $p->{escolas} };
  is $esc{ $E{A} }{imagens}, { imagens => 3, na_fila => 2 };
  is $esc{ $E{B} }{imagens}, { imagens => 3, na_fila => 1 };
  is $p->{totais}{pedidos_retirada}, 3;
  is $p->{totais}{imagens_na_fila}, 1, 'a revisada no ar com pedido';
};

subtest 'as imagens de uma escola, sob demanda' => sub {
  $t->get_ok("/api/rede/mural/escolas/$E{A}/imagens")->status_is(401);
  $t->get_ok("/api/rede/mural/escolas/$E{C}/imagens", $H)->status_is(403, 'a escola de outra rede');
  my $r = $t->get_ok("/api/rede/mural/escolas/$E{A}/imagens", $H)->status_is(200)->json_is('/cod_inep', $E{A})->tx->res->json;
  is [ map { $_->{id} } @{ $r->{imagens} } ], [ $capa_a, $ret_a, $rev_a ], 'a capa primeiro, depois a galeria na ordem';
  is $r->{imagens}[0]{pedidos}, [];
  is scalar @{ $r->{imagens}[2]{pedidos} }, 2;
  is $r->{imagens}[1]{url}, "/api/rede/mural/imagens/$ret_a";
};

# Conta as consultas que o banco recebe numa chamada (prepare, prepare_cached
# e do), depois de uma chamada de aquecimento.
my $consultas = sub ($url) {
  $t->get_ok($url, $H)->status_is(200);
  my $n = 0;
  local $dbh->{Callbacks} = { map { my $m = $_; ($m => sub { $n++; return }) } qw(prepare prepare_cached do) };
  $t->get_ok($url, $H)->status_is(200);
  return $n;
};

subtest 'o número de consultas não cresce com as imagens' => sub {
  my $antes  = $consultas->('/api/rede/mural');
  my $antes_a = $consultas->("/api/rede/mural/escolas/$E{A}/imagens");
  for my $k (1 .. 9) {
    my $id = $imagem->($E{ $k % 2 ? 'A' : 'B' });
    $pedido->($id, "Pedido número $k para a fila.") if $k % 3 == 0;
  }
  ok $antes > 0, "o painel faz $antes consulta(s)";
  is $consultas->('/api/rede/mural'), $antes, 'o painel: o mesmo número com 9 imagens a mais (3 com pedido)';
  is $consultas->("/api/rede/mural/escolas/$E{A}/imagens"), $antes_a, 'a escola: o mesmo número';
  my $p = $t->get_ok('/api/rede/mural', $H)->tx->res->json;
  is scalar @{ $p->{fila} }, 6, 'as três com pedido entram na fila';
};

done_testing;
