# t/04-api/rede/dinheiro.t
# #719 (épico #712): o dinheiro da rede — os totais (municipal: todos os
# programas da CGU, com o snapshot mais recente; estadual: só o PDDE das
# escolas), a lista de escolas com indicadores e alertas, os filtros, o CSV e
# as UEx não ligadas. Ano 2089: nenhum outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);
use EduMaps::Model::DinheiroRede;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.manutencao_necessidades')");
skip_all('migrations do dinheiro da escola ausentes') unless $has;

my $MUN = 9971901;
my %E = (A => 60719001, B => 60719002, C => 60719003, E => 60719004);
my $P    = sprintf '%04d', $$ % 10000;
my $REDE = "dinheiro.rede.$P\@edumaps.test";
my $GEST = "dinheiro.gest.$P\@edumaps.test";

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM analytics.pdde_calendario WHERE ano = 2089');
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, \@i);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $REDE, $GEST);
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, "$MUN");
};
$limpar->();
END { $limpar->() if $has }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, ?, ?, 'Vila Dinheiro', 'ZZ', 1)});
$censo->execute($E{A}, 'A Escola', 3, $MUN);
$censo->execute($E{B}, 'B Escola', 3, $MUN);
$censo->execute($E{C}, 'C Escola', 3, $MUN);
$censo->execute($E{E}, 'E Estadual', 2, $MUN);
$dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (2025, ?, 100), (2025, ?, 50)', {}, $E{A}, $E{B});

my $pdde = sub ($inep, $am, $v) {
  $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
             VALUES (?, ?, ?, ?, 'fnde', 'fnde', 'uex-escola-v2', ?)}, {}, $inep, $am, "607190000001" . substr($inep, -2), $v, "$MUN");
};
$pdde->($E{A}, '208911', 300);   # depois do calendário (p75 = maio)
$pdde->($E{B}, '208904', 500);
$pdde->($E{E}, '208904', 200);
$dbh->do("INSERT INTO analytics.pdde_calendario (ano, mes_mediano, mes_p75, n_uex, versao) VALUES (2089, 4, 5, 10, 'pdde-calendario-v1')");
$dbh->do(q{INSERT INTO clean.pdde_fnde_prestacao (ano, programa, codigo_inep, uf, situacao_uex, suspensao_uex) VALUES (2089, 'PDDE', ?, 'ZZ', 'Inadimplente', false)}, {}, $E{A});
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, pago_total, pc_texto) VALUES (2089, ?, 'ZZ', 'PDDE / X', 300, 'UEx: Há pendência de prestação de contas.')}, {}, $E{A});
$dbh->do(q{INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria) VALUES (?, 'gestor', 'g:1', 'Telhado', 'essencial')}, {}, $E{A});

$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, "$MUN", 'Vila Dinheiro', 'ZZ');
my $te = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                         VALUES (?, 'Vila Dinheiro', ?, ?, ?, ?, ?)});
$te->execute("$MUN", 'FUNDEB', 1000, '2089-01-01', '2089-01-31', '2089-12-01');   # snapshot antigo
$te->execute("$MUN", 'FUNDEB', 1100, '2089-01-01', '2089-01-31', '2089-12-15');   # o mais recente vale
$te->execute("$MUN", 'PNAE',    400, '2089-02-01', '2089-02-28', '2089-12-15');
$dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
           VALUES ('60719000000199', 'APM SEM ESCOLA', ?, 'ZZ', '0515', '208904', 70, 'cnpj')}, {}, "$MUN");

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Dinheiro', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 2, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok('/api/rede/dinheiro')->status_is(401);
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $E{A}, nome => 'Gestor Teste', email => $GEST, senha => 'senha123' })->status_is(200);
my $gtok = $t->post_ok('/api/gestor/login', json => { email => $GEST, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
$t->get_ok('/api/rede/dinheiro', { Authorization => "Bearer $gtok" })->status_is(403);

my $r = $t->get_ok('/api/rede/dinheiro', $H)->status_is(200)->tx->res->json;

subtest 'os totais' => sub {
  is($r->{ano}, 2089, 'o último ano com repasse');
  my ($mun) = grep { $_->{tp_dependencia} == 3 } @{ $r->{totais} };
  my ($est) = grep { $_->{tp_dependencia} == 2 } @{ $r->{totais} };
  is([ map { "$_->{programa}=$_->{valor}" } @{ $mun->{linhas} } ], ['FUNDEB=1100', 'PDDE=800', 'PNAE=400'],
     'municipal: os programas da CGU, com o snapshot mais recente; #748: o PDDE das escolas municipais (A 300 + B 500), não o das UEx do município');
  is([ map { $_->{rotulo} } @{ $mun->{linhas} } ], ['Complementação da União ao Fundeb (parte do Fundeb)', 'Dinheiro Direto na Escola (PDDE)', 'Alimentação escolar (PNAE)'], '#744: os rótulos');
  is($mun->{linhas}[0]{acao}, '00SB', 'a ação na dica');
  like($mun->{nota}, qr/escolas municipais/, 'a nota do PDDE');
  is($est->{fonte}, 'pdde_escolas', 'estadual: só o PDDE');
  is([ map { "$_->{programa}=$_->{valor}" } @{ $est->{linhas} } ], ['PDDE=200'], 'o PDDE das escolas estaduais');
  like($est->{nota}, qr/não estão carregados/, 'e o aviso');
};

subtest '#1067: até que mês vai cada ano dos repasses' => sub {
  my ($mun) = grep { $_->{tp_dependencia} == 3 } @{ $r->{totais} };
  my ($est) = grep { $_->{tp_dependencia} == 2 } @{ $r->{totais} };
  my $c = sub ($x) { [ map { "$_->{ano}:$_->{ate_mes}:" . ($_->{completo} ? 'completo' : 'aberto') . ($_->{mes_parcial} ? ':parcial' : '') } @{ $x->{cobertura} } ] };
  is($c->($mun), ['2089:2:aberto'], 'municipal: 2089 vai até fevereiro, carregado no próprio ano');
  is($c->($est), ['2089:4:aberto'], 'estadual (PDDE das escolas): o ano não passou, nunca completo');

  # um ano fechado (dezembro, carregado depois) e um carregado no próprio último mês
  $te->execute("$MUN", 'PNAE', 50, '2088-12-01', '2088-12-31', '2089-01-20');
  $te->execute("$MUN", 'PNAE', 60, '2090-03-01', '2090-03-31', '2090-03-10');
  my $r2 = $t->get_ok('/api/rede/dinheiro', $H)->status_is(200)->tx->res->json;
  my ($m2) = grep { $_->{tp_dependencia} == 3 } @{ $r2->{totais} };
  is($c->($m2), ['2088:12:completo', '2089:2:aberto', '2090:3:aberto:parcial'], 'o ano fechado; o mês corrente da carga, parcial');
  $dbh->do(q{DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ? AND extract(year FROM data_inicio) IN (2088, 2090)}, {}, "$MUN");
};

subtest '#1079 (ES-01): o PDDE da rede estadual com o mês da base, não o do último pagamento' => sub {
  # Um ano passado em que a escola estadual só recebeu em setembro: fechado.
  $pdde->($E{E}, '200309', 80);
  my $cob = sub { return +{ map { ($_->{ano} => $_) } @{ EduMaps::Model::DinheiroRede->cobertura_pdde($dbh, [ $E{E} ]) } } };
  my $c = $cob->();
  is([ @{ $c->{2003} }{qw(ate_mes)}, ${ $c->{2003}{completo} } ], [12, 1], 'o ano passado sem pagamento em dezembro é completo');

  # Com a carga "hoje" (mesma conexão, transação desfeita): o ano corrente vai
  # até o mês da base, não até o mês do pagamento da escola.
  my @t = localtime; my ($ano, $mes) = ($t[5] + 1900, $t[4] + 1);
  my $ate = $mes > 1 ? $mes - 1 : 1;
  $dbh->begin_work;
  my $ok = eval {
    $dbh->do(q{INSERT INTO clean.import_metadata AS im (table_name, source_file, retrieved_at, ultimo_status)
               VALUES ('clean.pdde_uex', 'teste', NOW(), 'ok') ON CONFLICT (table_name) DO UPDATE SET retrieved_at = NOW()});
    $dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
               VALUES ('60719000000198', 'APM BASE', ?, 'ZZ', '0515', ?, 1, 'cnpj')}, {}, "$MUN", sprintf('%04d%02d', $ano, $ate));
    $pdde->($E{E}, sprintf('%04d01', $ano), 90);   # a escola só recebeu em janeiro
    my $d = $cob->();
    is($d->{$ano}{ate_mes}, $ate, 'o ano da carga vai até o mês carregado');
    is(${ $d->{$ano}{completo} }, 0, 'e não está completo');
    is(${ $d->{2003}{completo} }, 1, 'o ano antes da carga, completo');
    1;
  };
  my $err = $@;
  $dbh->rollback;
  ok($ok, 'sem erro') or diag $err;
  $dbh->do(q{DELETE FROM analytics.pdde_escola_mes WHERE codigo_inep = ? AND ano_mes = '200309'}, {}, $E{E});
};

subtest 'as escolas, os indicadores e os alertas' => sub {
  is($r->{n_escolas}, 4, 'as quatro escolas da conta');
  my %L = map { $_->{cod_inep} => $_ } @{ $r->{escolas} };
  my $a = $L{ $E{A} };
  is($a->{recebido}, 300, 'recebido');
  is($a->{por_aluno}, 3, 'por aluno');
  is($a->{primeira_parcela}, 11, 'primeira parcela em novembro');
  is(${ $a->{depois_do_calendario} }, 1, 'depois do calendário (p75 = maio)');
  is($a->{ligacao_rotulo}, 'FNDE', 'a ligação');
  is($a->{essenciais_abertas}, 1, 'uma necessidade essencial');
  is([ sort @{ $a->{alertas} } ], [qw(depois_do_calendario inadimplente pendencia)], 'os alertas de A');
  is($L{ $E{B} }{alertas}, [], 'B sem alerta');
  is($L{ $E{C} }{alertas}, ['sem_uex'], 'C sem UEx');
  is($r->{n_com_alerta}, 2, 'duas escolas com alerta');
  is($r->{n_sem_acompanhamento}, 4, 'nenhuma tem ação PDDE no plano: sem acompanhamento');
  is(${ $a->{acompanha_execucao} }, 0, 'A não acompanha o PDDE no plano');
  is($a->{saldo_estimado}, undef, '#761: sem acompanhamento, sem saldo (não o recebido inteiro)');
  is([ @{$r}{qw(n_acompanham saldo_estimado_acompanhadas)} ], [ 0, 0 ], '#761: o saldo da rede só soma quem acompanha');
};

subtest 'o saldo parado só alerta quem acompanha a execução' => sub {
  # repasse antigo sem execução registrada: parado; mas só alerta com plano
  $dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
             VALUES (?, '202401', '60719000000102', 100, 'fnde', 'fnde', 'uex-escola-v2', ?)}, {}, $E{B}, "$MUN");
  my $sem = $t->get_ok('/api/rede/dinheiro', $H)->tx->res->json;
  my ($b) = grep { $_->{cod_inep} == $E{B} } @{ $sem->{escolas} };
  is($b->{alertas}, [], 'sem plano: o saldo "parado" não vira alerta');
  is($b->{saldo_parado_dias}, undef, 'nem dias');
  my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao) VALUES (?, 'acao', 'Plano B', 'vigente') RETURNING id}, {}, $E{B});
  my $so_plano = $t->get_ok('/api/rede/dinheiro', $H)->tx->res->json;
  ($b) = grep { $_->{cod_inep} == $E{B} } @{ $so_plano->{escolas} };
  is($b->{alertas}, [], '#743: plano sem nenhuma ação PDDE: não acompanha o PDDE, sem alerta');
  my ($oid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'Obj', 1) RETURNING id}, {}, $pid);
  $dbh->do(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, situacao, prazo, custo_previsto, fonte_recurso)
             VALUES (?, 'Compra PDDE', 'nao_iniciada', '2024-06-30', 100, 'pdde')}, {}, $oid);
  my $com = $t->get_ok('/api/rede/dinheiro', $H)->tx->res->json;
  ($b) = grep { $_->{cod_inep} == $E{B} } @{ $com->{escolas} };
  is($b->{alertas}, ['saldo_parado'], 'com ação PDDE e sem execução registrada: alerta');
  ok($b->{saldo_parado_dias} > 120, 'com os dias');
  ok(defined $b->{saldo_estimado}, '#761: com ação PDDE, o saldo aparece');
  is($com->{n_acompanham}, 1, '#761: uma escola acompanha');
  is($com->{saldo_estimado_acompanhadas}, $b->{saldo_estimado}, '#761: o total é o saldo dela');
  $dbh->do(q{DELETE FROM clean.planos_gestao WHERE cod_inep = ?}, {}, $E{B});
  $dbh->do(q{DELETE FROM analytics.pdde_escola_mes WHERE codigo_inep = ? AND ano_mes = '202401'}, {}, $E{B});
};

subtest 'os filtros' => sub {
  my $f = $t->get_ok('/api/rede/dinheiro?alerta=1', $H)->status_is(200)->tx->res->json;
  is([ sort map { $_->{cod_inep} } @{ $f->{escolas} } ], [ $E{A}, $E{C} ], 'só com alerta');
  $f = $t->get_ok('/api/rede/dinheiro?dep=2', $H)->tx->res->json;
  is([ map { $_->{cod_inep} } @{ $f->{escolas} } ], [ $E{E} ], 'só a estadual');
  $f = $t->get_ok('/api/rede/dinheiro?q=b%20esc', $H)->tx->res->json;
  is([ map { $_->{cod_inep} } @{ $f->{escolas} } ], [ $E{B} ], 'busca pelo nome');
  $f = $t->get_ok("/api/rede/dinheiro?q=$E{C}", $H)->tx->res->json;
  is([ map { $_->{cod_inep} } @{ $f->{escolas} } ], [ $E{C} ], 'busca pelo INEP');
};

subtest 'as UEx não ligadas' => sub {
  my ($m) = @{ $r->{nao_ligadas} };
  is($m->{codigo_ibge}, "$MUN", 'o município (uma vez, mesmo com dois vínculos)');
  is(scalar @{ $r->{nao_ligadas} }, 1, 'sem repetir o município');
  ok((grep { $_->{cnpj_uex} eq '60719000000199' } @{ $m->{uex} }), 'a UEx sem escola');
};

subtest 'o CSV' => sub {
  $t->get_ok('/api/rede/dinheiro.csv?alerta=1', $H)->status_is(200)
    ->header_like('Content-Disposition' => qr/dinheiro-da-rede-2089\.csv/);
  my $csv = decode('UTF-8', $t->tx->res->body);
  like($csv, qr/^\x{FEFF}INEP;Escola;/, 'BOM e cabeçalho');
  like($csv, qr/60719001;"A Escola";"Vila Dinheiro";Municipal;FNDE;300,00;3,00;11;sim;;não/, 'a linha de A: sem ação PDDE, o saldo vazio (#761)');
  like($csv, qr/inadimplente/, 'os alertas por extenso');
  like($csv, qr/"?Pendência da UEx \(escola\)"?;"?Pendência da EEx\/EM \(rede\)"?;"?Exercício da pendência"?/, '#762: as colunas da pendência');
  like($csv, qr/;sim;sim;;2089;/, '#762: A com pendência da UEx, sem a parte da EEx no texto, exercício 2089');
  unlike($csv, qr/B Escola/, 'o filtro vale no CSV');
};

done_testing;
