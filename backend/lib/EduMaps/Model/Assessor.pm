package EduMaps::Model::Assessor;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON qw(to_json);
use Digest::SHA qw(sha256_hex);
use EduMaps::Model::Assessor::Perfil;
use EduMaps::Model::Assessor::Versao;
use EduMaps::Model::Assessor::Normas;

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
# #939, #936: o que a frase diz das associações (o cartão mostra as listas).
# Sem a carga, nada. Começa com ". " para fechar a frase anterior.
sub _frase_associacoes ($a) {
  return '' unless $a;
  my $pl = sub ($n) { $n == 1 ? '1 associação' : "$n associações" };
  my $mun = $a->{municipio_total} ? sprintf(' (%s no município)', $pl->($a->{municipio_total})) : '';
  return $a->{municipio_total}
    ? sprintf('. A escola não tem localização no cadastro: há %s de cultura, esporte ou educação no município', $pl->($a->{municipio_total}))
    : '' if $a->{escola_sem_ponto};
  my $t = $a->{total} // 0;
  return sprintf('. Há %s de cultura, esporte ou educação a até 3 km, para pedir orçamento ou propor parceria', $pl->($t)) if $t >= 3;
  my $menos = 'com menos de 3 orçamentos, a norma pede a justificativa (Res. CD/FNDE 15/2021, Art. 23, § 6º)';
  return $t
    ? sprintf('. Só há %s de cultura, esporte ou educação a até 3 km%s: %s', $pl->($t), $mun, $menos)
    : sprintf('. Não há associação de cultura, esporte ou educação a até 3 km%s: %s', $mun, $menos);
}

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
      dados => { %$sp, limiar_dias => $pd->{saldo_parado_dias} }, estavel => [ $sp->{desde}, $sp->{valor} ] };
  }
  elsif (!$pd->{acompanha} && $pd->{ano} && ($rec->{total} // 0) > 0) {
    push @s, { sinal => 'pdde_sem_registro', chave => "ano:$pd->{ano}",
      frase => sprintf('A escola recebeu %s do PDDE em %d%s e o plano não registra gasto: registre as ações pagas com o PDDE para acompanhar o saldo.',
                       _brl($rec->{total}), $pd->{ano}, $pd->{ultimo_pagamento} ? ' (último pagamento em ' . _data($pd->{ultimo_pagamento}) . ')' : ''),
      dados => { ano => $pd->{ano}, recebido => $rec->{total}, ultimo_pagamento => $pd->{ultimo_pagamento} },
      estavel => [ $pd->{ano}, $rec->{total} ] };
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
                 custeio => $rec->{custeio}, capital => $rec->{capital} },
      estavel => [ $pd->{ano}, map { $_->{id} } @nec ] };
  }

  # #869: a janela de adesão aberta (informada pela rede ou pelo admin) a um
  # programa compatível com a escola pelo semáforo da elegibilidade (#866):
  # atende ou depende; o que não atende não é avisado. O prazo é o fim da
  # janela; fora dela, o aponte se encerra. Nunca "tem direito" (EL-06).
  my %el = map { ($_->{id} => $_) } @{ ($p->{elegibilidade} // {})->{programas} // [] };
  for my $j (@{ $p->{adesoes} // [] }) {
    my $pr = $el{ $j->{programa} } or next;
    next if $pr->{estado} eq 'nao_atende';
    my $quem = $j->{escopo} eq 'rede' ? 'pela rede' : 'pela administração do EduMaps';
    my $crit = $pr->{estado} eq 'atende'
      ? 'Pelos critérios que o dado confere, a escola atende aos critérios do programa.'
      : 'Pelos critérios que o dado confere, a escola pode atender, dependendo da adesão da rede ou de dado que o EduMaps não tem.';
    my $frase = sprintf('A adesão a %s está aberta até %s (janela informada %s, com o aviso oficial). %s A prioridade de quem recebe primeiro não é avaliada.',
                        $pr->{nome} =~ s/^PDDE Equidade, //r, _data($j->{fim}), $quem, $crit);
    push @s, { sinal => 'adesao_aberta', chave => "janela:$j->{id}", prazo => $j->{fim}, frase => $frase,
      dados => { janela => $j->{id}, programa => $j->{programa}, nome => $pr->{nome}, inicio => $j->{inicio}, fim => $j->{fim},
                 aviso_url => $j->{aviso_url}, observacao => $j->{observacao}, escopo => $j->{escopo}, estado => $pr->{estado},
                 versao => ($p->{elegibilidade} // {})->{versao} },
      estavel => [ $j->{id}, $j->{inicio}, $j->{fim}, $j->{aviso_url}, $pr->{estado} ] };
  }

  # #870 (AS-03): a educação especial cresce (ou existe) e o Censo não declara
  # o material pedagógico de educação especial ou a sala de AEE. Traz o ano do
  # Censo: o Censo pode estar atrás da escola ("já resolvido" descarta a
  # necessidade, ou dispensa o aponte até o dado mudar).
  if (my $inc = $p->{manutencao}{inclusao}) {
    my @nec = @{ $inc->{necessidades} // [] };
    my ($ult, $ant) = @{ $inc->{matricula_especial} // [] };
    if (@nec && $ult && $ult->{matriculas} > 0) {
      my $mat = $ant && $ant->{matriculas} != $ult->{matriculas}
        ? sprintf('A educação especial %s de %d para %d alunos (Censo %d a %d)', $ult->{matriculas} > $ant->{matriculas} ? 'passou' : 'foi',
                  $ant->{matriculas}, $ult->{matriculas}, $ant->{ano}, $ult->{ano})
        : sprintf('A escola tem %d %s da educação especial (Censo %d)', $ult->{matriculas}, $ult->{matriculas} == 1 ? 'aluno' : 'alunos', $ult->{ano});
      my @n = map { lc($_->{descricao}) } @nec;
      push @s, { sinal => 'inclusao_sem_recurso', chave => "censo:$ult->{ano}",
        frase => sprintf('%s, e o Censo %d não declara %s. Se a escola já tem, marque como já resolvido no plano de manutenção.',
                         $mat, $ult->{ano}, join(' nem ', @n)),
        dados => { censo_ano => $ult->{ano}, matricula_especial => [ grep { defined } $ant, $ult ],
                   necessidades => [ map { +{ id => $_->{id}, chave => $_->{chave}, descricao => $_->{descricao}, categoria => $_->{categoria} } } @nec ] },
        estavel => [ $ult->{ano}, $ult->{matriculas}, map { $_->{chave} } @nec ] };
    }
  }

  # #867: o plano usa mais custeio ou mais capital do PDDE do que a escola
  # recebeu na categoria no ano. Só com repasse no ano; a ação sem natureza
  # é dita à parte (não dispara sozinha).
  my %CAT = (custeio => 'custeio', capital => 'capital');
  for my $x (@{ $p->{natureza} // [] }) {
    my ($pl, $rc) = @$x{qw(planejado recebido)};
    next unless ($rc->{custeio} // 0) + ($rc->{capital} // 0) > 0;
    my @exc = grep { ($pl->{$_} // 0) > ($rc->{$_} // 0) + 0.004 } qw(custeio capital);
    next unless @exc;
    my $ex = $x->{exercicio};
    my $frase = join(' ', map { sprintf('O plano usa %s de %s do PDDE em %d, e a escola recebeu %s de %s no ano.',
                                        _brl($pl->{$_}), $CAT{$_}, $ex, _brl($rc->{$_}), $CAT{$_}) } @exc);
    $frase .= sprintf(' %d ação(ões) PDDE do ano sem a natureza informada.', $x->{sem_natureza}) if $x->{sem_natureza};
    $frase .= ' O saldo reprogramado de anos anteriores não entra na conta: confira no extrato da conta do PDDE.';
    push @s, { sinal => 'natureza_excede', chave => "exercicio:$ex", frase => $frase,
      dados => { ano => $ex, exercicio => $ex, excede => \@exc, planejado => $pl, recebido => $rc,
                 sem_natureza => $x->{sem_natureza}, sem_valor => $x->{sem_valor} },
      estavel => [ $ex, @$pl{qw(custeio capital)}, @$rc{qw(custeio capital)}, $x->{sem_natureza} ] };
  }

  # #866: os programas do PDDE a que a escola pode aderir e que não recebeu
  # nos dois últimos exercícios com repasse: os que atende pelo que o dado
  # confere e os que dependem da rede ou de dado que o EduMaps não tem (EL-01,
  # EL-03). Um aponte só. Nunca "tem direito" nem "solicite" (EL-06).
  if (my $el = $p->{elegibilidade}) {
    my @atende  = grep { !$_->{recebe} && $_->{estado} eq 'atende' }  @{ $el->{programas} // [] };
    my @depende = grep { !$_->{recebe} && $_->{estado} eq 'depende' && !$_->{sem_dado} } @{ $el->{programas} // [] };
    if (@atende || @depende) {
      my $nomes = sub (@p) {
        my @n = map { $_->{nome} =~ s/^PDDE Equidade, //r } @p;
        return @n > 4 ? join('; ', @n[0 .. 3]) . sprintf(' e mais %d', @n - 4) : join('; ', @n);
      };
      my @partes;
      push @partes, sprintf('atende aos critérios de %s', $nomes->(@atende)) if @atende;
      push @partes, sprintf('pode atender, dependendo da adesão da rede ou de dado que o EduMaps não tem, a %s', $nomes->(@depende)) if @depende;
      # #893 (AE-01): as políticas de que o "depende" espera; a pergunta é da
      # rede, e o aponte diz qual fazer à secretaria
      my (%vp, @pend);
      for my $x (@depende) { for my $q (@{ $x->{politicas_pendentes} // [] }) { push @pend, $q unless $vp{ $q->{id} }++ } }
      my $frase = sprintf('Pelos critérios que o dado confere (Censo %d), a escola %s. São programas do PDDE que ela não recebeu nos últimos dois anos.%s A prioridade de quem recebe primeiro não é avaliada.',
                          $el->{censo_ano}, join('; e ', @partes),
                          @pend ? ' Pergunte à secretaria se a rede aderiu a: ' . join('; ', map { $_->{nome} } @pend) . '.' : '');
      $frase = substr($frase, 0, 597) . '...' if length $frase > 600;
      my @prog = map { +{ %$_ } } @atende, @depende;
      push @s, { sinal => 'programa_elegivel', chave => "elegibilidade:censo:$el->{censo_ano}", frase => $frase,
        dados => { versao => $el->{versao}, censo_ano => $el->{censo_ano}, pdde_ano => $el->{pdde_ano}, programas => \@prog,
                   politicas_pendentes => \@pend,
                   # #893: só "depende" (nada que a escola resolva): fora do cartão
                   (@atende ? () : (fora_do_cartao => 1)),
                   nao_atende => [ map { +{ id => $_->{id}, nome => $_->{nome} } } grep { !$_->{recebe} && $_->{estado} eq 'nao_atende' } @{ $el->{programas} } ] },
        estavel => [ $el->{versao}, $el->{censo_ano}, map { "$_->{id}=$_->{estado}" } @atende, @depende ] };
    }
  }

  # #933 (rodada OS): o Projeto de Formação do PDDE Escola e Comunidade. Diz o
  # dinheiro, o caminho (a UEx contrata com 3 orçamentos; a parceria sem
  # dinheiro ou com a prefeitura é da secretaria) e as saídas de custo zero.
  # Não recomenda ninguém e não promete efeito no IDEB (literatura em
  # docs/analises/assessor-oficinas-literatura.md).
  if (my $pr = $p->{proec}) {
    my $n = @{ $pr->{equipamentos} // [] };
    # Dois ciclos pagos no mesmo ano são dois projetos: o "por ação" é o do
    # ciclo mais recente, e a frase diz os ciclos.
    my @c = grep { $_->{ciclo} } @{ $pr->{ciclos} // [] };
    my $ultimo = @c ? $c[-1]{valor} : $pr->{valor};
    my $quais = @c > 1 ? sprintf(' (ciclos %s, cada um com o seu projeto)', join(' e ', map { $_->{ciclo} } @c)) : '';
    push @s, { sinal => 'oficina_proec', chave => "ano:$pr->{ano}",
      frase => sprintf('A escola recebeu %s do PDDE Escola e Comunidade em %d%s para o Projeto de Formação: 3 ações ou mais com as famílias e a comunidade (oficina, palestra, visita guiada, roda de conversa), cerca de %s por ação se forem 3%s. A oficina paga é contratada pela UEx com 3 orçamentos; uma ação pode ter custo zero%s.',
                       _brl($pr->{valor}), $pr->{ano}, $quais, _brl($ultimo / 3), @c > 1 ? " no ciclo $c[-1]{ciclo}" : '',
                       ($n ? sprintf(', como a visita guiada a %s do entorno', $n == 1 ? 'um equipamento público' : "$n equipamentos públicos") : '')
                       . _frase_associacoes($p->{associacoes})),
      dados => { %$pr, por_acao => 0 + sprintf('%.2f', $ultimo / 3), ($p->{associacoes} ? (associacoes => $p->{associacoes}) : ()) },
      estavel => [ $pr->{ano}, $pr->{valor} ] };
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
      frase => "$quando: " . join(' e ', @falta) . '.', dados => { %$x },
      estavel => [ @$x{qw(prazo prazo_fonte sem_consulta vedacao_sem_decisao)} ] };
  }

  # A pendência no FNDE: de quem é e de que exercício (#762).
  if (my $pe = $pd->{pendencia}) {
    my @dono = (($pe->{uex} ? 'da escola (UEx)' : ()), ($pe->{eex} ? 'da rede (EEx/EM)' : ()));
    my $dono = join('-', ($pe->{uex} ? 'uex' : ()), ($pe->{eex} ? 'eex' : ())) || 'sem_dono';
    my $quem = @dono ? ' ' . join(' e ', @dono) : '';
    my $o_que = $pe->{eex} && !$pe->{uex} ? ' A pendência é da prefeitura ou secretaria: converse com a rede.' : ' Confira no PDDE Info o que falta.';
    # #893 (AE-03): o que já custou. No exercício da pendência, o PDDE Info
    # não registra pagamento à escola (o fato; a causa não é afirmada)
    my $sem_pag = ($pd->{ano} && $pd->{ano} == $pe->{exercicio} && ($rec->{total} // 0) <= 0) ? 1 : 0;
    push @s, { sinal => 'pendencia_fnde', chave => "exercicio:$pe->{exercicio}:$dono",
      frase => sprintf('Há pendência%s na prestação de contas do PDDE no FNDE, exercício %d.%s%s', $quem, $pe->{exercicio},
                       $sem_pag ? sprintf(' O PDDE Info não registra pagamento à escola em %d.', $pe->{exercicio}) : '', $o_que),
      dados => { %$pe, ($sem_pag ? (sem_pagamento_no_ano => 1) : ()) }, estavel => [ $pe->{exercicio}, $dono, $sem_pag ] };
  }
  return \@s;
}

# Lê o perfil, dispara os sinais e grava o rastro: o aponte que dispara é
# aberto (ou atualizado); o aberto que deixou de disparar é encerrado.
# Devolve { versao, perfil, apontes } (os abertos, pelo prazo).
sub atualizar ($class, $dbh, $inep, %o) {
  my $V = $EduMaps::Model::Assessor::Versao::VERSAO;
  # #870: as necessidades do Censo existem sem o gestor abrir o plano de
  # manutenção (a sincronização é idempotente e não toca no que ele decidiu)
  if ($dbh->{AutoCommit}) {
    require EduMaps::Model::Manutencao;
    eval { EduMaps::Model::Manutencao->sincronizar($dbh, $inep); 1 } or warn "assessor: manutenção de $inep: $@";
  }
  my $perfil = EduMaps::Model::Assessor::Perfil->ler($dbh, $inep, %o);
  unless ($perfil) {
    $class->_registrar_leitura($dbh, $inep, $V);
    return { versao => $V, perfil => undef, apontes => [] };
  }
  my $sinais = $class->sinais($perfil, %o);
  # O desfecho e o envio ficam enquanto a parte estável dos dados é a mesma;
  # dado novo reabre o aponte e o torna novidade (#856, AS-01).
  my $up = $dbh->prepare(<<~'SQL');
    INSERT INTO clean.assessor_apontes (cod_inep, sinal, chave, versao, frase, dados, prazo, dados_sha)
    VALUES (?, ?, ?, ?, ?, ?::jsonb, ?, ?)
    ON CONFLICT (cod_inep, sinal, chave) DO UPDATE
       SET versao = EXCLUDED.versao, frase = EXCLUDED.frase, dados = EXCLUDED.dados, prazo = EXCLUDED.prazo,
           situacao = 'aberto', encerrado_em = NULL, atualizado_em = now(),
           desfecho       = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.desfecho END,
           motivo         = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.motivo END,
           desfecho_em    = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.desfecho_em END,
           gestor_id      = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.gestor_id END,
           acao_id        = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.acao_id END,
           necessidade_id = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.necessidade_id END,
           notificado_em  = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.notificado_em END,
           visto_em       = CASE WHEN assessor_apontes.dados_sha = EXCLUDED.dados_sha THEN assessor_apontes.visto_em END,
           dados_sha = EXCLUDED.dados_sha
    SQL
  for my $x (@$sinais) {
    my $sha = sha256_hex(join "\x1f", $x->{sinal}, map { $_ // '' } @{ $x->{estavel} // [] });
    $up->execute(0 + $inep, $x->{sinal}, $x->{chave}, $V, $x->{frase}, to_json($x->{dados} // {}), $x->{prazo}, $sha);
  }
  $dbh->do(<<~'SQL', undef, 0 + $inep, [ map { "$_->{sinal}|$_->{chave}" } @$sinais ]);
    UPDATE clean.assessor_apontes SET situacao = 'encerrado', encerrado_em = now(), atualizado_em = now()
     WHERE cod_inep = ? AND situacao = 'aberto' AND NOT ((sinal || '|' || chave) = ANY(?::text[]))
    SQL
  $class->_registrar_leitura($dbh, $inep, $V);
  return { versao => $V, perfil => $perfil, apontes => $class->abertos($dbh, $inep) };
}

# #899 (PL-03): quando o assessor leu a escola, para a visão da rede ler os
# apontes gravados e dizer de quando são.
sub _registrar_leitura ($class, $dbh, $inep, $V) {
  $dbh->do(<<~'SQL', undef, 0 + $inep, $V);
    INSERT INTO clean.assessor_leituras (cod_inep, versao, lido_em) VALUES (?, ?, now())
    ON CONFLICT (cod_inep) DO UPDATE SET versao = EXCLUDED.versao, lido_em = now()
    SQL
}

# #893 (AE-01, AE-03): a ordem entre os apontes sem prazo, fixa e sem nota:
# primeiro a pendência no FNDE (a que suspende o repasse); depois o que a
# escola resolve; por último os convites (registrar o PDDE, os programas).
our %ORDEM_SEM_PRAZO = (pendencia_fnde => 0, saldo_parado => 1, necessidade_sem_fonte => 1, natureza_excede => 1,
                        inclusao_sem_recurso => 1, prestacao_chegando => 1, adesao_aberta => 1,
                        pdde_sem_registro => 2, oficina_proec => 2, programa_elegivel => 3);

sub ordenar ($class, $apontes) {
  return [ sort {
    (defined $a->{prazo} ? 0 : 1) <=> (defined $b->{prazo} ? 0 : 1)
      || ($a->{prazo} // '') cmp ($b->{prazo} // '')
      || ($ORDEM_SEM_PRAZO{ $a->{sinal} } // 1) <=> ($ORDEM_SEM_PRAZO{ $b->{sinal} } // 1)
      || $a->{id} <=> $b->{id}
  } @$apontes ];
}

# Os apontes abertos e sem desfecho, pelo prazo e, sem prazo, pela ordem
# acima; cada um com a fonte e o ano, a sugestão (o que fazer), a tela onde se
# age e se vai ao cartão (o "só depende da rede" fica em "ver todos").
sub abertos ($class, $dbh, $inep, %o) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT id, sinal, chave, versao, frase, dados, prazo::text AS prazo, notificado_em IS NOT NULL AS notificado,
           to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS desde
      FROM clean.assessor_apontes WHERE cod_inep = ? AND situacao = 'aberto' AND desfecho IS NULL
     ORDER BY prazo NULLS LAST, id
    SQL
  for my $r (@$rows) {
    $r->{id} += 0;
    $r->{dados} = Mojo::JSON::from_json($r->{dados});
    $r->{notificado} = $r->{notificado} ? 1 : 0;
    my $g = $class->guia($r->{sinal}, $r->{dados});
    @$r{qw(fonte sugestao link)} = @$g{qw(fonte sugestao link)};
    # #858: o que a norma permite (só os apontes de dinheiro do PDDE)
    my $nm = EduMaps::Model::Assessor::Normas->para_aponte($dbh, $inep, $r->{sinal}, $r->{dados});
    $r->{normas} = $nm if $nm;
    # #868: o que a norma prevê (os apontes de pendência e de prazo)
    my $cq = EduMaps::Model::Assessor::Normas->consequencias_aponte($dbh, $inep, $r->{sinal}, $r->{dados});
    $r->{consequencias} = $cq if $cq;
    $r->{cartao} = $r->{dados}{fora_do_cartao} ? 0 : 1;
  }
  return $class->ordenar($rows);
}

# Para cada regra: a fonte e o ano do dado, o que o aponte sugere (a ação, com
# a fonte e a natureza; a necessidade, quando faz sentido) e a tela onde se
# age. Sugere, não prescreve: o gestor edita a descrição antes de criar.
sub guia ($class, $sinal, $d) {
  my %g;
  if ($sinal eq 'saldo_parado') {
    %g = (fonte => 'PDDE Info (FNDE) e o plano da escola', link => '/gestor/dinheiro',
          acao => { descricao => sprintf('Planejar o uso do saldo do PDDE (%s sem gasto registrado desde %s)', _brl($d->{valor}), _mes($d->{desde})), fonte_recurso => 'pdde' });
  }
  elsif ($sinal eq 'pdde_sem_registro') {
    %g = (fonte => "PDDE Info (FNDE), $d->{ano}", link => '/gestor/dinheiro',
          acao => { descricao => sprintf('Registrar no plano as ações pagas com o PDDE de %d (%s recebidos)', $d->{ano}, _brl($d->{recebido})), fonte_recurso => 'pdde' });
  }
  elsif ($sinal eq 'necessidade_sem_fonte') {
    my $nat = ($d->{capital} // 0) > 0 && !($d->{custeio} // 0) ? 'capital' : ($d->{custeio} // 0) > 0 && !($d->{capital} // 0) ? 'custeio' : undef;
    %g = (fonte => "Plano de manutenção da escola e PDDE Info (FNDE), $d->{ano}", link => '/gestor/manutencao', sem_necessidade => 1,
          acao => { descricao => 'Planejar com o PDDE: ' . join(', ', map { $_->{descricao} } @{ $d->{necessidades} // [] }), fonte_recurso => 'pdde', ($nat ? (natureza => $nat) : ()) });
  }
  elsif ($sinal eq 'prestacao_chegando') {
    %g = (fonte => $d->{prazo_fonte} eq 'rede' ? "Plano da escola; prazo informado pela rede, $d->{exercicio}" : "Plano da escola; fim do exercício de $d->{exercicio}",
          link => '/gestor/dinheiro',
          acao => { descricao => "Consultar as normas das ações do PDDE de $d->{exercicio} antes da prestação de contas", prazo => $d->{prazo} });
  }
  elsif ($sinal eq 'natureza_excede') {
    %g = (fonte => "Plano da escola e PDDE Info (FNDE), $d->{ano}", link => '/gestor/dinheiro', sem_necessidade => 1,
          acao => { descricao => sprintf('Rever a natureza (custeio ou capital) e o valor das ações PDDE de %d', $d->{ano}) });
  }
  elsif ($sinal eq 'adesao_aberta') {
    %g = (fonte => ($d->{escopo} eq 'rede' ? 'Janela informada pela rede' : 'Janela informada pela administração do EduMaps')
                 . ", a partir do aviso oficial; critérios $d->{versao}", link => '/gestor/dinheiro', sem_necessidade => 1,
          acao => { descricao => sprintf('Conferir com a secretaria a adesão a %s até %s', $d->{nome} =~ s/^PDDE Equidade, //r, _data($d->{fim})),
                    prazo => $d->{fim} });
  }
  elsif ($sinal eq 'inclusao_sem_recurso') {
    %g = (fonte => "Censo Escolar $d->{censo_ano} e o plano de manutenção da escola", link => '/gestor/manutencao', sem_necessidade => 1,
          acao => { descricao => 'Prover para a educação especial: ' . join(' e ', map { lc($_->{descricao}) } @{ $d->{necessidades} // [] }) });
  }
  elsif ($sinal eq 'programa_elegivel') {
    my @dep = grep { $_->{estado} eq 'depende' } @{ $d->{programas} // [] };
    %g = (fonte => "Censo Escolar $d->{censo_ano}, PDDE Info e os critérios das normas ($d->{versao})", link => '/gestor/dinheiro', sem_necessidade => 1,
          acao => { descricao => @dep
            ? 'Conferir com a secretaria a adesão da rede aos programas do PDDE: ' . join('; ', map { $_->{nome} =~ s/^PDDE Equidade, //r } @dep)
            : 'Conferir com a secretaria como aderir aos programas do PDDE: ' . join('; ', map { $_->{nome} =~ s/^PDDE Equidade, //r } @{ $d->{programas} // [] }) });
  }
  elsif ($sinal eq 'oficina_proec') {
    %g = (fonte => "PDDE Info (FNDE), $d->{ano}; Res. CD/FNDE 16/2024 e 15/2021", link => '/gestor/dinheiro', sem_necessidade => 1,
          acao => { descricao => sprintf('Planejar as ações do Projeto de Formação com o PDDE Escola e Comunidade de %d (%s), com 3 orçamentos para cada oficina contratada', $d->{ano}, _brl($d->{valor})),
                    fonte_recurso => 'pdde', natureza => 'custeio' });
  }
  elsif ($sinal eq 'pendencia_fnde') {
    %g = (fonte => "PDDE Info (FNDE), exercício $d->{exercicio}", link => '/gestor/dinheiro',
          acao => { descricao => "Regularizar a pendência da prestação de contas do PDDE (exercício $d->{exercicio})" });
  }
  return { fonte => $g{fonte}, link => $g{link},
           sugestao => { acao => $g{acao}, necessidade => $g{sem_necessidade} ? undef : { descricao => $g{acao}{descricao} } } };
}

sub _aponte ($class, $dbh, $inep, $id) {
  my $r = $dbh->selectrow_hashref(q{SELECT * FROM clean.assessor_apontes WHERE id = ? AND cod_inep = ?}, undef, 0 + $id, 0 + $inep)
    or die { status => 404, error => 'Aponte não encontrado nesta escola.' };
  die { status => 409, error => 'Este aponte já tem desfecho.' } if $r->{desfecho};
  die { status => 409, error => 'Este aponte não vale mais (o dado mudou).' } if $r->{situacao} ne 'aberto';
  $r->{dados} = Mojo::JSON::from_json($r->{dados});
  return $r;
}

sub _desfecho ($class, $dbh, $id, $gestor_id, %c) {
  $dbh->do(q{UPDATE clean.assessor_apontes SET desfecho = ?, motivo = ?, acao_id = ?, necessidade_id = ?, gestor_id = ?,
                    desfecho_em = now(), atualizado_em = now() WHERE id = ?},
    undef, $c{desfecho}, $c{motivo}, $c{acao_id}, $c{necessidade_id}, $gestor_id, 0 + $id);
}

# Dispensar com o motivo: o aponte não volta enquanto o dado não mudar.
sub dispensar ($class, $dbh, $inep, $gestor_id, $id, $motivo) {
  $motivo = defined $motivo ? $motivo =~ s/^\s+|\s+$//gr : '';
  die { status => 400, error => 'Diga o motivo (até 300 caracteres).' } unless length($motivo) && length($motivo) <= 300;
  $class->_aponte($dbh, $inep, $id);
  $class->_desfecho($dbh, $id, $gestor_id, desfecho => 'dispensado', motivo => $motivo);
  return { id => 0 + $id, desfecho => 'dispensado' };
}

our $OBJETIVO = 'O que o assessor apontou';

# Virar ação do plano: no objetivo "O que o assessor apontou" (criado se
# faltar), com a fonte e a natureza sugeridas. A origem (o aponte, a regra e a
# versão) vai à auditoria do plano, no histórico da ação; não vai ao
# relatório da prestação de contas (AS-08).
# $planos: o model Gestor (as regras e a auditoria dos planos).
sub virar_acao ($class, $dbh, $planos, $inep, $gestor_id, $id, $in) {
  my $a = $class->_aponte($dbh, $inep, $id);
  my $sug = $class->guia($a->{sinal}, $a->{dados})->{sugestao}{acao};
  my $desc = $in->{descricao} // $sug->{descricao};
  $desc =~ s/^\s+|\s+$//g;
  die { status => 400, error => 'Descreva a ação (até 500 caracteres).' } unless length($desc) && length($desc) <= 500;
  my $plano_id = $in->{plano_id};
  die { status => 400, error => 'Escolha o plano.' } unless ($plano_id // '') =~ /^\d{1,18}$/;
  my $fonte = exists $in->{fonte_recurso} ? $in->{fonte_recurso} : $sug->{fonte_recurso};
  my $nat   = exists $in->{natureza} ? $in->{natureza} : $sug->{natureza};
  my $prazo = exists $in->{prazo} ? $in->{prazo} : $sug->{prazo};
  $prazo = undef if defined $prazo && $prazo eq '';
  die { status => 400, error => 'Prazo: AAAA-MM-DD.' } if defined $prazo && $prazo !~ /^\d{4}-\d{2}-\d{2}$/;
  my ($oid) = $dbh->selectrow_array('SELECT id FROM clean.planos_objetivos WHERE plano_id = ? AND titulo = ? ORDER BY id LIMIT 1',
    undef, 0 + $plano_id, $OBJETIVO);
  $oid //= $planos->objetivo_criar($inep, $gestor_id, $plano_id,
    { titulo => $OBJETIVO, descricao => 'Ações criadas a partir dos apontes do assessor do gestor (o dinheiro, a manutenção e a prestação de contas).' })->{id};
  my $acao = $planos->acao_criar($inep, $gestor_id, $plano_id, {
    objetivo_id => $oid, descricao => $desc, prazo => $prazo, fonte_recurso => $fonte,
    (($fonte // '') eq 'pdde' && $nat ? (natureza => $nat) : ()),
    origem => { assessor_aponte => 0 + $id, sinal => $a->{sinal}, versao => $a->{versao} },
  });
  $class->_desfecho($dbh, $id, $gestor_id, desfecho => 'virou_acao', acao_id => $acao->{id});
  return { id => 0 + $id, desfecho => 'virou_acao', acao => $acao, plano_id => 0 + $plano_id };
}

# Virar necessidade do plano de manutenção (do gestor).
sub virar_necessidade ($class, $dbh, $inep, $gestor_id, $id, $in) {
  my $a = $class->_aponte($dbh, $inep, $id);
  my $sug = $class->guia($a->{sinal}, $a->{dados})->{sugestao}{necessidade}
    or die { status => 409, error => 'Este aponte já é do plano de manutenção: abra o plano de manutenção.' };
  my $desc = $in->{descricao} // $sug->{descricao};
  $desc =~ s/^\s+|\s+$//g;
  die { status => 400, error => 'Descreva a necessidade (até 300 caracteres).' } unless length($desc) && length($desc) <= 300;
  my $cat = $in->{categoria} // 'essencial';
  die { status => 400, error => 'Categoria: essencial ou desejável.' } unless $cat =~ /^(essencial|desejavel)$/;
  require EduMaps::Model::Manutencao;
  my $n = EduMaps::Model::Manutencao->criar($dbh, $inep, $gestor_id, { descricao => $desc, categoria => $cat });
  $class->_desfecho($dbh, $id, $gestor_id, desfecho => 'virou_necessidade', necessidade_id => $n->{id});
  return { id => 0 + $id, desfecho => 'virou_necessidade', necessidade => $n };
}

# O resumo diário (AS-04): os apontes abertos ainda não enviados, por escola.
sub novos ($class, $dbh, $inep, %o) {
  $class->atualizar($dbh, $inep, %o);
  return [ grep { !$_->{notificado} } @{ $class->abertos($dbh, $inep) } ];
}

# Anexa aos resumos do dia os apontes novos de cada escola, para os mesmos
# gestores dos alertas dos planos (plano vigente com os alertas ligados). A
# assinatura leva os ids: um aponte novo é novidade; um já enviado, não.
sub anexar_resumos ($class, $dbh, $resumos, %o) {
  my $cand = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} });
    SELECT DISTINCT g.id AS gestor_id, g.nome, g.email, p.cod_inep
      FROM clean.planos_gestao p
      JOIN clean.gestores g ON g.cod_inep::bigint = p.cod_inep
     WHERE p.situacao = 'vigente' AND p.arquivado_em IS NULL AND p.alertas_ativos AND g.email IS NOT NULL
       AND g.access_role = 'gestor'
       -- #897: numa escola de rede com conta de rede, só a conta confirmada recebe os apontes
       AND (EXISTS (SELECT 1 FROM clean.gestor_confirmacoes gc WHERE gc.gestor_id = g.id AND gc.situacao = 'confirmada')
            OR NOT EXISTS (
              SELECT 1 FROM (SELECT DISTINCT ON (co_entidade) tp_dependencia, co_municipio FROM clean.censo_escolas
                              WHERE co_entidade = p.cod_inep ORDER BY co_entidade, nu_ano_censo DESC) u
                JOIN clean.rede_vinculos v ON v.revogado_em IS NULL
                 AND v.tp_dependencia = u.tp_dependencia AND v.co_municipio = u.co_municipio
                JOIN clean.gestores rg ON rg.id = v.gestor_id AND rg.access_role = 'rede'))
    SQL
  my %por_gestor = map { $_->{gestor_id} => $_ } @$resumos;
  my %novos;
  for my $c (@$cand) {
    my $n = $novos{ $c->{cod_inep} } //= eval { $class->novos($dbh, $c->{cod_inep}, %o) } // [];
    next unless @$n;
    my $g = $por_gestor{ $c->{gestor_id} } //= do {
      push @$resumos, { gestor_id => $c->{gestor_id} + 0, nome => $c->{nome}, email => $c->{email},
                        cod_inep => $c->{cod_inep} + 0, planos => [], n_acoes => 0, assinatura => '' };
      $resumos->[-1];
    };
    $g->{assessor} = $n;
    $g->{assinatura} = sha256_hex(join "\n", $g->{assinatura}, 'assessor:' . join(',', map { $_->{id} } @$n));
  }
  return $resumos;
}

sub marcar_notificados ($class, $dbh, $ids) {
  return unless $ids && @$ids;
  $dbh->do(q{UPDATE clean.assessor_apontes SET notificado_em = now(), visto_em = coalesce(visto_em, now()) WHERE id = ANY(?)},
    undef, [ map { 0 + $_ } @$ids ]);
}

# A escola viu os apontes no painel (#859, AS-06): a rede separa "sem
# resposta" de "a escola ainda não viu".
sub marcar_vistos ($class, $dbh, $ids) {
  return unless $ids && @$ids;
  $dbh->do(q{UPDATE clean.assessor_apontes SET visto_em = now() WHERE id = ANY(?) AND visto_em IS NULL},
    undef, [ map { 0 + $_ } @$ids ]);
}
1;
