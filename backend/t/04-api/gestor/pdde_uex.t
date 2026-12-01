# t/04-api/gestor/pdde_uex.t
# #714 (épico #712): a UEx da escola — a ligação automática pelo nome, a
# confirmação do gestor (que vale), a auditoria, o repasse por escola
# materializado e a contagem das UEx não ligadas na rede.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::UexEscola;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('analytics.pdde_escola_mes')");
skip_all('analytics.pdde_escola_mes ausente (migration nao aplicada)') unless $has;

my $M = 'EduMaps::Model::UexEscola';

# Município fictício (não há IBGE 99714xx) e escolas de teste com INEP só deste arquivo.
my $IBGE  = '9971401';
my $OUTRO = '9971402';
my $EMEF   = '60714001';   # EMEF PROF JOSE DA SILVA
my $EE     = '60714002';   # EE PROF JOSE DA SILVA
my $RITA1  = '60714003';   # ESCOLA MUNICIPAL SANTA RITA (nome igual ao da 004)
my $RITA2  = '60714004';
my $LONGE  = '60714009';   # outra cidade
my @INEPS = ($EMEF, $EE, $RITA1, $RITA2, $LONGE);

my $U_EMEF = '60714000000101';
my $U_EE   = '60714000000102';
my $U_RITA = '60714000000103';
my $U_SEM  = '60714000000104';
my $U_LONGE = '60714000000199';

my $EMAIL = sprintf 'pdde.uex.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge IN (?, ?)', {}, $IBGE, $OUTRO);
  $dbh->do('DELETE FROM clean.uex_escola_sugestao WHERE codigo_ibge IN (?, ?)', {}, $IBGE, $OUTRO);
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge IN (?, ?)', {}, $IBGE, $OUTRO);
  for my $i (@INEPS) {
    $dbh->do('DELETE FROM clean.uex_escola_confirmacao WHERE codigo_inep = ?', {}, $i);
    $dbh->do('DELETE FROM clean.uex_escola_auditoria WHERE codigo_inep = ?', {}, $i);
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = 2025', {}, $i);
  }
};
$limpar->();
END { return unless $has; $limpar->(); $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL) }

my $escola = sub ($inep, $nome, $dep, $mun) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio)
            VALUES (2025, ?, ?, ?, ?)', {}, $inep, $nome, $dep, $mun);
};
$escola->($EMEF,  'EMEF PROF JOSE DA SILVA',     3, $IBGE);
$escola->($EE,    'EE PROF JOSE DA SILVA',       2, $IBGE);
$escola->($RITA1, 'ESCOLA MUNICIPAL SANTA RITA', 3, $IBGE);
$escola->($RITA2, 'ESCOLA MUNICIPAL SANTA RITA', 3, $IBGE);
$escola->($LONGE, 'EMEF LONGE DAQUI',            3, $OUTRO);

my $repasse = sub ($cnpj, $nome, $mun, $am, $valor) {
  $dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
             VALUES (?, ?, ?, 'ZZ', '0515', ?, ?, 'cnpj')}, {}, $cnpj, $nome, $mun, $am, $valor);
};
$repasse->($U_EMEF, 'APM DA EMEF PROF JOSE DA SILVA',            $IBGE, '202301', 1000);
$repasse->($U_EMEF, 'APM DA EMEF PROF JOSE DA SILVA',            $IBGE, '202302', -100);
$repasse->($U_EE,   'APM EE PROF JOSE DA SILVA',                 $IBGE, '202301', 500);
$repasse->($U_RITA, 'CAIXA ESCOLAR SANTA RITA',                  $IBGE, '202301', 300);
$repasse->($U_SEM,  'CIRCULO DE PAIS E MESTRES PEDACINHO DO CEU', $IBGE, '202301', 50);
$repasse->($U_LONGE, 'APM EMEF LONGE DAQUI',                     $OUTRO, '202301', 10);

my $pdde = sub ($inep) {
  $dbh->selectall_arrayref(q{SELECT ano_mes, cnpj_uex, valor::float8, origem, confianca, versao
                               FROM analytics.pdde_escola_mes WHERE codigo_inep = ? ORDER BY ano_mes, cnpj_uex},
    {}, $inep);
};

subtest 'calcular_municipio: sugestões e o repasse por escola' => sub {
  my $r = $M->calcular_municipio($dbh, $IBGE);
  is($r->{uex}, 4, "quatro UEx no município (a quinta é de outra cidade)");
  is($r->{alta}, 2, 'duas altas (o tipo desempata EE × EMEF)');
  is($r->{baixa}, 1, 'o nome igual em duas escolas é baixa');
  is($r->{sem_candidato}, 1, 'a UEx sem escola');

  is($pdde->($EMEF), [
    ['202301', $U_EMEF, 1000, 'automatica', 'alta', $EduMaps::Model::UexEscola::VERSAO],
    ['202302', $U_EMEF, -100, 'automatica', 'alta', $EduMaps::Model::UexEscola::VERSAO],
  ], 'a EMEF recebe a UEx dela, com o estorno');
  is($pdde->($EE)->[0][2], 500, 'a EE recebe a dela');
  is($pdde->($RITA1), [], 'a baixa não entra');

  my $de_novo = $M->calcular_municipio($dbh, $IBGE);
  is(scalar @{ $pdde->($EMEF) }, 2, 'recalcular não duplica');
};

$t->get_ok("/api/redes/$IBGE/pdde/uex-nao-ligadas")->status_is(200)
  ->json_is('/ligadas' => 2)->json_is('/nao_ligadas' => 2)->json_is('/valor_nao_ligado' => 350)
  ->json_is('/versao' => $EduMaps::Model::UexEscola::VERSAO);

# --- o gestor da escola Santa Rita (a primeira das duas com o mesmo nome) ----
$t->post_ok('/api/gestor/pesquisas/perfil', json => {
  cod_inep => $RITA1, nome => 'Gestor PDDE', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })
  ->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
my $base = "/api/gestor/$RITA1/pdde/uex";

$t->get_ok($base)->status_is(401);
$t->get_ok("/api/gestor/$EMEF/pdde/uex", $auth)->status_is(403);

$t->get_ok($base, $auth)->status_is(200)
  ->json_is('/ligacao' => undef)
  ->json_is('/sem_uex' => 0)
  ->json_is('/sugestao/cnpj_uex' => $U_RITA)
  ->json_is('/sugestao/confianca' => 'baixa')
  ->json_is('/sugestao/total' => 300)
  ->json_is('/tem_pdde' => 1);

$t->get_ok("$base/alternativas?q=santa", $auth)->status_is(200)
  ->json_is('/uex/0/cnpj_uex' => $U_RITA);
$t->get_ok("$base/alternativas?q=60714000000101", $auth)->status_is(200)
  ->json_is('/uex/0/cnpj_uex' => $U_EMEF)->json_is('/uex/0/sugerida_para' => $EMEF);
$t->get_ok("$base/alternativas", $auth)->status_is(200);
is(scalar @{ $t->tx->res->json->{uex} }, 4, 'sem busca: as UEx do município (não as de outra cidade)');

$t->put_ok($base, $auth, json => { cnpj_uex => 'abc' })->status_is(400);
$t->put_ok($base, $auth, json => { cnpj_uex => $U_LONGE })->status_is(422)
  ->json_like('/error' => qr/não recebeu PDDE no município/);

subtest 'confirmar a sugestão: a palavra do gestor entra no repasse' => sub {
  $t->put_ok($base, $auth, json => { cnpj_uex => $U_RITA })->status_is(200)
    ->json_is('/ligacao/cnpj_uex' => $U_RITA)->json_is('/ligacao/origem' => 'gestor')
    ->json_is('/ligacao/confianca' => 'confirmada')->json_is('/auditoria/0/acao' => 'confirmou');
  is([ map { [ @{$_}[0 .. 4] ] } @{ $pdde->($RITA1) } ], [['202301', $U_RITA, 300, 'gestor', 'confirmada']],
    'o repasse vai para a escola confirmada');
  $t->get_ok("/api/redes/$IBGE/pdde/uex-nao-ligadas")->json_is('/nao_ligadas' => 1)->json_is('/ligadas' => 3);
};

subtest 'escolher outra: a UEx confirmada sai da ligação automática de outra escola' => sub {
  $t->put_ok($base, $auth, json => { cnpj_uex => $U_EMEF })->status_is(200)
    ->json_is('/ligacao/cnpj_uex' => $U_EMEF)->json_is('/auditoria/0/acao' => 'escolheu_outra')
    ->json_is('/auditoria/0/cnpj_anterior' => $U_RITA)->json_is('/auditoria/0/cnpj_novo' => $U_EMEF);
  is($pdde->($EMEF), [], 'a EMEF perde a UEx que o gestor confirmou para a outra escola');
  is(scalar @{ $pdde->($RITA1) }, 2, 'que agora vai para a escola confirmada');
};

subtest 'sem UEx: a escola sai e a ligação automática volta' => sub {
  $t->put_ok($base, $auth, json => { sem_uex => \1 })->status_is(200)
    ->json_is('/sem_uex' => 1)->json_is('/ligacao' => undef)
    ->json_is('/auditoria/0/acao' => 'sem_uex')->json_is('/auditoria/0/cnpj_novo' => undef);
  is($pdde->($RITA1), [], 'a escola sem UEx não recebe');
  is(scalar @{ $pdde->($EMEF) }, 2, 'a EMEF volta a receber a UEx dela');
  is(scalar @{ $t->tx->res->json->{auditoria} }, 3, 'o histórico guarda as três alterações');
  my ($gid) = $dbh->selectrow_array('SELECT gestor_id FROM clean.uex_escola_auditoria WHERE codigo_inep = ? LIMIT 1', {}, $RITA1);
  ok($gid, 'a auditoria guarda quem alterou');
};

done_testing;
