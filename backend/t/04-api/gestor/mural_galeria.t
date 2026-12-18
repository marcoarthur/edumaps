# t/04-api/gestor/mural_galeria.t
# #981 (rodada PZ): a galeria de imagens da escola no Mural.
#   * enviar: a declaração, o texto alternativo, o arquivo conferido; até 12;
#   * ligar a uma entrada publicada (ação, meta, parceria, PDDE) e a data da
#     foto; a imagem ligada aparece na entrada; com a entrada fora do ar, sai;
#   * a ordem; editar; apagar;
#   * o pedido de retirada vale para a galeria;
#   * a rede desliga a galeria: sai do ar, nada é apagado, não aceita envio.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Path qw(remove_tree);
use ImagemTeste qw(jpeg_com_gps);
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Plano;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level($ENV{DBG} ? 'error' : 'fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_rede_galeria ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_rede_galeria')});

my $UPLOAD_DIR = "/tmp/edumaps_mural_galeria_test_$$";
$t->app->config->{upload_dir} = $UPLOAD_DIR;

my $A     = '60981001';
my $B     = '60981002';
my $MUN   = 9998101;
my $EA    = sprintf 'mural.gal.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.gal.b.%d@edumaps.test', $$;
my $REDE  = sprintf 'mural.gal.rede.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $M     = 'EduMaps::Model::Mural';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.mural_rede_galeria WHERE co_municipio = ?', {}, $MUN);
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
           VALUES (2005, ?, 'E M E F PREFEITO RAIMUNDO GALERIA', 3, ?, 'Vila Galeria', 'ZZ', 1), (2005, ?, 'Outra Galeria', 3, ?, 'Vila Galeria', 'ZZ', 1)},
  {}, $A, $MUN, $B, $MUN);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Galeria', email => $email, senha => $SENHA })->status_is(200);
  my $tok = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tok" };
};
my $HA = $login->($A, $EA);
my $HB = $login->($B, $EB);

my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Galeria', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tr = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $HR = { Authorization => "Bearer $tr" };

# Uma ação publicada, para ligar a imagem.
my $g = $t->app->model('Gestor');
my $plano = $g->plano_criar($A, undef, { tipo => 'gestao', titulo => 'Plano 2005', situacao => 'vigente', alertas_ativos => 0 });
my $obj   = $g->objetivo_criar($A, undef, $plano->{id}, { titulo => 'Espaços' });
my $acao  = $g->acao_criar($A, undef, $plano->{id}, { objetivo_id => $obj->{id}, descricao => 'Horta do pátio', prazo => '2005-09-30' });
$M->salvar_campos($dbh, $A, 'acao', $acao->{id}, { responsavel_cargo => 'Coordenação pedagógica' });
ok $M->publicar($dbh, $A, 'acao', $acao->{id}, undef)->{ok}, 'ação publicada';
my ($ENT) = $dbh->selectrow_array(q{SELECT id FROM clean.mural_entradas WHERE cod_inep = ? AND tipo = 'acao'}, undef, $A);

my $ALT = 'Canteiros da horta, com as mudas de alface e a cerca de bambu.';
my $enviar = sub ($bytes, %o) {
  $t->post_ok("/api/gestor/" . ($o{inep} // $A) . "/mural/identidade/galeria", $o{h} // $HA, form => {
    imagem => { content => $bytes, filename => 'foto.jpg', 'Content-Type' => 'image/jpeg' },
    texto_alt => $o{alt} // $ALT, declaracao => $o{declaracao} // 1,
    (exists $o{entrada_id} ? (entrada_id => $o{entrada_id}) : ()),
    (exists $o{data_foto} ? (data_foto => $o{data_foto}) : ()) });
};
my $JPG = jpeg_com_gps(800, 600);

subtest 'acesso e o estado inicial' => sub {
  $enviar->($JPG, h => $HB)->status_is(403);
  $t->post_ok("/api/gestor/$A/mural/identidade/galeria")->status_is(401);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->status_is(200)
    ->json_is('/galeria', [])->json_is('/galeria_permitida', 1)->json_is('/limite_galeria', 12)
    ->json_is('/entradas_ligaveis/0/id', $ENT)->json_is('/entradas_ligaveis/0/tipo', 'acao')
    ->json_is('/entradas_ligaveis/0/titulo', 'Horta do pátio', 'com o acento (decodificado)')->json_like('/aviso_pdde', qr/marca/);
};

my ($G1, $G2);
subtest 'enviar' => sub {
  $enviar->($JPG, declaracao => 0)->status_is(400)->json_like('/error', qr/declaração/);
  $enviar->($JPG, alt => 'curto')->status_is(400)->json_like('/error', qr/10 a 200/);
  # PE-04 (#986): o cargo de autoridade é recusado no envio; o órgão passa (abaixo, na edição).
  $enviar->($JPG, alt => 'Inauguração da quadra com o prefeito João Silva')->status_is(400)
    ->json_like('/error', qr/Não cite autoridades: é promoção pessoal \(Constituição, art\. 37, § 1º\)/);
  $enviar->('nao e imagem')->status_is(400);
  $enviar->($JPG, entrada_id => 999999999)->status_is(400)->json_like('/error', qr/publicados no Mural/);
  $enviar->($JPG, data_foto => '2999-01-01')->status_is(400)->json_like('/error', qr/futuro/);
  $enviar->($JPG, data_foto => '2005-02-31')->status_is(400)->json_like('/error', qr/inexistente/);
  $enviar->($JPG, entrada_id => $ENT, data_foto => '2005-08-20')->status_is(200)
    ->json_is('/galeria/0/entrada_id', $ENT)->json_is('/galeria/0/data_foto', '2005-08-20')->json_is('/galeria/0/ordem', 1);
  $G1 = $t->tx->res->json->{galeria}[0]{id};
  $enviar->($JPG, alt => 'O pátio coberto, com as mesas do refeitório.')->status_is(200)
    ->json_is('/galeria/1/entrada_id', undef)->json_is('/galeria/1/ordem', 2);
  $G2 = $t->tx->res->json->{galeria}[1]{id};
  my ($cam) = $dbh->selectrow_array(q{SELECT caminho FROM clean.mural_imagens WHERE id = ?}, undef, $G1);
  my $bytes = Mojo::File->new($UPLOAD_DIR, $cam)->slurp;
  unlike $bytes, qr/GPS|Exif/, 'o arquivo publicado não tem o EXIF';
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/capa', undef, 'a galeria não mexe na capa');
};

subtest 'a página pública' => sub {
  $t->get_ok("/mural/$A")->status_is(200)
    ->element_exists('section.galeria-escola')
    ->element_exists("section.galeria-escola figure[data-imagem=\"$G2\"]")
    ->element_exists_not("section.galeria-escola figure[data-imagem=\"$G1\"]", 'a ligada não vai à galeria geral')
    ->element_exists("article figure[data-imagem=\"$G1\"]", 'a ligada aparece na entrada')
    ->text_like("article figure[data-imagem=\"$G1\"] figcaption span.data-foto", qr{foto de 20/08/2005, informada pela escola})
    ->element_exists("article figure[data-imagem=\"$G1\"] figcaption span[aria-hidden=true]", 'a legenda que repete o alt fica fora do leitor de tela (#986)')
    ->text_is("section.galeria-escola p.selo", 'Dado autodeclarado pela gestão da escola', 'o selo na galeria (#986)');
  $t->get_ok("/mural/$A/imagem/$G1")->status_is(200)->content_type_is('image/jpeg');
};

subtest 'ordem e edição' => sub {
  $t->put_ok("/api/gestor/$A/mural/identidade/galeria/ordem", $HA, json => { ids => [$G2] })->status_is(400);
  $t->put_ok("/api/gestor/$A/mural/identidade/galeria/ordem", $HA, json => { ids => [$G2, $G2] })->status_is(400);
  $t->put_ok("/api/gestor/$A/mural/identidade/galeria/ordem", $HA, json => { ids => [$G2, $G1] })->status_is(200)
    ->json_is('/galeria/0/id', $G2)->json_is('/galeria/1/id', $G1);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { entrada_id => $ENT })->status_is(200)
    ->json_is('/galeria/0/entrada_id', $ENT);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { entrada_id => undef, data_foto => '' })->status_is(200)
    ->json_is('/galeria/0/entrada_id', undef)->json_is('/galeria/0/data_foto', undef);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'x' })->status_is(400);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'A vereadora na reforma do pátio' })->status_is(400)
    ->json_like('/error', qr/Não cite autoridades/, 'na edição também (#986)');
  # #998 (GM-01): o nome da própria escola (do Censo) e o de lugar passam; a pessoa não.
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'Fachada da Escola Prefeito Raimundo Galeria, pintada de novo.' })->status_is(200);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'A entrada da escola, na Praça Governador Valadares.' })->status_is(200);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'O prefeito visita a Escola Prefeito Raimundo Galeria.' })->status_is(400)
    ->json_like('/error', qr/Não cite autoridades/, 'a pessoa segue recusada (#998)');
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'Quadra reformada com emenda parlamentar.' })->status_is(400)
    ->json_like('/error', qr/Não cite autoridades/, 'a emenda parlamentar (#998)');
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HA, json => { texto_alt => 'O pátio coberto, ao lado da Secretaria Municipal de Educação.' })->status_is(200);
  $t->put_ok("/api/gestor/$A/mural/imagens/$G2", $HB, json => { texto_alt => $ALT })->status_is(403);
};

subtest 'a entrada sai do ar: a imagem ligada sai também' => sub {
  ok $M->despublicar($dbh, $A, 'acao', $acao->{id}, undef)->{ok}, 'ação despublicada';
  $t->get_ok("/mural/$A/imagem/$G1")->status_is(404);
  $t->get_ok("/mural/$A")->element_exists_not("figure[data-imagem=\"$G1\"]");
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/entradas_ligaveis', []);
  ok $M->publicar($dbh, $A, 'acao', $acao->{id}, undef)->{ok}, 'publicada de novo';
  $t->get_ok("/mural/$A/imagem/$G1")->status_is(200);
};

subtest 'o pedido de retirada vale para a galeria' => sub {
  # origem própria: o limite por origem vale em todas as escolas (ver mural_identidade.t)
  $t->post_ok("/mural/$A/imagem/$G2/retirada", { 'X-Real-IP' => '192.0.2.81' }, form => { motivo => 'A foto mostra uma criança de rosto.' })->status_is(302);
  $t->get_ok("/mural/$A/imagem/$G2")->status_is(404);
  $t->get_ok("/api/rede/mural", $HR)->status_is(200)->json_is('/totais/pedidos_retirada', 1);
  $t->post_ok("/api/gestor/$A/mural/imagens/$G2/repor", $HA)->status_is(200);
  $t->get_ok("/mural/$A/imagem/$G2")->status_is(200);
};

subtest 'a rede desliga a galeria' => sub {
  $t->put_ok('/api/rede/mural/galeria', $HR, json => { tp_dependencia => 3, co_municipio => $MUN })->status_is(400);
  $t->put_ok('/api/rede/mural/galeria', $HR, json => { tp_dependencia => 3, co_municipio => $MUN, permitida => \0 })->status_is(200)
    ->json_is('/redes/0/galeria_permitida', 0);
  $t->get_ok("/mural/$A/imagem/$G2")->status_is(404);
  $t->get_ok("/mural/$A")->element_exists_not('section.galeria-escola')->element_exists_not('figure[data-imagem]');
  $enviar->($JPG)->status_is(403)->json_like('/error', qr/não permite a galeria/);
  $t->get_ok("/api/gestor/$A/mural/identidade", $HA)->json_is('/galeria_permitida', 0)->json_is('/galeria/1/id', $G1, 'nada é apagado');
  $t->put_ok('/api/rede/mural/galeria', $HR, json => { tp_dependencia => 3, co_municipio => $MUN, permitida => \1 })->status_is(200);
  $t->get_ok("/mural/$A/imagem/$G2")->status_is(200);
};

subtest 'o limite de 12' => sub {
  $enviar->($JPG, alt => "Imagem número $_ da galeria da escola.")->status_is(200) for 3 .. 12;
  $enviar->($JPG)->status_is(409)->json_like('/error', qr/no máximo 12/);
};

subtest 'apagar' => sub {
  my ($cam) = $dbh->selectrow_array(q{SELECT caminho FROM clean.mural_imagens WHERE id = ?}, undef, $G1);
  $t->delete_ok("/api/gestor/$A/mural/imagens/$G1", $HA)->status_is(200);
  ok !-e "$UPLOAD_DIR/$cam", 'o arquivo foi apagado';
  $t->get_ok("/mural/$A/imagem/$G1")->status_is(404);
};

done_testing;
