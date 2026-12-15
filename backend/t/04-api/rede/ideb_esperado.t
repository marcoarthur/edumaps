# t/04-api/rede/ideb_esperado.t
# #697 (épico #689, RF-006): o IDEB das escolas da rede contra o esperado pelo
# contexto (INSE e localização), só com o login da rede (D5). A faixa vem do
# erro do modelo, a lista é alfabética (nunca por resíduo) e o aviso diz que
# a diferença não é efeito da escola.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::IdebEsperado;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $M = 'EduMaps::Model::IdebEsperado';

subtest 'o MQO e a faixa (puros)' => sub {
  # y = 1 + 2·x1 − 0,5·x2, exato
  my @p = map { my ($a, $b) = ($_, ($_ * 7) % 5); +{ y => 1 + 2 * $a - 0.5 * $b, x => [ $a, $b ] } } 1 .. 12;
  my $aj = $M->ajustar(\@p, 5);
  is [ map { sprintf '%.6f', $_ } @{ $aj->{coef} } ], [ '1.000000', '2.000000', '-0.500000' ], 'os coeficientes';
  ok abs($aj->{r2} - 1) < 1e-9, 'R² = 1 sem ruído';
  is $M->ajustar(\@p, 30), undef, 'abaixo do mínimo de escolas: sem modelo';
  is $M->ajustar([ map { +{ y => $_, x => [1] } } 1 .. 10 ], 5), undef, 'variável constante: matriz singular, sem modelo';
  is [ map { $M->faixa($_, 0.5) } (0.6, 0.5, -0.2, -0.51) ], [qw(acima dentro dentro abaixo)], 'a faixa pelo erro do modelo';
};

subtest 'IE-02: a persistência da faixa (pura)' => sub {
  is $M->persistencia('abaixo', []), undef, 'sem edição anterior: sem persistência';
  my $p = $M->persistencia('abaixo', [ { ano => 2021, faixa => 'abaixo' }, { ano => 2019, faixa => 'abaixo' } ]);
  is [ @$p{qw(vezes edicoes persistente so_agora rotulo)} ], [ 3, 3, 1, 0, 'abaixo nas 3 edições' ], 'abaixo em todas';
  $p = $M->persistencia('abaixo', [ { ano => 2021, faixa => 'dentro' }, { ano => 2019, faixa => 'acima' } ]);
  is [ @$p{qw(vezes persistente so_agora rotulo)} ], [ 1, 0, 1, 'abaixo só nesta edição' ], 'abaixo só agora';
  $p = $M->persistencia('abaixo', [ { ano => 2021, faixa => 'abaixo' }, { ano => 2019, faixa => 'dentro' } ]);
  is $p->{rotulo}, 'abaixo em 2 de 3 edições', 'às vezes';
  $p = $M->persistencia('dentro', [ { ano => 2021, faixa => 'acima' } ]);
  is [ @$p{qw(persistente so_agora)} ], [ 0, 0 ], '"dentro" nunca é marca';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.inse ausente') unless $dbh->selectrow_array(q{SELECT to_regclass('clean.inse')});

my $UF  = 'ZX';
my $MUN = 9969701;
my $OUT = 9969702;
my @INEP = map { sprintf '606970%02d', $_ } 1 .. 9;
my $REDE  = sprintf 'esperado.rede.%d@edumaps.test', $$;
my $OUTRA = sprintf 'esperado.estadual.%d@edumaps.test', $$;
my $ESCOLA = sprintf 'esperado.escola.%d@edumaps.test', $$;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', {}, \@INEP);
  $dbh->do('DELETE FROM clean.inse WHERE id_escola = ANY(?)', {}, \@INEP);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@INEP);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $REDE, $OUTRA, $ESCOLA ]);
};
$limpar->();
END { $limpar->() if $dbh }

# 9 escolas municipais da UF de teste: 7 no município da rede, 2 fora.
# IDEB ≈ 1 + INSE (a escola 3 bem acima, a 5 bem abaixo); a 7 sem INSE.
my @D = ([4.0, 5.0], [4.5, 5.6], [5.0, 7.5], [5.5, 6.4], [6.0, 5.0], [4.8, 5.7], [undef, 5.5], [5.2, 6.1], [4.2, 5.3]);
my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
  no_municipio, sg_uf, tp_situacao_funcionamento, tp_localizacao) VALUES (2023, ?, ?, 3, ?, 'Vila 697', ?, 1, 1)});
my $ideb = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa,
  ideb_observado, nota_media, indicador_rendimento) VALUES (?, ?, ?, 'Vila 697', ?, 'Municipal', ?, 'fundamental_i', ?, ?, ?)});
my $inse = $dbh->prepare(q{INSERT INTO clean.inse (nu_ano_saeb, id_escola, sg_uf, media_inse) VALUES (2021, ?, ?, ?)});
for my $i (0 .. $#INEP) {
  my $mun = $i < 7 ? $MUN : $OUT;
  my $nome = sprintf 'Escola %s', chr(ord('I') - $i);   # nomes fora da ordem do INEP
  $censo->execute($INEP[$i], $nome, $mun, $UF);
  # 2021: a escola E (índice 4) perde 0,6 pelo fluxo; as outras, 0,2 ou menos.
  my ($n, $p) = $i == 4 ? (5.6, 0.89) : ($D[$i][1] / 0.97, 0.97);
  $ideb->execute($INEP[$i], $UF, $mun, $nome, 2021, $D[$i][1], $n, $p);
  # IE-02: em 2019, a E segue abaixo; a G (índice 2) estava no esperado.
  $ideb->execute($INEP[$i], $UF, $mun, $nome, 2019, ($i == 2 ? 6.0 : $D[$i][1]), undef, undef);
  $inse->execute($INEP[$i], $UF, $D[$i][0]) if defined $D[$i][0];
}

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede Esperado', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
my $H = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => 'senha123' })->tx->res->json->{token} };

subtest 'só a conta de rede (D5)' => sub {
  $t->get_ok('/api/rede/ideb-esperado')->status_is(401);
  $t->get_ok('/api/redes/9969701/ideb-esperado')->status_is(404, 'sem rota pública');
};

subtest 'as escolas da rede com a faixa, em ordem alfabética' => sub {
  local $EduMaps::Model::IdebEsperado::MIN_ESCOLAS = 5;
  my $j = $t->get_ok('/api/rede/ideb-esperado', $H)->status_is(200)->tx->res->json;
  is $j->{versao}, 'ideb-esperado-v2', 'a versão';
  like $j->{aviso}, qr/não é efeito da escola/, 'o aviso';
  my ($r) = @{ $j->{redes} };
  is [ @$r{qw(co_municipio uf rede)} ], [ $MUN, $UF, 'municipal' ], 'o vínculo da conta';
  my ($e) = @{ $r->{etapas} };
  is [ @$e{qw(etapa ano)} ], [ 'fundamental_i', 2021 ], 'a etapa e a edição';
  is $e->{modelo}{escolas}, 8, 'o modelo com as 8 escolas da UF com INSE (as de fora do município entram)';
  is scalar @{ $e->{escolas} }, 7, '…e a lista só com as 7 do município';
  my @nomes = map { $_->{nome} } @{ $e->{escolas} };
  is \@nomes, [ sort @nomes ], 'a ordem alfabética, não a do resíduo';
  my %f = map { $_->{nome} => $_->{faixa} } @{ $e->{escolas} };
  is $f{'Escola G'}, 'acima', 'a escola bem acima do esperado';
  is $f{'Escola E'}, 'abaixo', 'a escola bem abaixo';
  my ($sem) = grep { $_->{motivo} } @{ $e->{escolas} };
  is [ $sem->{nome}, $sem->{faixa} ], [ 'Escola C', undef ], 'a escola sem INSE fica sem faixa, com o motivo';
  is $e->{sem_dado}, 1, '…contada à parte';
  like $e->{frase}, qr/^Nos anos iniciais de 2021, pelo nível socioeconômico dos alunos, \d+ escolas? da rede/, 'a frase';
  ok exists $e->{modelo}{r2} && exists $e->{modelo}{erro}, 'o R² e o erro do modelo';

  # IE-01: onde a escola abaixo perde
  my %s = map { $_->{nome} => $_ } @{ $e->{escolas} };
  is $s{'Escola E'}{caso}, 'os_dois', 'IE-01: a E perde no fluxo, com a nota abaixo da mediana do município';
  is $s{'Escola E'}{perda_fluxo}, 0.6, '…e quanto o fluxo tira';
  is $e->{abaixo_caso}{os_dois}, 1, '…contada por caso';
  ok !exists $s{'Escola E'}{_n}, 'sem os campos internos';
  like $e->{frase_abaixo}, qr/^Escolas abaixo do esperado: \d+\. Onde perdem o IDEB: .*1 nos dois/, 'a frase das abaixo';
  is $j->{casos}{fluxo}, 'no fluxo (reprovação ou abandono)', 'os rótulos dos casos';

  # IE-02: a faixa nas edições anteriores
  is $e->{edicoes}, [2019], 'IE-02: as edições anteriores com modelo (2017 não tem)';
  is $s{'Escola E'}{edicoes}[0]{faixa}, 'abaixo', 'a E estava abaixo em 2019';
  is $s{'Escola E'}{persistencia}{rotulo}, 'abaixo nas 2 edições', '…abaixo nas duas';
  is $s{'Escola G'}{persistencia}{rotulo}, 'acima só nesta edição', 'a G, só nesta';
  ok $e->{abaixo_persistente} >= 1, 'a contagem das abaixo persistentes';
  like $e->{frase_abaixo}, qr/Abaixo em todas as 2 edições com o modelo \(2019, 2021\): [1-9]/, '…na frase';
  is $e->{aviso_edicoes}, undef, 'sem 2021 entre as anteriores, sem o aviso da pandemia';
  is $s{'Escola C'}{persistencia}, undef, 'a escola sem faixa fica sem persistência';
};

subtest 'IE-03: a própria escola vê a sua faixa, e só a sua' => sub {
  local $EduMaps::Model::IdebEsperado::MIN_ESCOLAS = 5;
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $INEP[4], nome => 'Diretora E', email => $ESCOLA, senha => 'senha123' })->status_is(200);
  my $HE = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $ESCOLA, senha => 'senha123' })->tx->res->json->{token} };
  $t->get_ok("/api/gestor/$INEP[4]/ideb-esperado")->status_is(401, 'sem sessão');
  $t->get_ok("/api/gestor/$INEP[0]/ideb-esperado", $HE)->status_is(403, 'outra escola');
  $t->get_ok("/api/gestor/$INEP[4]/ideb-esperado", $H)->status_is(403, 'a conta de rede usa a página da rede');
  # #897 (PL-01): a escola é de uma rede com conta de rede; sem a confirmação, nada da faixa
  $t->get_ok("/api/gestor/$INEP[4]/ideb-esperado", $HE)->status_is(403, 'a conta a confirmar não vê a faixa')
    ->json_is('/motivo', 'conta_nao_confirmada')->json_is('/situacao', 'a_confirmar');
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $ESCOLA);
  $t->put_ok("/api/rede/contas-escolas/$gid", $H, json => { situacao => 'confirmada' })->status_is(200);
  my $j = $t->get_ok("/api/gestor/$INEP[4]/ideb-esperado", $HE)->status_is(200)->tx->res->json;
  is $j->{versao}, 'ideb-esperado-v2', 'a versão';
  like $j->{aviso}, qr/não é efeito da escola/, 'o mesmo aviso';
  my ($e) = @{ $j->{etapas} };
  is [ @$e{qw(etapa ano)} ], [ 'fundamental_i', 2021 ], 'a etapa e a edição';
  is [ @{ $e->{escola} }{qw(nome faixa caso)} ], [ 'Escola E', 'abaixo', 'os_dois' ], 'a faixa e onde perde';
  is $e->{escola}{persistencia}{rotulo}, 'abaixo nas 2 edições', 'a persistência';
  ok !exists $e->{escolas} && !exists $e->{contagem}, 'nada das outras escolas';
  ok exists $e->{modelo}{r2}, 'o R² do modelo';
};

subtest 'sem escolas suficientes na UF: sem faixa, com o motivo' => sub {
  local $EduMaps::Model::IdebEsperado::MIN_ESCOLAS = 50;
  my $j = $t->get_ok('/api/rede/ideb-esperado', $H)->status_is(200)->tx->res->json;
  like $j->{redes}[0]{etapas}[0]{sem_modelo}, qr/^O modelo precisa de 50 escolas municipais com IDEB e INSE em ZX; há 8\.$/, 'a frase';
};

done_testing;
