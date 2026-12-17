# t/04-api/gestor/mural_pdde.t
# #960 (épico #962): o demonstrativo do PDDE no Mural, por exercício.
#   * o recebido do FNDE por destinação, com o selo oficial e a fonte;
#   * o gasto autodeclarado (o executado das ações PDDE do plano no exercício);
#   * só o agregado: nunca a descrição das ações, o fornecedor ou a nota fiscal;
#   * sem gasto declarado ou sem repasse, não publica; exercício inválido: 404;
#   * a nota do gestor (filtro de dados pessoais); 403 de outra escola;
#   * a página pública mostra os valores em reais e os dois selos.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(encode_json);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_pdde_publico ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_pdde_publico')});

my $A     = '60960001';
my $B     = '60960002';
my $ANO   = 2005;
my $EMAIL = sprintf 'mural.pdde.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.pdde.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.mural_pdde_publico WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Pdde', 3, 9996001, 'Vila Pdde', 'ZZ', 1), (2005, ?, 'Outra Pdde', 3, 9996001, 'Vila Pdde', 'ZZ', 1)}, {}, $A, $B);

my $rep = sub ($dest, $cust, $cap, $data) {
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_capital, pago_total, data_pagamento)
             VALUES (?, ?, 'ZZ', ?, 'PDDE', ?, ?, ?, ?)}, {}, $ANO, $A, $dest, $cust, $cap, $cust + $cap, $data);
};
$rep->('PDDE / PDDE Basico - 1 Parcela', 1227.5, 1227.5, '2005-05-22');
$rep->('PDDE / PDDE Basico - 2 Parcela', 1000, 250, '2005-09-26');
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_total) VALUES (?, ?, 'ZZ', 'Estorno', 'PDDE', 0)}, {}, $ANO, $A);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Pdde', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my $U = "/api/gestor/$A/mural/pdde/$ANO";

subtest 'o recebido do FNDE, sem gasto declarado' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/executado das ações pagas com o PDDE em 2005/);
  my $c = $t->tx->res->json->{previa}{conteudo};
  is $c->{recebido}{total}, 3705, 'o total pago (o estorno de R$ 0 fica fora)';
  is [ @{ $c->{recebido} }{qw(custeio capital selo)} ], [ 2227.5, 1477.5, 'Dado oficial do FNDE' ];
  is scalar @{ $c->{recebido}{por_destinacao} }, 2;
  is $c->{recebido}{por_destinacao}[0]{pago_em}, '22/05/2005';
  like $c->{recebido}{fonte}{url}, qr/fnde\.gov\.br/;
  ok !exists $c->{gasto}, 'sem gasto';
  $t->get_ok("/api/gestor/$A/mural/pdde/2004", $auth)->status_is(404, 'exercício sem repasse');
  $t->get_ok("/api/gestor/$A/mural/pdde/abc", $auth)->status_is(404);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/pdde/total', 1);
};

# O plano: duas ações PDDE executadas em 2005 e uma de 2006 (fora do exercício).
my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao) VALUES (?, 'acao', 'Plano', 'vigente') RETURNING id}, {}, $A);
my ($obj) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'Obj', 1) RETURNING id}, {}, $pid);
my $acao = sub ($desc, $prazo, $exec, $em) {
  $dbh->do(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, situacao, prazo, custo_previsto, fonte_recurso, custo_executado, executado_em,
                                              documento_fiscal, fornecedor_cnpj, fornecedor_nome)
             VALUES (?, ?, 'em_andamento', ?, ?, 'pdde', ?, ?, 'NF 4567', '12345678000195', 'Loja do Bairro Ltda')}, {}, $obj, $desc, $prazo, $exec, $exec, $em);
};
$acao->('Ventiladores Arno guardados na sala 4', '2005-06-30', 1500, '2005-06-10');
$acao->('Material pedagógico', '2005-10-30', 700.25, '2005-10-02');
$acao->('Tinta', '2006-03-30', 300, '2006-03-01');

subtest 'o gasto declarado, só o agregado' => sub {
  $t->get_ok($U, $auth)->status_is(200)->json_is('/previa/pode', 1)
    ->json_is('/previa/conteudo/gasto/total', 2200.25)->json_is('/previa/conteudo/gasto/n_acoes', 2)
    ->json_is('/previa/conteudo/gasto/selo', 'Dado autodeclarado pela gestão da escola')
    ->json_is('/previa/conteudo/saldo', 1504.75);
  unlike encode_json($t->tx->res->json->{previa}), qr/Ventiladores|Arno|sala 4|Loja do Bairro|NF 4567|12345678000195|Tinta/,
    'nem a descrição, nem o fornecedor, nem a nota fiscal';
};

subtest 'a nota' => sub {
  $t->put_ok("$U/campos", $authB, json => { nota => 'Compramos material para a biblioteca.' })->status_is(403);
  $t->put_ok("$U/campos", $auth, json => { nota => 'curta' })->status_is(400);
  $t->put_ok("$U/campos", $auth, json => { nota => 'Dúvidas: tesouraria@escola.org' })->status_is(200)->json_is('/previa/pode', 0);
  $t->post_ok("$U/publicar", $auth)->status_is(422);
  $t->put_ok("$U/campos", $auth, json => { nota => 'A 2ª parcela chegou em setembro; o saldo vai para a reforma do pátio.' })
    ->status_is(200)->json_is('/previa/pode', 1)->json_like('/previa/conteudo/nota', qr/reforma do pátio/);
};

subtest 'publicar e a página' => sub {
  $t->post_ok("$U/publicar", $auth)->status_is(200);
  $t->get_ok("/mural/$A?tipo=pdde")->status_is(200)->element_count_is('article', 1)
    ->content_like(qr/Recebido do FNDE em 2005: R\$ 3\.705,00/)
    ->content_like(qr/R\$ 1\.227,50/)
    ->content_like(qr/Dado oficial do FNDE/)
    ->content_like(qr/Gasto declarado pela escola: R\$ 2\.200,25/)
    ->content_like(qr/Saldo estimado:<\/strong> R\$ 1\.504,75/)
    ->content_like(qr/reforma do pátio/)
    ->content_unlike(qr/Ventiladores|Loja do Bairro|NF 4567/);
};

done_testing;
