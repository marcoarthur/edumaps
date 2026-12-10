# t/04-api/gestor/diretrizes.t
# #840 (épico #837): o painel "O que as normas dizem" na ação do plano.
# As destinações que a escola recebeu (DN-02), a consulta e a posse, o job
# (com o serviço analítico simulado), a decisão (o motivo obrigatório para
# seguir apesar da vedação, DN-03), a ata da reunião (DN-11) e a última
# consulta na linha da ação do plano.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::Diretrizes::Consulta;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.diretrizes_consultas')");
skip_all('clean.diretrizes_consultas ausente (migration nao aplicada)') unless $has;

my $A     = '60840001';
my $B     = '60840002';
my $EX    = 2096;
my $DEST  = 'TESTE840 / PDDE Basico - 1 Parcela';
my $EMAIL = sprintf 'diretrizes.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $C     = 'EduMaps::Model::Diretrizes::Consulta';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.diretrizes_consultas WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste840-%'});
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ $A, $B ]);
  $dbh->do(q{DELETE FROM minion_jobs WHERE task = 'diretrizes_consultar' AND args->>0 IN
               (SELECT id::text FROM clean.diretrizes_consultas WHERE cod_inep = ANY(?))}, {}, [ $A, $B ]);
};
$limpar->();
END { return unless $has; $limpar->(); $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL) }

$dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade) VALUES (2025, ?, ?), (2025, ?, ?)',
  {}, $A, "Escola $A", $B, "Escola $B");
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_total) VALUES (?, ?, 'ZZ', ?, 'TESTE', 1000)},
  {}, $EX, $A, $DEST);
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_total) VALUES (?, ?, 'ZZ', ?, 'TESTE', 1000)},
  {}, $EX, $B, 'TESTE840 / Outra destinação');
$dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate, n_trechos, manifesto_versao)
           VALUES ('teste840-geral', 'Resolução CD/FNDE', 95, 2096, '2096-01-01', 'FNDE', 'teste', 'https://www.gov.br/fnde/x.pdf', true, 2096, 2096, 2, 'teste')});
my $o = 0;
$dbh->do(q{INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, base) VALUES ('teste840-geral', ?, ?, ?, ?, ?, ?)}, {}, ++$o, @$_)
  for [ 'Art. 4º, III', 'Art. 4º', 'Os recursos destinam-se … III - na aquisição de material de consumo;', 0, 1 ],
      [ 'Art. 4º, § 2º, II', 'Art. 4º', '§ 2º. É vedada a aplicação dos recursos em: … II - gastos com pessoal;', 1, 0 ];

# o serviço analítico simulado: o estado pela palavra da ação
package Fake {
  sub new ($c) { bless {}, $c }
  sub run_normas_embed ($s, $textos, $opts = {}) { return { modelo => 'bge-m3', vetores => [ [ (0.1) x 1024 ] ] } }
  sub run_normas_classificar ($s, $args) {
    my $veda = $args->{acao} =~ /vigia|salário/i;
    my ($cit) = grep { ($_->{vedacao} ? 1 : 0) == ($veda ? 1 : 0) } @{ $args->{candidatos} };
    return { estado => $veda ? 'ha_vedacao' : 'ha_base', citados => [ $cit->{id} ], justificativa => 'ok',
             estado_modelo => $veda ? 'ha_vedacao' : 'ha_base', regra => undef, llm => { provider => 'mock' } };
  }
}
package main;
my $deps = { dbh => $dbh, analytics => Fake->new, config => {}, permite_remoto => 0 };

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Diretrizes', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
my $base = "/api/gestor/$A/diretrizes";

subtest 'as destinações que a escola recebeu (DN-02, DN-06)' => sub {
  $t->get_ok("$base/destinacoes?exercicio=$EX")->status_is(401);
  $t->get_ok("/api/gestor/$B/diretrizes/destinacoes?exercicio=$EX", $auth)->status_is(403);
  $t->get_ok("$base/destinacoes?exercicio=20x6", $auth)->status_is(400);
  my $j = $t->get_ok("$base/destinacoes?exercicio=$EX", $auth)->status_is(200)->tx->res->json;
  is [ map { $_->{destinacao} } @{ $j->{destinacoes} } ], [$DEST], 'só a destinação da escola, não a de outra';
  is $j->{ano_pdde}, $EX, 'o PDDE Info do próprio exercício';
  ok !exists $j->{aviso}, 'sem aviso';
  ok grep({ $_->{id} eq 'teste840-geral' } @{ $j->{destinacoes}[0]{normas} }), 'a norma geral vigente no exercício';
  my $f = $t->get_ok("$base/destinacoes?exercicio=2100", $auth)->status_is(200)->tx->res->json;
  like $f->{aviso}, qr/^O PDDE Info vai até \d{4}: as destinações são as que a escola recebeu em \d{4}\. As normas são as vigentes em 2100\.$/,
    'exercício além do PDDE Info: as do último ano, e a tela diz';
};

my ($c_base, $c_veda);
subtest 'a consulta: só a destinação recebida, a posse e o job' => sub {
  $t->post_ok("$base/consultas", $auth, json => { acao => 'Compra de papel', destinacao => 'TESTE840 / Outra destinação', exercicio => $EX })
    ->status_is(400)->json_like('/error' => qr/não recebeu/);
  $t->post_ok("$base/consultas", $auth, json => { acao => '  ', destinacao => $DEST, exercicio => $EX })->status_is(400);
  $t->post_ok("/api/gestor/$B/diretrizes/consultas", $auth, json => { acao => 'x', destinacao => $DEST, exercicio => $EX })->status_is(403);
  my $j = $t->post_ok("$base/consultas", $auth, json => { acao => 'Compra de papel e material de consumo', destinacao => $DEST, exercicio => $EX })
    ->status_is(202)->json_is('/situacao' => 'pendente')->tx->res->json;
  $c_base = $j->{id};
  ok $dbh->selectrow_array(q{SELECT 1 FROM minion_jobs WHERE task = 'diretrizes_consultar' AND queue = 'analytics' AND args->>0 = ?}, {}, "$c_base"),
    'o job na fila analytics';
  is $C->processar($deps, $c_base), 'pronta', 'o job grava a resposta';
  my $r = $t->get_ok("$base/consultas/$c_base", $auth)->status_is(200)
    ->json_is('/situacao' => 'pronta')->json_is('/estado' => 'ha_base')->tx->res->json;
  is $r->{citados}[0]{dispositivo}, 'Art. 4º, III', 'o trecho citado';
  like $r->{citados}[0]{url_oficial}, qr{^https://www\.gov\.br/}, 'com o link oficial';
  ok !grep({ exists $_->{score} } @{ $r->{citados} }), 'nenhum número de similaridade';
  like $r->{versao}, qr/^diretrizes-v\d+$/, 'a versão do método';

  $c_veda = $t->post_ok("$base/consultas", $auth, json => { acao => 'Pagar o salário do vigia', destinacao => $DEST, exercicio => $EX })
    ->status_is(202)->tx->res->json->{id};
  $C->processar($deps, $c_veda);
  $t->get_ok("$base/consultas/$c_veda", $auth)->json_is('/estado' => 'ha_vedacao');

  # outra escola não vê a consulta (o mesmo 404 da inexistente)
  my $tk2 = do {
    my $e2 = sprintf 'diretrizes.b.%d@edumaps.test', $$;
    $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $B, nome => 'Gestor B', email => $e2, senha => $SENHA });
    my $tk = $t->post_ok('/api/gestor/login', json => { email => $e2, senha => $SENHA })->tx->res->json->{token};
    $tk;
  };
  $t->get_ok("/api/gestor/$B/diretrizes/consultas/$c_base", { Authorization => "Bearer $tk2" })->status_is(404);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, sprintf('diretrizes.b.%d@edumaps.test', $$));
  $t->get_ok("$base/consultas/999999999", $auth)->status_is(404);
};

subtest 'o erro do serviço vira situação erro' => sub {
  my $id = $t->post_ok("$base/consultas", $auth, json => { acao => 'Compra de cola', destinacao => $DEST, exercicio => $EX })->tx->res->json->{id};
  my $quebrado = { %$deps, analytics => do { package Quebrado { sub new { bless {}, shift } sub run_normas_embed { die "fora\n" } sub run_normas_classificar { die "O Ollama não responde\n" } } Quebrado->new } };
  is $C->processar($quebrado, $id), 'erro', 'a situação';
  $t->get_ok("$base/consultas/$id", $auth)->json_is('/situacao' => 'erro')->json_like('/erro' => qr/Ollama/);
  $t->put_ok("$base/consultas/$id/decisao", $auth, json => { decisao => 'confirmada' })->status_is(409);
};

my ($plano, $acao, $reuniao, $reuniao_b);
subtest 'a decisão, a ação e a ata (DN-03, DN-11)' => sub {
  $plano = $t->post_ok("/api/gestor/$A/planos", $auth, json => { tipo => 'acao', titulo => 'Plano 840' })->status_is(201)->tx->res->json->{id};
  my $obj = $t->post_ok("/api/gestor/$A/planos/$plano/objetivos", $auth, json => { titulo => 'Infraestrutura' })->status_is(201)->tx->res->json->{id};
  $acao = $t->post_ok("/api/gestor/$A/planos/$plano/acoes", $auth, json => {
    objetivo_id => $obj, descricao => 'Pagar o salário do vigia', fonte_recurso => 'pdde' })->status_is(201)->tx->res->json->{id};
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  ($reuniao) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status, ata_texto)
    VALUES (?, ?, 'Conselho escolar', now(), 'realizada', 'Decidiu manter.') RETURNING id}, {}, $A, $gid);
  ($reuniao_b) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status)
    VALUES (?, ?, 'De outra escola', now(), 'realizada') RETURNING id}, {}, $B, $gid);

  my $d = "$base/consultas/$c_veda/decisao";
  $t->put_ok($d, $auth, json => { decisao => 'talvez' })->status_is(400);
  $t->put_ok($d, $auth, json => { decisao => 'seguir_apesar', acao_id => $acao })->status_is(400)
    ->json_like('/error' => qr/por que/, 'seguir apesar sem motivo');
  $t->put_ok($d, $auth, json => { decisao => 'seguir_apesar', motivo => 'x' x 301 })->status_is(400);
  $t->put_ok($d, $auth, json => { decisao => 'confirmada', acao_id => 999999999 })->status_is(404);
  $t->put_ok($d, $auth, json => { decisao => 'confirmada', reuniao_id => $reuniao_b })->status_is(404)
    ->json_like('/error' => qr/Reunião/, 'a ata de outra escola');
  $t->put_ok("$base/consultas/$c_base/decisao", $auth, json => { decisao => 'seguir_apesar', motivo => 'x' })->status_is(400)
    ->json_like('/error' => qr/só vale quando a norma veda/);
  # #842: sem decisão, só liga a consulta à ação (a vedação não decidida aparece para a rede)
  $t->put_ok($d, $auth, json => {})->status_is(400)->json_like('/error' => qr/Sem decisão, diga a ação/);
  $t->put_ok($d, $auth, json => { decisao => undef, acao_id => $acao })->status_is(200)
    ->json_is('/acao_id' => $acao)->json_is('/decisao' => undef);
  ok !$dbh->selectrow_array('SELECT decidido_em IS NOT NULL FROM clean.diretrizes_consultas WHERE id = ?', {}, $c_veda),
    'ligar não é decidir';
  $t->put_ok($d, $auth, json => { decisao => 'seguir_apesar', motivo => '  O conselho aprovou com a verba própria.  ',
                                  acao_id => $acao, reuniao_id => $reuniao })->status_is(200)
    ->json_is('/decisao' => 'seguir_apesar')->json_is('/motivo' => 'O conselho aprovou com a verba própria.')
    ->json_is('/acao_id' => $acao)->json_is('/reuniao_id' => $reuniao);
  ok $dbh->selectrow_array('SELECT decidido_em IS NOT NULL AND decidido_por IS NOT NULL FROM clean.diretrizes_consultas WHERE id = ?', {}, $c_veda),
    'quem decidiu e quando';
  $t->put_ok($d, $auth, json => { acao_id => $acao })->status_is(200)->json_is('/decisao' => 'seguir_apesar')
    ->json_is('/motivo' => 'O conselho aprovou com a verba própria.');   # ligar de novo não apaga a decisão
};

subtest 'a última consulta na linha da ação do plano' => sub {
  my $p = $t->get_ok("/api/gestor/$A/planos/$plano", $auth)->status_is(200)->tx->res->json;
  my ($a) = grep { $_->{id} == $acao } map { @{ $_->{acoes} // [] } } @{ $p->{objetivos} };
  is $a->{diretrizes}{estado}, 'ha_vedacao', 'o estado';
  is $a->{diretrizes}{decisao}, 'seguir_apesar', 'a decisão';
  is $a->{diretrizes}{texto_mudou}, Mojo::JSON::false, 'o texto é o consultado';
  my $u = $t->put_ok("/api/gestor/$A/planos/$plano/acoes/$acao", $auth, json => { descricao => 'Pagar o vigia noturno' })
    ->status_is(200)->tx->res->json;
  is $u->{diretrizes}{texto_mudou}, Mojo::JSON::true, 'a descrição mudou: consultar de novo';
};

subtest 'o plano de manutenção: a natureza, a consulta e a ação (parte 2)' => sub {
  my $m = "/api/gestor/$A/manutencao";
  $t->post_ok($m, $auth, json => { descricao => 'Pagar o salário do vigia noturno', natureza => 'obra' })->status_is(400)
    ->json_like('/error' => qr/custeio ou capital/);
  my $nec = $t->post_ok($m, $auth, json => { descricao => 'Pagar o salário do vigia noturno', natureza => 'custeio' })
    ->status_is(201)->json_is('/natureza' => 'custeio')->tx->res->json->{id};
  $t->put_ok("$m/$nec", $auth, json => { fonte_recurso => 'pdde', natureza => 'capital' })->status_is(200)
    ->json_is('/natureza' => 'capital')->json_is('/fonte_recurso' => 'pdde');
  my ($outra) = $dbh->selectrow_array(q{INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria)
    VALUES (?, 'gestor', 'g:840', 'De outra escola', 'essencial') RETURNING id}, {}, $B);

  my $c = $t->post_ok("$base/consultas", $auth, json => { acao => 'Pagar o salário do vigia noturno', destinacao => $DEST, exercicio => $EX })
    ->status_is(202)->tx->res->json->{id};
  $C->processar($deps, $c);
  $t->put_ok("$base/consultas/$c/decisao", $auth, json => { decisao => 'confirmada', necessidade_id => $outra })->status_is(404)
    ->json_like('/error' => qr/Necessidade/, 'a necessidade de outra escola');
  $t->put_ok("$base/consultas/$c/decisao", $auth, json => { decisao => 'seguir_apesar', motivo => 'Verba própria.', necessidade_id => $nec })
    ->status_is(200)->json_is('/necessidade_id' => $nec)->json_is('/acao_id' => undef);

  my $l = $t->get_ok($m, $auth)->status_is(200)->tx->res->json;
  my ($n) = grep { $_->{id} == $nec } @{ $l->{necessidades} };
  is $n->{diretrizes}{estado}, 'ha_vedacao', 'a última consulta na necessidade';
  is $n->{diretrizes}{decisao}, 'seguir_apesar', 'com a decisão';
  is $n->{diretrizes}{texto_mudou}, Mojo::JSON::false, 'o texto é o consultado';

  my $v = $t->post_ok("$m/$nec/acao", $auth, json => { plano_id => $plano })->status_is(201)->tx->res->json;
  is $v->{acao}{natureza}, 'capital', 'a natureza vai para a ação (fonte PDDE)';
  is $dbh->selectrow_array('SELECT acao_id FROM clean.diretrizes_consultas WHERE id = ?', {}, $c), $v->{acao}{id},
    'a consulta passa a valer para a ação';
  my $p = $t->get_ok("/api/gestor/$A/planos/$plano", $auth)->tx->res->json;
  my ($a) = grep { $_->{id} == $v->{acao}{id} } map { @{ $_->{acoes} // [] } } @{ $p->{objetivos} };
  is $a->{diretrizes}{decisao}, 'seguir_apesar', 'a linha da ação no plano mostra a decisão';
};

done_testing;
