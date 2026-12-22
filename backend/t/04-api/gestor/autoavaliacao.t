# t/04-api/gestor/autoavaliacao.t
# #1033 (rodada OP, OP-07): a autoavaliação da escola pelo Indique. A escola
# registra o que o coletivo decidiu (as cores, o porquê, a divergência, o
# problema encaminhado à secretaria) e as prioridades, que viram objetivos do
# plano de gestão. A rede vê o agregado sem nome de escola (com o piso de
# escolas) e os encaminhados. Sem nota, sem média, sem ordem de escolas.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::Autoavaliacao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.autoavaliacoes ausente (migrations não aplicadas)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.autoavaliacoes') IS NOT NULL});

my $M     = 'EduMaps::Model::Autoavaliacao';
my $MUN   = 9910331;
my $OUT   = 9910332;
my @REDE_I = map { "6010330$_" } 1 .. 6;   # 1..5 confirmadas, 6 não confirmada
my $C     = '60103307';                    # outra rede
my ($A)   = @REDE_I;
my @I     = (@REDE_I, $C);
my $P     = sprintf '%04d', $$ % 10000;
my %EMAIL = map { ($_ => "aa.$_.$P\@edumaps.test") } @I;
my $REDE  = "aa.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.autoavaliacoes WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ values(%EMAIL), $REDE ]);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2006, ?, ?, 3, ?, 'Vila 1033', 'ZZ', 1)});
$censo->execute($_, "Escola Indique $_", $MUN) for @REDE_I;
$censo->execute($C, 'Escola de Outra Rede', $OUT);

for my $i (@I) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $i, nome => 'Gestor Indique', email => $EMAIL{$i}, senha => $SENHA })->status_is(200);
}
my $pm = $t->app->model('Pesquisa');
my $cr = $pm->rede_conta_criar(undef, { nome => 'Rede Indique', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($cr->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $cr->{conta}{id}, 3, $MUN);
for my $i (@REDE_I[0 .. 4]) {
  my ($g) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL{$i});
  $pm->rede_conta_escola_decidir($cr->{conta}{id}, $g, 'confirmada');
}
my $tok = sub ($e) { $t->post_ok('/api/gestor/login', json => { email => $e, senha => $SENHA })->tx->res->json->{token} };
my %H = map { ($_ => { Authorization => 'Bearer ' . $tok->($EMAIL{$_}) }) } @I;
my $HR = { Authorization => 'Bearer ' . $tok->($REDE) };
my $ANO = $M->ano_atual($dbh);
my $B = "/api/gestor/$A/autoavaliacao";

subtest 'o catálogo: só a estrutura do caderno, citada' => sub {
  my $c = $M->catalogo;
  is scalar @{ $c->{dimensoes} }, 7, 'sete dimensões';
  my $n = 0; $n += @{ $_->{indicadores} } for @{ $c->{dimensoes} };
  is $n, 32, 'trinta e dois indicadores';
  is $c->{dimensoes}[6]{nome}, 'Ambiente físico escolar', 'a sétima';
  like $c->{fonte}, qr/Ação Educativa.*2013/, 'a citação';
  like $c->{licenca}, qr/autorização/, 'a nota da licença';
  like $c->{link}, qr{^https://}, 'o link do caderno';
};

subtest 'a escola: acesso e ano' => sub {
  $t->get_ok($B)->status_is(401);
  $t->get_ok("/api/gestor/$C/autoavaliacao", $H{$A})->status_is(403);
  $t->get_ok($B, $H{$A})->status_is(200)->json_is('/ano_atual', $ANO)->json_is('/anos', [])
    ->json_is('/catalogo/versao', 'indique-ef-2013');
  $t->get_ok("$B/" . ($ANO + 1), $H{$A})->status_is(400);
  $t->get_ok("$B/" . ($ANO - 11), $H{$A})->status_is(400);
  $t->get_ok("$B/$ANO", $H{$A})->status_is(200)->json_is('/existe', 0)->json_is('/cores', []);
};

my %reg = (
  realizada_em => "$ANO-01-01", coordenacao => 'Conselho Escolar',
  participantes => { professores => 12, familias => 20, estudantes => '15' },
  cores => [
    { dimensao => 1, indicador => 0, cor => 'amarelo', justificativa => 'Alegria sim, conflitos não.' },
    { dimensao => 1, indicador => 2, cor => 'verde' },
    { dimensao => 1, indicador => 5, cor => 'vermelho', divergencia => 1, justificativa => 'Os pais discordaram.',
      encaminhar => 1, problema => 'Falta um mediador de conflitos na escola.' },
    { dimensao => 7, indicador => 1, cor => 'vermelho', encaminhar => 1, problema => 'Os banheiros não bastam.' },
    { dimensao => 2, indicador => 1 },   # vazio: não se grava
  ],
  prioridades => [
    { dimensao => 1, indicador => 5, problema => 'Conflitos no recreio sem mediação' },
    { dimensao => 7, problema => 'Banheiros insuficientes' },
  ],
);

subtest 'a escola registra o que o coletivo decidiu' => sub {
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, cores => [ { dimensao => 8, indicador => 1, cor => 'verde' } ] })
    ->status_is(400)->json_like('/error' => qr/fora do caderno/);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, cores => [ { dimensao => 5, indicador => 4, cor => 'verde' } ] })
    ->status_is(400);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, cores => [ { dimensao => 1, indicador => 1, cor => 'azul' } ] })
    ->status_is(400)->json_like('/error' => qr/verde, amarelo ou vermelho/);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, cores => [ { dimensao => 1, indicador => 1, cor => 'verde', encaminhar => 1 } ] })
    ->status_is(400)->json_like('/error' => qr/escreva o problema/);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, participantes => { professores => -1 } })->status_is(400);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, realizada_em => ($ANO + 1) . '-01-01' })->status_is(400)->json_like('/error' => qr/futuro/);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, prioridades => [ { dimensao => 1, problema => 'x' } ] })->status_is(400);

  $t->put_ok("$B/$ANO", $H{$A}, json => \%reg)->status_is(200)
    ->json_is('/existe', 1)->json_is('/situacao', 'rascunho')->json_is('/coordenacao', 'Conselho Escolar')
    ->json_is('/participantes', { professores => 12, familias => 20, estudantes => 15 })
    ->json_is('/cores/1', { dimensao => 1, indicador => 2, cor => 'verde', divergencia => 0, justificativa => undef, encaminhar => 0, problema => undef })
    ->json_is('/cores/2/divergencia', 1)->json_is('/cores/2/encaminhar', 1)
    ->json_is('/prioridades/0/problema', 'Conflitos no recreio sem mediação')->json_is('/prioridades/1/indicador', undef)
    ->json_is('/prioridades/0/no_plano', undef);
  is scalar @{ $t->tx->res->json->{cores} }, 4, 'a linha vazia não se grava';
  my ($nota) = $dbh->selectrow_array(q{SELECT count(*) FROM information_schema.columns
      WHERE table_schema = 'clean' AND table_name LIKE 'autoavaliac%' AND column_name IN ('nota', 'media', 'pontuacao')});
  is $nota, 0, 'nenhuma nota guardada: o EduMaps não calcula cor';

  $t->get_ok($B, $H{$A})->status_is(200)->json_is('/anos/0/ano', $ANO)->json_is('/anos/0/dimensoes_registradas', 2)
    ->json_is('/anos/0/prioridades', 2)->json_is('/anos/0/no_plano', 0)->json_is('/anos/0/cores/1.5', 'vermelho');
};

subtest 'as prioridades vão ao plano de gestão' => sub {
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => {})->status_is(400)->json_like('/error' => qr/Escolha o plano/);
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => { plano_id => 999999999 })->status_is(404);
  my $pr = $t->get_ok("$B/$ANO", $H{$A})->tx->res->json->{prioridades};
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => { novo => 1, prioridades => [ $pr->[0]{id} ] })->status_is(200)
    ->json_is('/levadas', 1);
  my $plano = $t->tx->res->json->{plano_id};
  my $o = $dbh->selectrow_hashref(q{SELECT o.titulo, o.descricao, g.tipo, g.titulo AS plano, g.situacao
      FROM clean.planos_objetivos o JOIN clean.planos_gestao g ON g.id = o.plano_id WHERE g.id = ?}, {}, $plano);
  is $o->{titulo}, 'Conflitos no recreio sem mediação', 'o problema vira o objetivo';
  like $o->{descricao}, qr/Indique.*Dimensão 1: Ambiente educativo.*Indicador: Disciplina/, 'a origem no objetivo';
  is([ @$o{qw(tipo plano situacao)} ], [ 'acao', "Plano de ação da autoavaliação $ANO", 'rascunho' ], 'um plano de ação novo, em rascunho');
  $t->get_ok("$B/$ANO", $H{$A})->json_is('/prioridades/0/no_plano/plano_id', $plano)
    ->json_is('/prioridades/0/no_plano/plano_titulo', "Plano de ação da autoavaliação $ANO");

  # a levada ao plano não muda de texto nem some ao salvar de novo
  my $det = $t->tx->res->json;
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, prioridades => [
    { id => $det->{prioridades}[1]{id}, dimensao => 7, problema => 'Banheiros insuficientes' },
    { id => $det->{prioridades}[0]{id}, dimensao => 1, problema => 'outro texto' },
  ] })->status_is(200)
    ->json_is('/prioridades/0/problema', 'Banheiros insuficientes')
    ->json_is('/prioridades/1/problema', 'Conflitos no recreio sem mediação')->json_has('/prioridades/1/no_plano');

  # a outra vai ao plano existente; de novo, nada sobra
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => { plano_id => $plano })->status_is(200)->json_is('/levadas', 1);
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => { plano_id => $plano })->status_is(400);
  my ($n) = $dbh->selectrow_array('SELECT count(*) FROM clean.planos_objetivos WHERE plano_id = ?', {}, $plano);
  is $n, 2, 'dois objetivos no plano';
  # o plano de outra escola não serve
  my ($outro) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo) VALUES (?, 'gestao', 'Outro') RETURNING id}, {}, $C);
  $t->put_ok("$B/$ANO", $H{$A}, json => { %reg, prioridades => [ { dimensao => 2, problema => 'Planejamento coletivo' } ] })->status_is(200);
  $t->post_ok("$B/$ANO/levar-ao-plano", $H{$A}, json => { plano_id => $outro })->status_is(404);
};

subtest 'concluir e reabrir' => sub {
  $t->post_ok("$B/" . ($ANO - 1) . '/concluir', $H{$A})->status_is(404);
  $t->post_ok("$B/$ANO/concluir", $H{$A})->status_is(200)->json_is('/situacao', 'concluida')->json_has('/concluida_em');
  $t->put_ok("$B/$ANO", $H{$A}, json => \%reg)->status_is(409)->json_like('/error' => qr/Reabra/);
  $t->post_ok("$B/$ANO/concluir", $H{$A})->status_is(409);
  $t->post_ok("$B/$ANO/reabrir", $H{$A})->status_is(200)->json_is('/situacao', 'rascunho')->json_has('/reaberta_em');
  $t->post_ok("$B/$ANO/concluir", $H{$A})->status_is(200);
  # sem cor nenhuma não conclui
  my $BB = "/api/gestor/$REDE_I[1]/autoavaliacao";
  $t->put_ok("$BB/$ANO", $H{ $REDE_I[1] }, json => { coordenacao => 'Direção' })->status_is(200);
  $t->post_ok("$BB/$ANO/concluir", $H{ $REDE_I[1] })->status_is(400)->json_like('/error' => qr/pelo menos um indicador/);
};

subtest 'a rede: o agregado sem nome de escola, com o piso' => sub {
  $t->get_ok('/api/rede/autoavaliacao')->status_is(401);
  $t->get_ok('/api/rede/autoavaliacao', $H{$A})->status_is(403);
  $t->get_ok("/api/rede/autoavaliacao?ano=" . ($ANO + 1), $HR)->status_is(400);
  $t->get_ok('/api/rede/autoavaliacao', $HR)->status_is(200)
    ->json_is('/ano', $ANO)->json_is('/piso', 5)->json_is('/escolas_rede', 6)->json_is('/escolas_confirmadas', 5)
    ->json_is('/concluidas', 1)->json_is('/em_registro', 1)->json_is('/agregado', undef, 'abaixo do piso, sem agregado');
  my $r = $t->tx->res->json;
  is scalar @{ $r->{encaminhados} }, 2, 'os encaminhados aparecem desde já: a escola decidiu mandar';
  is $r->{encaminhados}[0]{escola}, "Escola Indique $A", 'com o nome da escola que encaminhou';
  is $r->{encaminhados}[0]{problema}, 'Falta um mediador de conflitos na escola.', 'e o problema';

  # mais quatro escolas confirmadas concluem; a não confirmada também, e não conta
  for my $i (@REDE_I[1 .. 5]) {
    my $cor = $i eq $REDE_I[5] ? 'verde' : 'vermelho';
    $t->put_ok("/api/gestor/$i/autoavaliacao/$ANO", $H{$i}, json => { cores => [
      { dimensao => 1, indicador => 0, cor => $cor }, { dimensao => 1, indicador => 5, cor => $cor } ] })->status_is(200);
    $t->post_ok("/api/gestor/$i/autoavaliacao/$ANO/concluir", $H{$i})->status_is(200);
  }
  $t->get_ok('/api/rede/autoavaliacao', $HR)->status_is(200)->json_is('/concluidas', 5)
    ->json_is('/agregado/0/dimensao', 1)
    ->json_is('/agregado/0/cores', { verde => 0, amarelo => 1, vermelho => 4 })
    ->json_is('/agregado/0/indicadores/4/cores', { verde => 0, amarelo => 0, vermelho => 5 })
    ->json_is('/agregado/0/indicadores/1/cores', { verde => 1, amarelo => 0, vermelho => 0 })
    ->json_is('/agregado/6/indicadores/0/cores', { verde => 0, amarelo => 0, vermelho => 1 })
    ->json_is('/anos/0', { ano => $ANO, concluidas => 5 });
  my $ag = Mojo::JSON::encode_json($t->tx->res->json->{agregado});
  unlike $ag, qr/Escola Indique|6010330|nota|media/, 'o agregado não tem nome, INEP, nota nem média';
};

subtest 'o conselho (#1043): só os totais da rede' => sub {
  $t->get_ok('/api/rede/autoavaliacao/conselho')->status_is(401);
  $t->get_ok('/api/rede/autoavaliacao/conselho', $H{$A})->status_is(403);
  $t->get_ok('/api/rede/autoavaliacao/conselho?ano=' . ($ANO + 1), $HR)->status_is(400);
  $t->get_ok('/api/rede/autoavaliacao/conselho', $HR)->status_is(200)->json_is('' => {
    ano => $ANO, escolas_rede => 6, escolas_confirmadas => 5, concluidas => 5, em_registro => 0,
    problemas_encaminhados => 2, escolas_que_encaminharam => 1,
  }, 'os totais, e nada mais');
  unlike $t->tx->res->body, qr/Escola Indique|6010330|mediador|verde|vermelho|amarelo/, 'sem nome, INEP, problema ou cor';
};

subtest 'LGPD: o leitor não lê a autoavaliação' => sub {
  for my $tab (qw(autoavaliacoes autoavaliacao_cores autoavaliacao_prioridades)) {
    my ($pode) = $dbh->selectrow_array(q{SELECT has_table_privilege('edumaps_leitor', ?, 'SELECT')}, {}, "clean.$tab");
    ok !$pode, "sem SELECT em clean.$tab";
  }
};

done_testing;
