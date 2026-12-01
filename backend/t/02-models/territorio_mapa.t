use Mojo::Base -strict, -signatures;
use Test2::V0;
use lib qw(./lib);
use utf8;
use EduMaps::Schema;
use EduMaps::Model::Territorio;

# #693 (épico #689): o mapa da rede no território (EduMaps::Model::Territorio->mapa).
# Município fictício (6006930, UF ZY) com dois setores sintéticos no Atlântico
# e três escolas: as classes pela média do IDEB da rede, os quintis do
# indicador, o valor ausente e o recorte acima do limite. Tudo numa transação
# revertida no fim.

my $sch = eval { EduMaps::Schema->go };
skip_all 'sem banco disponível (rode com EDUMAPS_DB_HOST=127.0.0.1)' unless $sch;
my $dbh = $sch->storage->dbh;
skip_all 'analytics.escola_territorio ausente' unless $dbh->selectrow_array("SELECT to_regclass('analytics.escola_territorio')");

my $MUN = '6006930';
my $ALTA = '60069301';   # IDEB 5,0, no setor rico
my $BAIX = '60069302';   # IDEB 4,0, no setor pobre
my $SEMI = '60069303';   # sem IDEB, sem coordenada
my ($CENSO) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my $T = 'EduMaps::Model::Territorio';

$dbh->begin_work;
$dbh->do("INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES ('$MUN', 'Teste 693', 'ZY')");
$dbh->do(qq{
  INSERT INTO clean.malha_setor_censitario (codigo_setor, codigo_ibge, nome_municipio, sigla_uf, situacao_setor, geometry) VALUES
    ('TST693A', '$MUN', 'Teste', 'ZY', 'Urbana', ST_Multi(ST_SetSRID(ST_MakeEnvelope(-31.0, -16.0, -30.995, -15.99, 4674), 4674))),
    ('TST693B', '$MUN', 'Teste', 'ZY', 'Urbana', ST_Multi(ST_SetSRID(ST_MakeEnvelope(-30.995, -16.0, -30.99, -15.99, 4674), 4674))),
    ('TST693C', '$MUN', 'Teste', 'ZY', 'Urbana', ST_Multi(ST_SetSRID(ST_MakeEnvelope(-30.99, -16.0, -30.985, -15.99, 4674), 4674)))
});
# A: renda 3000; B: renda 1000; C: renda suprimida (NULL)
$dbh->do(qq{INSERT INTO clean.censo2022_setor (codigo_setor, codigo_ibge, rend_media) VALUES
  ('TST693A', '$MUN', 3000), ('TST693B', '$MUN', 1000), ('TST693C', '$MUN', NULL)});
my $esc = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, sg_uf,
                          tp_situacao_funcionamento, latitude, longitude, geometry) VALUES (?, ?, ?, 3, ?, 'ZY', 1, ?, ?, ?)});
$esc->execute($CENSO, $ALTA, 'Escola Alta', $MUN, -15.995, -30.997, 'SRID=4674;POINT(-30.997 -15.995)');
$esc->execute($CENSO, $BAIX, 'Escola Baixa', $MUN, -15.995, -30.992, 'SRID=4674;POINT(-30.992 -15.995)');
$esc->execute($CENSO, $SEMI, 'Escola Sem', $MUN, undef, undef, undef);
my $ideb = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado) VALUES (?, 'ZY', ?, 'Municipal', 2023, 'fundamental_i', ?)});
$ideb->execute($ALTA, $MUN, 5.0);
$ideb->execute($BAIX, $MUN, 4.0);
$dbh->selectrow_array('SELECT analytics.refresh_escola_territorio(?, NULL, ?::bigint[])', undef, $CENSO, "{$ALTA,$BAIX,$SEMI}");

my $r = $T->mapa($dbh, $MUN, 'anos_iniciais', 'renda_media');
my %e = map { ($_->{co_entidade} => $_) } @{ $r->{escolas} };

is [ @$r{qw(media_ideb edicao_ideb recorte n_setores_municipio)} ], [4.5, 2023, 'municipio', 3], 'a média da rede, a edição e o município inteiro';
is [ map { $e{$_}{classe} } $ALTA, $BAIX, $SEMI ], ['media_ou_acima', 'abaixo', 'sem_ideb'], 'as classes do TGI pela média';
is [ $e{$ALTA}{codigo_setor}, $e{$ALTA}{renda_media}, $e{$SEMI}{codigo_setor} ], ['TST693A', 3000, undef], 'o setor e o indicador da escola';
is $r->{resumo}, { abaixo => 1, media_ou_acima => 1, sem_ideb => 1, sem_setor => 1 }, 'o resumo';
my %s = map { ($_->{properties}{codigo_setor} => $_->{properties}) } @{ $r->{setores}{features} };
is [ $s{TST693A}{classe}, $s{TST693B}{classe} ], [5, 1], 'os quintis do município (o maior e o menor)';
is [ $s{TST693C}{valor}, $s{TST693C}{classe} ], [undef, undef], 'o setor suprimido: sem valor, sem classe (nunca zero)';
like $r->{setores}{features}[0]{geometry}{type}, qr/^(Multi)?Polygon$/, 'a geometria em GeoJSON';

{
  local $EduMaps::Model::Territorio::LIMITE_SETORES = 2;
  my $c = $T->mapa($dbh, $MUN, 'anos_iniciais', 'renda_media');
  is $c->{recorte}, 'setores_das_escolas', 'acima do limite: só os setores das escolas';
  is [ sort map { $_->{properties}{codigo_setor} } @{ $c->{setores}{features} } ], ['TST693A', 'TST693B'], 'os dois setores com escola';
}

$dbh->rollback;
done_testing;
