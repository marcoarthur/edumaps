# t/04-api/gestor/conferencia_censo.t
# #1030 (rodada OP, OP-04): a conferência do Censo. O último Censo publicado
# da escola ao lado do anterior, com aviso nas mudanças fortes:
#   - a matrícula total que caiu 20% ou mais (e ao menos 10 alunos);
#   - a etapa que zerou;
#   - o item essencial de infraestrutura que passou de "tem" para "não tem".
# A rede vê as escolas com mudança forte. Só leitura do que o INEP publicou.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::ConferenciaCenso;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.censo_escolas_serie ausente (migrations não aplicadas)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.censo_escolas_serie') IS NOT NULL});

my $M     = 'EduMaps::Model::ConferenciaCenso';
my $MUN   = 9910301;
my $OUT   = 9910302;
my $A     = '60103001';    # mudanças fortes
my $B     = '60103002';    # sem mudança forte
my $C     = '60103003';    # outra rede, com mudança forte
my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "cc.gestor.$P\@edumaps.test";
my $REDE  = "cc.rede.$P\@edumaps.test";
my $SENHA = 'senha123';
my @I     = ($A, $B, $C);

my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_escolas_serie WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.censo_matriculas_serie WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2005, ?, ?, 3, ?, 'Vila 1030', 'ZZ', 1)});
$censo->execute($A, 'Escola Conferência A', $MUN);
$censo->execute($B, 'Escola Conferência B', $MUN);
$censo->execute($C, 'Escola de Outra Rede', $OUT);

# as edições da conferência são as duas mais recentes da série: grava a
# escola de teste nelas (sem criar ano novo; base vazia → 2005 e 2004)
my ($ATU, $ANT) = $M->anos($dbh);
$ATU //= 2005;
$ANT //= $ATU - 1;

my $mat = sub ($inep, $ano, %c) {
  $dbh->do(q{INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf, qt_mat_inf_cre, qt_mat_inf_pre,
      qt_mat_fund, qt_mat_fund_ai, qt_mat_fund_af, qt_mat_eja, tp_dependencia, co_municipio)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 3, ?)}, {}, $ano, $inep,
    @c{qw(bas inf cre pre fund ai af eja)}, $inep eq $C ? $OUT : $MUN);
};
my $esc = sub ($inep, $ano, %c) {
  my %v = (in_agua_potavel => 1, in_energia_inexistente => 0, in_esgoto_inexistente => 0, in_banheiro => 1, in_cozinha => 1,
           in_alimentacao => 1, in_internet => 1, in_biblioteca => 1, qt_doc_bas => 20, qt_salas_utilizadas => 10,
           qt_desktop_aluno => 5, qt_comp_portatil_aluno => 5, tp_situacao_funcionamento => 1, %c);
  my @k = sort keys %v;
  $dbh->do('INSERT INTO clean.censo_escolas_serie (nu_ano_censo, co_entidade, ' . join(', ', @k) . ') VALUES (?, ?, '
    . join(', ', ('?') x @k) . ')', {}, $ano, $inep, @v{@k});
};
# A: a matrícula caiu 25% (200 → 150), a EJA zerou, a água potável sumiu (forte)
#    e a biblioteca sumiu (não essencial: "mudou", sem aviso)
$mat->($A, $ANT, bas => 200, inf => 40, cre => 0, pre => 40, fund => 140, ai => 140, af => 0, eja => 20);
$mat->($A, $ATU, bas => 150, inf => 30, cre => 0, pre => 30, fund => 120, ai => 120, af => 0, eja => 0);
$esc->($A, $ANT);
$esc->($A, $ATU, in_agua_potavel => 0, in_biblioteca => 0, in_energia_inexistente => 0, qt_doc_bas => 18);
# B: caiu 15% e 9 alunos (60 → 51): nem 20% nem 10 alunos; a energia apareceu
$mat->($B, $ANT, bas => 60, fund => 60, ai => 60);
$mat->($B, $ATU, bas => 51, fund => 51, ai => 51);
$esc->($B, $ANT, in_energia_inexistente => 1);
$esc->($B, $ATU);
# C: outra rede, energia sumiu
$mat->($C, $ANT, bas => 100, fund => 100, ai => 100);
$mat->($C, $ATU, bas => 100, fund => 100, ai => 100);
$esc->($C, $ANT);
$esc->($C, $ATU, in_energia_inexistente => 1);

subtest 'a data de referência: a última quarta-feira de maio' => sub {
  is $M->data_referencia(2026), '2026-05-27', '2026';
  is $M->data_referencia(2027), '2027-05-26', '2027';
  is $M->data_referencia(2022), '2022-05-25', '2022 (31 de maio numa terça)';
  is $M->proximo_censo('2026-05-27'), { ano => 2026, data_referencia => '2026-05-27' }, 'no próprio dia, ainda é o deste ano';
  is $M->proximo_censo('2026-12-21'), { ano => 2027, data_referencia => '2027-05-26' }, 'depois, o do ano seguinte';
};

subtest 'a escola com mudanças fortes' => sub {
  my $c = $M->escola($dbh, $A, anos => [ $ATU, $ANT ], hoje => '2026-12-21');
  is [ @$c{qw(atual anterior sem_dados situacao)} ], [ $ATU, $ANT, 0, 'em atividade' ], 'as edições';
  is $c->{escola}{nome}, 'Escola Conferência A', 'o nome';
  is [ map { $_->{tipo} } @{ $c->{avisos} } ], [qw(queda etapa infraestrutura)], 'três avisos, na ordem';
  like $c->{avisos}[0]{texto}, qr/^A matrícula total caiu de 200 para 150 \(−25%\), de $ANT para $ATU\.$/, 'a queda';
  like $c->{avisos}[1]{texto}, qr/^Educação de jovens e adultos \(EJA\): tinha 20 matrículas em $ANT e nenhuma em $ATU\.$/, 'a etapa que zerou';
  like $c->{avisos}[2]{texto}, qr/^Água potável: tinha em $ANT e não tem em $ATU\.$/, 'o item essencial que sumiu';
  my %inf = map { ($_->{chave} => $_) } @{ $c->{infraestrutura} };
  is [ @{ $inf{biblioteca} }{qw(mudou forte essencial)} ], [ 'sumiu', 0, 0 ], 'a biblioteca: mudou, sem aviso';
  is [ @{ $inf{energia} }{qw(anterior atual mudou)} ], [ 1, 1, undef ], 'a energia: a coluna "inexistente" lida ao contrário';
  my %m = map { ($_->{chave} => $_) } @{ $c->{matriculas} };
  ok !exists $m{qt_mat_inf_cre}, 'a etapa sem matrícula nos dois anos fica de fora';
  ok !exists $m{qt_mat_fund_af}, 'idem os anos finais';
  is [ @{ $m{qt_mat_bas} }{qw(anterior atual diferenca variacao_pct forte)} ], [ 200, 150, -50, -25, 1 ], 'o total';
  my %q = map { ($_->{chave} => $_) } @{ $c->{quantidades} };
  is [ @{ $q{docentes} }{qw(anterior atual diferenca)} ], [ 20, 18, -2 ], 'os docentes';
  is $q{computadores}{atual}, 10, 'os computadores somam desktop e portátil';
  ok !exists $q{turmas}, 'sem turmas nas duas edições, a linha fica de fora';
};

subtest 'a escola sem mudança forte' => sub {
  my $c = $M->escola($dbh, $B, anos => [ $ATU, $ANT ], hoje => '2026-12-21');
  is $c->{avisos}, [], 'nenhum aviso: 15% e 9 alunos';
  my ($e) = grep { $_->{chave} eq 'energia' } @{ $c->{infraestrutura} };
  is $e->{mudou}, 'apareceu', 'a energia apareceu';
};

subtest 'sem a edição atual' => sub {
  my $c = $M->escola($dbh, '60103009', anos => [ $ATU, $ANT ], hoje => '2026-12-21');
  is $c->{sem_dados}, 1, 'sem dados';
  is $c->{avisos}, [], 'sem aviso';
};

subtest 'a rede: só as escolas com mudança forte' => sub {
  my $r = $M->rede($dbh, [ { cod_inep => $B, nome => 'Escola Conferência B' }, { cod_inep => $A, nome => 'Escola Conferência A' } ],
    anos => [ $ATU, $ANT ], hoje => '2026-12-21');
  is [ @$r{qw(total_escolas escolas_com_dados)} ], [ 2, 2 ], 'as contagens';
  is [ map { $_->{cod_inep} } @{ $r->{escolas} } ], [ 0 + $A ], 'só a A';
  is scalar @{ $r->{escolas}[0]{avisos} }, 3, 'com os três avisos';
};

subtest 'o calendário: a data de referência do Censo' => sub {
  require EduMaps::Model::Calendario;
  my ($p) = EduMaps::Model::Calendario->periodo($dbh, '2027-05-01', '2027-06-30', '2027-05-10');
  my $c = EduMaps::Model::Calendario->escola($dbh, $A, $p);
  my ($i) = grep { $_->{tipo} eq 'censo' } @{ $c->{itens} };
  is [ @$i{qw(id data situacao link)} ], [ 'censo-2027', '2027-05-26', 'evento', '/gestor/censo' ], 'o item';
  like $i->{detalhe}, qr/portaria do INEP/, 'o prazo de envio não é inventado';
  is $c->{resumo}{prazos_no_mes}, 0, 'não conta como prazo';
};

# --- as rotas -------------------------------------------------------------
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Conferência', email => $EMAIL, senha => $SENHA })->status_is(200);
my $H = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->tx->res->json->{token} };

subtest 'a rota da escola' => sub {
  $t->get_ok("/api/gestor/$A/censo")->status_is(401);
  $t->get_ok("/api/gestor/$B/censo", $H)->status_is(403);
  $t->get_ok("/api/gestor/$A/censo", $H)->status_is(200)
    ->json_is('/escola/cod_inep' => 0 + $A)
    ->json_is('/regra/queda_pct' => 20)
    ->json_has('/proximo_censo/data_referencia');
  my $j = $t->tx->res->json;
  if ($j->{atual} == $ATU && ($j->{anterior} // 0) == $ANT) {
    is scalar @{ $j->{avisos} }, 3, 'os três avisos';
  }
};

my $pm = $t->app->model('Pesquisa');
my $cr = $pm->rede_conta_criar(undef, { nome => 'Rede Conferência', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($cr->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $cr->{conta}{id}, 3, $MUN);
my $HR = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->tx->res->json->{token} };

subtest 'a rota da rede' => sub {
  $t->get_ok('/api/rede/censo')->status_is(401);
  $t->get_ok('/api/rede/censo', $H)->status_is(403);
  $t->get_ok('/api/rede/censo', $HR)->status_is(200)->json_is('/total_escolas' => 2);
  my $j = $t->tx->res->json;
  ok !grep({ $_->{cod_inep} == $C } @{ $j->{escolas} }), 'nada de outra rede';
  if ($j->{atual} == $ATU && ($j->{anterior} // 0) == $ANT) {
    is [ map { $_->{cod_inep} } @{ $j->{escolas} } ], [ 0 + $A ], 'a escola com mudança forte';
  }
};

done_testing;
