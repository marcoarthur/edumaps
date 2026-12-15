# t/04-api/base_analise_dinheiro.t
# #782 (DS-05 da P4): o dinheiro da educação dos municípios da UF num
# exercício, na base de análise. Uma linha por rede municipal, com os
# mesmos números da comparação de redes: os mínimos (minimos-v3, com o
# "fora do plausível"), o repasse federal por aluno, os programas sem
# registro, a execução (execucao-v1) e as pendências do PDDE no FNDE.
# UF AP e anos 2081–2083: nenhum outro teste usa (o cache do repasse é por
# UF e ano).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::Util ();

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

for my $tab (qw(siconfi_minimos_educacao siconfi_execucao_educacao transferencia_educ pdde_fnde_repasse)) {
  plan skip_all => "clean.$tab ausente" unless $dbh->selectrow_array("SELECT to_regclass('clean.$tab')");
}

my $UF  = 'AP';
my $ANO = 2082;
my %MUN  = (A => '6007821', B => '6007831');
my %INEP = (A => '60078211', B => '60078311');
my %CONV = (mun => '60078212', est => '60078213');   # #911: as conveniadas de A (com o município e com o estado)

sub limpar {
  for my $i (values %CONV) {
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $i);
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $i);
  }
  for my $k (keys %MUN) {
    $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.siconfi_minimos_educacao WHERE ente = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.siconfi_execucao_educacao WHERE ente = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ? AND exercicio = ?', {}, $MUN{$k}, $ANO);   # #906 (antes da malha: FK)
    $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, $MUN{$k});
  }
}
limpar();
END { limpar() }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my %MAT = (A => 100, B => 50);
for my $k (sort keys %MUN) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
            VALUES (?, ?, ?, 3, ?, ?, ?, 1)', {}, $censo, $INEP{$k}, "Escola $k", $MUN{$k}, "Dinheiro Teste $k", $UF);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)', {}, $censo, $INEP{$k}, $MAT{$k});
  $dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, $MUN{$k}, "Dinheiro Teste $k", $UF);
}
# #911: as conveniadas de A: com o município (25 matrículas, contam no Fundeb
# do município) e com o estado (30, não contam)
for ([$CONV{mun}, 1, 25], [$CONV{est}, 2, 30]) {
  my ($i, $tp, $n) = @$_;
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
            tp_situacao_funcionamento, in_poder_publico_parceria, tp_poder_publico_parceria) VALUES (?, ?, ?, 4, ?, ?, ?, 1, 1, ?)', {},
            $censo, $i, "Conveniada $tp", $MUN{A}, 'Dinheiro Teste A', $UF, $tp);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)', {}, $censo, $i, $n);
}
# os mínimos: A abaixo no MDE; B com o MDE em reais (fora do plausível) e na margem no Fundeb
my $m = $dbh->prepare(q{INSERT INTO clean.siconfi_minimos_educacao
  (ente, esfera, exercicio, bimestre, indicador, pct_aplicado, simplificado, dt_snapshot) VALUES (?, 'M', ?, 6, ?, ?, false, '2026-12-01')});
$m->execute($MUN{A}, $ANO, 'mde', 24.5);       $m->execute($MUN{A}, $ANO, 'fundeb_70', 75);
$m->execute($MUN{B}, $ANO, 'mde', 6297270.99); $m->execute($MUN{B}, $ANO, 'fundeb_70', 70.6);
# #906: o Fundeb do exercício. A: a base declarada (750 aplicados são 75%: 1000);
# B: a receita do DCA (400 do Fundeb e 100 de complementação: 20% da União)
$dbh->do("UPDATE clean.siconfi_minimos_educacao SET valor_apurado = 750 WHERE ente = ? AND indicador = 'fundeb_70'", {}, $MUN{A});
my $rc = $dbh->prepare(q{INSERT INTO clean.siconfi_receita (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita, valor, classificacao, dt_snapshot)
                         VALUES (?, ?, 'fundeb', ?, 'x', ?, 'realizada', '2026-12-01')});
$rc->execute($MUN{B}, $ANO, '1.7.5.1.00.0.0', 400);
$rc->execute($MUN{B}, $ANO, '1.7.1.5.00.0.0', 100);
# o repasse: A com o PNAE em 2081 e 2083 e não em 2082 (lacuna) e 500 de
# complementação do Fundeb em 2082 (5 por aluno); B com 200 de PNAE (4 por aluno)
my $te = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                         VALUES (?, 'x', ?, ?, ?, ?, '2083-12-31')});
$te->execute($MUN{A}, 'PNAE',   300, '2081-03-01', '2081-03-31');
$te->execute($MUN{A}, 'PNAE',   300, '2083-03-01', '2083-03-31');
$te->execute($MUN{A}, 'FUNDEB', 500, '2082-02-01', '2082-02-28');
$te->execute($MUN{B}, 'PNAE',   200, '2082-03-01', '2082-03-31');
# a execução: A pagou 60% da dotação da Educação (execução baixa)
$dbh->do(q{INSERT INTO clean.siconfi_execucao_educacao
  (ente, esfera, exercicio, bimestre, subfuncao, nome, dotacao_inicial, dotacao_atualizada, empenhado, liquidado, pago, dt_snapshot)
  VALUES (?, 'M', ?, 6, 0, 'Educação', 1000, 1000, 900, 700, 600, '2026-12-02')}, {}, $MUN{A}, $ANO);
# o FNDE: a escola de A com a pendência da prefeitura (EEx)
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, cnpj_uex, destinacao, programa, pago_total, pc_texto)
           VALUES (?, ?, ?, '60078200000101', 'PDDE / PDDE Basico - 1 Parcela', 'PDDE', 1000, ?)}, {},
  $ANO, $INEP{A}, $UF, "UEx: Não foi identificada pendência.\nEEx/EM: Há pendência de prestação de contas.");

sub ler_csv ($tx) {
  my $txt = Mojo::Util::decode('UTF-8', $tx->res->body);
  $txt =~ s/^\x{FEFF}//;
  my @l = map { [ map { s/^"|"$//gr } split /;/, $_, -1 ] } split /\r\n/, $txt;
  my $cab = shift @l;
  return ($cab, [ map { my %h; @h{@$cab} = @$_; \%h } @l ]);
}

my $tx = $t->get_ok("/api/base-analise/dinheiro-municipios.csv?uf=$UF&exercicio=$ANO")->status_is(200)
  ->content_type_like(qr{text/csv})
  ->header_like('Content-Disposition' => qr/dinheiro-municipios-$UF-$ANO\.csv/)->tx;
my ($cab, $linhas) = ler_csv($tx);
my %L = map { ($_->{codigo_ibge} => $_) } @$linhas;
ok $L{ $MUN{A} } && $L{ $MUN{B} }, 'as duas redes de teste';
is scalar(grep { $_->{uf} ne $UF } @$linhas), 0, 'só a UF pedida';
my $a = $L{ $MUN{A} };
my $b = $L{ $MUN{B} };
is [ @$a{qw(exercicio matriculas_rede mde_pct mde_marca fundeb70_marca metodo_minimos)} ], [$ANO, 100, '24,5', 'abaixo', 'cumpre', 'minimos-v4'], 'A: abaixo no MDE';
is [ @$b{qw(mde_pct mde_marca fundeb70_pct fundeb70_marca)} ], ['6,29727e+06', 'fora_do_plausivel', '70,6', 'na_margem'], 'B: o MDE fora do plausível, com o valor';
is [ @$a{qw(repasse_federal_total repasse_federal_por_aluno complementacao_fundeb_por_aluno programas_sem_registro)} ], [500, 5, 5, 'PNAE'], 'A: o repasse e a lacuna do PNAE';
is [ @$b{qw(repasse_federal_total repasse_federal_por_aluno complementacao_fundeb_por_aluno programas_sem_registro)} ], [200, 4, 0, ''], 'B: o repasse sem lacuna';
is [ @$a{qw(execucao_bimestre dotacao_atualizada empenhado pago pct_pago alertas_execucao metodo_execucao)} ], [6, 1000, 900, 600, 60, 1, 'execucao-v1'], 'A: a execução baixa';
is [ @$b{qw(execucao_bimestre dotacao_atualizada pago alertas_execucao)} ], ['', '', '', ''], 'B: sem a execução, vazio (nunca zero)';
is [ @$a{qw(escolas_municipais escolas_com_dado_fnde escolas_pendencia_uex escolas_pendencia_eex)} ], [1, 1, 0, 1], 'A: a pendência da prefeitura no FNDE';
is [ @$b{qw(escolas_municipais escolas_com_dado_fnde escolas_pendencia_eex)} ], [1, 0, 0], 'B: sem dado do FNDE';

# os mesmos números da comparação de redes
my $c = $t->get_ok("/api/redes/comparar?uf=$UF&ano_minimos=$ANO&ano_repasse=$ANO")->status_is(200)->tx->res->json;
my %CM = map { ($_->{codigo_ibge} => $_) } @{ $c->{minimos}{redes} };
my %CR = map { ($_->{codigo_ibge} => $_) } @{ $c->{repasse}{redes} };
is [ map { $CM{ $MUN{$_} }{mde}{marca} } qw(A B) ], [ $a->{mde_marca}, $b->{mde_marca} ], 'a marca do MDE igual à da comparação';
is [ map { $CR{ $MUN{$_} }{repasse_por_aluno} } qw(A B) ], [5, 4], 'o repasse por aluno igual ao da comparação';

# #906 (FU-01): o Fundeb do exercício na base e na comparação das redes
is [ @$a{qw(fundeb_exercicio fundeb_origem complementacao_uniao parte_uniao_fundeb_pct)} ], ['1000', 'base_declarada', '500', ''],
  'A: a base declarada, a complementação da CGU e sem a parte da União (só com o DCA)';
is [ @$b{qw(fundeb_exercicio fundeb_origem complementacao_uniao parte_uniao_fundeb_pct)} ], ['500', 'dca', '100', '20'],
  'B: a receita do DCA e a parte da União';
my $FA = $CM{ $MUN{A} }{fundeb};
is [ @$FA{qw(valor origem complementacao fonte_complementacao complementacao_por_matricula fundeb_por_matricula parte_uniao_pct)} ],
  [1000, 'base_declarada', 500, 'CGU', 4, 8, undef], 'a comparação: A por matrícula, com a conveniada do município (#911)';
is [ @$FA{qw(matriculas matriculas_rede matriculas_conveniadas)} ], [125, 100, 25], '#911: a rede e a conveniada com o município; a do estado fora';
is $CM{ $MUN{B} }{fundeb}{parte_uniao_pct}, 20, 'a comparação: B com a parte da União';

# outro exercício, sem dado das redes de teste: as colunas vazias
($cab, $linhas) = ler_csv($t->get_ok("/api/base-analise/dinheiro-municipios.csv?uf=$UF&exercicio=2081")->status_is(200)->tx);
%L = map { ($_->{codigo_ibge} => $_) } @$linhas;
is [ @{ $L{ $MUN{A} } }{qw(exercicio mde_marca repasse_federal_total)} ], [2081, '', 300], 'em 2081 (a UF sem mínimos no ano): a marca vazia, com o repasse daquele ano';

# erros
$t->get_ok('/api/base-analise/dinheiro-municipios.csv')->status_is(400);
$t->get_ok('/api/base-analise/dinheiro-municipios.csv?uf=XX')->status_is(400);
$t->get_ok("/api/base-analise/dinheiro-municipios.csv?uf=$UF&exercicio=20x1")->status_is(400);

# o dicionário: todas as colunas, com a descrição e a fonte
my ($dc, $dl) = ler_csv($t->get_ok('/api/base-analise/dinheiro-municipios-dicionario.csv')->status_is(200)->tx);
is $dc, [qw(coluna descricao fonte)], 'o cabeçalho do dicionário';
is [ map { $_->{coluna} } @$dl ], $cab, 'uma linha por coluna do CSV, na mesma ordem';
is scalar(grep { !length $_->{descricao} } @$dl), 0, 'toda coluna com descrição';

done_testing;
