use lib qw(t/lib lib);
use strict;
use warnings;
no warnings qw(once redefine);
use utf8;
use Test::More;
use Mojo::Log;
use Mojo::File qw(path tempdir);
use open qw(:std :encoding(UTF-8));

# Loader do IDEB (#913). As amostras em t/fixtures/inep/ são linhas REAIS das
# planilhas da edição 2025 (convertidas pelo ogr2ogr como o job faz): as 11
# linhas de título e cabeçalho, algumas escolas e as notas do rodapé.
my $JOB = 'EduMaps::Ingestion::Job::INEPIdeb';
require_ok($JOB);

sub job { return $JOB->new(log => Mojo::Log->new(level => 'fatal'), @_) }

{
  package IdDBH;
  sub new { my ($c, %o) = @_; bless { dos => [], %o }, $c }
  sub do {
    my ($s, $sql, undef, @p) = @_;
    die "boom\n" if $s->{falhar} && $sql =~ /^INSERT/;
    push @{ $s->{dos} }, [$sql, @p];
    return 1;
  }
  package IdStorage;
  sub new { my ($c, %a) = @_; bless {%a}, $c }
  sub dbh { $_[0]{dbh} }
  sub txn_do { my ($s, $code) = @_; $s->{txn}++; return $code->() }
  package IdSchema; sub new { my ($c, %a) = @_; bless {%a}, $c } sub storage { $_[0]{storage} }
  package IdApp;    sub new { my ($c, %a) = @_; bless {%a}, $c } sub schema  { $_[0]{schema} }
}
sub mock_app { IdApp->new(schema => IdSchema->new(storage => IdStorage->new(dbh => $_[0]))) }

my $AI = 't/fixtures/inep/ideb_anos_iniciais_2025_amostra.csv';
my $EM = 't/fixtures/inep/ideb_ensino_medio_2025_amostra.csv';
my $MUN = 't/fixtures/inep/ideb_municipios_anos_iniciais_2025_amostra.csv';   # #915

subtest 'edição e anos' => sub {
  my $j = job();
  is $j->edicao({}), 2025, 'padrão: a edição 2025';
  is_deeply [ $j->anos({}) ], [2025], 'padrão: só o ano da edição';
  is_deeply [ $j->anos({ anos => '2025,2023' }) ], [ 2023, 2025 ], 'lista, ordenada';
  ok !eval { $j->anos({ anos => '2024' }); 1 }, 'ano par';
  like $@, qr/bienal/, 'diz por quê';
  ok !eval { $j->anos({ anos => '2027' }); 1 }, 'depois da edição';
  like $@, qr/cobre 2005–2025/, 'diz a faixa';
  ok !eval { $j->edicao({ edicao => 2024 }); 1 }, 'edição par recusada';
};

subtest 'URLs na allowlist real' => sub {
  my $j = job();
  is $j->url_ideb('anos_iniciais', 2025),
    'https://download.inep.gov.br/ideb/resultados/divulgacao_anos_iniciais_escolas_2025.zip', 'anos iniciais';
  ok eval { $j->exigir_allowlist($j->url_ideb($_, 2025)) }, "$_ permitido" or diag $@ for qw(anos_iniciais anos_finais ensino_medio);
  ok !eval { $j->exigir_allowlist('https://download.inep.gov.br/ideb/resultados/nota_informativa_ideb_2025.pdf') },
    'outro arquivo do mesmo diretório recusado';
};

subtest 'anos iniciais: amostra real, 2015, 2023 e 2025' => sub {
  my $r = job()->ler_ideb($AI, 'fundamental_i', [ 2015, 2023, 2025 ]);
  is $r->{escolas}, 5, '5 escolas (rodapé ignorado)';
  my %l = map { ("$_->{id_escola}|$_->{ano}" => $_) } @{ $r->{linhas} };
  is scalar keys %l, scalar @{ $r->{linhas} }, 'chave (escola, ano) única';

  ok !grep({ $_->{id_escola} == 11024372 } @{ $r->{linhas} }), 'escola sem nada nos anos pedidos: sem linha';
  ok exists $l{'11024682|2023'} && !exists $l{'11024682|2025'}, 'só o ano com dado vira linha';

  my $x = $l{'11024666|2025'};
  is_deeply [ @$x{qw(sg_uf co_municipio rede etapa)} ], [ 'RO', '1100015', 'Municipal', 'fundamental_i' ], 'identificação';
  is_deeply [ @$x{qw(ideb_observado indicador_rendimento aprovacao_si_4 aprovacao_1 aprovacao_4 nota_matematica nota_portugues)} ],
    [ 6, 1, 100, 100, 100, 218, 214.82 ], 'valores da planilha';
  is $x->{ideb_projecao}, undef, 'sem projeção depois de 2021';

  my $nd = $l{'11047461|2025'};
  ok $nd, '"ND" na nota não apaga a linha com aprovação';
  is $nd->{nota_matematica}, undef, '"ND" é NULL';
  is $nd->{aprovacao_si_4}, 97.2, 'a aprovação fica';

  my $est = $l{'23051752|2015'};
  is_deeply [ @$est{qw(nota_matematica nota_portugues ideb_observado ideb_projecao)} ], [ 202.97, 187.89, 5, 4 ],
    '"202,97*" (média da avaliação estadual): vírgula e asterisco saem; a projeção de 2015 entra';
};

subtest 'ensino médio: sem a coluna SI' => sub {
  my $r = job()->ler_ideb($EM, 'ensino_medio', [2025]);
  is $r->{escolas}, 2, '2 escolas';
  my ($a) = grep { $_->{id_escola} == 11024682 } @{ $r->{linhas} };
  is_deeply [ @$a{qw(etapa ideb_observado aprovacao_si_4 aprovacao_4)} ], [ 'ensino_medio', 4, 99.7, undef ], 'valores';
};

subtest 'valor: "-", "ND…", vírgula, asterisco; texto morre' => sub {
  my $v = \&EduMaps::Ingestion::Job::INEPIdeb::_valor;
  is $v->('-', 'x'), undef, '"-"';
  is $v->("ND$_", 'x'), undef, "\"ND$_\"" for '', '*', '**', '***';
  is $v->('201,01*', 'x'), 201.01, 'média estadual';
  is $v->('4.0999999999999996', 'x'), 4.0999999999999996, 'número como está (a coluna arredonda)';
  ok !eval { $v->('abc', 'x'); 1 }, 'texto';
};

subtest 'coluna faltando, escola repetida e P acima de 1: morre alto' => sub {
  my $dir = tempdir;
  ok !eval { job()->ler_ideb($AI, 'fundamental_i', [2027]); 1 }, 'ano que o arquivo não tem';
  like $@, qr/faltam colunas: VL_APROVACAO_2027_SI_4/, 'diz qual';

  my @l = split /\n/, path($EM)->slurp;
  my ($i) = grep { $l[$_] =~ /^RO,/ } 0 .. $#l;
  my $dup = $dir->child('dup.csv');
  $dup->spew(join("\n", @l[0 .. $i], $l[$i], @l[ $i + 1 .. $#l ]));
  ok !eval { job()->ler_ideb("$dup", 'ensino_medio', [2025]); 1 }, 'escola repetida';
  like $@, qr/repetida/, 'diz qual';
};

subtest 'carga: substitui os anos numa transação; MVs depois' => sub {
  my $dbh = IdDBH->new;
  my $j = job(app => mock_app($dbh));
  my $r = $j->ler_ideb($AI, 'fundamental_i', [ 2023, 2025 ]);
  my $n = $j->carregar_ideb($r->{linhas}, [ 2023, 2025 ]);
  is $n, scalar @{ $r->{linhas} }, 'todas as linhas';
  like $dbh->{dos}[0][0], qr/^DELETE FROM clean\.ideb_notas_escolas WHERE ano = ANY/, 'apaga os anos antes';
  is_deeply $dbh->{dos}[0][1], [ 2023, 2025 ], 'só os anos pedidos';
  like $dbh->{dos}[1][0], qr/^INSERT INTO clean\.ideb_notas_escolas \(id_escola, sg_uf/, 'insere';
  is scalar(@{ $dbh->{dos}[1] }) - 1, $n * 19, "binds de $n linhas × 19 colunas";

  $j->atualizar_mvs;
  is_deeply [ map { $_->[0] } @{ $dbh->{dos} }[ 2 .. 4 ] ],
    [ map { "REFRESH MATERIALIZED VIEW $_" } qw(clean.consistent_schools analytics.mv_rede_escolas analytics.mv_municipios_consolidado) ],
    'as três MVs que leem a tabela, na ordem';

  my $falha = IdDBH->new(falhar => 1);
  ok !eval { job(app => mock_app($falha))->carregar_ideb($r->{linhas}, [2025]); 1 }, 'falha na inserção';
  like $@, qr/nada gravado/, 'propaga';
};

subtest '#915: partes, URL das redes na allowlist' => sub {
  my $j = job();
  is_deeply $j->partes({}), { escolas => 1, redes => 1 }, 'padrão: as duas';
  is_deeply $j->partes({ partes => 'redes' }), { redes => 1 }, 'só as redes';
  ok !eval { $j->partes({ partes => 'tudo' }); 1 }, 'parte desconhecida';
  is_deeply [ $j->tabelas({ partes => 'redes' }) ], ['clean.ideb_redes'], 'tabelas da parte';
  is $j->url_redes('anos_iniciais', 2025),
    'https://download.inep.gov.br/ideb/resultados/divulgacao_anos_iniciais_municipios_2025.zip', 'URL';
  ok eval { $j->exigir_allowlist($j->url_redes($_, 2025)) }, "$_ permitido" or diag $@ for qw(anos_iniciais anos_finais ensino_medio);
};

subtest '#915: a planilha por município (amostra real: Salvador e uma linha em notação científica)' => sub {
  my $r = job()->ler_redes($MUN, 'fundamental_i', 2025);
  is $r->{redes}, 4, 'Salvador (estadual, municipal, pública) e Altamira (estadual)';
  my %l = map { ("$_->{codigo_ibge}|$_->{rede}|$_->{ano}" => $_) } @{ $r->{linhas} };
  is $l{'2927408|municipal|2025'}{ideb_observado}, 5.6, 'Salvador, rede municipal, 2025: o oficial do INEP';
  is $l{'2927408|municipal|2023'}{ideb_observado}, 5.3, '2023';
  is $l{'2927408|publica|2025'}{rede}, 'publica', '"Pública" vira publica';
  is $l{'2927408|municipal|2021'}{ideb_projecao}, 5.1, 'a projeção até 2021';
  is $l{'1505700|estadual|2007'}{indicador_rendimento}, 0.027385, '"2.7385E-2": notação científica';
  is $l{'2927408|municipal|2025'}{sg_uf}, 'BA', 'a UF';

  my $dbh = IdDBH->new;
  my $n = job(app => mock_app($dbh))->carregar_redes($r->{linhas});
  is $n, scalar @{ $r->{linhas} }, 'todas as linhas';
  is $dbh->{dos}[0][0], 'DELETE FROM clean.ideb_redes', 'a tabela é substituída inteira (a série da edição)';
  like $dbh->{dos}[1][0], qr/^INSERT INTO clean\.ideb_redes \(codigo_ibge, sg_uf/, 'insere';
};

subtest '#915: rede desconhecida e linha repetida morrem' => sub {
  my $dir = tempdir;
  my @l = split /\n/, path($MUN)->slurp;
  my ($i) = grep { $l[$_] =~ /^BA,2927408,.*,Municipal,/ } 0 .. $#l;
  my $x = $dir->child('rede.csv');
  $x->spew(join "\n", map { $_ == $i ? $l[$_] =~ s/,Municipal,/,Comunitária,/r : $l[$_] } 0 .. $#l);
  ok !eval { job()->ler_redes("$x", 'fundamental_i', 2025); 1 }, 'rede desconhecida';
  like $@, qr/rede desconhecida/, 'diz qual';
  my $d = $dir->child('dup.csv');
  $d->spew(join("\n", @l[0 .. $i], $l[$i], @l[ $i + 1 .. $#l ]));
  ok !eval { job()->ler_redes("$d", 'fundamental_i', 2025); 1 }, 'repetida';
  like $@, qr/repetida/, 'diz qual';
};

done_testing;
