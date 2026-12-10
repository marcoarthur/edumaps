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
# #827: dois distritos (A e B no 1, C no 2); a MV refrescada na transação
$dbh->do(qq{INSERT INTO clean.setor_divisao (codigo_setor, codigo_ibge, cd_dist, nm_dist) VALUES
  ('TST693A', '$MUN', '${MUN}01', 'Distrito Um'), ('TST693B', '$MUN', '${MUN}01', 'Distrito Um'), ('TST693C', '$MUN', '${MUN}02', 'Distrito Dois')});
$dbh->do('REFRESH MATERIALIZED VIEW analytics.mv_divisao_municipio');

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

# #827: os quintis do IDEB da rede e as divisões
is [ map { $e{$_}{quintil} } $ALTA, $BAIX, $SEMI ], [5, 1, undef], 'o IDEB em quintis da rede (sem IDEB, sem quintil)';
is $r->{divisoes}{nivel}, 'distrito', 'o único nível do município';
is [ map { @{$_}{qw(nivel n_areas n_coloridas cobertura)} } @{ $r->{divisoes}{niveis} } ], ['distrito', 2, 0, 1], 'os níveis com as contagens (abaixo do mínimo, sem cor)';
my %d = map { ($_->{properties}{nome} => $_->{properties}) } @{ $r->{divisoes}{areas}{features} };
is [ @{ $d{'Distrito Um'} }{qw(n_escolas n_ideb abaixo prop_abaixo classe)} ], [2, 2, 1, 0.5, undef], 'a área: escolas, com IDEB, abaixo e a proporção';
is ${ $d{'Distrito Um'}{colorida} }, 0, 'com 2 escolas, sem cor';
is $e{$ALTA}{area}, 'Distrito Um', 'a escola sabe a área';
ok !exists $e{$ALTA}{cd_dist}, 'os códigos internos não saem';
{
  local $EduMaps::Model::Territorio::MINIMO_AREA = 2;
  my $c = $T->mapa($dbh, $MUN, 'anos_iniciais', 'renda_media');
  my ($um) = grep { $_->{properties}{nome} eq 'Distrito Um' } @{ $c->{divisoes}{areas}{features} };
  is [ ${ $um->{properties}{colorida} }, $um->{properties}{classe} ], [1, 3], 'com o mínimo alcançado: a cor (50% abaixo, a classe do meio)';
}

{
  local $EduMaps::Model::Territorio::LIMITE_SETORES = 2;
  my $c = $T->mapa($dbh, $MUN, 'anos_iniciais', 'renda_media');
  is $c->{recorte}, 'setores_das_escolas', 'acima do limite: só os setores das escolas';
  is [ sort map { $_->{properties}{codigo_setor} } @{ $c->{setores}{features} } ], ['TST693A', 'TST693B'], 'os dois setores com escola';
}

$dbh->rollback;

subtest '#827: o nível padrão, o pedido e as classes (sem banco)' => sub {
  my $area = sub ($nv, $cod) { { nivel => $nv, codigo => $cod, nome => "$nv $cod", n_setores => 1, setores_municipio => 4,
                                 geojson => '{"type":"Point","coordinates":[0,0]}' } };
  my @areas = ($area->('distrito', 'D1'), $area->('distrito', 'D2'), map { $area->('bairro', "B$_") } 1 .. 4);
  local $EduMaps::Model::Territorio::MINIMO_AREA = 2;
  # D1 com 3 escolas (2 abaixo), D2 com 1; os bairros B1 e B2 com 2 cada (todas abaixo em B1)
  my @esc = (
    (map { { cd_dist => 'D1', cd_bairro => 'B1', ideb => 4, classe => 'abaixo' } } 1 .. 2),
    { cd_dist => 'D1', cd_bairro => 'B2', ideb => 6, classe => 'media_ou_acima' },
    { cd_dist => 'D2', cd_bairro => 'B2', ideb => 6, classe => 'media_ou_acima' },
    { cd_dist => 'D2', cd_bairro => 'B3', ideb => undef, classe => 'sem_ideb' },
  );
  my $d = EduMaps::Model::Territorio::divisoes_das_areas(\@areas, \@esc);
  is [ map { "$_->{nivel}:$_->{n_areas}:$_->{n_coloridas}" } @{ $d->{niveis} } ], ['distrito:2:1', 'bairro:4:2'], 'as contagens por nível';
  is [ @$d{qw(nivel padrao)} ], ['bairro', 'bairro'], 'o padrão: o nível com mais áreas coloridas';
  my %b = map { ($_->{properties}{codigo} => $_->{properties}) } @{ $d->{areas}{features} };
  is [ $b{B1}{classe}, $b{B2}{classe}, $b{B3}{n_escolas}, $b{B3}{n_ideb}, $b{B4}{n_escolas} ], [5, 1, 1, 0, 0], '100% abaixo é a classe 5; 0% a 1; a área sem IDEB conta as escolas';
  my $p = EduMaps::Model::Territorio::divisoes_das_areas(\@areas, \@esc, 'distrito');
  is [ @$p{qw(nivel padrao)}, scalar @{ $p->{areas}{features} } ], ['distrito', 'bairro', 2], 'o nível pedido';
  is EduMaps::Model::Territorio::divisoes_das_areas([], \@esc), undef, 'o município sem divisões';
  my @empate = ($area->('distrito', 'D1'), $area->('distrito', 'D2'), map { $area->('bairro', "B$_") } 1 .. 3);
  is EduMaps::Model::Territorio::divisoes_das_areas(\@empate, [])->{padrao}, 'distrito', 'no empate (nenhuma colorida), o de menos áreas';
};

done_testing;
