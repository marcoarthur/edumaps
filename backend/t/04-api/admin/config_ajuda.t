# t/04-api/admin/config_ajuda.t
# #887: a ajuda do Painel de Configuração, item a item, só para admin.
#   GET /api/admin/config/ajuda  200 {categories: [{key, label, intro,
#       children: [grupo {key, label, intro, children: [folha]} | folha]}]}
#   folha: {key, label, type, enabled, sensitive, description, example,
#           options?, ajuda: {o_que, quando, padrao?, cuidado?}}
# Gate: toda folha da árvore tem ajuda (o_que e quando); nenhum valor gravado
# sai na resposta; 401 sem sessão, 403 sem perfil de admin.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Config::Ajuda;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'migrations nao aplicadas'
  unless $dbh->selectrow_array("SELECT to_regclass('app_config.items')")
  && $dbh->selectrow_array(q{SELECT EXISTS(SELECT 1 FROM information_schema.columns
       WHERE table_schema='clean' AND table_name='gestores' AND column_name='access_role')});

# ------------------------------------------------------------ gate (sem HTTP)
use EduMaps::Model::AppConfig;
my $model  = EduMaps::Model::AppConfig->new(schema => $t->app->schema);
my $chaves = $model->config_chaves;
ok scalar @$chaves >= 45, 'a árvore tem as folhas (' . scalar(@$chaves) . ')';
for my $k (@$chaves) {
  my $a = EduMaps::Config::Ajuda::item($k);
  ok $a && length($a->{o_que} // '') && length($a->{quando} // ''), "ajuda de $k (o que faz e quando mexer)";
}
my %na_arvore = map { $_ => 1 } @$chaves;
is [ grep { !$na_arvore{$_} } sort keys %EduMaps::Config::Ajuda::ITENS ], [], 'nenhuma ajuda de item que não existe';

# ------------------------------------------------------------ API
my $INEP_ADMIN  = '60088701';
my $INEP_USER   = '60088702';
my $ADMIN_EMAIL = sprintf('admin.ajuda.%d@edumaps.test', $$);
my $USER_EMAIL  = sprintf('user.ajuda.%d@edumaps.test', $$);
my $SENHA = 'senha123';
END {
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $ADMIN_EMAIL, $USER_EMAIL);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep IN (?, ?)', {}, $INEP_ADMIN, $INEP_USER);
}
for my $inep ($INEP_ADMIN, $INEP_USER) {
  $dbh->do('INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, ?) ON CONFLICT (codigo_inep) DO NOTHING',
           {}, $inep, 'Escola teste ajuda da configuração');
}
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $INEP_ADMIN, nome => 'Admin', email => $ADMIN_EMAIL, senha => $SENHA })->status_is(200);
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $INEP_USER, nome => 'Comum', email => $USER_EMAIL, senha => $SENHA })->status_is(200);
$dbh->do(q{UPDATE clean.gestores SET access_role = 'admin' WHERE email = ?}, {}, $ADMIN_EMAIL);
my $admin = $t->post_ok('/api/gestor/login', json => { email => $ADMIN_EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $user  = $t->post_ok('/api/gestor/login', json => { email => $USER_EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};

$t->get_ok('/api/admin/config/ajuda')->status_is(401, 'sem sessão: 401');
$t->get_ok('/api/admin/config/ajuda' => { Authorization => "Bearer $user" })->status_is(403, 'gestor sem perfil de admin: 403');

my $j = $t->get_ok('/api/admin/config/ajuda' => { Authorization => "Bearer $admin" })->status_is(200)->tx->res->json;
is [ map { $_->{key} } @{ $j->{categories} } ], [qw(sistema integracoes canais aparencia comportamento outros)], 'as seis categorias, na ordem do painel';
ok !grep({ !length($_->{intro} // '') } @{ $j->{categories} }), 'toda categoria tem introdução';

my (@folhas, @grupos);
for my $c (@{ $j->{categories} }) {
  for my $n (@{ $c->{children} }) {
    if ($n->{children}) { push @grupos, $n; push @folhas, @{ $n->{children} } } else { push @folhas, $n }
  }
}
ok !grep({ !length($_->{intro} // '') } @grupos), 'todo grupo tem introdução';
is [ sort map { $_->{key} } @folhas ], $chaves, 'a resposta traz todas as folhas';
ok !grep({ exists $_->{value} || exists $_->{updated_at} } @folhas), 'nenhum valor gravado na resposta';

my ($chave) = grep { $_->{key} eq 'integrations.dados_gov.api_key' } @folhas;
is $chave->{type}, 'secret', 'o tipo vem da árvore';
is $chave->{sensitive}, 1, 'segredo marcado';
like $chave->{ajuda}{cuidado}, qr/gov\.br/, 'a ajuda diz onde gerar a chave';
my ($tema) = grep { $_->{key} eq 'appearance.theme' } @folhas;
is $tema->{enabled}, 0, '"Em breve" vem marcado';
is $tema->{options}, [qw(claro escuro)], 'as opções do select';
my ($saldo) = grep { $_->{key} eq 'dinheiro.pdde.saldo_parado_dias' } @folhas;
is $saldo->{ajuda}{padrao}, '120 dias.', 'o padrão do item';

done_testing;
