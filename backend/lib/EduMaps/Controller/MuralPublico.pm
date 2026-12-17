package EduMaps::Controller::MuralPublico;
use Mojo::Base 'Mojolicious::Controller', -signatures;
use utf8;
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Plano;   # os tipos registrados (#955)
use EduMaps::Model::Mural::Documento;   # #956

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
  my $feed = $M->feed($dbh, $inep, tipo => $tipo, pagina => $self->param('pagina'));
  my $ultima = $feed->{total} ? int(($feed->{total} - 1) / $feed->{por_pagina}) + 1 : 1;
  $self->res->headers->cache_control('public, max-age=60');
  $self->render(
    template => 'mural/escola',
    escola   => $esc,
    cod_inep => $inep,
    feed     => $feed,
    ultima   => $ultima,
    tipos    => [ map { [ $_, $feed->{denominador}{$_} ] } grep { $feed->{denominador}{$_} } @{ $M->tipos } ],
    campos   => sub ($c) { $M->campos_texto($c) },
  );
}

# #956: o arquivo da versão atual de um documento publicado no Mural com o
# arquivo público. Qualquer outro caso: 404 (sem dizer se o documento existe).
sub documento ($self) {
  my $dbh = $self->app->schema->storage->dbh;
  my $arq = EduMaps::Model::Mural::Documento->arquivo_publico($dbh, $self->param('cod_inep'), $self->param('id'));
  my $base = $self->app->config->{upload_dir} // './var/uploads';
  return $self->reply->not_found unless $arq && -f "$base/$arq->{caminho}";
  $self->res->headers->header('X-Content-Type-Options' => 'nosniff');
  $self->reply->file("$base/$arq->{caminho}", { filename => $arq->{nome} });
}

1;
