package EduMaps::Model::Mural::Consulta;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(decode_json);
use EduMaps::Model::Mural;

# #959 (épico #962): o resultado agregado das pesquisas no Mural Público, como
# "Consulta" (MP-03).
#
# Vão o título, o período, o total de respostas, a metodologia breve e, das
# perguntas de escolha, a contagem e o percentual por opção. As regras de
# divulgação:
#   * mínimo de $MINIMO (10) respostas para publicar;
#   * opção com menos de $CELULA (3) respostas vai para "outras"; se "outras"
#     também tem menos de 3, mostra só "menos de 3", sem o número;
#   * resposta livre (pergunta de texto) nunca vai.
# Os limiares (10 e 3) são decisão do developer (17/12). O critério de
# divulgação do Saeb por escola (Inep), citado na literatura, segue não lido.

our $MINIMO = 10;
our $CELULA = 3;
our $METODOLOGIA_PADRAO = 'Pesquisa on-line aberta à comunidade escolar, uma resposta por dispositivo. '
  . 'Mostra quem quis responder; não é uma amostra estatística da comunidade.';

my %TIPO = (unica => 'escolha única', dropdown => 'escolha única', multipla => 'múltipla escolha');

sub _data_br ($v) { defined $v && $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : undef }

sub _pesq ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep);
    SELECT p.id, p.titulo, p.status, mp.metodologia,
           (SELECT count(*) FROM clean.gestor_pesquisas_respostas r WHERE r.pesquisa_id = p.id) AS n,
           (SELECT to_char(min(r.respondida_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD')
              FROM clean.gestor_pesquisas_respostas r WHERE r.pesquisa_id = p.id) AS de,
           (SELECT to_char(max(r.respondida_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD')
              FROM clean.gestor_pesquisas_respostas r WHERE r.pesquisa_id = p.id) AS ate
      FROM clean.gestor_pesquisas p
      LEFT JOIN clean.mural_consulta_publica mp ON mp.pesquisa_id = p.id
     WHERE p.id = ? AND p.cod_inep = ?
    SQL
}

sub _pct ($n, $d) { $d ? 0 + sprintf('%.1f', 100 * $n / $d) : 0 }

# As perguntas de escolha, agregadas com as regras de divulgação.
sub _perguntas ($dbh, $pid) {
  my $pergs = $dbh->selectall_arrayref(
    q{SELECT id, texto, tipo, opcoes::text AS opcoes FROM clean.gestor_pesquisas_perguntas
       WHERE pesquisa_id = ? AND tipo <> 'texto' ORDER BY ordem, id}, { Slice => {} }, $pid);
  my @out;
  for my $q (@$pergs) {
    my $ops = eval { decode_json($q->{opcoes} // '[]') } // [];
    my %cont = map { ($_->[0] => 0 + $_->[1]) } @{ $dbh->selectall_arrayref(
      q{SELECT opcao_id, count(*) FROM clean.gestor_pesquisas_respostas_itens
         WHERE pergunta_id = ? AND opcao_id IS NOT NULL GROUP BY 1}, undef, $q->{id}) };
    my ($resp) = $dbh->selectrow_array(
      q{SELECT count(DISTINCT resposta_id) FROM clean.gestor_pesquisas_respostas_itens
         WHERE pergunta_id = ? AND opcao_id IS NOT NULL}, undef, $q->{id});
    my (@op, $outras);
    for my $o (@$ops) {
      my $n = $cont{ $o->{id} } // 0;
      if ($n >= $CELULA) { push @op, { opcao => $o->{label}, n => $n, pct => _pct($n, $resp) } }
      else               { $outras += $n }
    }
    my %q = (pergunta => $q->{texto}, tipo => $TIPO{ $q->{tipo} } // $q->{tipo}, respondentes => 0 + $resp, opcoes => \@op);
    if ($outras) {
      $q{outras} = $outras >= $CELULA ? { n => $outras, pct => _pct($outras, $resp) } : { menos_de => $CELULA };
    }
    push @out, \%q;
  }
  return \@out;
}

sub projetar ($dbh, $inep, $id) {
  my $p = _pesq($dbh, $inep, $id) or return undef;
  my $per = join ' a ', grep { defined } _data_br($p->{de}), _data_br($p->{ate});
  return {
    titulo          => $p->{titulo},
    (length $per ? (periodo => $per) : ()),
    total_respostas => 0 + $p->{n},
    metodologia     => $p->{metodologia} // $METODOLOGIA_PADRAO,
    perguntas       => ($p->{n} >= $MINIMO ? _perguntas($dbh, $p->{id}) : []),
  };
}

sub publicavel ($dbh, $inep, $id, $proj) {
  my $p = _pesq($dbh, $inep, $id) or return 'Pesquisa não encontrada.';
  return 'A pesquisa ainda é um rascunho.' if $p->{status} eq 'rascunho';
  return "A pesquisa precisa de pelo menos $MINIMO respostas para ir ao Mural (tem $p->{n})." if $p->{n} < $MINIMO;
  return undef;
}

sub _total ($dbh, $inep) {
  my ($n) = $dbh->selectrow_array(<<~'SQL', undef, $inep, $MINIMO);
    SELECT count(*) FROM clean.gestor_pesquisas p
     WHERE p.cod_inep = ? AND p.status <> 'rascunho'
       AND (SELECT count(*) FROM clean.gestor_pesquisas_respostas r WHERE r.pesquisa_id = p.id) >= ?
    SQL
  return $n;
}

sub campos_ler ($dbh, $inep, $id) {
  my $p = _pesq($dbh, $inep, $id) or return {};
  return { metodologia => $p->{metodologia}, metodologia_padrao => $METODOLOGIA_PADRAO };
}

sub campos_salvar ($dbh, $inep, $id, $d) {
  my $m = $d->{metodologia};
  $m = undef if ref $m;
  if (defined $m) { $m =~ s/^\s+|\s+$//g; $m = undef unless length $m }
  return 'A metodologia tem de 10 a 400 caracteres.' if defined $m && (length $m < 10 || length $m > 400);
  $dbh->do(<<~'SQL', undef, $id, $m);
    INSERT INTO clean.mural_consulta_publica (pesquisa_id, metodologia) VALUES (?, ?)
    ON CONFLICT (pesquisa_id) DO UPDATE SET metodologia = EXCLUDED.metodologia, atualizado_em = now()
    SQL
  return undef;
}

EduMaps::Model::Mural->registrar_tipo('consulta',
  rotulo     => 'Consulta à comunidade',
  projetar   => \&projetar,
  publicavel => \&publicavel,
  total      => \&_total,
  campos     => { ler => \&campos_ler, salvar => \&campos_salvar },
);

1;
