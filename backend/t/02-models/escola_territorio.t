use Mojo::Base -strict, -signatures;
use Test2::V0;
use lib qw(./lib);
use utf8;
use EduMaps::Schema;
use EduMaps::Model::Territorio;

# #690 (épico #689): a escola no setor censitário do Censo 2022
# (analytics.escola_territorio + analytics.refresh_escola_territorio()).
# Dados sintéticos no Atlântico (lon -30, lat -15), onde a malha do IBGE não
# tem setor: o teste é determinístico na base local e no CI. Tudo dentro de
# uma transação revertida no fim.

my $sch = eval { EduMaps::Schema->go };
skip_all 'sem banco disponível (rode com EDUMAPS_DB_HOST=127.0.0.1)' unless $sch;
my $dbh = $sch->storage->dbh;
skip_all 'analytics.refresh_escola_territorio ausente (migration não aplicada)'
  unless $dbh->selectrow_array("SELECT to_regprocedure('analytics.refresh_escola_territorio(integer,text,bigint[])')");

my ($M1, $M2) = @{ $dbh->selectcol_arrayref(
  q{SELECT codigo_ibge FROM clean.malha_municipio WHERE codigo_ibge NOT LIKE '35%' ORDER BY codigo_ibge LIMIT 2}) };
skip_all 'sem dois municípios em clean.malha_municipio' unless $M2;

my $DENTRO = '60069001';   # no setor A, do próprio município
my $SEMCOO = '60069002';   # sem coordenada
my $VIZINH = '60069003';   # dentro do setor B, que é de outro município
my $ANO = 2025;

$dbh->begin_work;

$dbh->do(qq{
  INSERT INTO clean.malha_setor_censitario (codigo_setor, codigo_ibge, nome_municipio, sigla_uf, situacao_setor, geometry) VALUES
    ('TST690A', '$M1', 'Teste', 'RO', 'Urbana', ST_Multi(ST_SetSRID(ST_MakeEnvelope(-30.0, -15.0, -29.995, -14.99, 4674), 4674))),
    ('TST690B', '$M2', 'Teste', 'RO', 'Urbana', ST_Multi(ST_SetSRID(ST_MakeEnvelope(-29.995, -15.0, -29.99, -14.99, 4674), 4674)))
});
# A: cor 50/30/0/20/0 (preta 0,3); alfabetização 90/10 (0,1); água 80 da rede
# e 20 de poço (0,2); esgoto suprimido ("X" → NULL) com o setor marcado.
$dbh->do(q{
  INSERT INTO clean.censo2022_setor
    (codigo_setor, codigo_ibge, pop_total, rend_media, supressao_celula_pequena,
     cor_branca, cor_preta, cor_amarela, cor_parda, cor_indigena,
     alf_sabe_15mais, alf_nao_sabe_15mais,
     dom_agua_rede, dom_agua_poco_profundo, dom_agua_poco_raso, dom_agua_nascente,
     dom_agua_carro_pipa, dom_agua_chuva, dom_agua_rio, dom_agua_outra)
  VALUES ('TST690A', ?, 100, 1500.5, true, 50, 30, 0, 20, 0, 90, 10, 80, 20, 0, 0, 0, 0, 0, 0)
}, undef, $M1);

my $esc = $dbh->prepare(q{
  INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, sg_uf,
                                   tp_situacao_funcionamento, geometry)
  VALUES (?, ?, 'Escola 690', 3, ?, 'RO', 1, ?)
});
$esc->execute($ANO, $DENTRO, $M1, 'SRID=4674;POINT(-29.997 -14.995)');
$esc->execute($ANO, $SEMCOO, $M1, undef);
$esc->execute($ANO, $VIZINH, $M1, 'SRID=4674;POINT(-29.992 -14.995)');

my $cos = "{$DENTRO,$SEMCOO,$VIZINH}";
my $n = $dbh->selectrow_array('SELECT analytics.refresh_escola_territorio(?, NULL, ?::bigint[])', undef, $ANO, $cos);
is $n, 3, 'três escolas gravadas';

my %t = map { ($_->{co_entidade} => $_) } @{ $dbh->selectall_arrayref(
  'SELECT * FROM analytics.escola_territorio WHERE co_entidade = ANY(?::bigint[])', { Slice => {} }, $cos) };

subtest 'a escola dentro do setor do próprio município' => sub {
  my $r = $t{$DENTRO};
  is [ @$r{qw(codigo_setor motivo_sem_setor codigo_ibge versao)} ], ['TST690A', undef, $M1, 'contexto-v1'], 'o setor, sem motivo';
  is 0 + $r->{renda_media}, 1500.5, 'a renda média do responsável';
  is [ map { 0 + sprintf('%.3f', $r->{$_}) } qw(pct_branca pct_preta pct_parda pct_analfabeto_15mais pct_agua_sem_rede) ],
     [0.5, 0.3, 0.2, 0.1, 0.2], 'as proporções do setor';
  ok $r->{setor_suprimido}, 'o setor tem alguma célula suprimida';
  is $r->{pct_esgoto_inadequado}, undef, 'o esgoto suprimido fica ausente, não zero (supressão por variável)';
};

is [ @{ $t{$SEMCOO} }{qw(codigo_setor motivo_sem_setor)} ], [undef, 'sem_coordenada'], 'sem coordenada: sem setor, com o motivo';
is [ @{ $t{$VIZINH} }{qw(codigo_setor motivo_sem_setor pct_preta)} ], [undef, 'fora_do_municipio', undef],
   'no setor de outro município: sem setor, nunca o vizinho';

subtest 'idempotente' => sub {
  my $n2 = $dbh->selectrow_array('SELECT analytics.refresh_escola_territorio(?, NULL, ?::bigint[])', undef, $ANO, $cos);
  is $n2, 3, 'regravou as mesmas três';
  is $dbh->selectrow_array('SELECT count(*) FROM analytics.escola_territorio WHERE co_entidade = ANY(?::bigint[])', undef, $cos),
     3, 'sem duplicar';
};

subtest 'o modelo' => sub {
  my $T = 'EduMaps::Model::Territorio';
  my $e = $T->escola($dbh, $DENTRO);
  is [ @$e{qw(codigo_setor ano_censo)} ], ['TST690A', $ANO], 'a escola com o setor';
  is ${ $e->{area}{calculada} }, 0, 'a área de influência não calculada, dita';
  is ${ $e->{setor_suprimido} }, 1, 'a marca do setor';
  is $T->escola($dbh, '60069999'), undef, 'escola não materializada: undef';
  my $r = $T->rede($dbh, $M1, $ANO);
  my @nossas = grep { $_->{co_entidade} =~ /^6006900[123]$/ } @{ $r->{escolas} };
  is scalar @nossas, 3, 'as três escolas da rede municipal';
  ok $r->{resumo}{sem_setor}{sem_coordenada} >= 1 && $r->{resumo}{sem_setor}{fora_do_municipio} >= 1, 'o resumo conta os motivos';
  is $r->{versao}, 'contexto-v1', 'a versão';
};

$dbh->rollback;
done_testing;
