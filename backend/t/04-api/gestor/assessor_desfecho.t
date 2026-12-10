# t/04-api/gestor/assessor_desfecho.t
# #856 (épico #854): o desfecho dos apontes do assessor e o resumo diário.
#   * dispensar exige o motivo; não volta com o mesmo dado; volta com dado novo;
#   * virar ação (a origem na auditoria do plano, a fonte sugerida) e virar
#     necessidade; 409 no segundo desfecho; 403/404 fora da escola;
#   * o resumo das 07:00 leva o aponte novo uma vez só (AS-04);
#   * o relatório da prestação de contas não cita o aponte (AS-08).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use ConfigSnapshot;
use EduMaps::Model::Assessor;
use EduMaps::Model::PddePrestacao;
use EduMaps::Task::PlanosAlertas;
use Mojo::JSON qw(to_json);
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.assessor_apontes.desfecho ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM information_schema.columns WHERE table_schema = 'clean' AND table_name = 'assessor_apontes' AND column_name = 'desfecho'});
ConfigSnapshot::guardar($dbh, q{%});    # config restaurada no fim

my @enviados;
$t->app->helper(canais_smtp => sub {
  sub ($cfg, $to, $from, $envelope) { push @enviados, { to => $to, envelope => $envelope }; { ok => 1 } };
});

my $A     = '60856001';
my $B     = '60856002';
my $ANO   = 2086;
my $EMAIL = sprintf 'assessor.desfecho.%d@edumaps.test', $$;
my $EB    = sprintf 'assessor.desfecho.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $BASE  = 'https://edumaps.teste.example';
my $M     = 'EduMaps::Model::Assessor';
my $model = $t->app->model('Gestor');

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do(q{DELETE FROM clean.canal_mensagens WHERE canal = 'email' AND destinatario = ANY(?)}, {}, [ $EMAIL, $EB ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2025, ?, 'Escola Desfecho', 3, 9985601, 'Vila Desfecho', 'ZZ', 1), (2025, ?, 'Outra Desfecho', 3, 9985601, 'Vila Desfecho', 'ZZ', 1)}, {}, $A, $B);
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_capital, pago_total, data_pagamento, pc_texto)
           VALUES (?, ?, 'ZZ', 'PDDE / PDDE Basico - 1 Parcela', 'TESTE', 600, 400, 1000, '2086-04-02',
                   'UEx: Há pendência de prestação de contas | EEx/EM: Não foi identificada pendência')}, {}, $ANO, $A);
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_total) VALUES (?, ?, 'ZZ', 'PDDE / PDDE Basico', 'TESTE', 500)}, {}, $ANO, $B);

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Desfecho', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $auth  = $login->($A, $EMAIL);
my $authB = $login->($B, $EB);
my $gid = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

# o plano vigente com os alertas ligados (o resumo vai a este gestor), sem ação
my $plano = $model->plano_criar($A, $gid, { tipo => 'acao', titulo => 'Plano 2086', situacao => 'vigente', alertas_ativos => 1 });

my $HOJE = '2086-06-01';
my $aponte = sub ($sinal) {
  my ($a) = grep { $_->{sinal} eq $sinal } @{ $M->abertos($dbh, $A) };
  return $a;
};
sub roda { EduMaps::Task::PlanosAlertas::enviar_resumos($t->app, hoje => $_[0]) }
my $cfgm = $t->app->model('AppConfig');
$cfgm->config_put('canais.email.enabled',         'true',                       'teste');
$cfgm->config_put('canais.email.smtp_host',       'smtp.teste.example',         'teste');
$cfgm->config_put('canais.email.from',            'nao-responda@teste.example', 'teste');
$cfgm->config_put('canais.email.public_base_url', $BASE,                        'teste');

subtest 'o resumo leva os apontes novos uma vez só (AS-04)' => sub {
  my $out = $M->atualizar($dbh, $A, hoje => $HOJE);
  is [ sort map { $_->{sinal} } @{ $out->{apontes} } ], [qw(pdde_sem_registro pendencia_fnde)], 'os dois apontes';
  ok( (grep { $_->{sugestao}{acao}{descricao} && $_->{fonte} } @{ $out->{apontes} }) == 2, 'cada um com a sugestão e a fonte');

  roda($HOJE);
  my @meus = grep { $_->{to} eq $EMAIL } @enviados;
  is scalar @meus, 1, 'um e-mail';
  like $meus[0]{envelope}, qr/O que merece atenção/, 'a seção do assessor';
  like $meus[0]{envelope}, qr/recebeu R\$ 1\.000,00 do PDDE em 2086/, 'o aponte do dinheiro';
  like $meus[0]{envelope}, qr/Há pendência da escola \(UEx\)/, 'o aponte da pendência';
  like $meus[0]{envelope}, qr{\Q$BASE\E/gestor/painel\?inep=$A}, 'o link do painel';
  like $meus[0]{envelope}, qr/apontes novos do assessor/, 'no assunto';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.assessor_apontes WHERE cod_inep = ? AND notificado_em IS NOT NULL}, {}, $A), 2, 'marcados como enviados';

  roda('2086-06-02');
  is scalar(grep { $_->{to} eq $EMAIL } @enviados), 1, 'dia seguinte, os mesmos apontes: não repete';
};

subtest 'dispensar: o motivo, não volta com o mesmo dado, volta com dado novo' => sub {
  my $a = $aponte->('pdde_sem_registro');
  $t->put_ok("/api/gestor/$A/assessor/apontes/$a->{id}/desfecho", $auth, json => { motivo => '  ' })->status_is(400)->json_like('/error', qr/motivo/);
  $t->put_ok("/api/gestor/$A/assessor/apontes/$a->{id}/desfecho", $auth, json => { motivo => 'Gasto registrado no caderno da APM' })
    ->status_is(200)->json_is('/desfecho', 'dispensado');
  $t->put_ok("/api/gestor/$A/assessor/apontes/$a->{id}/desfecho", $auth, json => { motivo => 'de novo' })->status_is(409);

  $M->atualizar($dbh, $A, hoje => $HOJE);
  ok !$aponte->('pdde_sem_registro'), 'mesmo dado: não volta';
  my $r = $dbh->selectrow_hashref(q{SELECT desfecho, motivo, gestor_id FROM clean.assessor_apontes WHERE id = ?}, {}, $a->{id});
  is [ @$r{qw(desfecho motivo gestor_id)} ], [ 'dispensado', 'Gasto registrado no caderno da APM', $gid ], 'o desfecho, o motivo e quem';

  # repasse novo no mesmo ano: o dado mudou, o aponte volta (e é novidade)
  $dbh->do(q{UPDATE clean.pdde_fnde_repasse SET pago_total = 1800, pago_custeio = 1400 WHERE codigo_inep = ?}, {}, $A);
  $M->atualizar($dbh, $A, hoje => $HOJE);
  my $de_novo = $aponte->('pdde_sem_registro');
  ok $de_novo, 'dado novo: volta';
  is $de_novo->{id}, $a->{id}, '…o mesmo aponte, reaberto';
  like $de_novo->{frase}, qr/R\$ 1\.800,00/, 'com o valor novo';
  ok !$de_novo->{notificado}, '…e é novidade para o resumo';
  roda('2086-06-03');
  my @meus = grep { $_->{to} eq $EMAIL } @enviados;
  is scalar @meus, 2, 'o resumo sai de novo';
  like $meus[-1]{envelope}, qr/R\$ 1\.800,00/, 'com o aponte reaberto';
  unlike $meus[-1]{envelope}, qr/Há pendência/, 'sem repetir a pendência já enviada';
};

subtest 'fora da escola' => sub {
  my $a = $aponte->('pendencia_fnde');
  $t->put_ok("/api/gestor/$B/assessor/apontes/$a->{id}/desfecho", $auth, json => { motivo => 'x' })->status_is(403);
  $t->put_ok("/api/gestor/$B/assessor/apontes/$a->{id}/desfecho", $authB, json => { motivo => 'x' })->status_is(404);
  $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/acao", json => { plano_id => $plano->{id} })->status_is(401);
};

subtest 'virar necessidade' => sub {
  my $a = $aponte->('pendencia_fnde');
  $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/necessidade", $auth, json => { descricao => 'Organizar os comprovantes do PDDE de 2086', categoria => 'desejavel' })
    ->status_is(201)->json_is('/desfecho', 'virou_necessidade')->json_is('/necessidade/categoria', 'desejavel');
  my $n = $dbh->selectrow_hashref(q{SELECT n.origem, n.descricao FROM clean.manutencao_necessidades n JOIN clean.assessor_apontes a ON a.necessidade_id = n.id WHERE a.id = ?}, {}, $a->{id});
  is [ @$n{qw(origem descricao)} ], [ 'gestor', 'Organizar os comprovantes do PDDE de 2086' ], 'a necessidade do gestor, ligada ao aponte';
  $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/necessidade", $auth, json => {})->status_is(409);
};

subtest 'virar ação: a fonte sugerida e a origem no histórico; fora da prestação (AS-08)' => sub {
  my $a = $aponte->('pdde_sem_registro');
  $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/acao", $auth, json => { descricao => 'x' })->status_is(400)->json_like('/error', qr/plano/);
  my $r = $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/acao", $auth,
      json => { plano_id => $plano->{id}, descricao => 'Comprar material pedagógico com o PDDE', prazo => '2086-05-10', natureza => 'custeio' })
    ->status_is(201)->json_is('/desfecho', 'virou_acao')->tx->res->json;
  my $acao = $dbh->selectrow_hashref(q{SELECT a.fonte_recurso, a.natureza, o.titulo FROM clean.planos_acoes a JOIN clean.planos_objetivos o ON o.id = a.objetivo_id WHERE a.id = ?}, {}, $r->{acao}{id});
  is [ @$acao{qw(fonte_recurso natureza titulo)} ], [ 'pdde', 'custeio', 'O que o assessor apontou' ], 'a fonte da sugestão, a natureza e o objetivo';
  my ($cri) = grep { $_->{entidade} eq 'acao' && $_->{entidade_id} == $r->{acao}{id} && $_->{acao} eq 'criado' } @{ $model->plano_auditoria($A, $plano->{id}) };
  is $cri->{detalhes}{origem}, { assessor_aponte => $a->{id}, sinal => 'pdde_sem_registro', versao => $EduMaps::Model::Assessor::Versao::VERSAO }, 'a origem no histórico da ação';
  $t->post_ok("/api/gestor/$A/assessor/apontes/$a->{id}/acao", $auth, json => { plano_id => $plano->{id} })->status_is(409);

  # a ação conta na prestação de contas de 2086, sem o aponte como fundamento
  my $rel = EduMaps::Model::PddePrestacao->relatorio($dbh, $A, $ANO);
  ok( (grep { $_->{descricao} eq 'Comprar material pedagógico com o PDDE' } @{ $rel->{acoes} }), 'a ação está no relatório');
  unlike to_json($rel), qr/assessor|aponte|O que o assessor/i, 'o relatório não cita o aponte';
  $t->get_ok("/api/gestor/$A/pdde/prestacao/relatorio?ano=$ANO", $auth)->status_is(200)->content_unlike(qr/assessor|aponte/i);
};

done_testing;
