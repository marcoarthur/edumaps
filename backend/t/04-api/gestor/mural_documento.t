# t/04-api/gestor/mural_documento.t
# #956 (épico #962): documentos da escola no Mural Público (a versão atual).
#   * sem o tipo do documento não publica; com o tipo, vai o nome, o tipo, a
#     versão atual e a data, sem o arquivo;
#   * o arquivo só vai com a escolha do gestor e a confirmação de que conferiu;
#     o link público serve a versão atual; despublicado ou sem a escolha: 404;
#   * a versão nova atualiza a entrada (o histórico de versões fica privado);
#   * ata não entra como documento; o denominador não conta as atas;
#   * 403 de outra escola.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Path qw(remove_tree);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_documento_publico ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_documento_publico')});

my $UPLOAD_DIR = "/tmp/edumaps_mural_documento_test_$$";
$t->app->config->{upload_dir} = $UPLOAD_DIR;

my $A     = '60956001';
my $B     = '60956002';
my $EMAIL = sprintf 'mural.doc.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.doc.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.escola_documentos WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
  remove_tree($UPLOAD_DIR);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Doc Mural', 3, 9995601, 'Vila Doc', 'ZZ', 1), (2005, ?, 'Outra Doc Mural', 3, 9995601, 'Vila Doc', 'ZZ', 1)}, {}, $A, $B);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Doc', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);

my $subir = sub ($conteudo, $nome, %o) {
  $t->post_ok("/api/gestor/$A/documentos", $auth, form => { arquivo => { content => $conteudo, filename => $nome }, %o })
    ->status_is(201)->tx->res->json->{documento_id};
};
my $doc = $subir->('%PDF-1.4 PPP v1', 'ppp.pdf');
my $ata = $subir->('%PDF-1.4 ata', 'ata-conselho-marco.pdf');
my $U   = "/api/gestor/$A/mural/documento/$doc";

subtest 'sem o tipo não publica' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/tipo do documento/)
    ->json_is('/previa/conteudo/titulo', 'ppp.pdf')->json_is('/previa/conteudo/versao', 1)
    ->json_hasnt('/previa/conteudo/arquivo')->json_has('/previa/campos/tipos/0');
  $t->put_ok("$U/campos", $authB, json => { tipo_documento => 'ppp' })->status_is(403);
  $t->put_ok("$U/campos", $auth, json => { tipo_documento => 'xyz' })->status_is(400);
  $t->put_ok("$U/campos", $auth, json => { tipo_documento => 'ppp', arquivo_publico => \1 })->status_is(400)
    ->json_like('/error', qr/conferiu/);
};

subtest 'com o tipo: os dados, sem o arquivo' => sub {
  $t->put_ok("$U/campos", $auth, json => { tipo_documento => 'ppp', descricao_publica => 'O PPP aprovado pelo conselho.' })
    ->status_is(200)->json_is('/previa/pode', 1)
    ->json_is('/previa/conteudo/tipo_documento', 'Projeto político-pedagógico')
    ->json_is('/previa/conteudo/resumo', 'O PPP aprovado pelo conselho.')
    ->json_hasnt('/previa/conteudo/arquivo');
  $t->post_ok("$U/publicar", $auth)->status_is(200);
  $t->get_ok("/mural/$A")->status_is(200)->content_like(qr/Projeto político-pedagógico/)->element_exists_not('p.arquivo');
  $t->get_ok("/mural/$A/documento/$doc")->status_is(404, 'sem a escolha, o arquivo não é público');
};

subtest 'o arquivo, com a escolha e a confirmação' => sub {
  $t->put_ok("$U/campos", $auth, json => { tipo_documento => 'ppp', descricao_publica => 'O PPP aprovado pelo conselho.',
                                           arquivo_publico => \1, conferi_arquivo => \1 })
    ->status_is(200)->json_is('/previa/conteudo/arquivo/formato', 'PDF')
    ->json_is('/previa/conteudo/arquivo/url', "/mural/$A/documento/$doc");
  $t->get_ok("/mural/$A")->element_exists('p.arquivo a')->text_like('p.arquivo a', qr/PDF/);
  $t->get_ok("/mural/$A/documento/$doc")->status_is(200)->content_is('%PDF-1.4 PPP v1');
};

subtest 'a versão nova: só a atual' => sub {
  $subir->('%PDF-1.4 PPP v2', 'ppp.pdf');
  $t->get_ok("/api/school/$A/mural?tipo=documento")->json_is('/entradas/0/conteudo/versao', 2);
  $t->get_ok("/mural/$A/documento/$doc")->status_is(200)->content_is('%PDF-1.4 PPP v2');
  $t->get_ok("/mural/$A/documento/$doc?versao=1")->content_is('%PDF-1.4 PPP v2', 'a versão antiga não sai pelo Mural');
};

subtest 'despublicado: o arquivo sai junto' => sub {
  $t->post_ok("$U/despublicar", $auth)->status_is(200);
  $t->get_ok("/mural/$A/documento/$doc")->status_is(404);
  $t->get_ok("/mural/$B/documento/$doc")->status_is(404, 'outra escola');
};

subtest 'ata não entra como documento' => sub {
  $t->put_ok("/api/gestor/$A/mural/documento/$ata/campos", $auth, json => { tipo_documento => 'outro' })->status_is(200)
    ->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/reunião/);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/documento/total', 1, 'a ata não conta');
};

done_testing;
