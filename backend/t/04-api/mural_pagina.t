# t/04-api/mural_pagina.t
# #954 (épico #962): a página pública do Mural, HTML renderizado no servidor.
#   * sem login; o nome da escola, o aviso de publicação voluntária, o selo em
#     cada entrada e o denominador por tipo ("1 de 2");
#   * só o publicado; o filtro por tipo e a paginação por links;
#   * a escola sem nada publicado: 200 com o texto de vazio;
#   * escola que não existe: 404 com noindex;
#   * nada do que nunca vai a público aparece no HTML.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Plano;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.mural_acao_publica ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.mural_acao_publica')});

my $A = '60954001';
my $B = '60954002';
my $M = 'EduMaps::Model::Mural';
my $model = $t->app->model('Gestor');

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
};
$limpar->();
END { $limpar->() if $dbh }

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Mural Aberto', 3, 9995401, 'Vila Aberta', 'ZZ', 1), (2005, ?, 'Escola Sem Mural', 3, 9995401, 'Vila Aberta', 'ZZ', 1)}, {}, $A, $B);

my $plano = $model->plano_criar($A, undef, { tipo => 'gestao', titulo => 'Plano 2005', situacao => 'vigente', alertas_ativos => 0 });
my $pid   = $plano->{id};
my $obj   = $model->objetivo_criar($A, undef, $pid, { titulo => 'Ler melhor' });
my $meta  = $model->meta_criar($A, undef, $pid, { objetivo_id => $obj->{id}, descricao => 'Fluência leitora', sentido => 'aumentar', linha_base => 40, alvo => 70 });
my $a1 = $model->acao_criar($A, undef, $pid, { objetivo_id => $obj->{id}, descricao => 'Cantinho de leitura', responsavel => 'Maria Souza', prazo => '2005-09-30', custo_previsto => 1234 });
my $a2 = $model->acao_criar($A, undef, $pid, { objetivo_id => $obj->{id}, descricao => 'Sarau das famílias', prazo => '2005-11-30' });
$M->salvar_campos($dbh, $A, 'acao', $a1->{id}, { responsavel_cargo => 'Coordenação pedagógica' });
ok $M->publicar($dbh, $A, 'acao', $a1->{id}, undef)->{ok}, 'ação publicada';
ok $M->publicar($dbh, $A, 'meta', $meta->{id}, undef)->{ok}, 'meta publicada';

subtest 'a página' => sub {
  $t->get_ok("/mural/$A")->status_is(200)->content_type_like(qr{text/html})
    ->text_is('h1', 'Mural da escola')->text_is('p.sub strong', 'Escola Mural Aberto')
    ->text_like('p.aviso', qr/Publicação voluntária da escola/)
    ->element_count_is('article', 2)
    ->element_count_is('p.selo', 2)
    ->text_like('li[data-tipo="acao"]', qr/de 2/)
    ->text_is('li[data-tipo="acao"] strong', '1')
    ->text_is('li[data-tipo="meta"] strong', '1')
    ->content_like(qr/Coordenação pedagógica/)
    ->content_like(qr/Linha de base/)
    ->content_unlike(qr/Sarau das famílias/, 'o não publicado não aparece')
    ->content_unlike(qr/Maria|1234|1\.234/, 'nem o nome, nem o custo');
  is $t->tx->res->headers->cache_control, 'no-cache', 'sem cópia em cache: a suspensão sai do ar na hora (#961)';
};

subtest 'filtro e paginação' => sub {
  $t->get_ok("/mural/$A?tipo=acao")->status_is(200)->element_count_is('article', 1)
    ->text_is('nav.tipos a[aria-current="page"]', 'Ação do plano')
    ->text_is('article h2', 'Cantinho de leitura');
  $t->get_ok("/mural/$A?tipo=xyz")->status_is(200)->element_count_is('article', 2, 'tipo desconhecido: tudo');
  local $EduMaps::Model::Mural::POR_PAGINA = 1;
  $t->get_ok("/mural/$A")->element_count_is('article', 1)->element_exists('a[rel="next"]')->element_exists_not('a[rel="prev"]');
  $t->get_ok("/mural/$A?pagina=2")->element_count_is('article', 1)->element_exists('a[rel="prev"]')
    ->content_like(qr/Página 2 de 2/);
};

subtest 'escola sem nada publicado' => sub {
  $t->get_ok("/mural/$B")->status_is(200)->element_exists('p.vazio')->element_count_is('article', 0);
};

subtest 'escola que não existe' => sub {
  $t->get_ok('/mural/99999999')->status_is(404)->header_is('X-Robots-Tag', 'noindex');
  $t->get_ok('/mural/123')->status_is(404);
};

done_testing;
