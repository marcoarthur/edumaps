# t/04-api/school/matriculas_redes.t
# #789 (DT-02): as outras redes do município (a rede e o município da escola
# EM CADA edição: a escola que fechou conta enquanto existiu, a que mudou de
# rede conta onde estava) e a rede da escola ao lado da escola. Municípios
# 9978901/9978902 e INEPs 607890xx: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use SinascTeste;
use utf8;
use EduMaps::Model::MatriculasSerie;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
SinascTeste::travar($dbh);   # o watchdog conta os nascidos: um de cada vez com o teste do stall
my $tem = $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas_serie')");
plan skip_all => 'clean.censo_matriculas_serie ausente' unless $tem;

my ($MUN, $OUTRO) = (9978901, 9978902);
my %I = (m1 => 60789001, fechou => 60789002, priv => 60789003, mudou => 60789004, est_fora => 60789005);
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, [ values %I ]);
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ANY(?)', {}, [ "$MUN", "$OUTRO" ]);
  $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo LIKE 'DNVM%'})   # #809
    if $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
};
$limpar->();
END { $limpar->() if $dbh && $tem }

$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?), (?, ?, ?)', {},
  "$MUN", 'Vila Migrante', 'ZZ', "$OUTRO", 'Outra Vila', 'ZZ');
my $eds = EduMaps::Model::MatriculasSerie->edicoes($dbh);
my ($e1, $e2, $e3) = @$eds;
my $ins = $dbh->prepare('INSERT INTO clean.censo_matriculas_serie
  (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_fund_ai, tp_dependencia, co_municipio) VALUES (?, ?, ?, ?, ?, ?)');
# m1: municipal, 100 → 95 → 90 (tudo anos iniciais)
$ins->execute($e1, $I{m1}, 100, 100, 3, $MUN); $ins->execute($e2, $I{m1}, 95, 95, 3, $MUN); $ins->execute($e3, $I{m1}, 90, 90, 3, $MUN);
# fechou: municipal só na primeira edição
$ins->execute($e1, $I{fechou}, 50, 50, 3, $MUN);
# priv: privada, 40 → 60
$ins->execute($e1, $I{priv}, 40, 40, 4, $MUN); $ins->execute($e3, $I{priv}, 60, 60, 4, $MUN);
# mudou: municipal na primeira, privada na última
$ins->execute($e1, $I{mudou}, 30, 30, 3, $MUN); $ins->execute($e3, $I{mudou}, 35, 35, 4, $MUN);
# estadual de outro município: fora
$ins->execute($e1, $I{est_fora}, 500, 0, 2, $OUTRO); $ins->execute($e3, $I{est_fora}, 400, 0, 2, $OUTRO);

my %R;
subtest 'as redes do município, pela rede de cada edição' => sub {
  my $m = EduMaps::Model::MatriculasSerie->municipio_redes($dbh, [$MUN], [3], $eds);
  ok ${ $m->{disponivel} }, 'disponível';
  is $m->{municipios}, [ { codigo_ibge => $MUN, nome => 'Vila Migrante' } ], 'o município';
  like $m->{aviso}, qr/não segue o aluno/, 'o aviso de que não é migração provada';
  is [ map { $_->{rede} } @{ $m->{redes} } ], [qw(municipal privada total)], 'só as redes com matrícula, e o total por último';
  %R = map { my $r = $_; ($r->{rede} => { map { ($_->{etapa} => $_) } @{ $r->{etapas} } }) } @{ $m->{redes} };
  is [ map { $_->{total} } @{ $R{municipal}{total}{anos} } ], [180, 95, 90], 'municipal: a que fechou e a que mudou contam na primeira';
  is $R{municipal}{total}{variacao}{pct}, -50, 'municipal −50%';
  is [ map { $_->{total} } @{ $R{privada}{total}{anos} } ], [40, undef, 95], 'privada: a que mudou conta na última';
  is $R{privada}{total}{variacao}{pct}, 137.5, 'privada +137,5%';
  is [ map { $_->{total} } @{ $R{total}{total}{anos} } ], [220, 95, 185], 'o total do município, sem o outro município';
  is $R{municipal}{anos_iniciais}{variacao}{pct}, -50, 'a etapa também';
  my %p = map { ($_->{rede} => ${ $_->{propria} }) } @{ $m->{redes} };
  is \%p, { municipal => 1, privada => 0, total => 0 }, 'a rede própria marcada';
};

subtest 'sem a rede carregada em todas as edições, não mostra' => sub {
  my $m = EduMaps::Model::MatriculasSerie->municipio_redes($dbh, [$MUN], [3], [2088, 2089]);
  is [ ${ $m->{disponivel} }, $m->{motivo}, scalar @{ $m->{redes} } ], [0, 'serie_sem_rede', 0], 'serie_sem_rede';
};

subtest 'a escola, com a sua rede ao lado (rota pública)' => sub {
  my $r = $t->get_ok("/api/school/$I{m1}/matriculas")->status_is(200)->tx->res->json;
  is $r->{rede}{rotulo}, 'rede municipal de Vila Migrante', 'o rótulo';
  my %E = map { ($_->{etapa} => $_) } @{ $r->{rede}{etapas} };
  is $E{total}{variacao}{pct}, -50, 'a rede −50% ao lado da escola';
  my ($esc) = grep { $_->{etapa} eq 'total' } @{ $r->{etapas} };
  is $esc->{variacao}{pct}, -10, 'a escola −10%';
  my $p = $t->get_ok("/api/school/$I{mudou}/matriculas")->tx->res->json;
  is $p->{rede}{rede}, 'privada', 'a escola que mudou: a rede da edição mais recente';
};

subtest 'o painel da rede: as outras redes' => sub {
  my @esc = map { +{ cod_inep => $I{$_}, nome => $_, co_municipio => $MUN, dependencia => 'Municipal' } } qw(m1);
  my $r = EduMaps::Model::MatriculasSerie->rede($dbh, \@esc);
  my $o = $r->{outras_redes};
  ok $o && ${ $o->{disponivel} }, 'outras_redes na resposta';
  is [ map { [ $_->{rede}, ${ $_->{propria} } ] } @{ $o->{redes} } ], [ [municipal => 1], [privada => 0], [total => 0] ], 'as redes do município';
  ok !exists EduMaps::Model::MatriculasSerie->rede($dbh, [ { cod_inep => $I{m1}, nome => 'm1' } ])->{outras_redes},
    'sem o município das escolas, sem outras_redes';
};

subtest '#809: as crianças da idade do município da escola (rota pública)' => sub {
  plan skip_all => 'clean.sinasc_nascidos ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");
  # sem a cobertura de todas as UFs (o padrão de 27), nenhum total
  my $sem = $t->get_ok("/api/school/$I{m1}/matriculas")->status_is(200)->tx->res->json->{geracao};
  is $sem ? $sem->{etapas}{pre_escola}{anos}[0]{total} : undef, undef, 'sem a cobertura, sem total';
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 1;   # os arquivos DNVM* bastam como "todas as UFs"
  my $ins = $dbh->prepare(q{INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos) VALUES (?, ?, ?, ?, 10)});
  for my $ano ($e1 - 6 .. $e3) { $ins->execute("DNVM$ano.dbc", $MUN, $ano, $_) for 1 .. 12 }
  my $g = $t->get_ok("/api/school/$I{m1}/matriculas")->status_is(200)->tx->res->json->{geracao};
  is $g->{municipio}, { codigo_ibge => $MUN, nome => 'Vila Migrante' }, 'o município da escola';
  is [ map { $_->{total} } @{ $g->{etapas}{pre_escola}{anos} } ], [ (240) x @$eds ], 'a pré: 24 meses em cada edição';
  is $g->{etapas}{pre_escola}{variacao}{pct}, 0, 'a geração estável';
  ok @{ $g->{etapas}{pre_escola}{proximas} }, 'as edições seguintes já nascidas na pré';
  is $g->{etapas}{creche}{proximas_motivo}, 'nascendo', 'a creche ainda nascendo';
  like $g->{aviso}, qr/não é o morador/, 'o aviso';
  is +EduMaps::Model::MatriculasSerie->geracao_da_escola($dbh, 60789999, $eds), undef, 'escola sem série: sem geração';
};

done_testing;
