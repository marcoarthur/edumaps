# t/04-api/rede/mes_referencia.t
# #1120 (rodada EQ, EQ-03): o mesmo mês da folha nas duas páginas da rede.
# O indício de acúmulo e a equipe das escolas usam o mês de referência da
# analytics.folha_mes_ref: o mais recente fora janeiro e com a maior parte
# das pessoas em escola. Aqui: novembro completo, dezembro só no total da
# Secretaria (parcial) e janeiro (férias) -> as duas páginas abrem em novembro.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::FolhaAcumulo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('folha_mes_ref ausente (migration nao aplicada)')
  unless $dbh->selectrow_array("SELECT to_regclass('analytics.folha_mes_ref')");

my $ANO   = 1996;              # um ano da folha só deste arquivo
my $MUN   = 9990317;
my $C6    = substr($MUN, 0, 6);
my $INEP  = '60120001';
my $P     = sprintf '%04d', $$ % 10000;
my $REDE  = "mesref.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

sub limpa {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE ano = ? AND cod_municipio = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM analytics.folha_equipe_escola WHERE ano = ? AND cod6 = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM clean.folha_acumulo_pessoa WHERE ano = ? AND cod6 = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM analytics.folha_acumulo_rede WHERE ano = ? AND cod6 = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP);
}
limpa();
END { limpa() }

$dbh->do(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2005, ?, 'Escola Mês', 3, ?, 'Vila Mês', 'ZZ', 1)}, {}, $INEP, $MUN);
my $ins = $dbh->prepare(q{INSERT INTO clean.remuneracao_municipal
  (ano, mes, cod_municipio, cod_inep, cpf, nome_profissional, categoria, tipo, carga_horaria, situacao, salario_total)
  VALUES (?, ?, ?, ?, ?, ?, 'Docente habilitado em curso de pedagogia', 'Profissionais do magistério', ?, 'Efetivo', 1000)});
# novembro: 3 pessoas na escola, uma delas com 70 h (indício)
$ins->execute($ANO, 'Novembro', $C6, $INEP, "xxx.120.00$_-xx", "PESSOA MES $_", $_ == 1 ? 70 : 40) for 1 .. 3;
# dezembro: só 1 pessoa, no total da Secretaria (mês parcial)
$ins->execute($ANO, 'Dezembro', $C6, 99999999, 'xxx.120.009-xx', 'PESSOA MES 9', 40);
# janeiro: as 3 na escola, sem o indício
$ins->execute($ANO, 'Janeiro', $C6, $INEP, "xxx.120.00$_-xx", "PESSOA MES $_", 40) for 1 .. 3;
$dbh->do('SELECT analytics.refresh_folha_equipe_municipio(?, ?)', {}, $ANO, $C6);
$dbh->do('SELECT analytics.refresh_folha_acumulo_pedaco(?, ?)', {}, $ANO, '1');

is [ $dbh->selectrow_array('SELECT mes, completo FROM analytics.folha_mes_ref WHERE cod6 = ? AND ano = ?', {}, $C6, $ANO) ],
  [ 11, 1 ], 'o mês de referência: novembro (dezembro parcial, janeiro de férias)';

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Mês', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $H = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->tx->res->json->{token} };

my $acu = $t->get_ok("/api/rede/acumulo?ano=$ANO", $H)->status_is(200)->tx->res->json->{redes}[0];
my $eq  = $t->get_ok("/api/rede/equipe?ano=$ANO", $H)->status_is(200)->tx->res->json->{redes}[0];
is $acu->{mes}, 11, 'o indício de acúmulo abre em novembro';
is $eq->{mes}, 11, 'a equipe abre em novembro';
is $acu->{acima_60}, 1, 'e o indício é o de novembro';

my $c2 = EduMaps::Model::FolhaAcumulo->contagens($dbh, [$C6], $ANO);
is $c2->{$C6}{mes}, 11, 'a comparação da UF usa o mesmo mês';

done_testing;
