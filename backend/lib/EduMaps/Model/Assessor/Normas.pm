package EduMaps::Model::Assessor::Normas;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Normas;
use EduMaps::Model::Diretrizes::Consulta;
use YAML::XS ();

# #858 (épico #854, peça 3): o que a norma permite para cada aponte.
#
# É a busca da #839 ao contrário, sem modelo de linguagem: do aponte de
# dinheiro do PDDE para os trechos de BASE (curados no manifesto, #840) das
# normas das destinações que a escola recebeu no exercício. Nada roda a cada
# abertura do painel além de SQL; a marca `base` exclui a vedação na carga.
#
#   - a norma PRÓPRIA da destinação (ex.: a 16/2024 do Escola e Comunidade):
#     os trechos-raiz de base dela;
#   - sem norma própria (ex.: a Educação Conectada): os artigos de base da
#     regra geral (a 15/2021, Art. 4º), e o aponte diz isso;
#   - a necessidade com consulta às normas (#840): a vedação apontada tira o
#     PDDE dela; a base achada vai citada.
#
# Não é parecer: aponta o trecho para conferir. Nunca "compre X".

our %SINAIS = map { ($_ => 1) } qw(saldo_parado pdde_sem_registro necessidade_sem_fonte natureza_excede);

# Os trechos-raiz de base das normas: o dispositivo marcado cujo pai não é
# base (o "Art. 4º", não os incisos dele). A vedação nunca entra.
sub _raizes ($dbh, $ids, $so_artigos) {
  return [] unless @$ids;
  return $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ids, $so_artigos ? 1 : 0);
    SELECT t.norma_id, t.dispositivo, t.texto, t.ordem
      FROM clean.norma_trecho t
     WHERE t.norma_id = ANY(?) AND t.base AND NOT t.vedacao
       AND NOT EXISTS (SELECT 1 FROM clean.norma_trecho p
                        WHERE p.norma_id = t.norma_id AND p.base AND t.dispositivo LIKE p.dispositivo || ', %')
       AND (? = 0 OR t.dispositivo LIKE 'Art.%')
     ORDER BY t.norma_id, t.ordem
    SQL
}

# O ano do PDDE do aponte: o do dado, senão o último repasse da escola.
sub _ano ($dbh, $inep, $d) {
  return 0 + $d->{ano} if $d->{ano};
  my ($a) = $dbh->selectrow_array('SELECT max(ano) FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, 0 + $inep);
  return $a;
}

# O que a norma permite para as destinações num exercício. Devolve
# { exercicio, normas => [ {id, nome, url_oficial, propria, destinacoes, trechos => [{dispositivo, texto}]} ],
#   so_geral => [destinações sem norma própria] }.
sub permite ($class, $dbh, $destinacoes, $exercicio) {
  my (%norma, %dest_de, %propria_de, @so_geral);
  for my $dest (@$destinacoes) {
    my @n = @{ EduMaps::Model::Normas->normas_aplicaveis($dbh, $dest, $exercicio) };
    my @prop = grep { $_->{propria} } @n;
    # a norma própria que é a regra geral (a 15/2021 do PDDE Básico) traz as
    # outras gerais junto (a 6/2023 vale para toda conta do PDDE); a norma
    # própria de programa (a 16/2024) fica sozinha
    my $prop_geral = grep { $_->{geral} } @prop;
    my @usar = (@prop, ((!@prop || $prop_geral) ? grep { $_->{geral} && !$_->{propria} } @n : ()));
    push @so_geral, $dest unless @prop;
    for my $n (@usar) {
      $norma{ $n->{id} } //= $n;
      push @{ $dest_de{ $n->{id} } }, $dest unless grep { $_ eq $dest } @{ $dest_de{ $n->{id} } // [] };
      $propria_de{ $n->{id} } ||= $n->{propria} ? 1 : 0;
    }
  }
  my @ids = sort keys %norma;
  # a norma própria mostra todos os trechos-raiz (o anexo dos gastos
  # elegíveis inclusive); a regra geral, só os artigos
  my %trechos;
  push @{ $trechos{ $_->{norma_id} } }, $_ for @{ _raizes($dbh, [ grep { $propria_de{$_} } @ids ], 0) },
                                              @{ _raizes($dbh, [ grep { !$propria_de{$_} } @ids ], 1) };
  my @normas = map {
    my $n = $norma{$_};
    +{ id => $n->{id}, nome => "$n->{tipo} nº $n->{numero}/$n->{ano}", url_oficial => $n->{url_oficial},
       propria => $propria_de{$_} ? 1 : 0, destinacoes => $dest_de{$_},
       trechos => [ map { +{ dispositivo => $_->{dispositivo}, texto => $_->{texto} } } sort { $a->{ordem} <=> $b->{ordem} } @{ $trechos{$_} } ] }
  } grep { $trechos{$_} } @ids;
  @normas = sort { $b->{propria} <=> $a->{propria} || $a->{nome} cmp $b->{nome} } @normas;
  return { exercicio => 0 + $exercicio, normas => \@normas, so_geral => \@so_geral };
}

# Para o aponte: undef se o sinal não é de dinheiro; senão o `permite` das
# destinações que a escola recebeu no ano, e, na necessidade, a consulta.
sub para_aponte ($class, $dbh, $inep, $sinal, $d) {
  return undef unless $SINAIS{$sinal};
  my $ano = _ano($dbh, $inep, $d) or return { normas => [], so_geral => [], necessidades => [] };
  my $dest = $dbh->selectcol_arrayref(
    'SELECT DISTINCT destinacao FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ? ORDER BY 1', undef, 0 + $inep, $ano);
  my $r = $class->permite($dbh, $dest, $ano);
  $r->{necessidades} = [];
  if ($sinal eq 'necessidade_sem_fonte') {
    my @nec = @{ $d->{necessidades} // [] };
    my $c = EduMaps::Model::Diretrizes::Consulta->por_necessidade($dbh, [ map { $_->{id} } grep { $_->{id} } @nec ]);
    for my $n (@nec) {
      my $q = $c->{ $n->{id} // '' } or next;
      next unless ($q->{estado} // '') =~ /^(ha_base|ha_vedacao)$/;
      push @{ $r->{necessidades} }, {
        id => 0 + $n->{id}, descricao => $n->{descricao}, estado => $q->{estado}, destinacao => $q->{destinacao},
        citados => [ map { +{ norma => $_->{norma}, dispositivo => $_->{dispositivo}, url_oficial => $_->{url_oficial} } } @{ $q->{citados} // [] } ],
      };
    }
  }
  return $r;
}

# --- O que a norma prevê (#868) ----------------------------------------------
#
# Nos apontes de pendência e de prazo, os trechos de CONSEQUÊNCIA (marca
# curada `consequencia:` do manifesto): o que acontece quando a prestação de
# contas falta ou tem pendência. Das normas que valem no exercício: as gerais
# e as próprias das destinações que a escola recebeu. Sem marca, sem trecho.
# Não é parecer nem ameaça: o trecho, para conferir.

our %SINAIS_CONSEQUENCIA = map { ($_ => 1) } qw(pendencia_fnde prestacao_chegando);

sub preve ($class, $dbh, $destinacoes, $exercicio) {
  my (%norma, %dest_de);
  for my $dest (@$destinacoes ? @$destinacoes : ('')) {
    for my $n (@{ EduMaps::Model::Normas->normas_aplicaveis($dbh, $dest, $exercicio) }) {
      next unless $n->{geral} || $n->{propria};
      $norma{ $n->{id} } //= $n;
      push @{ $dest_de{ $n->{id} } }, $dest if $n->{propria} && length $dest;
    }
  }
  my @ids = sort keys %norma;
  my $rows = @ids ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@ids) : [];
    SELECT t.norma_id, t.dispositivo, t.texto, t.ordem
      FROM clean.norma_trecho t
     WHERE t.norma_id = ANY(?) AND t.consequencia AND NOT t.vedacao
       AND NOT EXISTS (SELECT 1 FROM clean.norma_trecho p
                        WHERE p.norma_id = t.norma_id AND p.consequencia AND t.dispositivo LIKE p.dispositivo || ', %')
     ORDER BY t.norma_id, t.ordem
    SQL
  my %trechos;
  push @{ $trechos{ $_->{norma_id} } }, { dispositivo => $_->{dispositivo}, texto => $_->{texto} } for @$rows;
  my @normas = map {
    my $n = $norma{$_};
    +{ id => $n->{id}, nome => "$n->{tipo} nº $n->{numero}/$n->{ano}", url_oficial => $n->{url_oficial},
       propria => $dest_de{$_} ? 1 : 0, destinacoes => $dest_de{$_} // [], trechos => $trechos{$_} }
  } grep { $trechos{$_} } @ids;
  @normas = sort { $b->{propria} <=> $a->{propria} || $a->{nome} cmp $b->{nome} } @normas;
  return { exercicio => 0 + $exercicio, normas => \@normas };
}

# Para o aponte: undef se o sinal não é de pendência ou prazo; senão o
# `preve` do exercício do aponte.
sub consequencias_aponte ($class, $dbh, $inep, $sinal, $d) {
  return undef unless $SINAIS_CONSEQUENCIA{$sinal};
  my $ano = $d->{exercicio} // _ano($dbh, $inep, $d) // return undef;
  my $dest = $dbh->selectcol_arrayref(
    'SELECT DISTINCT destinacao FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ? ORDER BY 1', undef, 0 + $inep, $ano);
  my $r = $class->preve($dbh, $dest, $ano);
  return @{ $r->{normas} } ? $r : undef;
}

# --- A avaliação (o gate, AS-11) ---------------------------------------------

sub ler_conjunto ($class, $arquivo) {
  my $c = YAML::XS::LoadFile($arquivo);
  my @erros;
  push @erros, 'sem versao' unless ($c->{versao} // '') =~ /^avaliacao-assessor-normas-v\d+$/;
  my %id;
  for my $k (@{ $c->{casos} // [] }) {
    my $q = $k->{id} // '(sem id)';
    push @erros, "id repetido: $q" if $id{$q}++;
    push @erros, "$q: sem destinações" unless ref $k->{destinacoes} eq 'ARRAY' && @{ $k->{destinacoes} };
    push @erros, "$q: exercício inválido" unless ($k->{exercicio} // '') =~ /^\d{4}$/;
    push @erros, "$q: esperado não é lista de norma|dispositivo"
      unless ref $k->{esperado} eq 'ARRAY' && !grep { !/^[\w-]+\|.+/ } @{ $k->{esperado} };
    $k->{proibido} //= [];
    $k->{so_geral} = $k->{so_geral} ? 1 : 0;
  }
  push @erros, 'sem casos' unless %id;
  die "conjunto inválido ($arquivo):\n  " . join("\n  ", @erros) . "\n" if @erros;
  return $c;
}

# Um caso: os trechos mostrados, o erro grave (trecho de vedação mostrado) e
# o que faltou. Confere a vedação no próprio acervo, trecho a trecho.
sub pontuar ($class, $dbh, $k) {
  my $r = $class->permite($dbh, $k->{destinacoes}, $k->{exercicio});
  my @mostrados = map { my $n = $_; map { "$n->{id}|$_->{dispositivo}" } @{ $n->{trechos} } } @{ $r->{normas} };
  my %m = map { ($_ => 1) } @mostrados;
  my @graves = grep {
    my ($nid, $disp) = split /\|/, $_, 2;
    $dbh->selectrow_array('SELECT 1 FROM clean.norma_trecho WHERE norma_id = ? AND dispositivo = ? AND vedacao', undef, $nid, $disp);
  } @mostrados;
  my %normas = map { ($_->{id} => 1) } @{ $r->{normas} };
  my @falhas = (
    (map { "faltou $_" } grep { !$m{$_} } @{ $k->{esperado} }),
    (map { "apareceu $_ (fora de vigência)" } grep { $normas{$_} } @{ $k->{proibido} }),
    ((@{ $r->{so_geral} } ? 1 : 0) != $k->{so_geral} ? ('só a regra geral: ' . (@{ $r->{so_geral} } ? 'sim' : 'não')) : ()),
    (map { "VEDAÇÃO mostrada: $_" } @graves),
  );
  return { ok => @falhas ? 0 : 1, falhas => \@falhas, graves => scalar @graves, mostrados => \@mostrados, so_geral => $r->{so_geral} };
}

sub resumo_avaliacao ($class, $res, $dbh = undef) {
  my %s = (n => scalar @$res, ok => scalar(grep { $_->[1]{ok} } @$res));
  $s{graves} += $_->[1]{graves} for @$res;
  $s{graves} //= 0;
  return \%s unless $dbh;
  my ($b, $v) = $dbh->selectrow_array('SELECT count(*) FILTER (WHERE base), count(*) FILTER (WHERE vedacao) FROM clean.norma_trecho');
  $s{acervo} = { base => 0 + $b, vedacao => 0 + $v };
  return \%s;
}

sub relatorio_avaliacao ($class, $conj, $res, $s, $data) {
  my $md = "# A avaliação de \"o que a norma permite\" (`$EduMaps::Model::Assessor::Versao::VERSAO`, $conj->{versao})\n\n"
    . "Rodada de $data, contra o acervo de normas do banco. Gerado por `backend/script/assessor/avaliar_normas.pl`. "
    . "Sem modelo de linguagem: o resultado é o mesmo a cada rodada com o mesmo acervo.\n\n"
    . "## O resumo\n\n| Medida | Resultado |\n|---|---|\n"
    . "| **Trecho de vedação mostrado como base** (o erro grave) | **$s->{graves}** |\n"
    . "| Casos com todos os trechos esperados (a cobertura) | $s->{ok} de $s->{n} |\n"
    . ($s->{acervo} ? "| O acervo | $s->{acervo}{base} trechos de base e $s->{acervo}{vedacao} de vedação |\n" : '')
    . "\n## Caso a caso\n\n| Caso | Destinações (exercício) | Esperado | Mostrado | Resultado |\n|---|---|---|---|---|\n";
  for my $p (@$res) {
    my ($k, $r) = @$p;
    my $f = sub ($l) { join('; ', map { s/\|/, /r } @$l) || '—' };
    $md .= sprintf "| %s | %s (%d)%s | %s | %s | %s |\n", $k->{id}, join('; ', @{ $k->{destinacoes} }), $k->{exercicio},
      ($k->{so_geral} ? ', só a regra geral' : ''), $f->($k->{esperado}), $f->($r->{mostrados}),
      $r->{ok} ? 'ok' : join('; ', @{ $r->{falhas} });
  }
  return $md . "\nO gate (#858): zero trecho de vedação mostrado. A marca `base` é curada à mão no manifesto `data_pipeline/normas/pdde.yml` e exclui a vedação na carga.\n";
}

1;
