# t/02-models/app-config.t
# Testes do modelo de configuração global (Painel de Configuração):
# árvore, leitura/gravação de itens, cifragem de segredos e helper do
# Assistente do Censo. Só roda onde app_config foi aplicada.
use lib qw(t/lib lib);
use Imports;
use ConfigSnapshot;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
ConfigSnapshot::guardar($t->app->schema->storage->dbh, q{%});   # config restaurada no fim
$t->app->log->level('fatal');

my $has_table = $t->app->schema->storage->dbh->selectrow_array(
  "SELECT to_regclass('app_config.items')"
);

my $model = $t->app->model('AppConfig');

my $BACKUP_KEY = $ENV{EDUMAPS_CONFIG_MASTER_KEY};

END {
  if ($has_table) {
    my $dbh = $t->app->schema->storage->dbh;
    $dbh->do('DELETE FROM app_config.items WHERE key LIKE $1', {}, 'integrations.assistant_censo.%');
  }
}

subtest 'defaults: teste marcado' => sub {
  plan skip_all => 'app_config.items ausente (migration nao aplicada)'
    unless $has_table;
  pass 'tabela presente';
};

subtest 'config_tree expõe categorias e folhas' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;

  my $tree = $model->config_tree;
  ok ref($tree->{categories}) eq 'ARRAY', 'categories';
  my @labels = map { $_->{label} } @{ $tree->{categories} };
  is(join(',', @labels), 'Sistema,Integrações,Canais de comunicação,Aparência,Comportamento,Outros',
    'categorias corretas');

  my ($canais) = grep { $_->{key} eq 'canais' } @{ $tree->{categories} };
  ok $canais, 'categoria canais';
  my ($email_grp) = grep { $_->{key} eq 'canais_email' } @{ $canais->{children} };
  ok $email_grp, 'grupo e-mail';
  my ($email_host) = grep { $_->{key} eq 'canais.email.smtp_host' } @{ $email_grp->{children} };
  ok $email_host, 'folha smtp_host';
  is $email_host->{type}, 'text', 'smtp_host é text';
  my ($wa_grp) = grep { $_->{key} eq 'canais_whatsapp' } @{ $canais->{children} };
  ok $wa_grp, 'grupo whatsapp';
  my ($provider) = grep { $_->{key} eq 'canais.whatsapp.provider' } @{ $wa_grp->{children} };
  is $provider->{type}, 'select', 'provider é select';
  is $provider->{options}, [qw(link cloud)], 'opções de provider';
  # A autoinscrição por QR está ativa (#208): as folhas são editáveis no painel,
  # não "Em breve".
  my ($insc_grp) = grep { $_->{key} eq 'canais_inscricao' } @{ $canais->{children} };
  ok $insc_grp, 'grupo autoinscrição';
  is scalar(grep { $_->{enabled} } @{ $insc_grp->{children} }), 4,
    'folhas de canais.inscricao.* habilitadas';

  # Confirmação de posse nas listas (#212): bot público do Telegram e template
  # de confirmação do WhatsApp.
  my ($tg_grp) = grep { $_->{key} eq 'canais_telegram' } @{ $canais->{children} };
  ok $tg_grp, 'grupo telegram (bot público)';
  is $tg_grp->{label}, 'Telegram (bot público)', 'label do grupo';
  my %tg = map { $_->{key} => $_ } @{ $tg_grp->{children} };
  is [sort keys %tg], [map { "canais.telegram.$_" } qw(bot_username enabled recebimento token webhook_secret)],
    'folhas canais.telegram.*';
  is scalar(grep { $_->{enabled} } values %tg), 5, 'folhas do telegram habilitadas';
  is $tg{'canais.telegram.token'}{type}, 'secret', 'token secret';
  ok $tg{'canais.telegram.token'}{sensitive}, 'token sensitive';
  ok $tg{'canais.telegram.webhook_secret'}{sensitive}, 'webhook_secret sensitive';
  is $tg{'canais.telegram.recebimento'}{options}, [qw(polling webhook)], 'opções de recebimento';
  my %wa = map { $_->{key} => $_ } @{ $wa_grp->{children} };
  ok $wa{'canais.whatsapp.template_confirmacao'}, 'folha template_confirmacao';
  is $wa{'canais.whatsapp.template_idioma'}{example}, 'pt_BR', 'idioma exemplo pt_BR';

  my ($integ) = grep { $_->{key} eq 'integracoes' } @{ $tree->{categories} };
  ok $integ, 'categoria integracoes';
  my ($assistente) = grep { $_->{key} eq 'assistant_censo' } @{ $integ->{children} };
  ok $assistente, 'grupo assistant_censo';
  my ($chaves) = grep { $_->{key} eq 'integrations.assistant_censo.api_key' } @{ $assistente->{children} };
  ok $chaves, 'folha chaves';
  is $chaves->{type}, 'secret', 'type secret';
  ok $chaves->{sensitive}, 'sensitive';
  ok $chaves->{enabled}, 'habilitada';
  ok !$chaves->{value}{set}, 'ainda não definida';
  # #815: o provedor, o modelo e a URL saem de "Em breve"; o provedor tem o auto
  my %llm = map { ($_->{key} => $_) } @{ $assistente->{children} };
  ok $llm{"integrations.assistant_censo.$_"}{enabled}, "$_ habilitado" for qw(provider model url);
  is $llm{'integrations.assistant_censo.provider'}{options}, [qw(auto ollama gemini openai groq)], 'as opções do provedor, com o auto';
  is $model->config_validate('integrations.assistant_censo.provider', 'gemini')->{value}, 'gemini', 'gemini válido';
  ok $model->config_validate('integrations.assistant_censo.provider', 'claude')->{error}, 'provedor fora da lista recusado';
};

subtest 'is_config_key' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;
  ok $model->is_config_key('integrations.assistant_censo.api_key'), 'api_key conhecida';
  ok !$model->is_config_key('foo.bar'), 'chave desconhecida';
};

subtest 'gravar segredo (cifrado) e ler mascarado' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;
  local $ENV{EDUMAPS_CONFIG_MASTER_KEY} = 'chave-mestra-de-teste-12345';

  my $ok = $model->config_put('integrations.assistant_censo.api_key', 'sk-teste-1234567890', 'admin@edumaps.test');
  ok $ok, 'gravou segredo';

  my $item = $model->config_item('integrations.assistant_censo.api_key');
  is ref($item->{value}), 'HASH', 'valor é envelope';
  ok $item->{value}{set}, 'set=1';
  ok !exists $item->{value}{plaintext}, 'plaintext nunca presente';
  is $item->{updated_by}, 'admin@edumaps.test', 'auditoria updated_by';

  # no banco, o segredo está cifrado (não é o plaintext).
  my $row = $t->app->schema->storage->dbh->selectrow_hashref(
    'SELECT ENCODE(secret, \'hex\') AS secret, sensitive, secret_key_version FROM app_config.items WHERE key = ?',
    {}, 'integrations.assistant_censo.api_key',
  );
  ok defined $row->{secret} && length $row->{secret} > 0, 'secret bytea não vazio';
  ok $row->{sensitive}, 'sensitive=TRUE no banco';
  is $row->{secret_key_version}, 1, 'secret_key_version 1';
  ok index($row->{secret}, 'sk-teste-') == -1, 'ciphertext não contém o plaintext';
};

subtest 'gravar EXIGE master key' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;
  local $ENV{EDUMAPS_CONFIG_MASTER_KEY};
  delete $ENV{EDUMAPS_CONFIG_MASTER_KEY};

  my $died = eval {
    $model->config_put('integrations.assistant_censo.api_key', 'sk-teste-1234567890', 'a@b');
    0;
  };
  ok !defined $died, 'config_put falha (croak) sem master key';
};

subtest 'config_validate valida por tipo' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;
  is $model->config_validate('integrations.assistant_censo.api_key', 'curta')->{error},
    'A chave não pode ser vazia.', 'chave curta rejeitada';
  ok !$model->config_validate('integrations.assistant_censo.api_key', 'sk-teste-muito-longa')->{error},
    'chave válida aceita';
  is $model->config_validate('behavior.default_ano', 'abc')->{error},
    'O valor deve ser um número inteiro.', 'ano deve ser número';
  is $model->config_validate('behavior.default_ano', '2025')->{value}, 2025, 'ano numérico';
  is $model->config_validate('appearance.theme', 'neon')->{error},
    'Opção inválida para este item.', 'tema inválido';
  # Bot Telegram
  is $model->config_validate('integrations.bot_telegram.enabled', 'true')->{value}, 1, 'boolean true normalizado';
  is $model->config_validate('integrations.bot_telegram.enabled', 'false')->{value}, 0, 'boolean false normalizado';
  ok $model->config_validate('integrations.bot_telegram.allowed_actions', ['ingest_stall'])->{ok}, 'multiselect aceita ação válida';
  is $model->config_validate('integrations.bot_telegram.allowed_actions', 'bad')->{error},
    'O valor deve ser uma lista de ações.', 'multiselect rejeita string';
};

subtest 'chat_llm_config: só campos definidos' => sub {
  plan skip_all => 'app_config.items ausente' unless $has_table;
  local $ENV{EDUMAPS_CONFIG_MASTER_KEY} = 'chave-mestra-de-teste-12345';

  $t->app->schema->storage->dbh->do(
    'DELETE FROM app_config.items WHERE key = ?', {}, 'integrations.assistant_censo.api_key');

  my $cfg = $model->chat_llm_config;
  ok !exists $cfg->{api_key}, 'sem api_key quando nada foi definido';

  $model->config_put('integrations.assistant_censo.api_key', 'sk-teste-1234567890', 'a@b');
  $cfg = $model->chat_llm_config;
  is $cfg->{api_key}, 'sk-teste-1234567890', 'api_key definido (descriptografado)';

  my $cfg2 = $t->app->model('AppConfig')->chat_llm_config;
  is $cfg2->{api_key}, 'sk-teste-1234567890', 'config persistida (nova instância do model)';
};

subtest '#1055: os servidores do Overpass (osm_config)' => sub {
  my $P = 'https://overpass-api.de/api/interpreter';
  $t->app->schema->storage->dbh->do(q{DELETE FROM app_config.items WHERE key = 'integrations.osm.overpass_urls'});
  is $model->osm_config->{overpass_urls}, [$P], 'sem config: o servidor de sempre';
  $model->config_put('integrations.osm.overpass_urls',
    'https://b.exemplo.test/api/interpreter, http://inseguro.exemplo.test/api ftp://x  https://b.exemplo.test/api/interpreter;https://c.exemplo.test/api/interpreter',
    'admin@edumaps.test');
  is $model->osm_config->{overpass_urls},
    ['https://b.exemplo.test/api/interpreter', 'https://c.exemplo.test/api/interpreter'],
    'em ordem, só https, sem repetição';
  $model->config_put('integrations.osm.overpass_urls', join(' ', map { "https://s$_.exemplo.test/i" } 1 .. 7), 'admin@edumaps.test');
  is scalar @{ $model->osm_config->{overpass_urls} }, 5, 'até 5';
  $model->config_put('integrations.osm.overpass_urls', 'nada válido aqui', 'admin@edumaps.test');
  is $model->osm_config->{overpass_urls}, [$P], 'nada válido: o servidor de sempre';
};

$ENV{EDUMAPS_CONFIG_MASTER_KEY} = $BACKUP_KEY if defined $BACKUP_KEY;

done_testing;