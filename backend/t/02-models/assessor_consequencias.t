use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use Mojo::File qw(tempdir);
use lib 't/lib';
use EduMaps::Model::Assessor::Normas;
use EduMaps::Ingestion::Job::NormasPdde;

# #868: o que a norma prevê nos apontes de pendência e de prazo. Os trechos
# de consequência (marca curada `consequencia:`) das normas gerais e das
# próprias das destinações do exercício; a vedação não entra; sem a marca,
# nada. E a recarga só das marcas (--arg marcas=1), sem PDF. Normas de teste
# (ids teste-868-*) num exercício só delas (2096), que termina nele: a norma
# sem fim invadia os exercícios 2097-2099 do normas_busca.t com -j4.

my $N = 'EduMaps::Model::Assessor::Normas';
my $J = 'EduMaps::Ingestion::Job::NormasPdde';

subtest 'a marca consequencia no recorte' => sub {
  my $tr = [ map { +{ dispositivo => $_->[0], vedacao => $_->[1] } }
             ['Art. 35', 0], ['Art. 35, § 1º', 0], ['Art. 35, § 2º', 1], ['Art. 350', 0], ['Art. 4º', 0] ];
  is $J->marcar_consequencia($tr, ['Art. 35', 'Art. 99']), ['Art. 99'], 'o rótulo sem trecho volta';
  is [ map { $_->{consequencia} } @$tr ], [ 1, 1, 0, 0, 0 ], 'o artigo e os de dentro, sem a vedação e sem o Art. 350';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'sem a coluna consequencia'
  unless $dbh->selectrow_array(q{SELECT 1 FROM information_schema.columns WHERE table_schema = 'clean' AND table_name = 'norma_trecho' AND column_name = 'consequencia'});

my $INEP = '60868001';
my $ANO  = 2096;
my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste-868-%'});
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, $INEP);
};
$limpar->();
END { $limpar->() if $dbh }

my $norma = sub ($id, %o) {
  $dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate, manifesto_versao)
             VALUES (?, 'Resolução CD/FNDE', ?, ?, '2096-01-01', 'FNDE', 'e', ?, ?, ?, ?, 'teste')}, undef,
    $id, $o{numero}, $ANO, "https://www.gov.br/$id.pdf", $o{geral} ? 1 : 0, $o{de} // $ANO, $o{ate} // $ANO);
  $dbh->do('INSERT INTO clean.norma_destinacao (norma_id, padrao, exercicio_de, exercicio_ate) VALUES (?, ?, ?, ?)', undef, $id, $_, $o{de} // $ANO, $o{ate} // $ANO)
    for @{ $o{dest} // [] };
  my $i = 0;
  $dbh->do('INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, consequencia) VALUES (?, ?, ?, ?, ?, ?, ?)', undef,
    $id, ++$i, $_->[0], scalar(($_->[0] =~ /^(Art\. [^,]+)/)[0]), $_->[1], $_->[2] // 0, $_->[3] // 0) for @{ $o{trechos} };
};
# a regra geral: o Art. 35 (e o parágrafo de dentro, que não repete) e um artigo sem marca
$norma->('teste-868-geral', numero => 1, geral => 1, dest => ['TESTE868 / Basico%'], trechos => [
  ['Art. 4º', 'Os recursos destinam-se a custeio e capital.'],
  ['Art. 35', 'O FNDE notificará para regularizar em 30 dias.', 0, 1],
  ['Art. 35, § 1º', 'O FNDE notificará … § 1º o parágrafo', 0, 1],
]);
# a norma do programa: o Art. 6º; a de outro programa não entra
$norma->('teste-868-prog', numero => 2, dest => ['TESTE868 / Prog%'], trechos => [['Art. 6º', 'Sem pendência para receber.', 0, 1]]);
$norma->('teste-868-outro', numero => 3, dest => ['TESTE868 / Outro%'], trechos => [['Art. 9º', 'Outro programa.', 0, 1]]);
# a norma fora de vigência não entra
$norma->('teste-868-velha', numero => 4, geral => 1, de => 2090, ate => 2095, trechos => [['Art. 1º', 'Revogada.', 0, 1]]);
# a norma sem marca não aparece
$norma->('teste-868-sem', numero => 5, geral => 1, trechos => [['Art. 1º', 'Sem consequência.']]);

my $so_teste = sub ($r) { [ grep { $_->{id} =~ /^teste-868-/ } @{ $r->{normas} } ] };

subtest 'o que a norma prevê' => sub {
  my $r = $N->preve($dbh, ['TESTE868 / Prog 2096'], $ANO);
  my $n = $so_teste->($r);
  is [ map { $_->{id} } @$n ], [qw(teste-868-prog teste-868-geral)], 'a própria primeiro, depois a geral; sem a de outro programa, a velha e a sem marca';
  is $n->[0]{propria}, 1, 'a própria';
  is $n->[0]{destinacoes}, ['TESTE868 / Prog 2096'], '…com a destinação';
  is [ map { $_->{dispositivo} } @{ $n->[1]{trechos} } ], ['Art. 35'], 'só a raiz (o § 1º não repete)';
  is $n->[1]{url_oficial}, 'https://www.gov.br/teste-868-geral.pdf', 'o link oficial';
  is [ map { $_->{id} } @{ $so_teste->($N->preve($dbh, [], $ANO)) } ], ['teste-868-geral'], 'sem destinação: só as gerais';
};

subtest 'no aponte' => sub {
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_capital, pago_total)
             VALUES (?, ?, 'ZZ', 'TESTE868 / Prog 2096', 'TESTE', 100, 0, 100)}, undef, $ANO, $INEP);
  for my $s (qw(pendencia_fnde prestacao_chegando)) {
    my $r = $N->consequencias_aponte($dbh, $INEP, $s, { exercicio => $ANO });
    is [ map { $_->{id} } @{ $so_teste->($r) } ], [qw(teste-868-prog teste-868-geral)], "$s: as normas do exercício";
    is $r->{exercicio}, $ANO, "$s: o exercício";
  }
  is $N->consequencias_aponte($dbh, $INEP, 'saldo_parado', { ano => $ANO }), undef, 'o aponte de dinheiro não tem a parte da consequência';
  is $N->consequencias_aponte($dbh, $INEP, 'pendencia_fnde', { exercicio => 2080 }), undef, 'exercício sem norma com a marca: nada';
};

subtest 'a recarga só das marcas, sem PDF' => sub {
  my $dir = tempdir;
  my $f = $dir->child('m.yml');
  my $yml = sub ($cq) { $f->spew(<<~"YML", 'UTF-8'); "$f" };
    versao: normas-pdde-v9
    normas:
      - id: teste-868-geral
        tipo: Resolução CD/FNDE
        numero: 1
        ano: 2096
        data_ato: 2096-01-01
        orgao: FNDE
        ementa: e
        url: https://www.gov.br/teste-868-geral.pdf
        geral: true
        vigencia_de: 2096
        base: ["Art. 4º"]
        consequencia: $cq
    YML
  my $job = $J->new(app => $t->app, log => $t->app->log, max_retries => 0);
  local *EduMaps::Ingestion::Job::NormasPdde::obter_pdf = sub { die "não pode ler o PDF\n" };
  $job->run({ manifesto => $yml->('["Art. 35, § 1º"]'), marcas => 1 });
  my %m = map { ($_->[0] => [ $_->[1], $_->[2] ]) } @{ $dbh->selectall_arrayref(
    q{SELECT dispositivo, base::int, consequencia::int FROM clean.norma_trecho WHERE norma_id = 'teste-868-geral'}) };
  is $m{'Art. 4º'}, [1, 0], 'a base marcada';
  is $m{'Art. 35'}, [0, 0], 'a consequência tirada do Art. 35';
  is $m{'Art. 35, § 1º'}, [0, 1], '…e posta no § 1º';
  is $dbh->selectrow_array(q{SELECT manifesto_versao FROM clean.norma WHERE id = 'teste-868-geral'}), 'normas-pdde-v9', 'a versão do manifesto';

  like dies { $job->run({ manifesto => $yml->('["Art. 77"]'), marcas => 1 }) }, qr/consequencia:` sem trecho: Art\. 77/, 'rótulo sem trecho: erro';
  is $dbh->selectrow_array(q{SELECT consequencia::int FROM clean.norma_trecho WHERE norma_id = 'teste-868-geral' AND dispositivo = 'Art. 35, § 1º'}),
    1, '…e nada muda (transação)';
};

subtest 'o manifesto do repositório' => sub {
  my $m = $J->ler_manifesto;
  like $m->{versao}, qr/^normas-pdde-v([4-9]|\d\d)$/, 'v4 ou depois';
  my %cq = map { ($_->{id} => $_->{consequencia}) } @{ $m->{normas} };
  is $cq{'res-cd-fnde-15-2021'}, ['Art. 35', 'Art. 39', 'Art. 41'], 'a 15/2021';
  is $cq{'res-cd-fnde-24-2025'}, ['Art. 6º'], 'a 24/2025';
};

done_testing;
