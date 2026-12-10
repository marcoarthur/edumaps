package EduMaps::Model::Diretrizes::Consulta;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(to_json from_json);
use EduMaps::Model::Normas;
use EduMaps::Model::Diretrizes;

# #840 (épico #837, peça 3): as consultas da escola às normas do PDDE e a
# decisão do gestor. A tela pede a consulta, o job (fila analytics) roda o
# método (EduMaps::Model::Diretrizes) e grava o resultado; a tela acompanha
# pelo id. Depois de salvar a ação, a decisão liga a consulta à ação.
#
#   destinacoes  as destinações que a escola recebeu no exercício (DN-02),
#                com as normas vigentes nele (DN-06)
#   criar        a consulta pendente (só destinação recebida pela escola)
#   processar    o job: o método e o resultado
#   mostrar      a consulta da escola (outra escola: undef)
#   decidir      confirmar, ou seguir apesar da vedação com o motivo (DN-03),
#                a ação e a ata ligadas (DN-11)
#   por_acao     a última consulta de cada ação (a linha da ação no plano)
#   por_necessidade  idem, da necessidade do plano de manutenção
#   ligar_acao   a necessidade virou ação: a consulta vai junto

package EduMaps::Model::Diretrizes::Consulta::Erro {
  sub new ($class, $status, $msg) { bless { status => $status, mensagem => $msg }, $class }
  sub status ($s)   { $s->{status} }
  sub mensagem ($s) { $s->{mensagem} }
}

sub _erro ($status, $msg) { die EduMaps::Model::Diretrizes::Consulta::Erro->new($status, $msg) }

our @DECISOES = qw(confirmada seguir_apesar);

# O PDDE Info tem até o ano mais recente carregado. A ação num exercício
# posterior usa as destinações do último ano, e a tela diz isso.
sub _ano_pdde ($dbh, $exercicio) {
  my ($max) = $dbh->selectrow_array('SELECT max(ano) FROM clean.pdde_fnde_repasse');
  return ($exercicio, undef) unless defined $max && $exercicio > $max;
  return ($max, "O PDDE Info vai até $max: as destinações são as que a escola recebeu em $max. As normas são as vigentes em $exercicio.");
}

sub destinacoes ($class, $dbh, $cod_inep, $exercicio) {
  my ($ano, $aviso) = _ano_pdde($dbh, $exercicio);
  my $dest = $dbh->selectcol_arrayref(
    'SELECT DISTINCT destinacao FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ? ORDER BY 1',
    undef, $cod_inep + 0, $ano);
  my @out = map {
    my $d = $_;
    my @n = grep { $_->{geral} || $_->{propria} } @{ EduMaps::Model::Normas->normas_aplicaveis($dbh, $d, $exercicio) };
    +{
      destinacao => $d,
      propria    => (grep { $_->{propria} } @n) ? Mojo::JSON::true : Mojo::JSON::false,
      normas     => [ map { +{ id => $_->{id}, nome => "$_->{tipo} nº $_->{numero}/$_->{ano}", url_oficial => $_->{url_oficial},
                               propria => $_->{propria} ? Mojo::JSON::true : Mojo::JSON::false } } @n ],
    }
  } @$dest;
  return { exercicio => 0 + $exercicio, ano_pdde => 0 + $ano, (defined $aviso ? (aviso => $aviso) : ()), destinacoes => \@out };
}

sub criar ($class, $dbh, $cod_inep, $gestor_id, $q) {
  my $acao = $q->{acao} // '';
  $acao =~ s/^\s+|\s+$//g;
  _erro(400, 'Descreva a ação (até 1000 caracteres).') unless length $acao && length $acao <= 1000;
  my $ex = $q->{exercicio} // '';
  _erro(400, 'Exercício: um ano entre 2000 e 2100.') unless $ex =~ /^\d{4}$/ && $ex >= 2000 && $ex <= 2100;
  my $dest = $q->{destinacao} // '';
  my ($ano) = _ano_pdde($dbh, $ex);
  # só as destinações que a escola recebeu (DN-02): nunca o acervo inteiro
  my ($recebeu) = $dbh->selectrow_array(
    'SELECT 1 FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ? AND destinacao = ? LIMIT 1',
    undef, $cod_inep + 0, $ano, $dest);
  _erro(400, "A escola não recebeu \"$dest\" em $ano, segundo o PDDE Info.") unless $recebeu;
  my $id = $dbh->selectrow_array(
    'INSERT INTO clean.diretrizes_consultas (cod_inep, gestor_id, acao_texto, destinacao, exercicio)
     VALUES (?, ?, ?, ?, ?) RETURNING id', undef, $cod_inep + 0, $gestor_id, $acao, $dest, 0 + $ex);
  return $class->mostrar($dbh, $cod_inep, $id);
}

# O job: roda o método e grava. O erro do serviço vira situacao 'erro', com
# a mensagem para a tela (sem pilha).
sub processar ($class, $deps, $id) {
  my $dbh = $deps->{dbh};
  my $c = $dbh->selectrow_hashref('SELECT * FROM clean.diretrizes_consultas WHERE id = ?', undef, $id + 0)
    or die "consulta $id não existe\n";
  return $c->{situacao} unless $c->{situacao} eq 'pendente';
  my $r = eval {
    EduMaps::Model::Diretrizes->classificar(
      { acao => $c->{acao_texto}, destinacao => $c->{destinacao}, exercicio => $c->{exercicio} }, $deps);
  };
  if (my $e = $@) {
    (my $msg = "$e") =~ s/\s+at \S+ line \d+.*//s;
    $dbh->do(q{UPDATE clean.diretrizes_consultas SET situacao = 'erro', erro = ?, respondido_em = now() WHERE id = ?},
      undef, substr($msg, 0, 500), $id + 0);
    return 'erro';
  }
  my %res = map { exists $r->{$_} ? ($_ => $r->{$_}) : () }
    qw(citados justificativa regra estado_modelo modo_busca propria normas motivo aviso n_candidatos);
  $res{llm} = { map { ($_ => $r->{llm}{$_}) } grep { defined $r->{llm}{$_} } qw(provider model origem) } if ref $r->{llm} eq 'HASH';
  $dbh->do(q{UPDATE clean.diretrizes_consultas
                SET situacao = 'pronta', versao = ?, estado = ?, resultado = ?::jsonb, respondido_em = now()
              WHERE id = ?}, undef, $r->{versao}, $r->{estado}, to_json(\%res), $id + 0);
  return 'pronta';
}

sub _out ($row) {
  my $res = defined $row->{resultado} ? from_json($row->{resultado}) : {};
  return {
    id => 0 + $row->{id}, acao => $row->{acao_texto}, destinacao => $row->{destinacao}, exercicio => 0 + $row->{exercicio},
    situacao => $row->{situacao}, ($row->{erro} ? (erro => $row->{erro}) : ()),
    versao => $row->{versao}, estado => $row->{estado},
    citados => $res->{citados} // [], justificativa => $res->{justificativa} // '',
    regra => $res->{regra}, motivo_sem_norma => ($res->{motivo} // '') eq 'sem_norma' ? Mojo::JSON::true : Mojo::JSON::false,
    propria => $res->{propria} ? Mojo::JSON::true : Mojo::JSON::false,
    normas => $res->{normas} // [], modo_busca => $res->{modo_busca}, ($res->{aviso} ? (aviso => $res->{aviso}) : ()),
    acao_id => $row->{acao_id} ? 0 + $row->{acao_id} : undef,
    necessidade_id => $row->{necessidade_id} ? 0 + $row->{necessidade_id} : undef,
    decisao => $row->{decisao}, motivo => $row->{motivo},
    reuniao_id => $row->{reuniao_id} ? 0 + $row->{reuniao_id} : undef,
    decidido_em => $row->{decidido_em}, criado_em => $row->{criado_em},
  };
}

sub mostrar ($class, $dbh, $cod_inep, $id) {
  my $row = $dbh->selectrow_hashref(
    'SELECT * FROM clean.diretrizes_consultas WHERE id = ? AND cod_inep = ?', undef, $id + 0, $cod_inep + 0);
  return $row ? _out($row) : undef;
}

sub decidir ($class, $dbh, $cod_inep, $gestor_id, $id, $d) {
  my $c = $class->mostrar($dbh, $cod_inep, $id) // _erro(404, 'Consulta não encontrada nesta escola.');
  _erro(409, 'A consulta ainda não tem resposta.') unless $c->{situacao} eq 'pronta';
  my $decisao = $d->{decisao} // '';
  _erro(400, 'Decisão: confirmada ou seguir_apesar.') unless grep { $_ eq $decisao } @DECISOES;
  my $motivo = $d->{motivo};
  $motivo =~ s/^\s+|\s+$//g if defined $motivo;
  $motivo = undef if defined $motivo && !length $motivo;
  _erro(400, 'O motivo tem até 300 caracteres.') if defined $motivo && length $motivo > 300;
  if ($decisao eq 'seguir_apesar') {
    _erro(400, 'Seguir apesar só vale quando a norma veda.') unless ($c->{estado} // '') eq 'ha_vedacao';
    _erro(400, 'Diga numa linha por que a ação segue apesar da vedação.') unless defined $motivo;
  }
  my $acao_id = $d->{acao_id};
  if (defined $acao_id) {
    _erro(400, 'Ação inválida.') unless $acao_id =~ /^\d{1,18}$/;
    my ($ok) = $dbh->selectrow_array(
      'SELECT 1 FROM clean.planos_acoes a JOIN clean.planos_objetivos o ON o.id = a.objetivo_id
         JOIN clean.planos_gestao p ON p.id = o.plano_id WHERE a.id = ? AND p.cod_inep = ?', undef, $acao_id + 0, $cod_inep + 0);
    _erro(404, 'Ação não encontrada nesta escola.') unless $ok;
  }
  my $nec_id = $d->{necessidade_id};
  if (defined $nec_id) {
    _erro(400, 'Necessidade inválida.') unless $nec_id =~ /^\d{1,18}$/;
    my ($ok) = $dbh->selectrow_array('SELECT 1 FROM clean.manutencao_necessidades WHERE id = ? AND cod_inep = ?',
      undef, $nec_id + 0, $cod_inep + 0);
    _erro(404, 'Necessidade não encontrada nesta escola.') unless $ok;
  }
  my $reuniao_id = $d->{reuniao_id};
  if (defined $reuniao_id) {
    _erro(400, 'Reunião inválida.') unless $reuniao_id =~ /^\d{1,18}$/;
    my ($ok) = $dbh->selectrow_array('SELECT 1 FROM clean.reunioes WHERE id = ? AND cod_inep = ?', undef, $reuniao_id + 0, $cod_inep + 0);
    _erro(404, 'Reunião não encontrada nesta escola.') unless $ok;
  }
  $dbh->do(q{UPDATE clean.diretrizes_consultas
                SET decisao = ?, motivo = ?, acao_id = COALESCE(?, acao_id),
                    necessidade_id = COALESCE(?, necessidade_id), reuniao_id = ?,
                    decidido_por = ?, decidido_em = now()
              WHERE id = ?}, undef, $decisao, $motivo, (defined $acao_id ? $acao_id + 0 : undef),
           (defined $nec_id ? $nec_id + 0 : undef), (defined $reuniao_id ? $reuniao_id + 0 : undef), $gestor_id, $id + 0);
  return $class->mostrar($dbh, $cod_inep, $id);
}

# A última consulta respondida de cada ação (ou necessidade):
# { id => {id, estado, decisao, ...} }
my %COL = (acao => 'acao_id', necessidade => 'necessidade_id');

sub _ultima ($class, $dbh, $dono, $ids) {
  return {} unless $ids && @$ids;
  my $col = $COL{$dono} or die "dono inválido: $dono\n";
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, [ map { 0 + $_ } @$ids ]);
    SELECT DISTINCT ON ($col) *
      FROM clean.diretrizes_consultas
     WHERE $col = ANY(?) AND situacao = 'pronta'
     ORDER BY $col, criado_em DESC, id DESC
    SQL
  return { map {
    my $o = _out($_);
    ($_->{$col} => { map { ($_ => $o->{$_}) } qw(id estado decisao motivo versao destinacao exercicio acao reuniao_id decidido_em citados) })
  } @$rows };
}

sub por_acao ($class, $dbh, $ids)        { $class->_ultima($dbh, acao => $ids) }
sub por_necessidade ($class, $dbh, $ids) { $class->_ultima($dbh, necessidade => $ids) }

# A necessidade virou ação: as consultas dela passam a valer para a ação.
sub ligar_acao ($class, $dbh, $necessidade_id, $acao_id) {
  $dbh->do('UPDATE clean.diretrizes_consultas SET acao_id = ? WHERE necessidade_id = ? AND acao_id IS NULL',
    undef, 0 + $acao_id, 0 + $necessidade_id);
}

1;
