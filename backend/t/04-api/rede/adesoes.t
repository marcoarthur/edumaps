# t/04-api/rede/adesoes.t
# #869 (épico #854): as janelas de adesão aos programas do PDDE. A rede informa
# para as suas escolas, o admin informa as nacionais; o aponte vai à escola
# compatível pelo semáforo da elegibilidade (#866), com o prazo no fim da
# janela, e some fora dela. Sem janela informada, nada é dito.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Assessor;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.adesao_janelas ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.adesao_janelas')});

my $MUN   = 9986901;
my $OUT   = 9986902;
my %E     = (rural => '60869001', urbana => '60869002', fora => '60869003');
my $REDE  = sprintf 'adesao.rede.%d@edumaps.test', $$;
my $ADMIN = sprintf 'adesao.admin.%d@edumaps.test', $$;
my $M     = 'EduMaps::Model::Assessor';
my $URL   = 'https://www.gov.br/mec/pt-br/assuntos/noticias/teste-869';

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.adesao_janelas WHERE co_municipio = ANY(?) OR aviso_url = ?', {}, [ $MUN, $OUT ], $URL);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $REDE, $ADMIN ]);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento,
   tp_ocupacao_predio_escolar, tp_localizacao, tp_localizacao_diferenciada, in_orgao_conselho_escolar)
  VALUES (2094, ?, ?, 3, ?, 'Vila 869', 'ZZ', 1, 1, ?, 0, 1)});
$censo->execute($E{rural}, 'Escola do Campo', $MUN, 2);
$censo->execute($E{urbana}, 'Escola Urbana', $MUN, 1);
$censo->execute($E{fora}, 'Escola de Fora', $OUT, 2);
$dbh->do(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_esp) VALUES (2094, ?, 100, 0)}, {}, $_)
  for values %E;

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Adesão', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $H = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->tx->res->json->{token} };

my $janela = { programa => 'equidade-agua-campo', inicio => '2094-03-01', fim => '2094-03-31', aviso_url => $URL };

subtest 'a rede informa a janela das suas escolas' => sub {
  $t->get_ok('/api/rede/adesoes')->status_is(401);
  $t->get_ok('/api/rede/adesoes', $H)->status_is(200)->json_is('/redes/0/co_municipio' => $MUN)
    ->json_has('/programas/0/nome');
  $t->post_ok('/api/rede/adesoes', $H, json => { %$janela, tp_dependencia => 3, co_municipio => $OUT })->status_is(403);
  $t->post_ok('/api/rede/adesoes', $H, json => { %$janela, programa => 'inventado', tp_dependencia => 3, co_municipio => $MUN })
    ->status_is(400)->json_is('/error' => 'Programa desconhecido.');
  $t->post_ok('/api/rede/adesoes', $H, json => { %$janela, fim => '2094-02-01', tp_dependencia => 3, co_municipio => $MUN })
    ->status_is(400)->json_like('/error' => qr/fim da janela/);
  $t->post_ok('/api/rede/adesoes', $H, json => { %$janela, aviso_url => 'http://inseguro', tp_dependencia => 3, co_municipio => $MUN })
    ->status_is(400)->json_like('/error' => qr/aviso oficial/);
  $t->post_ok('/api/rede/adesoes', $H, json => { %$janela, tp_dependencia => 3, co_municipio => $MUN })->status_is(201);
};
my ($jid) = $dbh->selectrow_array('SELECT id FROM clean.adesao_janelas WHERE co_municipio = ?', {}, $MUN);

subtest 'o aponte só para a escola compatível, dentro da janela' => sub {
  my $ap = sub ($inep, $hoje) { [ grep { $_->{sinal} eq 'adesao_aberta' } @{ $M->atualizar($dbh, $inep, hoje => $hoje)->{apontes} } ] };
  my $r = $ap->($E{rural}, '2094-03-10');
  is scalar @$r, 1, 'a escola do campo (o Água e Campo depende da adesão da rede)';
  like $r->[0]{frase}, qr/^A adesão a Água, Campo e Agroecologia está aberta até 31\/03\/2094 \(janela informada pela rede, com o aviso oficial\)\. Pelos critérios que o dado confere, a escola pode atender/, 'a frase';
  unlike $r->[0]{frase}, qr/tem direito|solicite/i, 'nunca promessa';
  is $r->[0]{prazo}, '2094-03-31', 'o prazo é o fim da janela';
  is $r->[0]{dados}{aviso_url}, $URL, 'o link do aviso oficial';
  like $r->[0]{sugestao}{acao}{descricao}, qr/^Conferir com a secretaria a adesão a Água, Campo e Agroecologia até 31\/03\/2094$/, 'a sugestão';
  is scalar @{ $ap->($E{urbana}, '2094-03-10') }, 0, 'a urbana não atende ao Água e Campo: nada';
  is scalar @{ $ap->($E{fora}, '2094-03-10') }, 0, 'a escola de outra rede: nada';
  is scalar @{ $ap->($E{rural}, '2094-04-01') }, 0, 'fora da janela, o aviso some';
  is $dbh->selectrow_array(q{SELECT situacao FROM clean.assessor_apontes WHERE cod_inep = ? AND sinal = 'adesao_aberta'}, {}, $E{rural}),
     'encerrado', '…e o aponte se encerra';
  is scalar @{ $ap->($E{rural}, '2094-02-28') }, 0, 'antes da janela também';
};

subtest 'o admin informa as nacionais' => sub {
  my $c2 = $pm->rede_conta_criar(undef, { nome => 'Admin Adesão', email => $ADMIN, cargo => 'Admin' });
  $pm->rede_convite_aceitar($c2->{convite}{token}, 'senha123');
  $dbh->do(q{UPDATE clean.gestores SET access_role = 'admin' WHERE email = ?}, {}, $ADMIN);
  my $A = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $ADMIN, senha => 'senha123' })->tx->res->json->{token} };
  $t->post_ok('/api/admin/adesoes', $H, json => { %$janela, programa => 'diversidades-campo' })->status_is(403);
  $t->post_ok('/api/admin/adesoes', $A, json => { %$janela, programa => 'diversidades-campo', inicio => '2094-05-01', fim => '2094-05-20' })
    ->status_is(201)->json_is('/janelas/0/escopo' => 'nacional');
  my $r = [ grep { $_->{sinal} eq 'adesao_aberta' } @{ $M->atualizar($dbh, $E{fora}, hoje => '2094-05-02')->{apontes} } ];
  is scalar @$r, 1, 'a nacional vale para a escola de qualquer rede';
  like $r->[0]{frase}, qr/janela informada pela administração do EduMaps/, '…dizendo quem informou';
  $t->get_ok('/api/rede/adesoes', $H)->status_is(200);
  my ($nid) = $dbh->selectrow_array('SELECT id FROM clean.adesao_janelas WHERE tp_dependencia IS NULL AND aviso_url = ?', {}, $URL);
  $t->delete_ok("/api/rede/adesoes/$nid", $H)->status_is(404, 'a rede não remove a nacional');
  $t->delete_ok("/api/admin/adesoes/$nid", $A)->status_is(200);
};

subtest 'a rede remove a sua' => sub {
  $t->delete_ok("/api/rede/adesoes/$jid", $H)->status_is(200);
  is $dbh->selectrow_array('SELECT count(*) FROM clean.adesao_janelas WHERE co_municipio = ?', {}, $MUN), 0, 'removida';
};

done_testing;
