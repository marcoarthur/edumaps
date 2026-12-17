# t/04-api/gestor/mural_plano.t
# #955 (épico #962): ações e metas do plano de gestão no Mural Público.
#   * a ação vai com o título, a situação, o prazo, o plano e o objetivo; o
#     responsável só pelo cargo (o nome só com a escolha do gestor); o resumo
#     público; as evidências sem o texto da nota;
#   * nunca vão: o custo, o fornecedor, o documento fiscal;
#   * a meta vai com o indicador, a base, o alvo e a última medição (sem a nota);
#   * plano em rascunho não publica; a ação concluída aparece concluída;
#     o plano arquivado tira a entrada do feed (histórico);
#   * os campos do Mural: validação e 403 de outra escola;
#   * o denominador conta as ações e metas dos planos fora do rascunho.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(encode_json);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_acao_publica ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_acao_publica')});

my $A     = '60955001';
my $B     = '60955002';
my $EMAIL = sprintf 'mural.plano.a.%d@edumaps.test', $$;
my $EB    = sprintf 'mural.plano.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $model = $t->app->model('Gestor');

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Plano Mural', 3, 9995501, 'Vila Plano', 'ZZ', 1), (2005, ?, 'Outra Plano Mural', 3, 9995501, 'Vila Plano', 'ZZ', 1)}, {}, $A, $B);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Plano', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

my $plano = $model->plano_criar($A, $gid, { tipo => 'gestao', titulo => 'Plano 2005', situacao => 'rascunho', alertas_ativos => 0 });
my $pid   = $plano->{id};
my $obj   = $model->objetivo_criar($A, $gid, $pid, { titulo => 'Ler melhor' });
my $meta  = $model->meta_criar($A, $gid, $pid, { objetivo_id => $obj->{id}, descricao => 'Fluência leitora no 2º ano',
                                                unidade => '%', sentido => 'aumentar', linha_base => 40, alvo => 70 });
$model->medicao_criar($A, $gid, $pid, $meta->{id}, { data_ref => '2005-06-30', valor => 52, nota => 'Turma da prof. Ana' });
my $acao  = $model->acao_criar($A, $gid, $pid, { objetivo_id => $obj->{id}, meta_id => $meta->{id},
  descricao => 'Montar o cantinho de leitura', responsavel => 'Maria Souza', prazo => '2005-09-30',
  custo_previsto => 1200, fonte_recurso => 'pdde', custo_executado => 1150, executado_em => '2005-08-10',
  fornecedor_cnpj => '12345678000190', fornecedor_nome => 'Livraria Exemplo', documento_fiscal => 'NF 123' });
$model->evidencia_criar($A, $gid, $pid, { acao_id => $acao->{id}, tipo => 'nota', texto => 'Combinado com a família do João' });
my ($aid, $mid) = ($acao->{id}, $meta->{id});

subtest 'plano em rascunho não publica' => sub {
  $t->get_ok("/api/gestor/$A/mural/acao/$aid", $auth)->status_is(200)
    ->json_is('/previa/pode', 0)->json_like('/previa/motivo', qr/rascunho/);
  $t->post_ok("/api/gestor/$A/mural/acao/$aid/publicar", $auth)->status_is(422);
  $t->get_ok("/api/gestor/$A/mural", $auth)->json_is('/contador/por_tipo/acao/total', 0, 'rascunho não conta');
};

$model->plano_atualizar($A, $gid, $pid, { situacao => 'vigente' });

subtest 'a prévia da ação' => sub {
  $t->get_ok("/api/gestor/$A/mural/acao/$aid", $auth)->status_is(200)->json_is('/previa/pode', 1);
  my $c = $t->tx->res->json->{previa}{conteudo};
  is $c->{titulo}, 'Montar o cantinho de leitura';
  is $c->{situacao}, 'Em andamento', 'a execução registrada pôs a ação em andamento';
  is [ @{$c}{qw(prazo plano objetivo meta)} ], [ '2005-09-30', 'Plano 2005', 'Ler melhor', 'Fluência leitora no 2º ano' ];
  ok !exists $c->{responsavel}, 'sem cargo, o responsável não vai (o nome nunca vai sozinho)';
  is $c->{evidencias}, [ { tipo => 'Registro de acompanhamento' } ], 'a nota vai sem o texto';
  my $json = encode_json($c);
  unlike $json, qr/Maria|1200|1150|Livraria|12345678000190|NF 123|João/, 'nem nome, nem custo, nem fornecedor, nem nota';
  $t->json_is('/previa/campos/responsavel', 'Maria Souza')->json_is('/previa/campos/mostrar_nome', 0);
};

subtest 'os campos do Mural' => sub {
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $authB, json => { responsavel_cargo => 'Coordenação' })->status_is(403);
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth, json => { responsavel_cargo => 'X' })->status_is(400);
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth, json => { mostrar_nome => \1 })->status_is(400)
    ->json_like('/error', qr/cargo/);
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth, json => { resumo_publico => 'x' x 281 })->status_is(400);
  $t->put_ok("/api/gestor/$A/mural/meta/$mid/campos", $auth, json => {})->status_is(404, 'a meta não tem campos próprios');
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth,
    json => { responsavel_cargo => 'Coordenação pedagógica', resumo_publico => 'Um canto com livros para o recreio.' })
    ->status_is(200)->json_is('/previa/conteudo/responsavel', 'Coordenação pedagógica')
    ->json_is('/previa/conteudo/resumo', 'Um canto com livros para o recreio.');
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth,
    json => { responsavel_cargo => 'Coordenação pedagógica', mostrar_nome => \1, resumo_publico => 'Um canto com livros para o recreio.' })
    ->status_is(200)->json_is('/previa/conteudo/responsavel', 'Maria Souza (Coordenação pedagógica)', 'o nome só com a escolha do gestor');
  $t->put_ok("/api/gestor/$A/mural/acao/$aid/campos", $auth,
    json => { responsavel_cargo => 'Coordenação pedagógica', mostrar_nome => \0, resumo_publico => 'Um canto com livros para o recreio.' })
    ->status_is(200)->json_is('/previa/conteudo/responsavel', 'Coordenação pedagógica');
};

subtest 'a meta' => sub {
  $t->get_ok("/api/gestor/$A/mural/meta/$mid", $auth)->status_is(200)->json_is('/previa/pode', 1);
  my $c = $t->tx->res->json->{previa}{conteudo};
  is [ @{$c}{qw(titulo indicador unidade sentido linha_base alvo)} ],
     [ 'Fluência leitora no 2º ano', 'Meta da própria escola', '%', 'Aumentar', 40, 70 ];
  is $c->{ultima_medicao}, { valor => 52, referencia => '2005-06-30', origem => 'medição da escola' };
  unlike encode_json($c), qr/Ana/, 'a nota da medição não vai';
};

subtest 'publicar, o feed e o denominador' => sub {
  $t->post_ok("/api/gestor/$A/mural/acao/$aid/publicar", $auth)->status_is(200);
  $t->post_ok("/api/gestor/$A/mural/meta/$mid/publicar", $auth)->status_is(200);
  $t->get_ok("/api/school/$A/mural")->status_is(200)->json_is('/total', 2)
    ->json_is('/denominador/acao/total', 1)->json_is('/denominador/meta/publicados', 1)
    ->json_is('/entradas/0/rotulo', 'Meta do plano');
  $t->get_ok("/api/school/$A/mural?tipo=acao")->json_is('/total', 1)
    ->json_is('/entradas/0/conteudo/responsavel', 'Coordenação pedagógica');
};

subtest 'a ação concluída aparece concluída' => sub {
  $model->acao_atualizar($A, $gid, $pid, $aid, { situacao => 'concluida' });
  $t->get_ok("/api/school/$A/mural?tipo=acao")->json_is('/entradas/0/conteudo/situacao', 'Concluída')
    ->json_has('/entradas/0/conteudo/concluida_em');
};

subtest 'o plano arquivado sai do feed' => sub {
  $model->plano_arquivar($A, $gid, $pid);
  $t->get_ok("/api/school/$A/mural")->json_is('/total', 0);
  my $est = $dbh->selectcol_arrayref(q{SELECT DISTINCT estado FROM clean.mural_entradas WHERE cod_inep = ?}, {}, $A);
  is $est, ['historico'], 'as duas viraram histórico';
};

done_testing;
