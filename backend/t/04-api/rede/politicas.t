# t/04-api/rede/politicas.t
# #894 (AE-02, épico #854): a que políticas nacionais a rede deveria aderir e
# quantas escolas isso abre para os programas do PDDE; a adesão que a rede
# informa, e o efeito dela na elegibilidade e no aponte de cada escola.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Assessor;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.rede_politicas_adesao ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.rede_politicas_adesao') IS NOT NULL});

my $MUN  = 9989401;
my $OUT  = 9989402;
my %E    = (A => '60894001', B => '60894002', C => '60894003');
my $REDE = sprintf 'politicas.rede.%d@edumaps.test', $$;
# O "hoje" do modelo é o de São Paulo; o relógio do CI é UTC (das 21h à 0h
# os dois dias diferem). Pergunta ao banco, no mesmo fuso.
my ($HOJE) = $dbh->selectrow_array(q{SELECT to_char(now() AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD')});

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.rede_politicas_adesao WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
};
$limpar->();
END { $limpar->() if $dbh }

# A e B na rede; C de fora. Todas ativas, em prédio próprio, urbanas, com
# conselho, UEx e matrícula da educação especial: o Educação Especial do PDDE
# Equidade só depende da adesão da rede à PNEEI.
my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento,
   tp_ocupacao_predio_escolar, tp_localizacao, tp_localizacao_diferenciada, in_orgao_conselho_escolar)
  VALUES (2094, ?, ?, 3, ?, 'Vila Políticas', 'ZZ', 1, 1, 1, 0, 1)});
my $mat = $dbh->prepare(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_esp, qt_mat_eja) VALUES (2094, ?, 200, 5, 0)});
my $rep = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, cnpj_uex, pago_custeio, pago_total)
  VALUES (2094, ?, 'ZZ', 'PDDE / PDDE Basico', 'TESTE', '12345678000199', 100, 100)});
for my $k (sort keys %E) {
  $censo->execute($E{$k}, "$k Escola", $k eq 'C' ? $OUT : $MUN);
  $mat->execute($E{$k});
  $rep->execute($E{$k});
}

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Políticas', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok('/api/rede/politicas')->status_is(401);
$t->put_ok('/api/rede/politicas', json => {})->status_is(401);

my $r = $t->get_ok('/api/rede/politicas', $H)->status_is(200)->tx->res->json;
my $rede = $r->{redes}[0];
my %P = map { ($_->{id} => $_) } @{ $rede->{politicas} };
my %G = map { ($_->{id} => $_) } @{ $rede->{programas} };

subtest 'os quadros, sem adesão informada' => sub {
  like $r->{versao}, qr/^elegibilidade-v\d+$/, 'a versão dos critérios';
  like $r->{aviso}, qr/a rede informa.*não garante o recurso/, 'o aviso';
  is scalar @{ $r->{redes} }, 1, 'um bloco por vínculo';
  is [ @$rede{qw(co_municipio n_escolas)} ], [ $MUN, 2 ], 'só as escolas do vínculo (A e B)';
  is $P{pneei}{escolas}, 2, 'a PNEEI decide programas em 2 escolas';
  ok( (grep { $_->{id} eq 'diversidades-educacao-especial' && $_->{escolas} == 2 } @{ $P{pneei}{programas} }), '…entre eles o Educação Especial' );
  is $P{pneei}{adesao}, undef, '…sem adesão informada';
  is $rede->{politicas}[0]{escolas} >= $rede->{politicas}[-1]{escolas} ? 1 : 0, 1, 'as de mais escolas primeiro';
  is [ @{ $G{'diversidades-educacao-especial'} }{qw(depende_rede atende nao_atende)} ], [ 2, 0, 0 ], 'o programa: 2 dependem só da rede';
};

subtest 'informar a adesão' => sub {
  my $body = { tp_dependencia => 3, co_municipio => $MUN, politica => 'pneei', aderiu => Mojo::JSON::true, data_adesao => '2026-03-10' };
  $t->put_ok('/api/rede/politicas', $H, json => { %$body, politica => 'inventada' })->status_is(400)->json_like('/error', qr/Política desconhecida/);
  $t->put_ok('/api/rede/politicas', $H, json => { %$body, co_municipio => $OUT })->status_is(403);
  $t->put_ok('/api/rede/politicas', $H, json => { %$body, data_adesao => '2999-01-01' })->status_is(400)->json_like('/error', qr/futuro/);
  $t->put_ok('/api/rede/politicas', $H, json => { %$body, aderiu => Mojo::JSON::false })->status_is(400)->json_like('/error', qr/só vale para "aderiu"/);
  $t->put_ok('/api/rede/politicas', $H, json => $body)->status_is(200)
    ->json_is('/adesao/aderiu', Mojo::JSON::true)->json_is('/adesao/data_adesao', '2026-03-10')->json_is('/adesao/informado_em', $HOJE);

  my $r2 = $t->get_ok('/api/rede/politicas', $H)->status_is(200)->tx->res->json->{redes}[0];
  my %P2 = map { ($_->{id} => $_) } @{ $r2->{politicas} };
  my %G2 = map { ($_->{id} => $_) } @{ $r2->{programas} };
  is $P2{pneei}{adesao}{aderiu}, Mojo::JSON::true, 'a adesão no quadro';
  is $P2{pneei}{escolas}, 2, '…o quadro por política continua dizendo em quantas escolas ela decide';
  is [ @{ $G2{'diversidades-educacao-especial'} }{qw(atende depende_rede)} ], [ 2, 0 ], 'o programa passa a "atende" nas 2';

  # o aponte da escola muda: com o programa atendido, o aponte vai ao cartão
  my $a = EduMaps::Model::Assessor->atualizar($dbh, $E{A});
  my ($pe) = grep { $_->{sinal} eq 'programa_elegivel' } @{ $a->{apontes} };
  like $pe->{frase}, qr/atende aos critérios de [^.]*Educação Especial/, 'o aponte da escola: atende';
  is $pe->{cartao}, 1, '…e vai ao cartão';

  $t->put_ok('/api/rede/politicas', $H, json => { %$body, aderiu => undef, data_adesao => undef })->status_is(200)->json_is('/adesao', undef);
  is $dbh->selectrow_array('SELECT count(*) FROM clean.rede_politicas_adesao WHERE co_municipio = ?', {}, $MUN), 0, 'apagar volta a "não informado"';
  $a = EduMaps::Model::Assessor->atualizar($dbh, $E{A});
  ($pe) = grep { $_->{sinal} eq 'programa_elegivel' } @{ $a->{apontes} };
  is $pe->{cartao}, 0, 'sem a adesão, o aponte só "depende": fora do cartão';
  like $pe->{frase}, qr/Pergunte à secretaria se a rede aderiu a: [^.]*PNEEI/, '…e diz o que perguntar';
};

done_testing;
