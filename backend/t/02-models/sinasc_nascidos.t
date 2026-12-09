# t/02-models/sinasc_nascidos.t
# #801 (DU-05 da P2/P6): o job SinascNascidos (com a contagem do serviço
# analítico simulada) e a coorte escolar dos nascidos em
# MatriculasSerie->nascidos (e, #807, as edições seguintes e a geracao). Municípios 998011x e 998012x (malha de teste), arquivos
# DNYT<ano>.dbc e DNAC209x.dbc: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use SinascTeste;
use utf8;
use EduMaps::Model::MatriculasSerie;
use EduMaps::Ingestion::Job::SinascNascidos;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
SinascTeste::travar($dbh);   # o watchdog conta os nascidos: um de cada vez com o teste do stall
plan skip_all => 'clean.sinasc_nascidos ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.sinasc_nascidos')");

my %M = (A => 9980111, B => 9980121);
my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.sinasc_nascidos WHERE arquivo LIKE 'DNYT%' OR arquivo IN ('DNAC2098.dbc', 'DNAC2099.dbc')});
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ANY(?)', {}, [ map {"$_"} values %M ]);
};
$limpar->();
END { $limpar->() }
$dbh->do(q{INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, 'YT')}, undef, "$M{$_}", "Vila $_") for sort keys %M;

subtest 'o job: 6 dígitos para 7, órfãos fora, idempotente por arquivo' => sub {
  my @urls;
  my $job = EduMaps::Ingestion::Job::SinascNascidos->new(app => $t->app, log => $t->app->log, max_retries => 0);
  no warnings 'redefine';
  local *EduMaps::Ingestion::Job::SinascNascidos::contar = sub ($self, $url) {
    push @urls, $url;
    my ($nome) = $url =~ m{/([^/]+)$};
    return { arquivo => $nome, md5 => 'x', bytes => 10, registros => 5, sem_data => 1, contagens => [
      { codmunres => '998011', ano => 2099, mes => 1, nascidos => 3 },
      { codmunres => '998011', ano => 2099, mes => 2, nascidos => 2 },
      { codmunres => '998012', ano => 2099, mes => 1, nascidos => 1 },
      { codmunres => '000000', ano => 2099, mes => 1, nascidos => 9 } ] };
  };
  my $n = $job->run({ anos => '2099', preliminar => '2098', uf => 'ac' });
  is \@urls, [ 'ftp://ftp.datasus.gov.br/dissemin/publicos/SINASC/1996_/Dados/DNRES/DNAC2099.dbc',
               'ftp://ftp.datasus.gov.br/dissemin/publicos/SINASC/PRELIM/DNRES/DNAC2098.dbc' ], 'o consolidado e o preliminar';
  is $n, 6, 'três linhas por arquivo';
  my $r = $dbh->selectall_arrayref(q{SELECT arquivo, codigo_ibge, mes, nascidos, preliminar FROM clean.sinasc_nascidos
    WHERE arquivo IN ('DNAC2098.dbc', 'DNAC2099.dbc') ORDER BY 1, 2, 3});
  is $r->[3], [ 'DNAC2099.dbc', $M{A}, 1, 3, 0 ], 'o município de 7 dígitos';
  is $r->[0][4], 1, 'o preliminar marcado';
  ok !(grep { $_->[1] == 0 } @$r), 'o código fora da malha fica fora';
  $job->run({ anos => '2099', preliminar => '', uf => 'AC' });
  my ($c) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.sinasc_nascidos WHERE arquivo = 'DNAC2099.dbc'});
  is $c, 3, 'a recarga troca as linhas do arquivo';
  @urls = ();
  $job->run({ anos => '2099', preliminar => '2098', uf => 'AC', retomar => 1 });
  is \@urls, [], 'retomar: os dois já carregados ficam de fora';
  like dies { $job->run({ anos => '20x9', uf => 'AC' }) }, qr/ano inválido/, 'ano inválido';
  like dies { $job->run({ anos => '2099', uf => 'ZZ' }) }, qr/UF inválida/, 'UF inválida';
};

subtest 'a coorte escolar por edição' => sub {
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 1;
  my $ins = $dbh->prepare('INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos, preliminar) VALUES (?, ?, ?, ?, ?, ?)');
  # A: 100 por mês de 2017 a 2024; 2025 preliminar com 50 por mês (jan a mar); B: 10 por mês
  for my $ano (2017 .. 2025) {
    for my $mes (1 .. 12) {
      next if $ano == 2025 && $mes > 3;
      $ins->execute("DNYT$ano.dbc", $M{A}, $ano, $mes, ($ano == 2025 ? 50 : 100), ($ano == 2025 ? 1 : 0));
      $ins->execute("DNYT$ano.dbc", $M{B}, $ano, $mes, 10, ($ano == 2025 ? 1 : 0));
    }
  }
  my $n = EduMaps::Model::MatriculasSerie->nascidos($dbh, [ $M{A} ], [2023, 2024, 2025]);
  my $pre = $n->{etapas}{pre_escola};
  is [ map { $_->{total} } @{ $pre->{anos} } ], [2400, 2400, 2400], 'a pré: 24 meses de abril a março';
  is [ @{ $pre->{anos}[0] }{qw(nascidos_de nascidos_ate)} ], [ '2017-04', '2019-03' ], 'a coorte da pré de 2023';
  my $cre = $n->{etapas}{creche};
  is $cre->{anos}[0]{total}, 4800, 'a creche de 2023: 48 meses';
  is $cre->{anos}[2]{total}, 45 * 100 + 3 * 50, 'a creche de 2025, com o preliminar';
  ok ${ $cre->{preliminar} } && !${ $pre->{preliminar} }, 'a marca do preliminar';
  is $cre->{variacao}{pct}, -3.1, 'a variação da creche';
  is +(EduMaps::Model::MatriculasSerie->nascidos($dbh, [ $M{A}, $M{B} ], [2023, 2024, 2025])->{etapas}{pre_escola}{anos}[0]{total}), 2640, 'a soma dos municípios';
  # #807 (DV-01): as edições seguintes já nascidas (de 2017 a 2025 carregados)
  is [ map { $_->{ano} } @{ $pre->{proximas} } ], [2026 .. 2029], 'a pré até 2029: a coorte de 2030 pede 2026';
  is $pre->{proximas}[-1]{total}, 21 * 100 + 3 * 50, 'a pré de 2029 (abril de 2023 a março de 2025)';
  ok $pre->{proximas}[-1]{preliminar} && !$pre->{proximas}[0]{preliminar}, 'o preliminar na de 2029';
  is $pre->{variacao_proximas}, { de => 2025, ate => 2029, n => -150, pct => -6.2 }, 'a variação contra a última edição';
  is $cre->{proximas}, [], 'a creche: nenhuma coorte futura completa';
  is $cre->{proximas_motivo}, 'nascendo', 'o motivo';
  my $g = EduMaps::Model::MatriculasSerie->geracao($dbh, $M{A});
  is $g->{municipio}, { codigo_ibge => $M{A}, nome => 'Vila A' }, 'a geração: o município';
  is [ map { $_->{ano} } @{ $g->{anos} }, @{ $g->{proximas} } ], [ @{ EduMaps::Model::MatriculasSerie->edicoes($dbh) }, 2026 .. 2029 ]
    if "@{ EduMaps::Model::MatriculasSerie->edicoes($dbh) }" eq '2023 2024 2025';
  is $g->{etapa}, 'pre_escola', 'só a pré';
  is +EduMaps::Model::MatriculasSerie->geracao($dbh, undef), undef, 'sem município, sem geração';
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 2;
  is +(EduMaps::Model::MatriculasSerie->nascidos($dbh, [ $M{A} ], [2023])->{etapas}{pre_escola}{anos}[0]{total}), undef, 'ano sem todas as UFs: sem total';
  like $n->{aviso}, qr/não é o morador/, 'o aviso';
};

subtest '#818: a analytics.mv_criancas_idade dá os números do painel' => sub {
  plan skip_all => 'analytics.mv_criancas_idade ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('analytics.mv_criancas_idade')");
  local $EduMaps::Model::MatriculasSerie::UFS_SINASC = 1;
  $dbh->do('REFRESH MATERIALIZED VIEW analytics.mv_criancas_idade');
  my $eds = EduMaps::Model::MatriculasSerie->edicoes($dbh);
  my $n = EduMaps::Model::MatriculasSerie->nascidos($dbh, [ $M{A} ], $eds);
  my $mv = $dbh->selectall_hashref('SELECT edicao, etapa, total FROM analytics.mv_criancas_idade WHERE codigo_ibge = ?',
                                   [qw(etapa edicao)], undef, $M{A});
  my $comparadas = 0;
  for my $e (qw(creche pre_escola)) {
    for my $a (@{ $n->{etapas}{$e}{anos} }, @{ $n->{etapas}{$e}{proximas} // [] }) {
      my $m = $mv->{$e}{ $a->{ano} } or next;   # a MV cobre as edições com nascidos
      is $m->{total}, $a->{total}, "$e $a->{ano}: MV = painel";
      $comparadas++;
    }
  }
  ok $comparadas >= 2, "comparou $comparadas edições";
  ok $dbh->selectrow_array(q{SELECT has_table_privilege('edumaps_leitor', 'analytics.mv_criancas_idade', 'SELECT')}),
     'o leitor do Assistente lê a MV';
  like $dbh->selectrow_array(q{SELECT pg_get_functiondef('analytics.refresh_views_ingestao()'::regprocedure)}),
       qr/mv_criancas_idade/, 'refrescada depois da carga';
};

subtest 'o watchdog da carga vê o progresso do SINASC' => sub {
  require EduMaps::Ingestion::Runner;
  my $r = EduMaps::Ingestion::Runner->new(app => $t->app);
  my ($antes) = $r->_progress_sig =~ /sinasc:(\d+)/;
  ok defined $antes, 'a contagem entra na assinatura';
  $dbh->do(q{INSERT INTO clean.sinasc_nascidos (arquivo, codigo_ibge, ano, mes, nascidos) VALUES ('DNYT2099.dbc', ?, 2099, 1, 1)}, undef, $M{A});
  my ($depois) = $r->_progress_sig =~ /sinasc:(\d+)/;
  is $depois, $antes + 1, 'uma linha nova muda a assinatura';
};

done_testing;
