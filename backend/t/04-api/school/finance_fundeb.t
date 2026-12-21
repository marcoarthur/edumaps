# t/04-api/school/finance_fundeb.t
# #611 (QE-02 da P2): a folha e o Fundeb no painel da rede. A receita do
# Fundeb vem do DCA (SICONFI, Anexo I-C), anual. Ano com DCA: a parte da
# receita paga pela parcela de 70% e a parte com a adequação ao piso. Ano
# sem DCA: a adequação contra a receita do último ano com DCA.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::School;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

plan skip_all => 'clean.siconfi_receita ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_receita')");

my $INEP   = '60061101';   # escola municipal sem folha própria
my $CO_MUN = '6006111';
my $MUN    = '600611';
my $SEC    = 99999999;

sub limpar {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ?', {}, $CO_MUN);
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, $CO_MUN);
}
limpar();
END { limpar(); $dbh->do('SELECT analytics.refresh_salario_rede()') if $dbh }   # #1024: a folha agregada

my ($ano_censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
$dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, tp_situacao_funcionamento)
          VALUES (?, ?, ?, 3, ?, 1)', {}, $ano_censo, $INEP, 'Escola Fundeb', $CO_MUN);
my $f = $dbh->prepare('INSERT INTO clean.remuneracao_municipal
   (ano, mes, nome_profissional, cpf, cod_inep, escola, cod_municipio, rede, categoria, tipo, salario_total,
    salario_fundeb_max, salario_fundeb_min, salario_outros)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0)');
# 2025: R$ 900 da parcela de 70% e R$ 100 da de 30%, em dois meses
$f->execute(2025, $_, 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 500, 450, 50)
  for qw(Janeiro Fevereiro);
$f->execute(2026, 'Janeiro', 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 500, 450, 50);

$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, $CO_MUN, 'Teste Fundeb', 'XX');
my $r = $dbh->prepare(q{INSERT INTO clean.siconfi_receita
   (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita, valor, classificacao, dt_snapshot)
   VALUES (?, 2025, 'fundeb', ?, 'x', ?, 'realizada', ?)});
# o snapshot mais recente vale; a complementação soma à receita
$r->execute($CO_MUN, '1.7.5.1.00.0.0', 999, '2026-01-01');
$r->execute($CO_MUN, '1.7.5.1.00.0.0', 1000, '2026-05-01');
$r->execute($CO_MUN, '1.7.1.5.00.0.0', 200, '2026-05-01');

subtest 'ano com DCA: a parte da receita paga pela parcela de 70%' => sub {
  my $j = $t->get_ok("/api/school/$INEP/finance?ano=2025")->status_is(200)->tx->res->json;
  is $j->{origem}, 'rede', 'painel da rede';
  my $x = $j->{fundeb};
  is [ @$x{qw(ano_receita referencia receita complementacao pago_70 parte_70 meses_folha)} ],
     [2025, 0, 1200, 200, 900, 75, 2], 'R$ 900 de R$ 1.200 (75%), em 2 meses de folha';
  like $x->{fonte}, qr/DCA, Anexo I-C/, 'a fonte dita';
};

subtest '#614: o mesmo bloco pelo município' => sub {
  my $x = $t->get_ok("/api/city/$CO_MUN/finance?ano=2025")->status_is(200)->tx->res->json->{fundeb};
  is [ @$x{qw(ano_receita receita pago_70 parte_70)} ], [2025, 1200, 900, 75], 'a parte do Fundeb pelo município';
};

subtest 'ano sem DCA: só a referência do último ano' => sub {
  my $x = $t->get_ok("/api/school/$INEP/finance?ano=2026")->status_is(200)->tx->res->json->{fundeb};
  is [ @$x{qw(ano_receita referencia receita pago_70 parte_70)} ], [2025, 1, 1200, undef, undef],
     'a receita de 2025 como referência, sem a parte paga';
};

subtest 'a adequação ao piso em 13 salários' => sub {
  my $model = EduMaps::Model::School->new(schema => $t->app->schema);
  my $fx = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 900 }, { abaixo_piso_diferenca_mensal => 10 }, 12);
  is [ @$fx{qw(custo_piso_ano parte_custo_piso parte_70_com_piso)} ], [130, 10.8, 85.8], 'R$ 130 no ano: 10,8% da receita, 85,8% com a folha';
  my $ref = $model->_folha_fundeb($dbh, $MUN, 2026, undef, { abaixo_piso_diferenca_mensal => 10 }, 1);
  is [ @$ref{qw(referencia parte_custo_piso parte_70_com_piso)} ], [1, 10.8, undef], 'em 2026, contra a receita de 2025';
};

subtest '#1024: o resumo enxuto da página do dinheiro bate com o painel' => sub {
  require EduMaps::Model::DinheiroMunicipio;
  my $M = 'EduMaps::Model::DinheiroMunicipio';
  $dbh->do('SELECT analytics.refresh_salario_rede()');   # a folha agregada (#947)
  my $model = EduMaps::Model::School->new(schema => $t->app->schema);
  for my $ano (undef, 2025, 2026) {
    my $cheio  = $M->resumo_folha($model->financial_summary({ codigo_ibge => $CO_MUN, (defined $ano ? (ano => $ano) : ()) }));
    my $enxuto = $M->resumo_folha($model->folha_resumo_rede($CO_MUN, $ano));
    is $enxuto, $cheio, 'o mesmo resumo em ' . ($ano // 'o ano mais recente');
  }
  is $model->folha_resumo_rede($CO_MUN, 2019)->{error}, 'ano_sem_folha', 'ano sem folha: erro, como no painel';
  my $d = $t->get_ok("/api/city/$CO_MUN/dinheiro")->status_is(200)->tx->res->json;
  is [ @{ $d->{folha} }{qw(ano total fundeb_70 profissionais)} ], [2026, 500, 450, 1], 'a rota usa o resumo do ano mais recente';
};

subtest 'sem o bloco fora do painel da rede ou sem DCA' => sub {
  my $model = EduMaps::Model::School->new(schema => $t->app->schema);
  is $model->_folha_fundeb($dbh, '600612', 2025, undef, undef, 1), undef, 'município sem DCA';
  is $model->_folha_fundeb($dbh, $MUN, 2024, undef, undef, 1), undef, 'só DCA de anos seguintes';
};

subtest '#618: mês pela metade, a parte estimada com um mês típico' => sub {
  my $model = EduMaps::Model::School->new(schema => $t->app->schema);
  # março típico e abril pela metade; dezembro (13º) fora do mês típico
  $f->execute(2025, 'Março', 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 500, 450, 50);
  $f->execute(2025, 'Abril', 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 200, 150, 50);
  $f->execute(2025, 'Dezembro', 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 1000, 900, 100);
  # #658: maio a novembro típicos (sem mês ausente no meio do ano)
  $f->execute(2025, $_, 'ANA', 'xxx.ANA.611-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 500, 450, 50)
    for qw(Maio Junho Julho Agosto Setembro Outubro Novembro);
  my $x = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 2400 }, undef, 5, [4]);
  is [ @$x{qw(meses_incompletos pago_70 pago_70_estimado parte_70 parte_70_estimada)} ],
     [[4], 2400, 2700, 200, 225], 'abril levado à mediana (450) dos meses completos sem dezembro';
  my $sem = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 2400 }, undef, 5, []);
  is [ @$sem{qw(meses_incompletos pago_70_estimado parte_70_estimada)} ], [[], undef, undef], 'sem mês incompleto, sem estimativa';
  # #658 (QG-09 da P5): o mês sem registro (junho) também entra como mês típico
  $dbh->do(q{DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ? AND ano = 2025 AND mes = 'Junho'}, {}, $MUN);
  my $aus = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 2400 }, undef, 5, [4]);
  is [ @$aus{qw(meses_incompletos pago_70_estimado)} ], [[4, 6], 3150], 'abril pela metade e junho ausente, os dois no mês típico';
  my $so = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 2400 }, undef, 5, []);
  is [ @$so{qw(meses_incompletos pago_70_estimado)} ], [[6], 2850], 'só o ausente também tem estimativa';
  # #664 (QG-12 da P5): a estimada passaria de 100% (1.100 + 300 de abril e
  # 450 de junho, ausente: 1.850 de 1.200) com a declarada abaixo: vale a
  # declarada, a estimada fica descartada
  my $ac = $model->_folha_fundeb($dbh, $MUN, 2025, { fundeb_70 => 1100 }, undef, 12, [4]);
  is [ @$ac{qw(parte_70 parte_70_estimada pago_70_estimado estimada_descartada)} ], [91.7, undef, undef, 154.2],
     'a estimada de 154,2% descartada; vale a declarada de 91,7%';
  my $ref = $model->_folha_fundeb($dbh, $MUN, 2026, undef, undef, 1, [1]);
  is $ref->{parte_70_estimada}, undef, 'ano sem receita: sem estimativa';
  $dbh->do(q{DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ? AND ano = 2025 AND mes IN ('Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro')}, {}, $MUN);
};

done_testing;
