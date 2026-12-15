# t/04-api/rede/assessor.t
# #859 (épico #854, AS-05, AS-06): na visão da rede, os apontes do assessor
# das escolas do vínculo, por escola e sinal, com o desfecho da escola:
# dispensado (com o motivo), sem resposta (a escola viu), a escola ainda não
# viu, resolvido. O escopo (só o vínculo), o aviso de prazo não informado e o CSV.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Assessor;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.assessor_apontes.visto_em ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM information_schema.columns WHERE table_schema = 'clean' AND table_name = 'assessor_apontes' AND column_name = 'visto_em'});

my $MUN  = 9985901;
my $OUT  = 9985902;
my %E    = (A => '60859001', B => '60859002', C => '60859003');
my $REDE = sprintf 'assessor.rede.%d@edumaps.test', $$;
my $ANO  = (localtime)[5] + 1900;
my $M    = 'EduMaps::Model::Assessor';

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.rede_pdde_prazos WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, \@i);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, 3, ?, 'Vila Assessor', 'ZZ', 1)});
$censo->execute($E{A}, 'A Escola', $MUN);
$censo->execute($E{B}, 'B Escola', $MUN);
$censo->execute($E{C}, 'C de fora', $OUT);
my $rep = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_total, data_pagamento, pc_texto)
  VALUES (2085, ?, 'ZZ', 'PDDE / PDDE Basico', 'TESTE', ?, ?, '2085-03-01', ?)});
$rep->execute($E{A}, 1000, 1000, 'UEx: Há pendência de prestação de contas | EEx/EM: Não foi identificada pendência');
$rep->execute($E{B}, 500, 500, undef);
$rep->execute($E{C}, 700, 700, undef);

# A escola A viu os apontes no painel e dispensou o do dinheiro.
my $a = $M->atualizar($dbh, $E{A});
$M->marcar_vistos($dbh, [ map { $_->{id} } @{ $a->{apontes} } ]);
my ($dinheiro) = grep { $_->{sinal} eq 'pdde_sem_registro' } @{ $a->{apontes} };
$M->dispensar($dbh, $E{A}, undef, $dinheiro->{id}, 'Os gastos estão no caderno da APM');

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Assessor', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok('/api/rede/assessor')->status_is(401);
my $r = $t->get_ok('/api/rede/assessor', $H)->status_is(200)->tx->res->json;
my %L = map { ("$_->{cod_inep}|$_->{sinal}" => $_) } @{ $r->{linhas} };

subtest 'o escopo: só as escolas do vínculo' => sub {
  is $r->{n_escolas}, 2, 'A e B';
  ok !grep({ $_->{cod_inep} == $E{C} } @{ $r->{linhas} }), 'a escola de fora não aparece';
  is $dbh->selectrow_array('SELECT count(*) FROM clean.assessor_apontes WHERE cod_inep = ?', {}, $E{C}), 0, '…e as regras nem rodam para ela';
  like $r->{aviso}, qr/^Apontes das regras assessor-v\d+ .* o desfecho e o motivo são da escola\.$/, 'o aviso';
};

subtest 'o desfecho por escola e sinal (AS-06)' => sub {
  is $L{"$E{A}|pdde_sem_registro"}{dispensado}, 1, 'A: o dinheiro dispensado';
  is $L{"$E{A}|pendencia_fnde"}{sem_resposta}, 1, 'A: a pendência vista, sem resposta';
  is $L{"$E{B}|pdde_sem_registro"}{nao_vista}, 1, 'B: a escola ainda não viu (as regras rodaram para a rede)';
  is $L{"$E{A}|pdde_sem_registro"}{pendente}, Mojo::JSON::false, 'o dispensado não é pendente';
  is $L{"$E{B}|pdde_sem_registro"}{pendente}, Mojo::JSON::true, 'o não visto é pendente';
  is $L{"$E{A}|pendencia_fnde"}{rotulo}, 'Pendência no FNDE', 'o rótulo do sinal';
  is [ @{ $r->{totais} }{qw(apontes dispensado sem_resposta nao_vista resolvido)} ], [ 3, 1, 1, 1, 0 ], 'os totais';
  my ($d) = grep { $_->{estado} eq 'dispensado' } @{ $r->{apontes} };
  is $d->{motivo}, 'Os gastos estão no caderno da APM', 'o motivo da escola';
  like $d->{frase}, qr/R\$ 1\.000,00/, 'a frase do aponte';
  ok !(grep { $_->{estado} ne 'dispensado' && defined $_->{motivo} } @{ $r->{apontes} }), 'motivo só no dispensado';
};

subtest '#895 (AE-04): o resumo por sinal e de quem é a pendência' => sub {
  my %S = map { ($_->{sinal} => $_) } @{ $r->{por_sinal} };
  is [ @{ $S{pdde_sem_registro} }{qw(escolas apontes escolas_pendentes)} ], [ 2, 2, 1 ], 'o PDDE sem registro: 2 escolas, 1 pendente (B)';
  is $S{pendencia_fnde}{responsavel}, { escola => 1, rede => 0, ambas => 0 }, 'a pendência: de quem é';
  is $S{pendencia_fnde}{frase}, '1 escola com pendência no FNDE em aberto: 1 da escola (UEx).', '…numa frase';
  my ($p) = grep { $_->{sinal} eq 'pendencia_fnde' } @{ $r->{apontes} };
  is $p->{responsavel}, 'escola', '…e no aponte';
  my $csv = Mojo::Util::decode('UTF-8', $t->get_ok('/api/rede/assessor.csv', $H)->status_is(200)->tx->res->body);
  like $csv, qr/Sinal;Escolas;Apontes;"Escolas sem resposta ou que não viram";Resumo/, 'o CSV traz o resumo por sinal';
  like $csv, qr/"Pendência no FNDE";1;1;1;"1 escola com pendência no FNDE em aberto: 1 da escola \(UEx\)\."/, '…com a frase';
  like $csv, qr/"De quem é a pendência"/, '…e a coluna de quem é a pendência';
  like $csv, qr/"A Escola";60859001;"Pendência no FNDE";.*"da escola \(UEx\)"/, '…na linha';
};

subtest 'resolvido: o sinal deixou de valer' => sub {
  $dbh->do(q{UPDATE clean.pdde_fnde_repasse SET pc_texto = NULL WHERE codigo_inep = ?}, {}, $E{A});
  my $r2 = $t->get_ok('/api/rede/assessor', $H)->status_is(200)->tx->res->json;
  my ($l) = grep { $_->{cod_inep} == $E{A} && $_->{sinal} eq 'pendencia_fnde' } @{ $r2->{linhas} };
  is [ @$l{qw(resolvido sem_resposta)} ], [ 1, 0 ], 'a pendência saiu: resolvida';
};

subtest 'o aviso do prazo não informado (AS-05)' => sub {
  is scalar @{ $r->{sem_prazo} }, 1, 'o vínculo sem prazo do exercício';
  is $r->{sem_prazo}[0]{co_municipio}, $MUN, 'qual';
  $dbh->do(q{INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_prestacao) VALUES (3, ?, ?, ?)}, {}, $MUN, $ANO, "$ANO-12-20");
  is $t->get_ok('/api/rede/assessor', $H)->status_is(200)->tx->res->json->{sem_prazo}, [], 'com o prazo informado, sem aviso';
};

subtest 'o CSV' => sub {
  my $csv = Mojo::Util::decode('UTF-8', $t->get_ok('/api/rede/assessor.csv', $H)->status_is(200)
    ->header_like('Content-Disposition' => qr/assessor-rede-\d{4}\.csv/)->tx->res->body);
  like $csv, qr/Escola;INEP;Sinal;Aponte;Prazo;Desfecho;"Motivo da escola";Desde;"Desfecho em";"Versão das regras"/, 'o cabeçalho';
  like $csv, qr/"A Escola";60859001;"PDDE sem gasto registrado no plano";"[^"]+R\$ 1\.000,00[^"]+";;dispensado;"Os gastos estão no caderno da APM";\d{4}-\d\d-\d\d;\d{4}-\d\d-\d\d;assessor-v\d+/, 'a linha do dispensado';
  like $csv, qr/"B Escola";60859002;.*"a escola ainda não viu"/, 'o não visto';
  unlike $csv, qr/C de fora/, 'sem a escola de fora';
};

done_testing;
