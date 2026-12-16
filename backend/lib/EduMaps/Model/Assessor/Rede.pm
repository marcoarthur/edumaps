package EduMaps::Model::Assessor::Rede;
use Mojo::Base -strict, -signatures;
use utf8;
use Text::CSV;
use Mojo::JSON ();
use EduMaps::Model::Assessor;
use EduMaps::Model::Assessor::Versao;

# #859 (épico #854, peça 5; AS-05, AS-06): na visão da rede, os apontes do
# assessor das escolas do vínculo, por escola e por sinal, com o desfecho que a
# escola deu. Sem nota composta. A rede só lê: as regras são as mesmas
# (assessor-vN), rodadas para as escolas do vínculo como no painel da escola,
# e o desfecho é da escola.

our $AVISO = 'Apontes das regras %s sobre os dados de cada escola. A rede só lê: o desfecho e o motivo são da escola.';
our @ESTADOS = qw(virou_acao virou_necessidade dispensado sem_resposta nao_vista sem_conta resolvido);
our %ROTULO_ESTADO = (
  virou_acao        => 'virou ação',
  virou_necessidade => 'virou necessidade',
  dispensado        => 'dispensado',
  sem_resposta      => 'sem resposta',
  nao_vista         => 'a escola ainda não viu',
  sem_conta         => 'a escola não tem conta confirmada',   # #898
  resolvido         => 'resolvido (o sinal deixou de valer)',
);
our %ROTULO_SINAL = (
  saldo_parado          => 'Saldo do PDDE sem gasto registrado',
  pdde_sem_registro     => 'PDDE sem gasto registrado no plano',
  necessidade_sem_fonte => 'Necessidades essenciais sem fonte',
  prestacao_chegando    => 'Prestação de contas chegando',
  pendencia_fnde        => 'Pendência no FNDE',
  natureza_excede       => 'Custeio ou capital acima do recebido',
  programa_elegivel     => 'Programas do PDDE a que pode aderir',
  inclusao_sem_recurso  => 'Educação especial sem o recurso no Censo',
  adesao_aberta         => 'Adesão aberta a programa do PDDE',
  oficina_proec         => 'A oficina do Projeto de Formação',
);

# #898 (PL-02): "a escola ainda não viu" só quando ela tem quem veja; sem
# conta confirmada pela rede, ninguém da escola vê o aponte.
sub _estado ($r, $com_conta = undef) {
  return $r->{desfecho} if $r->{desfecho};
  return 'resolvido' if $r->{situacao} eq 'encerrado';
  return 'sem_resposta' if $r->{visto_em};
  return $com_conta && !$com_conta->{ $r->{cod_inep} } ? 'sem_conta' : 'nao_vista';
}

# As escolas com conta de gestor confirmada pela rede (e com senha).
sub _com_conta ($class, $dbh, $ineps) {
  return {} unless @$ineps;
  my $r = $dbh->selectcol_arrayref(<<~'SQL', undef, [ map { 0 + $_ } @$ineps ]);
    SELECT DISTINCT g.cod_inep FROM clean.gestores g
      JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = g.id AND gc.situacao = 'confirmada'
     WHERE g.access_role = 'gestor' AND g.senha_hash IS NOT NULL AND g.cod_inep = ANY(?)
    SQL
  return { map { ($_ => 1) } @$r };
}

# #899 (PL-03): de quando é a leitura gravada. A leitura pede atualização
# quando há escola sem leitura, com outra versão das regras ou lida há mais
# de um dia.
sub leitura ($class, $dbh, $ineps, %o) {
  my $V = $EduMaps::Model::Assessor::Versao::VERSAO;
  my $velha = $o{velha} // 86_400;
  my $r = @$ineps ? $dbh->selectrow_hashref(<<~'SQL', undef, $V, $velha, [ map { 0 + $_ } @$ineps ]) : {};
    SELECT count(*) AS lidas,
           count(*) FILTER (WHERE versao <> $1 OR lido_em < now() - make_interval(secs => $2)) AS velhas,
           to_char(min(lido_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI') AS mais_antiga,
           to_char(max(lido_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD"T"HH24:MI') AS mais_recente
      FROM clean.assessor_leituras WHERE cod_inep = ANY($3)
    SQL
  my $sem = scalar(@$ineps) - ($r->{lidas} // 0);
  return {
    escolas_sem_leitura => $sem,
    escolas_desatualizadas => 0 + ($r->{velhas} // 0),
    mais_antiga => $r->{mais_antiga}, mais_recente => $r->{mais_recente},
    pede_atualizacao => ($sem || $r->{velhas}) ? Mojo::JSON::true : Mojo::JSON::false,
  };
}

# $escolas: rede_escolas ([{ cod_inep, nome, ... }]); $vinculos: rede_vinculos_ativos.
# $o: hoje (AAAA-MM-DD), saldo_parado_dias, atualizar (padrão 1; a visão da
# rede passa 0 e lê os apontes gravados, #899).
sub resumo ($class, $dbh, $escolas, $vinculos, %o) {
  my @t = localtime;
  my $hoje = $o{hoje} // sprintf('%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3]);
  my $ano = 0 + substr($hoje, 0, 4);
  my %esc = map { ($_->{cod_inep} => $_) } @$escolas;
  if ($o{atualizar} // 1) {
    for my $i (sort keys %esc) {
      eval { EduMaps::Model::Assessor->atualizar($dbh, $i, hoje => $hoje,
        (defined $o{saldo_parado_dias} ? (saldo_parado_dias => $o{saldo_parado_dias}) : ())); 1 };
    }
  }
  my $rows = !%esc ? [] : $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { 0 + $_ } keys %esc ], "$ano-01-01");
    SELECT a.id, a.cod_inep, a.sinal, a.frase, a.prazo::text AS prazo, a.situacao, a.desfecho, a.motivo, a.versao,
           (a.dados->>'uex')::int AS uex, (a.dados->>'eex')::int AS eex,
           a.visto_em IS NOT NULL AS visto_em, a.acao_id,
           to_char(a.criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS desde,
           to_char(coalesce(a.desfecho_em, a.encerrado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS desfecho_em,
           pa.plano_id
      FROM clean.assessor_apontes a
      LEFT JOIN clean.planos_acoes ac ON ac.id = a.acao_id
      LEFT JOIN clean.planos_objetivos pa ON pa.id = ac.objetivo_id
     WHERE a.cod_inep = ANY(?) AND (a.situacao = 'aberto' OR a.desfecho IS NOT NULL OR a.encerrado_em >= ?::date)
     ORDER BY a.cod_inep, a.prazo NULLS LAST, a.id
    SQL
  my $com_conta = $class->_com_conta($dbh, [ keys %esc ]);
  my (%linha, @apontes, %tot, %sinal);
  for my $r (@$rows) {
    my $e = $esc{ $r->{cod_inep} };
    my $est = _estado($r, $com_conta);
    my $l = $linha{"$r->{cod_inep}\t$r->{sinal}"} //= {
      cod_inep => 0 + $r->{cod_inep}, escola => $e->{nome}, sinal => $r->{sinal}, rotulo => $ROTULO_SINAL{ $r->{sinal} } // $r->{sinal},
      apontes => 0, (map { ($_ => 0) } @ESTADOS),
    };
    $l->{apontes}++;
    $l->{$est}++;
    $tot{apontes}++;
    $tot{$est}++;
    # #895 (AE-04): o resumo por sinal (escolas distintas) e, na pendência no
    # FNDE ainda aberta, de quem ela é
    my $ps = $sinal{ $r->{sinal} } //= { sinal => $r->{sinal}, rotulo => $l->{rotulo}, escolas => {}, apontes => 0, pendentes => {},
                                         (map { ($_ => 0) } @ESTADOS) };
    $ps->{escolas}{ $r->{cod_inep} } = 1;
    $ps->{apontes}++;
    $ps->{$est}++;
    $ps->{pendentes}{ $r->{cod_inep} } = 1 if $est eq 'sem_resposta' || $est eq 'nao_vista' || $est eq 'sem_conta';
    my $resp;
    if ($r->{sinal} eq 'pendencia_fnde') {
      $resp = $r->{uex} && $r->{eex} ? 'ambas' : $r->{eex} ? 'rede' : $r->{uex} ? 'escola' : undef;
      $ps->{responsavel}{$resp}{ $r->{cod_inep} } = 1 if $resp && $r->{situacao} eq 'aberto';
    }
    push @apontes, {
      id => 0 + $r->{id}, cod_inep => 0 + $r->{cod_inep}, escola => $e->{nome}, sinal => $r->{sinal},
      rotulo => $l->{rotulo}, frase => $r->{frase}, prazo => $r->{prazo}, estado => $est,
      motivo => $est eq 'dispensado' ? $r->{motivo} : undef, desde => $r->{desde}, desfecho_em => $r->{desfecho_em},
      versao => $r->{versao}, ($r->{plano_id} ? (plano_id => 0 + $r->{plano_id}) : ()), ($resp ? (responsavel => $resp) : ()),
    };
  }
  my @por_sinal = map {
    my $x = $_;
    my %o = (sinal => $x->{sinal}, rotulo => $x->{rotulo}, escolas => scalar(keys %{ $x->{escolas} }), apontes => $x->{apontes},
             escolas_pendentes => scalar(keys %{ $x->{pendentes} }), map { ($_ => $x->{$_}) } @ESTADOS);
    if ($x->{sinal} eq 'pendencia_fnde') {
      my %n = map { ($_ => scalar(keys %{ ($x->{responsavel} // {})->{$_} // {} })) } qw(escola rede ambas);
      $o{responsavel} = \%n;
      $o{frase} = _frase_pendencia(\%n);
    }
    \%o;
  } sort { $b->{apontes} <=> $a->{apontes} || $a->{rotulo} cmp $b->{rotulo} } values %sinal;
  my @linhas = sort { $a->{escola} cmp $b->{escola} || $a->{rotulo} cmp $b->{rotulo} } values %linha;
  $_->{pendente} = ($_->{sem_resposta} + $_->{nao_vista} + $_->{sem_conta}) ? Mojo::JSON::true : Mojo::JSON::false for @linhas;
  return {
    ano => $ano,
    aviso => sprintf($AVISO, $EduMaps::Model::Assessor::Versao::VERSAO),
    versao => $EduMaps::Model::Assessor::Versao::VERSAO,
    n_escolas => scalar(keys %esc),
    n_escolas_sem_conta => scalar(grep { !$com_conta->{$_} } keys %esc),
    leitura => $class->leitura($dbh, [ keys %esc ]),
    sem_prazo => $class->_sem_prazo($dbh, $vinculos, $ano),
    totais => { apontes => $tot{apontes} // 0, map { ($_ => $tot{$_} // 0) } @ESTADOS },
    por_sinal => \@por_sinal,
    linhas => \@linhas,
    apontes => \@apontes,
  };
}

our %ROTULO_RESPONSAVEL = (escola => 'da escola (UEx)', rede => 'da rede (EEx/EM)', ambas => 'da escola e da rede');

# #895: "N escolas com pendência no FNDE aberta: X da escola (UEx), Y da rede (EEx/EM)."
sub _frase_pendencia ($n) {
  my $tot = $n->{escola} + $n->{rede} + $n->{ambas};
  return undef unless $tot;
  my @p = map { sprintf '%d %s', $n->{$_}, $ROTULO_RESPONSAVEL{$_} } grep { $n->{$_} } qw(escola rede ambas);
  return sprintf('%d %s com pendência no FNDE em aberto: %s.', $tot, $tot == 1 ? 'escola' : 'escolas', join(', ', @p));
}

# AS-05: os vínculos sem o prazo da prestação de contas do exercício. Sem ele,
# o aviso às escolas usa o fim do exercício.
sub _sem_prazo ($class, $dbh, $vinculos, $ano) {
  my @out;
  for my $v (@$vinculos) {
    my ($tem) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $v->{tp_dependencia}, 0 + $v->{co_municipio}, $ano);
      SELECT 1 FROM clean.rede_pdde_prazos WHERE tp_dependencia = ? AND co_municipio = ? AND ano = ? AND prazo_prestacao IS NOT NULL
      SQL
    push @out, { tp_dependencia => 0 + $v->{tp_dependencia}, co_municipio => 0 + $v->{co_municipio},
                 municipio => $v->{municipio}, dependencia => $v->{dependencia} } unless $tem;
  }
  return \@out;
}

sub _data_hora ($iso) { ($iso // '') =~ /^(\d{4})-(\d{2})-(\d{2})T(\d{2}:\d{2})/ ? "$3/$2/$1 $4" : '—' }

sub csv ($class, $r) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $out = '';
  my $add = sub (@c) { $csv->combine(@c); $out .= $csv->string };
  $add->("Apontes do assessor nas escolas da rede — $r->{ano}");
  $add->($r->{aviso});
  if (my $l = $r->{leitura}) {   # #899
    $add->(sprintf 'Leitura do assessor: de %s a %s; %d escola(s) sem leitura.', map({ _data_hora($_) } $l->{mais_antiga}, $l->{mais_recente}),
           $l->{escolas_sem_leitura});
  }
  # #895: o resumo por sinal, como na tela
  $add->('Sinal', 'Escolas', 'Apontes', 'Escolas sem resposta ou que não viram', 'Resumo');
  $add->($_->{rotulo}, $_->{escolas}, $_->{apontes}, $_->{escolas_pendentes}, $_->{frase} // '') for @{ $r->{por_sinal} // [] };
  $add->('Escola', 'INEP', 'Sinal', 'Aponte', 'Prazo', 'Desfecho', 'Motivo da escola', 'Desde', 'Desfecho em', 'Versão das regras', 'De quem é a pendência');
  for my $a (@{ $r->{apontes} }) {
    $add->($a->{escola}, $a->{cod_inep}, $a->{rotulo}, $a->{frase}, $a->{prazo} // '', $ROTULO_ESTADO{ $a->{estado} },
           $a->{motivo} // '', $a->{desde}, $a->{desfecho_em} // '', $a->{versao},
           $a->{responsavel} ? $ROTULO_RESPONSAVEL{ $a->{responsavel} } : '');
  }
  return $out;
}

1;
