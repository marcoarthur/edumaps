# t/04-api/rede/diretrizes.t
# #842 (épico #837, DN-07): na visão da rede, as ações PDDE das escolas com
# vedação apontada ou sem base encontrada, por escola e por programa. O escopo
# é o que a rede já lê (as escolas do vínculo; planos não arquivados, ações não
# canceladas, no exercício); o prazo da prestação da rede; o CSV.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::JSON qw(to_json);

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.diretrizes_consultas')");
skip_all('clean.diretrizes_consultas ausente (migration nao aplicada)') unless $has;

my $MUN  = 9984201;
my $OUT  = 9984202;
my $ANO  = 2098;
my %E    = (A => '60842001', B => '60842002', C => '60842003');
my $REDE = sprintf 'diretrizes.rede.%d@edumaps.test', $$;
my $BAS  = 'PDDE / PDDE Basico - 1 Parcela';
my $QUA  = 'PDDE QUALIDADE / Escola e Comunidade 2098';

my $limpar = sub {
  my @i = values %E;
  $dbh->do('DELETE FROM clean.diretrizes_consultas WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, \@i);
  $dbh->do('DELETE FROM clean.rede_pdde_prazos WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, \@i);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
};
$limpar->();
END { $limpar->() if $has }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2025, ?, ?, 3, ?, 'Vila Normas', 'ZZ', 1)});
$censo->execute($E{A}, 'A Escola', $MUN);
$censo->execute($E{B}, 'B Escola', $MUN);
$censo->execute($E{C}, 'C de fora', $OUT);
$dbh->do(q{INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_prestacao) VALUES (3, ?, ?, ?)},
  {}, $MUN, $ANO, "$ANO-03-31");

my $plano = sub ($inep, $arquivado = 0) {
  my ($p) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, arquivado_em) VALUES (?, 'acao', 'Plano', ?) RETURNING id},
    {}, $inep, $arquivado ? '2098-01-01' : undef);
  my ($o) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'PDDE', 1) RETURNING id}, {}, $p);
  return [ $p, $o ];
};
my $acao = sub ($po, $desc, %o) {
  my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, fonte_recurso, prazo, situacao)
    VALUES (?, ?, 'pdde', ?, ?) RETURNING id}, {}, $po->[1], $desc, $o{prazo} // "$ANO-06-01", $o{situacao} // 'nao_iniciada');
  return $id;
};
my $consulta = sub ($inep, $aid, $desc, $dest, $estado, %o) {
  my $res = { citados => $o{citados} // [], ($o{sem_norma} ? (motivo => 'sem_norma') : ()) };
  $dbh->do(q{INSERT INTO clean.diretrizes_consultas (cod_inep, acao_texto, destinacao, exercicio, situacao, versao, estado, resultado,
             acao_id, decisao, motivo, decidido_em, respondido_em)
             VALUES (?, ?, ?, ?, 'pronta', 'diretrizes-v2', ?, ?::jsonb, ?, ?, ?, CASE WHEN ?::text IS NULL THEN NULL ELSE now() END, now())},
    {}, $inep, $desc, $dest, $ANO, $estado, to_json($res), $aid, $o{decisao}, $o{motivo}, $o{decisao});
};
my $VED = [ { norma => 'Resolução CD/FNDE nº 15/2021', norma_id => 'nao-existe', dispositivo => 'Art. 4º, § 2º, II',
              texto => 'É vedada… gastos com pessoal', url_oficial => 'https://www.gov.br/fnde/r15.pdf' } ];

my $pa = $plano->($E{A});
my %A;
$A{seguida} = $acao->($pa, 'Pagar o vigia');
$consulta->($E{A}, $A{seguida}, 'Pagar o vigia', $BAS, 'ha_vedacao', citados => $VED, decisao => 'seguir_apesar', motivo => 'Verba própria');
$A{sem_decisao} = $acao->($pa, 'Pagar a oficineira');
$consulta->($E{A}, $A{sem_decisao}, 'Pagar a oficineira', $QUA, 'ha_vedacao', citados => $VED);
$A{sem_norma} = $acao->($pa, 'Reforma da quadra');
$consulta->($E{A}, $A{sem_norma}, 'Reforma da quadra', $BAS, 'nao_encontrei', sem_norma => 1);
$A{nao_consultada} = $acao->($pa, 'Compra de livros');
$A{com_base} = $acao->($pa, 'Compra de papel');
$consulta->($E{A}, $A{com_base}, 'Compra de papel', $BAS, 'ha_base', decisao => 'confirmada');
my $cancelada = $acao->($pa, 'Cancelada', situacao => 'cancelada');
$consulta->($E{A}, $cancelada, 'Cancelada', $BAS, 'ha_vedacao', citados => $VED);
my $outro_ano = $acao->($pa, 'Do outro ano', prazo => '2097-06-01');
$consulta->($E{A}, $outro_ano, 'Do outro ano', $BAS, 'ha_vedacao', citados => $VED);
my $parq = $plano->($E{A}, 1);
my $arquivada = $acao->($parq, 'No plano arquivado');
$consulta->($E{A}, $arquivada, 'No plano arquivado', $BAS, 'ha_vedacao', citados => $VED);

my $pb = $plano->($E{B});
my $b1 = $acao->($pb, 'Doação de cobertores');
$consulta->($E{B}, $b1, 'Doação de cobertores', $BAS, 'nao_encontrei');

my $pc = $plano->($E{C});
my $c1 = $acao->($pc, 'Fora da rede');
$consulta->($E{C}, $c1, 'Fora da rede', $BAS, 'ha_vedacao', citados => $VED);

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Normas', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

$t->get_ok("/api/rede/diretrizes?ano=$ANO")->status_is(401);
$t->get_ok('/api/rede/diretrizes?ano=20x8', $H)->status_is(400);
my $r = $t->get_ok("/api/rede/diretrizes?ano=$ANO", $H)->status_is(200)->tx->res->json;
my %L = map { ("$_->{cod_inep}|$_->{programa}" => $_) } @{ $r->{linhas} };

subtest 'o escopo: só a rede, sem arquivado, cancelada ou outro ano' => sub {
  ok !grep({ $_->{cod_inep} == $E{C} } @{ $r->{linhas} }), 'a escola de fora do vínculo não aparece';
  ok !grep({ $_->{acao} =~ /Cancelada|outro ano|arquivado|Fora da rede/ } @{ $r->{acoes} }), 'nem as ações fora do escopo';
  is $r->{totais}{acoes}, 6, 'as 6 ações PDDE do exercício (5 de A, 1 de B)';
  is $r->{prazo_prestacao}, "$ANO-03-31", 'o prazo da prestação definido pela rede';
  like $r->{aviso}, qr/^Trechos indicados por um método automático \(diretrizes-v\d+\)\. Não é parecer: a decisão e o motivo são da escola\.$/;
};

subtest 'a contagem por escola e programa' => sub {
  my $ab = $L{"$E{A}|PDDE Básico"};
  is [ @{$ab}{qw(acoes vedacao_seguida vedacao_sem_decisao sem_base nao_consultada)} ], [ 3, 1, 0, 1, 0 ],
    'A, PDDE Básico: vigia (seguiu), quadra (sem norma), papel (com base)';
  my $aq = $L{"$E{A}|PDDE Qualidade"};
  is [ @{$aq}{qw(acoes vedacao_sem_decisao)} ], [ 1, 1 ], 'A, PDDE Qualidade: a oficineira, sem decisão';
  is $L{"$E{A}|Sem programa"}{nao_consultada}, 1, 'A: a não consultada fica sem programa';
  is $L{"$E{A}|Sem programa"}{alerta}, Mojo::JSON::false, 'e não é alerta';
  is $L{"$E{B}|PDDE Básico"}{sem_base}, 1, 'B: sem base encontrada';
  is $r->{totais}{vedacao_seguida} + $r->{totais}{vedacao_sem_decisao} + $r->{totais}{sem_base}, 4, 'quatro sinalizadas';
};

subtest 'as ações sinalizadas, com o link' => sub {
  my %S = map { ($_->{acao_id} => $_) } @{ $r->{acoes} };
  is scalar(keys %S), 4, 'só as sinalizadas (nem a com base, nem a não consultada)';
  is $S{ $A{seguida} }{motivo}, 'Verba própria', 'o motivo da escola';
  is $S{ $A{seguida} }{trecho}{dispositivo}, 'Art. 4º, § 2º, II', 'o trecho principal';
  is $S{ $A{seguida} }{plano_id}, $pa->[0], 'o plano, para o link do relatório';
  is $S{ $A{sem_norma} }{sem_norma}, Mojo::JSON::true, 'sem norma vigente';
};

subtest 'o CSV' => sub {
  my $csv = Mojo::Util::decode('UTF-8', $t->get_ok("/api/rede/diretrizes.csv?ano=$ANO", $H)->status_is(200)
    ->header_like('Content-Disposition' => qr/normas-pdde-rede-2098\.csv/)->tx->res->body);
  like $csv, qr/Escola;INEP;Programa;Ação;Situação;Decisão;Motivo;Norma;Dispositivo;"Link oficial";"Versão do método";"Consulta em"/;
  like $csv, qr/"A Escola";60842001;"PDDE Básico";"Pagar o vigia";"vedação apontada, seguiu apesar";"seguiu apesar";"Verba própria";"Resolução CD\/FNDE nº 15\/2021";"Art. 4º, § 2º, II";https:\/\/www.gov.br\/fnde\/r15.pdf;diretrizes-v2;\d{4}-\d\d-\d\d/;
  like $csv, qr/"Reforma da quadra";"sem base encontrada \(sem norma vigente para a destinação\)"/;
  unlike $csv, qr/Fora da rede|Compra de papel|Compra de livros/, 'só as sinalizadas da rede';
};

done_testing;
