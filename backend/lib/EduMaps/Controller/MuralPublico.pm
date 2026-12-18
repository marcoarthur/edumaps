package EduMaps::Controller::MuralPublico;
use Mojo::Base 'Mojolicious::Controller', -signatures;
use utf8;
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Plano;   # os tipos registrados (#955)
use EduMaps::Model::Mural::Documento;   # #956
use EduMaps::Model::Mural::Parceria;    # #957
use EduMaps::Model::Mural::Reuniao;     # #958: as deliberações
use EduMaps::Model::Mural::Consulta;    # #959: as pesquisas, agregadas
use EduMaps::Model::Mural::Pdde;        # #960: o demonstrativo do PDDE
use EduMaps::Model::Mural::Identidade; # #980: a capa e os links
use EduMaps::Controller::GestorMural ();
use Digest::SHA qw(hmac_sha256_hex);
use EduMaps::Util::ClientIP qw(client_ip_app);   # o IP real atrás do nginx (#335)

# #954 (épico #962): a página pública do Mural da escola, GET /mural/:cod_inep.
# HTML renderizado no servidor, sem login e sem JavaScript, para ser lida por
# quem não tem a SPA e indexada pelos buscadores (MP-08). Só o publicado; o
# selo em cada entrada, o denominador por tipo e o aviso de que o Mural é
# voluntário e não substitui o portal de transparência. Texto curto.

my $M = 'EduMaps::Model::Mural';

sub pagina ($self) {
  my $dbh  = $self->app->schema->storage->dbh;
  my $inep = $self->param('cod_inep');
  my $esc  = $dbh->selectrow_hashref(<<~'SQL', undef, $inep);
    SELECT no_entidade AS nome, no_municipio AS municipio, sg_uf AS uf
      FROM clean.censo_escolas WHERE co_entidade = ?
     ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  unless ($esc) {
    $self->res->headers->header('X-Robots-Tag' => 'noindex');
    return $self->render(template => 'mural/nao_encontrada', status => 404, cod_inep => $inep);
  }
  my $tipo = $self->param('tipo');
  $tipo = undef unless defined $tipo && $EduMaps::Model::Mural::TIPOS{$tipo};
  my $feed = $M->feed($dbh, $inep, tipo => $tipo, pagina => $self->param('pagina'), com_id => 1);
  my $ultima = $feed->{total} ? int(($feed->{total} - 1) / $feed->{por_pagina}) + 1 : 1;
  # #961 (MP-05): a suspensão sai do ar em menos de um segundo; sem cópia em cache.
  $self->res->headers->cache_control('no-cache');
  $self->render(
    template => 'mural/escola',
    escola   => $esc,
    cod_inep => $inep,
    feed     => $feed,
    ultima   => $ultima,
    tipos    => [ map { [ $_, $feed->{denominador}{$_} ] } grep { $feed->{denominador}{$_} } @{ $M->tipos } ],
    campos   => sub ($c) { $M->campos_texto($c) },
    aviso_contestacao => scalar $self->param('contestacao'),
    identidade => EduMaps::Model::Mural::Identidade->publico($dbh, $inep),   # #980
    aviso_retirada => scalar $self->param('retirada'),
    prazo_contestacao => $EduMaps::Model::Mural::PRAZO_CONTESTACAO_DIAS,
  );
}

# #956: o arquivo da versão atual de um documento publicado no Mural com o
# arquivo público. Qualquer outro caso: 404 (sem dizer se o documento existe).
sub documento ($self) {
  my $dbh = $self->app->schema->storage->dbh;
  require EduMaps::Model::Mural::Rede;    # #961: fora do ar, o arquivo também sai
  return $self->reply->not_found if EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $self->param('cod_inep'));
  my $arq = EduMaps::Model::Mural::Documento->arquivo_publico($dbh, $self->param('cod_inep'), $self->param('id'));
  my $base = $self->app->config->{upload_dir} // './var/uploads';
  return $self->reply->not_found unless $arq && -f "$base/$arq->{caminho}";
  $self->res->headers->header('X-Content-Type-Options' => 'nosniff');
  $self->reply->file("$base/$arq->{caminho}", { filename => $arq->{nome} });
}

# #980: a imagem no ar (a capa). Retirada, removida ou fora do ar: 404. Sem
# cópia em cache, para a retirada valer na hora.
sub imagem ($self) {
  my $dbh = $self->app->schema->storage->dbh;
  my $arq = EduMaps::Model::Mural::Identidade->arquivo_publico($dbh, $self->param('cod_inep'), $self->param('id'));
  my $abs = $arq && ($self->app->config->{upload_dir} // './var/uploads') . "/$arq->{caminho}";
  return $self->reply->not_found unless $arq && -f $abs;
  EduMaps::Controller::GestorMural::_servir_imagem($self, $abs, $arq->{mime}, 'no-cache');
}

# #980 (PZ-08): "pedir a retirada desta imagem", formulário HTML sem login.
# A imagem sai do ar no primeiro pedido. Isca e limite por origem como a
# contestação. Volta para a página com ?retirada=ok|curta|limite|erro.
sub retirada ($self) {
  my $inep = $self->param('cod_inep');
  my $dest = sub ($st) { $self->redirect_to("/mural/$inep?retirada=$st") };
  return $dest->('ok') if length($self->param('site') // '');
  my $hash = hmac_sha256_hex(client_ip_app($self), $self->app->secrets->[0] // 'mural');
  my $r = EduMaps::Model::Mural::Identidade->pedir_retirada($self->app->schema->storage->dbh, $inep,
    $self->param('id'), $self->param('motivo'), $hash);
  return $dest->($r->{revisada} ? 'revisada' : 'ok') if $r->{ok};   # #984: a revisada fica no ar
  return $dest->($r->{status} == 429 ? 'limite' : $r->{status} == 400 ? 'curta' : 'erro');
}

# #957 (MP-07): "contestar esta informação", formulário HTML sem login. O
# campo "site" é isca para robôs (escondido; preenchido, descarta em silêncio).
# Volta para a página com ?contestacao=ok|erro|limite.
sub contestar ($self) {
  my $inep = $self->param('cod_inep');
  my $dest = sub ($st) { $self->redirect_to("/mural/$inep?contestacao=$st") };
  return $dest->('ok') if length($self->param('site') // '');
  my $ip   = client_ip_app($self);   # #980: atrás do nginx, remote_address é o do nginx
  my $hash = hmac_sha256_hex($ip, $self->app->secrets->[0] // 'mural');
  my $r = $M->contestar($self->app->schema->storage->dbh, $inep, $self->param('entrada'), $self->param('texto'), $hash);
  return $dest->('ok') if $r->{ok};
  return $dest->($r->{status} == 429 ? 'limite' : $r->{status} == 400 ? 'curta' : 'erro');
}

1;
