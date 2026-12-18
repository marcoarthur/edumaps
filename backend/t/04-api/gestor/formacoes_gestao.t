# t/04-api/gestor/formacoes_gestao.t
# #993 (rodada PD, PD-06): a trilha curta de formação em gestão. A
# administração cadastra as ofertas nacionais e de UF; a rede, as suas (só
# as escolas dela veem); o gestor vê a rede dele, a UF e as nacionais, nessa
# ordem e pelo nome. Conferência com mais de 6 meses: o aviso.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::FormacoesGestao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.formacoes_gestao ausente') unless $dbh->selectrow_array(q{SELECT to_regclass('clean.formacoes_gestao')});

my ($ANO, $UF, $MUN, $OUT) = (2005, 'AC', 9999301, 9999302);
my %I = (aqui => 60993001, outra => 60993002, privada => 60993003);
my $MARCA = "teste-993-$$";
my %EMAIL = map { ($_ => sprintf 'fg.%s.%d@edumaps.test', $_, $$) } qw(rede outra admin escola vizinha privada);
my $M = 'EduMaps::Model::FormacoesGestao';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.formacoes_gestao WHERE co_municipio = ANY(?) OR url LIKE ?', {}, [ $MUN, $OUT ], "%$MARCA%");
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ values %EMAIL ]);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
  no_municipio, sg_uf, tp_situacao_funcionamento) VALUES (?, ?, ?, ?, ?, 'Vila 993', ?, 1)});
$censo->execute($ANO, $I{aqui}, 'Escola daqui', 3, $MUN, $UF);
$censo->execute($ANO, $I{outra}, 'Escola de outra rede', 3, $OUT, $UF);
$censo->execute($ANO, $I{privada}, 'Escola privada', 4, $MUN, $UF);

my $pm = $t->app->model('Pesquisa');
my $login = sub ($email) { +{ Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $email, senha => 'senha123' })->tx->res->json->{token} } };
my %H;
for my $k (qw(rede outra admin)) {
  my $c = $pm->rede_conta_criar(undef, { nome => "Conta $k", email => $EMAIL{$k}, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $k eq 'outra' ? $OUT : $MUN) unless $k eq 'admin';
}
$dbh->do(q{UPDATE clean.gestores SET access_role = 'admin' WHERE email = ?}, {}, $EMAIL{admin});
$H{$_} = $login->($EMAIL{$_}) for qw(rede outra admin);
for my $k (qw(escola vizinha privada)) {
  my $inep = { escola => $I{aqui}, vizinha => $I{outra}, privada => $I{privada} }->{$k};
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => "Diretora $k", email => $EMAIL{$k}, senha => 'senha123' })->status_is(200);
  $H{$k} = $login->($EMAIL{$k});
}
for my $k (qw(escola vizinha)) {
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL{$k});
  $t->put_ok("/api/rede/contas-escolas/$gid", $H{ $k eq 'escola' ? 'rede' : 'outra' }, json => { situacao => 'confirmada' })->status_is(200);
}

my @t = localtime;
my $HOJE = sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3];
my %base = (ofertante => 'Ministério da Educação', carga_horaria => 80, modalidade => 'online', gratuito => \1,
  fonte => 'Página do curso, conferida à mão', conferido_em => $HOJE);
my $url = sub ($n) { "https://exemplo.gov.br/$MARCA/$n" };

subtest 'o modelo: a validação' => sub {
  my ($d) = $M->validar({ %base, nome => '  Gestão Escolar  ', url => $url->('a'), sg_uf => 'AC' }, $HOJE);
  is $d->{nome}, 'Gestão Escolar', 'o nome sem espaços nas pontas';
  is $d->{sg_uf}, undef, 'sem uf => 1 (a rede), o sg_uf é ignorado';
  ($d) = $M->validar({ %base, nome => 'Gestão Escolar', url => $url->('a'), sg_uf => 'AC' }, $HOJE, uf => 1);
  is $d->{sg_uf}, 'AC', 'a administração dá a UF';
  my @casos = (
    [ { url => 'http://inseguro' }, qr/link oficial/ ],
    [ { carga_horaria => 0 }, qr/carga horária/ ],
    [ { modalidade => 'ead' }, qr/Modalidade/ ],
    [ { conferido_em => '2999-01-01' }, qr/não pode ser futura/ ],
    [ { fonte => '' }, qr/fonte/ ],
    [ { gratuito => undef }, qr/gratuita/ ],
  );
  for my $c (@casos) {
    my (undef, $erro) = $M->validar({ %base, nome => 'Curso', url => $url->('b'), %{ $c->[0] } }, $HOJE);
    like $erro, $c->[1], "recusa: $c->[1]";
  }
  my (undef, $e) = $M->validar({ %base, nome => 'Curso', url => $url->('b'), sg_uf => 'ZZ' }, $HOJE, uf => 1);
  like $e, qr/UF desconhecida/, 'a UF que não existe';
};

subtest 'a administração: as nacionais e as de UF' => sub {
  $t->get_ok('/api/admin/formacoes')->status_is(401);
  $t->post_ok('/api/admin/formacoes', $H{rede}, json => { %base, nome => 'Nacional', url => $url->('n') })->status_is(403, 'a rede não cadastra nacional');
  $t->post_ok('/api/admin/formacoes', $H{admin}, json => { %base, nome => 'Zeta nacional', url => $url->('z') })->status_is(201)
    ->json_is('/formacoes/0/escopo', 'nacional');
  $t->post_ok('/api/admin/formacoes', $H{admin}, json => { %base, nome => 'Alfa nacional', url => $url->('a'), carga_horaria => 180 })->status_is(201);
  $t->post_ok('/api/admin/formacoes', $H{admin}, json => { %base, nome => 'Mentoria da UF', url => $url->('uf'), sg_uf => $UF,
    conferido_em => '2003-01-10', carga_horaria => 40, gratuito => \0, modalidade => 'hibrida' })->status_is(201);
  my $j = $t->get_ok('/api/admin/formacoes', $H{admin})->status_is(200)->tx->res->json;
  my @minhas = grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $j->{formacoes} };
  is [ map { $_->{nome} } @minhas ], [ 'Mentoria da UF', 'Alfa nacional', 'Zeta nacional' ], 'a UF antes do nacional; depois o nome';
  ok scalar(@{ $j->{ufs} }) == 27, 'as 27 UFs para escolher';
  my ($id) = map { $_->{id} } grep { $_->{nome} eq 'Zeta nacional' } @minhas;
  $t->put_ok("/api/admin/formacoes/$id", $H{admin}, json => { %base, nome => 'Zeta nacional', url => $url->('z'), carga_horaria => 120 })
    ->status_is(200);
  is $dbh->selectrow_array('SELECT carga_horaria FROM clean.formacoes_gestao WHERE id = ?', {}, $id), 120, 'a administração edita';
};

my $id_rede;
subtest 'a rede: cadastra e edita só as dela' => sub {
  $t->post_ok('/api/rede/formacoes', $H{rede}, json => { %base, nome => 'Formação da rede', url => $url->('r'), tp_dependencia => 3, co_municipio => $OUT })
    ->status_is(403, 'a rede de outra conta, não');
  $t->post_ok('/api/rede/formacoes', $H{rede}, json => { %base, nome => 'Formação da rede', url => $url->('r'), tp_dependencia => 3, co_municipio => $MUN,
    sg_uf => 'SP' })->status_is(201);
  $id_rede = $t->tx->res->json->{id};
  is $dbh->selectrow_array('SELECT sg_uf FROM clean.formacoes_gestao WHERE id = ?', {}, $id_rede), undef, 'a rede não põe UF';
  my $j = $t->get_ok('/api/rede/formacoes', $H{rede})->status_is(200)->tx->res->json;
  my @minhas = grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $j->{formacoes} };
  is [ map { $_->{escopo} } @minhas ], [ 'rede', 'uf', 'nacional', 'nacional' ], 'a rede vê a sua, a da UF e as nacionais';
  is $j->{redes}[0]{co_municipio}, $MUN, 'as redes da conta, para escolher';
  my ($nac) = map { $_->{id} } grep { $_->{escopo} eq 'nacional' } @minhas;
  $t->put_ok("/api/rede/formacoes/$nac", $H{rede}, json => { %base, nome => 'Tomada', url => $url->('x') })->status_is(404, 'a nacional, não');
  $t->delete_ok("/api/rede/formacoes/$nac", $H{rede})->status_is(404);
  $t->put_ok("/api/rede/formacoes/$id_rede", $H{outra}, json => { %base, nome => 'Tomada', url => $url->('x') })->status_is(404, 'a outra rede, não');
  $t->put_ok("/api/rede/formacoes/$id_rede", $H{rede}, json => { %base, nome => 'Formação da rede (2027)', url => $url->('r') })->status_is(200);
  $t->put_ok("/api/admin/formacoes/$id_rede", $H{admin}, json => { %base, nome => 'Tomada', url => $url->('x') })->status_is(404, 'nem a administração edita a da rede');
  my $j2 = $t->get_ok('/api/rede/formacoes', $H{outra})->status_is(200)->tx->res->json;
  ok !grep({ ($_->{tp_dependencia} // 0) == 3 && ($_->{co_municipio} // 0) == $MUN } @{ $j2->{formacoes} }), 'a outra rede não vê a formação desta';
};

subtest 'o gestor: a rede dele, a UF e as nacionais' => sub {
  $t->get_ok("/api/gestor/$I{aqui}/formacoes")->status_is(401);
  $t->get_ok("/api/gestor/$I{outra}/formacoes", $H{escola})->status_is(403, 'outra escola');
  my $j = $t->get_ok("/api/gestor/$I{aqui}/formacoes", $H{escola})->status_is(200)->tx->res->json;
  like $j->{aviso}, qr/não é ranking nem recomendação/, 'o aviso';
  like $j->{aviso}, qr/a escola é quem declara/, '…sem prometer o que o Censo conta';
  my @minhas = grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $j->{formacoes} };
  is [ map { $_->{nome} } @minhas ], [ 'Formação da rede (2027)', 'Mentoria da UF', 'Alfa nacional', 'Zeta nacional' ], 'a ordem: a rede, a UF, o nacional, o nome';
  my %f = map { ($_->{nome} => $_) } @minhas;
  is $f{'Mentoria da UF'}{antiga}, T(), 'conferida em 2003: o aviso da conferência antiga';
  is $f{'Alfa nacional'}{antiga}, F(), 'conferida hoje: sem aviso';
  is $f{'Alfa nacional'}{oitenta_ou_mais}, T(), '180 h: 80 h ou mais, declaradas';
  is $f{'Mentoria da UF'}{oitenta_ou_mais}, F(), '40 h: não';
  is [ @{ $f{'Mentoria da UF'} }{qw(gratuito modalidade_rotulo)} ], [ F(), 'híbrida' ], 'paga, híbrida';
  ok !grep({ exists $_->{nota} || exists $_->{recomendado} } @minhas), 'sem nota nem recomendado';
  ok !exists $j->{rede_oculta}, 'a conta confirmada vê tudo';

  # #999 (GM-04): o cartão do Censo diz quantas ofertas há.
  my $gc = $t->get_ok("/api/gestor/$I{aqui}/gestao-censo", $H{escola})->status_is(200)->tx->res->json;
  cmp_ok $gc->{formacoes}, '>=', 4, 'o gestao-censo conta as ofertas da escola';

  # #999 (GM-05): sem a conta confirmada, o nacional e a UF; a da rede, não.
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL{escola});
  $t->put_ok("/api/rede/contas-escolas/$gid", $H{rede}, json => { situacao => 'recusada' })->status_is(200);
  my $j3 = $t->get_ok("/api/gestor/$I{aqui}/formacoes", $H{escola})->status_is(200, 'a conta não confirmada abre a trilha')->tx->res->json;
  is [ map { $_->{nome} } grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $j3->{formacoes} } ], [ 'Mentoria da UF', 'Alfa nacional', 'Zeta nacional' ],
    '…com a UF e o nacional, sem a da rede';
  is $j3->{rede_oculta}{situacao}, 'recusada', '…e diz por que a da rede não aparece';
  $t->get_ok("/api/gestor/$I{aqui}/gestao-censo", $H{escola})->status_is(403, 'o Censo da gestão segue pedindo a conta confirmada');
  $t->put_ok("/api/rede/contas-escolas/$gid", $H{rede}, json => { situacao => 'confirmada' })->status_is(200);

  $j = $t->get_ok("/api/gestor/$I{outra}/formacoes", $H{vizinha})->status_is(200)->tx->res->json;
  ok !grep({ $_->{nome} =~ /Formação da rede/ } @{ $j->{formacoes} }), 'a escola de outra rede não vê a formação desta';
  ok grep({ $_->{nome} eq 'Mentoria da UF' } @{ $j->{formacoes} }), '…mas vê a da UF';

  $j = $t->get_ok("/api/gestor/$I{privada}/formacoes", $H{privada})->status_is(200)->tx->res->json;
  is [ map { $_->{escopo} } grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $j->{formacoes} } ], [ 'uf', 'nacional', 'nacional' ],
    'a escola privada: a UF e as nacionais, nenhuma rede pública';
};

# #1003 (GM-06): a rede indica uma oferta nacional ou da UF dela; a escola
# da rede vê "a sua rede indica", a de outra rede não.
subtest 'a rede indica' => sub {
  my %id = map { ($_->{nome} => $_->{id}) } grep { $_->{url} =~ /\Q$MARCA\E/ }
    @{ $t->get_ok('/api/rede/formacoes', $H{rede})->tx->res->json->{formacoes} };
  my ($outra_uf) = $dbh->selectrow_array(q{INSERT INTO clean.formacoes_gestao (nome, ofertante, url, carga_horaria, modalidade, gratuito,
    sg_uf, fonte, conferido_em) VALUES ('Da outra UF', 'Ofertante', ?, 80, 'online', true, 'RR', 'Fonte', '2005-01-01') RETURNING id}, {},
    $url->('rr'));
  my %rede = (tp_dependencia => 3, co_municipio => $MUN);
  my $ind = sub ($id, %o) { $t->put_ok("/api/rede/formacoes/$id/indicacao", $o{h} // $H{rede}, json => { %rede, indica => \1, %{ $o{json} // {} } }) };
  $ind->($id{'Alfa nacional'})->status_is(200);
  $ind->($id{'Mentoria da UF'})->status_is(200);
  $ind->($id{'Mentoria da UF'})->status_is(200, 'indicar de novo não duplica');
  $ind->($id{'Formação da rede (2027)'})->status_is(404, 'a da própria rede, não: ela já é da rede');
  $ind->($outra_uf)->status_is(404, 'a de outra UF, não');
  $ind->($id{'Alfa nacional'}, json => { co_municipio => $OUT })->status_is(403, 'só nas redes da conta');
  $ind->($id{'Alfa nacional'}, json => { co_municipio => 'x' })->status_is(400);
  $t->put_ok("/api/rede/formacoes/$id{'Alfa nacional'}/indicacao", json => { %rede, indica => \1 })->status_is(401);

  my %r = map { ($_->{nome} => $_) } @{ $t->get_ok('/api/rede/formacoes', $H{rede})->status_is(200)->tx->res->json->{formacoes} };
  is [ map { $_->{co_municipio} } @{ $r{'Alfa nacional'}{indicacoes} } ], [ $MUN ], 'a rede vê a própria indicação';
  like $r{'Alfa nacional'}{indicacoes}[0]{indicada_em}, qr/^\d{4}-\d{2}-\d{2}$/, '…com a data';
  is $r{'Zeta nacional'}{indicacoes}, [], 'a não indicada';
  ok !exists $r{'Formação da rede (2027)'}{indicacoes}, 'a da rede não tem indicação';

  my $e = $t->get_ok("/api/gestor/$I{aqui}/formacoes", $H{escola})->status_is(200)->tx->res->json;
  my %f = map { ($_->{nome} => $_) } grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $e->{formacoes} };
  like $f{'Alfa nacional'}{indicada_pela_rede}, qr/^\d{4}-\d{2}-\d{2}$/, 'a escola vê "a sua rede indica", com a data';
  ok !exists $f{'Zeta nacional'}{indicada_pela_rede}, 'a não indicada, não';
  is [ map { $_->{nome} } grep { $_->{url} =~ /\Q$MARCA\E/ } @{ $e->{formacoes} } ],
    [ 'Formação da rede (2027)', 'Mentoria da UF', 'Alfa nacional', 'Zeta nacional' ], 'a ordem não muda';
  my $v = $t->get_ok("/api/gestor/$I{outra}/formacoes", $H{vizinha})->status_is(200)->tx->res->json;
  ok !grep({ exists $_->{indicada_pela_rede} } @{ $v->{formacoes} }), 'a escola de outra rede não vê a indicação desta';

  $ind->($id{'Mentoria da UF'}, json => { indica => \0 })->status_is(200);
  ok !$dbh->selectrow_array('SELECT 1 FROM clean.formacoes_gestao_indicacoes WHERE formacao_id = ?', {}, $id{'Mentoria da UF'}),
    'deixar de indicar';
  $dbh->do('DELETE FROM clean.formacoes_gestao WHERE id = ?', {}, $outra_uf);
};

subtest 'remover' => sub {
  $t->delete_ok("/api/rede/formacoes/$id_rede", $H{outra})->status_is(404);
  $t->delete_ok("/api/rede/formacoes/$id_rede", $H{rede})->status_is(200);
  ok !$dbh->selectrow_array('SELECT 1 FROM clean.formacoes_gestao WHERE id = ?', {}, $id_rede), 'a rede remove a dela';
  my ($nac) = $dbh->selectrow_array('SELECT id FROM clean.formacoes_gestao WHERE url = ?', {}, $url->('a'));
  $t->delete_ok("/api/admin/formacoes/$nac", $H{admin})->status_is(200);
  ok !$dbh->selectrow_array('SELECT 1 FROM clean.formacoes_gestao WHERE id = ?', {}, $nac), 'a administração remove a nacional';
  ok !$dbh->selectrow_array('SELECT 1 FROM clean.formacoes_gestao_indicacoes WHERE formacao_id = ?', {}, $nac), '…e a indicação vai junto (#1003)';
};

done_testing;
