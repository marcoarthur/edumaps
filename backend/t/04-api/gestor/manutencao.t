# t/04-api/gestor/manutencao.t
# #718 (épico #712): o plano de manutenção — a sincronização com o Censo e o
# inventário (idempotente, preserva o que o gestor decidiu), o custo do gestor,
# o descarte com motivo, virar ação do plano e a tabela da rede.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::Manutencao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.manutencao_necessidades')");
skip_all('clean.manutencao_necessidades ausente (migration nao aplicada)') unless $has;

my $MUN = 9971801;
my $A = '60718001';
my $B = '60718002';
my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "manut.$P\@edumaps.test";
my $REDE  = "manut.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.inventario_itens WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.inventario_categorias WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
};
$limpar->();
END { $limpar->() if $has }

# A: sem água potável, esgoto só fossa comum, sem rampas; tem o resto.
my %tem = map { $_ => 1 } qw(in_energia_rede_publica in_lixo_servico_coleta in_banheiro in_cozinha in_banheiro_pne
  in_acessibilidade_corrimao in_acessibilidade_sinal_visual in_biblioteca in_quadra_esportes in_patio_coberto in_area_verde);
my @cols = (qw(in_agua_potavel in_esgoto_rede_publica in_esgoto_fossa_septica in_acessibilidade_rampas), sort keys %tem);
my $censo = sub ($inep, %over) {
  my %v = (map({ $_ => ($tem{$_} ? 1 : 0) } @cols), %over);
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento, '
    . join(', ', @cols) . ') VALUES (2025, ?, ?, 3, ?, \'Vila Manut\', \'ZZ\', 1, ' . join(', ', ('?') x @cols) . ')',
    {}, $inep, "Escola $inep", $MUN, @v{@cols});
};
$censo->($A);
$censo->($B, in_agua_potavel => 1, in_esgoto_rede_publica => 1, in_acessibilidade_rampas => 1);
$dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (2025, ?, 100), (2025, ?, 200)', {}, $A, $B);

my ($cat) = $dbh->selectrow_array(q{INSERT INTO clean.inventario_categorias (cod_inep, tipo, nome) VALUES (?, 'recurso', 'Mobiliário') RETURNING id}, {}, $A);
my ($item) = $dbh->selectrow_array(q{INSERT INTO clean.inventario_itens (cod_inep, categoria_id, nome, conservacao) VALUES (?, ?, 'Bebedouro', 'ruim') RETURNING id}, {}, $A, $cat);

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Manut', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
my $base = "/api/gestor/$A/manutencao";

$t->get_ok($base)->status_is(401);
$t->get_ok("/api/gestor/$B/manutencao", $auth)->status_is(403);

my $l = $t->get_ok($base, $auth)->status_is(200)->tx->res->json;
my %N = map { ("$_->{origem}:$_->{chave}" => $_) } @{ $l->{necessidades} };

subtest 'a sincronização: Censo e inventário' => sub {
  ok($N{'censo:agua_potavel'}, 'sem água potável');
  ok($N{'censo:esgotamento'}, 'fossa comum não basta');
  ok($N{'censo:rampas'}, 'sem rampas');
  ok(!$N{'censo:banheiro'}, 'tem banheiro: não é necessidade');
  is($N{"inventario:item:$item"}{descricao}, 'Reparar ou substituir: Bebedouro (ruim)', 'o bem ruim do inventário');
  is($l->{totais}{abertas_essenciais}, 4, 'quatro essenciais (água, esgoto, rampas, bebedouro)');
  is($l->{totais}{sem_custo}, 4, 'nenhuma com custo: contadas, não somadas como zero');
  is($l->{totais}{custo_informado}, undef, 'nenhum custo informado: nulo, nunca R$ 0');
  my $l2 = $t->get_ok($base, $auth)->tx->res->json;
  is(scalar @{ $l2->{necessidades} }, scalar @{ $l->{necessidades} }, 'sincronizar de novo não duplica');
};

my $agua = $N{'censo:agua_potavel'}{id};
my $rampa = $N{'censo:rampas'}{id};

subtest 'o gestor: custo, fonte, descarte com motivo, a sua necessidade' => sub {
  $t->put_ok("$base/$agua", $auth, json => { custo_estimado => '12.500,00', fonte_recurso => 'pdde' })->status_is(200)
    ->json_is('/custo_estimado' => 12500)->json_is('/fonte_recurso' => 'pdde');
  $t->put_ok("$base/$agua", $auth, json => { custo_estimado => -1 })->status_is(400);
  $t->put_ok("$base/$rampa", $auth, json => { descartar => \1 })->status_is(400)->json_like('/error' => qr/por que não se aplica/);
  $t->put_ok("$base/$rampa", $auth, json => { descartar => \1, motivo_descarte => 'Escola térrea, sem desnível' })->status_is(200)
    ->json_is('/situacao' => 'descartada');
  $t->post_ok($base, $auth, json => { descricao => 'Trocar telhado da quadra', categoria => 'essencial', custo_estimado => 8000 })
    ->status_is(201)->json_is('/origem' => 'gestor');
  my $l3 = $t->get_ok($base, $auth)->tx->res->json;
  my ($ag) = grep { $_->{id} == $agua } @{ $l3->{necessidades} };
  is($ag->{custo_estimado}, 12500, 'a sincronização preserva o custo do gestor');
  my ($rp) = grep { $_->{id} == $rampa } @{ $l3->{necessidades} };
  is($rp->{situacao}, 'descartada', 'e o descarte');
  is($l3->{totais}{custo_informado}, 20500, 'custo informado: 12.500 + 8.000');
};

subtest 'virar ação do plano' => sub {
  my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao) VALUES (?, 'acao', 'Plano 2026', 'vigente') RETURNING id}, {}, $A);
  $t->post_ok("$base/$agua/acao", $auth, json => {})->status_is(400);
  my $r = $t->post_ok("$base/$agua/acao", $auth, json => { plano_id => $pid, prazo => '2026-12-31' })->status_is(201)
    ->json_is('/necessidade/situacao' => 'no_plano')->json_is('/acao/custo_previsto' => 12500)->json_is('/acao/fonte_recurso' => 'pdde')
    ->tx->res->json;
  my $esg = $N{'censo:esgotamento'}{id};
  $t->post_ok("$base/$esg/acao", $auth, json => { plano_id => $pid })->status_is(201);
  my ($n_obj) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.planos_objetivos WHERE plano_id = ? AND titulo = 'Manutenção e infraestrutura'}, {}, $pid);
  is($n_obj, 1, 'o objetivo "Manutenção e infraestrutura" é criado uma vez');
  $t->post_ok("$base/$agua/acao", $auth, json => { plano_id => $pid })->status_is(409);

  $dbh->do(q{UPDATE clean.planos_acoes SET situacao = 'concluida', concluida_em = now() WHERE id = ?}, {}, $r->{acao}{id});
  my $l4 = $t->get_ok($base, $auth)->tx->res->json;
  my ($ag) = grep { $_->{id} == $agua } @{ $l4->{necessidades} };
  is([ @{$ag}{qw(situacao resolvida_por)} ], ['resolvida', 'acao'], 'a ação concluída resolve a necessidade');

  my ($outro) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao) VALUES (?, 'acao', 'Alheio', 'vigente') RETURNING id}, {}, $B);
  my $item_n = $N{"inventario:item:$item"}{id};
  $t->post_ok("$base/$item_n/acao", $auth, json => { plano_id => $outro })->status_is(404, 'plano de outra escola');
};

subtest 'o inventário: conservação e a resolução' => sub {
  $dbh->do(q{UPDATE clean.inventario_itens SET conservacao = 'bom' WHERE id = ?}, {}, $item);
  my $l5 = $t->get_ok($base, $auth)->tx->res->json;
  my ($it) = grep { $_->{origem} eq 'inventario' } @{ $l5->{necessidades} };
  is([ @{$it}{qw(situacao resolvida_por)} ], ['resolvida', 'inventario'], 'o bem consertado resolve');
  $t->put_ok("/api/gestor/$A/inventario/itens/$item", $auth, json => { categoria_id => $cat, nome => 'Bebedouro', conservacao => 'quebrado' })
    ->status_is(400, 'conservação fora da lista');
  $t->put_ok("/api/gestor/$A/inventario/itens/$item", $auth, json => { categoria_id => $cat, nome => 'Bebedouro', conservacao => 'inservivel' })
    ->status_is(200)->json_is('/conservacao' => 'inservivel');
  my $l6 = $t->get_ok($base, $auth)->tx->res->json;
  ($it) = grep { $_->{origem} eq 'inventario' } @{ $l6->{necessidades} };
  is($it->{situacao}, 'aberta', 'voltou a estragar: reabre');
};

subtest 'a rede: necessidade e recurso, sem nota' => sub {
  $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
             VALUES (?, '202604', '60718000000101', 1000, 'fnde', 'fnde', 'uex-escola-v2', ?)}, {}, $A, "$MUN");
  my $pm = $t->app->model('Pesquisa');
  my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Manut', email => $REDE, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
  my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  my $r = $t->get_ok('/api/rede/manutencao?ano=2026', { Authorization => "Bearer $tok" })->status_is(200)->tx->res->json;
  is($r->{escolas}[0]{cod_inep}, $A, 'A primeiro: mais essenciais');
  is($r->{escolas}[0]{repasse_por_aluno}, 10, 'R$ 1.000 / 100 alunos');
  is($r->{escolas}[0]{custo_informado}, 8000, 'o custo informado das abertas (a água foi resolvida)');
  is($r->{escolas}[1]{essenciais}, 0, 'B sem essenciais');
  ok(!exists $r->{escolas}[0]{nota}, 'sem nota composta');
  # #761: só tem saldo quem acompanha o PDDE no plano
  for my $e (@{ $r->{escolas} }) {
    is($e->{saldo_estimado}, undef, "sem ação PDDE no plano, sem saldo ($e->{cod_inep})") unless ${ $e->{acompanha_pdde} };
  }
  $t->get_ok('/api/rede/manutencao', $auth)->status_is(403);
};

done_testing;
