package EduMaps::Model::Elegibilidade;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::File qw(curfile);
use YAML::XS ();

# #866 (épico #854): a que programa do PDDE a escola pode aderir.
#
# Os critérios de elegibilidade vêm CURADOS de
# backend/share/elegibilidade.yml (não do texto da norma: o Anexo I da
# 8/2026 é uma tabela que o PDF embaralha). Cada critério é conferido pelo
# dado (uma regra abaixo) ou "depende" de algo que o dado não confere (a
# adesão da rede, a lista prévia da Secadi).
#
# O semáforo (rodada docs/personas/publicos/avaliacoes/2026-12-11-elegibilidade.md):
#   nao_atende  um critério conferível falha (EL-02: diz qual);
#   depende     o conferível passa e falta algo não conferível, ou o dado
#               falta (EL-01: "atende" só com tudo conferível);
#   atende      todos os critérios conferíveis e passam.
# A priorização (quem recebe primeiro) não é avaliada (EL-06). Não é
# promessa nem direito: é o critério, para conferir.
#
# #894 (AE-02): o critério "a rede tenha aderido a X" leva `politica:` no
# arquivo. A rede informa a adesão (clean.rede_politicas_adesao); com ela, o
# critério passa (aderiu a uma das políticas da lista) ou falha (informou que
# não aderiu a nenhuma); sem ela, continua "depende".

our %ROTULO = (atende => 'atende', depende => 'depende', nao_atende => 'não atende');
my %ORDEM = (atende => 2, depende => 1, nao_atende => 0);

sub _b ($v) { defined $v ? ($v ? 1 : 0) : undef }

# As regras: sub(dados da escola) -> 1 (passa), 0 (falha) ou undef (sem dado).
# O dado de cada uma: o Censo Escolar (o mais recente), o PDDE Info, o INSE.
our %REGRAS;
%REGRAS = (
  ativa                => sub ($e) { defined $e->{situacao} ? ($e->{situacao} == 1 ? 1 : 0) : undef },
  ativa_com_matricula  => sub ($e) {
    return undef unless defined $e->{situacao};
    return 0 unless $e->{situacao} == 1;
    return defined $e->{mat_bas} ? ($e->{mat_bas} > 0 ? 1 : 0) : undef;
  },
  rede_publica         => sub ($e) { defined $e->{dependencia} ? (($e->{dependencia} =~ /^[123]$/) ? 1 : 0) : undef },
  predio_proprio       => sub ($e) { defined $e->{ocupacao} ? ($e->{ocupacao} == 1 ? 1 : 0) : undef },
  predio_proprio_ou_cedido => sub ($e) { defined $e->{ocupacao} ? (($e->{ocupacao} == 1 || $e->{ocupacao} == 3) ? 1 : 0) : undef },
  # a UEx: o CNPJ da UEx no repasse do PDDE Info; sem repasse, o dado não diz
  uex                  => sub ($e) { $e->{uex} ? 1 : undef },
  matricula_educacao_especial => sub ($e) { defined $e->{mat_esp} ? ($e->{mat_esp} > 0 ? 1 : 0) : undef },
  oferta_eja           => sub ($e) {
    return 1 if ($e->{mat_eja} // 0) > 0 || $e->{in_eja};
    return defined $e->{mat_eja} || defined $e->{in_eja} ? 0 : undef;
  },
  escola_campo         => sub ($e) { defined $e->{localizacao} ? ($e->{localizacao} == 2 ? 1 : 0) : undef },
  escola_indigena      => sub ($e) {
    return 1 if ($e->{diferenciada} // -1) == 2 || $e->{educacao_indigena};
    return defined $e->{diferenciada} || defined $e->{educacao_indigena} ? 0 : undef;
  },
  escola_quilombola    => sub ($e) { defined $e->{diferenciada} ? ($e->{diferenciada} == 3 ? 1 : 0) : undef },
  campo_indigena_quilombola => sub ($e) {
    my @r = map { $REGRAS{$_}->($e) } qw(escola_campo escola_indigena escola_quilombola);
    return 1 if grep { defined && $_ } @r;
    return (grep { !defined } @r) ? undef : 0;
  },
  conselho_escolar     => sub ($e) { _b($e->{conselho}) },
  # a Mesorregião do Marajó (PA): a mesorregião do IBGE que o próprio Censo
  # Escolar traz na escola (no_mesorregiao). Fora do PA, não; no PA sem a
  # mesorregião no Censo, o dado não diz
  marajo               => sub ($e) {
    return undef unless defined $e->{uf};
    return 0 unless $e->{uf} eq 'PA';
    return defined $e->{mesorregiao} ? ($e->{mesorregiao} =~ /^maraj[oó]$/i ? 1 : 0) : undef;
  },
  inse_ate_iii         => sub ($e) { defined $e->{inse_nivel} ? ($e->{inse_nivel} <= 3 ? 1 : 0) : undef },
  inse_ate_iv          => sub ($e) { defined $e->{inse_nivel} ? ($e->{inse_nivel} <= 4 ? 1 : 0) : undef },
);

# backend/share: a imagem do backend só leva backend/ (não data_pipeline/)
sub caminho ($class, $nome = 'elegibilidade.yml') { curfile->dirname->dirname->dirname->dirname->child('share', $nome)->to_string }

# Lê e valida o arquivo curado. Morre com a lista dos problemas.
sub ler ($class, $arquivo = undef) {
  $arquivo //= $class->caminho;
  my $c = YAML::XS::LoadFile($arquivo);
  my @erros;
  push @erros, 'sem versao' unless ($c->{versao} // '') =~ /^elegibilidade-v\d+$/;
  my %id;
  my %pol;
  for my $p (@{ $c->{politicas} // [] }) {
    push @erros, 'política sem id válido ou sem nome' unless ($p->{id} // '') =~ /^[a-z0-9_]{1,40}$/ && length($p->{nome} // '');
    push @erros, "política repetida: $p->{id}" if $pol{ $p->{id} // '' }++;
  }
  my $crit = sub ($q, $l) {
    push @erros, "$q: sem critérios" unless ref $l eq 'ARRAY' && @$l;
    for my $k (@{ ref $l eq 'ARRAY' ? $l : [] }) {
      push @erros, "$q: critério sem texto ou dispositivo" unless length($k->{texto} // '') && length($k->{dispositivo} // '');
      push @erros, "$q: critério com confere e depende, ou sem nenhum ($k->{dispositivo})" unless defined($k->{confere}) xor defined($k->{depende});
      push @erros, "$q: regra desconhecida: $k->{confere}" if defined $k->{confere} && !$REGRAS{ $k->{confere} };
      if (defined $k->{politica}) {
        push @erros, "$q: política em critério conferível ($k->{dispositivo})" unless defined $k->{depende};
        push @erros, "$q: politica não é lista ($k->{dispositivo})" unless ref $k->{politica} eq 'ARRAY' && @{ $k->{politica} };
        push @erros, "$q: política desconhecida: $_" for grep { !$pol{$_} } @{ ref $k->{politica} eq 'ARRAY' ? $k->{politica} : [] };
      }
    }
  };
  for my $p (@{ $c->{programas} // [] }) {
    my $q = $p->{id} // '(sem id)';
    push @erros, "id repetido: $q" if $id{$q}++;
    push @erros, "$q: sem $_" for grep { !length($p->{$_} // '') } qw(id nome norma adesao exercicio_de);
    push @erros, "$q: recebe não é lista" unless ref $p->{recebe} eq 'ARRAY' && @{ $p->{recebe} };
    if ($p->{grupos}) {
      $crit->("$q/" . ($_->{nome} // '?'), $_->{criterios}) for @{ $p->{grupos} };
    }
    else {
      # numa chave nova: o alias do YAML (`*diversidades`) é o MESMO valor
      # em todos os programas, e atribuir a `criterios` mudaria todos
      $p->{lista} = [ @{ $p->{criterios} // [] }, @{ $p->{criterios_proprios} // [] } ];
      $crit->($q, $p->{lista});
    }
  }
  push @erros, 'sem programas' unless %id;
  die "elegibilidade inválida ($arquivo):\n  " . join("\n  ", @erros) . "\n" if @erros;
  return $c;
}

# Um conjunto de critérios: cada um com o estado (ok, falha, depende) e o
# motivo; o estado do conjunto pelo semáforo.
sub _criterios ($e, $lista) {
  my @out;
  for my $k (@$lista) {
    my %c = (texto => $k->{texto}, dispositivo => $k->{dispositivo});
    if (defined $k->{politica}) {
      # #894: a adesão informada pela rede decide; sem ela, depende
      $c{politica} = [ @{ $k->{politica} } ];
      my @inf = map { ($e->{politicas} // {})->{$_} } @{ $k->{politica} };
      if (my ($sim) = grep { $_ && $_->{aderiu} } @inf) {
        @c{qw(estado motivo)} = ('ok', 'a rede informou a adesão' . ($sim->{data_adesao} ? ' em ' . join('/', reverse split /-/, $sim->{data_adesao}) : ''));
      }
      elsif (!grep { !$_ } @inf) { @c{qw(estado motivo)} = ('falha', 'a rede informou que não aderiu') }
      else { @c{qw(estado motivo)} = ('depende', $k->{depende}) }
    }
    elsif (defined $k->{depende}) { @c{qw(estado motivo)} = ('depende', $k->{depende}) }
    else {
      my $v = $REGRAS{ $k->{confere} }->($e);
      @c{qw(estado motivo)} = !defined $v ? ('depende', 'o dado não diz (sem o dado no Censo ou no PDDE Info)')
                            : $v ? ('ok', undef) : ('falha', undef);
      $c{sem_dado} = 1 unless defined $v;
    }
    push @out, \%c;
  }
  my $estado = (grep { $_->{estado} eq 'falha' } @out) ? 'nao_atende'
             : (grep { $_->{estado} eq 'depende' } @out) ? 'depende' : 'atende';
  # o "depende" que vem do dado ausente (e não da adesão da rede) não vai ao
  # aponte: "pode atender a tudo" porque falta o Censo seria ruído
  my $sem_dado = (grep { $_->{sem_dado} } @out) ? 1 : 0;
  return ($estado, \@out, $sem_dado);
}

# #893/#894: as políticas de que o "depende" espera (a adesão da rede ainda
# não informada) e se o "depende" é só da rede (todo critério pendente é uma
# política). Sobre a lista de critérios já avaliada.
sub _pendencia_rede ($l) {
  my @dep = grep { $_->{estado} eq 'depende' } @$l;
  my %p; my @ids = grep { !$p{$_}++ } map { @{ $_->{politica} // [] } } @dep;
  return (\@ids, (@dep && !grep { !$_->{politica} } @dep) ? 1 : 0);
}

# Avalia todos os programas para os dados de uma escola (função pura).
# Devolve [ {id, nome, norma, adesao, estado, recebe, criterios | grupos} ].
sub avaliar ($class, $c, $e) {
  my @out;
  my %nome_pol = map { ($_->{id} => $_->{nome}) } @{ $c->{politicas} // [] };
  for my $p (@{ $c->{programas} }) {
    my %r = (id => $p->{id}, nome => $p->{nome}, norma => $p->{norma}, adesao => $p->{adesao},
             recebe => (grep { my $re = $_; grep { _like($_, $re) } @{ $e->{destinacoes} // [] } } @{ $p->{recebe} }) ? 1 : 0);
    if ($p->{grupos}) {
      my @g = map { my ($s, $l, $sd) = _criterios($e, $_->{criterios}); +{ nome => $_->{nome}, estado => $s, criterios => $l, sem_dado => $sd } } @{ $p->{grupos} };
      $r{grupos} = \@g;
      ($r{estado}) = sort { $ORDEM{$b} <=> $ORDEM{$a} } map { $_->{estado} } @g;
      # sem dado só se todos os grupos no melhor estado dependem do dado
      $r{sem_dado} = (grep { $_->{estado} eq $r{estado} && !$_->{sem_dado} } @g) ? 0 : 1;
      # as políticas pendentes dos grupos no melhor estado
      my (%v, $so) = ();
      $so = 1;
      for my $x (grep { $_->{estado} eq $r{estado} } @g) {
        my ($ids, $s) = _pendencia_rede($x->{criterios});
        $v{$_}++ for @$ids;
        $so &&= $s;
      }
      $r{politicas_pendentes} = [ sort keys %v ];
      $r{so_rede} = ($r{estado} eq 'depende' && $so) ? 1 : 0;
    }
    else {
      @r{qw(estado criterios sem_dado)} = _criterios($e, $p->{lista});
      my ($ids, $so) = _pendencia_rede($r{criterios});
      $r{politicas_pendentes} = $ids;
      $r{so_rede} = ($r{estado} eq 'depende' && $so) ? 1 : 0;
    }
    $r{politicas_pendentes} = [ map { +{ id => $_, nome => $nome_pol{$_} // $_ } } @{ $r{politicas_pendentes} } ];
    push @out, \%r;
  }
  return \@out;
}

# O ILIKE do padrão do arquivo sobre o texto da destinação.
sub _like ($texto, $padrao) {
  my $re = join '', map { $_ eq '%' ? '.*' : $_ eq '_' ? '.' : quotemeta } split /([%_])/, $padrao;
  return $texto =~ /^$re$/i;
}

# Os dados da escola que as regras leem. Undef se a escola não está no Censo.
sub dados ($class, $dbh, $inep) {
  my $c = $dbh->selectrow_hashref(<<~'SQL', undef, 0 + $inep) or return undef;
    SELECT nu_ano_censo, sg_uf, tp_dependencia, co_municipio, tp_situacao_funcionamento, tp_ocupacao_predio_escolar, tp_localizacao,
           tp_localizacao_diferenciada, in_educacao_indigena, in_orgao_conselho_escolar, in_eja, no_mesorregiao
      FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  my $m = $dbh->selectrow_hashref(<<~'SQL', undef, 0 + $inep, $c->{nu_ano_censo}) // {};
    SELECT qt_mat_bas, qt_mat_esp, qt_mat_eja FROM clean.censo_matriculas WHERE co_entidade = ? AND nu_ano_censo = ?
    SQL
  my ($ano) = $dbh->selectrow_array('SELECT max(ano) FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, 0 + $inep);
  my $dest = defined $ano ? $dbh->selectcol_arrayref(
    'SELECT DISTINCT destinacao FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano >= ? ORDER BY 1', undef, 0 + $inep, $ano - 1) : [];
  my ($uex) = $dbh->selectrow_array(
    q{SELECT cnpj_uex FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND nullif(btrim(cnpj_uex), '') IS NOT NULL ORDER BY ano DESC LIMIT 1},
    undef, 0 + $inep);
  my ($inse) = $dbh->selectrow_array(q{SELECT to_regclass('clean.inse') IS NOT NULL})
    ? $dbh->selectrow_array('SELECT inse_classificacao FROM clean.inse WHERE id_escola = ? ORDER BY nu_ano_saeb DESC LIMIT 1', undef, 0 + $inep)
    : ();
  # #894: a adesão da rede da escola às políticas (informada pela rede)
  my %pol;
  if ($dbh->selectrow_array(q{SELECT to_regclass('clean.rede_politicas_adesao') IS NOT NULL})) {
    my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $c->{tp_dependencia}, $c->{co_municipio});
      SELECT politica, aderiu, data_adesao::text AS data_adesao FROM clean.rede_politicas_adesao
       WHERE tp_dependencia = ? AND co_municipio = ?
      SQL
    %pol = map { ($_->{politica} => { aderiu => $_->{aderiu} ? 1 : 0, data_adesao => $_->{data_adesao} }) } @$rows;
  }
  my %romano = (I => 1, II => 2, III => 3, IV => 4, V => 5, VI => 6, VII => 7, VIII => 8);
  my ($nivel) = ($inse // '') =~ /N[íi]vel\s+([IVX]+)/;
  return {
    censo_ano => 0 + $c->{nu_ano_censo}, uf => $c->{sg_uf}, dependencia => $c->{tp_dependencia}, mesorregiao => $c->{no_mesorregiao},
    situacao => $c->{tp_situacao_funcionamento}, ocupacao => $c->{tp_ocupacao_predio_escolar},
    localizacao => $c->{tp_localizacao}, diferenciada => $c->{tp_localizacao_diferenciada},
    educacao_indigena => $c->{in_educacao_indigena}, conselho => $c->{in_orgao_conselho_escolar}, in_eja => $c->{in_eja},
    mat_bas => $m->{qt_mat_bas}, mat_esp => $m->{qt_mat_esp}, mat_eja => $m->{qt_mat_eja},
    uex => $uex ? 1 : 0, inse_nivel => $nivel ? $romano{$nivel} : undef,
    pdde_ano => defined $ano ? 0 + $ano : undef, destinacoes => $dest,
    tp_dependencia => 0 + $c->{tp_dependencia}, co_municipio => 0 + $c->{co_municipio}, politicas => \%pol,
  };
}

# Para a escola: { versao, censo_ano, pdde_ano, programas }.
sub para_escola ($class, $dbh, $inep, $c = undef) {
  $c //= $class->ler;
  my $e = $class->dados($dbh, $inep) or return undef;
  return { versao => $c->{versao}, censo_ano => $e->{censo_ano}, pdde_ano => $e->{pdde_ano},
           programas => $class->avaliar($c, $e) };
}

# --- O gate (EL-08) ----------------------------------------------------------
# Um conjunto de perfis de escola (os dados que as regras leem) com o
# semáforo esperado por programa. O erro grave é "atende" quando o esperado
# não é "atende".
sub avaliar_conjunto ($class, $c, $arquivo) {
  my $k = YAML::XS::LoadFile($arquivo);
  die "conjunto sem versao\n" unless ($k->{versao} // '') =~ /^avaliacao-elegibilidade-v\d+$/;
  my (@graves, @erros, $n);
  for my $p (@{ $k->{perfis} }) {
    my %r = map { ($_->{id} => $_->{estado}) } @{ $class->avaliar($c, $p->{dados}) };
    for my $prog (sort keys %{ $p->{esperado} }) {
      $n++;
      die "perfil $p->{id}: programa desconhecido $prog\n" unless exists $r{$prog};
      my ($esp, $got) = ($p->{esperado}{$prog}, $r{$prog});
      next if $esp eq $got;
      my $x = "$p->{id}/$prog: esperado $esp, deu $got";
      $got eq 'atende' ? push(@graves, $x) : push(@erros, $x);
    }
  }
  return { versao => $k->{versao}, casos => $n // 0, graves => \@graves, erros => \@erros };
}

1;
