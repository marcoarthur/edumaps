package EduMaps::Model::Mural::Parceria;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Mural;

# #957 (épico #962): parcerias (relações institucionais) no Mural Público.
#
# Só entidade com CNPJ válido publica (MP-02): a relação com família,
# comunidade ou pessoa física nunca vai ao Mural. Vão o nome da entidade, o
# CNPJ, o assunto, a finalidade, a situação, a vigência e a base legal (texto
# livre, campo do Mural). Com o CNPJ na base das associações (associacoes-v1),
# vão também a situação cadastral (ativa na Receita) e a área de atuação.
# Nunca vão: o responsável externo, o e-mail, o telefone, o endereço, as
# observações e a descrição interna.
#
# A parceria é contestável (MP-07): ver EduMaps::Model::Mural::contestar.
#
# A área temática só aparece quando vem da base das associações (decisão do
# developer em 17/12: nem tags livres nem lista própria).

my %STATUS = (aberta => 'Aberta', em_andamento => 'Em andamento', aguardando => 'Aguardando',
              concluida => 'Concluída', cancelada => 'Cancelada');

my $SEM_CNPJ = 'Só entidade com CNPJ válido vai ao Mural. A relação com família, comunidade ou pessoa física nunca é publicável.';

# CNPJ (14 dígitos) com os dígitos verificadores certos.
sub cnpj_valido ($d) {
  return 0 unless defined $d && $d =~ /^\d{14}$/ && $d !~ /^(\d)\1{13}$/;
  my @n = split //, $d;
  my $dv = sub ($len, @p) {
    my $s = 0; $s += $n[$_] * $p[$_] for 0 .. $len - 1;
    my $r = $s % 11; $r < 2 ? 0 : 11 - $r;
  };
  return $dv->(12, 5,4,3,2,9,8,7,6,5,4,3,2) == $n[12] && $dv->(13, 6,5,4,3,2,9,8,7,6,5,4,3,2) == $n[13] ? 1 : 0;
}

sub _cnpj_fmt ($d) { $d =~ s/^(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})$/$1.$2.$3\/$4-$5/r }

sub _data_br ($v) { defined $v && $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : undef }

sub _rel ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep) or return undef;
    SELECT r.id, r.assunto, r.finalidade, r.status, r.inicio::text AS inicio, r.prazo::text AS prazo,
           e.nome, regexp_replace(COALESCE(e.identificador, ''), '\D', '', 'g') AS cnpj,
           mp.base_legal
      FROM clean.relacoes r
      JOIN clean.relacoes_entidades e ON e.id = r.entidade_id
      LEFT JOIN clean.mural_parceria_publica mp ON mp.relacao_id = r.id
     WHERE r.id = ? AND r.cod_inep = ?
    SQL
  if (cnpj_valido($r->{cnpj}) && $dbh->selectrow_array(q{SELECT to_regclass('clean.associacoes')})) {
    my $a = $dbh->selectrow_hashref(
      q{SELECT array_to_string(areas, ', ') AS areas, versao FROM clean.associacoes WHERE cnpj = ?}, undef, $r->{cnpj});
    $r->{associacao} = $a if $a;
  }
  return $r;
}

sub projetar ($dbh, $inep, $id) {
  my $r = _rel($dbh, $inep, $id) or return undef;
  my $vig = join ' a ', grep { defined } _data_br($r->{inicio}), _data_br($r->{prazo});
  $vig = 'desde ' . _data_br($r->{inicio}) if defined $r->{inicio} && !defined $r->{prazo};
  return {
    titulo     => $r->{nome},
    (cnpj_valido($r->{cnpj}) ? (cnpj => _cnpj_fmt($r->{cnpj})) : ()),
    assunto    => $r->{assunto},
    (defined $r->{finalidade} && length $r->{finalidade} ? (finalidade => $r->{finalidade}) : ()),
    situacao   => $STATUS{ $r->{status} } // $r->{status},
    (length $vig ? (vigencia => $vig) : ()),
    (defined $r->{base_legal} ? (base_legal => $r->{base_legal}) : ()),
    ($r->{associacao}
      ? (cadastro => "Ativa na Receita Federal ($r->{associacao}{versao})", area => $r->{associacao}{areas})
      : ()),
  };
}

sub publicavel ($dbh, $inep, $id, $proj) {
  my $r = _rel($dbh, $inep, $id) or return 'Relação não encontrada.';
  return cnpj_valido($r->{cnpj}) ? undef : $SEM_CNPJ;
}

sub _total ($dbh, $inep) {
  my $rows = $dbh->selectcol_arrayref(<<~'SQL', undef, $inep);
    SELECT regexp_replace(COALESCE(e.identificador, ''), '\D', '', 'g')
      FROM clean.relacoes r JOIN clean.relacoes_entidades e ON e.id = r.entidade_id
     WHERE r.cod_inep = ?
    SQL
  return scalar grep { cnpj_valido($_) } @$rows;
}

sub campos_ler ($dbh, $inep, $id) {
  my $r = _rel($dbh, $inep, $id) or return {};
  return { base_legal => $r->{base_legal} };
}

sub campos_salvar ($dbh, $inep, $id, $p) {
  my $b = $p->{base_legal};
  $b = undef if ref $b;
  if (defined $b) { $b =~ s/^\s+|\s+$//g; $b = undef unless length $b }
  return 'A base legal tem de 2 a 200 caracteres.' if defined $b && (length $b < 2 || length $b > 200);
  $dbh->do(<<~'SQL', undef, $id, $b);
    INSERT INTO clean.mural_parceria_publica (relacao_id, base_legal) VALUES (?, ?)
    ON CONFLICT (relacao_id) DO UPDATE SET base_legal = EXCLUDED.base_legal, atualizado_em = now()
    SQL
  return undef;
}

EduMaps::Model::Mural->registrar_tipo('parceria',
  rotulo      => 'Parceria',
  projetar    => \&projetar,
  publicavel  => \&publicavel,
  total       => \&_total,
  campos      => { ler => \&campos_ler, salvar => \&campos_salvar },
  contestavel => 1,
);

1;
