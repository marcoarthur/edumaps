# t/04-api/gestor/pdde_prestacao.t
# #717 (épico #712): a prestação de contas assistida do PDDE — o calendário
# (os prazos que a rede define), o checklist, a adimplência (situação do
# exercício e pendência atual), o relatório (JSON e CSV), a relação de
# pagamentos na ação (CNPJ, nunca CPF) e a linha no resumo dos alertas.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);
use EduMaps::Model::PddePrestacao;
use EduMaps::Task::PlanosAlertas;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.rede_pdde_prazos')");
skip_all('clean.rede_pdde_prazos ausente (migration nao aplicada)') unless $has;

my $MUN = 9971701;   # município fictício
my $A = '60717001';
my $B = '60717002';
my $ANO = 2024;
my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "pdde.pc.$P\@edumaps.test";
my $REDE  = "pdde.pc.rede.$P\@edumaps.test";
my $SENHA = 'senha123';

my $limpar = sub {
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.rede_pdde_prazos WHERE co_municipio = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ANY(?)', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ $A, $B ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
};
$limpar->();
END { $limpar->() if $has }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, 3, ?, 'Vila Contas', 'ZZ', 1)});
$censo->execute($A, 'A Escola', $MUN);
$censo->execute($B, 'B Escola', $MUN);

$dbh->do(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
           VALUES (?, ?, '60717000000101', ?, 'fnde', 'fnde', 'uex-escola-v2', ?)}, {}, $A, $_->[0], $_->[1], "$MUN")
  for ['202404', 1000], ['202410', 500];

$dbh->do(q{INSERT INTO clean.pdde_fnde_prestacao (ano, programa, codigo_inep, uf, cnpj_uex, situacao_uex, suspensao_uex, situacao_eex, suspensao_eex)
           VALUES (?, 'PDDE', ?, 'ZZ', '60717000000101', 'Inadimplente', true, 'Adimplente', false)}, {}, $ANO, $A);
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, cnpj_uex, destinacao, programa, pago_total, pc_texto, cadastro_texto)
           VALUES (?, ?, 'ZZ', '60717000000101', 'PDDE / PDDE Basico - 1 Parcela', 'PDDE', 1000, ?, 'Mandato vigente.')}, {},
  $ANO, $A, "UEx: Há pendência de prestação de contas.\nEEx/EM: Não foi identificada pendência.");

# --- o plano da escola A: três ações PDDE ------------------------------------
my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao, alertas_ativos)
  VALUES (?, 'acao', 'Plano PDDE', 'vigente', true) RETURNING id}, {}, $A);
my ($obj) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'Obj', 1) RETURNING id}, {}, $pid);
my $acao = sub (%a) {
  my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.planos_acoes
    (objetivo_id, descricao, situacao, prazo, custo_previsto, fonte_recurso, custo_executado, executado_em,
     documento_fiscal, fornecedor_cnpj, fornecedor_nome, natureza)
    VALUES (?, ?, 'em_andamento', ?, ?, 'pdde', ?, ?, ?, ?, ?, ?) RETURNING id}, {},
    $obj, @a{qw(descricao prazo previsto executado executado_em documento cnpj fornecedor natureza)});
  return $id;
};
my $a1 = $acao->(descricao => 'Material pedagógico', prazo => '2024-06-30', previsto => 400, executado => 300,
  executado_em => '2024-05-10', documento => 'NF 123', cnpj => '12345678000195', fornecedor => 'Papelaria Ltda', natureza => 'custeio');
my $a2 = $acao->(descricao => 'Ventiladores', prazo => '2024-09-30', previsto => 200, executado => 200, executado_em => '2024-08-01');
my $a3 = $acao->(descricao => 'Reforma', prazo => '2024-11-30', previsto => 900);

my $gid_tmp;
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor PC', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
($gid_tmp) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

# evidências: uma nota na a1 e a ata da reunião do conselho
$dbh->do(q{INSERT INTO clean.planos_evidencias (acao_id, tipo, texto) VALUES (?, 'nota', 'Nota fiscal guardada na secretaria')}, {}, $a1);
my ($rid) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status)
  VALUES (?, ?, 'Conselho escolar: prestação de contas do PDDE', '2024-12-05 18:00-03', 'realizada') RETURNING id}, {}, $A, $gid_tmp);

subtest 'o checklist sem a ata' => sub {
  my $p = EduMaps::Model::PddePrestacao->prestacao($dbh, $A, $ANO, '2026-12-02');
  my %c = map { $_->{item} => $_ } @{ $p->{checklist} };
  is([ @{ $c{execucao} }{qw(total feitos)} ], [3, 2], 'duas de três ações com a execução');
  is(${ $c{execucao}{ok} }, 0, 'execução incompleta');
  is([ @{ $c{comprovantes} }{qw(total feitos)} ], [2, 1], 'uma das executadas com comprovante');
  is([ @{ $c{pagamentos} }{qw(total feitos)} ], [2, 1], 'uma com os dados do pagamento');
  is(${ $c{ata}{ok} }, 0, 'sem ata ligada');
  is($c{saldo}{valor}, 1000, 'saldo estimado: 1.500 recebidos - 500 executados');
  is(${ $p->{completo} }, 0, 'incompleto');
  is($p->{calendario}{situacao}, 'nao_informado', 'a rede ainda não informou o prazo');
  like($p->{aviso}, qr/não envia nada ao FNDE/, 'o aviso');
};

$dbh->do(q{INSERT INTO clean.planos_evidencias (acao_id, tipo, reuniao_id) VALUES (?, 'ata', ?)}, {}, $a1, $rid);

subtest 'a ata do conselho ligada a uma ação PDDE' => sub {
  my $p = EduMaps::Model::PddePrestacao->prestacao($dbh, $A, $ANO, '2026-12-02');
  my ($ata) = grep { $_->{item} eq 'ata' } @{ $p->{checklist} };
  is(${ $ata->{ok} }, 1, 'a ata conta');
  like($ata->{detalhe}, qr/Conselho escolar: prestação de contas do PDDE \(2024-12-05\)/, 'com o título e a data');
};

subtest '#762: de quem é a pendência (o texto do PDDE Info)' => sub {
  my $P = 'EduMaps::Model::PddePrestacao';
  my $f = sub { my $p = $P->pendencia_partes($_[0]); [ @{$p}{qw(uex eex alguma)} ] };
  is($f->('UEx: Há pendência de prestação de contas. | EEx/EM: Não foi identificada pendência de prestação de contas no exercício consultado.'),
     [ 1, 0, 1 ], 'só a UEx');
  is($f->('UEx: Não foi identificada pendência de prestação de contas no exercício consultado. | EEx/EM: Há pendência de prestação de contas.'),
     [ 0, 1, 1 ], 'só a EEx');
  is($f->('UEx: Há pendência de prestação de contas. | EEx/EM: Há pendência de prestação de contas.'), [ 1, 1, 1 ], 'as duas');
  is($f->('UEx: Informação de prestação de contas indisponível. | EEx/EM: Não foi identificada pendência de prestação de contas no exercício consultado.'),
     [ undef, 0, 0 ], 'indisponível não é pendência nem "em dia"');
  is($f->("UEx: Há pendência de prestação de contas.\nEEx/EM: Não foi identificada pendência."), [ 1, 0, 1 ], 'separado por linha');
  is($f->('Há pendência de prestação de contas.'), [ undef, undef, 1 ], 'sem o dono: só "alguma"');
  is($f->(undef), [ undef, undef, 0 ], 'sem texto');
};

subtest 'a adimplência: a situação do exercício e a pendência atual' => sub {
  my $ad = EduMaps::Model::PddePrestacao->adimplencia($dbh, $A, $ANO);
  is(${ $ad->{fonte} }, 1, 'há fonte');
  is(${ $ad->{inadimplente} }, 1, 'inadimplente no exercício');
  is(${ $ad->{suspensao} }, 1, 'com suspensão');
  is(${ $ad->{tem_pendencia} }, 1, 'e com pendência atual');
  is($ad->{pendencia_atual}, ['UEx: Há pendência de prestação de contas.', 'EEx/EM: Não foi identificada pendência.'], 'as linhas do texto');
  is($ad->{situacao}[0]{programa_rotulo}, 'PDDE Básico', 'o programa com rótulo');
  is([ map { defined $_ ? $$_ : undef } @{$ad}{qw(pendencia_uex pendencia_eex)} ], [ 1, 0 ], '#762: a pendência é da UEx, não da EEx');
  is($ad->{pendencia_exercicio}, $ANO, '#762: o exercício consultado');
  my $b = EduMaps::Model::PddePrestacao->adimplencia($dbh, $B, $ANO);
  is(${ $b->{fonte} }, 0, 'escola sem dado do FNDE: a tela diz que não há');
};

# --- a rede: os prazos e a adimplência ---------------------------------------
my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede PC', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok("/api/rede/pdde/prazos?ano=$ANO", $H)->status_is(200)
  ->json_is('/redes/0/co_municipio' => $MUN)->json_is('/redes/0/prazo_prestacao' => undef);
$t->put_ok('/api/rede/pdde/prazos', $H, json => { tp_dependencia => 3, co_municipio => 9999999, ano => $ANO, prazo_prestacao => '2024-12-31' })
  ->status_is(403);
$t->put_ok('/api/rede/pdde/prazos', $H, json => { tp_dependencia => 3, co_municipio => $MUN, ano => $ANO, prazo_execucao => '2024-12-31', prazo_prestacao => '2024-10-31' })
  ->status_is(400)->json_like('/error' => qr/não pode ser antes/);
$t->put_ok('/api/rede/pdde/prazos', $H, json => { tp_dependencia => 3, co_municipio => $MUN, ano => $ANO, prazo_prestacao => '31/12/2024' })
  ->status_is(400);
$t->put_ok('/api/rede/pdde/prazos', $H, json => { tp_dependencia => 3, co_municipio => $MUN, ano => $ANO, prazo_execucao => '2024-10-31', prazo_prestacao => '2024-12-31' })
  ->status_is(200)->json_is('/redes/0/prazo_prestacao' => '2024-12-31');
$t->put_ok('/api/rede/pdde/prazos', $auth, json => { tp_dependencia => 3, co_municipio => $MUN, ano => $ANO, prazo_prestacao => '2024-12-31' })
  ->status_is(403, 'o gestor da escola não define o prazo');

$t->get_ok("/api/rede/pdde/adimplencia?ano=$ANO", $H)->status_is(200)
  ->json_is('/n_escolas' => 2)->json_is('/inadimplentes' => 1)->json_is('/com_pendencia' => 1)->json_is('/sem_dado' => 1)
  ->json_is('/escolas/0/cod_inep' => $A)
  ->json_is('/com_pendencia_uex' => 1)->json_is('/com_pendencia_eex' => 0, '#762: a pendência é da escola, não da rede')
  ->json_is('/escolas/0/pendencia_uex' => Mojo::JSON::true)->json_is('/escolas/0/pendencia_eex' => Mojo::JSON::false)
  ->json_is('/escolas/0/pendencia_exercicio' => $ANO)->json_is('/exercicios_pendencia_eex' => []);
# #758 (DE-01): sem ?ano=, o último exercício com dado do FNDE nas escolas da rede
$t->get_ok('/api/rede/pdde/adimplencia', $H)->status_is(200)
  ->json_is('/ano' => $ANO, 'o padrão é o exercício com dado, não o ano corrente')->json_is('/anos' => [$ANO]);

# --- o gestor ----------------------------------------------------------------
$t->get_ok("/api/gestor/$A/pdde/prestacao?ano=$ANO")->status_is(401);
$t->get_ok("/api/gestor/$B/pdde/prestacao?ano=$ANO", $auth)->status_is(403);
$t->get_ok("/api/gestor/$A/pdde/prestacao?ano=$ANO", $auth)->status_is(200)
  ->json_is('/calendario/informado' => 1)->json_is('/calendario/prazo_prestacao' => '2024-12-31')
  ->json_is('/calendario/situacao' => 'vencido')->json_is('/recebido/total' => 1500)->json_is('/executado' => 500);

subtest 'o relatório: JSON e CSV' => sub {
  my $r = $t->get_ok("/api/gestor/$A/pdde/prestacao/relatorio?ano=$ANO", $auth)->status_is(200)->tx->res->json;
  is($r->{demonstrativo}{despesa_custeio}, 300, 'custeio');
  is($r->{demonstrativo}{despesa_sem_natureza}, 200, 'sem natureza');
  is($r->{demonstrativo}{saldo_anterior}, undef, 'saldo anterior a preencher');
  is(scalar @{ $r->{pagamentos} }, 2, 'dois pagamentos');
  $t->get_ok("/api/gestor/$A/pdde/prestacao/relatorio?ano=$ANO&formato=csv", $auth)->status_is(200)
    ->header_like('Content-Disposition' => qr/prestacao-pdde-$A-$ANO\.csv/);
  my $csv = decode('UTF-8', $t->tx->res->body);
  like($csv, qr/não é o documento oficial/, 'o cabeçalho avisa');
  like($csv, qr/12\.345\.678\/0001-95;"?Papelaria Ltda/, 'o CNPJ formatado');
  like($csv, qr/2024-08-01;"a preencher";"a preencher";"a preencher";Ventiladores;"a preencher";200,00/, 'o que falta sai "a preencher"');
  like($csv, qr/"?Saldo do exercício anterior"?;"?a preencher/, 'o saldo anterior a preencher');
  $t->get_ok("/api/gestor/$A/pdde/prestacao/relatorio", $auth)->status_is(400);
};

subtest 'a relação de pagamentos na ação: CNPJ sim, CPF não' => sub {
  my $url = "/api/gestor/$A/planos/$pid/acoes/$a2";
  $t->put_ok($url, $auth, json => { fornecedor_cnpj => '123.456.789-09' })->status_is(400)
    ->json_like('/campos/fornecedor_cnpj' => qr/CPF não é aceito/);
  $t->put_ok($url, $auth, json => { fornecedor_cnpj => '98.765.432/0001-98', documento_fiscal => 'NF 9', natureza => 'capital',
                                    fornecedor_nome => 'Eletro SA' })->status_is(200)
    ->json_is('/fornecedor_cnpj' => '98765432000198')->json_is('/natureza' => 'capital');
  $t->put_ok($url, $auth, json => { natureza => 'outra' })->status_is(400);
};

subtest 'o resumo diário dos alertas ganha o prazo da prestação de contas' => sub {
  # a2 ganhou os dados; falta a3 (sem execução) e o comprovante da a2
  my $res = EduMaps::Model::PddePrestacao->anexar_prazos($dbh, [], '2024-12-20');
  my ($g) = grep { $_->{email} eq $EMAIL } @$res;
  ok($g, 'o gestor da escola A entra no resumo');
  is($g->{prestacao_pdde}{dias}, 11, 'faltam 11 dias');
  my $corpo = EduMaps::Task::PlanosAlertas::corpo($g, 'https://edumaps.test', '2024-12-20');
  like($corpo, qr{Prestação de contas do PDDE \(2024\): o prazo informado pela rede \(31/12/2024\) vence em 11 dias, e faltam \d+ itens? do checklist}, 'o corpo');
  like(EduMaps::Task::PlanosAlertas::assunto($g), qr/prazo da prestação de contas do PDDE/, 'o assunto');
  my $longe = EduMaps::Model::PddePrestacao->anexar_prazos($dbh, [], '2024-06-01');
  ok(!grep({ $_->{email} eq $EMAIL } @$longe), 'longe do prazo, não alerta');
};

done_testing;
