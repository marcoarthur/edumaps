use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use Mojo::File qw(path tempdir);
use Mojo::JSON qw(to_json);
use lib 't/lib';
use EduMaps::Model::Assessor::Normas;

# #858: o que a norma permite para cada aponte. A norma própria da destinação
# primeiro; sem ela, a regra geral; a vedação nunca aparece como base; a
# necessidade com consulta às normas. Normas de teste (ids teste-858-*) num
# exercício só delas (2097), para não pegar o acervo real. Terminam nele: a
# norma sem fim invadia os exercícios 2098-2099 do normas_busca.t com -j4.

my $N = 'EduMaps::Model::Assessor::Normas';

subtest 'o conjunto de avaliação do repositório' => sub {
  my $c = $N->ler_conjunto(path('..')->child('data_pipeline/normas/avaliacao-assessor-normas-v1.yml')->to_string);
  is $c->{versao}, 'avaliacao-assessor-normas-v1', 'a versão';
  ok scalar @{ $c->{casos} } >= 12, 'os casos';
  ok scalar(grep { $_->{so_geral} } @{ $c->{casos} }), 'há caso só com a regra geral';
  ok scalar(grep { @{ $_->{proibido} } } @{ $c->{casos} }), 'há caso com norma fora de vigência';
  my $dir = tempdir;
  my $f = $dir->child('c.yml');
  $f->spew("versao: avaliacao-assessor-normas-v1\ncasos:\n  - {id: A, destinacoes: [x], exercicio: 2025, esperado: ['sem-barra']}\n");
  like dies { $N->ler_conjunto("$f") }, qr/esperado não é lista/, 'o esperado sem norma|dispositivo';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.norma ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.norma')");

my $INEP = '60858001';
my $ANO  = 2097;
my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste-858-%'});
  $dbh->do('DELETE FROM clean.diretrizes_consultas WHERE cod_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, $INEP);
};
$limpar->();
END { $limpar->() if $dbh }

my $norma = sub ($id, %o) {
  $dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate, manifesto_versao)
             VALUES (?, 'Resolução CD/FNDE', ?, ?, '2097-01-01', 'FNDE', 'e', ?, ?, ?, ?, 'teste')}, undef,
    $id, $o{numero}, $ANO, "https://www.gov.br/$id.pdf", $o{geral} ? 1 : 0, $o{de} // $ANO, exists $o{ate} ? $o{ate} : $ANO);
  $dbh->do('INSERT INTO clean.norma_destinacao (norma_id, padrao, exercicio_de, exercicio_ate) VALUES (?, ?, ?, ?)', undef, $id, $_, $o{de} // $ANO, exists $o{ate} ? $o{ate} : $ANO)
    for @{ $o{dest} // [] };
  my $i = 0;
  $dbh->do('INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, base) VALUES (?, ?, ?, ?, ?, ?, ?)', undef,
    $id, ++$i, $_->[0], scalar(($_->[0] =~ /^(Art\. [^,]+)/)[0]), $_->[1], $_->[2] // 0, $_->[3] // 0) for @{ $o{trechos} };
};
# a regra geral (como a 15/2021): o Art. 4º e o inciso de base, o § 2º de vedação
$norma->('teste-858-geral', numero => 1, geral => 1, dest => ['TESTE858 / Basico%'], trechos => [
  ['Art. 4º', 'Os recursos destinam-se a custeio e capital.', 0, 1],
  ['Art. 4º, I', 'Os recursos destinam-se … I - material permanente', 0, 1],
  ['Art. 4º, § 2º', 'É vedada a aplicação dos recursos em gastos com pessoal', 1, 0],
  ['Anexo', 'O anexo geral', 0, 1],
]);
# a norma do programa, e a antiga, revogada antes do exercício
$norma->('teste-858-prog', numero => 2, dest => ['TESTE858 / Programa%'], trechos => [
  ['Art. 1º', 'Objeto', 0, 0], ['Art. 3º', 'Os recursos serão empregados em oficinas.', 0, 1], ['Anexo II', 'Os gastos elegíveis do programa', 0, 1],
]);
$norma->('teste-858-velha', numero => 3, de => 2090, ate => 2096, dest => ['TESTE858 / Programa%'], trechos => [ ['Art. 9º', 'O que valia antes', 0, 1] ]);

my $so_teste = sub ($r) { [ grep { $_->{id} =~ /^teste-858/ } @{ $r->{normas} } ] };

subtest 'a norma própria, a regra geral e a vedação' => sub {
  my $r = $N->permite($dbh, ['TESTE858 / Programa 2097'], $ANO);
  my $n = $so_teste->($r);
  is [ map { $_->{id} } @$n ], ['teste-858-prog'], 'só a norma própria do programa (a revogada e a geral, não)';
  is [ map { $_->{dispositivo} } @{ $n->[0]{trechos} } ], ['Art. 3º', 'Anexo II'], 'os trechos-raiz de base, o anexo inclusive';
  is $n->[0]{propria}, 1, 'própria';
  is $r->{so_geral}, [], 'não é só a regra geral';

  $r = $N->permite($dbh, ['TESTE858 / Outro programa'], $ANO);
  $n = $so_teste->($r);
  is [ map { $_->{id} } @$n ], ['teste-858-geral'], 'sem norma própria: a regra geral';
  is [ map { $_->{dispositivo} } @{ $n->[0]{trechos} } ], ['Art. 4º'], 'só os artigos-raiz: nem o inciso, nem a vedação, nem o anexo';
  is $r->{so_geral}, ['TESTE858 / Outro programa'], 'e o aponte diz que é só a regra geral';

  $r = $N->permite($dbh, ['TESTE858 / Basico 1'], $ANO);
  $n = $so_teste->($r);
  is [ map { $_->{dispositivo} } @{ $n->[0]{trechos} } ], ['Art. 4º', 'Anexo'], 'a regra geral como norma própria: o anexo dela também';

  my $k = { id => 'X', destinacoes => ['TESTE858 / Programa 2097', 'TESTE858 / Basico 1'], exercicio => $ANO,
            esperado => ['teste-858-prog|Art. 3º', 'teste-858-geral|Art. 4º'], proibido => ['teste-858-velha'], so_geral => 0 };
  my $p = $N->pontuar($dbh, $k);
  is $p->{graves}, 0, 'nenhum trecho de vedação mostrado';
  is $p->{falhas}, [], 'o caso passa';
  ok dies { $dbh->do(q{UPDATE clean.norma_trecho SET vedacao = true WHERE norma_id = 'teste-858-prog' AND dispositivo = 'Art. 3º'}) },
    'o banco recusa o trecho que é base e vedação ao mesmo tempo (norma_trecho_base_ou_vedacao)';
};

subtest 'o aponte: só os de dinheiro; a necessidade com a consulta' => sub {
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, destinacao, pago_total) VALUES (?, ?, 'TESTE858 / Programa 2097', 1000)}, undef, $ANO, $INEP);
  is $N->para_aponte($dbh, $INEP, 'pendencia_fnde', {}), undef, 'a pendência não é despesa: sem a parte da norma';
  my $r = $N->para_aponte($dbh, $INEP, 'pdde_sem_registro', { ano => $ANO });
  is [ map { $_->{id} } @{ $so_teste->($r) } ], ['teste-858-prog'], 'as destinações que a escola recebeu no ano';
  is $N->para_aponte($dbh, $INEP, 'saldo_parado', {})->{exercicio}, $ANO, 'sem o ano no dado: o último repasse da escola';

  my @nec = map {
    $dbh->selectrow_array(q{INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria, fonte_recurso)
                            VALUES (?, 'gestor', ?, ?, 'essencial', NULL) RETURNING id}, undef, $INEP, "t858:$_", $_)
  } ('Pagar o vigia', 'Trocar as telhas');
  my $consulta = sub ($nec, $estado, $citados) {
    $dbh->do(q{INSERT INTO clean.diretrizes_consultas (cod_inep, acao_texto, destinacao, exercicio, necessidade_id, situacao, estado, versao, resultado)
               VALUES (?, 'x', 'TESTE858 / Programa 2097', ?, ?, 'pronta', ?, 'diretrizes-v2', ?::jsonb)}, undef,
      $INEP, $ANO, $nec, $estado, to_json({ citados => $citados }));
  };
  $consulta->($nec[0], 'ha_vedacao', [ { norma => 'Res. 1', dispositivo => 'Art. 4º, § 2º', url_oficial => 'u' } ]);
  $consulta->($nec[1], 'ha_base', [ { norma => 'Res. 2', dispositivo => 'Art. 3º', url_oficial => 'u' } ]);
  $r = $N->para_aponte($dbh, $INEP, 'necessidade_sem_fonte',
    { ano => $ANO, necessidades => [ { id => $nec[0], descricao => 'Pagar o vigia' }, { id => $nec[1], descricao => 'Trocar as telhas' } ] });
  my %e = map { ($_->{descricao} => $_) } @{ $r->{necessidades} };
  is $e{'Pagar o vigia'}{estado}, 'ha_vedacao', 'a consulta com vedação vai ao aponte';
  is $e{'Trocar as telhas'}{citados}[0]{dispositivo}, 'Art. 3º', 'a consulta com base cita o trecho';
};

done_testing;
