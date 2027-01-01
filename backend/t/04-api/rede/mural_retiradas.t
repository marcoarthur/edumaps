# t/04-api/rede/mural_retiradas.t
# #1004 (rodada GM, GM-03): os pedidos de retirada das fotos do Mural no ano,
# em totais da rede, para o documento "para o conselho". Nunca a escola, o
# texto do pedido ou a foto; o pedido de outro ano e o de outra rede não
# entram; quem decidiu sai do papel da conta (a rede ou a escola).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_imagens sem revisada_em (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = to_regclass('clean.mural_imagens') AND attname = 'revisada_em'});

my $MUN = 9910041;
my $OUT = 9910042;
my %E   = (A => '60100401', B => '60100402', C => '60100403');
my $REDE  = sprintf 'mural.retiradas.rede.%d@edumaps.test', $$;
my $SENHA = 'senha123';

my $limpar = sub {
  my $i = [ values %E ];
  $dbh->do('DELETE FROM clean.mural_imagem_pedidos WHERE imagem_id IN (SELECT id FROM clean.mural_imagens WHERE cod_inep = ANY(?))', {}, $i);
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2006', {}, $i);
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $REDE);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2006, ?, 'Escola Retirada A', 3, ?, 'Vila Retirada', 'ZZ', 1), (2006, ?, 'Escola Retirada B', 3, ?, 'Vila Retirada', 'ZZ', 1),
                  (2006, ?, 'Escola de Fora', 3, ?, 'Outra Vila', 'ZZ', 1)}, {}, $E{A}, $MUN, $E{B}, $MUN, $E{C}, $OUT);

my $pm = $t->app->model('Pesquisa');
my $c  = $pm->rede_conta_criar(undef, { nome => 'Rede Retiradas', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my ($rede_id) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $REDE);
my $tok = $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $tok" };

# As imagens e os pedidos entram direto no banco: o teste é da contagem.
my $n = 0;
my $imagem = sub ($inep, $retirada = undef) {
  $n++;
  my ($id) = $dbh->selectrow_array(<<~'SQL', {}, $inep, "teste/$inep/$n.jpg", "sha1004$n", $n, $retirada);
    INSERT INTO clean.mural_imagens (cod_inep, papel, caminho, mime, largura, altura, tamanho, sha1, texto_alt, declaracao, ordem,
                                     retirada_em, retirada_por, retirada_motivo)
    VALUES ($1, 'galeria', $2, 'image/jpeg', 800, 600, 1000, $3, 'Pátio da escola com as árvores.', 'declaração de teste', $4,
            CASE WHEN $5::text IS NULL THEN NULL ELSE now() END, $5::text,
            CASE WHEN $5::text = 'rede' THEN 'Motivo da secretaria para a retirada.' END)
    RETURNING id
    SQL
  return $id;
};
my $MOTIVO = 'Texto do pedido que nunca vai ao conselho.';
my $pedido = sub ($id, %o) {
  $dbh->do(q{INSERT INTO clean.mural_imagem_pedidos (imagem_id, motivo, origem_hash, criado_em, resolvido_em, resolvido_por, decisao)
             VALUES (?, ?, 'teste1004', COALESCE(?::timestamptz, now() - interval '1 hour'),
                     CASE WHEN ?::text IS NULL THEN NULL ELSE now() END, ?, ?::text)},
           {}, $id, $MOTIVO, $o{em}, $o{decisao}, $o{por}, $o{decisao});
};

# A: uma foto com dois pedidos mantidos pela rede e um em aberto; outra apagada
# pela escola. B: uma reposta pela escola, uma retirada pela secretaria sem
# pedido, e um pedido de mais de um ano (fora). C (outra rede): um pedido.
my $a1 = $imagem->($E{A});
$pedido->($a1, decisao => 'manter', por => $rede_id) for 1 .. 2;
$pedido->($a1);
my $a2 = $imagem->($E{A});
$pedido->($a2, decisao => 'apagar');
my $b1 = $imagem->($E{B});
$pedido->($b1, decisao => 'repor');
$imagem->($E{B}, 'rede');
# #1173: o pedido antigo vai no meio do ano anterior. "400 dias atrás" caía
# dois anos antes entre 1º de janeiro e ~4 de fevereiro.
my ($ANO_PASSADO_MEIO) = $dbh->selectrow_array(q{SELECT make_timestamptz(
  extract(year FROM now() AT TIME ZONE 'America/Sao_Paulo')::int - 1, 6, 15, 12, 0, 0, 'America/Sao_Paulo')});
$pedido->($imagem->($E{B}), em => $ANO_PASSADO_MEIO);
$pedido->($imagem->($E{C}));

my ($ANO) = $dbh->selectrow_array(q{SELECT extract(year FROM now() AT TIME ZONE 'America/Sao_Paulo')::int});

subtest 'os totais do ano, na rede da conta' => sub {
  my $j = $t->get_ok("/api/rede/mural/retiradas?ano=$ANO", $H)->status_is(200)->tx->res->json;
  is $j->{ano}, $ANO, 'o ano';
  is { map { ($_ => $j->{$_}) } qw(pedidos fotos em_aberto mantidos_pela_rede mantidos_pela_escola apagados_pela_escola fora_do_ar_pela_rede) },
     { pedidos => 5, fotos => 3, em_aberto => 1, mantidos_pela_rede => 2, mantidos_pela_escola => 1, apagados_pela_escola => 1,
       fora_do_ar_pela_rede => 1 }, 'os pedidos, as decisões e a retirada pela secretaria';
  like $j->{regra}, qr/art\. 37, § 1º.*a secretaria decide por último.*nunca a escola/s, 'a regra e quem decide';
  my $corpo = $t->tx->res->body;
  unlike $corpo, qr/Escola Retirada|601004|\Q$MOTIVO\E|teste\//, 'nem a escola, nem o INEP, nem o texto do pedido, nem a foto';
  is $t->get_ok('/api/rede/mural/retiradas', $H)->status_is(200)->tx->res->json->{ano}, (localtime)[5] + 1900, 'sem ?ano, o ano corrente';
  is $t->get_ok('/api/rede/mural/retiradas?ano=' . ($ANO - 1), $H)->status_is(200)->tx->res->json->{pedidos}, 1, 'o ano anterior: o pedido antigo';
};

subtest 'acesso' => sub {
  $t->get_ok('/api/rede/mural/retiradas')->status_is(401);
  $t->get_ok('/api/rede/mural/retiradas?ano=abc', $H)->status_is(400);
};

done_testing;
