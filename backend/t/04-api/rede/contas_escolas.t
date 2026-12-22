# t/04-api/rede/contas_escolas.t
# #897 (PL-01): numa escola de rede com conta de rede, a conta de gestor criada
# pelo INEP precisa ser confirmada pela rede para ver a faixa do IDEB esperado e
# os apontes do assessor; a rede confirma, recusa ou convida a diretora (a conta
# nasce confirmada, a senha vem pelo link de uso único). Escola fora de rede com
# conta de rede: nada muda.
# #898 (PL-02): quais escolas da rede já entraram (sem conta, a confirmar,
# convidada, confirmada; o último acesso).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.gestor_confirmacoes ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.gestor_confirmacoes') IS NOT NULL});

my $MUN = 9989701;
my $OUT = 9989702;
my %E   = (A => '60897001', B => '60897002', C => '60897003', D => '60897004', F => '60897005', G => '60897006');
my %M   = map { ($_ => sprintf 'contas.%s.%d@edumaps.test', lc $_, $$) } qw(REDE OUTRA A B B2 C D F);

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.assessor_leituras WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ values %M ]);
};
$limpar->();
END { $limpar->() if $dbh }

# A, B, C e D na rede municipal de Vila Contas; F de fora (outro município,
# sem conta de rede); G na outra rede.
my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2007, ?, ?, 3, ?, 'Vila Contas', 'ZZ', 1)});
$censo->execute($E{$_}, "$_ Escola", $_ eq 'F' ? $OUT : $_ eq 'G' ? 9989703 : $MUN) for sort keys %E;   # G: a outra rede

my $pm = $t->app->model('Pesquisa');
my $rede = sub ($email, $mun) {
  my $c = $pm->rede_conta_criar(undef, { nome => "Rede $email", email => $email, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $mun);
  return { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $email, senha => 'senha123' })->tx->res->json->{token} };
};
my $H  = $rede->($M{REDE}, $MUN);
my $HO = $rede->($M{OUTRA}, 9989703);   # outra rede, outro município

# As diretoras se cadastram pelo INEP (sem conferência).
my %G; my %HG;
for my $k (qw(A B C F)) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $E{$k}, nome => "Diretora $k", email => $M{$k}, senha => 'senha123' })->status_is(200);
  my $l = $t->post_ok('/api/gestor/login', json => { email => $M{$k}, senha => 'senha123' })->status_is(200)->tx->res->json;
  $G{$k}  = $l->{gestor}{id};
  $HG{$k} = { Authorization => "Bearer $l->{token}" };
}

subtest '#897: a conta da escola de rede com conta de rede fica a confirmar' => sub {
  $t->get_ok('/api/gestor/me', $HG{A})->status_is(200)
    ->json_is('/confirmacao/exigida', Mojo::JSON::true)->json_is('/confirmacao/situacao', 'a_confirmar')
    ->json_is('/confirmacao/rede', 'Rede municipal · Vila Contas/ZZ');
  $t->get_ok("/api/gestor/$E{A}/assessor", $HG{A})->status_is(403)
    ->json_is('/motivo', 'conta_nao_confirmada')->json_like('/error', qr/ainda não confirmou/);
  $t->get_ok("/api/gestor/$E{A}/ideb-esperado", $HG{A})->status_is(403)->json_is('/motivo', 'conta_nao_confirmada');
  $t->get_ok("/api/gestor/$E{A}/contatos", $HG{A})->status_is(200, 'o resto do painel segue');
};

subtest 'a escola fora de rede com conta de rede: nada muda' => sub {
  $t->get_ok('/api/gestor/me', $HG{F})->json_is('/confirmacao/exigida', Mojo::JSON::false)
    ->json_is('/confirmacao/situacao', 'nao_exigida');
  $t->get_ok("/api/gestor/$E{F}/assessor", $HG{F})->status_is(200);
};

subtest '#898: quais escolas entraram' => sub {
  my $r = $t->get_ok('/api/rede/contas-escolas', $H)->status_is(200)->tx->res->json;
  is $r->{totais}, { escolas => 4, confirmada => 0, a_confirmar => 3, convite_pendente => 0, sem_conta => 1, entraram_7d => 0, convites_vencidos => 0 }, 'os totais';
  my %e = map { ($_->{cod_inep} => $_) } @{ $r->{escolas} };
  ok !$e{ $E{F} }, 'só as escolas da rede';
  is $e{ $E{D} }{situacao}, 'sem_conta', 'D: sem conta';
  my ($c) = @{ $e{ $E{A} }{contas} };
  is [ @$c{qw(nome situacao email)} ], [ 'Diretora A', 'a_confirmar', $M{A} ], 'A: a conta a confirmar, com o e-mail para decidir';
  is $c->{ultimo_acesso_em}, undef, '…sem o último acesso enquanto não confirmada';
  $t->get_ok('/api/rede/contas-escolas')->status_is(401);
};

subtest '#897: a rede confirma e recusa' => sub {
  $t->put_ok("/api/rede/contas-escolas/$G{A}", $H, json => { situacao => 'confirmada' })->status_is(200)->json_is('/situacao', 'confirmada');
  $t->put_ok("/api/rede/contas-escolas/$G{B}", $H, json => { situacao => 'recusada' })->status_is(200);
  $t->put_ok("/api/rede/contas-escolas/$G{C}", $H, json => { situacao => 'talvez' })->status_is(400);
  $t->put_ok("/api/rede/contas-escolas/$G{F}", $H, json => { situacao => 'confirmada' })->status_is(404, 'escola de fora');
  $t->put_ok("/api/rede/contas-escolas/$G{C}", $HO, json => { situacao => 'confirmada' })->status_is(404, 'outra rede');
  $t->get_ok("/api/gestor/$E{A}/assessor", $HG{A})->status_is(200, 'A confirmada vê o assessor');
  $t->get_ok("/api/gestor/$E{B}/assessor", $HG{B})->status_is(403)->json_is('/situacao', 'recusada')
    ->json_like('/error', qr/não reconheceu/);
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.rede_auditoria WHERE gestor_id = ? AND acao = 'escola_conta_confirmada'}, {}, $G{A}), 1,
    'a confirmação fica na auditoria';
  $dbh->do(q{UPDATE clean.gestores SET ultimo_acesso_em = NULL WHERE id = ?}, {}, $G{A});
  $t->get_ok('/api/gestor/me', $HG{A})->status_is(200);
  my $r = $t->get_ok('/api/rede/contas-escolas', $H)->tx->res->json;
  my %e = map { ($_->{cod_inep} => $_) } @{ $r->{escolas} };
  my ($c) = @{ $e{ $E{A} }{contas} };
  ok !exists $c->{email}, 'confirmada: sem o e-mail';
  like $c->{ultimo_acesso_em}, qr/^\d{4}-\d\d-\d\d/, '…com o último acesso (o uso da sessão)';
  is $e{ $E{B} }{situacao}, 'sem_conta', 'a conta recusada não conta';
  is [ @{ $r->{totais} }{qw(confirmada a_confirmar sem_conta entraram_7d)} ], [ 1, 1, 2, 1 ], 'os totais';
};

subtest '#897: a rede convida a diretora' => sub {
  $t->post_ok("/api/rede/escolas/$E{D}/convite", $H, json => { nome => 'Di', email => 'x' })->status_is(400);
  $t->post_ok("/api/rede/escolas/$E{D}/convite", $H, json => { nome => 'Diretora D', email => $M{A} })->status_is(409, 'e-mail já usado');
  $t->post_ok("/api/rede/escolas/$E{F}/convite", $H, json => { nome => 'Diretora F', email => $M{D} })->status_is(404, 'escola de fora');
  my $j = $t->post_ok("/api/rede/escolas/$E{D}/convite", $H, json => { nome => 'Diretora D', email => $M{D}, cargo => 'Diretora' })
    ->status_is(201)->tx->res->json;
  like $j->{convite}{token}, qr/^[A-Za-z0-9_-]{43}$/, 'o link de uso único';
  my $gid = $j->{conta}{id};
  $t->get_ok("/api/rede/convite/$j->{convite}{token}")->status_is(200)->json_is('/tipo', 'escola')
    ->json_is('/escola/nome', 'D Escola')->json_is('/situacao', 'valido');
  my $r = $t->get_ok('/api/rede/contas-escolas', $H)->tx->res->json;
  my ($d) = grep { $_->{cod_inep} == $E{D} } @{ $r->{escolas} };
  is $d->{situacao}, 'convite_pendente', 'D: convidada, link ainda não usado';
  my $novo = $t->post_ok("/api/rede/contas-escolas/$gid/convite", $H)->status_is(201)->tx->res->json;
  $t->get_ok("/api/rede/convite/$j->{convite}{token}")->json_is('/situacao', 'substituido', 'o link novo substitui o antigo');
  $t->post_ok("/api/rede/convite/$novo->{token}", json => { senha => 'senha123' })->status_is(200);
  my $l = $t->post_ok('/api/gestor/login', json => { email => $M{D}, senha => 'senha123' })->status_is(200)->tx->res->json;
  is $l->{gestor}{cod_inep}, 0 + $E{D}, 'a conta é da escola D';
  my $HD = { Authorization => "Bearer $l->{token}" };
  $t->get_ok('/api/gestor/me', $HD)->json_is('/confirmacao/situacao', 'confirmada');
  $t->get_ok("/api/gestor/$E{D}/assessor", $HD)->status_is(200, 'a convidada vê o assessor');
  $t->post_ok("/api/rede/contas-escolas/$gid/convite", $H)->status_is(409, 'senha definida: sem convite');
};

done_testing;
