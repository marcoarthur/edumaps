package EduMaps::Roles::Business::Chat::Conversas;
use Mojo::Base -role, -signatures;
use utf8;

requires 'schema';

# Salva uma conversa completa (perguntas + respostas) para o gestor logado.
# $args = { titulo => '...', messages => [ {role, content, meta}, ... ] }
sub save_conversa ($self, $gestor_id, $args) {
  my $titulo = $args->{titulo} // undef;
  my $messages = $args->{messages} // [];

  return unless @$messages;

  my $txn = $self->schema->txn_scope_guard;

  my $conv = $self->schema->resultset('ChatConversa')->create({
    gestor_id => $gestor_id,
    titulo    => $titulo,
  });

  for my $msg (@$messages) {
    $conv->add_to_mensagens({
      role    => $msg->{role},
      content => $msg->{content},
      # O `meta` é jsonb: a serialização é do ChatMensagem (ver o inflate/deflate
      # da coluna), a role entrega a estrutura.
      meta    => $msg->{meta},
    });
  }

  $txn->commit;
  return $conv->id;
}

# #1128 (D-HC-2): as mensagens novas no fim da conversa do gestor. Devolve
# quantas entraram, ou undef se a conversa não é dele. A data de criação (a do
# calendário) não muda; a de atualização sim, e o título só se veio.
sub append_conversa ($self, $gestor_id, $id, $args) {
  my $conv = $self->schema->resultset('ChatConversa')->search({ id => $id, gestor_id => $gestor_id })->single
    or return undef;
  my $n = 0;
  my $txn = $self->schema->txn_scope_guard;
  for my $msg (@{ $args->{messages} // [] }) {
    next unless ref $msg eq 'HASH' && ($msg->{role} // '') =~ /^(user|assistant)$/ && length($msg->{content} // '');
    $conv->add_to_mensagens({ role => $msg->{role}, content => $msg->{content}, meta => $msg->{meta} });
    $n++;
  }
  $conv->update({ updated_at => \'now()', (defined $args->{titulo} ? (titulo => $args->{titulo}) : ()) });
  $txn->commit;
  return $n;
}

# Filtro por DIA de created_at, inclusivo nas duas pontas, no fuso `tz`
# (o do navegador; sem ele, UTC, que é o fuso dos bancos) — o mesmo critério
# do calendário. Usado pela lista e pelo export. Devolve pares para o `where`.
sub _filtro_dia ($opts) {
  my ($from, $to) = @{$opts}{qw(from to)};
  my $tz = $opts->{tz} // 'UTC';
  my @dia;
  push @dia, \[ '(created_at AT TIME ZONE ?)::date >= ?::date', $tz, $from ] if $from;
  push @dia, \[ '(created_at AT TIME ZONE ?)::date <= ?::date', $tz, $to ]   if $to;
  return @dia ? (-and => \@dia) : ();
}

# Lista conversas do gestor (paginado, ordenado por created_at DESC)
sub list_conversas ($self, $gestor_id, $opts = {}) {
  my $page     = $opts->{page} // 1;
  my $per_page = $opts->{per_page} // 20;
  my $from     = $opts->{from};
  my $to       = $opts->{to};

  # Comparar o timestamp com 'YYYY-MM-DD' cortava o próprio dia `to`
  # (virava até 00:00 dele); ver _filtro_dia.
  my $where = { gestor_id => $gestor_id, _filtro_dia($opts) };

  my $rs = $self->schema->resultset('ChatConversa')->search(
    $where,
    { order_by => { -desc => 'created_at' }, page => $page, rows => $per_page },
  );

  my $pager = $rs->pager;
  my @items;
  while (my $c = $rs->next) {
    push @items, {
      id         => $c->id + 0,
      titulo     => $c->titulo,
      created_at => $c->created_at,
      updated_at => $c->updated_at,
      msg_count  => $c->mensagens->count,
    };
  }

  return {
    items      => \@items,
    page       => $page + 0,
    per_page   => $per_page + 0,
    total      => $pager->total_entries + 0,
    total_pages=> $pager->last_page + 0,
  };
}

# Detalha uma conversa com todas as mensagens
sub get_conversa ($self, $gestor_id, $id) {
  my $conv = $self->schema->resultset('ChatConversa')->find($id);
  return unless $conv && $conv->gestor_id == $gestor_id;

  my @msgs;
  for my $m ($conv->mensagens->search({}, { order_by => 'created_at' })->all) {
    push @msgs, {
      id        => $m->id + 0,
      role      => $m->role,
      content   => $m->content,
      meta      => $m->meta,
      created_at=> $m->created_at,
    };
  }

  return {
    id         => $conv->id + 0,
    titulo     => $conv->titulo,
    created_at => $conv->created_at,
    updated_at => $conv->updated_at,
    messages   => \@msgs,
  };
}

# Exclui uma conversa do gestor
sub delete_conversa ($self, $gestor_id, $id) {
  my $conv = $self->schema->resultset('ChatConversa')->find($id);
  return 0 unless $conv && $conv->gestor_id == $gestor_id;
  $conv->delete;
  return 1;
}

# Busca full-text no conteúdo das mensagens (plainto_tsquery).
# Uma linha por CONVERSA (a primeira mensagem que casa dá o trecho): antes
# era uma por mensagem, e a mesma conversa voltava repetida.
#
# O trecho vem em dois formatos:
#   snippet         texto puro, sem marcação (compatível);
#   snippet_partes  [{ texto, destaque }] — o cliente monta o destaque sem
#                   interpretar HTML. O ts_headline marcava com <b>…</b>, que
#                   a tela mostrava cru.
# Os delimitadores do destaque são caracteres de uso privado (U+E000/E001),
# removidos do conteúdo antes, para não colidirem com o texto.
my $INI = "\x{E000}";
my $FIM = "\x{E001}";

# Tira a marcação de Markdown que aparecia crua no trecho (**negrito**,
# __itálico__, `código`, # títulos) e junta as linhas.
sub _trecho_limpo ($texto) {
  $texto //= '';
  $texto =~ s/\*\*|__|`//g;
  $texto =~ s/(^|\n)\s*#+\s*/$1/g;
  $texto =~ s/\s+/ /g;
  return $texto;
}

sub _partes_do_trecho ($headline) {
  my @partes;
  for my $peda (split /(\x{E000}.*?\x{E001})/s, $headline // '') {
    next unless length $peda;
    my $destaque = $peda =~ s/^\x{E000}(.*)\x{E001}$/$1/s ? 1 : 0;
    my $texto = _trecho_limpo($peda);
    next unless length $texto;
    push @partes, { texto => $texto, destaque => $destaque ? \1 : \0 };
  }
  # aparas nas pontas (o ts_headline começa/termina no meio da frase)
  if (@partes) {
    $partes[0]{texto}  =~ s/^\s+//;
    $partes[-1]{texto} =~ s/\s+$//;
  }
  return [ grep { length $_->{texto} } @partes ];
}

sub search_conversas ($self, $gestor_id, $q, $opts = {}) {
  return { items => [], total => 0 } unless $q && length($q);

  my $page     = $opts->{page} // 1;
  my $per_page = $opts->{per_page} // 20;
  my $offset   = ($page - 1) * $per_page;
  # #1147 (rodada HD, HD-01): o dia escolhido no calendário recorta a busca,
  # com o mesmo critério de _filtro_dia (o dia no fuso de quem usa).
  my $tz = $opts->{tz} // 'UTC';
  my ($dia_sql, @dia_bind) = ('');
  for ([from => '>='], [to => '<=']) {
    my ($k, $op) = @$_;
    next unless $opts->{$k};
    $dia_sql .= " AND (c.created_at AT TIME ZONE ?)::date $op ?::date";
    push @dia_bind, $tz, $opts->{$k};
  }

  # #1129 (HC-02): a configuração `pt_sem_acento` (change busca_sem_acento)
  # ignora os acentos ("matriculas" acha "Matrículas") e destaca a palavra do
  # texto original; o título da conversa também entra. A conversa casa por uma
  # mensagem (o trecho vem da primeira) ou só pelo título (o trecho é o título).
  my $sql = <<"SQL";
    WITH tsq AS (
      SELECT plainto_tsquery('public.pt_sem_acento', ?) AS query
    ),
    por_mensagem AS (
      SELECT DISTINCT ON (c.id)
             c.id, ts_headline('public.pt_sem_acento', translate(m.content, ?, ''), tsq.query, ?) AS headline
      FROM clean.chat_conversas c
      JOIN clean.chat_mensagens m ON m.conversa_id = c.id
      CROSS JOIN tsq
      WHERE c.gestor_id = ?
        AND to_tsvector('public.pt_sem_acento', m.content) @@ tsq.query
      ORDER BY c.id, m.created_at, m.id
    ),
    casadas AS (
      SELECT c.id, c.titulo, c.created_at, c.updated_at,
             COALESCE(pm.headline,
                      ts_headline('public.pt_sem_acento', translate(c.titulo, ?, ''), tsq.query, ?)) AS headline
      FROM clean.chat_conversas c
      CROSS JOIN tsq
      LEFT JOIN por_mensagem pm ON pm.id = c.id
      WHERE c.gestor_id = ?$dia_sql
        AND (pm.id IS NOT NULL
             OR to_tsvector('public.pt_sem_acento', COALESCE(c.titulo, '')) @@ tsq.query)
    )
    SELECT k.*,
           (SELECT COUNT(*) FROM clean.chat_mensagens mm WHERE mm.conversa_id = k.id) AS msg_count,
           COUNT(*) OVER () AS total
    FROM casadas k
    ORDER BY k.created_at DESC, k.id DESC
    LIMIT ? OFFSET ?
SQL

  my $sth = $self->schema->storage->dbh->prepare($sql);
  my $sel = "StartSel=$INI, StopSel=$FIM";
  $sth->execute($q, "$INI$FIM", $sel, $gestor_id, "$INI$FIM", $sel, $gestor_id, @dia_bind, $per_page, $offset);

  my @items;
  my $total = 0;
  while (my $row = $sth->fetchrow_hashref) {
    $total = $row->{total} + 0;
    my $partes = _partes_do_trecho($row->{headline});
    push @items, {
      id             => $row->{id} + 0,
      titulo         => $row->{titulo},
      created_at     => $row->{created_at},
      updated_at     => $row->{updated_at},
      msg_count      => $row->{msg_count} + 0,
      snippet        => join('', map { $_->{texto} } @$partes),
      snippet_partes => $partes,
    };
  }

  # Página além da última: o total sai de uma contagem à parte.
  if (!@items && $offset > 0) {
    $sth->execute($q, "$INI$FIM", $sel, $gestor_id, "$INI$FIM", $sel, $gestor_id, @dia_bind, 1, 0);
    my $row = $sth->fetchrow_hashref;
    $total = $row ? $row->{total} + 0 : 0;
    $sth->finish;
  }

  return {
    items      => \@items,
    page       => $page + 0,
    per_page   => $per_page + 0,
    total      => $total + 0,
    total_pages=> ($per_page > 0 ? int(($total + $per_page - 1) / $per_page) : 0),
  };
}

# Data de hoje (YYYY-MM-DD) no fuso `tz` (já validado).
sub hoje ($self, $tz) {
  my ($dia) = $self->schema->storage->dbh->selectrow_array(
    q{SELECT to_char(now() AT TIME ZONE ?, 'YYYY-MM-DD')}, undef, $tz);
  return $dia;
}

# Fuso conhecido pelo Postgres? (`tz` vem do navegador; um nome inválido
# faria o AT TIME ZONE estourar em 500.)
sub fuso_valido ($self, $tz) {
  return 0 unless defined $tz && length $tz <= 64;
  my ($ok) = $self->schema->storage->dbh->selectrow_array(
    'SELECT 1 FROM pg_timezone_names WHERE name = ?', undef, $tz);
  return $ok ? 1 : 0;
}

# Calendário: dias com conversas no intervalo [from, to], com o dia contado
# no fuso `tz` (default UTC) — o mesmo critério do filtro da lista.
# Retorna { "YYYY-MM-DD" => count, ... }
sub calendar_conversas ($self, $gestor_id, $from, $to, $tz = 'UTC') {
  return {} unless $from && $to;

  my $sql = <<'SQL';
    SELECT to_char(created_at AT TIME ZONE ?, 'YYYY-MM-DD') AS dia, COUNT(*) AS total
    FROM clean.chat_conversas
    WHERE gestor_id = ?
      AND (created_at AT TIME ZONE ?)::date BETWEEN ?::date AND ?::date
    GROUP BY dia
    ORDER BY dia
SQL

  my $sth = $self->schema->storage->dbh->prepare($sql);
  $sth->execute($tz, $gestor_id, $tz, $from, $to);

  my %map;
  while (my $row = $sth->fetchrow_hashref) {
    $map{$row->{dia}} = $row->{total} + 0;
  }
  return \%map;
}

# Exporta conversas para Markdown
# $opts = { ids => [1,2,3], all => 1 }
sub export_conversas ($self, $gestor_id, $opts = {}) {
  my @ids = $opts->{ids} ? @{$opts->{ids}} : ();
  my $all = $opts->{all} // 0;

  # `from`/`to`/`tz` recortam por dia (o dia escolhido no calendário) e `q`
  # pela busca (mesmo critério da busca da tela, mas sem o limite de 20),
  # inclusive no "todas": "todas" com um dia ou uma busca na tela são as
  # daquele dia / as que casam com a busca.
  my $q = $opts->{q};
  my @cond = ({ gestor_id => $gestor_id });
  push @cond, { _filtro_dia($opts) } if $opts->{from} || $opts->{to};
  push @cond, { id => { -in => \@ids } } if @ids && !$all;
  push @cond, { id => { -in => \[ <<'SQL', $q ] } } if defined $q && length $q;
SELECT m.conversa_id FROM clean.chat_mensagens m
 WHERE to_tsvector('portuguese', m.content) @@ plainto_tsquery('portuguese', ?)
SQL
  my $where = { -and => \@cond };

  # Sem `prefetch`: o loop abaixo já busca as mensagens com
  # `$c->mensagens->search(...)`, ou seja o prefetch trazia um JOIN que
  # (a) era descartado e (b) deixava `id` ambíguo entre `chat_conversas` e
  # `chat_mensagens` — o filtro por ids estourava com "column reference id
  # is ambiguous" (500) sempre que se exportava uma seleção.
  # Datas no fuso de quem exporta, legíveis ("25/09/2026 23:03"). Antes
  # saía o timestamp cru do banco, em UTC: a conversa das 23h do dia 25 vinha
  # "2026-09-26 02:03:39.129883+00" dentro do arquivo do dia 25. Sem `tz`,
  # UTC, e o arquivo diz que é UTC.
  my $tz       = $opts->{tz} // 'UTC';
  my $sufixo   = defined $opts->{tz} ? '' : ' (UTC)';
  my $local    = \[ "to_char(me.created_at AT TIME ZONE ?, 'DD/MM/YYYY HH24:MI')", $tz ];
  my $rs = $self->schema->resultset('ChatConversa')->search(
    $where,
    { order_by => { -desc => 'created_at' }, '+select' => [$local], '+as' => ['data_local'] },
  );

  my $md = '';
  while (my $c = $rs->next) {
    my $titulo = $c->titulo // 'Sem título';
    my $data   = $c->get_column('data_local') . $sufixo;
    $md .= "# Conversa: $titulo\n";
    $md .= "**Data:** $data\n\n---\n\n";

    my $n = 0;
    my $msgs = $c->mensagens->search({},
      { order_by => 'created_at', '+select' => [$local], '+as' => ['data_local'] });
    for my $m ($msgs->all) {
      next unless $m->role =~ /^(user|assistant)$/;
      $n++ if $m->role eq 'user';
      my $label = $m->role eq 'user' ? "Pergunta $n" : "Resposta $n";
      my $hora  = $m->get_column('data_local') . $sufixo;
      $md .= "## $label\n**$hora** — " . $m->content . "\n\n---\n\n";
    }
  }

  return $md;
}

1;