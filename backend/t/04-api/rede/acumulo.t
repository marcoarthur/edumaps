# t/04-api/rede/acumulo.t
# #1117 (rodada BP, BP-02): o indício de acúmulo na folha do SIOPE.
#
#   * a pessoa conta uma vez por município, escola, função e carga: as linhas
#     repetidas do SIOPE (uma por fonte) não somam a carga;
#   * a carga é somada em todos os municípios; quem está em 2 ou mais conta em
#     cada rede, com os outros municípios;
#   * em público (/api/redes/acumulo) só as contagens; os nomes só na conta da
#     própria rede (/api/rede/acumulo), e nunca o CPF (D-BP-1);
#   * a tabela com os nomes não é legível pelo edumaps_leitor.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('folha_acumulo ausente (migration nao aplicada)')
  unless $dbh->selectrow_array("SELECT to_regclass('clean.folha_acumulo_pessoa')");

# Um ano da folha só deste arquivo (outros testes da folha usam 2002 a 2026)
# e municípios que não existem (UF 99).
my $ANO  = 1998;
my $M1   = 9990117;   # a rede da conta
my $M2   = 9990127;   # o outro município (outro código de 6 dígitos)
my ($C1, $C2) = (substr($M1, 0, 6), substr($M2, 0, 6));
my $P    = sprintf '%04d', $$ % 10000;
my $REDE = "acumulo.rede.$P\@edumaps.test";
# A escola da rede no Censo (o vínculo da rede exige o município no Censo).
my $INEP = '60117001';

sub limpa {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE ano = ?', {}, $ANO);
  $dbh->do('DELETE FROM clean.folha_acumulo_pessoa WHERE ano = ?', {}, $ANO);
  $dbh->do('DELETE FROM analytics.folha_acumulo_rede WHERE ano = ?', {}, $ANO);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP);
}
limpa();
END { limpa() }

$dbh->do(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2004, ?, 'Escola Acúmulo', 3, ?, 'Vila Acúmulo', 'ZZ', 1)}, {}, $INEP, $M1);

my $ins = $dbh->prepare(q{INSERT INTO clean.remuneracao_municipal
  (ano, mes, cod_municipio, cod_inep, cpf, nome_profissional, categoria, tipo, carga_horaria, situacao, salario_total)
  VALUES (?, ?, ?, ?, ?, ?, 'Docente habilitado em curso de pedagogia', 'Profissionais do magistério', ?, 'Efetivo', 1000)});
my $linha = sub ($mes, $cod, $inep, $cpf, $nome, $carga) { $ins->execute($ANO, $mes, $cod, $inep, $cpf, $nome, $carga) };

# Ana: 40 h numa escola, em 2 linhas (fundeb e outras fontes) -> 40 h, sem indício
$linha->('Dezembro', $C1, 60117001, 'xxx.901.001-xx', 'ANA TESTE', 40) for 1 .. 2;
# Bia: 40 h + 30 h em duas escolas da rede -> 70 h, acima de 60
$linha->('Dezembro', $C1, 60117001, 'xxx.902.002-xx', 'BIA TESTE', 40);
$linha->('Dezembro', $C1, 60117002, 'xxx.902.002-xx', 'BIA TESTE', 30);
# Caio: 20 h na rede e 20 h no outro município -> 40 h, em outro município
$linha->('Dezembro', $C1, 60117002, 'xxx.903.003-xx', 'CAIO TESTE', 20);
$linha->('Dezembro', $C2, 60118001, 'xxx.903.003-xx', 'CAIO TESTE', 20);
# Duda: 50 h na rede e 40 h no outro -> 90 h, as duas marcas
$linha->('Dezembro', $C1, 99999999, 'xxx.904.004-xx', 'DUDA TESTE', 50);
$linha->('Dezembro', $C2, 60118001, 'xxx.904.004-xx', 'DUDA TESTE', 40);
# Edu: só em novembro, com 70 h -> fora do mês de referência (dezembro)
$linha->('Novembro', $C1, 60117001, 'xxx.905.005-xx', 'EDU TESTE', 70);
# CPF fora do padrão: pedaço "outro"
$linha->('Dezembro', $C1, 60117001, '00011122233', 'FABI TESTE', 70);

$dbh->do('SELECT analytics.refresh_folha_acumulo_pedaco(?, ?)', {}, $ANO, $_) for '9', 'outro';

my $M = 'EduMaps::Model::FolhaAcumulo';
require EduMaps::Model::FolhaAcumulo;

subtest 'contagens: as linhas repetidas não somam a carga' => sub {
  my $c = $M->contagens($dbh, [ $C1, $C2 ], $ANO);
  is $c->{$C1}{mes}, 12, 'o mês de referência é o último declarado';
  is [ @{ $c->{$C1} }{qw(pessoas acima_60 acima_80 outro_municipio algum)} ], [ 5, 3, 1, 2, 4 ],
    'rede: 5 pessoas; Bia, Duda e Fabi acima de 60; Duda acima de 80; Caio e Duda em outro município';
  is [ @{ $c->{$C2} }{qw(pessoas acima_60 outro_municipio)} ], [ 2, 1, 2 ], 'o outro município conta as mesmas pessoas';
  my ($ana) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.folha_acumulo_pessoa
    WHERE ano = ? AND nome_profissional = 'ANA TESTE'}, {}, $ANO);
  is $ana, 0, 'Ana, com 40 h em duas linhas, não é marcada';
};

subtest 'em público: só contagens, sem nome nem CPF' => sub {
  $t->get_ok('/api/redes/acumulo?uf=XX')->status_is(400)->json_is('/erro' => 'uf_invalida');
  $t->get_ok('/api/redes/acumulo?uf=MT&porte=gigante')->status_is(400)->json_is('/erro' => 'porte_invalido');
  $t->get_ok('/api/redes/acumulo?uf=MT&ano=20x5')->status_is(400)->json_is('/erro' => 'ano_invalido');
  my $r = $t->get_ok('/api/redes/acumulo?uf=MT')->status_is(200)->tx->res->json;
  is $r->{metodo}, 'acumulo-v1', 'o método citável';
  like $r->{aviso}, qr/indício, não irregularidade/, 'o aviso';
  like $r->{como}, qr/uma vez por município, escola, função e carga/, 'como se conta';
  my $txt = $t->tx->res->body;
  unlike $txt, qr/"nome"|xxx\.\d|TESTE/, 'nenhum nome nem CPF na resposta pública';
};

subtest 'a conta da rede vê os nomes da própria rede, sem CPF' => sub {
  my $pm = $t->app->model('Pesquisa');
  my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Acúmulo', email => $REDE, cargo => 'Técnica' });
  $pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $M1);
  my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
  my $H = { Authorization => "Bearer $tok" };

  $t->get_ok('/api/rede/acumulo')->status_is(401);
  $t->get_ok('/api/rede/acumulo?ano=19x8', $H)->status_is(400);
  my $r = $t->get_ok("/api/rede/acumulo?ano=$ANO", $H)->status_is(200)->tx->res->json;
  is $r->{ano}, $ANO, 'o ano pedido';
  my ($rede) = @{ $r->{redes} };
  is [ @{$rede}{qw(mes pessoas_folha algum)} ], [ 12, 5, 4 ], 'as contagens da rede';
  is [ map { $_->{nome} } @{ $rede->{pessoas} } ], [ 'DUDA TESTE', 'BIA TESTE', 'FABI TESTE', 'CAIO TESTE' ],
    'as quatro pessoas, da maior carga somada para a menor';
  my ($duda) = grep { $_->{nome} eq 'DUDA TESTE' } @{ $rede->{pessoas} };
  is [ @{$duda}{qw(carga_rede carga_total municipios escolas_rede)} ], [ 50, 90, 2, 0 ],
    'Duda: 50 h na rede (no total da Secretaria), 90 h somadas, 2 municípios';
  is $duda->{outros}, [ $C2 ], 'o outro município (sem nome na malha: o código)';
  ok ${ $duda->{acima_60} } && ${ $duda->{outro_municipio} }, 'as duas marcas';
  my ($bia) = grep { $_->{nome} eq 'BIA TESTE' } @{ $rede->{pessoas} };
  is [ @{$bia}{qw(carga_total escolas_rede)} ], [ 70, 2 ], 'Bia: 70 h em 2 escolas da rede';
  unlike $t->tx->res->body, qr/xxx\.\d|"cpf"/, 'nenhum CPF';
  ok !(grep { $_->{nome} eq 'EDU TESTE' } @{ $rede->{pessoas} }), 'Edu (só em novembro) fica fora do mês de referência';
};

subtest 'a tabela com os nomes não é legível pelo edumaps_leitor' => sub {
  plan skip_all => 'papel edumaps_leitor ausente'
    unless $dbh->selectrow_array(q{SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor'});
  ok !$dbh->selectrow_array(q{SELECT has_table_privilege('edumaps_leitor', 'clean.folha_acumulo_pessoa', 'SELECT')}),
    'clean.folha_acumulo_pessoa sem SELECT';
};

done_testing;
