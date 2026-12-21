package EduMaps::Model::PedidosRede;
use Mojo::Base -base, -signatures;
use utf8;

# ============================================================================
# Os pedidos da rede à escola (#1031, rodada OP, OP-05)
# ============================================================================
#
# "Quais escolas não entregaram o que pedi?" (P2) e "o que a rede me pediu, e
# até quando?" (P1). A rede pede um documento ou uma confirmação, com prazo e
# MOTIVO (o cuidado da P1: não virar caixa de cobrança). A escola responde com
# um texto e, se pedido, um documento dela.
#
# Decisões do developer (21/12/2026):
#   - só a conta confirmada pela rede (#897) vê e responde;
#   - sem e-mail: o pedido aparece no painel e no calendário;
#   - os tipos são o documento e a confirmação.
#
# A situação de cada escola num pedido:
#   respondido            a resposta veio até o prazo (dia de America/Sao_Paulo)
#   respondido_com_atraso a resposta veio depois do prazo
#   atrasado              sem resposta, e o prazo passou
#   pendente              sem resposta, no prazo
# O conselho (P5) vê só os totais, nunca os textos.

our $VENCE_EM_BREVE = 7;

my %ESPERA = (documento => 'Um documento', confirmacao => 'Uma confirmação');

sub _hoje ($dbh) { scalar $dbh->selectrow_array(q{SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date::text}) }

# A situação (pura): respondido_dia (AAAA-MM-DD ou undef), prazo, hoje.
sub situacao ($class, $respondido_dia, $prazo, $hoje) {
  return $respondido_dia le $prazo ? 'respondido' : 'respondido_com_atraso' if defined $respondido_dia;
  return $hoje gt $prazo ? 'atrasado' : 'pendente';
}

# ---------------------------------------------------------------------------
# validação
# ---------------------------------------------------------------------------

sub _texto ($v, $min, $max, $nome) {
  $v = defined $v ? "$v" : '';
  $v =~ s/^\s+|\s+$//g;
  return (undef, "$nome: escreva de $min a $max caracteres.") if length($v) < $min || length($v) > $max;
  return ($v);
}

sub _data ($dbh, $v) {
  return undef unless defined $v && $v =~ /^\d{4}-\d{2}-\d{2}$/;
  my ($ok) = eval { $dbh->selectrow_array('SELECT ?::date::text', undef, $v) };
  return $ok;
}

# A rede do pedido: a informada (se for da conta) ou a única da conta.
sub _rede ($in, $redes) {
  if (defined $in->{tp_dependencia} || defined $in->{co_municipio}) {
    my ($r) = grep { $_->[0] == ($in->{tp_dependencia} // 0) && $_->[1] == ($in->{co_municipio} // 0) } @$redes;
    return $r;
  }
  return @$redes == 1 ? $redes->[0] : undef;
}

# ---------------------------------------------------------------------------
# a rede
# ---------------------------------------------------------------------------

# $redes: [[dep, mun], ...] da conta; $escolas: rede_escolas (cod_inep, nome,
# co_municipio). $in: { titulo, motivo, espera, prazo, escolas ('todas' ou
# [inep, ...]), tp_dependencia?, co_municipio? }. Devolve ($id) ou (undef, erro).
sub criar ($class, $dbh, $gestor_id, $redes, $escolas, $in) {
  my ($titulo, $e1) = _texto($in->{titulo}, 3, 120, 'O título');
  return (undef, $e1) if $e1;
  my ($motivo, $e2) = _texto($in->{motivo}, 3, 600, 'O motivo');
  return (undef, $e2) if $e2;
  my $espera = $in->{espera} // '';
  return (undef, 'O que a rede espera: um documento ou uma confirmação.') unless $ESPERA{$espera};
  my $prazo = _data($dbh, $in->{prazo}) // return (undef, 'Prazo inválido (AAAA-MM-DD).');
  return (undef, 'O prazo não pode ser antes de hoje.') if $prazo lt _hoje($dbh);
  my $rede = _rede($in, $redes) // return (undef, 'Escolha a rede do pedido.');
  # a escola da rede escolhida: o município e a dependência (rede_escolas
  # traz o rótulo; a conta pode ter a estadual e a municipal do mesmo município)
  my %dep = (Estadual => 2, Municipal => 3);
  my %da_rede = map { ($_->{cod_inep} => 1) }
    grep { ($_->{co_municipio} // 0) == $rede->[1] && (!defined $_->{dependencia} || ($dep{ $_->{dependencia} } // 0) == $rede->[0]) } @$escolas;
  my @alvo;
  if (!ref $in->{escolas} && ($in->{escolas} // '') eq 'todas') {
    @alvo = sort { $a <=> $b } keys %da_rede;
  } elsif (ref $in->{escolas} eq 'ARRAY') {
    my %vistos;
    for my $i (@{ $in->{escolas} }) {
      return (undef, "A escola $i não é desta rede.") unless defined $i && $i =~ /^\d{8}$/ && $da_rede{$i};
      push @alvo, 0 + $i unless $vistos{$i}++;
    }
  }
  return (undef, 'Escolha ao menos uma escola.') unless @alvo;

  $dbh->begin_work;
  my $id = eval {
    my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.rede_pedidos
        (tp_dependencia, co_municipio, titulo, motivo, espera, prazo, prazo_original, criado_por)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?) RETURNING id}, undef, @$rede, $titulo, $motivo, $espera, $prazo, $prazo, $gestor_id);
    $dbh->do('INSERT INTO clean.rede_pedidos_escolas (pedido_id, cod_inep) SELECT ?, unnest(?::bigint[])', undef, $id, \@alvo);
    $dbh->commit;
    $id;
  } or do { my $e = $@; eval { $dbh->rollback }; die $e };
  return ($id);
}

sub _pedido_da_rede ($dbh, $redes, $id) {
  return undef unless defined $id && $id =~ /^\d{1,18}$/;
  my $p = $dbh->selectrow_hashref('SELECT * FROM clean.rede_pedidos WHERE id = ?', undef, $id) or return undef;
  return (grep { $_->[0] == $p->{tp_dependencia} && $_->[1] == $p->{co_municipio} } @$redes) ? $p : undef;
}

# Mudar o prazo (o original fica guardado) ou cancelar. (1) ou (undef, [status, erro]).
sub alterar_prazo ($class, $dbh, $redes, $id, $prazo) {
  my $p = _pedido_da_rede($dbh, $redes, $id) or return (undef, [404, 'Pedido não encontrado.']);
  return (undef, [409, 'O pedido foi cancelado.']) if $p->{cancelado_em};
  my $d = _data($dbh, $prazo) // return (undef, [400, 'Prazo inválido (AAAA-MM-DD).']);
  return (undef, [400, 'O prazo não pode ser antes de hoje.']) if $d lt _hoje($dbh);
  $dbh->do('UPDATE clean.rede_pedidos SET prazo = ?, prazo_alterado_em = now() WHERE id = ?', undef, $d, $p->{id});
  return (1);
}

sub cancelar ($class, $dbh, $gestor_id, $redes, $id) {
  my $p = _pedido_da_rede($dbh, $redes, $id) or return (undef, [404, 'Pedido não encontrado.']);
  return (1) if $p->{cancelado_em};
  $dbh->do('UPDATE clean.rede_pedidos SET cancelado_em = now(), cancelado_por = ? WHERE id = ?', undef, $gestor_id, $p->{id});
  return (1);
}

# As escolas com conta de gestor confirmada pela rede (#897).
sub _confirmadas ($dbh, $ineps) {
  return {} unless @$ineps;
  my $r = $dbh->selectcol_arrayref(q{SELECT DISTINCT g.cod_inep FROM clean.gestores g
      JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = g.id AND gc.situacao = 'confirmada'
     WHERE g.cod_inep = ANY(?::bigint[]) AND g.access_role = 'gestor'}, undef, $ineps);
  return { map { ($_ => 1) } @$r };
}

sub _linhas_escolas ($dbh, $ids) {
  return [] unless @$ids;
  return $dbh->selectall_arrayref(q{
    SELECT pe.pedido_id, pe.cod_inep, pe.resposta, pe.documento_id, pe.documento_versao,
           to_char(pe.respondido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS respondido_dia,
           to_char(pe.respondido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI') AS respondido_em,
           v.nome_original AS documento_nome
      FROM clean.rede_pedidos_escolas pe
      LEFT JOIN clean.escola_documentos_versoes v ON v.documento_id = pe.documento_id AND v.versao = pe.documento_versao
     WHERE pe.pedido_id = ANY(?::bigint[])
     ORDER BY pe.pedido_id, pe.cod_inep}, { Slice => {} }, $ids);
}

sub _pedido_json ($p) {
  return {
    id => 0 + $p->{id}, titulo => $p->{titulo}, motivo => $p->{motivo}, espera => $p->{espera},
    espera_rotulo => $ESPERA{ $p->{espera} }, prazo => $p->{prazo},
    prazo_original => ($p->{prazo_original} ne $p->{prazo} ? $p->{prazo_original} : undef),
    criado_em => $p->{criado_em}, cancelado => $p->{cancelado_em} ? 1 : 0,
  };
}

# A lista da rede: os pedidos não cancelados, com o estado por escola.
sub rede ($class, $dbh, $redes, $escolas, %o) {
  my $hoje = $o{hoje} // _hoje($dbh);
  my %out = (hoje => $hoje, pedidos => [], resumo => { abertos => 0, escolas_sem_resposta => 0, atrasadas => 0 });
  return \%out unless @$redes;
  my (@w, @b);
  for my $r (@$redes) { push @w, '(tp_dependencia = ? AND co_municipio = ?)'; push @b, @$r }
  my $ps = $dbh->selectall_arrayref(
    'SELECT id, titulo, motivo, espera, prazo::text AS prazo, prazo_original::text AS prazo_original,'
    . q{ to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS criado_em, cancelado_em}
    . ' FROM clean.rede_pedidos WHERE cancelado_em IS NULL AND (' . join(' OR ', @w) . ') ORDER BY prazo DESC, id DESC LIMIT 200',
    { Slice => {} }, @b);
  my $linhas = _linhas_escolas($dbh, [ map { $_->{id} } @$ps ]);
  my %nome = map { ($_->{cod_inep} => $_->{nome}) } @$escolas;
  my $conf = _confirmadas($dbh, [ do { my %u = map { ($_->{cod_inep} => 1) } @$linhas; keys %u } ]);
  my %por;
  push @{ $por{ $_->{pedido_id} } }, $_ for @$linhas;
  my (%sem_resp, %atras);
  for my $p (@$ps) {
    my %t = (escolas => 0, respondido => 0, respondido_com_atraso => 0, atrasado => 0, pendente => 0, sem_conta => 0);
    my @esc;
    for my $l (@{ $por{ $p->{id} } // [] }) {
      my $sit = $class->situacao($l->{respondido_dia}, $p->{prazo}, $hoje);
      my $sem = $conf->{ $l->{cod_inep} } ? 0 : 1;
      $t{escolas}++; $t{$sit}++; $t{sem_conta}++ if $sem && $sit =~ /^(pendente|atrasado)$/;
      $sem_resp{ $l->{cod_inep} } = 1 if $sit =~ /^(pendente|atrasado)$/;
      $atras{ $l->{cod_inep} } = 1 if $sit eq 'atrasado';
      push @esc, { cod_inep => 0 + $l->{cod_inep}, nome => $nome{ $l->{cod_inep} } // "Escola $l->{cod_inep}",
        situacao => $sit, sem_conta => $sem, respondido_em => $l->{respondido_em}, resposta => $l->{resposta},
        documento => $l->{documento_id} ? { id => 0 + $l->{documento_id}, nome => $l->{documento_nome} } : undef };
    }
    # quem deve vem primeiro: atrasado, pendente, depois os respondidos
    my %ord = (atrasado => 0, pendente => 1, respondido_com_atraso => 2, respondido => 3);
    @esc = sort { $ord{ $a->{situacao} } <=> $ord{ $b->{situacao} } || lc $a->{nome} cmp lc $b->{nome} } @esc;
    my $aberto = ($t{pendente} + $t{atrasado}) > 0;
    $out{resumo}{abertos}++ if $aberto;
    push @{ $out{pedidos} }, { %{ _pedido_json($p) }, aberto => $aberto ? 1 : 0, totais => \%t, escolas => \@esc };
  }
  # os abertos primeiro (pelo prazo mais próximo), depois os encerrados
  $out{pedidos} = [ sort { $b->{aberto} <=> $a->{aberto} || ($a->{aberto} ? $a->{prazo} cmp $b->{prazo} : $b->{prazo} cmp $a->{prazo}) } @{ $out{pedidos} } ];
  $out{resumo}{escolas_sem_resposta} = scalar keys %sem_resp;
  $out{resumo}{atrasadas} = scalar keys %atras;
  return \%out;
}

# O documento que a escola anexou à resposta (para a rede baixar): só o
# documento ligado ao pedido, e a versão da resposta.
sub documento_da_resposta ($class, $dbh, $redes, $id, $inep) {
  my $p = _pedido_da_rede($dbh, $redes, $id) or return undef;
  return $dbh->selectrow_hashref(q{SELECT v.caminho, v.nome_original
      FROM clean.rede_pedidos_escolas pe
      JOIN clean.escola_documentos d ON d.id = pe.documento_id AND d.cod_inep = pe.cod_inep
      JOIN clean.escola_documentos_versoes v ON v.documento_id = pe.documento_id AND v.versao = pe.documento_versao
     WHERE pe.pedido_id = ? AND pe.cod_inep = ?}, undef, $p->{id}, 0 + $inep);
}

# Os totais do ano para o conselho (P5): sem títulos nem textos.
sub conselho ($class, $dbh, $redes, $ano, %o) {
  my $hoje = $o{hoje} // _hoje($dbh);
  my %t = (ano => 0 + $ano, pedidos => 0, escolas_pedidas => 0, respondido => 0, respondido_com_atraso => 0, atrasado => 0, pendente => 0);
  return \%t unless @$redes;
  my (@w, @b);
  for my $r (@$redes) { push @w, '(p.tp_dependencia = ? AND p.co_municipio = ?)'; push @b, @$r }
  my $rows = $dbh->selectall_arrayref(
    q{SELECT p.id, p.prazo::text AS prazo,
             to_char(pe.respondido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS respondido_dia
        FROM clean.rede_pedidos p JOIN clean.rede_pedidos_escolas pe ON pe.pedido_id = p.id
       WHERE p.cancelado_em IS NULL AND extract(year FROM p.prazo) = ? AND (} . join(' OR ', @w) . ')',
    { Slice => {} }, $ano, @b);
  my %ped;
  for my $r (@$rows) {
    $ped{ $r->{id} } = 1;
    $t{escolas_pedidas}++;
    $t{ $class->situacao($r->{respondido_dia}, $r->{prazo}, $hoje) }++;
  }
  $t{pedidos} = scalar keys %ped;
  return \%t;
}

# ---------------------------------------------------------------------------
# a escola
# ---------------------------------------------------------------------------

sub escola ($class, $dbh, $inep, %o) {
  my $hoje = $o{hoje} // _hoje($dbh);
  my $ps = $dbh->selectall_arrayref(q{
    SELECT p.id, p.titulo, p.motivo, p.espera, p.prazo::text AS prazo, p.prazo_original::text AS prazo_original,
           to_char(p.criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS criado_em, p.cancelado_em,
           pe.resposta, pe.documento_id, pe.documento_versao, v.nome_original AS documento_nome,
           to_char(pe.respondido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS respondido_dia,
           to_char(pe.respondido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI') AS respondido_em
      FROM clean.rede_pedidos p
      JOIN clean.rede_pedidos_escolas pe ON pe.pedido_id = p.id AND pe.cod_inep = ?
      LEFT JOIN clean.escola_documentos_versoes v ON v.documento_id = pe.documento_id AND v.versao = pe.documento_versao
     WHERE p.cancelado_em IS NULL
     ORDER BY p.prazo DESC, p.id DESC LIMIT 200}, { Slice => {} }, 0 + $inep);
  my @out;
  my %r = (pendentes => 0, atrasados => 0, vencem_7_dias => 0, proximo => undef);
  for my $p (@$ps) {
    my $sit = $class->situacao($p->{respondido_dia}, $p->{prazo}, $hoje);
    my ($dias) = $sit eq 'pendente' ? $dbh->selectrow_array('SELECT ?::date - ?::date', undef, $p->{prazo}, $hoje) : (undef);
    $r{pendentes}++ if $sit eq 'pendente';
    $r{atrasados}++ if $sit eq 'atrasado';
    $r{vencem_7_dias}++ if $sit eq 'pendente' && $dias <= $VENCE_EM_BREVE;
    push @out, { %{ _pedido_json($p) }, situacao => $sit, dias => $dias, resposta => $p->{resposta},
      respondido_em => $p->{respondido_em},
      documento => $p->{documento_id} ? { id => 0 + $p->{documento_id}, nome => $p->{documento_nome} } : undef };
  }
  my %ord = (atrasado => 0, pendente => 1, respondido_com_atraso => 2, respondido => 3);
  @out = sort { $ord{ $a->{situacao} } <=> $ord{ $b->{situacao} }
                || ($ord{ $a->{situacao} } < 2 ? $a->{prazo} cmp $b->{prazo} : $b->{prazo} cmp $a->{prazo}) } @out;
  ($r{proximo}) = map { +{ id => $_->{id}, titulo => $_->{titulo}, prazo => $_->{prazo} } } grep { $_->{situacao} eq 'pendente' } @out;
  return { hoje => $hoje, resumo => \%r, pedidos => \@out };
}

# A resposta da escola. $in: { resposta, documento_id? }. (1) ou (undef, [status, erro]).
sub responder ($class, $dbh, $gestor_id, $inep, $id, $in) {
  return (undef, [404, 'Pedido não encontrado.']) unless defined $id && $id =~ /^\d{1,18}$/;
  my $p = $dbh->selectrow_hashref(q{SELECT p.* FROM clean.rede_pedidos p
      JOIN clean.rede_pedidos_escolas pe ON pe.pedido_id = p.id AND pe.cod_inep = ? WHERE p.id = ?}, undef, 0 + $inep, $id)
    or return (undef, [404, 'Pedido não encontrado.']);
  return (undef, [409, 'A rede cancelou este pedido.']) if $p->{cancelado_em};
  my ($txt, $e) = _texto($in->{resposta}, 1, 1000, 'A resposta');
  return (undef, [400, $e]) if $e;
  my ($doc, $versao);
  if (defined $in->{documento_id} && $in->{documento_id} ne '') {
    return (undef, [400, 'Documento inválido.']) unless $in->{documento_id} =~ /^\d{1,18}$/;
    ($doc, $versao) = $dbh->selectrow_array(q{SELECT d.id, max(v.versao) FROM clean.escola_documentos d
        JOIN clean.escola_documentos_versoes v ON v.documento_id = d.id
       WHERE d.id = ? AND d.cod_inep = ? GROUP BY d.id}, undef, $in->{documento_id}, 0 + $inep);
    return (undef, [400, 'Este documento não é da escola.']) unless $doc;
  }
  return (undef, [400, 'A rede pediu um documento: anexe um dos documentos da escola.']) if $p->{espera} eq 'documento' && !$doc;
  $dbh->do(q{UPDATE clean.rede_pedidos_escolas
      SET resposta = ?, documento_id = ?, documento_versao = ?, respondido_em = now(), respondido_por = ?
    WHERE pedido_id = ? AND cod_inep = ?}, undef, $txt, $doc, $versao, $gestor_id, $p->{id}, 0 + $inep);
  return (1);
}

1;
