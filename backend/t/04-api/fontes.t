# t/04-api/fontes.t
# #428 (AN-08): catálogo público das fontes. Ano/período vem da própria
# tabela; a carga, do import_metadata; nada interno vaza (caminho, nota,
# licença não verificada).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Fontes;
use EduMaps::Model::Rank::School;
use EduMaps::Model::Ivet::Versao;
use EduMaps::Model::ExecucaoEducacao;
use EduMaps::Model::MinimosEducacao;
use EduMaps::Model::UexEscola;
use EduMaps::Model::PddePrestacao;
use EduMaps::Model::MapaUf;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

subtest 'GET /api/fontes: catálogo público' => sub {
  my $tx = $t->get_ok('/api/fontes')->status_is(200)
    ->header_like('Cache-Control' => qr/max-age=600/)->tx;
  my $r = $tx->res->json;
  is [map { $_->{id} } @$r], [qw(censo ideb inse siope siconfi_fundeb ibge_malha ibge_populacao ibge_populacao_idade sinasc ibge_setores receita_associacoes indices_edumaps ivet_edumaps contexto_ideb_edumaps
            cgu_transferencias pdde_info normas_pdde siconfi_execucao siconfi_minimos ibge_amazonia_legal metodo_uex_escola metodo_execucao metodo_minimos metodo_pdde_retido metodo_mapa_uf metodo_ideb_inse metodo_diretrizes metodo_assessor metodo_equipe metodo_acumulo metodo_efetivos)], 'bases e ordem';

  my ($censo) = grep { $_->{id} eq 'censo' } @$r;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo)::text FROM clean.censo_escolas');
  is $censo->{periodo}{fim}, $ano, 'ano do Censo lido da tabela';
  like $censo->{url}, qr{^https://www\.gov\.br/inep/}, 'link oficial';
  ok( (grep { $_ eq 'comparacao_redes' } @{ $censo->{telas} }), 'telas que usam a base');
  # #624 (QV-01 da P6): a folha por aluno do painel financeiro usa o Censo e o INSE
  my @fin = map { $_->{id} } grep { grep { $_ eq 'financeiro' } @{ $_->{telas} } } @$r;
  is [ sort @fin ], [qw(censo inse siconfi_fundeb siope)], 'o painel financeiro cita a folha, a receita, o Censo e o INSE';
  # #429: o mercado em volta da escola cita o Censo Escolar e os setores do Censo 2022
  my @merc = map { $_->{id} } grep { grep { $_ eq 'mercado' } @{ $_->{telas} } } @$r;
  # #807: e os nascidos vivos (a geração da cidade)
  is [ sort @merc ], [qw(censo ibge_setores sinasc)], 'o mercado cita o Censo Escolar, os setores e o SINASC';

  my $corpo = $tx->res->body;
  unlike $corpo, qr{/srv/|/tmp/|/data/|"caminho"|"notes"|Loader}, 'nenhum caminho ou nota interna';
  unlike $corpo, qr/n[ãa]o verificad|pendente|DECIS/i, 'nenhuma situação de licença interna';
};

subtest 'ranking da educação infantil (#539): só as bases da conta' => sub {
  my $r = $t->get_ok('/api/fontes')->status_is(200)->tx->res->json;
  my @ids = map { $_->{id} } grep { grep { $_ eq 'ranking_atendimento' } @{ $_->{telas} } } @$r;
  is \@ids, [qw(censo ibge_populacao ibge_populacao_idade)], 'Censo Escolar, estimativa e população por idade';
  my @ranking = map { $_->{id} } grep { grep { $_ eq 'ranking' } @{ $_->{telas} } } @$r;
  ok( (grep { $_ eq 'ideb' } @ranking), 'o ranking do IDEB continua com o IDEB');
  ok !(grep { $_ eq 'ibge_populacao_idade' } @ranking), 'e sem a população por idade';
};

subtest 'SIOPE (#512): a lista de municípios com folha' => sub {
  my ($s) = grep { $_->{id} eq 'siope' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  is ref $s->{cobertura}, 'ARRAY', 'cobertura no cartão do SIOPE';
  like $s->{descricao}, qr/listados abaixo/, 'a descrição aponta a lista';
  for my $m (@{ $s->{cobertura} }) {
    like $m->{codigo_ibge}, qr/^\d{7}$/, "código IBGE ($m->{municipio})";
    ok @{ $m->{anos} }, 'com os anos';
  }
  my ($censo) = grep { $_->{id} eq 'censo' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  ok !exists $censo->{cobertura}, 'só o SIOPE tem a lista';
};

subtest 'índices do EduMaps (#462): versão citável' => sub {
  my ($i) = grep { $_->{id} eq 'indices_edumaps' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  is $i->{orgao}, 'EduMaps', 'base própria';
  ok $i->{proprio}, 'marcada como própria';
  is $i->{versao}, $EduMaps::Model::Rank::School::INDICES_VERSAO, 'versão do registro';
  like $i->{data}, qr/^\d{4}-\d{2}-\d{2}$/, 'data da versão';
  is [ map { $_->{versao} } @{ $i->{historico} } ],
    [ map { $_->{versao} } @EduMaps::Model::Rank::School::INDICES_HISTORICO ], 'histórico completo';
  like $i->{url}, qr{rankings\.md#o-que-cada}, 'link para o método';
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo)::text FROM clean.mv_escolas_scores');
  is $i->{periodo}{fim}, $ano, 'ano do Censo dos índices';
  my ($mat) = $dbh->selectrow_array(q{SELECT to_char(max(data_atualizacao) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.mv_escolas_scores});
  is $i->{carga} ? $i->{carga}{data} : undef, $mat, 'carga = última materialização';
  my ($censo) = grep { $_->{id} eq 'censo' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  ok !exists $censo->{versao} && !exists $censo->{proprio}, 'base de terceiros sem versão própria';
};

subtest 'IVET do EduMaps (#489): versão citável' => sub {
  my ($i) = grep { $_->{id} eq 'ivet_edumaps' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  ok $i->{proprio}, 'marcada como própria';
  is $i->{versao}, $EduMaps::Model::Ivet::Versao::VERSAO, 'versão do registro do IVET';
  is [ map { $_->{versao} } @{ $i->{historico} } ],
    [ map { $_->{versao} } @EduMaps::Model::Ivet::Versao::HISTORICO ], 'histórico completo';
  like $i->{url}, qr{ajuda/gestor/ivet\.md}, 'link para a ajuda do IVET';
  is $i->{telas}, ['painel_escola'], 'usado no painel da escola';
  my ($calc) = $dbh->selectrow_array(q{SELECT to_char(max(calculado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM analytics.ivet_escola});
  is $i->{carga} ? $i->{carga}{data} : undef, $calc, 'carga = último cálculo do painel';
  ok !exists $i->{versao_de}, 'campo interno não vaza';
};

subtest '#771 (DR-02): as fontes e os métodos do dinheiro da educação' => sub {
  my %F = map { $_->{id} => $_ } @{ $t->get_ok('/api/fontes')->status_is(200)->tx->res->json };
  for my $id (qw(cgu_transferencias pdde_info siconfi_execucao siconfi_minimos ibge_amazonia_legal)) {
    ok $F{$id}, "cartão $id";
    ok !$F{$id}{proprio}, "$id é de terceiros";
    ok( (grep { /^dinheiro_|comparacao_redes/ } @{ $F{$id}{telas} }), "$id: usada nas telas do dinheiro");
  }
  my %versao = (metodo_uex_escola => $EduMaps::Model::UexEscola::VERSAO,
                metodo_execucao   => $EduMaps::Model::ExecucaoEducacao::METODO,
                metodo_minimos    => $EduMaps::Model::MinimosEducacao::METODO,
                metodo_pdde_retido => $EduMaps::Model::PddePrestacao::METODO_RETIDO,   # #788
                metodo_mapa_uf    => $EduMaps::Model::MapaUf::VERSAO,   # #825
                metodo_ideb_inse  => $EduMaps::Model::IdebInse::VERSAO,
                metodo_equipe     => $EduMaps::Model::FolhaEquipe::METODO,     # #1149
                metodo_acumulo    => $EduMaps::Model::FolhaAcumulo::METODO,
                metodo_efetivos   => $EduMaps::Model::FolhaEfetivos::METODO);
  for my $id (sort keys %versao) {
    ok $F{$id}{proprio}, "$id é próprio";
    is $F{$id}{versao}, $versao{$id}, "$id: a versão em uso";
    is $F{$id}{historico}[0]{versao}, $versao{$id}, "$id: o histórico começa na atual";
    ok !exists $F{$id}{versao_de}, "$id: campo interno não vaza";
    ok $F{$id}{rotulo_url} && $F{$id}{rotulo_metodologia}, "$id: os rótulos dos links";
  }
  is [ sort map { $_->{versao} } @{ $F{metodo_minimos}{historico} } ], [qw(minimos-v1 minimos-v2 minimos-v3 minimos-v4)], 'o histórico dos mínimos';
  like $F{pdde_info}{metodologia}, qr/pdde-info-conferencia\.md$/, 'o PDDE Info aponta a conferência';
};

subtest '#1068 (TR-02): os repasses da CGU com a licença e os arquivos de todos os anos' => sub {
  my $dbh = $t->app->schema->storage->dbh;
  $dbh->begin_work;
  my $ok = eval {
  my $man = Mojo::JSON::encode_json([ map { +{ url => "https://exemplo.test/${_}_Transferencias.zip", sha256 => "sha$_", bytes => 1, caminho => "/raw/$_.zip" } } qw(202412 202512) ]);
  $dbh->do(q{INSERT INTO clean.import_metadata AS im (table_name, source_file, source_license, retrieved_at, ultimo_status, raw_manifest)
             VALUES ('clean.transferencia_educ', 'teste', 'CC-BY-4.0 (CGU)', NOW(), 'ok', ?::jsonb)
             ON CONFLICT (table_name) DO UPDATE SET source_license = EXCLUDED.source_license, retrieved_at = NOW(),
               ultimo_status = 'ok', raw_manifest = EXCLUDED.raw_manifest}, undef, $man);
  my ($f) = @{ EduMaps::Fontes->resolver($dbh, { cgu_transferencias => 1 }) };
  is $f->{licenca}, 'CC-BY-4.0 (CGU)', 'a licença da carga';
  is [ map { $_->{sha256} } @{ $f->{carga}{arquivos} } ], [qw(sha202412 sha202512)], 'os arquivos dos dois anos';
  ok !exists $f->{carga}{arquivos}[0]{caminho}, 'sem o caminho interno';
  # #1072 (MD-02): de que anos são os arquivos, e os anos do período sem arquivo
  is $f->{carga}{anos_arquivos}, [2024, 2025], '#1072: os anos dos arquivos';
  my %ano = map { $_ => 1 } 2024, 2025;
  my ($ini, $fim) = @{ $f->{periodo} }{qw(inicio fim)};
  # (no banco de fixtures do CI não há repasse: sem período, nenhum ano a avisar)
  my @esperado = (defined $ini && defined $fim) ? grep { !$ano{$_} } $ini .. $fim : ();
  is $f->{carga}{anos_sem_arquivo}, \@esperado, '#1072: os anos do período sem arquivo';
  1 };
  my $err = $@;
  $dbh->rollback;
  ok $ok, 'sem erro' or diag $err;
};

subtest 'licença só quando verificada' => sub {
  is EduMaps::Fontes::licenca_publica('CC-BY-4.0 (ANTT)'), 'CC-BY-4.0 (ANTT)', 'verificada passa';
  is EduMaps::Fontes::licenca_publica('Não verificada'), undef, 'não verificada some';
  is EduMaps::Fontes::licenca_publica('Não verificada (e-SIC INEP pendente; uso interno)'), undef, 'pendente some';
  is EduMaps::Fontes::licenca_publica('Public Domain / DECISÃO JURÍDICA PENDENTE'), undef, 'decisão pendente some';
  is EduMaps::Fontes::licenca_publica('-'), undef, 'traço some';
};

subtest '#1072: os anos dos arquivos, pelo nome' => sub {
  my $p = qr{/(\d{4})\d{2}_Transferencias\.zip$};
  my @a = map { +{ url => "https://x/${_}_Transferencias.zip" } } qw(202501 202512);
  is { EduMaps::Fontes::anos_dos_arquivos(\@a, $p, '2023', '2025') }, { anos_arquivos => [2025], anos_sem_arquivo => [2023, 2024] }, 'período maior que os arquivos';
  is { EduMaps::Fontes::anos_dos_arquivos(\@a, $p, '2025', '2025') }, { anos_arquivos => [2025], anos_sem_arquivo => [] }, 'período coberto';
  is [ EduMaps::Fontes::anos_dos_arquivos(\@a, undef, '2023', '2025') ], [], 'sem padrão, nada';
  is [ EduMaps::Fontes::anos_dos_arquivos([ { url => 'https://x/outro.csv' } ], $p, '2023', '2025') ], [], 'sem arquivo com ano, nada';
};

subtest 'arquivos do manifesto sem o caminho' => sub {
  my $a = EduMaps::Fontes::arquivos_publicos(
    '[{"url":"https://x/y.zip","sha256":"abc","bytes":10,"caminho":"/srv/edumaps/raw/y.zip","baixado_em":"2026-11-13","reaproveitado":true},{"url":"sem hash"}]');
  is $a, [{ url => 'https://x/y.zip', sha256 => 'abc', bytes => 10, baixado_em => '2026-11-13' }],
    'só url, sha256, bytes e data; sem hash fica de fora';
  is EduMaps::Fontes::arquivos_publicos(undef), [], 'sem manifesto';
  # #1166: o mesmo arquivo duas vezes sai uma vez; conteúdo igual com outra URL fica
  my $d = EduMaps::Fontes::arquivos_publicos([
    { url => 'https://x/a?p=0A', sha256 => 'igual', bytes => 586 },
    { url => 'https://x/a?p=0B', sha256 => 'igual', bytes => 586 },
    { url => 'https://x/a?p=0B', sha256 => 'igual', bytes => 586 } ]);
  is [ map { $_->{url} } @$d ], [ 'https://x/a?p=0A', 'https://x/a?p=0B' ], 'repetido sai uma vez (#1166)';
};

subtest 'carga não registrada não é inventada' => sub {
  my $r = EduMaps::Fontes->resolver($dbh);
  for my $f (grep { !$_->{proprio} } @$r) {
    my $tem = 0;
    for my $tab (@{ (grep { $_->{id} eq $f->{id} } @EduMaps::Fontes::CATALOGO)[0]{tabelas} }) {
      $tem ||= $dbh->selectrow_array(
        q{SELECT 1 FROM clean.import_metadata WHERE table_name = ? AND COALESCE(ultimo_status,'ok') = 'ok'}, {}, $tab);
    }
    if ($tem) { like $f->{carga}{data}, qr/^\d{4}-\d{2}-\d{2}$/, "$f->{id}: data da carga" }
    else      { is $f->{carga}, undef, "$f->{id}: sem registro, carga nula" }
  }
};

subtest '#696: o contexto do IDEB do EduMaps' => sub {
  my ($c) = grep { $_->{id} eq 'contexto_ideb_edumaps' } @{ $t->get_ok('/api/fontes')->tx->res->json };
  ok $c, 'o cartão';
  is [ @$c{qw(nome versao)} ], ['Contexto do IDEB do EduMaps', 'contexto-v4'], 'o nome e a versão citável';
  is $c->{historico}[0]{versao}, 'contexto-v4', 'o histórico, o mais recente primeiro';
  like $c->{descricao}, qr/Epifânio/, 'a referência ao TGI';
  like $c->{metodologia}, qr/contexto-do-ideb\.md/, 'o método';
  is $c->{telas}, [qw(contexto_ideb base_analise)], 'as telas';
};

# #1091: a versão do eduBR que o serviço analítico usa, pelo /health dele.
subtest 'GET /api/fontes/motor: o eduBR do serviço analítico' => sub {
  my $url_orig = $t->app->analytics->url;
  # Serviço fora do ar (porta fechada): 503, sem cache.
  $t->app->analytics->url('http://127.0.0.1:9');
  $t->get_ok('/api/fontes/motor')->status_is(503)->json_has('/error');

  # Serviço no ar: o /health responde (UA trocado só aqui).
  my $health = {
    status => 'ok', edumaps_analytics => '0.4.0',
    edubr  => { versao => '0.1.0', commit => 'ea9b2c14f498199a9d222fa9f2079b54d3d160b2',
                tag_fixada => 'v0.1.0', commit_fixado => 'ea9b2c14f498199a9d222fa9f2079b54d3d160b2',
                confere => Mojo::JSON::true, extra => 'não vaza' },
  };
  {
    no warnings 'redefine';
    my $orig = \&Mojo::UserAgent::get;
    local *Mojo::UserAgent::get = sub ($ua, $u, @rest) {
      return $orig->($ua, $u, @rest) unless "$u" =~ m{/health$};
      my $tx = Mojo::Transaction::HTTP->new;
      $tx->res->code(200);
      $tx->res->headers->content_type('application/json');
      $tx->res->body(Mojo::JSON::encode_json($health));
      return $tx;
    };
    $t->get_ok('/api/fontes/motor')->status_is(200)
      ->header_like('Cache-Control' => qr/max-age=600/)
      ->json_is('/edubr/versao' => '0.1.0')
      ->json_is('/edubr/tag_fixada' => 'v0.1.0')
      ->json_is('/edubr/confere' => Mojo::JSON::true)
      ->json_is('/edumaps_analytics' => '0.4.0')
      ->json_hasnt('/edubr/extra');
  }
  $t->app->analytics->url($url_orig);
};

done_testing;
