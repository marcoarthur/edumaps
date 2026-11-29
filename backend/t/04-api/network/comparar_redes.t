# t/04-api/network/comparar_redes.t
# #648 (QG-04 da P5): as redes municipais da UF lado a lado. A folha inteira
# do SIOPE por aluno da rede municipal, a parte do Fundeb (DCA) paga pela
# parcela de 70%, o IDEB da rede por etapa e quem ficou sem folha.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Redes;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

plan skip_all => 'clean.siconfi_receita ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_receita')");

my $UF  = 'AC';
my $ANO = 2025;
# três redes de teste: A e B com folha, C sem
my %MUN = (A => '6006481', B => '6006491', C => '6006501');
my %INEP = (A => '60064811', B => '60064911', C => '60065011');
my $SEC = 99999999;

sub limpar {
  for my $k (keys %MUN) {
    $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ?', {}, substr($MUN{$k}, 0, 6));
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, $MUN{$k});
  }
}
limpar();
END { limpar(); $dbh->do('SELECT analytics.refresh_salario_rede()') if $dbh }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($ideb_ed) = $dbh->selectrow_array(q{SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = 'fundamental_i' AND sg_uf = ?}, {}, $UF);
$ideb_ed //= 2023;
my %POP = (A => 4_000, B => 30_000, C => 8_000);
my %MAT = (A => 50, B => 400, C => 50);
for my $k (sort keys %MUN) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
            VALUES (?, ?, ?, 3, ?, ?, ?, 1)', {}, $censo, $INEP{$k}, "Escola $k", $MUN{$k}, "Rede Teste $k", $UF);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)', {}, $censo, $INEP{$k}, $MAT{$k});
  $dbh->do('INSERT INTO clean.populacao_municipal (nome_municipio, populacao_estimada, codigo_ibge) VALUES (?, ?, ?)',
           {}, "Rede Teste $k", $POP{$k}, $MUN{$k});
  $dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, $MUN{$k}, "Rede Teste $k", $UF);
}
my $f = $dbh->prepare('INSERT INTO clean.remuneracao_municipal
   (ano, mes, nome_profissional, cpf, cod_inep, escola, cod_municipio, rede, categoria, tipo, salario_total,
    salario_fundeb_max, salario_fundeb_min, salario_outros)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
# A: R$ 1.000 na escola e R$ 500 na Secretaria (a folha inteira conta), R$ 1.200 da parcela de 70%
$f->execute($ANO, 'Janeiro', 'ANA', 'xxx.ANA.648-xx', $INEP{A}, 'Escola A', '600648', 'Municipal', 'Docente', 'Profissionais do magistério', 1000, 800, 100, 100);
$f->execute($ANO, 'Janeiro', 'BIA', 'xxx.BIA.648-xx', $SEC, 'SEC MUN', '600648', 'Municipal', 'Docente', 'Profissionais do magistério', 500, 400, 50, 50);
# B: R$ 2.000 na escola
$f->execute($ANO, 'Janeiro', 'CAU', 'xxx.CAU.648-xx', $INEP{B}, 'Escola B', '600649', 'Municipal', 'Docente', 'Profissionais do magistério', 2000, 2000, 0, 0);

# #650: a contagem do magistério vem da matview
$dbh->do('SELECT analytics.refresh_salario_rede()');

my $r = $dbh->prepare(q{INSERT INTO clean.siconfi_receita
   (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita, valor, classificacao, dt_snapshot)
   VALUES (?, ?, 'fundeb', ?, 'x', ?, 'realizada', ?)});
# só A tem DCA do ano; o snapshot mais recente vale e a complementação soma
$r->execute($MUN{A}, $ANO, '1.7.5.1.00.0.0', 9999, '2026-01-01');
$r->execute($MUN{A}, $ANO, '1.7.5.1.00.0.0', 1500, '2026-05-01');
$r->execute($MUN{A}, $ANO, '1.7.1.5.00.0.0', 500, '2026-05-01');

my $i = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
   VALUES (?, ?, ?, 'Municipal', ?, ?, ?)});
$i->execute($INEP{A}, $UF, $MUN{A}, $ideb_ed, 'fundamental_i', 5.4);
$i->execute($INEP{B}, $UF, $MUN{B}, $ideb_ed, 'fundamental_i', 6.1);

subtest 'as redes da UF lado a lado' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->status_is(200)->tx->res->json;
  is $j->{ano}, $ANO, 'o ano pedido';
  ok((grep { $_ == $ANO } @{ $j->{anos} }), 'o ano entre os anos com folha');
  my %r = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  my ($a, $b) = @r{ @MUN{qw(A B)} };
  ok $a && $b, 'as duas redes com folha';
  ok !$r{ $MUN{C} }, 'a rede sem folha fora da tabela';
  is [ @$a{qw(folha_total matriculas folha_por_aluno parte_secretaria)} ], [1500, 50, 30, 33.3],
     'A: R$ 1.500 (com a Secretaria) por 50 matrículas';
  is [ @$a{qw(fundeb_receita fundeb_parte_70)} ], [2000, 60], 'A: R$ 1.200 de R$ 2.000 do Fundeb';
  is [ @$b{qw(folha_por_aluno fundeb_parte_70)} ], [5, undef], 'B: R$ 5 por aluno, sem DCA';
  # #650: B tem 400 alunos para 1 profissional do magistério; A, 25 para 2
  is $a->{declaracao_parcial}, undef, 'A: sem a marca (25 alunos por profissional)';
  is [ @{ $b->{declaracao_parcial} }{qw(razao matriculas magisterio)} ], [400, 400, 1], 'B: declaração parcial provável';
  is [ @{ $j->{criterio_parcial} }{qw(base limite)} ], ['fixo', 30], 'com menos de 10 redes, o corte fixo de 30';
  is $a->{fundeb_nota}, undef, 'A: Fundeb de 60%, sem nota';
  # #651: a folha por aluno contra a mediana do porte (sem as de declaração parcial)
  is [ @$a{qw(mediana_porte redes_porte vs_mediana_porte)} ], [30, 1, 0], 'A: a própria mediana do porte (sozinha)';
  is $b->{vs_mediana_porte}, undef, 'B: declaração parcial, sem a diferença';
  is $a->{ideb}{anos_iniciais}{ideb}, 5.4, 'o IDEB da rede A';
  is $b->{ideb}{anos_finais}, undef, 'sem IDEB dos anos finais';
  is [ @$a{qw(porte populacao)} ], ['ate_5mil', 4000], 'o porte pela população';
  is $j->{ideb_edicao}{anos_iniciais}, $ideb_ed, 'a edição do IDEB';
  my @ord = map { $_->{codigo_ibge} } grep { $_->{codigo_ibge} =~ /^600(64[89]|650)/ } @{ $j->{redes} };
  is \@ord, [ @MUN{qw(A B)} ], 'da maior folha por aluno para a menor';
  ok((grep { $_->{codigo_ibge} eq $MUN{C} && $_->{matriculas} == 50 } @{ $j->{sem_folha} }), 'C entre as redes sem folha');
  ok $j->{cobertura}{redes_municipais} >= 3 && $j->{cobertura}{com_folha} >= 2, 'a cobertura conta as redes';
};

subtest 'o filtro de porte' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&porte=20_50mil")->status_is(200)->tx->res->json;
  my @nossas = grep { /^600(64[89]|650)/ } map { $_->{codigo_ibge} } @{ $j->{redes} };
  is \@nossas, [ $MUN{B} ], 'só a rede B (30 mil habitantes)';
  ok !(grep { $_->{codigo_ibge} eq $MUN{C} } @{ $j->{sem_folha} }), 'C (8 mil) fora do porte';
  is $j->{porte}, '20_50mil', 'o porte devolvido';
  # #651: a mediana do porte é da UF inteira, com ou sem o filtro
  my ($b) = grep { $_->{codigo_ibge} eq $MUN{B} } @{ $j->{redes} };
  is $b->{declaracao_parcial}{razao}, 400, 'B continua marcada com o filtro';
};

subtest '#650: o critério com 10 redes ou mais e a nota do Fundeb' => sub {
  my %redes = map { ("c$_" => { razao => 10 + $_ }) } 1 .. 9;
  $redes{x} = { razao => 100 };
  my $med = EduMaps::Model::Redes::_mediana(map { $_->{razao} } values %redes);
  is $med, 15.5, 'a mediana de 10 redes';
  my $R = 'EduMaps::Model::Redes';
  is $R->parcial({ redes => \%redes, limite => 2.5 * $med, mediana => $med, base => 'uf', n => 10 }, 'x')->{razao},
     100, 'acima de 2,5x a mediana: marcada';
  is $R->parcial({ redes => \%redes, limite => 2.5 * $med }, 'c9'), undef, 'abaixo: sem a marca';
  is [ map { EduMaps::Model::Redes->fundeb_nota($_) } 102.4, 49.9, 50, 100, undef ],
     ['acima_100', 'abaixo_50', undef, undef, undef], 'a nota do Fundeb';
};

subtest '#650: a marca no painel da rede' => sub {
  my $f = $t->get_ok("/api/city/$MUN{B}/finance?ano=$ANO")->status_is(200)->tx->res->json;
  is $f->{declaracao_parcial}{razao}, 400, 'B: a mesma marca no painel';
  my $fa = $t->get_ok("/api/city/$MUN{A}/finance?ano=$ANO")->status_is(200)->tx->res->json;
  is $fa->{declaracao_parcial}, undef, 'A: sem a marca';
};

subtest 'parâmetros inválidos' => sub {
  $t->get_ok('/api/redes/comparar?uf=XX')->status_is(400)->json_is('/erro', 'uf_invalida');
  $t->get_ok('/api/redes/comparar')->status_is(400);
  $t->get_ok("/api/redes/comparar?uf=$UF&porte=gigante")->status_is(400)->json_is('/erro', 'porte_invalido');
  $t->get_ok("/api/redes/comparar?uf=$UF&ano=25")->status_is(400)->json_is('/erro', 'ano_invalido');
};

done_testing;
