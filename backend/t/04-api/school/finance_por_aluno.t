# t/04-api/school/finance_por_aluno.t
# #619 (QG-02 da P5): "o recurso chegou às escolas que mais precisam?". No
# painel da rede, a folha por aluno de cada escola (meses por escola e
# completos, levados a 12 meses), pelo INSE da escola, separando as só de
# educação infantil. Com menos de 6 meses por escola, não calcula.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::School;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

plan skip_all => 'clean.censo_matriculas ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('clean.censo_matriculas')");

my @INEP   = qw(60061201 60061202 60061203 60061204);   # IV, IV, V e uma creche sem INSE
my $SEM    = '60061205';                               # escola sem folha própria (a porta da rede)
my $CO_MUN = '6006121';
my $MUN    = '600612';
my $SEC    = 99999999;

sub limpar {
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [@INEP, $SEM]);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?)', {}, [@INEP]);
  $dbh->do('DELETE FROM clean.inse WHERE id_escola = ANY(?)', {}, [@INEP]);
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', {}, [@INEP]);
}
limpar();
END { limpar(); $dbh->do('SELECT analytics.refresh_salario_rede()') if $dbh }   # #947

my ($ano_censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($ano_mat)   = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_matriculas');
$dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, tp_situacao_funcionamento)
          VALUES (?, ?, ?, 3, ?, 1)', {}, $ano_censo, $_->[0], $_->[1], $CO_MUN)
  for [$INEP[0], 'Escola A'], [$INEP[1], 'Escola B'], [$INEP[2], 'Escola C'], [$INEP[3], 'Creche D'], [$SEM, 'Escola Sem Folha'];
# matrículas: 100 cada; a creche só de educação infantil
$dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf) VALUES (?, ?, 100, ?)', {}, $ano_mat, $_->[0], $_->[1])
  for [$INEP[0], 0], [$INEP[1], 0], [$INEP[2], 0], [$INEP[3], 100];
$dbh->do('INSERT INTO clean.inse (nu_ano_saeb, id_escola, inse_classificacao) VALUES (2023, ?, ?)', {}, $_->[0], $_->[1])
  for [$INEP[0], 'Nível IV'], [$INEP[1], 'Nível IV'], [$INEP[2], 'Nível V'];

# #627: o IDEB dos anos iniciais das três escolas de fundamental
$dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, ano, etapa, ideb_observado) VALUES (?, 2023, 'fundamental_i', ?)}, {}, $_->[0], $_->[1])
  for [$INEP[0], 4.0], [$INEP[1], 5.0], [$INEP[2], 6.0];
# #631: um IDEB antigo de anos finais (2005) não entra: a edição mais recente da etapa é a única
$dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, ano, etapa, ideb_observado) VALUES (?, 2005, 'fundamental_ii', 2.8)}, {}, $INEP[0]);
$dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, ano, etapa, ideb_observado) VALUES (?, 2023, 'fundamental_ii', ?)}, {}, $_->[0], $_->[1])
  for [$INEP[1], 4.0], [$INEP[2], 4.5], [$INEP[0], undef];

my $f = $dbh->prepare('INSERT INTO clean.remuneracao_municipal
   (ano, mes, nome_profissional, cpf, cod_inep, escola, cod_municipio, rede, categoria, tipo, salario_total,
    salario_fundeb_max, salario_fundeb_min, salario_outros)
   VALUES (2025, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0)');
# seis meses por escola: A 1.000/mês, B 2.000, C 3.000, D 6.000; a Secretaria 500
my @meses = qw(Janeiro Fevereiro Março Abril Maio Junho);
for my $m (@meses) {
  $f->execute($m, "P$_->[0]", "xxx.$_->[0].612-xx", $_->[0], 'ESC', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', $_->[1], $_->[1])
    for [$INEP[0], 1000], [$INEP[1], 2000], [$INEP[2], 3000], [$INEP[3], 6000];
  $f->execute($m, 'SEC', 'xxx.SEC.612-xx', $SEC, 'SEC MUN', $MUN, 'Municipal', 'Docente', 'Profissionais do magistério', 500, 500);
}
$dbh->do('SELECT analytics.refresh_salario_rede()');   # #947: a folha agregada

subtest 'a folha por aluno pelo INSE, com a creche à parte' => sub {
  my $x = $t->get_ok("/api/city/$CO_MUN/finance?ano=2025")->status_is(200)->tx->res->json->{folha_por_aluno};
  is [ @$x{qw(ano_censo meses escolas sem_matricula secretaria)} ], [$ano_mat, [1 .. 6], 4, 0, 3000],
     'seis meses, quatro escolas, a Secretaria à parte';
  my ($out, $inf) = @{ $x->{grupos} };
  # A: 1.000 × 6 meses × 12/6 ÷ 100 = 120; B 240; C 360; D 720
  is [ @$out{qw(etapa escolas mediana)} ], ['outras', 3, 240], 'as outras escolas';
  is [ map { [ @$_{qw(nivel escolas mediana min max)}, !!$_->{poucas} ] } @{ $out->{niveis} } ],
     [['Nível IV', 2, 180, 120, 240, 1], ['Nível V', 1, 360, 360, 360, 1]], 'por nível, com poucas escolas marcado';
  is [ $out->{menor}{escola}, $out->{menor}{por_aluno}, $out->{maior}{escola}, $out->{maior}{por_aluno} ],
     ['Escola A', 120, 'Escola C', 360], 'os extremos';
  is [ @$inf{qw(etapa escolas mediana)}, $inf->{niveis}[0]{nivel} ], ['infantil', 1, 720, 'sem INSE'], 'a creche à parte, sem INSE';
  # #625 (QV-02 da P6): a lista das escolas, da menor para a maior folha por aluno
  is [ map { [ @$_{qw(escola etapa nivel matriculas por_aluno prof_100)} ] } @{ $x->{lista} } ],
     [['Escola A', 'outras', 'Nível IV', 100, 120, 1], ['Escola B', 'outras', 'Nível IV', 100, 240, 1],
      ['Escola C', 'outras', 'Nível V', 100, 360, 1], ['Creche D', 'infantil', undef, 100, 720, 1]], 'a lista das escolas';
};

subtest '#622: a folha por aluno da escola contra a rede' => sub {
  my $a = $t->get_ok("/api/school/$INEP[0]/finance?ano=2025")->status_is(200)->tx->res->json;
  is $a->{origem}, 'escola', 'o painel da escola';
  my $x = $a->{folha_por_aluno_escola};
  is [ @$x{qw(etapa nivel matriculas por_aluno escolas_etapa posicao mediana_etapa escolas_nivel mediana_nivel prof_100 prof_100_mediana)} ],
     ['outras', 'Nível IV', 100, 120, 3, 1, 240, undef, undef, 1, 1],
     'R$ 120 por aluno, a menor de 3 (mediana 240); o nível com 2 escolas não compara';
  # #631 (P1-FA-02): o IDEB da escola contra o da rede (o nível IV tem só 2 escolas: sem mediana do nível)
  is [ map { [ @$_{qw(etapa ano ideb_escola escolas_nivel mediana_nivel escolas mediana_rede)}, scalar @{ $_->{grupo}{pontos} } ] } @{ $x->{ideb} } ],
     [['fundamental_i', 2023, 4, undef, undef, 3, 5, 3]], 'IDEB 4,0 contra a mediana 5,0 da rede, com o grupo para o gráfico';
  my $c = $t->get_ok("/api/school/$INEP[2]/finance?ano=2025")->tx->res->json->{folha_por_aluno_escola};
  is [ @$c{qw(posicao escolas_etapa)} ], [3, 3], 'a maior das 3';
  my $d = $t->get_ok("/api/school/$INEP[3]/finance?ano=2025")->tx->res->json->{folha_por_aluno_escola};
  is [ @$d{qw(etapa posicao escolas_etapa por_aluno)} ], ['infantil', 1, 1, 720], 'a creche comparada só com a educação infantil';
  is $d->{ideb}, [], 'a creche, sem IDEB';
  is $t->get_ok("/api/school/$SEM/finance?ano=2025")->tx->res->json->{folha_por_aluno_escola}, undef,
     'a escola sem folha própria (painel da rede) não tem o bloco da escola';
};

subtest '#627: a folha por aluno e o IDEB' => sub {
  my $x = $t->get_ok("/api/city/$CO_MUN/finance?ano=2025")->status_is(200)->tx->res->json->{folha_por_aluno}{ideb};
  is [ map { $_->{etapa} } @$x ], ['fundamental_i', 'fundamental_ii'], 'as duas etapas';
  is [ map { [ $_->{escola}, $_->{ano} ] } @{ $x->[1]{pontos} } ], [['Escola B', 2023], ['Escola C', 2023]],
     '#631: nos anos finais, só a edição de 2023; o IDEB de 2005 da Escola A fica de fora';
  is $x->[1]{sem_ideb}, 1, 'e a Escola A conta como sem IDEB';
  my $i = $x->[0];
  is [ @$i{qw(etapa rotulo ano_ideb escolas sem_ideb correlacao ideb_metade_menor ideb_metade_maior)} ],
     ['fundamental_i', 'anos iniciais', 2023, 3, 0, 1, 4, 5.5], 'r = 1; metade com menos 4,0, com mais 5,5; a creche fora';
  is [ map { [ $_->{escola}, $_->{por_aluno}, $_->{ideb} ] } @{ $i->{pontos} } ],
     [['Escola A', 120, 4], ['Escola B', 240, 5], ['Escola C', 360, 6]], 'os pontos';
};

subtest 'mês incompleto e poucos meses' => sub {
  my $model = EduMaps::Model::School->new(schema => $t->app->schema);
  my $x = $model->_folha_por_aluno($dbh, $MUN, 2025, [1 .. 6], [6]);
  is $x->{indisponivel}, 'poucos_meses_por_escola', 'com junho fora, ficam 5 meses: não calcula';
  is $x->{meses}, 5, 'e diz quantos';
  my $y = $model->_folha_por_aluno($dbh, $MUN, 2025, [1 .. 7], [7]);
  is [ $y->{meses}, $y->{grupos}[0]{mediana} ], [[1 .. 6], 240], 'julho incompleto fica fora da conta';
};

done_testing;
