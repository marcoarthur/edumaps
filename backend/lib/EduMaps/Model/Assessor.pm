package EduMaps::Model::Assessor;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(to_json);
use EduMaps::Model::Assessor::Perfil;
use EduMaps::Model::Assessor::Versao;

# #855 (épico #854): o assessor do gestor. As regras do método assessor-vN
# leem o perfil da escola e disparam os apontes: o dado, a regra e a frase.
# Sem modelo de linguagem e sem nota composta. O aponte aponta, não
# prescreve: nunca "compre X" (DN-05). O rastro (AS-09) fica em
# clean.assessor_apontes: a versão, os dados que o dispararam e a data.
# Embasamento: Z:17800 (Evangelista, 2018) e a rodada
# docs/personas/publicos/avaliacoes/2026-12-10-assessor-perfil.md.

my @MESES = qw(janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro);

sub _brl ($v) {
  my $s = sprintf '%.2f', $v // 0;
  my ($i, $d) = split /\./, $s;
  1 while $i =~ s/^(\d+)(\d{3})/$1.$2/;
  return "R\$ $i,$d";
}
sub _data ($iso) { my ($a, $m, $d) = split /-/, $iso; "$d/$m/$a" }
sub _mes ($aaaamm) { sprintf '%s de %s', $MESES[ substr($aaaamm, 4, 2) - 1 ], substr($aaaamm, 0, 4) }

# Os sinais que disparam para o perfil: [ { sinal, chave, frase, prazo, dados } ].
# Regras puras (sem banco), para testar cada uma.
sub sinais ($class, $p, %o) {
  my $janela = $o{prestacao_dias} // $EduMaps::Model::Assessor::Versao::PRESTACAO_DIAS;
  my @s;
  my $pd = $p->{pdde} // {};
  my $rec = $pd->{recebido} // {};

  # O dinheiro: "parado" só para quem registra o PDDE no plano (#743); para
  # quem não registra, o recebido sem gasto registrado (AS-02).
  if ($pd->{acompanha} && (my $sp = $pd->{saldo_parado})) {
    push @s, { sinal => 'saldo_parado', chave => "desde:$sp->{desde}",
      frase => sprintf('%s do PDDE sem gasto registrado no plano desde %s (há %d dias). Registre a execução das ações pagas com o PDDE ou planeje o uso do saldo.',
                       _brl($sp->{valor}), _mes($sp->{desde}), $sp->{dias}),
      dados => { %$sp, limiar_dias => $pd->{saldo_parado_dias} } };
  }
  elsif (!$pd->{acompanha} && $pd->{ano} && ($rec->{total} // 0) > 0) {
    push @s, { sinal => 'pdde_sem_registro', chave => "ano:$pd->{ano}",
      frase => sprintf('A escola recebeu %s do PDDE em %d%s e o plano não registra gasto: registre as ações pagas com o PDDE para acompanhar o saldo.',
                       _brl($rec->{total}), $pd->{ano}, $pd->{ultimo_pagamento} ? ' (último pagamento em ' . _data($pd->{ultimo_pagamento}) . ')' : ''),
      dados => { ano => $pd->{ano}, recebido => $rec->{total}, ultimo_pagamento => $pd->{ultimo_pagamento} } };
  }

  # As necessidades essenciais abertas sem fonte, num aponte só (AS-01).
  my @nec = grep { !defined $_->{fonte_recurso} } @{ $p->{manutencao}{essenciais_abertas} // [] };
  if (@nec && $pd->{ano} && (($rec->{custeio} // 0) + ($rec->{capital} // 0)) > 0) {
    my @nomes = map { $_->{descricao} } @nec;
    my $lista = @nomes > 3 ? join(', ', @nomes[0 .. 2]) . sprintf(' e mais %d', @nomes - 3) : join(', ', @nomes);
    push @s, { sinal => 'necessidade_sem_fonte', chave => "ano:$pd->{ano}",
      frase => sprintf('%d necessidade(s) essencial(is) aberta(s) no plano de manutenção sem fonte de recurso (%s). Em %d a escola recebeu do PDDE %s de custeio e %s de capital.',
                       scalar(@nec), $lista, $pd->{ano}, _brl($rec->{custeio}), _brl($rec->{capital})),
      dados => { ano => $pd->{ano}, necessidades => [ map { { id => $_->{id}, descricao => $_->{descricao} } } @nec ],
                 custeio => $rec->{custeio}, capital => $rec->{capital} } };
  }

  # A prestação de contas chegando, com ações sem consulta às normas ou com a
  # vedação sem decisão; o prazo da rede ou, sem ele, o fim do exercício (AS-05).
  for my $x (@{ $p->{prestacao} // [] }) {
    next unless $x->{dias} >= 0 && $x->{dias} <= $janela && ($x->{sem_consulta} || $x->{vedacao_sem_decisao});
    my @falta;
    push @falta, sprintf('%d ação(ões) PDDE sem consulta às normas', $x->{sem_consulta}) if $x->{sem_consulta};
    push @falta, sprintf('%d com a vedação apontada e sem decisão', $x->{vedacao_sem_decisao}) if $x->{vedacao_sem_decisao};
    my $quando = $x->{prazo_fonte} eq 'rede'
      ? sprintf('A prestação de contas do PDDE de %d vence em %s (prazo da rede)', $x->{exercicio}, _data($x->{prazo}))
      : sprintf('O exercício de %d termina em %s (a rede não informou o prazo da prestação de contas)', $x->{exercicio}, _data($x->{prazo}));
    push @s, { sinal => 'prestacao_chegando', chave => "exercicio:$x->{exercicio}", prazo => $x->{prazo},
      frase => "$quando: " . join(' e ', @falta) . '.', dados => { %$x } };
  }

  # A pendência no FNDE: de quem é e de que exercício (#762).
  if (my $pe = $pd->{pendencia}) {
    my @dono = (($pe->{uex} ? 'da escola (UEx)' : ()), ($pe->{eex} ? 'da rede (EEx/EM)' : ()));
    my $dono = join('-', ($pe->{uex} ? 'uex' : ()), ($pe->{eex} ? 'eex' : ())) || 'sem_dono';
    my $quem = @dono ? ' ' . join(' e ', @dono) : '';
    my $o_que = $pe->{eex} && !$pe->{uex} ? ' A pendência é da prefeitura ou secretaria: converse com a rede.' : ' Confira no PDDE Info o que falta.';
    push @s, { sinal => 'pendencia_fnde', chave => "exercicio:$pe->{exercicio}:$dono",
      frase => sprintf('Há pendência%s na prestação de contas do PDDE no FNDE, exercício %d.%s', $quem, $pe->{exercicio}, $o_que),
      dados => { %$pe } };
  }
  return \@s;
}

# Lê o perfil, dispara os sinais e grava o rastro: o aponte que dispara é
# aberto (ou atualizado); o aberto que deixou de disparar é encerrado.
# Devolve { versao, perfil, apontes } (os abertos, pelo prazo).
sub atualizar ($class, $dbh, $inep, %o) {
  my $V = $EduMaps::Model::Assessor::Versao::VERSAO;
  my $perfil = EduMaps::Model::Assessor::Perfil->ler($dbh, $inep, %o)
    or return { versao => $V, perfil => undef, apontes => [] };
  my $sinais = $class->sinais($perfil, %o);
  my $up = $dbh->prepare(<<~'SQL');
    INSERT INTO clean.assessor_apontes (cod_inep, sinal, chave, versao, frase, dados, prazo)
    VALUES (?, ?, ?, ?, ?, ?::jsonb, ?)
    ON CONFLICT (cod_inep, sinal, chave) DO UPDATE
       SET versao = EXCLUDED.versao, frase = EXCLUDED.frase, dados = EXCLUDED.dados, prazo = EXCLUDED.prazo,
           situacao = 'aberto', encerrado_em = NULL, atualizado_em = now()
    SQL
  $up->execute(0 + $inep, $_->{sinal}, $_->{chave}, $V, $_->{frase}, to_json($_->{dados} // {}), $_->{prazo}) for @$sinais;
  $dbh->do(<<~'SQL', undef, 0 + $inep, [ map { "$_->{sinal}|$_->{chave}" } @$sinais ]);
    UPDATE clean.assessor_apontes SET situacao = 'encerrado', encerrado_em = now(), atualizado_em = now()
     WHERE cod_inep = ? AND situacao = 'aberto' AND NOT ((sinal || '|' || chave) = ANY(?::text[]))
    SQL
  return { versao => $V, perfil => $perfil, apontes => $class->abertos($dbh, $inep) };
}

sub abertos ($class, $dbh, $inep) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT id, sinal, chave, versao, frase, dados, prazo::text AS prazo,
           to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS desde
      FROM clean.assessor_apontes WHERE cod_inep = ? AND situacao = 'aberto'
     ORDER BY prazo NULLS LAST, id
    SQL
  for (@$rows) { $_->{id} += 0; $_->{dados} = Mojo::JSON::from_json($_->{dados}) }
  return $rows;
}

1;
