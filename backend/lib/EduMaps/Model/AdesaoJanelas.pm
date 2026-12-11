package EduMaps::Model::AdesaoJanelas;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Elegibilidade;

# #869 (épico #854): as janelas de adesão aos programas do PDDE. Não há fonte
# oficial estruturada do calendário (os avisos saem em notícias do MEC e do
# FNDE): a janela é INFORMADA pela rede, para as suas escolas, ou pelo admin,
# nacional. O sistema não inventa prazo: sem janela informada, nada é dito.
# O programa é o id do arquivo curado de elegibilidade (#866).

my $COLS = q{id, programa, inicio::text AS inicio, fim::text AS fim, aviso_url, observacao, tp_dependencia, co_municipio,
             to_char(definido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS definido_em};

sub programas ($class) {
  return [ map { +{ id => $_->{id}, nome => $_->{nome} } } @{ EduMaps::Model::Elegibilidade->ler->{programas} } ];
}

sub _out ($r, $nomes) {
  $r->{$_} += 0 for grep { defined $r->{$_} } qw(id tp_dependencia co_municipio);
  $r->{nome} = $nomes->{ $r->{programa} } // $r->{programa};
  $r->{escopo} = defined $r->{tp_dependencia} ? 'rede' : 'nacional';
  return $r;
}

sub _nomes ($class) { +{ map { ($_->{id} => $_->{nome}) } @{ $class->programas } } }

# Valida a entrada. Devolve (\%dados) ou (undef, 'mensagem').
sub validar ($class, $in) {
  return (undef, 'Corpo JSON inválido.') unless ref $in eq 'HASH';
  my %p = map { ($_->{id} => 1) } @{ $class->programas };
  return (undef, 'Programa desconhecido.') unless $p{ $in->{programa} // '' };
  for my $k (qw(inicio fim)) {
    return (undef, "Data inválida em $k (AAAA-MM-DD).") unless ($in->{$k} // '') =~ /^\d{4}-\d{2}-\d{2}$/;
  }
  return (undef, 'O fim da janela não pode ser antes do início.') if $in->{fim} lt $in->{inicio};
  return (undef, 'Informe o link do aviso oficial (https://).') unless ($in->{aviso_url} // '') =~ m{^https://\S+$} && length($in->{aviso_url}) <= 500;
  my $obs = $in->{observacao};
  $obs = undef if defined $obs && $obs !~ /\S/;
  return (undef, 'A observação tem até 300 caracteres.') if defined $obs && length $obs > 300;
  return ({ programa => $in->{programa}, inicio => $in->{inicio}, fim => $in->{fim}, aviso_url => $in->{aviso_url}, observacao => $obs });
}

# As janelas: as nacionais e as das redes dadas ([ [dep, mun], ... ]), as que
# ainda não terminaram (ou todas, com todas => 1), pelo fim.
sub listar ($class, $dbh, $redes, %o) {
  my @w = ('tp_dependencia IS NULL');
  my @b;
  for my $r (@$redes) { push @w, '(tp_dependencia = ? AND co_municipio = ?)'; push @b, @$r }
  my $sql = "SELECT $COLS FROM clean.adesao_janelas WHERE (" . join(' OR ', @w) . ')'
    . ($o{todas} ? '' : q{ AND fim >= (now() AT TIME ZONE 'America/Sao_Paulo')::date}) . ' ORDER BY fim, id';
  my $n = $class->_nomes;
  return [ map { _out($_, $n) } @{ $dbh->selectall_arrayref($sql, { Slice => {} }, @b) } ];
}

sub criar ($class, $dbh, $gestor_id, $d, $rede = undef) {
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef, @$d{qw(programa inicio fim aviso_url observacao)}, $rede ? @$rede : (undef, undef), $gestor_id);
    INSERT INTO clean.adesao_janelas (programa, inicio, fim, aviso_url, observacao, tp_dependencia, co_municipio, definido_por)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
    SQL
  return 0 + $id;
}

# Remove a janela do escopo dado (a rede, ou nacional com undef). 1 ou 0.
sub remover ($class, $dbh, $id, $rede = undef) {
  my $n = $rede
    ? $dbh->do('DELETE FROM clean.adesao_janelas WHERE id = ? AND tp_dependencia = ? AND co_municipio = ?', undef, $id, @$rede)
    : $dbh->do('DELETE FROM clean.adesao_janelas WHERE id = ? AND tp_dependencia IS NULL', undef, $id);
  return $n > 0 ? 1 : 0;
}

# As janelas abertas hoje para a escola: as nacionais e as da rede dela.
sub abertas ($class, $dbh, $inep, $hoje) {
  my $e = $dbh->selectrow_hashref(
    'SELECT tp_dependencia, co_municipio FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $hoje, $hoje, $e ? @$e{qw(tp_dependencia co_municipio)} : (undef, undef));
    SELECT $COLS FROM clean.adesao_janelas
     WHERE inicio <= ?::date AND fim >= ?::date
       AND (tp_dependencia IS NULL OR (tp_dependencia = ? AND co_municipio = ?))
     ORDER BY fim, id
    SQL
  my $n = $class->_nomes;
  return [ map { _out($_, $n) } @$rows ];
}

1;
