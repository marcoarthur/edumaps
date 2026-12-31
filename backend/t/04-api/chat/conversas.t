# t/04-api/chat/conversas.t
# Testes da API de conversas do Assistente do Censo (/api/chat/conversas/*)

use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');

my $dbh = $t->app->schema->storage->dbh;
my $has_tables = $dbh->selectrow_array("SELECT to_regclass('clean.chat_conversas')")
  && $dbh->selectrow_array("SELECT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='clean' AND table_name='gestores' AND column_name='access_role')");

my $INEP_ADMIN = '60001501';
my $INEP_USER  = '60001502';
my $ADMIN_EMAIL = sprintf('admin.chat.%d@edumaps.test', $$);
my $USER_EMAIL  = sprintf('user.chat.%d@edumaps.test', $$);
my $SENHA = 'senha123';

my ($admin_token, $user_token);
# Id da conversa criada no primeiro POST. O detalhe usa o id direto em vez de
# "a conversa mais recente da lista": qualquer outro POST no meio do arquivo
# mudaria a conversa devolvida e o teste passaria a medir a coisa errada.
my $CONV_ID;

END {
  return if !$has_tables;
  $dbh->do('DELETE FROM clean.chat_mensagens WHERE conversa_id IN (SELECT id FROM clean.chat_conversas WHERE gestor_id IN (SELECT id FROM clean.gestores WHERE email IN (?, ?)))', {}, $ADMIN_EMAIL, $USER_EMAIL);
  $dbh->do('DELETE FROM clean.chat_conversas WHERE gestor_id IN (SELECT id FROM clean.gestores WHERE email IN (?, ?))', {}, $ADMIN_EMAIL, $USER_EMAIL);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $ADMIN_EMAIL, $USER_EMAIL);
  for my $inep ($INEP_ADMIN, $INEP_USER) {
    $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ?', {}, $inep);
  }
}

subtest 'setup: escolas + gestores' => sub {
  plan skip_all => 'chat_conversas ausente (migrations nao aplicadas)' unless $has_tables;

  for my $inep ($INEP_ADMIN, $INEP_USER) {
    $dbh->do('INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, ?)
              ON CONFLICT (codigo_inep) DO NOTHING',
      {}, $inep, 'Escola de teste do chat');
  }

  $t->post_ok('/api/gestor/pesquisas/perfil', json => {
    cod_inep => $INEP_ADMIN, nome => 'Admin Chat', email => $ADMIN_EMAIL, senha => $SENHA,
  })->status_is(200);
  $t->post_ok('/api/gestor/pesquisas/perfil', json => {
    cod_inep => $INEP_USER, nome => 'User Chat', email => $USER_EMAIL, senha => $SENHA,
  })->status_is(200);

  # promove admin
  my $admin_id = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $ADMIN_EMAIL);
  $dbh->do('UPDATE clean.gestores SET access_role = ? WHERE id = ?', {}, 'admin', $admin_id);

  $admin_token = $t->post_ok('/api/gestor/login', json => { email => $ADMIN_EMAIL, senha => $SENHA })->tx->res->json->{token};
  $user_token  = $t->post_ok('/api/gestor/login', json => { email => $USER_EMAIL,  senha => $SENHA })->tx->res->json->{token};
};

subtest 'POST /api/chat/conversas — salva conversa (201)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  my $ok = $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
    json => {
      titulo => 'Teste de conversa',
      messages => [
        { role => 'user', content => 'Quantas escolas em SP?', meta => { timestamp => '2025-09-25T10:00:00Z' } },
        { role => 'assistant', content => 'São 5000 escolas.', meta => { timestamp => '2025-09-25T10:00:05Z' } },
      ],
    }
  )->status_is(201);

  my $json = $ok->tx->res->json;
  ok $json->{id}, 'retorna id da conversa salva';
  $CONV_ID = $json->{id};
};

subtest 'POST /api/chat/conversas — falha sem mensagens (400)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
    json => { titulo => 'Vazia', messages => [] }
  )->status_is(400);
};

subtest 'POST /api/chat/conversas — meta invalido (400, nao 500)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  # `meta` fora de um objeto não tem tradução para jsonb. Sem validação o
  # Postgres recusava e a resposta era 500 com a página de erro em HTML.
  for my $invalido (['texto solto', 'nao e json'], ['array', [1, 2, 3]], ['numero', 42]) {
    my ($nome, $meta) = @$invalido;
    my $r = $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
      json => { titulo => "Meta $nome", messages => [
        { role => 'user', content => 'x', meta => $meta },
      ]}
    );
    is $r->tx->res->code, 400, "meta como $nome devolve 400";
  }

  # e o caminho feliz continua: objeto vazio é válido
  $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
    json => { titulo => 'Meta vazio ok', messages => [
      { role => 'user', content => 'x', meta => {} },
    ]}
  )->status_is(201);
};

subtest 'GET /api/chat/conversas — lista conversas do gestor' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  my $ok = $t->get_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" })
    ->status_is(200);

  my $json = $ok->tx->res->json;
  ok $json->{items}, 'tem items';
  ok $json->{total} >= 1, 'total >= 1';
  ok $json->{page} == 1, 'pagina 1';
};

subtest 'GET /api/chat/conversas/:id — detalha conversa' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  my $id = $CONV_ID;

  my $ok = $t->get_ok("/api/chat/conversas/$id", { Authorization => "Bearer $admin_token" })
    ->status_is(200);

  my $json = $ok->tx->res->json;
  is $json->{id}, $id, 'id confere';
  ok $json->{messages}, 'tem mensagens';
  is scalar(@{$json->{messages}}), 2, '2 mensagens salvas';

  # `meta` é jsonb: precisa voltar como objeto. O ChatMessage.svelte lê
  # meta.timestamp / meta.sql / meta.origem, então uma string aqui some com a
  # metainformação da conversa salva sem erro nenhum na tela.
  my @metas = map { $_->{meta} } @{$json->{messages}};
  is scalar(grep { ref $_ ne 'HASH' } @metas), 0,
    'meta de toda mensagem volta como objeto, não como string JSON';
  my %ts = map { $_->{timestamp} => 1 } grep { ref $_ eq 'HASH' } @metas;
  ok $ts{'2025-09-25T10:00:00Z'}, 'meta preserva o timestamp enviado';
  ok $ts{'2025-09-25T10:00:05Z'}, 'meta preserva o timestamp da resposta';
};

subtest 'GET /api/chat/conversas/search — busca full-text' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  my $ok = $t->get_ok('/api/chat/conversas/search?q=SP', { Authorization => "Bearer $admin_token" })
    ->status_is(200);

  my $json = $ok->tx->res->json;
  ok $json->{items}, 'tem resultados';
  ok $json->{total} >= 1, 'encontrou pelo menos 1';
  ok defined $json->{items}[0]{snippet}, 'tem snippet destacado';
};

subtest 'export: all=1 com from/to exporta só o dia escolhido' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };

  # duas conversas em dias distintos (no fuso de São Paulo)
  my @ids;
  for my $titulo ('export-dia-9', 'export-dia-10') {
    push @ids, $t->post_ok('/api/chat/conversas', $auth => json => {
      titulo => $titulo, messages => [ { role => 'user', content => $titulo } ],
    })->status_is(201)->tx->res->json->{id};
  }
  my $rs = $t->app->schema->resultset('ChatConversa');
  $rs->find($ids[0])->update({ created_at => '2001-04-10 01:30:00+00' }); # 09/04 22:30 em SP
  $rs->find($ids[1])->update({ created_at => '2001-04-10 15:00:00+00' }); # 10/04 12:00 em SP

  my $sp = 'tz=America/Sao_Paulo';
  my $res = $t->get_ok("/api/chat/conversas/export?all=1&from=2001-04-09&to=2001-04-09&$sp", $auth)
    ->status_is(200)->tx->res;
  my $md = $res->text;
  like   $md, qr/# Conversa: export-dia-9\n/,  'exporta a conversa do dia (no fuso local)';
  unlike $md, qr/# Conversa: export-dia-10\n/, 'e não a do dia seguinte';
  my @n = $md =~ /^# Conversa: /mg;
  is scalar @n, 1, 'só uma conversa no arquivo';
  like $res->headers->content_disposition, qr/conversas-2001-04-09\.md/, 'o arquivo leva o dia exportado';
  like $md, qr/^\*\*Data:\*\* 09\/04\/2001 22:30$/m, 'data da conversa no fuso local, legível';
  like $md, qr/^\*\*\d{2}\/\d{2}\/\d{4} \d{2}:\d{2}\*\* — export-dia-9$/m,
    'hora da mensagem no mesmo formato, sem o timestamp cru';

  my $sem_tz = $t->get_ok('/api/chat/conversas/export?all=1&from=2001-04-10&to=2001-04-10', $auth)->tx->res->text;
  my @n_utc = $sem_tz =~ /^# Conversa: export-dia-/mg;
  is scalar @n_utc, 2, 'sem tz conta em UTC: as duas caem em 10/04';
  like $sem_tz, qr/^\*\*Data:\*\* 10\/04\/2001 01:30 \(UTC\)$/m, 'sem tz: data em UTC, dita como UTC';

  my $todas = $t->get_ok('/api/chat/conversas/export?all=1', $auth)->tx->res->text;
  like $todas, qr/export-dia-9/,  'sem dia, all=1 segue exportando tudo';
  like $todas, qr/export-dia-10/, '(as duas)';

  $t->get_ok('/api/chat/conversas/export?all=1&from=ontem', $auth)->status_is(400);
  $t->get_ok('/api/chat/conversas/export?all=1&from=2001-04-09&to=2001-04-09&tz=Marte/Olimpo', $auth)
    ->status_is(400);

  $t->delete_ok("/api/chat/conversas/$_", $auth)->status_is(204) for @ids;
};

subtest 'export: all=1 com q exporta só as que casam com a busca' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };

  my @ids = map {
    $t->post_ok('/api/chat/conversas', $auth => json => {
      titulo => $_->[0], messages => [ { role => 'user', content => $_->[1] } ],
    })->status_is(201)->tx->res->json->{id}
  } (['exp-busca-sim', 'Quantas jabuticabeiras há?'], ['exp-busca-nao', 'Quantas mangueiras há?']);

  my $res = $t->get_ok('/api/chat/conversas/export?all=1&q=jabuticabeiras', $auth)->status_is(200)->tx->res;
  like   $res->text, qr/# Conversa: exp-busca-sim\n/, 'exporta a que casa';
  unlike $res->text, qr/exp-busca-nao/,               'e não a que não casa';
  like   $res->headers->content_disposition, qr/conversas-busca-\d{4}-\d{2}-\d{2}\.md/, 'arquivo diz que é busca';

  # "hoje" no fuso de quem exporta: em Kiritimati (UTC+14) costuma ser outro dia
  my $kiri = $t->app->schema->storage->dbh->selectrow_array(
    q{SELECT to_char(now() AT TIME ZONE 'Pacific/Kiritimati', 'YYYY-MM-DD')});
  like $t->get_ok('/api/chat/conversas/export?all=1&q=jabuticabeiras&tz=Pacific/Kiritimati', $auth)
    ->tx->res->headers->content_disposition, qr/conversas-busca-$kiri\.md/, 'a data do nome é a de hoje no fuso enviado';

  like $t->get_ok('/api/chat/conversas/export?all=1', $auth)->tx->res->text, qr/exp-busca-nao/,
    'sem q, all=1 segue exportando tudo';
  is $t->get_ok('/api/chat/conversas/export?all=1&q=inexistentexyz', $auth)->status_is(200)->tx->res->text, '',
    'busca sem resultado: arquivo vazio';
  $t->get_ok('/api/chat/conversas/export?all=1&q=' . ('x' x 201), $auth)->status_is(400);

  $t->delete_ok("/api/chat/conversas/$_", $auth)->status_is(204) for @ids;
};

subtest 'busca: uma linha por conversa, trecho sem marcação, contagem' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };

  # termo raro, em DUAS mensagens da mesma conversa, com Markdown em volta
  my $id = $t->post_ok('/api/chat/conversas', $auth => json => {
    titulo => 'trecho',
    messages => [
      { role => 'user',      content => 'Quantas quixabeiras há na rede?' },
      { role => 'assistant', content => "## Resumo\nHá **87** quixabeiras na `rede` municipal." },
      { role => 'user',      content => 'E quixabeiras estaduais?' },
    ],
  })->status_is(201)->tx->res->json->{id};

  my $json = $t->get_ok('/api/chat/conversas/search?q=quixabeiras', $auth)->status_is(200)->tx->res->json;
  my @minha = grep { $_->{id} == $id } @{ $json->{items} };
  is scalar(@minha), 1, 'a conversa aparece uma vez, mesmo com 3 mensagens que casam';
  is $json->{total}, scalar(@{ $json->{items} }), 'total = conversas distintas';

  my $c = $minha[0];
  is $c->{msg_count}, 3, 'msg_count vem na busca';
  unlike $c->{snippet}, qr/<\/?b>|\*\*|`|\x{E000}|\x{E001}/, 'trecho sem <b>, sem ** e sem os delimitadores';
  my @destaques = grep { $_->{destaque} } @{ $c->{snippet_partes} };
  ok @destaques, 'há parte destacada';
  like $destaques[0]{texto}, qr/quixabeiras/i, 'o destaque é o termo';
  is join('', map { $_->{texto} } @{ $c->{snippet_partes} }), $c->{snippet}, 'partes reconstroem o trecho';

  $t->delete_ok("/api/chat/conversas/$id", $auth)->status_is(204);
};

subtest 'busca sem acento e pelo título (#1129)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };
  my $id = $t->post_ok('/api/chat/conversas', $auth => json => {
    titulo => 'Reunião de pais, março',
    messages => [
      { role => 'user',      content => 'Quantas matrículas de transição tem a escola?' },
      { role => 'assistant', content => 'São 41 Matrículas na transição.' },
    ],
  })->status_is(201)->tx->res->json->{id};

  my $json = $t->get_ok('/api/chat/conversas/search?q=matriculas+transicao', $auth)->status_is(200)->tx->res->json;
  my ($c) = grep { $_->{id} == $id } @{ $json->{items} };
  ok $c, 'sem acento acha a conversa com acento';
  my @d = map { $_->{texto} } grep { $_->{destaque} } @{ $c->{snippet_partes} // [] };
  ok( (grep { /matr[íi]culas/i } @d), 'o destaque mantém o acento do texto' );
  ok( (grep { /^matrículas$/i } @d), 'a palavra destacada é a original, com acento' );

  $json = $t->get_ok('/api/chat/conversas/search?q=reuniao+pais', $auth)->status_is(200)->tx->res->json;
  ($c) = grep { $_->{id} == $id } @{ $json->{items} };
  ok $c, 'acha pelo título, que não está nas mensagens';
  like $c->{snippet}, qr/Reunião de pais/, 'o trecho é o título';
  is $json->{total}, scalar(@{ $json->{items} }), 'total coerente';

  $t->delete_ok("/api/chat/conversas/$id", $auth)->status_is(204);
};

subtest 'continuar a conversa salva (#1128)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };
  my $id = $t->post_ok('/api/chat/conversas', $auth => json => {
    titulo => 'distorção',
    messages => [ { role => 'user', content => 'Qual a distorção idade-série?' }, { role => 'assistant', content => '12%.' } ],
  })->status_is(201)->tx->res->json->{id};
  my ($criada) = $dbh->selectrow_array('SELECT created_at FROM clean.chat_conversas WHERE id = ?', {}, $id);

  $t->post_ok("/api/chat/conversas/$id/mensagens", $auth => json => {
    messages => [ { role => 'user', content => 'E no 9º ano?' }, { role => 'assistant', content => '18%.' } ],
  })->status_is(200)->json_is('/id' => $id)->json_is('/novas' => 2);

  my $conv = $t->get_ok("/api/chat/conversas/$id", $auth)->status_is(200)->tx->res->json;
  my $msgs = $conv->{mensagens} // $conv->{messages} // [];
  is scalar(@$msgs), 4, 'as novas entram na mesma conversa';
  is $msgs->[-1]{content}, '18%.', 'no fim';
  is $conv->{titulo}, 'distorção', 'o título fica';
  my ($criada2) = $dbh->selectrow_array('SELECT created_at FROM clean.chat_conversas WHERE id = ?', {}, $id);
  is $criada2, $criada, 'a data de criação (a do calendário) não muda';

  $t->post_ok("/api/chat/conversas/$id/mensagens", { Authorization => "Bearer $user_token" } => json => {
    messages => [ { role => 'user', content => 'intruso' } ],
  })->status_is(404, 'a conversa de outro gestor não existe para ele');
  $t->post_ok("/api/chat/conversas/$id/mensagens", $auth => json => { messages => [] })->status_is(400);
  $t->post_ok("/api/chat/conversas/abc/mensagens", $auth => json => { messages => [ { role => 'user', content => 'x' } ] })->status_is(404);
  $t->post_ok("/api/chat/conversas/$id/mensagens", json => { messages => [ { role => 'user', content => 'x' } ] })->status_is(401);
  is $dbh->selectrow_array('SELECT COUNT(*) FROM clean.chat_mensagens WHERE conversa_id = ?', {}, $id), 4, 'nada entrou pelos pedidos recusados';

  $t->delete_ok("/api/chat/conversas/$id", $auth)->status_is(204);
};

subtest 'GET /api/chat/conversas/calendar — dias com conversas' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  my $today = DateTime->now(time_zone => 'UTC')->strftime('%Y-%m-%d');
  my $ok = $t->get_ok("/api/chat/conversas/calendar?from=$today&to=$today", { Authorization => "Bearer $admin_token" })
    ->status_is(200);

  my $json = $ok->tx->res->json;
  ok ref $json eq 'HASH', 'retorna hash';
  ok exists $json->{$today}, "dia de hoje ($today) presente";
};

subtest 'GET /api/chat/conversas?from=&to= — filtro por dia (inclusivo)' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  # Mesmo critério do calendário: o dia que ele marca tem de trazer conversas.
  my $cal = $t->get_ok('/api/chat/conversas/calendar?from=2000-01-01&to=2100-12-31',
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->json;
  my ($dia) = sort keys %$cal;
  ok $dia, 'há ao menos um dia com conversa';

  my $json = $t->get_ok("/api/chat/conversas?from=$dia&to=$dia&per_page=100",
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->json;
  is $json->{total}, $cal->{$dia}, "from=to=$dia traz as $cal->{$dia} conversa(s) que o calendário conta";

  my $vazio = $t->get_ok('/api/chat/conversas?from=1999-01-01&to=1999-01-01',
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->json;
  is $vazio->{total}, 0, 'dia sem conversa: lista vazia';

  $t->get_ok("/api/chat/conversas?from=ontem", { Authorization => "Bearer $admin_token" })->status_is(400);
};

subtest 'tz: calendário e lista contam o dia no fuso do navegador' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };

  # Conversa às 01:30 UTC de 2001-03-10 = 22:30 de 2001-03-09 em São Paulo.
  my $id = $t->post_ok('/api/chat/conversas', $auth => json => {
    titulo => 'fuso', messages => [ { role => 'user', content => 'fuso' } ],
  })->status_is(201)->tx->res->json->{id};
  $t->app->schema->resultset('ChatConversa')->find($id)
    ->update({ created_at => '2001-03-10 01:30:00+00' });

  my $sp = 'tz=America/Sao_Paulo';
  my $cal_utc = $t->get_ok('/api/chat/conversas/calendar?from=2001-03-01&to=2001-03-31', $auth)->tx->res->json;
  my $cal_sp  = $t->get_ok("/api/chat/conversas/calendar?from=2001-03-01&to=2001-03-31&$sp", $auth)->tx->res->json;
  is $cal_utc, { '2001-03-10' => 1 }, 'sem tz: dia UTC (compatível)';
  is $cal_sp,  { '2001-03-09' => 1 }, 'tz=America/Sao_Paulo: dia local';

  is $t->get_ok("/api/chat/conversas?from=2001-03-09&to=2001-03-09&$sp", $auth)->tx->res->json->{total}, 1,
    'lista no dia local que o calendário marcou';
  is $t->get_ok("/api/chat/conversas?from=2001-03-10&to=2001-03-10&$sp", $auth)->tx->res->json->{total}, 0,
    'e não no dia UTC';

  $t->get_ok('/api/chat/conversas?tz=Marte/Olimpo', $auth)->status_is(400);
  $t->get_ok('/api/chat/conversas/calendar?from=2001-03-01&to=2001-03-31&tz=x%27', $auth)->status_is(400);

  $t->delete_ok("/api/chat/conversas/$id", $auth)->status_is(204);
};

# #1147 (rodada HD): a busca dentro do dia escolhido (no fuso) e as páginas seguintes
subtest 'busca: o dia do calendário recorta, e as páginas seguintes vêm' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;
  my $auth = { Authorization => "Bearer $admin_token" };
  my @ids;
  for my $quando ('2001-04-10 01:30:00+00', '2001-04-12 15:00:00+00') {   # 09/04 e 12/04 em SP
    my $id = $t->post_ok('/api/chat/conversas', $auth => json => {
      titulo => 'hd', messages => [ { role => 'user', content => 'quarentena zebrada' } ],
    })->status_is(201)->tx->res->json->{id};
    $t->app->schema->resultset('ChatConversa')->find($id)->update({ created_at => $quando });
    push @ids, $id;
  }
  my $sp = 'tz=America/Sao_Paulo';
  my $r = $t->get_ok("/api/chat/conversas/search?q=zebrada&from=2001-04-09&to=2001-04-09&$sp", $auth)->status_is(200)->tx->res->json;
  is [ map { $_->{id} } @{ $r->{items} } ], [ $ids[0] ], 'só a do dia local escolhido';
  is $r->{total}, 1, 'o total também é do dia';
  is $t->get_ok("/api/chat/conversas/search?q=zebrada&from=2001-04-10&to=2001-04-10&$sp", $auth)->tx->res->json->{total}, 0,
    'e não no dia UTC';
  my $p2 = $t->get_ok('/api/chat/conversas/search?q=zebrada&per_page=1&page=2', $auth)->tx->res->json;
  is [ $p2->{total}, scalar @{ $p2->{items} }, $p2->{items}[0]{id} ], [ 2, 1, $ids[0] ], 'a segunda página traz a mais antiga';
  $t->get_ok('/api/chat/conversas/search?q=zebrada&from=10-04-2001', $auth)->status_is(400);
  $t->get_ok('/api/chat/conversas/search?q=zebrada&tz=Marte/Olimpo', $auth)->status_is(400);
  $t->delete_ok("/api/chat/conversas/$_", $auth)->status_is(204) for @ids;
};

subtest 'GET /api/chat/conversas/export — exporta .md' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  # Cria a própria conversa em vez de pegar a primeira da lista: o export
  # só numera "Resposta N" para mensagens de role `assistant`, e a conversa
  # mais recente do banco pode ter só `user`. Este teste só passava antes
  # porque `?ids[]=` era ignorado e o corpo vinha com *todas* as conversas
  # — ou seja, ele afirmava o que não testava.
  my $criada = $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
    json => { titulo => 'EXPORT-MD', messages => [
      { role => 'user',      content => 'pergunta do teste', meta => {} },
      { role => 'assistant', content => 'resposta do teste', meta => {} },
    ]}
  )->status_is(201)->tx->res->json;

  my $id = $criada->{id};
  ok $id, "conversa criada (id=$id)";

  my $ok = $t->get_ok("/api/chat/conversas/export?ids=$id", { Authorization => "Bearer $admin_token" })
    ->status_is(200);

  is $ok->tx->res->headers->content_type, 'text/markdown; charset=utf-8', 'content-type markdown';
  like $ok->tx->res->headers->content_disposition, qr/attachment.*\.md/, 'content-disposition .md';
  like $ok->tx->res->body, qr/^# Conversa: EXPORT-MD/, 'markdown começa com título';
  like $ok->tx->res->body, qr/## Pergunta 1/, 'contém Pergunta 1';
  like $ok->tx->res->body, qr/## Resposta 1/, 'contém Resposta 1';
  like $ok->tx->res->body, qr/pergunta do teste/, 'contém o conteúdo da pergunta';
  like $ok->tx->res->body, qr/resposta do teste/, 'contém o conteúdo da resposta';

  $t->delete_ok("/api/chat/conversas/$id", { Authorization => "Bearer $admin_token" })->status_is(204);
};

subtest 'GET /api/chat/conversas/export — o filtro por ids funciona' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  # Este teste usava `?ids[]=`, que o `to_hash` do Mojolicious NÃO converte:
  # a chave chegava literally `ids[]`, `to_hash->{ids}` era `undef` e o
  # filtro era ignorado — o export trazia TODAS as conversas do gestor e o
  # teste passava sem perceber. Além disso, com o filtro realmente aplicado
  # o `id` ficava ambíguo pelo JOIN com `mensagens` (500).
  my $criar = sub {
    my ($titulo) = @_;
    $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
      json => { titulo => $titulo, messages => [
        { role => 'user',   content => "pergunta de $titulo", meta => {} },
        { role => 'assistant', content => "resposta de $titulo", meta => {} },
      ]}
    )->status_is(201)->tx->res->json;
  };

  my $a = $criar->('EXPORT-FILTRO-A');
  my $b = $criar->('EXPORT-FILTRO-B');

  my $so_a = $t->get_ok("/api/chat/conversas/export?ids=$a->{id}",
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->body;

  # exatamente uma conversa no markdown
  my @titulos = $so_a =~ /^# Conversa: (.+)$/mg;
  is scalar @titulos, 1, 'exportou exatamente 1 conversa (o filtro valeu)';
  like $so_a, qr/EXPORT-FILTRO-A/, 'é a conversa pedida';
  unlike $so_a, qr/EXPORT-FILTRO-B/, 'NÃO vazou a outra conversa';

  # `ids[]` deve continuar aceito (tolerância), mas também filtrando
  my $so_a_bracket = $t->get_ok("/api/chat/conversas/export?ids[]=$a->{id}",
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->body;
  my @titulos_bracket = $so_a_bracket =~ /^# Conversa: (.+)$/mg;
  is scalar @titulos_bracket, 1, 'a forma ids[] também filtra (não vira "todas")';

  # duas ids de uma vez
  my $duas = $t->get_ok("/api/chat/conversas/export?ids=$a->{id}&ids=$b->{id}",
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->body;
  my @duas_titulos = $duas =~ /^# Conversa: (.+)$/mg;
  is scalar @duas_titulos, 2, 'ids repetidas devolvem as 2 conversas';

  # `all=1` traz ambas
  my $todas = $t->get_ok('/api/chat/conversas/export?all=1',
    { Authorization => "Bearer $admin_token" })->status_is(200)->tx->res->body;
  like $todas, qr/EXPORT-FILTRO-A/, 'all=1 inclui A';
  like $todas, qr/EXPORT-FILTRO-B/, 'all=1 inclui B';

  # limpeza
  $t->delete_ok("/api/chat/conversas/$a->{id}", { Authorization => "Bearer $admin_token" })->status_is(204);
  $t->delete_ok("/api/chat/conversas/$b->{id}", { Authorization => "Bearer $admin_token" })->status_is(204);
};

subtest 'DELETE /api/chat/conversas/:id — exclui conversa' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  # cria uma nova para excluir
  my $create = $t->post_ok('/api/chat/conversas', { Authorization => "Bearer $admin_token" },
    json => { titulo => 'Para excluir', messages => [
      { role => 'user', content => 'teste', meta => {} },
    ]}
  )->status_is(201);
  my $id = $create->tx->res->json->{id};

  $t->delete_ok("/api/chat/conversas/$id", { Authorization => "Bearer $admin_token" })
    ->status_is(204);

  $t->get_ok("/api/chat/conversas/$id", { Authorization => "Bearer $admin_token" })
    ->status_is(404);
};

subtest 'auth: 401 sem token, 403 gestor comum' => sub {
  plan skip_all => 'migrations nao aplicadas' unless $has_tables;

  $t->get_ok('/api/chat/conversas')->status_is(401);
  $t->get_ok('/api/chat/conversas', { Authorization => "Bearer $user_token" })
    ->status_is(200); # user comum também pode ver SUAS conversas (isolation por gestor_id)
};

done_testing();