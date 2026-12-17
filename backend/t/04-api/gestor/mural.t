# t/04-api/gestor/mural.t
# #953 (épico #962): a base do Mural Público da Escola, com um tipo de teste
# registrado aqui (os tipos reais entram nas #955 a #960).
#   * o filtro de dados pessoais: CPF, e-mail, telefone e as chaves proibidas
#     barram; CNPJ, INEP, valores e datas passam;
#   * prévia, publicar (422 com dado pessoal), despublicar; 403 fora da escola,
#     401 sem login, 404 para tipo sem registro;
#   * o feed público: só o publicado, com o selo, o aviso e o denominador;
#     filtro por tipo e paginação;
#   * a entrada acompanha a origem (a primeira publicação fica); a origem
#     apagada vira histórico (fora do feed, guardada); dado pessoal novo na
#     origem tira a entrada do ar;
#   * a auditoria de quem publicou e despublicou;
#   * o gate: nenhuma entrada publicada no banco tem dado pessoal.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(decode_json);
use EduMaps::Model::Mural;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_entradas ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_entradas')});

my $M     = 'EduMaps::Model::Mural';
my $A     = '60953001';
my $B     = '60953002';
my $EMAIL = sprintf 'mural.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, [ $A, $B ]);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

# As escolas no Censo (ano passado: o ano mais recente do Censo é global, #943).
$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Mural', 3, 9995301, 'Vila Mural', 'ZZ', 1), (2005, ?, 'Outra Mural', 3, 9995301, 'Vila Mural', 'ZZ', 1)}, {}, $A, $B);

# O tipo de teste: a "origem" é um hash em memória, por escola.
my %ORIGEM = (
  $A => { 1 => { titulo => 'Horta da escola', situacao => 'em andamento', responsavel => 'Coordenação pedagógica' },
          2 => { titulo => 'Reforma da quadra', situacao => 'concluída', valor => 'R$ 12.500,00' },
          3 => { titulo => 'Contato da família', email => 'mae@exemplo.com' } },
  $B => { 9 => { titulo => 'Ação da outra escola' } },
);
local %EduMaps::Model::Mural::TIPOS = %EduMaps::Model::Mural::TIPOS;
$M->registrar_tipo('acao',
  rotulo   => 'Ação do plano',
  projetar => sub ($dbh, $inep, $id) { my $o = $ORIGEM{$inep}{$id} or return undef; +{ %$o } },
  total    => sub ($dbh, $inep) { scalar keys %{ $ORIGEM{$inep} // {} } },
);

subtest 'o filtro de dados pessoais' => sub {
  my $p = sub ($v) { [ map { $_->{motivo} } @{ $M->pii_problemas($v) } ] };
  is $p->({ a => '123.456.789-09' }), ['parece um CPF'], 'CPF formatado';
  is $p->({ a => 'cpf 12345678909' }), ['parece um CPF'], 'CPF só com dígitos';
  is $p->({ a => 'fale com joao@escola.org' }), ['parece um e-mail'], 'e-mail';
  is $p->({ a => '(11) 98765-4321' }), ['parece um telefone'], 'telefone';
  is $p->({ x => { telefone => '' } }), ['campo que nunca vai a público'], 'chave proibida, aninhada';
  is $p->({ l => [ { ata_texto => 'x' } ] }), ['campo que nunca vai a público'], 'chave proibida numa lista';
  is $p->({ cnpj => '12.345.678/0001-90', cnpj2 => '12345678000190', inep => '35009604',
            valor => 'R$ 1.234.567,89', data => '2026-12-17', ano => 2026, base_legal => 'Lei 13.019/2014, art. 11' }),
     [], 'CNPJ, INEP, valores, datas e leis passam';
  is $M->pii_problemas({ a => '123.456.789-09' })->[0]{caminho}, 'a', 'diz onde';
};

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Mural', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

subtest 'acesso' => sub {
  $t->get_ok("/api/gestor/$A/mural")->status_is(401);
  $t->get_ok("/api/gestor/$A/mural", $authB)->status_is(403);
  $t->post_ok("/api/gestor/$A/mural/acao/1/publicar", $authB)->status_is(403);
  $t->get_ok("/api/gestor/$A/mural/meta/1", $auth)->status_is(404, 'tipo sem registro');
  $t->get_ok("/api/gestor/$A/mural/acao/9", $auth)->status_is(404, 'origem de outra escola');
};

subtest 'prévia e publicar' => sub {
  $t->get_ok("/api/gestor/$A/mural/acao/1", $auth)->status_is(200)
    ->json_is('/publicado', 0)->json_is('/previa/pode', 1)
    ->json_is('/previa/conteudo/titulo', 'Horta da escola')
    ->json_is('/previa/selo', $EduMaps::Model::Mural::SELO);
  $t->get_ok("/api/gestor/$A/mural/acao/3", $auth)->status_is(200)->json_is('/previa/pode', 0);
  $t->post_ok("/api/gestor/$A/mural/acao/3/publicar", $auth)->status_is(422)
    ->json_has('/previa/problemas/0');
  $t->post_ok("/api/gestor/$A/mural/acao/1/publicar", $auth)->status_is(200)
    ->json_is('/estado', 'publicado')->json_is('/conteudo/titulo', 'Horta da escola');
  $t->post_ok("/api/gestor/$A/mural/acao/2/publicar", $auth)->status_is(200);
  $t->get_ok("/api/gestor/$A/mural/acao/1", $auth)->json_is('/publicado', 1)->json_has('/primeira_publicacao');
  my $aud = $dbh->selectall_arrayref(q{SELECT a.acao, a.gestor_id FROM clean.mural_auditoria a JOIN clean.mural_entradas e ON e.id = a.entrada_id
                                        WHERE e.cod_inep = ? ORDER BY a.id}, {}, $A);
  is $aud, [ [ 'publicou', $gid ], [ 'publicou', $gid ] ], 'auditoria com quem publicou';
};

subtest 'o contador do gestor' => sub {
  $t->get_ok("/api/gestor/$A/mural", $auth)->status_is(200)
    ->json_is('/contador/publicados', 2)->json_is('/contador/publicaveis', 3)
    ->json_is('/contador/nao_publicados', 1)
    ->json_is('/contador/por_tipo/acao/total', 3);
};

subtest 'o feed público' => sub {
  $t->get_ok("/api/school/$A/mural")->status_is(200)
    ->json_is('/total', 2)->json_is('/selo', $EduMaps::Model::Mural::SELO)
    ->json_is('/aviso', $EduMaps::Model::Mural::AVISO)
    ->json_is('/denominador/acao', { rotulo => 'Ação do plano', publicados => 2, total => 3 })
    ->json_is('/entradas/0/conteudo/titulo', 'Reforma da quadra', 'a mais recente primeiro')
    ->json_hasnt('/entradas/0/id')->json_hasnt('/entradas/0/origem_id');
  $t->get_ok("/api/school/$A/mural?tipo=acao")->json_is('/total', 2);
  $t->get_ok("/api/school/$A/mural?tipo=xyz")->status_is(400);
  {
    local $EduMaps::Model::Mural::POR_PAGINA = 1;
    $t->get_ok("/api/school/$A/mural?pagina=2")->json_is('/pagina', 2)->json_is('/entradas/0/conteudo/titulo', 'Horta da escola');
  }
  $t->get_ok("/api/school/$B/mural")->status_is(200)->json_is('/total', 0)->json_is('/entradas', []);
};

subtest 'a entrada acompanha a origem' => sub {
  my ($pp) = $dbh->selectrow_array(q{SELECT primeira_publicacao FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 1}, {}, $A);
  $ORIGEM{$A}{1}{situacao} = 'concluída';
  $t->get_ok("/api/school/$A/mural")->status_is(200);
  my ($e) = grep { $_->{conteudo}{titulo} eq 'Horta da escola' } @{ $t->tx->res->json->{entradas} };
  is $e->{conteudo}{situacao}, 'concluída', 'a mudança da origem aparece';
  my ($pp2) = $dbh->selectrow_array(q{SELECT primeira_publicacao FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 1}, {}, $A);
  is $pp2, $pp, 'a primeira publicação fica';
};

subtest 'dado pessoal novo na origem tira do ar' => sub {
  $ORIGEM{$A}{2}{obs} = 'ligar 98765-4321';
  $t->get_ok("/api/school/$A/mural")->json_is('/total', 1);
  my ($est) = $dbh->selectrow_array(q{SELECT estado FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 2}, {}, $A);
  is $est, 'despublicado', 'retirada pelo sistema';
  delete $ORIGEM{$A}{2}{obs};
};

subtest 'despublicar' => sub {
  $t->post_ok("/api/gestor/$A/mural/acao/1/despublicar", $auth)->status_is(200)->json_is('/estado', 'despublicado');
  $t->get_ok("/api/school/$A/mural")->json_is('/total', 0);
  ok $ORIGEM{$A}{1}, 'o objeto da gestão não muda';
  $t->post_ok("/api/gestor/$A/mural/acao/1/despublicar", $auth)->status_is(404, 'já fora do ar');
  my ($pp) = $dbh->selectrow_array(q{SELECT primeira_publicacao FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 1}, {}, $A);
  $t->post_ok("/api/gestor/$A/mural/acao/1/publicar", $auth)->status_is(200);
  my ($pp2) = $dbh->selectrow_array(q{SELECT primeira_publicacao FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 1}, {}, $A);
  is $pp2, $pp, 'republicar mantém a primeira publicação';
  my $aud = $dbh->selectcol_arrayref(q{SELECT a.acao FROM clean.mural_auditoria a JOIN clean.mural_entradas e ON e.id = a.entrada_id
                                        WHERE e.cod_inep = ? AND e.origem_id = 1 ORDER BY a.id}, {}, $A);
  is $aud, [qw(publicou atualizou despublicou publicou)], 'a trilha da entrada';
};

subtest 'a origem apagada vira histórico' => sub {
  delete $ORIGEM{$A}{1};
  $t->get_ok("/api/school/$A/mural")->json_is('/total', 0);
  my ($est, $tit) = $dbh->selectrow_array(q{SELECT estado, conteudo->>'titulo' FROM clean.mural_entradas WHERE cod_inep = ? AND origem_id = 1}, {}, $A);
  is [ $est, $tit ], [ 'historico', 'Horta da escola' ], 'fora do feed, guardada';
  $t->post_ok("/api/gestor/$A/mural/acao/1/publicar", $auth)->status_is(404, 'sem origem não republica');
};

subtest 'o gate: nada publicado tem dado pessoal' => sub {
  my $rows = $dbh->selectall_arrayref(q{SELECT id, conteudo::text FROM clean.mural_entradas WHERE estado = 'publicado'});
  my @ruins = grep { @{ $M->pii_problemas(decode_json($_->[1])) } } @$rows;
  is scalar(@ruins), 0, 'nenhuma entrada publicada com dado pessoal (' . scalar(@$rows) . ' conferidas)';
};

done_testing;
