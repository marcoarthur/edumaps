# t/04-api/gestor/mural_identidade.t
# #980 (rodada PZ): a identidade da escola no Mural.
#   * os links das redes sociais: só de domínios aceitos, em https, um por
#     rede; a rede escolhe quais redes as escolas podem ligar;
#   * a capa: a declaração, o texto alternativo e a conferência do arquivo
#     (o EXIF com o GPS sai); a página pública com a capa, os links e as tags
#     de prévia (og:image); trocar a capa apaga a antiga;
#   * o pedido de retirada sem login: a imagem sai do ar na hora; a escola
#     repõe ou apaga; o limite por origem;
#   * a rede vê os pedidos, retira (só ela repõe) e repõe;
#   * fora do ar pela rede: sem capa e sem links;
#   * 403 de outra escola; 401 sem sessão.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Path qw(remove_tree);
use ImagemTeste qw(jpeg_com_gps webp_com_exif);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level($ENV{DBG} ? 'error' : 'fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_imagens ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_imagens')});

my $UPLOAD_DIR = "/tmp/edumaps_mural_identidade_test_$$";
$t->app->config->{upload_dir} = $UPLOAD_DIR;

my $A     = '60980001';
my $B     = '60980002';
my $MUN   = 9998001;
my $EA    = sprintf 'mural.ident.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.ident.b.%d@edumaps.test', $$;
my $REDE  = sprintf 'mural.ident.rede.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.mural_identidade WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.mural_rede_redes_sociais WHERE co_municipio = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.mural_suspensoes WHERE co_municipio = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EA, $EB, $REDE ]);
  remove_tree($UPLOAD_DIR);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Identidade', 3, ?, 'Vila Capa', 'ZZ', 1), (2005, ?, 'Outra Identidade', 3, ?, 'Vila Capa', 'ZZ', 1)},
  {}, $A, $MUN, $B, $MUN);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Capa', email => $email, senha => $SENHA })->status_is(200);
  my $tok = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tok" };
};
my $HA = $login->($A, $EA);
my $HB = $login->($B, $EB);

my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Capa', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tr = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $HR = { Authorization => "Bearer $tr" };
my $rede = sub (%x) { { tp_dependencia => 3, co_municipio => $MUN, %x } };

my $ALT = 'Fachada da escola, com o portão azul e o jardim da entrada.';
my $enviar = sub ($bytes, %o) {
  $t->post_ok("/api/gestor/$A/mural/identidade/capa", $HA, form => {
    imagem => { content => $bytes, filename => $o{nome} // 'foto.jpg', 'Content-Type' => 'image/jpeg' },
    texto_alt => $o{alt} // $ALT, (exists $o{declaracao} ? (defined $o{declaracao} ? (declaracao => $o{declaracao}) : ()) : (declaracao => 1)) });
};

subtest 'acesso' => sub {
  $t->get_ok("/api/gestor/$A/mural/identidade")->status_is(401);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HB)->status_is(403);
  $t->put_ok("/api/gestor/$A/mural/identidade/links", $HB, json => { links => [] })->status_is(403);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->status_is(200)
    ->json_is('/capa', undef)->json_is('/links', [])->json_is('/redes_permitidas', [qw(instagram facebook youtube tiktok site)])
    ->json_is('/regras/max_bytes', 600 * 1024)->json_is('/regras/max_lado', 1600)->json_like('/regras/declaracao', qr/identificável/);
};

subtest 'links' => sub {
  my $put = sub (@l) { $t->put_ok("/api/gestor/$A/mural/identidade/links", $HA, json => { links => [@l] }) };
  $put->({ rede => 'instagram', url => 'http://instagram.com/escola' })->status_is(400)->json_like('/error', qr/https/);
  $put->({ rede => 'instagram', url => 'https://instagram.com.golpe.net/escola' })->status_is(400)->json_like('/error', qr/não é do Instagram/);
  $put->({ rede => 'instagram', url => 'https://www.instagram.com/' })->status_is(400)->json_like('/error', qr/perfil da escola/);
  $put->({ rede => 'site', url => 'https://escola.com.br' })->status_is(400)->json_like('/error', qr/\.gov\.br ou \.edu\.br/);
  $put->({ rede => 'site', url => 'https://gov.br.golpe.com/x' })->status_is(400);
  $put->({ rede => 'instagram', url => 'https://user:x@instagram.com/escola' })->status_is(400)->json_like('/error', qr/usuário/);
  $put->({ rede => 'orkut', url => 'https://orkut.com/escola' })->status_is(400)->json_like('/error', qr/desconhecida/);
  $put->({ rede => 'instagram', url => 'https://instagram.com/a' }, { rede => 'instagram', url => 'https://instagram.com/b' })
    ->status_is(400)->json_like('/error', qr/Só um link/);
  $put->({ rede => 'site', url => 'https://escola.vilacapa.sp.gov.br/' },
        { rede => 'instagram', url => 'https://WWW.Instagram.com/escolaidentidade' },
        { rede => 'tiktok', url => '' })
    ->status_is(200)->json_is('/links', [ { rede => 'instagram', url => 'https://www.instagram.com/escolaidentidade' },
                                          { rede => 'site', url => 'https://escola.vilacapa.sp.gov.br/' } ], 'na ordem; vazio não grava; host minúsculo');
  $t->get_ok("/mural/$A")->status_is(200)
    ->element_exists('nav.redes a[data-rede="instagram"][href="https://www.instagram.com/escolaidentidade"][rel="nofollow noopener noreferrer"]')
    ->element_exists('nav.redes a[data-rede="site"]')->text_like('nav.redes small', qr/não confere o conteúdo/)
    ->element_exists_not('iframe')->element_exists_not('script');
};

subtest 'a rede escolhe as redes sociais' => sub {
  $t->put_ok('/api/rede/mural/redes-sociais', $HA, json => $rede->(redes => ['site']))->status_is(403, 'o gestor não é a rede');
  $t->put_ok('/api/rede/mural/redes-sociais', $HR, json => $rede->(redes => ['orkut']))->status_is(400);
  $t->put_ok('/api/rede/mural/redes-sociais', $HR, json => $rede->(redes => [qw(site facebook)]))->status_is(200)
    ->json_is('/redes/0/redes_sociais', [qw(facebook site)]);
  $t->get_ok("/mural/$A")->status_is(200)->element_exists_not('nav.redes a[data-rede="instagram"]', 'o link não permitido some da página')
    ->element_exists('nav.redes a[data-rede="site"]');
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/redes_permitidas', [qw(facebook site)])
    ->json_is('/links/0/rede', 'instagram', 'o gestor ainda vê o link gravado');
  $t->put_ok("/api/gestor/$A/mural/identidade/links", $HA, json => { links => [ { rede => 'instagram', url => 'https://instagram.com/x' } ] })
    ->status_is(400)->json_like('/error', qr/não permite links do Instagram/);
  $dbh->do('DELETE FROM clean.mural_rede_redes_sociais WHERE co_municipio = ?', {}, $MUN);
};

my $capa_id;
subtest 'a capa' => sub {
  $enviar->(jpeg_com_gps(1200, 800), declaracao => undef)->status_is(400)->json_like('/error', qr/declaração/);
  $enviar->(jpeg_com_gps(1200, 800), alt => 'curto')->status_is(400)->json_like('/error', qr/10 a 200/);
  $enviar->(jpeg_com_gps(1200, 800), alt => 'Fachada; contato: diretora@escola.gov.br')->status_is(400)->json_like('/error', qr/e-mail/);
  $enviar->("GIF89a" . ('x' x 500))->status_is(400)->json_like('/error', qr/JPEG ou WebP/);
  $enviar->("<svg onload='x'></svg>", nome => 'foto.jpg')->status_is(400);
  $enviar->(jpeg_com_gps(800, 600, 'x' x (610 * 1024)))->status_is(400)->json_like('/error', qr/600 KB/);
  $enviar->(jpeg_com_gps(3000, 2000))->status_is(400)->json_like('/error', qr/1600/);
  my $j = $enviar->(jpeg_com_gps(1200, 800))->status_is(200)->tx->res->json;
  $capa_id = $j->{capa}{id};
  is [ @{ $j->{capa} }{qw(largura altura mime texto_alt retirada)} ], [ 1200, 800, 'image/jpeg', $ALT, undef ];
  my ($dec) = $dbh->selectrow_array('SELECT declaracao FROM clean.mural_imagens WHERE id = ?', {}, $capa_id);
  like $dec, qr/não mostra criança/, 'a declaração fica registrada';

  my $img = $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200)->content_type_is('image/jpeg')
    ->header_is('X-Content-Type-Options' => 'nosniff')->header_is('Content-Security-Policy' => "default-src 'none'")
    ->header_is('Cache-Control' => 'no-cache')->tx->res->body;
  unlike $img, qr/GPS|Exif|ICC_PROFILE|comentario/, 'o arquivo publicado não tem o GPS';
  $t->get_ok("/api/gestor/$A/mural/imagens/$capa_id", $HA)->status_is(200)->header_is('Cache-Control' => 'private, no-store');
  $t->get_ok("/api/gestor/$A/mural/imagens/$capa_id", $HB)->status_is(403);
  $t->get_ok("/mural/$B/imagem/$capa_id")->status_is(404, 'a imagem não é da outra escola');

  $t->get_ok("/mural/$A")->status_is(200)
    ->element_exists(qq{figure.capa img[src="/mural/$A/imagem/$capa_id"][alt="$ALT"][width="1200"][height="800"]})
    ->element_exists(qq{form[action="/mural/$A/imagem/$capa_id/retirada"] textarea[name="motivo"]})
    ->element_exists('meta[property="og:image"]')->element_exists('meta[name="twitter:card"]')
    ->element_exists(qq{meta[property="og:image:alt"][content="$ALT"]});
  my $og = $t->tx->res->dom->at('meta[property="og:image"]')->attr('content');
  like $og, qr{^https?://[^/]+/mural/$A/imagem/$capa_id$}, 'og:image com o endereço absoluto';

  # Trocar a capa (WebP): a antiga sai, o arquivo também.
  my ($cam) = $dbh->selectrow_array('SELECT caminho FROM clean.mural_imagens WHERE id = ?', {}, $capa_id);
  ok -f "$UPLOAD_DIR/$cam", 'o arquivo existe';
  my $n = $enviar->(webp_com_exif(1600, 900), nome => 'foto.webp')->status_is(200)->json_is('/capa/mime', 'image/webp')->tx->res->json;
  ok !-f "$UPLOAD_DIR/$cam", 'o arquivo da capa antiga apagado';
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(404, 'a antiga saiu do ar');
  $capa_id = $n->{capa}{id};
  unlike $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200)->content_type_is('image/webp')->tx->res->body, qr/GPS|EXIF|XMP/;
};

subtest 'o pedido de retirada' => sub {
  # Origem própria (X-Real-IP, aceito do 127.0.0.1): o limite é por origem em
  # todas as escolas, e o mural_galeria.t também pede retirada em paralelo (-j4).
  my $pedir = sub (%f) { $t->post_ok("/mural/$A/imagem/$capa_id/retirada", { 'X-Real-IP' => '192.0.2.80' }, form => { %f }) };
  $pedir->(motivo => 'curto')->status_is(302)->header_like(Location => qr/retirada=curta/);
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200, 'pedido inválido não tira');
  $pedir->(motivo => 'robô', site => 'http://spam')->status_is(302)->header_like(Location => qr/retirada=ok/);
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200, 'a isca descarta em silêncio');

  $pedir->(motivo => 'A foto mostra o meu filho na janela.')->status_is(302)->header_like(Location => qr/retirada=ok/);
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(404, 'saiu do ar na hora');
  $t->get_ok("/mural/$A?retirada=ok")->status_is(200)->element_exists_not('figure.capa')->element_exists_not('meta[property="og:image"]')
    ->text_like('p.msg', qr/saiu do ar/);
  $pedir->(motivo => 'Segundo pedido para a mesma imagem.')->status_is(302)->header_like(Location => qr/retirada=erro/, 'já retirada');

  my $g = $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->status_is(200)->tx->res->json;
  is $g->{capa}{retirada}{por}, 'pedido';
  is $g->{capa}{pedidos}[0]{motivo}, 'A foto mostra o meu filho na janela.', 'a escola vê o motivo';
  is $g->{capa}{pedidos}[0]{aberto}, T();

  my $p = $t->get_ok('/api/rede/mural', $HR)->status_is(200)->tx->res->json;
  is $p->{totais}{pedidos_retirada}, 1, 'a rede é avisada';
  my ($fa) = grep { $_->{cod_inep} == $A } @{ $p->{fila} };
  is $fa->{pedidos}[0]{motivo}, 'A foto mostra o meu filho na janela.', 'a imagem está na fila da rede';
  is $fa->{url}, "/api/rede/mural/imagens/$capa_id";
  $t->get_ok("/api/rede/mural/imagens/$capa_id", $HR)->status_is(200)->content_type_is('image/webp');

  $t->post_ok("/api/gestor/$A/mural/imagens/$capa_id/repor", $HA)->status_is(200)->json_is('/capa/retirada', undef)
    ->json_is('/capa/pedidos/0/decisao', 'repor');
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200, 'a escola repôs');
  $t->get_ok('/api/rede/mural', $HR)->json_is('/totais/pedidos_retirada', 0);

  # O limite por origem: 3 pedidos em 24 horas.
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET criado_em = now() - interval '1 hour'});
  my ($n) = $dbh->selectrow_array('SELECT count(*) FROM clean.mural_imagem_pedidos p JOIN clean.mural_imagens i ON i.id = p.imagem_id WHERE i.cod_inep = ?', {}, $A);
  for (1 .. 3 - $n) {
    $pedir->(motivo => 'Outro pedido de retirada da imagem.')->status_is(302);
    $t->post_ok("/api/gestor/$A/mural/imagens/$capa_id/repor", $HA)->status_is(200);
  }
  $pedir->(motivo => 'O quarto pedido no mesmo dia.')->status_is(302)->header_like(Location => qr/retirada=limite/);
  $dbh->do(q{DELETE FROM clean.mural_imagem_pedidos WHERE imagem_id = ?}, {}, $capa_id);
};

subtest 'a rede retira e repõe' => sub {
  my $corpo = $rede->(cod_inep => $A, motivo => 'Foto de inauguração com o prefeito.');
  $t->post_ok("/api/rede/mural/imagens/$capa_id/retirar", $HA, json => $corpo)->status_is(403);
  $t->post_ok("/api/rede/mural/imagens/$capa_id/retirar", $HR, json => $rede->(cod_inep => $A, motivo => 'curto'))->status_is(400);
  $t->post_ok("/api/rede/mural/imagens/$capa_id/retirar", $HR, json => $rede->(cod_inep => $B, motivo => 'Imagem de outra escola.'))
    ->status_is(404, 'a imagem não é desta escola');
  $t->post_ok("/api/rede/mural/imagens/$capa_id/retirar", $HR, json => $corpo)->status_is(200);
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(404);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa/retirada/por', 'rede')
    ->json_is('/capa/retirada/motivo', 'Foto de inauguração com o prefeito.');
  $t->post_ok("/api/gestor/$A/mural/imagens/$capa_id/repor", $HA)->status_is(403)->json_like('/error', qr/só ela pode repor/);
  $t->post_ok("/api/rede/mural/imagens/$capa_id/repor", $HR, json => $rede->(cod_inep => $A))->status_is(200);
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(200);
};

subtest 'fora do ar pela rede: sem capa e sem links' => sub {
  $t->post_ok('/api/rede/mural/suspender', $HR, json => $rede->(cod_inep => $A, motivo => 'Revisão do Mural da escola.'))->status_is(200);
  $t->get_ok("/mural/$A")->status_is(200)->element_exists_not('figure.capa')->element_exists_not('nav.redes')
    ->element_exists_not('meta[property="og:image"]');
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(404);
  $t->post_ok("/mural/$A/imagem/$capa_id/retirada", form => { motivo => 'Pedido com o Mural fora do ar.' })
    ->header_like(Location => qr/retirada=erro/);
  $t->post_ok('/api/rede/mural/retomar', $HR, json => $rede->(cod_inep => $A))->status_is(200);
  $t->get_ok("/mural/$A")->element_exists('figure.capa');
};

subtest 'a escola apaga a capa' => sub {
  my ($cam) = $dbh->selectrow_array('SELECT caminho FROM clean.mural_imagens WHERE id = ?', {}, $capa_id);
  $t->delete_ok("/api/gestor/$A/mural/imagens/$capa_id", $HB)->status_is(403);
  $t->delete_ok("/api/gestor/$A/mural/imagens/$capa_id", $HA)->status_is(200)->json_is('/capa', undef);
  ok !-f "$UPLOAD_DIR/$cam", 'o arquivo apagado';
  $t->get_ok("/mural/$A/imagem/$capa_id")->status_is(404);
  $t->delete_ok("/api/gestor/$A/mural/imagens/$capa_id", $HA)->status_is(404);
};

done_testing;
