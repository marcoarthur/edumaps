package EduMaps::Model::DadosAbertosMonitor;
use Mojo::Base -base, -signatures;
use utf8;
use Mojo::JSON qw(encode_json);
use Mojo::URL;
use Mojo::UserAgent;
use Time::Local qw(timegm);
use Unicode::Normalize qw(NFD);

# #885: o monitoramento diário do dados.gov.br. Coleta os conjuntos novos ou
# atualizados desde a última execução bem-sucedida, classifica cada um com
# regras determinísticas (0 a 100, categoria, motivo, ação) e grava o
# relatório. NADA é ingerido: incluir uma fonte é decisão humana.
#
# A API: a CKAN (/api/3/action/package_search) não existe mais (401). O portal
# expõe GET /dados/api/publico/conjuntos-dados (nomeConjuntoDados,
# idOrganizacao, pagina) e o detalhe /conjuntos-dados/{id}, com a chave no
# cabeçalho `chave-api-dados-abertos` (OpenAPI público em /v3/api-docs). A
# lista não filtra por data: o filtro incremental é feito aqui, pelas datas
# ultimaAlteracaoMetadados e ultimaAtualizacaoDados.

our $FONTE        = 'dados_gov';
our $BASE         = 'https://dados.gov.br';
our $MAX_PAGINAS  = 5;      # por termo ou organização
our $MAX_DETALHES = 200;    # detalhes por execução
our $JANELA_INICIAL_DIAS = 7;
our $PAUSA        = 0.3;    # segundos entre consultas (gentileza com o portal)
our $VELHO_DIAS   = 730;    # "última atualização > 2 anos"

our @TERMOS = ('educação', 'escolar', 'censo', 'IDEB', 'SAEB', 'INEP', 'FNDE', 'Fundeb', 'PDDE', 'PNAE', 'PNATE',
               'salário-educação', 'financiamento', 'orçamento', 'gasto', 'transferência', 'convênio',
               'infraestrutura', 'conectividade', 'transporte', 'alimentação', 'criança', 'jovem', 'matrícula',
               'creche', 'pré-escola', 'IBGE', 'setor censitário', 'população', 'renda');

# As organizações de interesse: o nome para achar o id, e os padrões que a
# reconhecem no campo da organização (+25).
our @ORGS = (
  [ 'INEP',    qr/\binep\b|anisio teixeira/ ],
  [ 'FNDE',    qr/\bfnde\b|fundo nacional de desenvolvimento da educacao/ ],
  [ 'MEC',     qr/\bmec\b|ministerio da educacao/ ],
  [ 'IBGE',    qr/\bibge\b|instituto brasileiro de geografia/ ],
  [ 'Tesouro', qr/tesouro/ ],
  [ 'CGU',     qr/\bcgu\b|controladoria.geral da uniao/ ],
);

our @EDUCACAO   = qw(educacao escola escolar ensino aluno alunos estudante professor professores docente docentes creche
                     pre-escola matricula matriculas ideb saeb inep fnde fundeb pdde pnae pnate salario-educacao);
our @GRANULAR   = (qr/\bescolas?\b/, qr/\bmunicipi/, qr/\buf\b/, qr/codigo inep/, qr/\bco_entidade\b/, qr/\bcod(igo)? ibge\b/);
our @FINANCEIRO = (qr/\bvalor/, qr/\brepasse/, qr/\bgasto/, qr/\borcament/, qr/\bdespesa/, qr/\breceita/, qr/\btransferencia/);

# A categoria: a primeira regra que casa, nesta ordem.
our @CATEGORIAS = (
  [ indicador_qualidade  => qr/\bideb\b|\bsaeb\b|aprendizag|proficiencia|\bfluxo\b|rendimento escolar|distorcao|aprovacao|evasao|abandono/ ],
  [ financiamento        => qr/fundeb|\bpdde\b|\bpnae\b|\bpnate\b|salario-educacao|repasse|transferencia|orcament|despesa|\bgasto|convenio|financiamento|siope|emenda/ ],
  [ infraestrutura       => qr/infraestrutura|conectividade|internet|transporte|alimentacao|merenda|predio|\bobras?\b|energia|\bagua\b/ ],
  [ gestao_escolar       => qr/docente|professor|\bturmas?\b|matricula|censo escolar|\bescolas?\b|creche|pre-escola|gestor/ ],
  [ territorio_populacao => qr/\bibge\b|setor censitario|populacao|nascidos|sinasc|\brenda\b|domicilio|censo demografico/ ],
);

has 'dbh';
has fonte   => sub { $FONTE };   # outro valor isola os testes
has ua      => sub { Mojo::UserAgent->new(connect_timeout => 10, request_timeout => 30, max_redirects => 2) };
has base    => sub { $BASE };
has api_key => undef;
has pausa   => sub { $PAUSA };
has log     => undef;

sub _norm ($s) {
  $s = lc NFD($s // '');
  $s =~ s/\p{Mn}//g;
  $s =~ s/\s+/ /g;
  return $s;
}

# As datas da API: "dd/mm/aaaa[ hh:mm[:ss]]" ou ISO ("aaaa-mm-dd[Thh:mm:ss]").
# Devolve epoch (UTC, a hora local de Brasília somada em 3 h) ou undef.
sub epoch ($class, $s) {
  return undef unless defined $s && length $s;
  my ($d, $m, $y, $H, $M, $S);
  if ($s =~ m{^(\d{2})/(\d{2})/(\d{4})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?}) { ($d, $m, $y, $H, $M, $S) = ($1, $2, $3, $4, $5, $6) }
  elsif ($s =~ m{^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?}) { ($y, $m, $d, $H, $M, $S) = ($1, $2, $3, $4, $5, $6) }
  else { return undef }
  my $e = eval { timegm($S // 0, $M // 0, $H // 0, $d, $m - 1, $y) } // return undef;
  return $s =~ /(?:Z|[+-]\d{2}:?\d{2})$/ ? $e : $e + 3 * 3600;
}

sub _ymd ($e) { my @t = gmtime($e - 3 * 3600); sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3] }

# As siglas e os nomes das fontes já em /fontes (para o −20).
sub fontes_mapeadas ($class) {
  require EduMaps::Fontes;
  my (%siglas, @nomes);
  for my $f (@EduMaps::Fontes::CATALOGO) {
    my $nome = $f->{nome} // next;
    push @nomes, [ _norm($nome), $nome ] if length $nome >= 8;
    $siglas{ lc $1 } = $nome while $nome =~ /\b([A-Z][A-Z0-9]{2,})\b/g;
  }
  delete @siglas{qw(inep ibge fnde mec cgu)};   # órgãos, não fontes
  return { siglas => \%siglas, nomes => \@nomes };
}

# A classificação (função pura). $d: { titulo, descricao, organizacao, tags
# [nomes], formatos [..], granularidade, ultima_atualizacao_dados (epoch) }.
sub classificar ($class, $d, $mapeadas = undef, $agora = time) {
  $mapeadas //= $class->fontes_mapeadas;
  my $texto = _norm(join ' ', grep { defined } $d->{titulo}, $d->{descricao}, @{ $d->{tags} // [] });
  my $org   = _norm($d->{organizacao});
  my ($score, @m) = (0);
  if (my ($t) = grep { $texto =~ /(?<![a-z])\Q$_\E(?![a-z])/ } @EDUCACAO) { $score += 30; push @m, "termo educacional ('$t')" }
  if (my ($o) = grep { $org =~ $_->[1] } @ORGS) { $score += 25; push @m, "organização $o->[0]" }
  my @fmt = grep { /^(csv|json|api)$/ } map { lc } @{ $d->{formatos} // [] };
  if (@fmt) { $score += 15; push @m, 'formato ' . join('/', map { uc } do { my %v; grep { !$v{$_}++ } @fmt }) }
  my $gran = ($d->{granularidade} // '') eq 'MUNICIPAL';
  if ($gran || grep { $texto =~ $_ } @GRANULAR) { $score += 15; push @m, $gran ? 'granularidade municipal' : 'granularidade por escola ou município' }
  if (grep { $texto =~ $_ } @FINANCEIRO) { $score += 10; push @m, 'variável financeira' }
  my ($ja) = grep { $texto =~ /\b\Q$_\E\b/ } sort keys %{ $mapeadas->{siglas} };
  $ja = $mapeadas->{siglas}{$ja} if defined $ja;
  ($ja) = map { $_->[1] } grep { index($texto, $_->[0]) >= 0 } @{ $mapeadas->{nomes} } unless defined $ja;
  if (defined $ja) { $score -= 20; push @m, "já mapeado em /fontes ($ja)" }
  if (defined $d->{ultima_atualizacao_dados} && $agora - $d->{ultima_atualizacao_dados} > $VELHO_DIAS * 86400) {
    $score -= 10; push @m, 'última atualização há mais de 2 anos';
  }
  $score = 0 if $score < 0;
  $score = 100 if $score > 100;
  my ($cat) = map { $_->[0] } grep { $texto =~ $_->[1] } @CATEGORIAS;
  return { score => $score, categoria => $cat // 'outro', motivo => (@m ? join('; ', @m) : 'nenhum critério'),
           acao => $score >= 70 ? 'avaliar_inclusao' : $score >= 40 ? 'monitorar' : 'ignorar' };
}

# --- a API ----------------------------------------------------------------

sub _get ($self, $path, $query = {}) {
  my $url = Mojo::URL->new($self->base . $path)->query($query);
  my $tx = $self->ua->get($url => { 'chave-api-dados-abertos' => $self->api_key, Accept => 'application/json' });
  $self->{consultas}++;
  select(undef, undef, undef, $self->pausa) if $self->pausa;
  my $res = $tx->result;   # erro de conexão morre aqui
  die sprintf("a API recusou a chave (HTTP %d)\n", $res->code) if $res->code == 401 || $res->code == 403;
  die sprintf("HTTP %d em %s\n", $res->code, $path) unless $res->is_success;
  my $j = eval { $res->json };
  die "resposta não é JSON em $path\n" unless defined $j || $res->body eq '';
  return $j;
}

sub _paginas ($self, $query) {
  my @out;
  for my $p (1 .. $MAX_PAGINAS) {
    my $l = $self->_get('/dados/api/publico/conjuntos-dados', { %$query, pagina => $p });
    last unless ref $l eq 'ARRAY' && @$l;
    push @out, @$l;
  }
  return @out;
}

sub _org_id ($self, $nome) {
  my $l = $self->_get('/dados/api/publico/organizacao', { nome => $nome, pagina => 1 });
  my ($o) = grep { ref $_ eq 'HASH' && defined $_->{id} } @{ ref $l eq 'ARRAY' ? $l : [] };
  return $o ? $o->{id} : undef;
}

# Os conjuntos (sem repetição) com alteração posterior a $desde (epoch).
sub coletar ($self, $desde) {
  my %vistos;
  my @q = map { +{ nomeConjuntoDados => $_ } } @TERMOS;
  for my $o (@ORGS) { my $id = $self->_org_id($o->[0]); push @q, { idOrganizacao => $id } if defined $id }
  for my $q (@q) {
    for my $c ($self->_paginas($q)) {
      next unless ref $c eq 'HASH' && defined $c->{id} && !$vistos{ $c->{id} };
      my $alt  = $self->epoch($c->{ultimaAlteracaoMetadados});
      my $dado = $self->epoch($c->{ultimaAtualizacaoDados});
      my $mais = (sort { $b <=> $a } grep { defined } $alt, $dado)[0];
      next unless defined $mais && $mais > $desde;
      $vistos{ $c->{id} } = { %$c, _alteracao => $alt, _dados => $dado, _novo => (($self->epoch($c->{catalogacao}) // 0) > $desde ? 1 : 0) };
    }
  }
  return [ sort { ($b->{_alteracao} // 0) <=> ($a->{_alteracao} // 0) || $a->{id} cmp $b->{id} } values %vistos ];
}

# --- a execução -----------------------------------------------------------

sub estado ($self) {
  $self->dbh->selectrow_hashref(q{SELECT *, extract(epoch FROM ultima_execucao_ok)::bigint AS ok_epoch
    FROM analytics.monitoramento_estado WHERE fonte = ?}, undef, $self->fonte);
}

# Uma execução: coleta, classifica, grava. Devolve o relatório. Erro de API
# ou de rede: a execução fica com status 'erro', o estado não avança e nada
# é gravado em datasets_monitorados (a próxima refaz desde o mesmo ponto).
sub executar ($self, %o) {
  my $dbh   = $self->dbh;
  my $agora = $o{agora} // time;
  my $est   = $self->estado;
  my $desde = $est && defined $est->{ok_epoch} ? $est->{ok_epoch} : $agora - $JANELA_INICIAL_DIAS * 86400;
  my ($exec) = $dbh->selectrow_array(q{INSERT INTO analytics.monitoramento_execucoes (fonte, status, desde)
    VALUES (?, 'executando', to_timestamp(?)) RETURNING id}, undef, $self->fonte, $desde);
  my $fim = sub ($status, %c) {
    $dbh->do(q{UPDATE analytics.monitoramento_execucoes SET status = ?, terminado_em = now(), novos = ?, atualizados = ?,
               avaliar = ?, consultas = ?, erro = ?, relatorio = ?::jsonb WHERE id = ?}, undef,
             $status, $c{novos} // 0, $c{atualizados} // 0, $c{avaliar} // 0, $self->{consultas} // 0, $c{erro},
             ($c{relatorio} ? encode_json($c{relatorio}) : undef), $exec);
    $dbh->do(q{INSERT INTO analytics.monitoramento_estado (fonte, ultima_execucao_ok, ultima_tentativa, ultimo_erro, atualizado_em)
               VALUES (?, CASE WHEN ? THEN to_timestamp(?) END, to_timestamp(?), ?, now())
               ON CONFLICT (fonte) DO UPDATE SET
                 ultima_execucao_ok = COALESCE(EXCLUDED.ultima_execucao_ok, analytics.monitoramento_estado.ultima_execucao_ok),
                 ultima_tentativa = EXCLUDED.ultima_tentativa, ultimo_erro = EXCLUDED.ultimo_erro, atualizado_em = now()},
             undef, $self->fonte, ($status eq 'ok' ? 1 : 0), $agora, $agora, $c{erro});
  };
  $self->{consultas} = 0;
  unless (defined $self->api_key && length $self->api_key) {
    my $e = 'sem a chave da API do dados.gov.br (integrations.dados_gov.api_key no Painel de Configuração)';
    $fim->('sem_chave', erro => $e);
    return { execution_id => 0 + $exec, status => 'sem_chave', erro => $e };
  }
  my $r = eval {
    my $lista = $self->coletar($desde);
    my $mapeadas = $self->fontes_mapeadas;
    my (@itens, $det);
    for my $c (@$lista) {
      my $versao = $c->{ultimaAlteracaoMetadados} // $c->{ultimaAtualizacaoDados} // '';
      next if $dbh->selectrow_array('SELECT 1 FROM analytics.datasets_monitorados WHERE fonte = ? AND dataset_id = ? AND versao = ?',
                                    undef, $self->fonte, $c->{id}, $versao);
      my $d = ($det // 0) < $MAX_DETALHES ? do { $det++; $self->_get("/dados/api/publico/conjuntos-dados/$c->{id}") } : undef;
      $d = {} unless ref $d eq 'HASH';
      my $x = {
        titulo => $d->{titulo} // $c->{title}, descricao => $d->{descricao}, organizacao => $d->{organizacao} // $c->{nomeOrganizacao},
        tags => [ map { $_->{name} // $_->{display_name} // () } @{ $d->{tags} // [] } ],
        formatos => [ map { ($_->{tipo} // '') eq 'API' ? 'api' : ($_->{formato} // ()) } @{ $d->{recursos} // [] } ],
        granularidade => $d->{granularidadeEspacial}, ultima_atualizacao_dados => $c->{_dados},
      };
      my $k = $self->classificar($x, $mapeadas, $agora);
      my $nome = $d->{nome} // $c->{nome};
      push @itens, {
        dataset_id => $c->{id}, versao => $versao, nome => $nome, title => $x->{titulo}, organization => $x->{organizacao},
        relevance_score => $k->{score}, category => $k->{categoria}, reason => $k->{motivo}, recommended_action => $k->{acao},
        url => (defined $nome ? "$BASE/dados/conjuntos-dados/$nome" : undef),
        last_modified => (defined $c->{_alteracao} ? _ymd($c->{_alteracao}) : undef), novo => $c->{_novo} ? \1 : \0,
        _alteracao => $c->{_alteracao}, _dados => $c->{_dados},
      };
    }
    @itens = sort { $b->{relevance_score} <=> $a->{relevance_score} || $a->{title} cmp $b->{title} } @itens;
    my $novos = grep { ${ $_->{novo} } } @itens;
    my $rel = { execution_date => _ymd($agora), since => _ymd($desde), new_datasets_found => 0 + $novos,
                updated_datasets_found => @itens - $novos, consultas => $self->{consultas},
                items => [ map { my %i = %$_; delete @i{qw(_alteracao _dados versao nome)}; \%i } @itens ] };
    $dbh->begin_work;
    my $ins = $dbh->prepare(q{INSERT INTO analytics.datasets_monitorados (fonte, dataset_id, versao, nome, titulo, organizacao, url,
      ultima_alteracao, ultima_atualizacao_dados, novo, score, categoria, motivo, acao, execucao_id)
      VALUES (?, ?, ?, ?, ?, ?, ?, to_timestamp(?), to_timestamp(?), ?, ?, ?, ?, ?, ?) ON CONFLICT (fonte, dataset_id, versao) DO NOTHING});
    $ins->execute($self->fonte, @$_{qw(dataset_id versao nome title organization url _alteracao _dados)}, (${ $_->{novo} } ? 1 : 0),
                  @$_{qw(relevance_score category reason recommended_action)}, $exec) for @itens;
    $dbh->commit;
    $rel;
  };
  if (my $err = $@) {
    eval { $dbh->rollback } unless $dbh->{AutoCommit};
    $err =~ s/\s+at \S+ line \d+.*//s;
    chomp $err;
    $fim->('erro', erro => $err);
    $self->log->error("monitor dados.gov.br: $err") if $self->log;
    return { execution_id => 0 + $exec, status => 'erro', erro => $err };
  }
  my $avaliar = grep { $_->{recommended_action} eq 'avaliar_inclusao' } @{ $r->{items} };
  $fim->('ok', novos => $r->{new_datasets_found}, atualizados => $r->{updated_datasets_found}, avaliar => $avaliar, relatorio => $r);
  return { execution_id => 0 + $exec, status => 'ok', %$r };
}

# O resumo do dia em Markdown (o aviso). Undef quando não há item com
# avaliar_inclusao: o aviso só sai com candidato.
sub resumo_markdown ($class, $r, $max = 10) {
  my @a = grep { $_->{recommended_action} eq 'avaliar_inclusao' } @{ $r->{items} // [] };
  return undef unless @a;
  my @l = (sprintf('*dados.gov.br, %s*: %d novo(s), %d atualizado(s); %d para avaliar a inclusão.',
                   $r->{execution_date}, $r->{new_datasets_found}, $r->{updated_datasets_found}, scalar @a), '');
  for my $i (@a[0 .. ($#a < $max - 1 ? $#a : $max - 1)]) {
    push @l, sprintf('- %d · %s (%s) · %s — %s%s', $i->{relevance_score}, $i->{title}, $i->{organization} // 'sem organização',
                     $i->{category}, $i->{reason}, ($i->{url} ? "\n  $i->{url}" : ''));
  }
  push @l, sprintf('… e mais %d.', @a - $max) if @a > $max;
  return join "\n", @l;
}

1;
