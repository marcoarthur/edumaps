# t/04-api/school/situacao.t
# #1081 (BU-01): a escola paralisada ou extinta no perfil e na sugestão.
#  - o perfil da escola fora de funcionamento diz a situação (o último Censo
#    em atividade e o último IDEB), em vez de "Escola não encontrada";
#  - o INEP fora do Censo é 404 (era 400);
#  - a sugestão de escola traz a situação no Censo.
# Escolas fictícias (INEP de prefixo 60, município 6010810), Censo no passado.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

my $INEP_PARALISADA = '60108101';
my $INEP_EXTINTA    = '60108102';
my $MUN = 6010810;

my $limpa = sub {
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN (?, ?)', {}, $INEP_PARALISADA, $INEP_EXTINTA);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade IN (?, ?)', {}, $INEP_PARALISADA, $INEP_EXTINTA);
};
$limpa->();
END { $limpa->() if $dbh }

my $esc = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (?, ?, ?, 3, ?, 'Município Teste 1081', 'ZZ', ?)});
# a paralisada funcionou em 2003 e 2004 e parou em 2005; a extinta, só 2005
$esc->execute($_->[0], $INEP_PARALISADA, 'Escola Teste Situacao 1081 Paralisada', $MUN, $_->[1]) for [2003, 1], [2004, 1], [2005, 2];
$esc->execute(2005, $INEP_EXTINTA, 'Escola Teste Situacao 1081 Extinta', $MUN, 3);
$dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
           VALUES (?, 'ZZ', ?, 'Municipal', 2003, 'fundamental_i', 4.6)}, {}, $INEP_PARALISADA, $MUN);

subtest 'o perfil da escola paralisada diz a situação' => sub {
  my $j = $t->get_ok("/api/school/$INEP_PARALISADA/profile")->status_is(200)->tx->res->json;
  my $f = $j->{fora_de_funcionamento};
  is [ @$f{qw(codigo_inep situacao rotulo ano_censo ultimo_censo_em_atividade municipio uf)} ],
     [ $INEP_PARALISADA, 'paralisada', 'paralisada', 2005, 2004, 'Município Teste 1081', 'ZZ' ], 'a situação no Censo mais recente da escola';
  is $f->{em_funcionamento}, 0, 'fora de funcionamento';
  is [ @{ $f->{ultimo_ideb} }{qw(ano etapa rotulo_etapa valor)} ], [2003, 'fundamental_i', 'anos iniciais', 4.6], 'o último IDEB';
  is $f->{frase}, 'Esta escola está paralisada no Censo Escolar de 2005. O último Censo em que ela funcionou é o de 2004. '
    . 'O último IDEB dela é de 2003 (anos iniciais): 4,6. O perfil compara a escola com as escolas em funcionamento; por isso, sem as comparações.',
    'a frase';
};

subtest 'a extinta, sem Censo em atividade nem IDEB' => sub {
  my $f = $t->get_ok("/api/school/$INEP_EXTINTA/profile")->status_is(200)->tx->res->json('/fora_de_funcionamento');
  is [ @$f{qw(situacao ano_censo ultimo_censo_em_atividade ultimo_ideb)} ], ['extinta', 2005, undef, undef], 'extinta em 2005';
  is $f->{frase}, 'Esta escola está extinta no Censo Escolar de 2005. O perfil compara a escola com as escolas em funcionamento; por isso, sem as comparações.',
    'a frase sem o último Censo e o IDEB';
};

subtest 'o INEP fora do Censo é 404' => sub {
  $t->get_ok('/api/school/99999999/profile')->status_is(404)
    ->json_is('/erro', 'escola_nao_encontrada')->json_like('/error', qr/não encontrada no Censo Escolar: INEP 99999999/);
};

subtest 'a sugestão traz a situação' => sub {
  my $s = $t->get_ok('/api/school/suggestions?q=Teste Situacao 1081')->status_is(200)->tx->res->json;
  my %por = map { ($_->{id} => $_) } @$s;
  is [ @{ $por{$INEP_EXTINTA} }{qw(situacao ano_censo)} ], ['extinta', 2005], 'a extinta';
  is [ map { "$_->{situacao}:$_->{ano_censo}" } grep { $_->{id} == $INEP_PARALISADA } @$s ], ['paralisada:2005'],
    'a paralisada uma vez só, no Censo mais recente (antes, uma linha por ano, com o mesmo id)';
  # #1177 (CG-01): a UF e a rede, para o cadastro da diretora escolher a escola certa
  is [ @{ $por{$INEP_EXTINTA} }{qw(uf rede)} ], ['ZZ', 'municipal'], 'a UF e a rede';
};

done_testing;
