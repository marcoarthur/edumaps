# t/04-api/gestor/pdde_linha_do_tempo.t
# #715 (épico #712): a linha do tempo dos repasses do PDDE da escola — os
# meses de cada ano, o calendário usual (mediana e p75 da primeira parcela),
# a parcela depois do calendário, a inconstância e o repasse por aluno
# frente às semelhantes.
#
# Anos 2097 e 2098: nenhum outro teste usa, e o calendário é por ano.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::UexEscola;
use EduMaps::Model::PddeEscola;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('analytics.pdde_calendario')");
skip_all('analytics.pdde_calendario ausente (migration nao aplicada)') unless $has;

my $IBGE = '9971501';   # município fictício
my $ALVO    = '60715001';
my $GAMA    = '60715002';
my $DELTA   = '60715003';
my $EPSILON = '60715004';
my $SEM     = '60715005';   # sem UEx ligada
my @INEPS = ($ALVO, $GAMA, $DELTA, $EPSILON, $SEM);
my %CNPJ = ($ALVO => '60715000000101', $GAMA => '60715000000102', $DELTA => '60715000000103', $EPSILON => '60715000000104');

my $EMAIL = sprintf 'pdde.linha.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM clean.uex_escola_sugestao WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM analytics.pdde_calendario WHERE ano IN (2097, 2098)');
  for my $i (@INEPS) {
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ? AND nu_ano_censo = 2025', {}, $i);
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = 2025', {}, $i);
  }
};
$limpar->();
END { return unless $has; $limpar->(); $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL) }

my %NOME = ($ALVO => 'EMEF ALFA BETA', $GAMA => 'EMEF GAMA', $DELTA => 'EMEF DELTA', $EPSILON => 'EMEF EPSILON', $SEM => 'EMEF ZETA');
my %MAT  = ($ALVO => 100, $GAMA => 100, $DELTA => 200, $EPSILON => 50, $SEM => 80);
for my $i (@INEPS) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, tp_situacao_funcionamento)
            VALUES (2025, ?, ?, 3, ?, 1)', {}, $i, $NOME{$i}, $IBGE);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (2025, ?, ?)', {}, $i, $MAT{$i});
}

my $repasse = sub ($inep, $am, $valor) {
  $dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
             VALUES (?, ?, ?, 'ZZ', '0515', ?, ?, 'cnpj')}, {}, $CNPJ{$inep}, "APM $NOME{$inep}", $IBGE, $am, $valor);
};
# Anos 2097 a 2099, acima dos que os outros testes gravam em clean.pdde_uex
# (2093, 2095…): os anos da escola são todos os carregados a partir do
# primeiro dela, e um ano de outro teste no meio mudava a inconstância e o
# por aluno com -j4.
$repasse->($ALVO, '209704', 1000);
$repasse->($ALVO, '209710', 500);
$repasse->($ALVO, '209811', 300);    # 2098: a primeira parcela só em novembro
$repasse->($ALVO, '209812', -50);    # estorno
$repasse->($GAMA,    '209804', 400);
$repasse->($DELTA,   '209804', 1000);
$repasse->($EPSILON, '209801', -10); # mês negativo não é a primeira parcela
$repasse->($EPSILON, '209804', 110);

my $lig = EduMaps::Model::UexEscola->calcular_municipio($dbh, $IBGE);
is($lig->{alta}, 4, 'as quatro UEx ligadas com confiança alta');
EduMaps::Model::PddeEscola->calcular_calendario($dbh);

subtest 'calcular_calendario: mediana e p75 da primeira parcela positiva' => sub {
  my $c = $dbh->selectall_hashref('SELECT ano, mes_mediano, mes_p75, n_uex FROM analytics.pdde_calendario WHERE ano IN (2097, 2098)', 'ano');
  is($c->{2097}{mes_mediano}, 4, '2097: abril');
  is($c->{2098}{n_uex}, 4, '2098: quatro UEx');
  is($c->{2098}{mes_mediano}, 4, '2098: metade até abril (o mês negativo não conta)');
  is($c->{2098}{mes_p75}, 4, '2098: três quartos até abril');
};

$t->post_ok('/api/gestor/pesquisas/perfil', json => {
  cod_inep => $ALVO, nome => 'Gestor Linha', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })
  ->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
my $url = "/api/gestor/$ALVO/pdde/linha-do-tempo";

$t->get_ok($url)->status_is(401);
$t->get_ok("/api/gestor/$GAMA/pdde/linha-do-tempo", $auth)->status_is(403);

my $j = $t->get_ok($url, $auth)->status_is(200)->json_is('/ligada' => 1)->tx->res->json;

subtest 'os anos e os meses' => sub {
  is([ map { $_->{ano} } @{ $j->{anos} } ], [2097, 2098], 'os anos da escola');
  my ($a1, $a2) = @{ $j->{anos} };
  is($a1->{meses}, [0, 0, 0, 1000, 0, 0, 0, 0, 0, 500, 0, 0], '2097 mês a mês');
  is($a1->{total}, 1500, 'total de 2097');
  is($a2->{total}, 250, 'total de 2098, com o estorno');
  is($a2->{meses}[11], -50, 'o estorno aparece no mês');
  is($a1->{primeira_parcela}, 4, 'a primeira parcela de 2097 em abril');
  is($a1->{depois_do_calendario}, F(), '2097: dentro do calendário');
  is($a2->{primeira_parcela}, 11, 'a de 2098 em novembro');
  is($a2->{depois_do_calendario}, T(), '2098: depois do calendário usual');
  like($a2->{frase_calendario}, qr/novembro, depois do calendário usual: metade das UEx do país recebeu até abril/, 'a frase neutra');
};

subtest 'a inconstância' => sub {
  is($j->{inconstancia}{ano_menor}, 2098, 'o menor ano');
  is($j->{inconstancia}{pct_abaixo}, 83, '83% abaixo');
  like($j->{inconstancia}{frase}, qr/Em 2098, a escola recebeu 83% menos do que em 2097/, 'a frase');
};

subtest 'por aluno frente às semelhantes' => sub {
  my $p = $j->{por_aluno};
  is($p->{ano}, 2098, 'o último ano');
  is($p->{valor}, 2.5, 'R$ 250 / 100 alunos');
  is($p->{semelhantes}{n}, 3, 'três semelhantes com repasse ligado (a sem UEx não entra)');
  is($p->{semelhantes}{mediana}, 4, 'mediana de 4, 5 e 2');
  is($p->{semelhantes}{posicao}, 'abaixo', 'abaixo das semelhantes');
};

subtest '#1077 (GP-01): o ano aberto da carga fica fora da inconstância e do por aluno' => sub {
  # Na mesma conexão, numa transação desfeita no fim: a carga do PDDE "hoje",
  # com repasse até o mês anterior no ano corrente.
  my @t = localtime; my ($ano, $mes) = ($t[5] + 1900, $t[4] + 1);
  my $ate = $mes > 1 ? $mes - 1 : 1;
  my $am = sprintf('%04d%02d', $ano, $ate);
  $dbh->begin_work;
  my $ok = eval {
    $dbh->do(q{INSERT INTO clean.import_metadata AS im (table_name, source_file, retrieved_at, ultimo_status)
               VALUES ('clean.pdde_uex', 'teste', NOW(), 'ok')
               ON CONFLICT (table_name) DO UPDATE SET retrieved_at = NOW()});
    $repasse->($ALVO, $am, 100);
    $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
               VALUES (?, ?, ?, 100, 'gestor', 'confirmada', 'uex-escola-v1', ?)}, {}, $ALVO, $am, $CNPJ{$ALVO}, $IBGE);
    my $ab = EduMaps::Model::PddeEscola->ano_aberto($dbh);
    is($ab->{ano}, $ano, 'o ano da carga é o aberto');
    ok($ab->{ate_mes} >= $ate, 'até o último mês carregado dele');
    my $l = EduMaps::Model::PddeEscola->linha_do_tempo($dbh, $ALVO, [$GAMA, $DELTA, $EPSILON]);
    my ($corr) = grep { $_->{ano} == $ano } @{ $l->{anos} };
    ok($corr && $corr->{aberto}, 'o ano corrente vem marcado como aberto');
    ok(!(grep { $_->{ano} == 2097 && $_->{aberto} } @{ $l->{anos} }), 'os outros anos, não');
    isnt($l->{inconstancia}{ano_menor}, $ano, 'a inconstância não compara o ano aberto');
    isnt($l->{por_aluno}{ano}, $ano, 'o por aluno usa um ano completo');
    1;
  };
  my $err = $@;
  $dbh->rollback;
  ok($ok, 'sem erro') or diag $err;
};

subtest '#1077: a frase do ano aberto sem repasse' => sub {
  is(EduMaps::Model::PddeEscola::_frase_calendario(2096, undef, undef, 5), 'Até maio de 2096, a escola ainda não recebeu repasse do PDDE.', 'até o mês');
  is(EduMaps::Model::PddeEscola::_frase_calendario(2096, undef, undef), 'Em 2096, a escola não recebeu repasse do PDDE.', 'ano completo');
};

ok($j->{fonte}{nome} =~ /CGU/, 'a fonte');
is($j->{versoes}{calendario}, 'pdde-calendario-v1', 'a versão do calendário');

subtest 'os anos da escola entram mesmo fora da carga da CGU' => sub {
  # Um repasse materializado num ano que não está em clean.pdde_uex.
  $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
             VALUES (?, '209903', ?, 10, 'gestor', 'confirmada', 'uex-escola-v1', ?)}, {}, $ALVO, $CNPJ{$ALVO}, $IBGE);
  my $r = EduMaps::Model::PddeEscola->linha_do_tempo($dbh, $ALVO, []);
  is([ map { $_->{ano} } @{ $r->{anos} } ], [2097, 2098, 2099], 'o ano 2099 aparece');
  $dbh->do(q{DELETE FROM analytics.pdde_escola_mes WHERE codigo_inep = ? AND ano_mes = '209903'}, {}, $ALVO);
};

subtest 'escola sem UEx ligada: sem linha do tempo, nunca R$ 0' => sub {
  my $r = EduMaps::Model::PddeEscola->linha_do_tempo($dbh, $SEM, []);
  is(${ $r->{ligada} }, 0, 'não ligada');
  is($r->{anos}, [], 'sem anos');
};

done_testing;
