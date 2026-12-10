# t/04-api/gestor/diretrizes_prestacao.t
# #841 (épico #837): as normas indicadas no relatório da prestação de contas
# do PDDE. Por ação: o estado apontado, os trechos com a procedência (DN-10),
# a decisão do gestor com o motivo e a ata (DN-09), "sem norma" e "não
# consultada"; a consulta antiga completada com o acervo atual; o CSV.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Digest::SHA qw(sha256_hex);
use Mojo::JSON qw(to_json);
use EduMaps::Model::Diretrizes::Consulta;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.diretrizes_consultas')");
skip_all('clean.diretrizes_consultas ausente (migration nao aplicada)') unless $has;

my $INEP  = '60841001';
my $EX    = 2086;   # um exercício só deste arquivo: as normas gerais dele não vazam para t/05-tasks/normas_busca.t com -j4
my $DEST  = 'TESTE841 / PDDE Basico - 1 Parcela';
my $EMAIL = sprintf 'diretrizes.prest.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $C     = 'EduMaps::Model::Diretrizes::Consulta';

my $limpar = sub {
  $dbh->do('DELETE FROM clean.diretrizes_consultas WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', {}, $INEP);
  $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste841-%'});
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = 2025', {}, $INEP);
};
$limpar->();
END { return unless $has; $limpar->(); $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL) }

$dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade) VALUES (2025, ?, ?)', {}, $INEP, "Escola $INEP");
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_total) VALUES (?, ?, 'ZZ', ?, 'PDDE', 1000)},
  {}, $EX, $INEP, $DEST);
my $norma = sub ($id, $num, $sit) {
  $dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate,
             n_trechos, manifesto_versao, situacao, lida_em, arquivo_sha256)
             VALUES (?, 'Resolução CD/FNDE', ?, 2086, '2086-01-15', 'FNDE', 'teste', ?, true, 2086, 2086, 2, 'teste', ?,
                     '2086-02-01 10:00-03', 'abc123')}, {}, $id, $num, "https://www.gov.br/fnde/$id.pdf", $sit);
};
$norma->('teste841-geral', 96, 'vigente');
$norma->('teste841-rev', 97, 'revogada');
my $o = 0;
$dbh->do(q{INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, base) VALUES ('teste841-geral', ?, ?, ?, ?, ?, ?)}, {}, ++$o, @$_)
  for [ 'Art. 4º, III', 'Art. 4º', 'Os recursos destinam-se … III - na aquisição de material de consumo;', 0, 1 ],
      [ 'Art. 4º, § 2º, II', 'Art. 4º', '§ 2º. É vedada a aplicação dos recursos em: … II - gastos com pessoal;', 1, 0 ];

package Fake {
  sub new ($c) { bless {}, $c }
  sub run_normas_embed ($s, $textos, $opts = {}) { return { modelo => 'bge-m3', vetores => [ [ (0.1) x 1024 ] ] } }
  sub run_normas_classificar ($s, $args) {
    my $veda = $args->{acao} =~ /vigia/i;
    my ($cit) = grep { ($_->{vedacao} ? 1 : 0) == ($veda ? 1 : 0) } @{ $args->{candidatos} };
    return { estado => $veda ? 'ha_vedacao' : 'ha_base', citados => [ $cit->{id} ], justificativa => 'ok',
             estado_modelo => $veda ? 'ha_vedacao' : 'ha_base', llm => { provider => 'mock' } };
  }
}
package main;
my $deps = { dbh => $dbh, analytics => Fake->new, config => {}, permite_remoto => 0 };

$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $INEP, nome => 'Gestor Prestação', email => $EMAIL, senha => $SENHA })->status_is(200);
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $auth = { Authorization => "Bearer $token" };
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
my $dz = "/api/gestor/$INEP/diretrizes";

my $plano = $t->post_ok("/api/gestor/$INEP/planos", $auth, json => { tipo => 'acao', titulo => 'Plano 841' })->status_is(201)->tx->res->json->{id};
my $obj = $t->post_ok("/api/gestor/$INEP/planos/$plano/objetivos", $auth, json => { titulo => 'PDDE' })->status_is(201)->tx->res->json->{id};
my %A = map {
  ($_->[0] => $t->post_ok("/api/gestor/$INEP/planos/$plano/acoes", $auth, json => {
    objetivo_id => $obj, descricao => $_->[1], fonte_recurso => 'pdde', prazo => "$EX-06-01" })->status_is(201)->tx->res->json->{id})
} [ papel => 'Compra de papel e material de consumo' ], [ vigia => 'Pagar o vigia noturno' ],
  [ sem_norma => 'Reforma da quadra' ], [ nada => 'Compra de livros' ], [ antiga => 'Compra de giz' ];

my $consultar = sub ($acao) {
  my $id = $t->post_ok("$dz/consultas", $auth, json => { acao => $acao, destinacao => $DEST, exercicio => $EX })->status_is(202)->tx->res->json->{id};
  $C->processar($deps, $id);
  $id;
};
# 1. confirmada
my $c1 = $consultar->('Compra de papel e material de consumo');
$t->put_ok("$dz/consultas/$c1/decisao", $auth, json => { decisao => 'confirmada', acao_id => $A{papel} })->status_is(200);
# 2. seguiu apesar, com a ata
my ($rid) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status)
  VALUES (?, ?, 'Conselho escolar', '2086-03-10 15:00-03', 'realizada') RETURNING id}, {}, $INEP, $gid);
my $c2 = $consultar->('Pagar o vigia noturno');
$t->put_ok("$dz/consultas/$c2/decisao", $auth, json => { decisao => 'seguir_apesar', motivo => 'O conselho aprovou com verba própria.',
  acao_id => $A{vigia}, reuniao_id => $rid })->status_is(200);
# 3. sem norma vigente para a destinação
$dbh->do(q{INSERT INTO clean.diretrizes_consultas (cod_inep, gestor_id, acao_texto, destinacao, exercicio, situacao, versao, estado, resultado, acao_id, respondido_em)
           VALUES (?, ?, 'Reforma da quadra', ?, ?, 'pronta', 'diretrizes-v2', 'nao_encontrei', ?::jsonb, ?, now())},
  {}, $INEP, $gid, $DEST, $EX, to_json({ motivo => 'sem_norma', citados => [] }), $A{sem_norma});
# 5. consulta antiga: o trecho sem a procedência gravada, de uma norma hoje revogada
my $TXT = 'Os recursos podem ser usados em material escolar.';
$dbh->do(q{INSERT INTO clean.diretrizes_consultas (cod_inep, gestor_id, acao_texto, destinacao, exercicio, situacao, versao, estado, resultado, acao_id, respondido_em)
           VALUES (?, ?, 'Compra de giz', ?, ?, 'pronta', 'diretrizes-v2', 'ha_base', ?::jsonb, ?, now())},
  {}, $INEP, $gid, $DEST, $EX, to_json({ citados => [ { norma => 'Resolução CD/FNDE nº 97/2086', norma_id => 'teste841-rev',
    dispositivo => 'Art. 2º', texto => $TXT, vedacao => 0, base => 1, url_oficial => 'https://www.gov.br/fnde/teste841-rev.pdf' } ] }), $A{antiga});

my $rel = $t->get_ok("/api/gestor/$INEP/pdde/prestacao/relatorio?ano=$EX", $auth)->status_is(200)->tx->res->json;
my %N = map { ($_->{acao_id} => $_) } @{ $rel->{normas}{acoes} };

subtest 'a frase de que não é parecer (DN-09)' => sub {
  like $rel->{normas}{aviso}, qr/^Trechos indicados por um método automático \(diretrizes-v\d+\) e confirmados ou não pelo gestor\. Não substituem o parecer da EEx nem a análise do FNDE\.$/;
  is scalar @{ $rel->{normas}{acoes} }, 5, 'todas as ações PDDE do exercício';
};

subtest 'confirmada: o trecho com a procedência gravada na consulta (DN-10)' => sub {
  my $n = $N{ $A{papel} };
  is $n->{situacao}, 'consultada';
  is $n->{estado}, 'ha_base';
  is $n->{decisao}, 'confirmada';
  my $c = $n->{citados}[0];
  is $c->{dispositivo}, 'Art. 4º, III';
  is $c->{norma_nome}, 'Resolução CD/FNDE nº 96/2086', 'o número';
  is $c->{data_ato}, '2086-01-15', 'a data do ato';
  is $c->{lida_em}, '2086-02-01', 'quando foi lida';
  is $c->{norma_situacao}, 'vigente';
  is $c->{texto_sha256}, sha256_hex(Mojo::Util::encode('UTF-8', $c->{texto})), 'o hash do texto do trecho';
  is $c->{procedencia}, 'consulta', 'gravada na hora da consulta';
  my ($gravado) = $dbh->selectrow_array(q{SELECT resultado->'citados'->0->>'texto_sha256' FROM clean.diretrizes_consultas WHERE id = ?}, {}, $c1);
  is $gravado, $c->{texto_sha256}, 'no banco, com a consulta';
};

subtest 'seguiu apesar: o motivo e a ata (DN-09, DN-11)' => sub {
  my $n = $N{ $A{vigia} };
  is $n->{estado}, 'ha_vedacao';
  is $n->{decisao}, 'seguir_apesar';
  is $n->{motivo}, 'O conselho aprovou com verba própria.';
  is $n->{reuniao}, { titulo => 'Conselho escolar', em => '2086-03-10' }, 'a reunião';
};

subtest 'sem norma, não consultada e a consulta antiga' => sub {
  is $N{ $A{sem_norma} }{situacao}, 'sem_norma';
  is $N{ $A{nada} }{situacao}, 'nao_consultada';
  my $c = $N{ $A{antiga} }{citados}[0];
  is $c->{procedencia}, 'acervo_atual', 'a procedência vem do acervo atual, e diz isso';
  is $c->{norma_situacao}, 'revogada', 'a norma revogada aparece marcada, não some';
  is $c->{texto_sha256}, sha256_hex(Mojo::Util::encode('UTF-8', $TXT)), 'o hash do texto guardado';
};

subtest 'o CSV com a procedência de cada trecho' => sub {
  my $csv = $t->get_ok("/api/gestor/$INEP/pdde/prestacao/relatorio?ano=$EX&formato=csv", $auth)->status_is(200)->tx->res->body;
  $csv = Mojo::Util::decode('UTF-8', $csv);
  like $csv, qr/\n"Normas indicadas"\r\n/, 'a seção';
  like $csv, qr/Não substituem o parecer da EEx nem a análise do FNDE/, 'a frase';
  like $csv, qr/Ação;"Estado apontado";"Decisão do gestor";Motivo;Reunião;Norma;"Data do ato";Dispositivo;"Situação da norma";"Link oficial";"Lida em";"sha256 do trecho";"Versão do método";"Consulta em";Procedência/, 'as colunas';
  like $csv, qr/"Pagar o vigia noturno";"o sistema apontou vedação";"seguiu apesar da vedação";"O conselho aprovou com verba própria.";"Conselho escolar \(2086-03-10\)";"Resolução CD\/FNDE nº 96\/2086";2086-01-15;"Art. 4º, § 2º, II";vigente;https:\/\/www.gov.br\/fnde\/teste841-geral.pdf;2086-02-01;[0-9a-f]{64};diretrizes-v\d+;\d{4}-\d\d-\d\d;"gravada na consulta"/,
    'a linha da vedação com a procedência';
  like $csv, qr/"Compra de livros";"não consultada"/, 'a não consultada';
  like $csv, qr/"Reforma da quadra";"sem norma vigente para a destinação no exercício"/, 'a sem norma';
  like $csv, qr/"Compra de giz";.*;revogada;.*"acervo atual \(consulta anterior à procedência\)"/, 'a antiga, marcada';
  unlike $csv, qr/base que autoriza/i, 'nunca "base que autoriza"';
};

done_testing;
