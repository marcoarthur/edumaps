package EduMaps::Model::Mural::Identidade;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON ();
use Mojo::URL;
use Mojo::File ();
use Digest::SHA ();
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Imagem;

# #980 (rodada PZ): a identidade da escola no Mural.
#
#   * os links das redes sociais (PZ-03): só links, nunca o feed embutido; de
#     domínios aceitos, em https; a rede escolhe quais redes as escolas podem
#     ligar (PZ-05);
#   * a capa (PZ-01, PZ-02, PZ-04, PZ-09, PZ-10): uma imagem, sem pessoa
#     identificável, com a declaração a cada envio e o texto alternativo; o
#     arquivo publicado é o conferido e limpo (Mural::Imagem);
#   * o pedido de retirada (PZ-08): sem login; a imagem sai do ar no primeiro
#     pedido, até a escola ou a rede revisar. A rede vê os pedidos no painel
#     dela, retira e repõe qualquer imagem (PZ-02). A imagem retirada pela
#     rede só a rede repõe.
#
# O fora do ar da rede (#961: suspensão e período eleitoral) tira também a
# capa e os links: quem lê confere Mural::Rede->fora_do_ar antes.

# As redes aceitas, na ordem da tela. `hosts`: o host exato; `sufixos`: o
# host termina com um deles (os sites oficiais).
our @REDES = (
  { rede => 'instagram', rotulo => 'Instagram', hosts => [qw(instagram.com www.instagram.com)] },
  { rede => 'facebook',  rotulo => 'Facebook',  hosts => [qw(facebook.com www.facebook.com m.facebook.com)] },
  { rede => 'youtube',   rotulo => 'YouTube',   hosts => [qw(youtube.com www.youtube.com m.youtube.com)] },
  { rede => 'tiktok',    rotulo => 'TikTok',    hosts => [qw(tiktok.com www.tiktok.com)] },
  { rede => 'site',      rotulo => 'Site oficial', sufixos => [qw(.gov.br .edu.br)] },
);
our %REDE = map { ($_->{rede} => $_) } @REDES;

our $DECLARACAO = 'Declaro que a imagem não mostra criança, adolescente ou outra pessoa identificável, '
  . 'nem nomes, símbolos ou slogans de gestão (promoção pessoal).';
our $AVISO_LINKS = 'Perfis mantidos pela escola. O EduMaps não confere o conteúdo deles.';
our $ALT_MIN = 10;
our $ALT_MAX = 200;
our $LIMITE_PEDIDOS_DIA = 3;

sub _trim ($v) { $v = '' unless defined $v && !ref $v; $v =~ s/^\s+|\s+$//g; $v }

# ---------------------------------------------------------------------------
# As redes sociais
# ---------------------------------------------------------------------------

# A rede (tp_dependencia, co_municipio) da escola, pelo Censo mais recente.
sub rede_da_escola ($class, $dbh, $inep) {
  my $r = $dbh->selectrow_arrayref(<<~'SQL', undef, $inep);
    SELECT tp_dependencia, co_municipio FROM clean.censo_escolas
     WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  return $r ? [ 0 + $r->[0], 0 + $r->[1] ] : undef;
}

# As redes que a rede permite (sem linha: todas).
sub redes_permitidas ($class, $dbh, $dep, $mun) {
  my ($arr) = $dbh->selectrow_array(
    q{SELECT redes FROM clean.mural_rede_redes_sociais WHERE tp_dependencia = ? AND co_municipio = ?}, undef, $dep, $mun);
  return [ map { $_->{rede} } @REDES ] unless $arr;
  my %ok = map { ($_ => 1) } @$arr;
  return [ grep { $ok{$_} } map { $_->{rede} } @REDES ];
}

sub redes_permitidas_escola ($class, $dbh, $inep) {
  my $r = $class->rede_da_escola($dbh, $inep) // return [ map { $_->{rede} } @REDES ];
  return $class->redes_permitidas($dbh, @$r);
}

# undef (ok) ou [status, erro].
sub definir_redes ($class, $dbh, $gid, $dep, $mun, $redes) {
  return [ 400, 'Informe a lista de redes.' ] unless ref $redes eq 'ARRAY';
  my %v = map { ($_ => 1) } grep { defined && !ref && $REDE{$_} } @$redes;
  return [ 400, 'Rede desconhecida.' ] if grep { !defined || ref || !$REDE{$_} } @$redes;
  my @lista = grep { $v{$_} } map { $_->{rede} } @REDES;
  $dbh->do(<<~'SQL', undef, $dep, $mun, \@lista, $gid);
    INSERT INTO clean.mural_rede_redes_sociais (tp_dependencia, co_municipio, redes, definido_por)
    VALUES (?, ?, ?, ?)
    ON CONFLICT (tp_dependencia, co_municipio)
    DO UPDATE SET redes = EXCLUDED.redes, definido_em = now(), definido_por = EXCLUDED.definido_por
    SQL
  return undef;
}

# A URL normalizada, se é da rede e aceitável; senão { erro }.
sub conferir_link ($class, $rede, $url) {
  my $def = $REDE{ $rede // '' } // return { erro => 'Rede desconhecida.' };
  $url = _trim($url);
  return { erro => "O endereço do $def->{rotulo} está vazio." } unless length $url;
  return { erro => 'O endereço passa de 300 caracteres.' } if length $url > 300;
  return { erro => 'O endereço tem espaços ou caracteres inválidos.' } if $url =~ /[\s<>"'\\]/ || $url =~ /[^\x21-\x7E]/;
  my $u = Mojo::URL->new($url);
  return { erro => 'Use o endereço completo, começando com https://.' } unless ($u->scheme // '') eq 'https';
  return { erro => 'O endereço não pode ter usuário, senha ou porta.' } if defined $u->userinfo || defined $u->port;
  my $host = lc($u->host // '');
  my $ok = $def->{hosts} ? (grep { $host eq $_ } @{ $def->{hosts} })
                         : (grep { length($host) > length($_) && substr($host, -length $_) eq $_ } @{ $def->{sufixos} });
  unless ($ok) {
    return { erro => $def->{sufixos}
      ? 'O site oficial precisa ser um endereço .gov.br ou .edu.br.'
      : "O endereço não é do $def->{rotulo} ($def->{hosts}[0])." };
  }
  return { erro => "Informe o perfil da escola no $def->{rotulo}, não só o endereço do site." }
    if $def->{hosts} && ($u->path->to_string eq '' || $u->path->to_string eq '/');
  $u->host($host);
  return { url => $u->to_string };
}

# Os links gravados (todos, para o gestor).
sub links ($class, $dbh, $inep) {
  my ($j) = $dbh->selectrow_array(q{SELECT links::text FROM clean.mural_identidade WHERE cod_inep = ?}, undef, $inep);
  my $l = defined $j ? (eval { Mojo::JSON::decode_json($j) } // []) : [];
  return [ grep { ref eq 'HASH' && $REDE{ $_->{rede} // '' } } @$l ];
}

# Grava a lista inteira ([{rede, url}], uma por rede). { links } ou { erro, status }.
sub salvar_links ($class, $dbh, $inep, $links, $gid) {
  return { erro => 'Informe a lista de links.', status => 400 } unless ref $links eq 'ARRAY';
  my %perm = map { ($_ => 1) } @{ $class->redes_permitidas_escola($dbh, $inep) };
  my (%visto, @ok);
  for my $l (@$links) {
    return { erro => 'Cada link tem a rede e o endereço.', status => 400 } unless ref $l eq 'HASH';
    my $rede = $l->{rede} // '';
    next if !length _trim($l->{url});    # vazio: sem link desta rede
    my $def = $REDE{$rede} // return { erro => 'Rede desconhecida.', status => 400 };
    return { erro => "A secretaria de educação não permite links do $def->{rotulo} no Mural.", status => 400 } unless $perm{$rede};
    return { erro => "Só um link do $def->{rotulo}.", status => 400 } if $visto{$rede}++;
    my $c = $class->conferir_link($rede, $l->{url});
    return { erro => $c->{erro}, status => 400 } if $c->{erro};
    push @ok, { rede => $rede, url => $c->{url} };
  }
  my $ord = 0;
  my %pos = map { ($_->{rede} => $ord++) } @REDES;
  @ok = sort { $pos{ $a->{rede} } <=> $pos{ $b->{rede} } } @ok;
  $dbh->do(<<~'SQL', undef, $inep, Mojo::JSON::encode_json(\@ok), $gid);
    INSERT INTO clean.mural_identidade (cod_inep, links, atualizado_por) VALUES (?, ?::jsonb, ?)
    ON CONFLICT (cod_inep) DO UPDATE SET links = EXCLUDED.links, atualizado_em = now(), atualizado_por = EXCLUDED.atualizado_por
    SQL
  return { links => \@ok };
}

# ---------------------------------------------------------------------------
# A capa
# ---------------------------------------------------------------------------

my $COLS_IMG = q{id, cod_inep, papel, caminho, mime, largura, altura, tamanho, texto_alt,
  to_char(enviada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS enviada_em,
  to_char(retirada_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS retirada_em, retirada_por, retirada_motivo};

sub _imagem_json ($r, %o) {
  return undef unless $r;
  my $i = { map { ($_ => $r->{$_}) } qw(id papel mime largura altura tamanho texto_alt enviada_em) };
  $i->{$_} += 0 for qw(id largura altura tamanho);
  $i->{retirada} = defined $r->{retirada_em}
    ? { em => $r->{retirada_em}, por => $r->{retirada_por}, motivo => ($r->{retirada_por} eq 'rede' ? $r->{retirada_motivo} : undef) }
    : undef;
  $i->{url} = $o{url} if $o{url};
  return $i;
}

sub _capa_row ($dbh, $inep) {
  $dbh->selectrow_hashref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE cod_inep = ? AND papel = 'capa' AND removida_em IS NULL}, undef, $inep);
}

# A imagem ativa (não removida) desta escola, ou undef.
sub imagem ($class, $dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE id = ? AND cod_inep = ? AND removida_em IS NULL}, undef, $id, $inep);
}

# O arquivo de uma imagem no ar (para a página pública): { caminho, mime } ou undef.
sub arquivo_publico ($class, $dbh, $inep, $id) {
  my $r = $class->imagem($dbh, $inep, $id) // return undef;
  return undef if defined $r->{retirada_em};
  require EduMaps::Model::Mural::Rede;
  return undef if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  return { caminho => $r->{caminho}, mime => $r->{mime} };
}

# Grava a capa. $bytes: o arquivo enviado; $o: { texto_alt, declaracao, base }.
# { imagem } ou { erro, status }.
sub salvar_capa ($class, $dbh, $inep, $bytes, $o, $gid) {
  return { erro => 'Marque a declaração: a imagem não mostra pessoa identificável nem promoção pessoal.', status => 400 }
    unless $o->{declaracao};
  my $alt = _trim($o->{texto_alt});
  return { erro => "Descreva a imagem em $ALT_MIN a $ALT_MAX caracteres (o texto alternativo, para quem não vê a imagem).", status => 400 }
    if length $alt < $ALT_MIN || length $alt > $ALT_MAX;
  my $prob = EduMaps::Model::Mural->pii_problemas({ texto_alt => $alt });
  return { erro => "O texto alternativo $prob->[0]{motivo}: não escreva dado pessoal.", status => 400 } if @$prob;
  my $c = EduMaps::Model::Mural::Imagem->conferir($bytes);
  return { erro => $c->{erro}, status => 400 } if $c->{erro};

  my $sha = Digest::SHA::sha1_hex($c->{bytes});
  my $uuid = Digest::SHA::sha1_hex(join '|', time, $$, rand, $sha);
  my $rel  = "$inep/mural/$uuid.$c->{ext}";
  my $abs  = Mojo::File->new($o->{base}, $rel);
  my $ok = eval { $abs->dirname->make_path; $abs->spew($c->{bytes}); 1 };
  return { erro => 'Não foi possível salvar a imagem.', status => 500 } unless $ok;

  my $antiga = _capa_row($dbh, $inep);
  my $id = eval {
    $dbh->begin_work;
    $dbh->do(q{UPDATE clean.mural_imagens SET removida_em = now() WHERE id = ?}, undef, $antiga->{id}) if $antiga;
    my ($novo) = $dbh->selectrow_array(<<~'SQL', undef, $inep, $rel, @{$c}{qw(mime largura altura tamanho)}, $sha, $alt, $DECLARACAO, $gid);
      INSERT INTO clean.mural_imagens (cod_inep, papel, caminho, mime, largura, altura, tamanho, sha1, texto_alt, declaracao, enviada_por)
      VALUES (?, 'capa', ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
      SQL
    $dbh->commit;
    $novo;
  };
  unless ($id) {
    eval { $dbh->rollback };
    unlink "$abs";
    return { erro => 'Não foi possível gravar a imagem.', status => 500 };
  }
  unlink Mojo::File->new($o->{base}, $antiga->{caminho})->to_string if $antiga;
  return { imagem => _imagem_json($class->imagem($dbh, $inep, $id)) };
}

# Apaga uma imagem (a escola): removida, o arquivo também; resolve os pedidos.
# A retirada pela rede: a escola não apaga para repor (pode só apagar).
sub apagar ($class, $dbh, $inep, $id, $base, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return { erro => 'Imagem não encontrada.', status => 404 };
  $dbh->do(q{UPDATE clean.mural_imagens SET removida_em = now() WHERE id = ?}, undef, $r->{id});
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET resolvido_em = now(), resolvido_por = ?, decisao = 'apagar'
              WHERE imagem_id = ? AND resolvido_em IS NULL}, undef, $gid, $r->{id});
  unlink Mojo::File->new($base, $r->{caminho})->to_string;
  return { ok => 1 };
}

# A escola repõe a imagem retirada por pedido (a retirada pela rede, não).
sub repor_escola ($class, $dbh, $inep, $id, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return { erro => 'Imagem não encontrada.', status => 404 };
  return { erro => 'A imagem não está retirada.', status => 409 } unless defined $r->{retirada_em};
  return { erro => 'A secretaria de educação retirou esta imagem; só ela pode repor.', status => 403 } if $r->{retirada_por} eq 'rede';
  $class->_repor($dbh, $r->{id}, $gid);
  return { imagem => _imagem_json($class->imagem($dbh, $inep, $id)) };
}

sub _repor ($class, $dbh, $id, $gid) {
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = NULL, retirada_por = NULL, retirada_gestor = NULL, retirada_motivo = NULL
              WHERE id = ?}, undef, $id);
  $dbh->do(q{UPDATE clean.mural_imagem_pedidos SET resolvido_em = now(), resolvido_por = ?, decisao = 'repor'
              WHERE imagem_id = ? AND resolvido_em IS NULL}, undef, $gid, $id);
}

# A rede retira (com o motivo) ou repõe. undef (ok) ou [status, erro].
sub retirar_rede ($class, $dbh, $inep, $id, $motivo, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return [ 404, 'Imagem não encontrada.' ];
  $motivo = _trim($motivo);
  return [ 400, 'Escreva o motivo da retirada (10 a 500 caracteres).' ] if length $motivo < 10 || length $motivo > 500;
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = now(), retirada_por = 'rede', retirada_gestor = ?, retirada_motivo = ?
              WHERE id = ?}, undef, $gid, $motivo, $r->{id});
  return undef;
}

sub repor_rede ($class, $dbh, $inep, $id, $gid) {
  my $r = $class->imagem($dbh, $inep, $id) // return [ 404, 'Imagem não encontrada.' ];
  return [ 409, 'A imagem não está retirada.' ] unless defined $r->{retirada_em};
  $class->_repor($dbh, $r->{id}, $gid);
  return undef;
}

# ---------------------------------------------------------------------------
# O pedido de retirada (sem login)
# ---------------------------------------------------------------------------

sub pedir_retirada ($class, $dbh, $inep, $id, $motivo, $origem_hash) {
  my $r = $class->imagem($dbh, $inep, $id);
  return { erro => 'Imagem não encontrada.', status => 404 } unless $r && !defined $r->{retirada_em};
  require EduMaps::Model::Mural::Rede;
  return { erro => 'O Mural está fora do ar.', status => 404 } if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  $motivo = _trim($motivo);
  return { erro => 'Explique o motivo em 10 a 1000 caracteres.', status => 400 } if length $motivo < 10 || length $motivo > 1000;
  my ($n) = $dbh->selectrow_array(
    q{SELECT count(*) FROM clean.mural_imagem_pedidos WHERE origem_hash = ? AND criado_em > now() - interval '24 hours'},
    undef, $origem_hash);
  return { erro => 'Muitos pedidos enviados daqui hoje. Tente amanhã.', status => 429 } if $n >= $LIMITE_PEDIDOS_DIA;
  $dbh->begin_work;
  $dbh->do(q{INSERT INTO clean.mural_imagem_pedidos (imagem_id, motivo, origem_hash) VALUES (?, ?, ?)}, undef, $r->{id}, $motivo, $origem_hash);
  $dbh->do(q{UPDATE clean.mural_imagens SET retirada_em = now(), retirada_por = 'pedido' WHERE id = ? AND retirada_em IS NULL}, undef, $r->{id});
  $dbh->commit;
  return { ok => 1 };
}

# Os pedidos de uma imagem (para a escola e a rede), os abertos primeiro.
sub pedidos ($class, $dbh, $id) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $id);
    SELECT id, motivo, to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS em, decisao,
           (resolvido_em IS NULL) AS aberto
      FROM clean.mural_imagem_pedidos WHERE imagem_id = ? ORDER BY resolvido_em IS NOT NULL, criado_em DESC LIMIT 50
    SQL
  $_->{id} += 0, $_->{aberto} = $_->{aberto} ? \1 : \0 for @$rows;
  return $rows;
}

# ---------------------------------------------------------------------------
# O que cada um vê
# ---------------------------------------------------------------------------

sub _regras ($class = undef) {
  { max_bytes => $EduMaps::Model::Mural::Imagem::MAX_BYTES, max_lado => $EduMaps::Model::Mural::Imagem::MAX_LADO,
    min_lado => $EduMaps::Model::Mural::Imagem::MIN_LADO, alt_min => $ALT_MIN, alt_max => $ALT_MAX,
    formatos => [qw(image/jpeg image/webp)], declaracao => $DECLARACAO }
}

sub redes_def ($class = undef) { [ map { +{ rede => $_->{rede}, rotulo => $_->{rotulo},
  exemplo => ($_->{hosts} ? "https://$_->{hosts}[1]/…" : 'https://….gov.br ou https://….edu.br') } } @REDES ] }

# Para o gestor: tudo, inclusive o retirado e os pedidos.
sub gestor ($class, $dbh, $inep) {
  my $capa = _imagem_json(_capa_row($dbh, $inep));
  $capa->{pedidos} = $class->pedidos($dbh, $capa->{id}) if $capa;
  return {
    capa => $capa,
    links => $class->links($dbh, $inep),
    redes => redes_def(),
    redes_permitidas => $class->redes_permitidas_escola($dbh, $inep),
    regras => _regras(),
    aviso_links => $AVISO_LINKS,
  };
}

# Para a página pública: a capa no ar e os links permitidos. Fora do ar: nada.
sub publico ($class, $dbh, $inep) {
  require EduMaps::Model::Mural::Rede;
  return { capa => undef, links => [] } if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep);
  my $r = _capa_row($dbh, $inep);
  my $capa = $r && !defined $r->{retirada_em} ? _imagem_json($r, url => "/mural/$inep/imagem/$r->{id}") : undef;
  my %perm = map { ($_ => 1) } @{ $class->redes_permitidas_escola($dbh, $inep) };
  my @links = map { +{ %$_, rotulo => $REDE{ $_->{rede} }{rotulo} } } grep { $perm{ $_->{rede} } } @{ $class->links($dbh, $inep) };
  return { capa => $capa, links => \@links, aviso_links => $AVISO_LINKS };
}

# Para a rede: por escola, a capa (inclusive a retirada) e os pedidos abertos.
sub rede ($class, $dbh, $ineps) {
  my $rows = $dbh->selectall_arrayref(
    qq{SELECT $COLS_IMG FROM clean.mural_imagens WHERE cod_inep = ANY(?) AND removida_em IS NULL ORDER BY id}, { Slice => {} }, $ineps);
  my %por;
  for my $r (@$rows) {
    my $i = _imagem_json($r, url => "/api/rede/mural/imagens/$r->{id}");
    $i->{pedidos} = [ grep { ${ $_->{aberto} } } @{ $class->pedidos($dbh, $r->{id}) } ];
    push @{ $por{ $r->{cod_inep} } }, $i;
  }
  return \%por;
}

1;
