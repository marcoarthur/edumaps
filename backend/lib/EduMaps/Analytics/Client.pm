package EduMaps::Analytics::Client;
use utf8;
use Mojo::Base -base, -signatures;
use Mojo::UserAgent;
use Mojo::JSON;
use Mojo::Util;
use Mojo::Parameters;
use JSON::PP;
use Carp qw(croak);
use Scalar::Util qw(blessed);

# Versão do perfil da escola: regra dos sinais (#421) e rótulos (#431). Espelha
# PROFILE_REGRA_SINAIS do edumapsr e entra na chave do cache do perfil.
our $PERFIL_REGRA_SINAIS = 9;  # 9: concursados sem comparação na privada (#527); 8: vazios (#524)

has [qw(url timeout source_version cache_enabled app)];
has ua => sub {
  Mojo::UserAgent->new(inactivity_timeout => shift->timeout);
};

# Prefixos de análise cuja resposta é pequena o bastante para o cache
# compartilhado. Similaridade (gower_similarity) retorna O(n²) pares e
# NUNCA entra no cache — só é persistida em analytics.similarity_pairs.
my %CACHEABLE_PREFIX = (
  cluster_      => 1,
  city_summary  => 1,
  chat_         => 1,
  report_       => 1,
);

sub new ($class, %args) {
  my $self = $class->SUPER::new(%args);
  $self->ua(Mojo::UserAgent->new(inactivity_timeout => $self->timeout));
  return $self;
}

# ---------------------------------------------------------------------------
# Métodos públicos
# ---------------------------------------------------------------------------

sub run_cluster ($self, $args) {
  my $analysis = 'cluster_' . ($args->{parameters}{algorithm} // 'kmeans');
  # #427: com run_id, a execução é guardada pelo motor R e não pode vir do
  # cache (o cache devolveria o resultado sem gravar as atribuições).
  my $run_id = $args->{run_id};
  $self->_run('cluster', {
    (defined $run_id ? (run_id => $run_id) : ()),
    schema        => $args->{schema},
    table_name    => $args->{table_name},
    id_column     => $args->{id_column},
    features      => $args->{features},
    filter        => $args->{filter},
    parameters    => $args->{parameters} // {},
    output_schema => $args->{output_schema},
  }, $analysis, {
    cacheable => defined $run_id ? 0 : 1,
    cache_params => {
      schema     => $args->{schema},
      table_name => $args->{table_name},
      id_column  => $args->{id_column},
      features   => $args->{features},
      filter     => $args->{filter},
      parameters => $args->{parameters} // {},
    },
  });
}

sub run_summary ($self, $args) {
  $self->_run('summary', {
    codigo_ibge => $args->{codigo_ibge},
    schema      => $args->{schema},
    parameters  => $args->{parameters} // {},
  }, 'city_summary', {
    cacheable => 1,
    cache_params => {
      codigo_ibge => $args->{codigo_ibge},
      schema      => $args->{schema},
      parameters  => $args->{parameters} // {},
    },
  });
}

sub run_similarity ($self, $args) {
  $self->_run('similarity', {
    data      => $args->{data},
    variables => $args->{variables} // {},
  }, 'gower_similarity', { cacheable => 0 });
}

sub run_school_profile ($self, $args) {
  $self->_run('school_profile', {
    co_entidade          => $args->{co_entidade},
    schema               => $args->{schema},
    include_inactive     => $args->{include_inactive},
    clusters             => $args->{clusters},
    similarity_threshold => $args->{similarity_threshold},
    output_schema        => $args->{output_schema},
  }, 'school_profile', {
    cacheable => 1,
    cache_params => {
      co_entidade          => $args->{co_entidade},
      schema               => $args->{schema},
      include_inactive     => $args->{include_inactive},
      clusters             => $args->{clusters},
      similarity_threshold => $args->{similarity_threshold},
      # #421: versão da regra dos sinais de atenção (PROFILE_REGRA_SINAIS no
      # edumapsr). Mudou a regra, muda a chave: o perfil em cache com a
      # regra antiga deixa de ser servido.
      regra_sinais         => $PERFIL_REGRA_SINAIS,
    },
  });
}

sub run_school_evolution ($self, $args = {}) {
  $self->_run('school_evolution', {
    co_entidade => $args->{co_entidade},
    schema      => $args->{schema},
  }, 'school_evolution', {
    cacheable => 1,
    cache_params => {
      co_entidade => $args->{co_entidade},
      schema      => $args->{schema},
      # #485: SAEB por etapa e sem variação com uma edição; muda a chave.
      versao      => 2,
    },
  });
}

sub run_network_profile ($self, $args = {}) {
  $self->_run('network_profile', {
    codigo_ibge    => $args->{codigo_ibge},
    tp_dependencia => $args->{tp_dependencia},
    schema         => $args->{schema},
    output_schema  => $args->{output_schema},
  }, 'network_profile', {
    cacheable => 1,
    cache_params => {
      codigo_ibge    => $args->{codigo_ibge},
      tp_dependencia => $args->{tp_dependencia},
      schema         => $args->{schema},
      # #479: o perfil da rede passou a trazer n_com_valor e as edições;
      # #483: IDEB e SAEB por etapa. Mudou o formato, muda a chave (o cache
      # antigo deixa de ser servido). #497: a rede filtrada contra a mesma
      # rede no Brasil e os grupos pelos níveis do INSE do INEP. #522: o
      # rótulo "sem formação continuada" no lugar de "sem especialização".
      # #524: concursados vazios nas privadas.
      versao         => 6,
    },
  });
}

sub run_school_profile_reference ($self, $args = {}) {
  $self->_run('school_profile/reference', {
    nu_ano_censo  => $args->{nu_ano_censo},
    schema        => $args->{schema},
    output_schema => $args->{output_schema},
  }, 'school_profile_reference', { cacheable => 0 });
}

sub run_school_profile_cluster ($self, $args = {}) {
  $self->_run('school_profile/cluster', {
    nu_ano_censo  => $args->{nu_ano_censo},
    schema        => $args->{schema},
    output_schema => $args->{output_schema},
  }, 'school_profile_cluster', { cacheable => 0 });
}

sub run_school_profile_batch ($self, $args = {}) {
  $self->_run('school_profile/batch', {
    scope         => $args->{scope},
    co_municipio  => $args->{co_municipio},
    sg_uf         => $args->{sg_uf},
    limit         => $args->{limit},
    schema        => $args->{schema},
    output_schema => $args->{output_schema},
  }, 'school_profile_batch', { cacheable => 0 });
}

# Refresh do IVET materializado (#296): mede o painel nacional no edumapsr
# e faz upsert em analytics.ivet_escola. Job pesado — só pela task
# refresh_ivet (fila analytics), nunca em requisição HTTP. O painel roda em
# minutos sem resposta parcial, então o UA desta chamada recebe um
# inactivity_timeout próprio (1h), maior que o default de 300s.
sub run_ivet_refresh ($self, $args = {}) {
  $self->_run('ivet/refresh', {
    censo_ano => $args->{censo_ano},
    raio_m    => $args->{raio_m},
  }, 'ivet_refresh', { cacheable => 0, inactivity_timeout => 3600 });
}

# #801 (DU-05): a contagem dos nascidos vivos de UM arquivo .dbc do SINASC.
# O R baixa, conta por município, ano e mês e apaga o arquivo; a resposta é
# só a contagem. Um arquivo nacional leva minutos: timeout próprio (30 min).
sub run_sinasc_contagens ($self, $url) {
  $self->_run('sinasc/contagens', { url => "$url" }, 'sinasc_contagens', { cacheable => 0, inactivity_timeout => 1800 });
}

# #839: os embeddings (bge-m3) de uma lista de textos. Devolve
# {modelo, provider, motivo, dim, vetores}; sem provedor, o serviço responde
# 503 com o motivo.
# `local_apenas`: só o Ollama local (o texto da ação sem o Painel liberar).
sub run_normas_embed ($self, $textos, $opts = {}) {
  $self->_run('normas/embed', { textos => [ map {"$_"} @$textos ], ($opts->{local_apenas} ? (local_apenas => Mojo::JSON::true) : ()) },
    'normas_embed', { cacheable => 0, inactivity_timeout => 900 });
}

# #839: o método diretrizes-v1. {acao, candidatos, config, permite_remoto}
# -> {estado, citados, justificativa, estado_modelo, regra, versao, llm}.
# Sem cache: a config (com a chave) vai só no corpo.
sub run_normas_classificar ($self, $args) {
  $self->_run('normas/classificar', {
    acao           => $args->{acao},
    candidatos     => $args->{candidatos},
    config         => $args->{config} // {},
    permite_remoto => $args->{permite_remoto} ? Mojo::JSON::true : Mojo::JSON::false,
  }, 'normas_classificar', { cacheable => 0, inactivity_timeout => 900 });
}

sub run_similarity_db ($self, $args) {
  $self->_run('similarity/db', {
    schema        => $args->{schema},
    table_name    => $args->{table_name},
    id_column     => $args->{id_column},
    features      => $args->{features},
    variables     => $args->{variables} // {},
    output_schema => $args->{output_schema},
  }, 'gower_similarity', { cacheable => 0 });
}

sub run_chart ($self, $args) {
  $self->_run('chart', {
    chart_type => $args->{chart_type},
    data       => $args->{data},
    variables  => $args->{variables} // {},
  }, $args->{chart_type} // 'chart', { cacheable => 0 });
}

sub health ($self) {
  $self->_post('health', undef, { get => 1 });
}

# Assistente do Censo (NL->SQL). A resposta é cacheável: a mesma pergunta no
# mesmo contexto (município/escola) devolve sempre a mesma payload — o cache
# também serve de fallback quando o provedor de LLM está lento/indisponível.
# A chave inclui `pergunta` + `contexto` (canonicalizados) + `config_version`
# (hash da config LLM efetiva) + source_version, então perguntas/contextos
# diferentes não colidem e uma troca de provedor/chave invalida o cache.
# A `config` (com api_key) vai apenas no body para o R — nunca vira chave.
sub run_chat ($self, $args) {
  my $pergunta = $args->{pergunta};
  my $contexto = $args->{contexto} // {};
  my $config   = $args->{config}   // {};

  my $config_version = Mojo::Util::sha1_hex(JSON::PP->new->canonical->encode($config));

  $self->_run('ask', {
    pergunta => $pergunta,
    contexto => $contexto,
    config   => $config,
  }, 'chat_' . Mojo::Util::sha1_hex($pergunta), {
    cacheable    => 1,
    cache_params => {
      pergunta       => $pergunta,
      contexto       => $contexto,
      config_version => $config_version,
    },
  });
}

# Assistente de Relatório (#219). POST /report com recorte (geotag),
# assistente, tema e opções; o R roda o roteiro fixo do tema (ou os capítulos
# do assistente `composto`, Fase 4) sobre as ferramentas do eduBR e o LLM só
# redige. Cacheável por 24 h: a chave é {geotag, assistente, tema, opcoes,
# config_version} — a `config` (com api_key) vai só no body, nunca na chave,
# e uma troca de provedor/modelo/chave invalida o cache via config_version.
# O `contexto` (a escola do gestor) entra na chave (#1092): a EDA traz o
# capítulo "Minha escola" e o tema das escolas, a posição da escola; sem ele
# na chave, o gestor seguinte do mesmo município recebia a escola do anterior,
# e a conta da rede (sem escola), a de um gestor. `assistente` ausente = o padrão
# `relatorio` (Relatório por tema), o mesmo comportamento das Fases 1–3.
sub run_report ($self, $args) {
  my $geotag     = $args->{geotag}  // {};
  my $tema       = $args->{tema};
  my $opcoes     = $args->{opcoes}  // {};
  my $config     = $args->{config}  // {};
  my $assistente = _assistente($args->{assistente});

  $self->_run('report', {
    geotag     => $geotag,
    assistente => $assistente,
    tema       => $tema,
    opcoes     => $opcoes,
    contexto   => $args->{contexto} // {},
    config     => $config,
  }, 'report_' . ($assistente eq 'relatorio' ? ($tema // '') : $assistente), {
    cacheable    => 1,
    cache_params => $self->report_cache_params($args),
  });
}

# Chave de cache do relatório (exposta para testes e para flush_cache).
sub report_cache_params ($self, $args) {
  my $config = $args->{config} // {};
  return {
    geotag         => $args->{geotag} // {},
    assistente     => _assistente($args->{assistente}),
    tema           => $args->{tema},
    opcoes         => $args->{opcoes} // {},
    contexto       => $args->{contexto} // {},
    config_version => Mojo::Util::sha1_hex(JSON::PP->new->canonical->encode($config)),
  };
}

sub _assistente ($v) {
  return (defined $v && !ref $v && length $v) ? "$v" : 'relatorio';
}

# Catálogo de temas do Assistente de Relatório:
# GET /report/temas?nivel=&assistente=. Sem cache (#1092): o catálogo é lido
# dos YAML do R em ~10 ms, e o cache de 24 h escondia por um dia o assistente
# novo ou mudado (o `publico: rede` da #1092 não aparecia);
# `nivel` ausente devolve o catálogo inteiro do assistente; `assistente`
# ausente é o padrão `relatorio`.
sub run_report_temas ($self, $nivel = undef, $assistente = undef) {
  $assistente = _assistente($assistente);
  my @q = (assistente => $assistente);
  push @q, (nivel => $nivel) if defined $nivel && length $nivel;
  my $endpoint = 'report/temas?' . Mojo::Parameters->new(@q)->to_string;

  $self->_run($endpoint, undef, 'report_temas', { get => 1 });
}

# Lista de assistentes declarados no R (Fase 4): GET /report/assistentes.
# Sem cache, como os temas (#1092); o filtro por público fica a cargo de quem
# chama.
sub run_report_assistentes ($self) {
  $self->_run('report/assistentes', undef, 'report_assistentes', { get => 1 });
}

sub flush_cache ($self, $analysis, $params) {
  return unless $self->cache_enabled;
  my $key = $self->_cache_key($analysis, $params);
  my $db  = $self->_db or return;
  eval { $db->query('DELETE FROM analytics.analysis_cache WHERE cache_key = ?', $key); 1 }
    or return;
  return 1;
}

# ---------------------------------------------------------------------------
# Internos
# ---------------------------------------------------------------------------

sub _run ($self, $endpoint, $body, $analysis, $opts = {}) {
  my $cacheable    = $opts->{cacheable};
  my $cache_params = $opts->{cache_params} // ($body // {})->{parameters} // {};

  if ($self->cache_enabled && $cacheable) {
    my $cached = $self->_cache_read($analysis, $cache_params);
    if (defined $cached) {
      $cached->{cache_hit} = Mojo::JSON::true;
      return $cached;
    }
  }

  my $response = $self->_post($endpoint, $body, {
    get               => $opts->{get},
    inactivity_timeout => $opts->{inactivity_timeout},
  });

  if ($self->cache_enabled && $cacheable && defined $response) {
    $self->_cache_write($analysis, $cache_params, $response);
  }

  $response->{cache_hit} = Mojo::JSON::false;
  return $response;
}

sub _post ($self, $endpoint, $body, $opts = {}) {
  my $url = $self->url . '/';
  $url .= $endpoint;

  # UA dedicado quando o caller pede mais folga que o analytics_timeout
  # default: o inactivity_timeout mede o silêncio ENTRE bytes, então um
  # endpoint longo sem resposta parcial (ex.: /ivet/refresh — minutos de
  # painel nacional) cairia no corte mesmo com o servidor bem.
  my $ua = $self->ua;
  if (my $t = $opts->{inactivity_timeout}) {
    $ua = Mojo::UserAgent->new(inactivity_timeout => $t);
  }

  my $tx = $opts->{get}
    ? $ua->get($url)
    : $ua->post($url => json => $body);

  my $error = $tx->error;
  die EduMaps::Analytics::Client::Error->new(
    endpoint => $endpoint,
    code     => undef,
    message  => "falha de conexão ($url): $error->{message}",
    text     => "Analytics: falha de conexão ($url): $error->{message}",
  ) if $error && !$error->{code};

  my $res = $tx->res;
  unless ($res->is_success) {
    my $decoded = eval { Mojo::JSON::decode_json($res->body)->{error} };
    my $message;
    if (ref $decoded eq 'ARRAY') {
      $message = join('; ', @$decoded);
    }
    else {
      $message = $decoded // $res->message;
    }
    # Exceção estruturada: stringifica igual à mensagem antiga (os callers
    # que fazem "$err" não mudam), mas expõe `code` e `message` do R — a task
    # do relatório distingue 400 (erro de entrada, mensagem do R ao usuário)
    # dos demais (mensagem genérica).
    die EduMaps::Analytics::Client::Error->new(
      endpoint => $endpoint,
      code     => $res->code,
      message  => $message,
      text     => "Analytics: $endpoint retornou " . $res->code . ": $message",
    );
  }

  my $data = eval { Mojo::JSON::decode_json($res->body) }
    or croak "Analytics: resposta inválida de $endpoint: $@";

  return $data;
}

# ---------------------------------------------------------------------------
# Cache compartilhado (analytics.analysis_cache)
# ---------------------------------------------------------------------------

sub _cache_key ($self, $analysis, $params) {
  # encode_json do Mojo não ordena chaves e a ordem de iteração de
  # hash no Perl é aleatória por processo — a chave de cache PRECISA ser
  # canônica (JSON::PP->canonical) para ser estável entre workers.
  my $canonical = JSON::PP->new->canonical->allow_nonref;
  Mojo::Util::sha1_hex($canonical->encode({
    analysis       => $analysis,
    params         => $params,
    source_version => $self->source_version,
  }));
}

sub _cache_read ($self, $analysis, $params) {
  return unless $self->cache_enabled;
  my $db = $self->_db or return;
  my $key = $self->_cache_key($analysis, $params);

  my $row = eval {
    $db->query(
      'SELECT payload
         FROM analytics.analysis_cache
        WHERE cache_key = ?
          AND (expires_at IS NULL OR expires_at > NOW())',
      $key,
    )->hash;
  };
  return unless $row;
  return eval { Mojo::JSON::decode_json($row->{payload}) };
}

sub _cache_write ($self, $analysis, $params, $response) {
  return unless $self->cache_enabled;
  my $db = $self->_db or return;
  my $key = $self->_cache_key($analysis, $params);

  eval {
    $db->query(
      'INSERT INTO analytics.analysis_cache
         (cache_key, analysis, params, payload, source_version, expires_at)
       VALUES (?, ?, ?, ?, ?, NOW() + INTERVAL \'24 hours\')
       ON CONFLICT (cache_key) DO UPDATE SET
         params = EXCLUDED.params,
         payload = EXCLUDED.payload,
         source_version = EXCLUDED.source_version,
         expires_at = EXCLUDED.expires_at,
         updated_at = NOW()',
      $key,
      $analysis,
      Mojo::JSON::encode_json($params),
      Mojo::JSON::encode_json($response),
      $self->source_version,
    );
    1;
  } or do {
    return unless $@ && $db;
    $self->_log_warn("cache write falhou (tabela analytics.analysis_cache ausente?): $@");
  };

  return 1;
}

sub _db ($self) {
  my $app = $self->app;
  return unless $app && ref($app);
  # `pg` é um helper (Plugin::Helpers), não um método: `$app->can('pg')` é
  # sempre falso no app real (helpers vêm por AUTOLOAD) e desligava o cache
  # em silêncio. Aceita os dois: método (apps de teste) ou helper registrado.
  my $has_pg = $app->can('pg')
    || ($app->can('renderer') && $app->renderer->get_helper('pg'));
  return unless $has_pg;
  eval { $app->pg->db };
}

sub _log_warn ($self, $message) {
  my $app = $self->app;
  return unless $app && $app->can('log');
  $app->log->debug($message);
}

# ---------------------------------------------------------------------------
# Exceção das chamadas HTTP ao Plumber
# ---------------------------------------------------------------------------
package EduMaps::Analytics::Client::Error;
use Mojo::Base -base, -signatures;
use overload
  '""'     => sub ($self, @) { $self->{text} // $self->{message} // 'Analytics: erro' },
  bool     => sub { 1 },
  fallback => 1;

has [qw(endpoint code message text)];

1;

__END__

=pod

=encoding utf8

=head1 NAME

EduMaps::Analytics::Client - Cliente síncrono do serviço analítico Plumber

=head1 SYNOPSIS

    use EduMaps::Analytics::Client;

    my $client = EduMaps::Analytics::Client->new(
      url            => 'http://analytic:8000',
      timeout        => 300,
      source_version => 'edumapsr-0.1.0',
      cache_enabled  => 1,
      app            => $app,   # opcional (para o cache compartilhado)
    );

    my $result = $client->run_cluster({
      schema     => 'staging',
      table_name => 'censo_escolas',
      id_column  => 'co_entidade',
      parameters => { algorithm => 'kmeans', clusters => 4 },
    });

=head1 DESCRIPTION

Executa chamadas HTTP síncronas (Mojo::UserAgent bloqueante) contra o serviço
analítico Plumber do edumapsr. Análises de cluster e resumo de cidade usam
leitura-through no cache compartilhado C<analytics.analysis_cache>; pares de
similaridade (O(n²)) nunca são cacheados.

=head1 METHODS

=head2 run_cluster / run_summary / run_similarity / run_similarity_db / run_chart

Veja L<EduMaps::Plugin::Analytics> para os formatos de C<args>.

=head2 health

Retorna o JSON de C<GET /health>.

=head2 flush_cache($analysis, $params)

Remove a entrada de C<analytics.analysis_cache> correspondente à chave
calculada a partir de C<$analysis>+C<$params>.

=cut