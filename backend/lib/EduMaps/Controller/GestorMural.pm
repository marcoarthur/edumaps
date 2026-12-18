package EduMaps::Controller::GestorMural;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::Mural;
use EduMaps::Model::Mural::Plano;   # #955: ação e meta do plano
use EduMaps::Model::Mural::Documento;   # #956: documentos
use EduMaps::Model::Mural::Parceria;    # #957: parcerias e a contestação
use EduMaps::Model::Mural::Reuniao;     # #958: as deliberações
use EduMaps::Model::Mural::Consulta;    # #959: as pesquisas, agregadas
use EduMaps::Model::Mural::Rede;        # #961: a rede suspende e o período eleitoral
use EduMaps::Model::Mural::Pdde;        # #960: o demonstrativo do PDDE
use EduMaps::Model::Mural::Identidade;  # #980: a capa, os links e a retirada

# #953 (épico #962): o Mural Público da Escola.
#
# Gestor (sessão + posse do cod_inep; outra escola: 403):
#   GET  /api/gestor/:cod_inep/mural                          o contador e as entradas (todas as situações)
#   GET  /api/gestor/:cod_inep/mural/:tipo/:origem_id         o estado e a prévia (exatamente como vai ao ar)
#   POST /api/gestor/:cod_inep/mural/:tipo/:origem_id/publicar
#   POST /api/gestor/:cod_inep/mural/:tipo/:origem_id/despublicar
#   PUT  /api/gestor/:cod_inep/mural/:tipo/:origem_id/campos    o que só o Mural usa (#955)
# Público (sem login):
#   GET  /api/school/:cod_inep/mural?tipo=&pagina=            o feed: só as publicadas

my $M = 'EduMaps::Model::Mural';
my $ID = 'EduMaps::Model::Mural::Identidade';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _tipo_ok($self) {
  my $tipo = $self->param('tipo');
  return 1 if grep { $_ eq $tipo } @{ $M->tipos };
  $self->render(json => { error => 'Este tipo de conteúdo ainda não vai ao Mural.' }, status => 404);
  return 0;
}

sub painel($self) {
  return unless $self->_gestor_inep_ok;
  my $dbh  = $self->_dbh;
  my $inep = $self->param('cod_inep');
  $M->atualizar($dbh, $inep);
  my $rows = $dbh->selectall_arrayref(
    q{SELECT id FROM clean.mural_entradas WHERE cod_inep = ? ORDER BY atualizado_em DESC, id DESC LIMIT 200},
    undef, $inep);
  $self->render(json => {
    versao => $EduMaps::Model::Mural::VERSAO, selo => $EduMaps::Model::Mural::SELO,
    contador => $M->contador($dbh, $inep),
    contestacoes_pendentes => $M->contestacoes_pendentes($dbh, $inep),
    imagens_pendentes => $ID->pendencias($dbh, $inep),   # #984 (PE-02)
    fora_do_ar => EduMaps::Model::Mural::Rede->fora_do_ar($dbh, $inep),   # #961
    entradas => [ map { $M->entrada($dbh, $_->[0]) } @$rows ],
  });
}

sub mostrar($self) {
  return unless $self->_gestor_inep_ok && $self->_tipo_ok;
  my ($inep, $tipo, $id) = map { $self->param($_) } qw(cod_inep tipo origem_id);
  my $pv = $M->previa($self->_dbh, $inep, $tipo, $id)
    // return $self->render(json => { error => 'Objeto não encontrado nesta escola.' }, status => 404);
  $self->render(json => { %{ $M->estado($self->_dbh, $inep, $tipo, $id) }, previa => $pv });
}

sub publicar($self) {
  return unless $self->_gestor_inep_ok && $self->_tipo_ok;
  my ($inep, $tipo, $id) = map { $self->param($_) } qw(cod_inep tipo origem_id);
  my $r = $M->publicar($self->_dbh, $inep, $tipo, $id, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro}, ($r->{previa} ? (previa => $r->{previa}) : ()) }, status => $r->{status})
    if $r->{erro};
  $self->render(json => $r->{entrada});
}

sub despublicar($self) {
  return unless $self->_gestor_inep_ok && $self->_tipo_ok;
  my ($inep, $tipo, $id) = map { $self->param($_) } qw(cod_inep tipo origem_id);
  my $r = $M->despublicar($self->_dbh, $inep, $tipo, $id, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $r->{entrada});
}

sub campos($self) {
  return unless $self->_gestor_inep_ok && $self->_tipo_ok;
  my ($inep, $tipo, $id) = map { $self->param($_) } qw(cod_inep tipo origem_id);
  my $dados = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $dados eq 'HASH';
  my $r = $M->salvar_campos($self->_dbh, $inep, $tipo, $id, $dados);
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => { %{ $M->estado($self->_dbh, $inep, $tipo, $id) }, previa => $r->{previa} });
}

# #957: as contestações da escola (com o texto) e a resposta do gestor.
sub contestacoes($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => { prazo_dias => $EduMaps::Model::Mural::PRAZO_CONTESTACAO_DIAS,
                          contestacoes => $M->contestacoes($self->_dbh, $self->param('cod_inep')) });
}

sub responder($self) {
  return unless $self->_gestor_inep_ok;
  my $b = $self->req->json // {};
  my $r = $M->responder($self->_dbh, $self->param('cod_inep'), $self->param('id'), $b->{resposta}, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => { ok => \1 });
}

# ---------------------------------------------------------------------------
# #980 (rodada PZ): a identidade da escola no Mural
# ---------------------------------------------------------------------------


sub _base($self) { $self->app->config->{upload_dir} // './var/uploads' }

sub identidade($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

sub links($self) {
  return unless $self->_gestor_inep_ok;
  my $b = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $b eq 'HASH';
  my $r = $ID->salvar_links($self->_dbh, $self->param('cod_inep'), $b->{links}, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

# multipart: imagem (o arquivo já reduzido pelo navegador), texto_alt, declaracao.
sub capa($self) { $self->_enviar('salvar_capa') }

# #981: uma imagem nova na galeria (multipart: imagem, texto_alt, declaracao,
# entrada_id e data_foto opcionais).
sub galeria($self) { $self->_enviar('salvar_galeria', entrada_id => scalar $self->param('entrada_id'), data_foto => scalar $self->param('data_foto')) }

sub _enviar($self, $metodo, %extra) {
  return unless $self->_gestor_inep_ok;
  my $up = $self->req->upload('imagem');
  return $self->render(json => { error => 'Envie a imagem (campo "imagem").' }, status => 400) unless $up && $up->size;
  return $self->render(json => { error => 'A imagem passa de 600 KB.' }, status => 400)
    if $up->size > $EduMaps::Model::Mural::Imagem::MAX_BYTES;
  my $r = $ID->$metodo($self->_dbh, $self->param('cod_inep'), $up->slurp, {
    texto_alt  => scalar $self->param('texto_alt'),
    declaracao => (($self->param('declaracao') // '') =~ /^(1|true|sim)$/ ? 1 : 0),
    base       => $self->_base,
    %extra,
  }, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

# #981: o texto alternativo, a entrada ou a data de uma imagem da galeria.
sub imagem_editar($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400) unless ref $in eq 'HASH';
  my %o = map { exists $in->{$_} ? ($_ => $in->{$_}) : () } qw(texto_alt entrada_id data_foto);
  my $r = $ID->editar_imagem($self->_dbh, $self->param('cod_inep'), $self->param('id'), \%o, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

# #981: a ordem da galeria ({ ids: [..] }).
sub galeria_ordem($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  my $r = $ID->ordenar($self->_dbh, $self->param('cod_inep'), (ref $in eq 'HASH' ? $in->{ids} : undef));
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

# O arquivo, para a prévia do gestor (inclusive a imagem retirada).
sub imagem_arquivo($self) {
  return unless $self->_gestor_inep_ok;
  my $r = $ID->imagem($self->_dbh, $self->param('cod_inep'), $self->param('id'));
  my $abs = $r && $self->_base . "/$r->{caminho}";
  return $self->render(json => { error => 'Imagem não encontrada.' }, status => 404) unless $r && -f $abs;
  _servir_imagem($self, $abs, $r->{mime}, 'private, no-store');
}

sub _servir_imagem($c, $abs, $mime, $cache) {
  my $h = $c->res->headers;
  $h->header('X-Content-Type-Options' => 'nosniff');
  $h->header('Content-Security-Policy' => "default-src 'none'");
  $h->cache_control($cache);
  $h->content_type($mime);
  $c->reply->file($abs);
}

sub imagem_repor($self) {
  return unless $self->_gestor_inep_ok;
  my $r = $ID->repor_escola($self->_dbh, $self->param('cod_inep'), $self->param('id'), $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

sub imagem_apagar($self) {
  return unless $self->_gestor_inep_ok;
  my $r = $ID->apagar($self->_dbh, $self->param('cod_inep'), $self->param('id'), $self->_base, $self->stash('gestor')->{id});
  return $self->render(json => { error => $r->{erro} }, status => $r->{status}) if $r->{erro};
  $self->render(json => $ID->gestor($self->_dbh, $self->param('cod_inep')));
}

# Público: o feed da escola. Escola sem nada publicado responde 200 com a lista
# vazia (o Mural existe para toda escola; vazio não é erro).
sub feed($self) {
  my $tipo = $self->param('tipo');
  return $self->render(json => { error => 'Tipo desconhecido.' }, status => 400)
    if defined $tipo && length $tipo && !grep { $_ eq $tipo } @EduMaps::Model::Mural::ORDEM;
  $self->render(json => $M->feed($self->_dbh, $self->param('cod_inep'),
    tipo => (length($tipo // '') ? $tipo : undef), pagina => $self->param('pagina')));
}

1;
