# t/04-api/rede/execucao.t
# #720 (épico #712): a execução orçamentária da educação por subfunção, na
# visão da rede — o ente de cada vínculo (o município; a UF na estadual), o
# exercício padrão (o último fechado), os alertas execucao-v1 (nula: dotação
# sem empenho; baixa: pago abaixo de 70% da dotação), o ano em curso sem
# alerta, o pago "sem fonte" sem o DCA e o CSV. Exercícios 2093 e 2094 e o
# município 9972092: nenhum outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_execucao_educacao')");
skip_all('migration siconfi_execucao_educacao ausente') unless $has;

my $MUN  = 9972092;
my $UF   = '99';
my $INEP = '60720901';
my $P    = sprintf '%04d', $$ % 10000;
my $REDE = "execucao.rede.$P\@edumaps.test";

my $limpar = sub {
  $dbh->do('DELETE FROM clean.siconfi_execucao_educacao WHERE ente IN (?, ?) AND exercicio IN (2093, 2094)', {}, "$MUN", $UF);
  $dbh->do('DELETE FROM clean.siconfi_minimos_educacao WHERE ente IN (?, ?) AND exercicio IN (2092, 2093, 2094)', {}, "$MUN", $UF)
    if $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_minimos_educacao')");
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = 2025', {}, $INEP);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, "$MUN");
};
$limpar->();
END { $limpar->() if $has }

$dbh->do(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, 'Escola Execução', 3, ?, 'Vila Execução', 'ZZ', 1)}, {}, $INEP, $MUN);
$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, "$MUN", 'Vila Execução', 'ZZ');

my $ins = $dbh->prepare(q{INSERT INTO clean.siconfi_execucao_educacao
  (ente, esfera, exercicio, bimestre, subfuncao, nome, dotacao_inicial, dotacao_atualizada, empenhado, liquidado, pago, dt_snapshot)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '2026-12-02')});
# município, 2093 fechado com DCA
$ins->execute("$MUN", 'M', 2093, 6, 0,   'Educação',                     900, 1000, 900, 850, 800);
$ins->execute("$MUN", 'M', 2093, 6, 366, 'Educação de Jovens e Adultos', 100,  100,   0,   0,   0);   # nula
$ins->execute("$MUN", 'M', 2093, 6, 365, 'Educação Infantil',            300,  300, 300, 260, 200);   # 66,7%: baixa
$ins->execute("$MUN", 'M', 2093, 6, 361, 'Ensino Fundamental',           500,  600, 600, 590, 650);   # #746: pago acima da dotação
# município, 2094 até o 4º bimestre (sem pago, sem alerta)
$ins->execute("$MUN", 'M', 2094, 4, 0,   'Educação',                    1100, 1100, 500, 300, undef);
$ins->execute("$MUN", 'M', 2094, 4, 366, 'Educação de Jovens e Adultos', 100,  100,   0,   0, undef);
# o estado, 2093 fechado SEM o DCA
$ins->execute($UF, 'E', 2093, 6, 0, 'Educação', 5000, 5000, 1000, 900, undef);

# #721: os mínimos do município em 2093 (MDE abaixo de 25%; sem VAAT) e em 2094 (até o 4º bimestre)
my $mi = $dbh->prepare(q{INSERT INTO clean.siconfi_minimos_educacao
  (ente, esfera, exercicio, bimestre, indicador, pct_aplicado, valor_apurado, minimo_declarado, dt_snapshot)
  VALUES (?, 'M', ?, ?, ?, ?, ?, ?, '2026-12-02')});
$mi->execute("$MUN", 2093, 6, 'mde', 24.1, 1000, 0.15);
$mi->execute("$MUN", 2093, 6, 'fundeb_70', 80.73, 900, 70);
$mi->execute("$MUN", 2093, 6, $_, undef, undef, undef) for qw(vaat_infantil vaat_capital);
$mi->execute("$MUN", 2094, 4, 'mde', 10, 100, 25);
$mi->execute("$MUN", 2092, 6, 'mde', 25.4, 100, 25);   # #745: na margem (0,4 ponto)
$mi->execute("$MUN", 2092, 6, 'fundeb_70', 90, 100, 70);

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Execução', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 2, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok('/api/rede/dinheiro/execucao.csv')->status_is(401);

$t->get_ok('/api/rede/dinheiro/execucao')->status_is(401);
is($t->get_ok('/api/rede/dinheiro', $H)->status_is(200)->tx->res->json->{n_alertas_execucao}, 2, 'o cartão conta os alertas');
my $r = $t->get_ok('/api/rede/dinheiro/execucao', $H)->status_is(200)->tx->res->json;
my %E = map { $_->{ente} => $_ } @{ $r->{execucao} };

subtest 'os entes da rede' => sub {
  is([ sort keys %E ], [ $UF, "$MUN" ], 'o município e a UF da rede estadual');
  is($E{"$MUN"}{nome}, 'Vila Execução', 'nome do município');
  like($E{$UF}{nome}, qr/^Estado/, 'o estado');
  is([ map { "$_->{exercicio}/$_->{bimestre}" } @{ $E{"$MUN"}{anos} } ], [ '2094/4', '2093/6' ], 'os exercícios disponíveis');
};

subtest 'exercício fechado: os alertas execucao-v1' => sub {
  my $x = $E{"$MUN"}{execucao};
  is($x->{exercicio}, 2093, 'o padrão é o último exercício fechado');
  ok($x->{fechado}, 'fechado');
  is($x->{metodo}, 'execucao-v1', 'método');
  is($x->{limite_pago}, 70, 'limite padrão');
  like($x->{aviso}, qr/não a auditoria/, 'o aviso');
  is($x->{total}{pct_pago}, 80, 'Educação pagou 80%');
  is($x->{total}{alerta}, undef, 'sem alerta no total');
  is([ map { $_->{subfuncao} } @{ $x->{subfuncoes} } ], [ 361, 365, 366 ], 'ensino na ordem');
  is([ map { "$_->{subfuncao}:$_->{tipo}" } @{ $x->{alertas} } ], [ '365:baixa', '366:nula' ], 'baixa (66,7%) e nula (sem empenho)');
  like($x->{alertas}[0]{texto}, qr/66,7%.*70%/, 'o texto diz o percentual e o limite');
  is($r->{n_alertas}, 2, 'contados');
};

subtest 'sem o DCA: pago sem fonte, sem alerta de execução baixa' => sub {
  my $x = $E{$UF}{execucao};
  ok(!$x->{tem_pago}, 'sem pago');
  is($x->{total}{pago}, undef, 'pago nulo, nunca zero');
  is($x->{total}{pct_pago}, undef, 'sem percentual');
  is($x->{alertas}, [], 'sem alerta (o empenho existe)');
};

subtest 'o ano em curso: até o bimestre, sem alerta' => sub {
  my $r2 = $t->get_ok('/api/rede/dinheiro/execucao?ano_execucao=2094', $H)->status_is(200)->tx->res->json;
  my ($x) = map { $_->{execucao} } grep { $_->{ente} eq "$MUN" } @{ $r2->{execucao} };
  is($x->{bimestre}, 4, 'até o 4º bimestre');
  ok(!$x->{fechado}, 'não fechado');
  is($x->{alertas}, [], 'a EJA sem empenho não alerta no meio do ano');
  my ($u) = grep { $_->{ente} eq $UF } @{ $r2->{execucao} };
  is($u->{execucao}{exercicio}, 2093, 'o ente sem o ano pedido fica no seu padrão');
  my $r3 = $t->get_ok('/api/rede/dinheiro/execucao?ano_execucao=abc', $H)->status_is(200)->tx->res->json;
  my ($m) = grep { $_->{ente} eq "$MUN" } @{ $r3->{execucao} };
  is($m->{execucao}{exercicio}, 2093, 'parâmetro inválido: o padrão');
};

subtest 'o limite muda o alerta' => sub {
  require EduMaps::Model::ExecucaoEducacao;
  my $x = EduMaps::Model::ExecucaoEducacao->por_ente($dbh, "$MUN", 2093, 60);
  is([ map { $_->{tipo} } @{ $x->{alertas} } ], ['nula'], 'com 60%, a infantil (66,7%) sai');
  is(EduMaps::Model::ExecucaoEducacao->por_ente($dbh, "$MUN", 2001), undef, 'sem dado: undef');
};

subtest '#721: os mínimos do mesmo exercício' => sub {
  my $m = $E{"$MUN"}{minimos};
  is($m->{exercicio}, 2093, 'o mesmo exercício da execução');
  is($m->{metodo}, 'minimos-v2', 'método');
  like($m->{aviso}, qr/Não é a verificação legal/, 'o aviso');
  my %i = map { $_->{indicador} => $_ } @{ $m->{indicadores} };
  is($i{mde}{minimo_legal}, 25, 'o mínimo legal, não o declarado (0,15)');
  is($i{mde}{alerta}, 'abaixo', 'MDE abaixo de 25%');
  is($i{fundeb_70}{alerta}, undef, 'Fundeb acima de 70%');
  ok(!$i{vaat_infantil}{declarado}, 'VAAT não declarado');
  is($i{vaat_infantil}{pct_aplicado}, undef, 'nulo, nunca zero');
  is([ map { $_->{texto} } @{ $m->{alertas} } ], ['declarou 24,1% das receitas de impostos, abaixo do mínimo legal de 25%'], 'o alerta');
  is($r->{n_alertas_minimos}, 1, 'contado');
  is($E{$UF}{minimos}, undef, 'o estado sem mínimos carregados: nulo');
  my $r2 = $t->get_ok('/api/rede/dinheiro/execucao?ano_execucao=2094', $H)->status_is(200)->tx->res->json;
  my ($m2) = map { $_->{minimos} } grep { $_->{ente} eq "$MUN" } @{ $r2->{execucao} };
  is($m2->{bimestre}, 4, 'o ano em curso até o 4º bimestre');
  is($m2->{alertas}, [], 'sem alerta no ano em curso (MDE 10%)');
  is($t->get_ok('/api/rede/dinheiro', $H)->tx->res->json->{n_alertas_minimos}, 1, 'o cartão conta');
};

subtest '#745: a série dos mínimos e a marca na margem' => sub {
  my $m = $E{"$MUN"}{minimos};
  my ($mde) = grep { $_->{indicador} eq 'mde' } @{ $m->{serie} };
  is([ map { "$_->{exercicio}/$_->{bimestre}" } @{ $mde->{anos} } ], [ '2092/6', '2093/6', '2094/4' ], 'os exercícios, do mais antigo');
  is([ map { $_->{margem} } @{ $mde->{anos} } ], [ 0.4, -0.9, -15 ], 'a margem em pontos sobre 25%');
  ok(${ $mde->{anos}[0]{na_margem} }, '2092: na margem (a menos de 1 ponto)');
  ok(${ $mde->{anos}[1]{abaixo} } && !${ $mde->{anos}[1]{na_margem} }, '2093: abaixo, não "na margem"');
  ok(!${ $mde->{anos}[2]{abaixo} }, '2094 em curso: sem marca');
  is($m->{margem}, 1, 'o limite da margem');
  is($m->{na_margem}, [], '2093 (o exercício mostrado) não tem indicador na margem');
  require EduMaps::Model::MinimosEducacao;
  my $m2 = EduMaps::Model::MinimosEducacao->por_ente($dbh, "$MUN", 2092);
  is([ map { $_->{indicador} } @{ $m2->{na_margem} } ], ['mde'], 'no exercício de 2092, o MDE na margem (o Fundeb, 20 pontos acima, não)');
};

subtest '#746: o peso, o não pago e o pago acima da dotação' => sub {
  my $x = $E{"$MUN"}{execucao};
  my %s = map { $_->{subfuncao} => $_ } @{ $x->{subfuncoes} };
  is($s{365}{peso}, 30, 'a infantil é 30% da dotação da Educação');
  is($s{365}{nao_pago}, 100, 'R$ 100 não pagos');
  ok(${ $s{361}{pago_acima_dotacao} }, 'o fundamental pagou acima da dotação (DCA × RREO)');
  ok(!${ $s{365}{pago_acima_dotacao} }, 'a infantil não');
  is($x->{total}{peso}, undef, 'o total não tem peso');
  like($x->{alertas}[0]{texto}, qr/30,0% da dotação da Educação/, 'o alerta diz o peso');
  is([ map { $_->{nao_pago} } @{ $x->{alertas} } ], [ 100, 100 ], 'ordenados pelo não pago');
};

subtest 'o CSV' => sub {
  $t->get_ok('/api/rede/dinheiro/execucao.csv', $H)->status_is(200)
    ->header_like('Content-Disposition' => qr/execucao-da-educacao-2093\.csv/);
  (my $csv = decode('UTF-8', $t->tx->res->body)) =~ tr/"//d;   # as aspas do Text::CSV não importam aqui
  like($csv, qr/^\x{FEFF}Ente;Exercício;Bimestre;Subfunção/, 'cabeçalho');
  like($csv, qr/Vila Execução;2093;6;Educação de Jovens e Adultos;366;100,00;100,00;0,00;0,00;0,00;;0,0;0,0;0,0;execução nula;execucao-v1 \(limite 70%\)/, 'a linha da EJA');
  like($csv, qr/Estado \(99\);2093;6;Educação \(total\);0;5000,00;5000,00;1000,00;900,00;;;20,0;18,0;;;/, 'o estado sem pago: vazio, não zero');
};

done_testing;
