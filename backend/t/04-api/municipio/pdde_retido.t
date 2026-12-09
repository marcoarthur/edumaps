# t/04-api/municipio/pdde_retido.t
# #788 (DT-01): o PDDE devido e o pago no exercício da pendência, pelo dono
# da pendência (sem pendência, só da escola/UEx, da prefeitura/EEx/EM; a
# escola com as duas conta na prefeitura), na página pública do município, no
# CSV dela e na prestação de contas da rede. Escola sem registro no PDDE
# Info fica fora da conta (nunca "0 devido"). Município 9978801 e INEPs
# 607880xx: nenhum outro teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);
use EduMaps::Model::PddePrestacao;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.pdde_fnde_repasse ausente') unless $dbh->selectrow_array("SELECT to_regclass('clean.pdde_fnde_repasse')");

my $MUN = 9978801;
my %E = (OK => 60788001, UEX => 60788002, EEX => 60788003, DUAS => 60788004, PARC => 60788005, SEM => 60788006, EST => 60788007);
my @MUNIC = grep { $_ ne 'EST' } sort keys %E;

my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, "$MUN");
};
$limpar->();
END { $limpar->() }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
$dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, "$MUN", 'Vila Retida', 'ZZ');
my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (?, ?, ?, ?, ?, 'Vila Retida', 'ZZ', 1)});
$ce->execute($censo, $E{$_}, "Escola $_", ($_ eq 'EST' ? 2 : 3), $MUN) for sort keys %E;

my $SEMP = "UEx: Não foi identificada pendência de prestação de contas no exercício consultado. | EEx/EM: Não foi identificada pendência de prestação de contas.";
my $UEXP = "UEx: Há pendência de prestação de contas. | EEx/EM: Não foi identificada pendência de prestação de contas.";
my $EEXP = "UEx: Não foi identificada pendência de prestação de contas no exercício consultado. | EEx/EM: Há pendência de prestação de contas.";
my $DUAS = "UEx: Há pendência de prestação de contas. | EEx/EM: Há pendência de prestação de contas.";
my $ins = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, final_devido, pago_total, pc_texto)
                          VALUES (?, ?, 'ZZ', ?, ?, ?, ?)});
# o padrão é o exercício mais recente do município (2095); 2094 fica fora (#810: e pode ser escolhido)
$ins->execute(2094, $E{EEX},  'PDDE / Basico', 9999, 9999, $SEMP);
$ins->execute(2095, $E{OK},   'PDDE / Basico - 1', 1000, 1000, $SEMP);
$ins->execute(2095, $E{OK},   'PDDE / Basico - 2', 1000, 1000, $SEMP);
$ins->execute(2095, $E{UEX},  'PDDE / Basico',     800,  0,    $UEXP);
$ins->execute(2095, $E{EEX},  'PDDE / Basico',     500,  undef, $EEXP);
$ins->execute(2095, $E{EEX},  'PDDE EQUIDADE',     3000, 0,    $EEXP);
$ins->execute(2095, $E{DUAS}, 'PDDE / Basico',     700,  0,    $DUAS);
$ins->execute(2095, $E{PARC}, 'PDDE / Basico',     1000, 400,  $EEXP);
$ins->execute(2095, $E{EST},  'PDDE / Basico',     5000, 0,    $EEXP);   # estadual: fora da rede municipal

my %L;
subtest 'página pública: o devido e o pago pelo dono' => sub {
  my $f = $t->get_ok("/api/city/$MUN/dinheiro")->status_is(200)->tx->res->json->{pdde}{fnde};
  my $r = $f->{retido};
  ok $r, 'retido na resposta';
  is $r->{metodo}, 'pdde-retido-v2', 'o método citável';
  like $r->{aviso}, qr/não publica o motivo/, 'o aviso de que a coincidência não é causa';
  is $r->{exercicios}, [2095], 'o exercício da pendência';
  %L = map { ($_->{dono} => $_) } @{ $r->{linhas} };
  is [ map { $_->{dono} } @{ $r->{linhas} } ], [qw(sem uex eex)], 'as três linhas, na ordem';
  is [ @{ $L{sem} }{qw(escolas devido pago sem_pagar escolas_sem_pagamento)} ], [1, 2000, 2000, 0, 0], 'sem pendência: tudo pago';
  is [ @{ $L{uex} }{qw(escolas devido pago sem_pagar escolas_sem_pagamento)} ], [1, 800, 0, 800, 1], 'só da escola';
  is [ @{ $L{eex} }{qw(escolas devido pago sem_pagar escolas_sem_pagamento)} ], [3, 5200, 400, 4800, 2],
    'da prefeitura: a escola com as duas e o pagamento parcial; 2094 e a estadual fora';
  my %esc = map { ($_->{cod_inep} => $_) } @{ $f->{escolas_com_pendencia} };
  is [ @{ $esc{ $E{EEX} } }{qw(devido pago)} ], [3500, 0], 'a escola na lista, com o seu valor (pago vazio conta 0)';
  is [ @{ $esc{ $E{PARC} } }{qw(devido pago)} ], [1000, 400], 'o parcial na lista';
  ok !$esc{ $E{SEM} }, 'a escola sem registro não está na lista';
  is $L{sem}{escolas} + $L{uex}{escolas} + $L{eex}{escolas}, 5, 'a escola sem registro fica fora da conta';
};

subtest '#810: o exercício escolhido (pdde-retido-v2)' => sub {
  my $f = $t->get_ok("/api/city/$MUN/dinheiro")->status_is(200)->tx->res->json->{pdde}{fnde};
  is [ $f->{exercicio}, $f->{exercicios_disponiveis} ], [ 2095, [2095, 2094] ], 'abre no mais recente do município';
  my $g = $t->get_ok("/api/city/$MUN/dinheiro?exercicio_pdde=2094")->status_is(200)->tx->res->json->{pdde}{fnde};
  is $g->{exercicio}, 2094, 'o exercício pedido';
  my %l = map { ($_->{dono} => $_) } @{ $g->{retido}{linhas} };
  is [ map { $l{$_}{escolas} } qw(sem uex eex) ], [1, 0, 0], 'em 2094, só o registro da escola EEX, sem pendência';
  is [ @{ $l{sem} }{qw(devido pago)} ], [9999, 9999], 'o devido e o pago de 2094';
  is $g->{com_pendencia_eex}, 0, 'a contagem segue o exercício';
  is $t->get_ok("/api/city/$MUN/dinheiro?exercicio_pdde=1990")->status_is(200)->tx->res->json->{pdde}{fnde}{exercicio}, 2095,
    'um ano sem dado no município volta ao mais recente';
  $t->get_ok("/api/city/$MUN/dinheiro?exercicio_pdde=20x5")->status_is(400)->json_is('/erro', 'exercicio_invalido');
};

subtest 'o CSV da página' => sub {
  my $csv = decode('UTF-8', $t->get_ok("/api/city/$MUN/dinheiro.csv")->status_is(200)->tx->res->body);
  like $csv, qr/escolas municipais com pendência da prefeitura \(EEx\/EM\)";"devido \(R\$\)";5200,00/, 'o devido da prefeitura';
  like $csv, qr/escolas municipais com pendência da prefeitura \(EEx\/EM\)";"sem pagar \(R\$\)";4800,00/, 'o sem pagar';
  like $csv, qr/pdde-retido-v2/, 'o método na fonte';
};

subtest 'a prestação de contas da rede' => sub {
  my @esc = map { +{ cod_inep => $E{$_}, nome => "Escola $_" } } @MUNIC;
  my $a = EduMaps::Model::PddePrestacao->rede_adimplencia($dbh, \@esc, 2095);
  my %R = map { ($_->{dono} => $_) } @{ $a->{retido}{linhas} };
  is [ map { $R{$_}{sem_pagar} } qw(sem uex eex) ], [ map { $L{$_}{sem_pagar} } qw(sem uex eex) ], 'os mesmos números da página pública';
  ok !exists $a->{retido}{por_escola}, 'o mapa interno não vaza';
  my %l = map { ($_->{cod_inep} => $_) } @{ $a->{escolas} };
  is [ @{ $l{ $E{DUAS} } }{qw(devido pago)} ], [700, 0], 'a escola da lista com o seu valor';
};

subtest 'município sem dado do PDDE Info' => sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ values %E ]);
  my $r = $t->get_ok("/api/city/$MUN/dinheiro")->tx->res->json->{pdde}{fnde}{retido};
  is [ map { $_->{escolas} } @{ $r->{linhas} } ], [0, 0, 0], 'nenhuma escola na conta';
  is $r->{exercicios}, [], 'sem exercício';
};

done_testing;
