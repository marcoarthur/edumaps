# t/04-api/gestor/gestao_censo.t
# #992 (rodada PD, PD-02 e PD-05): a gestão da escola no Censo, ao lado da
# mesma rede no município e na UF. Só o gestor da própria escola vê a escola;
# a conta de rede vê só o agregado, e o agregado com menos de 5 gestores não
# aparece (seria o de uma pessoa). Descritivo: sem nota.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.censo_gestor ausente') unless $dbh->selectrow_array(q{SELECT to_regclass('clean.censo_gestor')});

my ($ANO, $UF, $MUN, $OUT) = (2005, 'ZK', 9999201, 9999202);
my %I = map { $_->[0] => $_->[1] } (
  [A => 60992001], [B => 60992002], [C => 60992003], [D => 60992004], [E => 60992005],
  [F => 60992006], [H => 60992007], [S => 60992008], [P => 60992009], [G => 60992010]);
my @INEP = values %I;
my $REDE   = sprintf 'gc.rede.%d@edumaps.test', $$;
my $ESCOLA = sprintf 'gc.escola.%d@edumaps.test', $$;
my $PRIV   = sprintf 'gc.privada.%d@edumaps.test', $$;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.censo_gestor WHERE co_entidade = ANY(?)', {}, \@INEP);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@INEP);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $REDE, $ESCOLA, $PRIV ]);
};
$limpar->();
END { $limpar->() if $dbh }

# [escola, dependência, município, gestores, gestão ≥80h, nenhum curso, sem pós, {via de acesso}]
my @E = (
  [ A => 3, $MUN, 2, 1, 0, 0, { indic => 1, eleic => 1 } ],
  [ B => 3, $MUN, 1, 1, 0, 1, { sel => 1 } ],
  [ C => 3, $MUN, 1, 0, 1, 1, { indic => 1 } ],
  [ D => 3, $MUN, 1, 0, 1, 0, { indic => 1 } ],
  [ E => 3, $MUN, 1, 0, 0, 1, { eleic => 1 } ],
  [ F => 3, $OUT, 1, 1, 0, 0, { conca => 1 } ],
  [ H => 3, $OUT, 1, 1, 0, 0, { sel => 1 } ],
  [ S => 2, $MUN, 1, 1, 0, 0, { indic => 1 } ],
  [ P => 4, $MUN, 1, 0, 1, 1, { prop => 1 } ],
);
my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio,
  no_municipio, sg_uf, tp_situacao_funcionamento) VALUES (?, ?, ?, ?, ?, ?, ?, 1)});
for my $e (@E, [ G => 3, $MUN ]) {
  $censo->execute($ANO, $I{ $e->[0] }, "Escola $e->[0]", $e->[1], $e->[2], ($e->[2] == $MUN ? 'Vila 992' : 'Outra 992'), $UF);
}
for my $e (@E) {
  my ($k, $dep, $mun, $n, $gest, $nenhum, $sempos, $ac) = @$e;
  my @c = map { "qt_gest_bas_acesso_cargo_$_" } sort keys %$ac;
  $dbh->do(sprintf(q{INSERT INTO clean.censo_gestor (nu_ano_censo, co_entidade, qt_gest_bas, qt_gest_bas_diretor, qt_gest_bas_espec_gestao,
    qt_gest_bas_espec_nenhum, qt_gest_bas_esco_sup_pos_nenhum%s) VALUES (?, ?, ?, 1, ?, ?, ?%s)}, join('', map { ", $_" } @c), ', ?' x @c),
    {}, $ANO, $I{$k}, $n, $gest, $nenhum, $sempos, map { $ac->{$_} } sort keys %$ac);
}

my $pm = $t->app->model('Pesquisa');
my $c = $pm->rede_conta_criar(undef, { nome => 'Rede 992', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($c->{convite}{token}, 'senha123');
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $MUN);
$pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 2, $MUN);
my $login = sub ($email) { { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $email, senha => 'senha123' })->tx->res->json->{token} } };
my $HR = $login->($REDE);
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $I{A}, nome => 'Diretora A', email => $ESCOLA, senha => 'senha123' })->status_is(200);
my $HA = $login->($ESCOLA);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $ESCOLA);

my $pct = sub ($j, $lista, $k) { my ($l) = grep { $_->{chave} eq $k } @{ $j->{$lista} }; $l };

subtest 'acesso' => sub {
  $t->get_ok("/api/gestor/$I{A}/gestao-censo")->status_is(401, 'sem sessão');
  $t->get_ok("/api/gestor/$I{B}/gestao-censo", $HA)->status_is(403, 'outra escola');
  $t->get_ok("/api/gestor/$I{A}/gestao-censo", $HR)->status_is(403, 'a conta de rede não vê a escola');
  $t->get_ok("/api/gestor/$I{A}/gestao-censo", $HA)->status_is(403, 'a conta a confirmar não vê')->json_is('/motivo', 'conta_nao_confirmada');
  $t->put_ok("/api/rede/contas-escolas/$gid", $HR, json => { situacao => 'confirmada' })->status_is(200);
  $t->get_ok('/api/rede/gestao-censo')->status_is(401);
};

subtest 'a escola, ao lado da rede e da UF' => sub {
  my $j = $t->get_ok("/api/gestor/$I{A}/gestao-censo", $HA)->status_is(200)->tx->res->json;
  is $j->{ano}, $ANO, 'o ano do Censo da escola';
  like $j->{aviso}, qr/data de referência.*quem dirigia a escola antes.*equipe gestora.*Não é nota/s, 'o aviso (PD-05)';
  is $j->{escola}, { gestores => 2, diretores => 1 }, 'a escola: dois gestores';
  is [ @{ $j->{rede} }{qw(gestores escolas nome)} ], [ 6, 5, 'rede municipal de Vila 992' ], 'a rede no município (só os registros com gestor)';
  is [ @{ $j->{uf} }{qw(gestores escolas nome)} ], [ 8, 7, 'rede municipal de ZK' ], 'a mesma rede na UF';
  my $g = $pct->($j, itens => 'formacao_gestao');
  is [ @$g{qw(escola rede uf)} ], [ 1, 33.3, 50.0 ], 'a formação em gestão ≥ 80 h';
  like $g->{rotulo}, qr/gestão escolar \(80 h ou mais\)/, '…com o rótulo do Censo';
  is [ @{ $pct->($j, itens => 'nenhum_curso') }{qw(escola rede uf)} ], [ 0, 33.3, 25.0 ], 'nenhum curso de 80 h';
  is [ @{ $pct->($j, itens => 'pos_graduacao') }{qw(escola rede uf)} ], [ 2, 50.0, 62.5 ], 'a pós-graduação';
  is [ @{ $pct->($j, acesso => 'indicacao') }{qw(escola rede uf)} ], [ 1, 50.0, 37.5 ], 'a via de acesso: indicação';
  is [ @{ $pct->($j, acesso => 'eleicao') }{qw(escola rede uf)} ], [ 1, 33.3, 25.0 ], '…eleição';
  is [ @{ $pct->($j, acesso => 'concurso') }{qw(escola rede uf)} ], [ undef, undef, 12.5 ], '…o concurso aparece pela UF';
  ok !$pct->($j, acesso => 'outro'), 'a via que ninguém tem não aparece';
  ok !grep({ exists $_->{nota} || exists $_->{faixa} } @{ $j->{itens} }, @{ $j->{acesso} }), 'sem nota nem faixa';
};

subtest 'sem registro, privada e rede pequena' => sub {
  $dbh->do('UPDATE clean.gestores SET cod_inep = ? WHERE id = ?', {}, $I{G}, $gid);
  $t->get_ok("/api/gestor/$I{G}/gestao-censo", $HA)->status_is(200)->json_is('/sem_registro', 1)
    ->json_like('/aviso', qr/não registrou gestores/);
  $dbh->do('UPDATE clean.gestores SET cod_inep = ? WHERE id = ?', {}, $I{S}, $gid);
  my $j = $t->get_ok("/api/gestor/$I{S}/gestao-censo", $HA)->status_is(200)->tx->res->json;
  is $j->{rede}{suprimido}, 1, 'a rede estadual com 1 gestor: o número não aparece';
  is $pct->($j, itens => 'formacao_gestao')->{rede}, undef, '…nem a proporção';
  is $pct->($j, itens => 'formacao_gestao')->{escola}, 1, '…a escola vê a própria';
  $dbh->do('UPDATE clean.gestores SET cod_inep = ? WHERE id = ?', {}, $I{A}, $gid);

  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $I{P}, nome => 'Diretor P', email => $PRIV, senha => 'senha123' })->status_is(200);
  $j = $t->get_ok("/api/gestor/$I{P}/gestao-censo", $login->($PRIV))->status_is(200)->tx->res->json;
  ok !exists $j->{acesso}, 'a escola privada, sem a via de acesso';
  is $j->{rede}{nome}, 'rede privada de Vila 992', 'a rede privada';
};

subtest 'a rede: só o agregado' => sub {
  my $j = $t->get_ok('/api/rede/gestao-censo', $HR)->status_is(200)->tx->res->json;
  like $j->{aviso}, qr/nunca de uma escola.*menos de 5 gestores/s, 'o aviso';
  my %r = map { $_->{tp_dependencia} => $_ } @{ $j->{redes} };
  is [ @{ $r{3}{rede} }{qw(gestores escolas)} ], [ 6, 5 ], 'a municipal';
  is [ @{ $pct->($r{3}, itens => 'formacao_gestao') }{qw(rede uf)} ], [ 33.3, 50.0 ], '…com a UF ao lado';
  ok !grep({ exists $_->{escola} } @{ $r{3}{itens} }, @{ $r{3}{acesso} }), 'nenhuma escola';
  unlike $t->tx->res->body, qr/6099200|Escola [A-H]/, 'nem o INEP, nem o nome de uma escola';
  is $r{2}{rede}{suprimido}, 1, 'a estadual com 1 gestor: suprimida';
  is $pct->($r{2}, itens => 'formacao_gestao')->{rede}, undef, '…sem a proporção';
  is $r{2}{rede}{escolas}, 1, '…mas com quantas escolas têm gestor no Censo (#999, GM-07)';
  ok !exists $r{2}{rede}{gestores}, '…nunca os gestores';
};

done_testing;
