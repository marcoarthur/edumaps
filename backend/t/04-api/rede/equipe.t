# t/04-api/rede/equipe.t
# #1116 (rodada BP, BP-01): a equipe da escola e da rede pela folha do SIOPE.
#
#   * a pessoa conta uma vez por escola (as linhas por fonte não somam);
#   * funções agrupadas e vínculos; quem está em 2 escolas da rede;
#   * a linha do total da Secretaria conta só quem não tem escola;
#   * o gestor vê a equipe da escola dele e quem está também em outra escola;
#   * a rede vê cada escola e busca pelo nome dentro da rede (3 letras ou mais);
#   * nenhum CPF sai; janeiro e o mês só da Secretaria não viram o padrão.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('folha_equipe ausente (migration nao aplicada)')
  unless $dbh->selectrow_array("SELECT to_regclass('analytics.folha_equipe_escola')");

# Um ano da folha só deste arquivo e um município que não existe (UF 99).
my $ANO   = 1997;
my $MUN   = 9990217;
my $C6    = substr($MUN, 0, 6);
my $A     = '60116001';    # a escola do gestor
my $B     = '60116002';    # a outra escola da rede
my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "equipe.gestor.$P\@edumaps.test";
my $REDE  = "equipe.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

sub limpa {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE ano = ? AND cod_municipio = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM analytics.folha_equipe_escola WHERE ano = ? AND cod6 = ?', {}, $ANO, $C6);
  $dbh->do('DELETE FROM analytics.folha_efetivos_rede WHERE ano = ? AND cod6 = ?', {}, $ANO, $C6)
    if $dbh->selectrow_array("SELECT to_regclass('analytics.folha_efetivos_rede')");
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade IN (?, ?)', {}, $A, $B);
}
limpa();
END { limpa() }

my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2004, ?, ?, 3, ?, 'Vila Equipe', 'ZZ', 1)});
$ce->execute($A, 'Escola Equipe A', $MUN);
$ce->execute($B, 'Escola Equipe B', $MUN);

my $ins = $dbh->prepare(q{INSERT INTO clean.remuneracao_municipal
  (ano, mes, cod_municipio, cod_inep, cpf, nome_profissional, categoria, tipo, carga_horaria, situacao, salario_total)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1000)});
my $DOC = ['Docente habilitado em curso de pedagogia', 'Profissionais do magistério'];
my $AUX = ['Auxiliar/Assistente Educacional', 'Outros profissionais da educação'];
my $APO = ['Profissionais que exercem funções de secretaria escolar, alimentação escolar (merendeiras), multimeios didáticos e infraestrutura', 'Outros profissionais da educação'];
my $l = sub ($mes, $inep, $cpf, $nome, $f, $carga, $sit) { $ins->execute($ANO, $mes, $C6, $inep, $cpf, $nome, @$f, $carga, $sit) };

for my $mes ('Novembro', 'Janeiro') {
  # Ana: professora efetiva na A, em duas linhas (fontes) -> 1 pessoa
  $l->($mes, $A, 'xxx.161.001-xx', 'ANA EQUIPE', $DOC, 40, 'Efetivo') for 1 .. 2;
  # Bia: professora temporária na A e na B (está nas duas)
  $l->($mes, $A, 'xxx.162.002-xx', 'BIA EQUIPE', $DOC, 20, 'Temporário');
  $l->($mes, $B, 'xxx.162.002-xx', 'BIA EQUIPE', $DOC, 20, 'Temporário');
  # Caio: auxiliar efetivo na A
  $l->($mes, $A, 'xxx.163.003-xx', 'CAIO EQUIPE', $AUX, 30, 'Efetivo');
  # Duda: merendeira na B, também no total da Secretaria -> conta na B, não na Secretaria
  $l->($mes, $B, 'xxx.164.004-xx', 'DUDA EQUIPE', $APO, 40, 'Efetivo');
  $l->($mes, 99999999, 'xxx.164.004-xx', 'DUDA EQUIPE', $APO, 10, 'Efetivo');
  # Edu: só no total da Secretaria
  $l->($mes, 99999999, 'xxx.165.005-xx', 'EDU MARIANO', $APO, 40, 'Outros');
}
# Dezembro: só no total da Secretaria (como um mês que chegou sem escola)
$l->('Dezembro', 99999999, 'xxx.166.006-xx', "PESSOA $_", $APO, 40, 'Efetivo') for 1 .. 3;

$dbh->do('SELECT analytics.refresh_folha_equipe_municipio(?, ?)', {}, $ANO, $C6);
my $TEM_EFETIVOS = $dbh->selectrow_array("SELECT to_regclass('analytics.folha_efetivos_rede')");
$dbh->do('SELECT analytics.refresh_folha_efetivos_municipio(?, ?)', {}, $ANO, $C6) if $TEM_EFETIVOS;

subtest 'as contagens por escola' => sub {
  my %e = map { ($_->{cod_inep} => $_) } @{ $dbh->selectall_arrayref(
    'SELECT * FROM analytics.folha_equipe_escola WHERE ano = ? AND cod6 = ? AND mes = 11', { Slice => {} }, $ANO, $C6) };
  is [ @{ $e{$A} }{qw(pessoas magisterio auxiliar apoio efetivos temporarios multi_escola)} ], [ 3, 2, 1, 0, 2, 1, 1 ],
    'A: Ana (uma vez), Bia e Caio; Bia é temporária e está em 2 escolas';
  is [ @{ $e{$B} }{qw(pessoas apoio multi_escola)} ], [ 2, 1, 1 ], 'B: Bia e Duda';
  is $e{99999999}{pessoas}, 1, 'no total da Secretaria, só o Edu (a Duda tem escola)';
  is $e{99999999}{outros}, 1, 'o Edu tem outro vínculo';
};

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Equipe', email => $EMAIL, senha => $SENHA })->status_is(200);
my $H = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->tx->res->json->{token} };

subtest 'o gestor vê a equipe da escola e quem está em outra' => sub {
  $t->get_ok("/api/gestor/$A/equipe")->status_is(401);
  $t->get_ok("/api/gestor/$B/equipe", $H)->status_is(403);
  $t->get_ok("/api/gestor/$A/equipe?ano=19x7", $H)->status_is(400);
  my $r = $t->get_ok("/api/gestor/$A/equipe", $H)->status_is(200)->tx->res->json;
  is [ @{$r}{qw(ano mes)} ], [ $ANO, 11 ], 'novembro: janeiro e o dezembro só da Secretaria ficam fora do padrão';
  is $r->{escola}{pessoas}, 3, '3 pessoas';
  is $r->{escola}{pct_temporarios}, 33.3, '1 de 3 temporária';
  is $r->{rede}{pct_temporarios}, 40, 'a rede: 2 temporárias (Bia na A e na B) de 5 vínculos de escola';
  is [ map { $_->{nome} } @{ $r->{tambem_em_outra} } ], [ 'BIA EQUIPE' ], 'só a Bia está também em outra escola';
  is $r->{tambem_em_outra}[0]{outras}, [ { cod_inep => 0 + $B, nome => 'Escola Equipe B' } ], 'a outra escola, pelo nome do Censo';
  unlike $t->tx->res->body, qr/xxx\.\d|"cpf"/, 'nenhum CPF';
  my $jan = $t->get_ok("/api/gestor/$A/equipe?ano=$ANO", $H)->status_is(200)->tx->res->json;
  is $jan->{mes}, 11, 'com o ano pedido, o mesmo critério';
};

subtest 'em público, só as contagens da escola (#1122)' => sub {
  $t->get_ok("/api/school/$A/equipe?ano=19x7")->status_is(400);
  my $r = $t->get_ok("/api/school/$A/equipe")->status_is(200)->tx->res->json;
  is [ @{$r}{qw(ano mes)} ], [ $ANO, 11 ], 'o mesmo mês da conta da escola';
  is [ @{ $r->{escola} }{qw(pessoas pct_temporarios multi_escola)} ], [ 3, 33.3, 1 ], 'a composição em contagens';
  ok !exists $r->{tambem_em_outra}, 'sem a lista de quem está em outra escola';
  unlike $t->tx->res->body, qr/EQUIPE|xxx\.\d|"cpf"/, 'nenhum nome nem CPF';
};

subtest 'a rede vê as escolas e busca pelo nome dentro da rede' => sub {
  my $pm = $t->app->model('Pesquisa');
  my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Equipe', email => $REDE, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
  my $HR = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->tx->res->json->{token} };
  $t->get_ok('/api/rede/equipe')->status_is(401);
  $t->get_ok('/api/rede/equipe?nome=' . ('x' x 81), $HR)->status_is(400);
  my $r = $t->get_ok("/api/rede/equipe?ano=$ANO", $HR)->status_is(200)->tx->res->json;
  my ($rede) = @{ $r->{redes} };
  is [ @{$rede}{qw(mes pessoas_multi_escola so_secretaria)} ], [ 11, 1, 1 ], 'a rede: 1 pessoa em 2 escolas, 1 só na Secretaria';
  is $rede->{municipio}, 'Vila Equipe (ZZ)', 'o nome do município (do Censo, fora da malha)';
  is [ map { $_->{nome} } @{ $rede->{escolas} } ], [ 'Escola Equipe B', 'Escola Equipe A' ], 'na ordem da parte de temporários';
  is $rede->{busca}, undef, 'sem busca';
  if ($TEM_EFETIVOS) {   # #1121 (EQ-01): os efetivos do PNE, no mesmo mês
    my $e = $rede->{efetivos};
    is [ @{$e}{qw(mes magisterio magisterio_efetivos pct_magisterio)} ], [ 11, 2, 1, 50 ], 'magistério: Ana efetiva, Bia temporária';
    is [ @{$e}{qw(nao_docentes nao_docentes_efetivos pct_nao_docentes)} ], [ 3, 2, 66.7 ], 'não docentes: Caio e Duda efetivos, Edu outro vínculo';
    ok !${ $e->{meta_magisterio} } && ${ $e->{meta_nao_docentes} }, 'a meta: 90% no magistério (não), 50% nos não docentes (sim)';
    is [ @{$e}{qw(pessoas sem_vinculo)} ], [ 5, 1 ], 'o Edu é o único sem vínculo efetivo nem temporário';
    ok !${ $e->{vinculo_incerto} }, 'o vínculo é legível';
  }
  my $b = $t->get_ok("/api/rede/equipe?ano=$ANO&nome=bi", $HR)->status_is(200)->tx->res->json->{redes}[0]{busca};
  is $b, undef, 'menos de 3 letras: sem busca';
  $b = $t->get_ok("/api/rede/equipe?ano=$ANO&nome=bia", $HR)->status_is(200)->tx->res->json->{redes}[0]{busca};
  is $b->{total}, 1, 'acha a Bia';
  is [ map { $_->{nome} } @{ $b->{pessoas}[0]{escolas} } ], [ 'Escola Equipe A', 'Escola Equipe B' ], 'nas duas escolas';
  is $b->{pessoas}[0]{vinculos}, [ 'temporário' ], 'o vínculo';
  $b = $t->get_ok("/api/rede/equipe?ano=$ANO&nome=mariano", $HR)->status_is(200)->tx->res->json->{redes}[0]{busca};
  ok ${ $b->{pessoas}[0]{secretaria} } && !@{ $b->{pessoas}[0]{escolas} }, 'o Edu, só no total da Secretaria';
  unlike $t->tx->res->body, qr/xxx\.\d|"cpf"/, 'nenhum CPF';
};

subtest 'os efetivos das redes da UF (#1121)' => sub {
  $t->get_ok('/api/redes/efetivos?uf=XX')->status_is(400);
  $t->get_ok('/api/redes/efetivos?uf=MT&porte=zzz')->status_is(400);
  $t->get_ok('/api/redes/efetivos?uf=MT&ano=19x7')->status_is(400);
  my $r = $t->get_ok('/api/redes/efetivos?uf=MT')->status_is(200)->tx->res->json;
  is [ @{$r}{qw(meta_pct_magisterio meta_pct_nao_docentes)} ], [ 90, 50 ], 'as metas do PNE';
  unlike $t->tx->res->body, qr/"nome"|xxx\.\d/, 'só contagens';
};

done_testing;
