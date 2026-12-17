package EduMaps::Model::Mural::Documento;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Mural;

# #956 (épico #962): documentos da escola no Mural Público (a versão atual).
#
# Vão o nome, o tipo (PPP, regimento, plano…), a versão atual e a data dela e a
# descrição pública opcional. O arquivo da versão atual só vai se o gestor
# escolher (arquivo_publico) — o filtro de dados pessoais lê a projeção, não o
# conteúdo do PDF; o gestor confirma que conferiu. O histórico de versões fica
# privado: o link público serve sempre a versão atual.
#
# Ata não entra como documento (a reunião tem o próprio tipo, #958): o
# documento com "ata" no nome ou nas etiquetas não publica.

our %TIPO_DOCUMENTO = (
  ppp => 'Projeto político-pedagógico', regimento => 'Regimento escolar', plano => 'Plano',
  calendario => 'Calendário', projeto => 'Projeto', relatorio => 'Relatório',
  prestacao_contas => 'Prestação de contas', outro => 'Outro',
);

my $RE_ATA = qr/(?<!\pL)atas?(?!\pL)/i;

sub _doc ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep);
    SELECT d.id, d.nome, array_to_string(d.tags, ' ') AS tags,
           v.versao, v.caminho, v.nome_original, v.mime, v.tamanho,
           to_char(v.criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS versao_data,
           mp.tipo_documento, mp.descricao_publica, COALESCE(mp.arquivo_publico, false) AS arquivo_publico
      FROM clean.escola_documentos d
      LEFT JOIN LATERAL (SELECT * FROM clean.escola_documentos_versoes v
                          WHERE v.documento_id = d.id ORDER BY v.versao DESC LIMIT 1) v ON true
      LEFT JOIN clean.mural_documento_publico mp ON mp.documento_id = d.id
     WHERE d.id = ? AND d.cod_inep = ?
    SQL
}

sub _formato ($d) {
  my ($ext) = ($d->{nome_original} // '') =~ /\.([A-Za-z0-9]{1,5})$/;
  return $ext ? uc $ext : 'arquivo';
}

sub _tamanho ($b) {
  return sprintf('%d KB', ($b + 1023) / 1024) if $b < 1024 * 1024;
  (my $mb = sprintf('%.1f', $b / 1024 / 1024)) =~ s/\./,/;
  return "$mb MB";
}

sub projetar ($dbh, $inep, $id) {
  my $d = _doc($dbh, $inep, $id) or return undef;
  return {
    titulo => $d->{nome},
    (defined $d->{tipo_documento} ? (tipo_documento => $TIPO_DOCUMENTO{ $d->{tipo_documento} }) : ()),
    (defined $d->{versao} ? (versao => 0 + $d->{versao}, versao_data => $d->{versao_data}) : ()),
    (defined $d->{descricao_publica} ? (resumo => $d->{descricao_publica}) : ()),
    ($d->{arquivo_publico} && defined $d->{versao}
      ? (arquivo => { url => "/mural/$inep/documento/$d->{id}", formato => _formato($d), tamanho => _tamanho($d->{tamanho} // 0) })
      : ()),
  };
}

sub publicavel ($dbh, $inep, $id, $proj) {
  my $d = _doc($dbh, $inep, $id) or return 'Documento não encontrado.';
  return 'Atas entram no Mural pela reunião, não como documento.' if "$d->{nome} $d->{tags}" =~ $RE_ATA;
  return 'O documento ainda não tem arquivo.' unless defined $d->{versao};
  return 'Informe o tipo do documento (PPP, regimento, plano…).' unless defined $d->{tipo_documento};
  return undef;
}

# O arquivo da versão atual, se o documento está no Mural com o arquivo público.
# { abs_rel => caminho relativo ao upload_dir, nome } ou undef.
sub arquivo_publico ($class, $dbh, $inep, $id) {
  EduMaps::Model::Mural->atualizar($dbh, $inep);
  my ($pub) = $dbh->selectrow_array(<<~'SQL', undef, $inep, $id);
    SELECT 1 FROM clean.mural_entradas
     WHERE cod_inep = ? AND tipo = 'documento' AND origem_id = ? AND estado = 'publicado'
    SQL
  return undef unless $pub;
  my $d = _doc($dbh, $inep, $id) or return undef;
  return undef unless $d->{arquivo_publico} && defined $d->{caminho};
  return { caminho => $d->{caminho}, nome => $d->{nome_original} };
}

sub _texto ($v) {
  return undef unless defined $v && !ref $v;
  $v =~ s/^\s+|\s+$//g;
  return length $v ? $v : undef;
}

sub _bool ($v) { ($v && !(ref $v && !$$v)) ? 1 : 0 }

sub campos_ler ($dbh, $inep, $id) {
  my $d = _doc($dbh, $inep, $id) or return {};
  return { tipo_documento => $d->{tipo_documento}, descricao_publica => $d->{descricao_publica},
           arquivo_publico => ($d->{arquivo_publico} ? \1 : \0),
           tipos => [ map { { valor => $_, rotulo => $TIPO_DOCUMENTO{$_} } } qw(ppp regimento plano calendario projeto relatorio prestacao_contas outro) ] };
}

sub campos_salvar ($dbh, $inep, $id, $p) {
  my $tipo = _texto($p->{tipo_documento});
  my $desc = _texto($p->{descricao_publica});
  my $arq  = _bool($p->{arquivo_publico});
  return 'Tipo de documento desconhecido.' if defined $tipo && !$TIPO_DOCUMENTO{$tipo};
  return 'A descrição pública tem até 280 caracteres.' if defined $desc && length $desc > 280;
  return 'Para publicar o arquivo, confirme que conferiu que ele não tem dado pessoal.'
    if $arq && !_bool($p->{conferi_arquivo});
  $dbh->do(<<~'SQL', undef, $id, $tipo, $desc, $arq);
    INSERT INTO clean.mural_documento_publico (documento_id, tipo_documento, descricao_publica, arquivo_publico)
    VALUES (?, ?, ?, ?::int::boolean)
    ON CONFLICT (documento_id) DO UPDATE
       SET tipo_documento = EXCLUDED.tipo_documento, descricao_publica = EXCLUDED.descricao_publica,
           arquivo_publico = EXCLUDED.arquivo_publico, atualizado_em = now()
    SQL
  return undef;
}

sub _total ($dbh, $inep) {
  my ($n) = $dbh->selectrow_array(<<~'SQL', undef, $inep);
    SELECT count(*) FROM clean.escola_documentos d
     WHERE d.cod_inep = ?
       AND EXISTS (SELECT 1 FROM clean.escola_documentos_versoes v WHERE v.documento_id = d.id)
       AND (d.nome || ' ' || array_to_string(d.tags, ' ')) !~* '(^|[^[:alpha:]])atas?([^[:alpha:]]|$)'
    SQL
  return $n;
}

EduMaps::Model::Mural->registrar_tipo('documento',
  rotulo     => 'Documento',
  projetar   => \&projetar,
  publicavel => \&publicavel,
  total      => \&_total,
  campos     => { ler => \&campos_ler, salvar => \&campos_salvar },
);

1;
