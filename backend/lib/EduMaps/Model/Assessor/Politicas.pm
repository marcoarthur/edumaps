package EduMaps::Model::Assessor::Politicas;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON ();
use EduMaps::Model::Elegibilidade;

# #894 (AE-02, épico #854): a que políticas nacionais a rede deveria aderir,
# e quantas escolas isso abre para os programas do PDDE.
#
# Na rodada AE (docs/personas/publicos/avaliacoes/2026-12-15-assessor-entregue.md),
# o "depende" da elegibilidade era quase todo uma decisão da secretaria (a
# adesão da rede a uma política), e chegava a cada escola como um aponte que
# ela não resolve. Aqui a pergunta volta para a rede:
#   * o quadro por política: em quantas escolas da rede a adesão é o critério
#     que falta conferir (sem contar o que a rede já informou), e para que
#     programas;
#   * o quadro por programa: quantas escolas recebem, atendem, dependem só da
#     adesão da rede, dependem de outra coisa ou não atendem (com o que a rede
#     já informou);
#   * a adesão informada pela rede, com a data (clean.rede_politicas_adesao).
# Não há fonte oficial estruturada da adesão: a rede informa, como informa o
# prazo da prestação de contas. Não é promessa de recurso (EL-06).

sub catalogo ($class, $c = undef) {
  $c //= EduMaps::Model::Elegibilidade->ler;
  return [ map { +{ id => $_->{id}, nome => $_->{nome}, norma => $_->{norma} } } @{ $c->{politicas} // [] } ];
}

# Valida a entrada. Devolve (\%dados) ou (undef, 'mensagem'). aderiu: true
# (aderiu), false (não aderiu) ou null (apaga: volta a "não informado").
sub validar ($class, $in, $hoje) {
  return (undef, 'Corpo JSON inválido.') unless ref $in eq 'HASH';
  my %p = map { ($_->{id} => 1) } @{ $class->catalogo };
  return (undef, 'Política desconhecida.') unless $p{ $in->{politica} // '' };
  return (undef, 'Informe a rede (tp_dependencia, co_municipio).')
    unless ($in->{tp_dependencia} // '') =~ /^[123]$/ && ($in->{co_municipio} // '') =~ /^\d{7}$/;
  my $ad = $in->{aderiu};
  $ad = $ad ? 1 : 0 if defined $ad;
  my $data = $in->{data_adesao};
  $data = undef if defined $data && $data eq '';
  if (defined $data) {
    return (undef, 'Data inválida (AAAA-MM-DD).') unless $data =~ /^\d{4}-\d{2}-\d{2}$/;
    return (undef, 'A data da adesão só vale para "aderiu".') unless $ad;
    return (undef, 'A data da adesão não pode ser no futuro.') if $data gt $hoje;
  }
  return ({ tp_dependencia => 0 + $in->{tp_dependencia}, co_municipio => 0 + $in->{co_municipio},
            politica => $in->{politica}, aderiu => $ad, data_adesao => $data });
}

sub informar ($class, $dbh, $gestor_id, $d) {
  if (!defined $d->{aderiu}) {
    $dbh->do('DELETE FROM clean.rede_politicas_adesao WHERE tp_dependencia = ? AND co_municipio = ? AND politica = ?',
      undef, @$d{qw(tp_dependencia co_municipio politica)});
    return;
  }
  $dbh->do(<<~'SQL', undef, @$d{qw(tp_dependencia co_municipio politica)}, $d->{aderiu} ? 1 : 0, $d->{data_adesao}, $gestor_id);
    INSERT INTO clean.rede_politicas_adesao (tp_dependencia, co_municipio, politica, aderiu, data_adesao, informado_por)
    VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT (tp_dependencia, co_municipio, politica) DO UPDATE
       SET aderiu = EXCLUDED.aderiu, data_adesao = EXCLUDED.data_adesao,
           informado_por = EXCLUDED.informado_por, informado_em = now()
    SQL
  return;
}

# A adesão informada de uma rede: { politica => { aderiu, data_adesao, informado_em } }.
sub adesoes ($class, $dbh, $dep, $mun) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $dep, 0 + $mun);
    SELECT politica, aderiu, data_adesao::text AS data_adesao,
           to_char(informado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS informado_em
      FROM clean.rede_politicas_adesao WHERE tp_dependencia = ? AND co_municipio = ?
    SQL
  return { map { ($_->{politica} => { aderiu => $_->{aderiu} ? Mojo::JSON::true : Mojo::JSON::false,
                                     data_adesao => $_->{data_adesao}, informado_em => $_->{informado_em} }) } @$rows };
}

# Os quadros de uma rede, sobre os dados de elegibilidade de cada escola
# (EduMaps::Model::Elegibilidade->dados). Função pura sobre os dados, para
# os testes: $escolas = [ { cod_inep, nome, dados } ].
sub quadros ($class, $c, $escolas) {
  my (%prog, %pol);
  my @ordem_prog = map { $_->{id} } @{ $c->{programas} };
  my %nome_prog = map { ($_->{id} => $_->{nome}) } @{ $c->{programas} };
  $prog{$_} = { id => $_, nome => $nome_prog{$_}, recebe => 0, atende => 0, depende_rede => 0, depende => 0, nao_atende => 0 }
    for @ordem_prog;
  for my $e (@$escolas) {
    my $d = $e->{dados} or next;
    # o quadro por programa: com o que a rede já informou
    for my $r (@{ EduMaps::Model::Elegibilidade->avaliar($c, $d) }) {
      my $q = $prog{ $r->{id} };
      if    ($r->{recebe})                    { $q->{recebe}++ }
      elsif ($r->{estado} eq 'atende')        { $q->{atende}++ }
      elsif ($r->{estado} eq 'nao_atende')    { $q->{nao_atende}++ }
      elsif ($r->{so_rede})                   { $q->{depende_rede}++ }
      else                                    { $q->{depende}++ }
    }
    # o quadro por política: sem a adesão informada (a pergunta é se a
    # adesão é o critério que falta conferir naquela escola)
    my $sem = { %$d, politicas => {} };
    for my $r (@{ EduMaps::Model::Elegibilidade->avaliar($c, $sem) }) {
      next if $r->{recebe} || $r->{estado} ne 'depende';
      for my $p (@{ $r->{politicas_pendentes} // [] }) {
        $pol{ $p->{id} }{escolas}{ $e->{cod_inep} } = 1;
        $pol{ $p->{id} }{programas}{ $r->{id} }{ $e->{cod_inep} } = 1;
      }
    }
  }
  my @politicas = map {
    my $x = $pol{ $_->{id} } // {};
    +{ id => $_->{id}, nome => $_->{nome}, norma => $_->{norma}, escolas => scalar(keys %{ $x->{escolas} // {} }),
       programas => [ map { +{ id => $_, nome => $nome_prog{$_}, escolas => scalar(keys %{ $x->{programas}{$_} }) } }
                      grep { $x->{programas}{$_} } @ordem_prog ] }
  } @{ $class->catalogo($c) };
  # as de mais escolas primeiro; a ordem do arquivo desempata
  my $i = 0;
  my %pos = map { ($_->{id} => $i++) } @politicas;
  @politicas = sort { $b->{escolas} <=> $a->{escolas} || $pos{ $a->{id} } <=> $pos{ $b->{id} } } @politicas;
  return { politicas => \@politicas, programas => [ map { $prog{$_} } @ordem_prog ] };
}

# Para a conta de rede: um bloco por vínculo, com os quadros e a adesão
# informada. $vinculos: rede_vinculos_ativos; $escolas: rede_escolas.
sub para_rede ($class, $dbh, $vinculos, $escolas) {
  my $c = EduMaps::Model::Elegibilidade->ler;
  my @redes;
  for my $v (@$vinculos) {
    my @esc = grep { $_->{co_municipio} == $v->{co_municipio} && ($_->{dependencia} // '') eq ($v->{dependencia} // '') } @$escolas;
    my @dados = map { +{ cod_inep => $_->{cod_inep}, nome => $_->{nome},
                          dados => scalar eval { EduMaps::Model::Elegibilidade->dados($dbh, $_->{cod_inep}) } } } @esc;
    my $q = $class->quadros($c, \@dados);
    my $ad = $class->adesoes($dbh, $v->{tp_dependencia}, $v->{co_municipio});
    $_->{adesao} = $ad->{ $_->{id} } for @{ $q->{politicas} };
    push @redes, { tp_dependencia => 0 + $v->{tp_dependencia}, co_municipio => 0 + $v->{co_municipio},
                   municipio => $v->{municipio}, uf => $v->{uf}, dependencia => $v->{dependencia},
                   n_escolas => scalar(@esc), sem_dado => scalar(grep { !$_->{dados} } @dados), %$q };
  }
  return { versao => $c->{versao}, redes => \@redes,
           aviso => 'A adesão é a que a rede informa; não há fonte oficial estruturada. Atender aos critérios não garante o recurso: a prioridade de quem recebe primeiro não é avaliada.' };
}

1;
