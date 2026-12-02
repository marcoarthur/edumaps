# t/05-tasks/pdde_info.t
# #729 (épico #712): o job do PDDE Info (FNDE) — a leitura dos dois relatórios
# (as linhas de continuação, o Subtotal fora, o telefone e a aba 2 de contas
# não lidos) e a carga idempotente por ano e UF. Ano 2097: nenhum outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use File::Temp qw(tempdir);
use Mojo::File qw(path);
use XlsxFixture;
use Mojo::Message::Response;
use EduMaps::Ingestion::Job::PDDEInfo;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.pdde_fnde_repasse')");
skip_all('clean.pdde_fnde_repasse ausente (migration nao aplicada)') unless $has;

my $ANO = 2097;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE ano = ?', {}, $ANO);
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE ano = ?', {}, $ANO);
};
$limpar->();
END { $limpar->() if $has }

my $D = tempdir(CLEANUP => 1);
path($D, $_)->make_path for qw(escola prestacao);

my @CAB_ESC = ('UF', 'Município', 'Rede de Ensino', 'Cod. Escola', 'Nome Escola', 'CNPJ UEx', 'Unidade Executora',
  'Situação Receita Federal - UEx', 'CNPJ EEx/EM', 'Situação Receita Federal - EEx/EM', 'Telefone', 'Prestação de Contas',
  'Dados Cadastrais - PDDEWeb', 'Destinação', 'Vl Devido Custeio', 'Vl Devido Capital', 'Vl Devido Total',
  'Vl Ajuste Custeio', 'Vl Ajuste Capital', 'Vl Ajuste Total', 'Vl Final Devido Total', 'Vl Pago Custeio',
  'Vl Pago Capital', 'Valor Pago Total', 'Data da Ordem de Pagamento');
my $topo = sub ($titulo) { ((['Ministério da Educação - MEC'], ['FNDE'], ['PDDE'], undef, [$titulo]), (undef) x 6) };
my $vals = sub (@v) { (undef) x 13, @v };

my $escola = sub ($rede, @linhas) {
  my $sufixo = $rede =~ s/(_p\d+)$// ? $1 : '';
  XlsxFixture::escrever("$D/escola/escola_${ANO}_AC_rede$rede$sufixo.xlsx",
    [ $topo->('Relatório de Situação de Escolas'), \@CAB_ESC, @linhas ],
    [ ['Contas bancárias da UEx'], ['Código Escola', 'CNPJ Titular', 'Programa/Ação', 'Banco', 'Agência', 'Conta', 'Saldo (R$)'],
      ['60729001', '60.729.000/0001-01', 'PDDE', '001', '0234', '0000099430', '1761.45'] ]);
};
$escola->(2,
  [ 'AC', 'CRUZEIRO DO SUL', 'ADMINISTRAÇÃO PÚBLICA MUNICIPAL', '60729001', 'ESC 17 DE NOVEMBRO', '60.729.000/0001-01',
    'CONSELHO ESCOLAR 17 DE NOVEMBRO', 'Ativa', '04.012.548/0001-02', 'Ativa', '(68) 99066780', 'UEx: sem pendência', 'ok',
    'PDDE / PDDE Basico - 1 Parcela', '3164', '791', '3955', '0', '0', '0', '3955', '3164', '791', '3955', '10/09/2097' ],
  [ $vals->('PDDE / PDDE Basico - 2 Parcela', '3164', '791', '3955', '0', '0', '0', '3955', '3164', '791', '3955', '10/10/2097') ],
  [ $vals->('Subtotal', '6328', '1582', '7910', '0', '0', '0', '7910', '6328', '1582', '7910', '-') ],
  [ $vals->('PDDE QUALIDADE / Educacao Conectada', '0', '2451', '2451', '0', '0', '0', '2451', '0', '2451', '2451', '14/11/2097') ],
  [ 'AC', 'RIO BRANCO', 'ADMINISTRAÇÃO PÚBLICA MUNICIPAL', '60729002', 'ESC SEM UEX', '', '', '', '04.012.548/0001-02', 'Ativa',
    '(68) 3000-0000', 'EEx', 'ok', 'PDDE / PDDE Basico - 1 Parcela', '1000', '0', '1000', '0', '0', '0', '1000', '1000', '0', '1000', '-' ],
);
# A rede estadual em duas partes (lotes de municípios), como nas UFs grandes.
$escola->('1_p02',
  [ 'AC', 'XAPURI', 'ADMINISTRAÇÃO PÚBLICA ESTADUAL', '60729004', 'EE XAPURI', '60.729.000/0004-04', 'APM EE XAPURI', 'Ativa',
    '04.033.254/0001-67', 'Ativa', '(68) 3000-0002', 'ok', 'ok', 'PDDE / PDDE Basico - 1 Parcela', '500', '0', '500',
    '0', '0', '0', '500', '500', '0', '500', '01/04/2097' ],
);
$escola->('1_p01',
  [ 'AC', 'RIO BRANCO', 'ADMINISTRAÇÃO PÚBLICA ESTADUAL', '60729003', 'EE TESTE', '60.729.000/0003-03', 'APM EE TESTE', 'Ativa',
    '04.033.254/0001-67', 'Ativa', '(68) 3000-0001', 'ok', 'ok', 'PDDE / PDDE Basico - 1 Parcela', '1.234,50', '0', '1.234,50',
    '0', '0', '0', '1.234,50', '1.234,50', '0', '1.234,50', '01/04/2097' ],
);

my @CAB_PC = ('Ano', 'Programa', 'Região', 'UF', 'Município', 'Entidade Executora - EEx', 'CNPJ EEx',
  'Situação Prestação de Contas EEx', 'Suspensão de Pagamento EEx', 'Nome da Escola', 'Código da Escola',
  'CNPJ da Executora', 'Situação Prestação de Contas UEx', 'Suspensão de Pagamento UEx', 'Valor Total Previsto');
for my $prog (qw(02 0A 0B)) {
  my @l = $prog eq '02' ? (
    [ $ANO, 'PDDE', 'NORTE', 'AC', 'CRUZEIRO DO SUL', 'PREF MUN', '04012548000102', 'Adimplente', 'NAO', 'ESC 17 DE NOVEMBRO',
      '60729001', '60729000000101', 'Inadimplente', 'SIM', '13.230,00' ],
    [ $ANO, 'PDDE', 'NORTE', 'AC', 'RIO BRANCO', 'SEC EST', '04033254000167', 'Adimplente', 'NAO', 'EE TESTE',
      '60729003', '60729000000303', 'Adimplente', 'NAO', '9.610,00' ],
  ) : ();
  XlsxFixture::escrever("$D/prestacao/pc_${ANO}_AC_$prog.xlsx", [ $topo->('Situação de Prestação de Contas'), \@CAB_PC, @l ]);
}

my $raw = tempdir(CLEANUP => 1);
my $job = EduMaps::Ingestion::Job::PDDEInfo->new(app => $t->app, log => $t->app->log, config => { raw_dir => $raw }, pausa => 0);

subtest 'ler_escola: continuação, Subtotal fora, sem telefone nem contas' => sub {
  my $r = $job->ler_escola("$D/escola/escola_${ANO}_AC_rede2.xlsx", $ANO);
  is(scalar @$r, 4, 'quatro destinações (o Subtotal fica fora)');
  my %k = map { ("$_->{codigo_inep}|$_->{destinacao}" => $_) } @$r;
  my $p2 = $k{'60729001|PDDE / PDDE Basico - 2 Parcela'};
  is($p2->{cnpj_uex}, '60729000000101', 'a linha de continuação herda a escola e a UEx');
  is($p2->{data_pagamento}, '2097-10-10', 'a data');
  is($p2->{programa}, 'PDDE', 'o programa é o prefixo da destinação');
  is($k{'60729001|PDDE QUALIDADE / Educacao Conectada'}{pago_capital}, 2451, 'capital');
  is($k{'60729002|PDDE / PDDE Basico - 1 Parcela'}{cnpj_uex}, undef, 'escola sem UEx: CNPJ nulo');
  is($k{'60729002|PDDE / PDDE Basico - 1 Parcela'}{data_pagamento}, undef, "data '-' vira nula");
  ok(!exists $p2->{telefone}, 'o telefone não é lido');
  is($p2->{pc_texto}, 'UEx: sem pendência', '#717: o texto da prestação de contas, herdado na continuação');
  ok(!grep({ grep { defined && /0000099430|1761/ } values %$_ } @$r), 'nada da aba 2 (contas)');
};

subtest 'ler_prestacao: situação e suspensão' => sub {
  my $r = $job->ler_prestacao("$D/prestacao/pc_${ANO}_AC_02.xlsx", $ANO, '02');
  is(scalar @$r, 2, 'duas escolas');
  is($r->[0]{situacao_uex}, 'Inadimplente', 'situação da UEx');
  is($r->[0]{suspensao_uex}, 1, 'suspensão SIM');
  is($r->[1]{suspensao_uex}, 0, 'suspensão NAO');
  is($r->[0]{valor_previsto}, 13230, 'valor com milhar e vírgula');
};

subtest 'run: carga do ano e UF, idempotente, com o import_metadata' => sub {
  my $n = $job->run({ ano => $ANO, ufs => 'AC', dir => $D });
  is($n, 6, 'seis repasses (quatro da municipal, dois da estadual, que veio em duas partes)');
  my ($c) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_repasse WHERE ano = ?', {}, $ANO);
  is($c, 6, 'no banco');
  my ($xap) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_repasse WHERE ano = ? AND codigo_inep = 60729004', {}, $ANO);
  is($xap, 1, 'a escola da 2ª parte entrou');
  my ($v) = $dbh->selectrow_array(q{SELECT pago_total::float8 FROM clean.pdde_fnde_repasse WHERE ano = ? AND codigo_inep = 60729003}, {}, $ANO);
  is($v, 1234.5, 'o valor "1.234,50" da estadual');
  my ($pc) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_prestacao WHERE ano = ?', {}, $ANO);
  is($pc, 2, 'as situações');
  $job->run({ ano => $ANO, ufs => 'AC', dir => $D });
  my ($c2) = $dbh->selectrow_array('SELECT count(*) FROM clean.pdde_fnde_repasse WHERE ano = ?', {}, $ANO);
  is($c2, 6, 'rodar de novo não duplica');
  my ($nota) = $dbh->selectrow_array(q{SELECT notes FROM clean.import_metadata WHERE table_name = 'clean.pdde_fnde_repasse' ORDER BY import_timestamp DESC LIMIT 1});
  like($nota, qr/Não carregados: contas bancárias, saldos e telefone/, 'a nota do import_metadata');
  is([ $job->tabelas ], ['clean.pdde_fnde_repasse', 'clean.pdde_fnde_prestacao'], 'tabelas()');
};

subtest '_arquivos_escola: a UF inteira falha -> lotes de municípios (sem rede)' => sub {
  my (@pedidos);
  my $mun = join ',', map { qq{{"CO_MUNICIPIO_FNDE":"$_","NO_MUNICIPIO":"M$_","SG_UF":"BA"}} } 290001 .. 290045;
  no warnings qw(redefine once);
  local *EduMaps::Ingestion::Job::PDDEInfo::download_file = sub ($self, $url, $dest, $h, %o) {
    push @pedidos, [ $url, $o{nome} ];
    die "HTTP 504 Gateway Timeout\n" if $url =~ /CO_MUNICIPIO_FNDE=\*/;
    return "/tmp/$o{nome}";
  };
  local *EduMaps::Ingestion::Job::PDDEInfo::fetch_with_retry = sub ($self, $url) {
    return Mojo::Message::Response->new->body("\x{FEFF}[$mun]");
  };
  my $arqs = $job->_arquivos_escola(undef, $ANO, 'BA', 2);
  is($arqs, ["/tmp/escola_${ANO}_BA_rede2_p01.xlsx", "/tmp/escola_${ANO}_BA_rede2_p02.xlsx"], 'dois lotes (45 municípios, 40 por lote)');
  like($pedidos[1][0], qr/CO_MUNICIPIO_FNDE=290001,290002,.*,290040$/, '1º lote: 40 municípios na lista');
  like($pedidos[2][0], qr/CO_MUNICIPIO_FNDE=290041,.*,290045$/, '2º lote: os 5 restantes');
};

subtest 'run: argumentos inválidos' => sub {
  like(dies { $job->run({}) }, qr/informe ano/, 'sem ano');
  like(dies { $job->run({ ano => $ANO, ufs => 'XX' }) }, qr/UF inválida/, 'UF inválida');
};

done_testing;
