package EduMaps::Model::Mural::Reuniao;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Mural;

# #958 (épico #962): as deliberações das reuniões no Mural Público.
#
# A ata nunca vai a público (MP-01): ela é texto livre e cita aluno, família e
# servidor. Vão o título, a data e as "deliberações para o Mural", escritas
# pelo gestor para publicar (passam pelo filtro de dados pessoais), e, se
# houver, "aprovada pelo conselho escolar em dd/mm/aaaa". Nunca vão: a ata, a
# pauta, os participantes, o local, o link e os anexos.
#
# Só a reunião realizada, com as deliberações escritas, publica.

sub _data_br ($v) { defined $v && $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : undef }

sub _reu ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep);
    SELECT r.id, r.titulo, r.status,
           to_char(r.quando AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS data,
           mp.deliberacoes, mp.conselho_aprovou_em::text AS conselho_aprovou_em
      FROM clean.reunioes r
      LEFT JOIN clean.mural_reuniao_publica mp ON mp.reuniao_id = r.id
     WHERE r.id = ? AND r.cod_inep = ?
    SQL
}

sub projetar ($dbh, $inep, $id) {
  my $r = _reu($dbh, $inep, $id) or return undef;
  return {
    titulo => $r->{titulo},
    data   => $r->{data},
    (defined $r->{deliberacoes} ? (deliberacoes => $r->{deliberacoes}) : ()),
    (defined $r->{conselho_aprovou_em}
      ? (conselho => 'Aprovada pelo conselho escolar em ' . _data_br($r->{conselho_aprovou_em})) : ()),
  };
}

sub publicavel ($dbh, $inep, $id, $proj) {
  my $r = _reu($dbh, $inep, $id) or return 'Reunião não encontrada.';
  return 'Só a reunião realizada vai ao Mural.' unless $r->{status} eq 'realizada';
  return 'Escreva as deliberações para o Mural (a ata nunca é publicada).' unless defined $r->{deliberacoes};
  return undef;
}

sub _total ($dbh, $inep) {
  my ($n) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.reunioes WHERE cod_inep = ? AND status = 'realizada'}, undef, $inep);
  return $n;
}

sub campos_ler ($dbh, $inep, $id) {
  my $r = _reu($dbh, $inep, $id) or return {};
  return { deliberacoes => $r->{deliberacoes}, conselho_aprovou_em => $r->{conselho_aprovou_em} };
}

sub campos_salvar ($dbh, $inep, $id, $p) {
  my $d = $p->{deliberacoes};
  $d = undef if ref $d;
  if (defined $d) { $d =~ s/^\s+|\s+$//g; $d = undef unless length $d }
  my $c = $p->{conselho_aprovou_em};
  $c = undef if ref $c || (defined $c && $c eq '');
  return 'As deliberações têm de 10 a 3000 caracteres.' if defined $d && (length $d < 10 || length $d > 3000);
  if (defined $c) {
    return 'Data de aprovação inválida (use AAAA-MM-DD).' unless $c =~ /^\d{4}-\d{2}-\d{2}$/;
    my $ok = eval {
      ($dbh->selectrow_array(q{SELECT ?::date <= (now() AT TIME ZONE 'America/Sao_Paulo')::date}, undef, $c))[0];
    };
    return 'Data de aprovação inválida (use AAAA-MM-DD).' if $@;
    return 'A data de aprovação não pode ser no futuro.' unless $ok;
  }
  $dbh->do(<<~'SQL', undef, $id, $d, $c);
    INSERT INTO clean.mural_reuniao_publica (reuniao_id, deliberacoes, conselho_aprovou_em) VALUES (?, ?, ?)
    ON CONFLICT (reuniao_id) DO UPDATE
       SET deliberacoes = EXCLUDED.deliberacoes, conselho_aprovou_em = EXCLUDED.conselho_aprovou_em, atualizado_em = now()
    SQL
  return undef;
}

EduMaps::Model::Mural->registrar_tipo('reuniao',
  rotulo     => 'Reunião',
  projetar   => \&projetar,
  publicavel => \&publicavel,
  total      => \&_total,
  campos     => { ler => \&campos_ler, salvar => \&campos_salvar },
);

1;
