# t/04-api/municipio/dinheiro.t
# #722 (épico #712): a página pública "o dinheiro da educação no município".
# Sem login; a mesma estrutura para todo município (o município sem nenhum
# dado abre e diz o que falta, nunca zero); os repasses da CGU pelo snapshot
# mais recente; o PDDE por rede, com o que ficou em UEx sem escola ligada e o
# mês usual; a execução (#720); os mínimos "não carregado" (#721); nada dos
# planos de gestão (D7); o CSV. Ano 2095 e municípios 9972093/9972094: nenhum
# outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_execucao_educacao')")
  && $dbh->selectrow_array("SELECT to_regclass('analytics.pdde_escola_mes')");
skip_all('migrations do dinheiro da escola ausentes') unless $has;

my ($MUN, $VAZIO) = (9972093, 9972094);
my %E = (M => 60722001, S => 60722002);   # municipal e estadual

my $limpar = sub {
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM analytics.pdde_calendario WHERE ano = 2095');
  $dbh->do('DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.siconfi_execucao_educacao WHERE ente = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.siconfi_minimos_educacao WHERE ente = ?', {}, "$MUN")
    if $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_minimos_educacao')");
  $dbh->do("DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ? AND exercicio = 2095", {}, "$MUN");   # #901
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ values %E ]);   # #779
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.amazonia_legal WHERE codigo_ibge = ?', {}, "$MUN")
    if $dbh->selectrow_array("SELECT to_regclass('clean.amazonia_legal')");
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge IN (?, ?)', {}, "$MUN", "$VAZIO");
};
$limpar->();
END { $limpar->() if $has }

$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?), (?, ?, ?)', {},
  "$MUN", 'Vila Pública', 'ZZ', "$VAZIO", 'Vila Sem Dado', 'ZZ');
my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, ?, ?, 'Vila Pública', 'ZZ', 1)});
$censo->execute($E{M}, 'Municipal Pública', 3, $MUN);
$censo->execute($E{S}, 'Estadual Pública', 2, $MUN);
$dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (2025, ?, 100)', {}, $E{M});   # #723
$dbh->do(q{INSERT INTO clean.amazonia_legal (codigo_ibge, sigla_uf, edicao) VALUES (?, 'ZZ', 2024)}, {}, "$MUN")
  if $dbh->selectrow_array("SELECT to_regclass('clean.amazonia_legal')");

my $te = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                         VALUES (?, 'Vila Pública', ?, ?, ?, ?, ?)});
$te->execute("$MUN", 'FUNDEB', 1000, '2095-01-01', '2095-01-31', '2095-12-01');
$te->execute("$MUN", 'FUNDEB', 1100, '2095-01-01', '2095-01-31', '2095-12-15');   # o snapshot mais recente vale
$te->execute("$MUN", 'PNAE',    400, '2095-02-01', '2095-02-28', '2095-12-15');

my $uex = $dbh->prepare(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
                          VALUES (?, ?, ?, 'ZZ', '0515', ?, ?, 'cnpj')});
$uex->execute('60722000000101', 'APM MUNICIPAL', "$MUN", '209504', 300);
$uex->execute('60722000000102', 'APM ESTADUAL',  "$MUN", '209506', 200);
$uex->execute('60722000000103', 'APM SEM ESCOLA', "$MUN", '209506', 50);
my $pem = $dbh->prepare(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
                          VALUES (?, ?, ?, ?, 'fnde', 'fnde', 'uex-escola-v2', ?)});
$pem->execute($E{M}, '209504', '60722000000101', 300, "$MUN");
$pem->execute($E{S}, '209506', '60722000000102', 200, "$MUN");
$dbh->do("INSERT INTO analytics.pdde_calendario (ano, mes_mediano, mes_p75, n_uex, versao) VALUES (2095, 4, 5, 10, 'pdde-calendario-v1')");

my $ex = $dbh->prepare(q{INSERT INTO clean.siconfi_execucao_educacao
  (ente, esfera, exercicio, bimestre, subfuncao, nome, dotacao_inicial, dotacao_atualizada, empenhado, liquidado, pago, dt_snapshot)
  VALUES (?, 'M', 2095, 6, ?, ?, ?, ?, ?, ?, ?, '2026-12-02')});
$ex->execute("$MUN", 0,   'Educação',                     1000, 1000, 900, 850, 800);
$ex->execute("$MUN", 366, 'Educação de Jovens e Adultos',  100,  100,   0,   0,   0);

my $mi = $dbh->prepare(q{INSERT INTO clean.siconfi_minimos_educacao
  (ente, esfera, exercicio, bimestre, indicador, pct_aplicado, valor_apurado, minimo_declarado, dt_snapshot)
  VALUES (?, 'M', 2095, 6, ?, ?, ?, ?, '2026-12-02')});
$mi->execute("$MUN", 'mde', 27.4, 1000, 25);
$mi->execute("$MUN", 'fundeb_70', 65, 900, 70);   # abaixo de 70%
$mi->execute("$MUN", $_, undef, undef, undef) for qw(vaat_infantil vaat_capital);

my $r = $t->get_ok("/api/city/$MUN/dinheiro")->status_is(200, 'sem login')->tx->res->json;

subtest 'o município e os repasses' => sub {
  is($r->{municipio}{nome}, 'Vila Pública', 'nome');
  is([ map { "$_->{ano}:$_->{programa}=$_->{valor}" } @{ $r->{repasses}{linhas} } ], [ '2095:FUNDEB=1100', '2095:PNAE=400' ],
    'por programa e ano, com o snapshot mais recente');
  is($r->{repasses}{fonte}{data_carga}, '2095-12-15', 'a data da carga');
  is([ map { $_->{rotulo} } @{ $r->{repasses}{linhas} } ], ['Complementação da União ao Fundeb (parte do Fundeb)', 'Alimentação escolar (PNAE)'], '#744: os rótulos');
  is($r->{repasses}{lacunas}, [], '#772: a lista das lacunas vem do servidor (nenhuma com um ano só)');
  like($r->{repasses}{nota_pdde}, qr/municipais e estaduais/, '#748: a nota do PDDE');
  like($r->{repasses}{fonte}{nome}, qr/CGU/, 'a fonte');
  # #1071 (MD-01): até que mês vai o ano (fevereiro, com a carga de dezembro do mesmo ano)
  is($r->{repasses}{cobertura}, [ { ano => 2095, ate_mes => 2, completo => F(), mes_parcial => F() } ], '#1071: a cobertura do ano');
};

subtest 'o PDDE por rede' => sub {
  my ($a) = @{ $r->{pdde}{anos} };
  is($a->{ano}, 2095, 'ano');
  is($a->{total_uex}, 550, 'o total das UEx');
  is($a->{n_uex}, 3, 'três UEx');
  is([ map { "$_->{rede}:$_->{n_escolas}:$_->{valor}" } @{ $a->{redes} } ], [ 'estadual:1:200', 'municipal:1:300' ], 'por rede');
  is($a->{sem_escola_ligada}, 50, 'o que ficou em UEx sem escola ligada');
  is($a->{mes_usual_municipio}, 6, 'a mediana da 1ª parcela no município (abril e junho e junho)');
  is($a->{mes_usual_pais}, 4, 'e a do país');
  like($r->{pdde}{metodo}, qr/uex-escola-v2/, 'o método');
};

subtest 'a execução, os mínimos e D7' => sub {
  my $x = $r->{execucao}{execucao};
  is($x->{exercicio}, 2095, 'execução do município');
  is([ map { $_->{tipo} } @{ $x->{alertas} } ], ['nula'], 'a EJA sem empenho');
  is($r->{minimos}{estado}, 'carregado', 'mínimos carregados (#721)');
  is($r->{minimos}{minimos}{exercicio}, 2095, 'do mesmo exercício da execução');
  is([ map { $_->{indicador} } @{ $r->{minimos}{minimos}{alertas} } ], ['fundeb_70'], 'o Fundeb abaixo de 70%');
  is($r->{folha}, undef, 'sem folha carregada: nulo, não zero');
  # #901 (CS-01): o Fundeb inteiro, calculado do declarado sem a receita do DCA
  my $f = $r->{minimos}{minimos}{fundeb};
  is($f->{receita}, 1384.62, 'a base: 900 aplicados são 65% do Fundeb');
  ok($f->{calculada}, 'marcada como calculada');
  is($f->{complementacao}, 1100, 'a complementação: os repasses da União (CGU), o snapshot mais recente');
  is($f->{fonte_complementacao}, 'CGU', 'com a fonte');
  is($f->{frase}, 'A base dos 70% do Fundeb que o município declarou para 2095: R$ 1.384,62. A complementação da União do ano foi de R$ 1.100,00, e a base declarada pode não incluir toda ela.', '#905: a frase não chama a base de Fundeb inteiro');
  is($f->{metodo}, 'minimos-v4', 'a versão do método');
  is($f->{precisao}, undef, 'sem município com o DCA e o RREO no exercício: sem precisão');
  my $json = $t->tx->res->body;
  unlike($json, qr/plano|custo_previsto|custo_executado/i, 'nada dos planos de gestão (D7)');
};

subtest 'o Fundeb com a receita do DCA (#901)' => sub {
  my $rc = $dbh->prepare(q{INSERT INTO clean.siconfi_receita (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita, valor, classificacao, dt_snapshot)
                           VALUES (?, 2095, 'fundeb', ?, ?, ?, 'realizada', ?)});
  $rc->execute("$MUN", '1.7.5.1.50.0.0', 'Fundeb', 1, '2026-01-01');   # o snapshot velho não vale
  $rc->execute("$MUN", '1.7.5.1.50.0.0', 'Fundeb', 2000, '2026-02-01');
  $rc->execute("$MUN", '1.7.1.5.00.0.0', 'Complementação', 500, '2026-02-01');
  my $f = $t->get_ok("/api/city/$MUN/dinheiro")->status_is(200)->tx->res->json->{minimos}{minimos}{fundeb};
  is($f->{receita}, 2500, 'a receita realizada do DCA');
  ok(!$f->{calculada}, 'não calculada');
  is([ @$f{qw(complementacao fonte_complementacao)} ], [ 500, 'DCA' ], 'a complementação do DCA');
  like($f->{fonte}, qr/DCA, Anexo I-C/, 'a fonte');
  is($f->{frase}, 'O Fundeb de 2095: R$ 2.500,00, dos quais R$ 500,00 de complementação da União.', 'a frase do Fundeb inteiro');
  # #905: a precisão do calculado, medida onde há os dois (aqui, o próprio município)
  my $p = EduMaps::Model::MinimosEducacao->fundeb_precisao($dbh, 2095);
  is([ @$p{qw(n_sem_complementacao n_com_complementacao falta_complementacao_mediana_pct)} ], [0, 1, 223],
    'com complementação: (2500 - 1384,62) / 500 = 223% dela fora da base');
  like($p->{texto}, qr/^Conferido contra a receita realizada \(DCA\) nos municípios com os dois em 2095: com complementação, deixa de fora, em mediana, 223% dela \(1 município\)\.$/, 'o texto');
  $dbh->do("DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ? AND exercicio = 2095", {}, "$MUN");
  $dbh->do("UPDATE clean.siconfi_minimos_educacao SET pct_aplicado = 5000 WHERE ente = ? AND indicador = 'fundeb_70'", {}, "$MUN");
  is($t->get_ok("/api/city/$MUN/dinheiro")->tx->res->json->{minimos}{minimos}{fundeb}, undef, 'sem DCA e com o percentual fora do plausível: nada calculado');
  $dbh->do("UPDATE clean.siconfi_minimos_educacao SET pct_aplicado = 65 WHERE ente = ? AND indicador = 'fundeb_70'", {}, "$MUN");
};

subtest '#723: a Amazônia Legal e o repasse federal por aluno' => sub {
  ok ${ $r->{amazonia_legal}{dentro} }, 'na Amazônia Legal';
  is $r->{amazonia_legal}{edicao}, 2024, 'a edição da lista do IBGE';
  my $p = $r->{repasse_por_aluno};
  is $p->{ano}, 2095, 'o ano do repasse';
  is $p->{repasse_por_aluno}, 15, '1.500 (FUNDEB 1.100 + PNAE 400) / 100 alunos municipais';
  is $p->{complementacao_fundeb_por_aluno}, 11, 'a complementação do Fundeb, 1.100 / 100';
};

subtest 'o município sem nenhum dado abre e diz o que falta' => sub {
  my $v = $t->get_ok("/api/city/$VAZIO/dinheiro")->status_is(200)->tx->res->json;
  is($v->{repasses}{linhas}, [], 'sem repasses');
  is($v->{pdde}{anos}, [], 'sem PDDE');
  is($v->{execucao}{execucao}, undef, 'sem execução');
  is($v->{execucao}{anos}, [], 'nem anos');
  is($v->{minimos}{estado}, 'nao_carregado', 'mínimos');
  is($v->{folha}, undef, 'sem folha');
  ok(!${ $v->{amazonia_legal}{dentro} }, 'fora da Amazônia Legal');
  is($v->{repasse_por_aluno}, undef, 'sem repasse por aluno');
};

subtest '#779: a situação das escolas municipais no FNDE, pública' => sub {
  my $vazio = $t->get_ok("/api/city/$MUN/dinheiro")->status_is(200)->tx->res->json->{pdde}{fnde};
  is [ @{$vazio}{qw(escolas com_dado com_pendencia_eex)} ], [1, 0, 0], 'sem dado do PDDE Info: com_dado 0 (a tela diz "sem dado")';
  my $ins = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, pago_total, pc_texto) VALUES (2095, ?, 'ZZ', 'PDDE / X', 100, ?)});
  $ins->execute($E{M}, 'UEx: Não foi identificada pendência de prestação de contas no exercício consultado. | EEx/EM: Há pendência de prestação de contas.');
  $ins->execute($E{S}, 'UEx: Há pendência de prestação de contas. | EEx/EM: Há pendência de prestação de contas.');   # estadual: fora
  my $f = $t->get_ok("/api/city/$MUN/dinheiro")->tx->res->json->{pdde}{fnde};
  is [ @{$f}{qw(escolas com_dado com_pendencia_eex com_pendencia_uex)} ], [1, 1, 1, 0], 'só as municipais: a pendência da prefeitura';
  is $f->{exercicios}, [2095], 'o exercício consultado';
  is [ map { [ $_->{cod_inep}, $_->{pendencia_eex}, $_->{pendencia_uex} ] } @{ $f->{escolas_com_pendencia} } ],
     [ [ $E{M}, Mojo::JSON::true, Mojo::JSON::false ] ], 'a lista, com o dono';
  (my $csv = decode('UTF-8', $t->get_ok("/api/city/$MUN/dinheiro.csv")->tx->res->body)) =~ tr/"//d;
  like $csv, qr/PDDE no FNDE;2095;escolas municipais;com pendência da prefeitura \(EEx\/EM\);1/, 'o CSV acompanha';
};

subtest 'códigos inválidos' => sub {
  $t->get_ok('/api/city/123/dinheiro')->status_is(404);
  $t->get_ok('/api/city/9972099/dinheiro')->status_is(404)->json_like('/error' => qr/não encontrado/);
};

subtest 'o CSV' => sub {
  $t->get_ok("/api/city/$MUN/dinheiro.csv")->status_is(200)
    ->header_like('Content-Disposition' => qr/dinheiro-da-educacao-9972093\.csv/);
  (my $csv = decode('UTF-8', $t->tx->res->body)) =~ tr/"//d;
  like($csv, qr/^\x{FEFF}Seção;Ano;Item;Indicador;Valor;Fonte;Data da carga/, 'cabeçalho');
  like($csv, qr/Repasses federais;2095;ano ainda aberto na base;meses com repasse;até fevereiro;CGU/, '#1071: até que mês vai o ano aberto');
  like($csv, qr/PDDE;2095;ano ainda aberto na base;meses na base;até fevereiro;/, '#1075: o PDDE do ano aberto, com o mês dos repasses');
  like($csv, qr/Repasses federais;2095;Complementação da União ao Fundeb \(parte do Fundeb\) \(ação 00SB\);valor transferido \(R\$\);1100,00;CGU/, 'o repasse, com o rótulo');
  # #907 (FU-03): o Fundeb do exercício no CSV, como na tela
  like($csv, qr/Mínimos legais;2095;Base dos 70% do Fundeb declarada no RREO \(não é o Fundeb inteiro quando há complementação\);valor \(R\$\);1384,62;Calculado do declarado[^;]*Método minimos-v4\.;2026-12-02/, 'a base declarada, com o método');
  like($csv, qr/Mínimos legais;2095;Complementação da União ao Fundeb \(parte do Fundeb\);valor \(R\$\);1100,00;CGU/, 'a complementação, com a fonte');
  unlike($csv, qr/Precisão da base declarada/, 'sem precisão medida, sem a linha');
  like($csv, qr/PDDE;2095;UEx sem escola ligada;valor \(R\$\);50,00/, 'o PDDE sem escola');
  like($csv, qr/Repasse federal por aluno;2095;rede municipal;repasse federal por aluno \(R\$\);15,00/, 'o repasse por aluno');
  like($csv, qr/Amazônia Legal;2024;;município na Amazônia Legal;sim/, 'a Amazônia Legal');
  like($csv, qr/Execução orçamentária da educação;2095;Educação de Jovens e Adultos;empenhado \(R\$\);0,00/, 'a execução');
  like($csv, qr/Mínimos legais;2095;Fundeb na remuneração dos profissionais da educação;% aplicado \(mínimo legal 70%\);65,00/, 'os mínimos');
  like($csv, qr/Mínimos legais;2095;Complementação VAAT na educação infantil;[^;]+;não declarado/, 'o VAAT não declarado');
  $t->get_ok("/api/city/$VAZIO/dinheiro.csv")->status_is(200);
  (my $v = decode('UTF-8', $t->tx->res->body)) =~ tr/"//d;
  like($v, qr/Mínimos legais;;;situação;não carregado/, 'sem carga: não carregado');
};

done_testing;
