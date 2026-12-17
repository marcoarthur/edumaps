# t/04-api/gestor/mural_parceria.t
# #957 (épico #962): parcerias no Mural e a contestação (MP-02, MP-07).
#   * só entidade com CNPJ válido publica; a relação com pessoa física não;
#   * vão o nome, o CNPJ, o assunto, a finalidade, a situação, a vigência e a
#     base legal; com o CNPJ na base das associações, o cadastro e a área;
#     nunca o responsável externo, o e-mail, o telefone, o endereço;
#   * a contestação sem login: validação, isca de robô, limite por origem;
#     o texto fica com o gestor; a página mostra a data, o prazo, a resposta;
#   * a resposta do gestor passa pelo filtro de dados pessoais; 403 de outra
#     escola; sem resposta no prazo, "não respondeu no prazo".
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(encode_json);
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Parceria;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_contestacoes ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_contestacoes')});

my $A     = '60957001';
my $B     = '60957002';
my $CNPJ  = '11222333000181';    # CNPJ de exemplo com os dígitos verificadores certos
my $EMAIL = sprintf 'mural.parc.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.parc.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $ASSOC = $dbh->selectrow_array(q{SELECT to_regclass('clean.associacoes')});

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.relacoes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.relacoes_entidades WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
  $dbh->do(q{DELETE FROM clean.associacoes WHERE cnpj = ? AND versao = 'teste-957'}, {}, $CNPJ) if $ASSOC;
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Parceira', 3, 9995701, 'Vila Parceria', 'ZZ', 1), (2005, ?, 'Outra Parceira', 3, 9995701, 'Vila Parceria', 'ZZ', 1)}, {}, $A, $B);

my $ent = sub ($nome, $ident) {
  $dbh->selectrow_array(q{INSERT INTO clean.relacoes_entidades (cod_inep, tipo, nome, identificador, responsavel_externo, email, telefone, endereco)
                          VALUES (?, 'ONG', ?, ?, 'João da Silva', 'joao@ong.org', '(11) 98765-4321', 'Rua X, 10') RETURNING id},
    {}, $A, $nome, $ident);
};
my $rel = sub ($eid, $assunto) {
  $dbh->selectrow_array(q{INSERT INTO clean.relacoes (cod_inep, entidade_id, assunto, finalidade, status, inicio, prazo, descricao)
                          VALUES (?, ?, ?, 'Leitura', 'em_andamento', '2005-02-01', '2005-12-15', 'Contato com o João') RETURNING id},
    {}, $A, $eid, $assunto);
};
my $r_ong = $rel->($ent->('Instituto Ler Mais', '11.222.333/0001-81'), 'Biblioteca comunitária');
my $r_pf  = $rel->($ent->('Família Souza', '123.456.789-09'), 'Doação de livros');
my $r_inv = $rel->($ent->('Associação Sem DV', '11222333000100'), 'Horta');

if ($ASSOC) {
  $dbh->do(q{INSERT INTO clean.associacoes (cnpj, razao_social, natureza_juridica, cnae_principal, cnaes, areas, edicao, versao)
             VALUES (?, 'INSTITUTO LER MAIS', '399-9', '9493600', '{9493600}', '{cultura,educacao}', '2005-01', 'teste-957')
             ON CONFLICT (cnpj) DO NOTHING}, {}, $CNPJ);
}

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Parc', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);

subtest 'o CNPJ' => sub {
  ok  EduMaps::Model::Mural::Parceria::cnpj_valido('11222333000181'), 'válido';
  ok !EduMaps::Model::Mural::Parceria::cnpj_valido('11222333000100'), 'dígito errado';
  ok !EduMaps::Model::Mural::Parceria::cnpj_valido('11111111111111'), 'repetido';
  ok !EduMaps::Model::Mural::Parceria::cnpj_valido('12345678909'), 'CPF não é CNPJ';
};

subtest 'só entidade com CNPJ válido' => sub {
  $t->get_ok("/api/gestor/$A/mural/parceria/$r_pf", $auth)->status_is(200)->json_is('/previa/pode', 0)
    ->json_like('/previa/motivo', qr/CNPJ/);
  $t->get_ok("/api/gestor/$A/mural/parceria/$r_inv", $auth)->json_is('/previa/pode', 0);
  $t->post_ok("/api/gestor/$A/mural/parceria/$r_pf/publicar", $auth)->status_is(422);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/parceria/total', 1, 'só a com CNPJ válido conta');
};

subtest 'a prévia da parceria' => sub {
  $t->put_ok("/api/gestor/$A/mural/parceria/$r_ong/campos", $authB, json => { base_legal => 'Lei 13.019/2014' })->status_is(403);
  $t->put_ok("/api/gestor/$A/mural/parceria/$r_ong/campos", $auth, json => { base_legal => 'Lei 13.019/2014, termo de colaboração' })
    ->status_is(200)->json_is('/previa/pode', 1);
  my $c = $t->tx->res->json->{previa}{conteudo};
  is [ @{$c}{qw(titulo cnpj assunto finalidade situacao vigencia base_legal)} ],
     [ 'Instituto Ler Mais', '11.222.333/0001-81', 'Biblioteca comunitária', 'Leitura', 'Em andamento',
       '01/02/2005 a 15/12/2005', 'Lei 13.019/2014, termo de colaboração' ];
  if ($ASSOC) {
    like $c->{cadastro}, qr/Ativa na Receita Federal/, 'o cadastro, pela base das associações';
    is $c->{area}, 'cultura, educacao';
  }
  unlike encode_json($c), qr/João|joao@|98765|Rua X/, 'nem responsável externo, nem contato, nem endereço';
};

$t->post_ok("/api/gestor/$A/mural/parceria/$r_ong/publicar", $auth)->status_is(200);
my ($eid) = $dbh->selectrow_array(q{SELECT id FROM clean.mural_entradas WHERE cod_inep = ? AND tipo = 'parceria'}, {}, $A);

subtest 'a contestação, sem login' => sub {
  $t->get_ok("/mural/$A")->status_is(200)->element_exists("form[action='/mural/$A/contestar'] input[name=entrada][value='$eid']")
    ->content_like(qr/CNPJ/);
  $t->get_ok("/api/school/$A/mural?tipo=parceria")->json_is('/entradas/0/contestar', $eid)->json_is('/entradas/0/contestacoes', []);
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'curto' })->status_is(302)
    ->header_like(Location => qr/contestacao=curta/);
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'Spam de robô com bastante texto aqui', site => 'http://x' })
    ->header_like(Location => qr/contestacao=ok/);
  is $dbh->selectrow_array('SELECT count(*) FROM clean.mural_contestacoes WHERE entrada_id = ?', {}, $eid), 0, 'a isca descarta';
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'Essa parceria terminou em agosto, não está em andamento.' })
    ->status_is(302)->header_like(Location => qr/contestacao=ok/);
  $t->get_ok("/mural/$A?contestacao=ok")->text_like('p.msg', qr/Contestação registrada/)
    ->text_like('p.contestacao', qr/tem até .* para responder/)
    ->content_unlike(qr/terminou em agosto/, 'o texto de quem contesta não aparece');
  $t->post_ok("/mural/$B/contestar", form => { entrada => $eid, texto => 'Texto longo o bastante para contar.' })
    ->header_like(Location => qr/contestacao=erro/, 'entrada de outra escola');
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'Segunda contestação com texto suficiente.' });
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'Terceira contestação com texto suficiente.' });
  $t->post_ok("/mural/$A/contestar", form => { entrada => $eid, texto => 'Quarta contestação com texto suficiente.' })
    ->header_like(Location => qr/contestacao=limite/, 'três por origem em 24 horas');
};

subtest 'o gestor responde' => sub {
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contestacoes_pendentes', 3);
  $t->get_ok("/api/gestor/$A/mural/contestacoes", $authB)->status_is(403);
  $t->get_ok("/api/gestor/$A/mural/contestacoes", $auth)->status_is(200)->json_is('/prazo_dias', 15);
  my $l = $t->tx->res->json->{contestacoes};
  my ($c1) = grep { $_->{texto} =~ /agosto/ } @$l;
  ok $c1, 'o gestor lê o texto';
  $t->post_ok("/api/gestor/$A/mural/contestacoes/$c1->{id}/responder", $authB, json => { resposta => 'Resposta qualquer' })->status_is(403);
  $t->post_ok("/api/gestor/$A/mural/contestacoes/$c1->{id}/responder", $auth, json => { resposta => 'Ligue 98765-4321' })->status_is(422);
  $t->post_ok("/api/gestor/$A/mural/contestacoes/$c1->{id}/responder", $auth, json => { resposta => 'O termo foi prorrogado até dezembro.' })->status_is(200);
  $t->get_ok("/mural/$A")->text_like('p.contestacao.respondida', qr/O termo foi prorrogado até dezembro\./);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contestacoes_pendentes', 2);
};

subtest 'sem resposta no prazo' => sub {
  $dbh->do(q{UPDATE clean.mural_contestacoes SET criada_em = now() - interval '16 days' WHERE entrada_id = ? AND resposta IS NULL}, {}, $eid);
  $t->get_ok("/mural/$A")->content_like(qr/A escola não respondeu no prazo/);
  $t->get_ok("/api/school/$A/mural?tipo=parceria")->json_is('/entradas/0/contestacoes/1/estado', 'sem_resposta');
};

done_testing;
