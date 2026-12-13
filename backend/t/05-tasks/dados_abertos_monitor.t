# t/05-tasks/dados_abertos_monitor.t
# #885: o monitoramento diário do dados.gov.br, contra uma API simulada
# (Mojolicious::Lite no próprio UserAgent; nada sai para a rede).
#
#   * a classificação (pontos, categoria, motivo, ação);
#   * sem chave: registra o motivo e não avança o estado;
#   * coleta incremental: só o que mudou depois da última execução boa;
#   * deduplicação por (conjunto, versão dos metadados);
#   * erro da API: status 'erro', estado anterior mantido, nada gravado;
#   * o aviso só sai com item de 70 pontos ou mais.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use Mojolicious::Lite;
use EduMaps::Model::DadosAbertosMonitor;
use EduMaps::Task::DadosAbertosMonitor;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $M = 'EduMaps::Model::DadosAbertosMonitor';

# ------------------------------------------------------------ datas
is $M->epoch('13/12/2026 10:00'), $M->epoch('2026-12-13T13:00:00Z'), 'dd/mm/aaaa hh:mm é hora de Brasília';
is $M->epoch('2026-12-13'), $M->epoch('13/12/2026'), 'ISO e brasileira, só a data';
is $M->epoch('ontem'), undef, 'texto sem data: undef';

# ------------------------------------------------------------ classificação
my $AGORA = $M->epoch('2026-12-13T12:00:00Z');
my $map = { siglas => { siope => 'SIOPE' }, nomes => [ [ 'censo escolar', 'Censo Escolar' ] ] };
{
  my $k = $M->classificar({ titulo => 'Repasses do PNAE por município', descricao => 'Valor repassado às entidades executoras',
                            organizacao => 'Fundo Nacional de Desenvolvimento da Educação - FNDE', formatos => ['CSV', 'csv'],
                            granularidade => 'MUNICIPAL', ultima_atualizacao_dados => $AGORA - 86400 }, $map, $AGORA);
  is $k->{score}, 95, 'PNAE/FNDE/CSV/municipal/valor: 30+25+15+15+10';
  is $k->{categoria}, 'financiamento', 'categoria financiamento';
  is $k->{acao}, 'avaliar_inclusao', '95 → avaliar_inclusao';
  like $k->{motivo}, qr/termo educacional \('pnae'\); organização FNDE; formato CSV; granularidade municipal; variável financeira/, 'o motivo lista cada critério';

  $k = $M->classificar({ titulo => 'Dados do SIOPE', descricao => 'Despesas com educação por município', organizacao => 'FNDE',
                         formatos => ['XLSX'], ultima_atualizacao_dados => $AGORA - 800 * 86400 }, $map, $AGORA);
  is $k->{score}, 30 + 25 + 15 + 10 - 20 - 10, 'já mapeado (−20) e velho (−10)';
  like $k->{motivo}, qr/já mapeado em \/fontes \(SIOPE\).*mais de 2 anos/, 'o motivo diz o mapeamento e a idade';
  is $k->{acao}, 'monitorar', '50 → monitorar';

  $k = $M->classificar({ titulo => 'Censo Escolar: microdados', organizacao => 'INEP', formatos => ['CSV'] }, $map, $AGORA);
  like $k->{motivo}, qr/Censo Escolar/, 'o nome da fonte em /fontes também conta';
  is $k->{categoria}, 'gestao_escolar', 'censo escolar → gestao_escolar';

  $k = $M->classificar({ titulo => 'Frota de aeronaves civis', organizacao => 'ANAC', formatos => ['PDF'] }, $map, $AGORA);
  is [ @$k{qw(score categoria acao)} ], [ 0, 'outro', 'ignorar' ], 'fora do tema: 0, outro, ignorar';
  is $k->{motivo}, 'nenhum critério', 'sem critério, o motivo diz';

  $k = $M->classificar({ titulo => 'Resultados do IDEB por escola', organizacao => 'INEP' }, $map, $AGORA);
  is $k->{categoria}, 'indicador_qualidade', 'IDEB → indicador_qualidade';
  ok !grep({ /escolar/ } $M->classificar({ titulo => 'Escolaridade da população' }, $map, $AGORA)->{motivo}),
    'termo só inteiro: "escolaridade" não é "escolar"';
}
{
  my $real = $M->fontes_mapeadas;
  ok exists $real->{siglas}{siope}, 'o catálogo de /fontes traz o SIOPE';
  ok !exists $real->{siglas}{inep}, 'órgão (INEP) não conta como fonte mapeada';
}

# ------------------------------------------------------------ API simulada
my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('analytics.datasets_monitorados ausente (migration nao aplicada)')
  unless $dbh->selectrow_array("SELECT to_regclass('analytics.datasets_monitorados')");

my $FONTE = 'dados_gov_teste_885';
my $limpa = sub {
  $dbh->do('DELETE FROM analytics.datasets_monitorados WHERE fonte = ?', undef, $FONTE);
  $dbh->do('DELETE FROM analytics.monitoramento_execucoes WHERE fonte = ?', undef, $FONTE);
  $dbh->do('DELETE FROM analytics.monitoramento_estado WHERE fonte = ?', undef, $FONTE);
};
$limpa->();

my (%lista, %detalhe, $falhar, @chaves);
my $api = Mojolicious->new;
$api->log->level('fatal');
$api->routes->get('/dados/api/publico/organizacao' => sub ($c) {
  push @chaves, $c->req->headers->header('chave-api-dados-abertos');
  return $c->render(json => []) unless ($c->param('nome') // '') eq 'FNDE';
  $c->render(json => [ { id => 'org-fnde', titulo => 'FNDE' } ]);
});
$api->routes->get('/dados/api/publico/conjuntos-dados' => sub ($c) {
  return $c->render(status => 500, json => { erro => 'fora do ar' }) if $falhar;
  my $chave = $c->param('nomeConjuntoDados') // ('org:' . ($c->param('idOrganizacao') // ''));
  my $p = $c->param('pagina') // 1;
  $c->render(json => $p == 1 ? ($lista{$chave} // []) : []);
});
$api->routes->get('/dados/api/publico/conjuntos-dados/:id' => sub ($c) {
  $c->render(json => $detalhe{ $c->param('id') } // {});
});

my $pnae = { id => 'c-pnae', title => 'Repasses do PNAE', nome => 'repasses-pnae', nomeOrganizacao => 'FNDE',
             catalogacao => '10/12/2026 09:00', ultimaAlteracaoMetadados => '12/12/2026 08:00', ultimaAtualizacaoDados => '12/12/2026 08:00' };
my $velho = { id => 'c-velho', title => 'Matrículas 2019', nome => 'matriculas-2019', nomeOrganizacao => 'INEP',
              catalogacao => '01/01/2020 09:00', ultimaAlteracaoMetadados => '01/01/2020 09:00', ultimaAtualizacaoDados => '01/01/2020' };
my $frota = { id => 'c-frota', title => 'Frota escolar alugada', nome => 'frota', nomeOrganizacao => 'Prefeitura X',
              catalogacao => '01/06/2025 09:00', ultimaAlteracaoMetadados => '11/12/2026 15:00', ultimaAtualizacaoDados => '01/06/2025' };
%lista = ('PNAE' => [ $pnae, $velho ], 'escolar' => [ $frota, $pnae ], 'org:org-fnde' => [ $pnae ]);
%detalhe = (
  'c-pnae'  => { id => 'c-pnae', titulo => 'Repasses do PNAE', nome => 'repasses-pnae',
                 organizacao => 'Fundo Nacional de Desenvolvimento da Educação', descricao => 'Valor repassado por município',
                 granularidadeEspacial => 'MUNICIPAL', tags => [ { name => 'alimentação escolar' } ],
                 recursos => [ { formato => 'CSV', tipo => 'DADOS' } ] },
  'c-frota' => { id => 'c-frota', titulo => 'Frota escolar alugada', organizacao => 'Prefeitura X', recursos => [ { formato => 'PDF' } ] },
);

my $ua = Mojo::UserAgent->new;
$ua->server->app($api);
my $mk = sub (%o) { $M->new(dbh => $dbh, ua => $ua, base => '', pausa => 0, fonte => $FONTE, api_key => 'chave-de-teste', %o) };

# sem chave
{
  my $r = $mk->(api_key => undef)->executar(agora => $AGORA);
  is $r->{status}, 'sem_chave', 'sem chave: status sem_chave';
  my $e = $dbh->selectrow_hashref('SELECT * FROM analytics.monitoramento_estado WHERE fonte = ?', undef, $FONTE);
  ok !defined $e->{ultima_execucao_ok}, 'sem chave: o estado não avança';
  like $e->{ultimo_erro}, qr/integrations\.dados_gov\.api_key/, 'sem chave: o motivo fica registrado';
  is scalar(@chaves), 0, 'sem chave: nenhuma consulta à API';
}

# primeira execução (janela de 7 dias)
my $r = $mk->()->executar(agora => $AGORA);
is $r->{status}, 'ok', '1ª execução: ok';
is [ sort map { $_->{dataset_id} } @{ $r->{items} } ], [qw(c-frota c-pnae)], 'só o que mudou na janela; o de 2020 fica de fora; sem repetição';
is $r->{new_datasets_found}, 1, 'PNAE catalogado na janela: novo';
is $r->{updated_datasets_found}, 1, 'frota catalogada antes: atualizado';
is $r->{items}[0]{dataset_id}, 'c-pnae', 'ordem por pontuação';
is $r->{items}[0]{relevance_score}, 95, 'PNAE com 95 pontos';
is $r->{items}[0]{url}, 'https://dados.gov.br/dados/conjuntos-dados/repasses-pnae', 'a URL do portal';
is $r->{items}[0]{last_modified}, '2026-12-12', 'last_modified em AAAA-MM-DD';
ok !grep({ !defined || $_ ne 'chave-de-teste' } @chaves), 'a chave vai no cabeçalho chave-api-dados-abertos';
is $dbh->selectrow_array('SELECT count(*) FROM analytics.datasets_monitorados WHERE fonte = ?', undef, $FONTE), 2, 'gravados 2';
my $rel = $dbh->selectrow_hashref(q{SELECT status, novos, atualizados, avaliar, relatorio->>'execution_date' AS dia
  FROM analytics.monitoramento_execucoes WHERE id = ?}, undef, $r->{execution_id});
is $rel, { status => 'ok', novos => 1, atualizados => 1, avaliar => 1, dia => '2026-12-13' }, 'a execução guarda o relatório';

# a segunda, no mesmo instante: nada novo
my $r2 = $mk->()->executar(agora => $AGORA + 3600);
is scalar @{ $r2->{items} }, 0, '2ª execução: nada mudou depois da 1ª';

# a versão nova do PNAE entra; a mesma versão nunca se repete
$pnae->{ultimaAlteracaoMetadados} = '13/12/2026 11:00';
my $r3 = $mk->()->executar(agora => $AGORA + 7200);
is [ map { $_->{dataset_id} } @{ $r3->{items} } ], ['c-pnae'], 'versão nova dos metadados: entra de novo';
is $dbh->selectrow_array(q{SELECT count(*) FROM analytics.datasets_monitorados WHERE fonte = ? AND dataset_id = 'c-pnae'}, undef, $FONTE),
   2, 'o histórico tem as duas versões do PNAE';

# erro da API: o estado anterior fica
my $antes = $dbh->selectrow_array('SELECT ultima_execucao_ok FROM analytics.monitoramento_estado WHERE fonte = ?', undef, $FONTE);
$falhar = 1;
$pnae->{ultimaAlteracaoMetadados} = '14/12/2026 11:00';
my $r4 = $mk->()->executar(agora => $AGORA + 86400);
is $r4->{status}, 'erro', 'API fora: status erro';
like $r4->{erro}, qr/HTTP 500/, 'o erro diz o HTTP';
my $e = $dbh->selectrow_hashref('SELECT ultima_execucao_ok, ultimo_erro FROM analytics.monitoramento_estado WHERE fonte = ?', undef, $FONTE);
is $e->{ultima_execucao_ok}, $antes, 'API fora: ultima_execucao_ok não avança';
like $e->{ultimo_erro}, qr/HTTP 500/, 'API fora: o erro fica no estado';
$falhar = 0;
my $r5 = $mk->()->executar(agora => $AGORA + 90000);
is [ map { $_->{dataset_id} } @{ $r5->{items} } ], ['c-pnae'], 'a seguinte refaz desde o estado anterior';

# ------------------------------------------------------------ resumo e aviso
is $M->resumo_markdown({ items => [ { recommended_action => 'monitorar' } ] }), undef, 'sem candidato: sem resumo';
like $M->resumo_markdown($r), qr/1 para avaliar a inclusão.*95 · Repasses do PNAE/s, 'o resumo traz o candidato';

{
  package FakeNotifier;
  sub new { bless { msgs => [] }, shift }
  sub notify { my ($s, $a, $m) = @_; push @{ $s->{msgs} }, [ $a, $m ]; 1 }
  package FakeMon;
  sub new { bless { r => $_[1] }, $_[0] }
  sub executar { $_[0]{r} }
}
{
  my $n = FakeNotifier->new;
  my $x = EduMaps::Task::DadosAbertosMonitor::executar($t->app, monitor => FakeMon->new($r), notifier => $n);
  is scalar @{ $n->{msgs} }, 1, 'com candidato: um aviso';
  is $n->{msgs}[0][0], 'admin_notification', 'pela ação admin_notification';
  is $x->{notificado}, 1, 'marcado como notificado';
  $n = FakeNotifier->new;
  EduMaps::Task::DadosAbertosMonitor::executar($t->app, monitor => FakeMon->new($r2), notifier => $n);
  is scalar @{ $n->{msgs} }, 0, 'sem candidato: nenhum aviso';
  $n = FakeNotifier->new;
  EduMaps::Task::DadosAbertosMonitor::executar($t->app, monitor => FakeMon->new($r4), notifier => $n);
  is scalar @{ $n->{msgs} }, 0, 'execução com erro: nenhum aviso';
}

# ------------------------------------------------------------ agenda
{
  my $em = sub { DateTime->new(year => 2026, month => 3, day => 10, hour => $_[0], time_zone => 'America/Sao_Paulo') };
  is EduMaps::Task::DadosAbertosMonitor::segundos_ate_proxima($em->(2)), 3600, '02:00 → daqui a 1 h';
  is EduMaps::Task::DadosAbertosMonitor::segundos_ate_proxima($em->(3)), 86400, 'às 03:00 → amanhã';
}

$limpa->();
done_testing;
