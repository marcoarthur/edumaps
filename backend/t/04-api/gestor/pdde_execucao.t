# t/04-api/gestor/pdde_execucao.t
# #716 (épico #712): recebido × planejado × executado por fonte e o saldo do
# PDDE parado — na escola, no resumo diário dos alertas (#373) e na rede.
#
#   A: repasses em 03/2024 e 09/2024; execução PDDE em 05/2024 -> o de 09/2024
#      está parado (sem execução depois dele, há mais de 120 dias);
#   B: repasse em 03/2024 e execução PDDE depois -> não está parado;
#   C: repasse no mês corrente -> ainda não passou do prazo.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use POSIX qw(strftime);
use EduMaps::Model::PddeEscola;
use EduMaps::Task::PlanosAlertas;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('analytics.pdde_escola_mes')")
  && $dbh->selectrow_array("SELECT to_regclass('clean.rede_vinculos')");
skip_all('pdde_escola_mes ou rede ausente (migration nao aplicada)') unless $has;

my $IBGE = 9971601;   # município fictício
my $A = '60716001';
my $B = '60716002';
my $C = '60716003';
my @INEPS = ($A, $B, $C);
my $MES_ATUAL = strftime('%Y%m', localtime);

my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "pdde.exec.$P\@edumaps.test";
my $REDE  = "pdde.exec.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, "$IBGE");
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, [@INEPS]);
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ANY(?)', {}, [@INEPS]);   # #743
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [@INEPS]);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
};
$limpar->();
END { $limpar->() if $has }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, 3, ?, 'Vila PDDE', 'ZZ', 1)});
$censo->execute($A, 'A Escola', $IBGE);
$censo->execute($B, 'B Escola', $IBGE);
$censo->execute($C, 'C Escola', $IBGE);

my $repasse = sub ($inep, $am, $valor) {
  $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
             VALUES (?, ?, ?, ?, 'gestor', 'confirmada', 'uex-escola-v1', ?)}, {}, $inep, $am, "607160000001" . substr($inep, -2), $valor, "$IBGE");
};
$repasse->($A, '202403', 1000);
$repasse->($A, '202409', 500);
$repasse->($B, '202403', 1000);
$repasse->($C, $MES_ATUAL, 700);

my $plano = sub ($inep) {
  my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao, alertas_ativos)
    VALUES (?, 'acao', ?, 'vigente', true) RETURNING id}, {}, $inep, "Plano $inep");
  my ($obj) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'Obj', 1) RETURNING id}, {}, $id);
  return $obj;
};
my $acao = sub ($obj, $previsto, $fonte, $executado, $executado_em, $situacao = 'em_andamento') {
  $dbh->do(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, situacao, prazo, custo_previsto, fonte_recurso, custo_executado, executado_em)
    VALUES (?, 'Ação', ?, '2024-06-30', ?, ?, ?, ?)}, {}, $obj, $situacao, $previsto, $fonte, $executado, $executado_em);
};
my $oa = $plano->($A);
$acao->($oa, 800, 'pdde', 300, '2024-05-10');
$acao->($oa, 200, 'fundeb', undef, undef);
$acao->($oa, undef, 'proprio', undef, undef);
$acao->($oa, 999, 'pdde', 999, '2024-12-01', 'cancelada');   # cancelada não conta
my $ob = $plano->($B);
$acao->($ob, 1000, 'pdde', 1000, '2024-04-15');

subtest 'saldo_parado: o repasse depois da última execução, acima do prazo' => sub {
  my $sp = EduMaps::Model::PddeEscola->saldo_parado($dbh, [@INEPS], 120);
  is([ sort keys %$sp ], [$A], 'só a escola A');
  is($sp->{$A}{valor}, 500, 'o repasse de 09/2024 (o de 03/2024 teve execução depois)');
  is($sp->{$A}{desde}, '202409', 'desde 09/2024');
  ok($sp->{$A}{dias} > 120, 'há mais de 120 dias');
  my $longe = EduMaps::Model::PddeEscola->saldo_parado($dbh, [@INEPS], 100000);
  is($longe, {}, 'com um prazo enorme, ninguém está parado');
};

subtest '#743: o FNDE em dia no exercício tira o ano do saldo parado' => sub {
  my $pc = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_prestacao (ano, programa, codigo_inep, uf, situacao_uex, suspensao_uex) VALUES (2024, ?, ?, 'ZZ', ?, ?)});
  $pc->execute('PDDE', $A, 'Adimplente', 0);
  is(EduMaps::Model::PddeEscola->saldo_parado($dbh, [@INEPS], 120), {}, 'A adimplente em 2024: o repasse de 2024 não está parado');
  $pc->execute('PDDE QUALIDADE', $A, 'Inadimplente', 0);
  is([ keys %{ EduMaps::Model::PddeEscola->saldo_parado($dbh, [@INEPS], 120) } ], [$A], 'inadimplente em outro programa: o ano volta a contar');
  $dbh->do(q{UPDATE clean.pdde_fnde_prestacao SET situacao_uex = 'Adimplente', suspensao_uex = true WHERE codigo_inep = ? AND programa = 'PDDE QUALIDADE'}, {}, $A);
  is([ keys %{ EduMaps::Model::PddeEscola->saldo_parado($dbh, [@INEPS], 120) } ], [$A], 'adimplente com suspensão: conta');
  my $ctx = EduMaps::Model::PddeEscola->contexto_saldo($dbh, $A);
  ok(${ $ctx->{acompanha_pdde} }, 'A acompanha o PDDE no plano');
  is($ctx->{anos_fnde_em_dia}, [], 'com a suspensão, 2024 não está em dia');
  $dbh->do(q{DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ? AND programa = 'PDDE QUALIDADE'}, {}, $A);
  is(EduMaps::Model::PddeEscola->contexto_saldo($dbh, $A)->{anos_fnde_em_dia}, [2024], 'só o PDDE adimplente: 2024 em dia');
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ?', {}, $A);
};

subtest '#743: sem ação PDDE no plano, não há saldo parado' => sub {
  # C: o repasse fica antigo e o plano só tem ação de outra fonte
  $dbh->do(q{UPDATE analytics.pdde_escola_mes SET ano_mes = '202402' WHERE codigo_inep = ?}, {}, $C);
  my $oc = $plano->($C);
  $acao->($oc, 100, 'fundeb', 100, '2024-01-10');
  is([ keys %{ EduMaps::Model::PddeEscola->saldo_parado($dbh, [$C], 120) } ], [], 'plano sem ação PDDE: não conta');
  ok(!${ EduMaps::Model::PddeEscola->contexto_saldo($dbh, $C)->{acompanha_pdde} }, 'C não acompanha o PDDE');
  $acao->($oc, 50, 'pdde', undef, undef, 'nao_iniciada');
  is([ keys %{ EduMaps::Model::PddeEscola->saldo_parado($dbh, [$C], 120) } ], [$C], 'com uma ação PDDE: o repasse sem execução está parado');
  $dbh->do(q{DELETE FROM clean.planos_gestao WHERE cod_inep = ?}, {}, $C);
  $dbh->do(q{UPDATE analytics.pdde_escola_mes SET ano_mes = ? WHERE codigo_inep = ?}, {}, $MES_ATUAL, $C);
};

subtest '#758: sem ano, o padrão é o último ano com PDDE recebido' => sub {
  # A tem ação PDDE em 2024 e repasse em 2024; uma ação num ano sem repasse
  # não muda o padrão
  $acao->($oa, 100, 'proprio', undef, undef);   # prazo 2024: o exercício do plano
  $dbh->do(q{UPDATE clean.planos_acoes SET prazo = '2099-06-30' WHERE descricao = 'Ação' AND fonte_recurso = 'proprio' AND custo_previsto = 100});
  my $r = EduMaps::Model::PddeEscola->recebido_planejado($dbh, $A);
  is($r->{ano}, 2024, 'o último ano com PDDE recebido, não 2099 (o último do plano)');
  ok((grep { $_ == 2099 } @{ $r->{anos} }), '2099 continua na lista');
  $dbh->do(q{DELETE FROM clean.planos_acoes WHERE fonte_recurso = 'proprio' AND custo_previsto = 100 AND prazo = '2099-06-30'});
};

subtest 'recebido_planejado: por fonte, o executado sem valor não é zero' => sub {
  my $r = EduMaps::Model::PddeEscola->recebido_planejado($dbh, $A, 2024);
  is($r->{anos}, [2024], 'os anos');
  my %f = map { $_->{fonte} => $_ } @{ $r->{fontes} };
  is($f{pdde}{recebido}, 1500, 'PDDE recebido em 2024');
  is($f{pdde}{previsto}, 800, 'previsto (sem a cancelada)');
  is($f{pdde}{executado}, 300, 'executado (sem a cancelada)');
  is($f{pdde}{saldo}, 1200, 'saldo estimado');
  is(${ $f{pdde}{recebido_fonte} }, 1, 'o PDDE tem o recebido conhecido');
  is($f{fundeb}{recebido}, undef, 'o FUNDEB não tem recebido na escola (nunca R$ 0)');
  is(${ $f{fundeb}{recebido_fonte} }, 0, '... e diz que não há fonte');
  is($f{fundeb}{executado}, undef, 'executado sem valor é null');
  is($r->{n_acoes_sem_custo}, 1, 'uma ação sem custo');
  is($r->{n_acoes_sem_executado}, 2, 'duas sem o executado');
};

# --- o gestor da escola A ----------------------------------------------------
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Exec', email => $EMAIL, senha => $SENHA })
  ->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };

$t->get_ok("/api/gestor/$A/pdde/execucao")->status_is(401);
$t->get_ok("/api/gestor/$B/pdde/execucao", $auth)->status_is(403);
$t->get_ok("/api/gestor/$A/pdde/execucao?ano=24", $auth)->status_is(400);
$t->get_ok("/api/gestor/$A/pdde/execucao?ano=2024", $auth)->status_is(200)
  ->json_is('/ano' => 2024)->json_is('/fontes/0/fonte' => 'pdde')->json_is('/fontes/0/saldo' => 1200)
  ->json_is('/saldo_parado/valor' => 500)->json_is('/saldo_parado/desde' => '202409')
  ->json_is('/saldo_parado_dias' => 120)
  ->json_is('/acompanha_pdde' => 1)->json_is('/anos_fnde_em_dia' => []);   # #743
my ($pv) = $dbh->selectrow_array(q{SELECT id FROM clean.planos_gestao WHERE cod_inep = ? ORDER BY id DESC LIMIT 1}, {}, $A);
$t->get_ok("/api/gestor/$A/pdde/execucao?ano=2024", $auth)->json_is('/plano_vigente_id' => $pv, '#759: o plano vigente para registrar');
is(EduMaps::Model::PddeEscola->plano_vigente($dbh, $C), undef, '#759: sem plano vigente: undef');

subtest 'o resumo diário dos alertas ganha o saldo parado' => sub {
  my $res = EduMaps::Model::PddeEscola->anexar_saldo_parado($dbh, [], 120);
  my ($g) = grep { $_->{email} eq $EMAIL } @$res;
  ok($g, 'o gestor da escola A entra no resumo mesmo sem ação vencendo');
  is($g->{saldo_parado}{valor}, 500, 'com o saldo parado');
  ok(length $g->{assinatura}, 'e uma assinatura (sem novidade não reenvia)');
  like(EduMaps::Task::PlanosAlertas::assunto($g), qr/saldo do PDDE sem execução registrada/, 'o assunto');
  my $corpo = EduMaps::Task::PlanosAlertas::corpo($g, 'https://edumaps.test', '2026-12-02');
  like($corpo, qr/R\$ 500,00 do PDDE recebidos sem execução registrada no plano há \d+ dias/, 'o corpo');
  like($corpo, qr{https://edumaps\.test/gestor/dinheiro}, 'o link da página');
};

# --- a rede ------------------------------------------------------------------
my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede PDDE', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $IBGE);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok('/api/rede/pdde/saldo-parado')->status_is(401);
$t->get_ok('/api/rede/pdde/saldo-parado', $auth)->status_is(403);
$t->get_ok('/api/rede/pdde/saldo-parado', $H)->status_is(200)
  ->json_is('/dias' => 120)->json_is('/n_escolas' => 3)
  ->json_is('/escolas/0/cod_inep' => $A)->json_is('/escolas/0/nome' => 'A Escola')->json_is('/escolas/0/valor' => 500);
is(scalar @{ $t->tx->res->json->{escolas} }, 1, 'só a escola com saldo parado');

done_testing;
