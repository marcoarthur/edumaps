package EduMaps::Model::ExecucaoEducacao;
use Mojo::Base -strict, -signatures;
use utf8;
use Text::CSV;

# #720 (épico #712): a execução orçamentária da educação por subfunção, do
# município ou do estado (clean.siconfi_execucao_educacao, job SICONFI no
# modo `execucao`).
#
# Método `execucao-v1` (D6):
#   * execução BAIXA: exercício fechado (6º bimestre) e o pago (DCA) abaixo
#     do limite da dotação atualizada (70% por padrão, config
#     dinheiro.execucao.limite_pago). Sem o DCA, o pago é "sem fonte" e não
#     há alerta de execução baixa;
#   * execução NULA: exercício fechado, dotação atualizada > 0 e nenhum
#     empenho;
#   * ano em curso: "até o Nº bimestre", sem alerta.
# É a execução DECLARADA ao Tesouro, não a auditoria.

our $METODO      = 'execucao-v1';
# #771 (DR-02): o histórico publicado em /fontes; a primeira linha é a atual.
our @HISTORICO = (
  { versao => 'execucao-v1', data => '2026-12-02', mudou => 'Os alertas da execução declarada: execução baixa (exercício fechado, pago do DCA abaixo de 70% da dotação atualizada; limite configurável) e execução nula (dotação sem empenho); o ano em curso aparece até o último bimestre, sem alerta (#720). Desde #746, cada subfunção mostra o peso na dotação da Educação e o valor não pago, sem mudar a regra dos alertas.' },
);
our $LIMITE_PAGO = 70;    # % da dotação atualizada; a config sobrepõe
our $AVISO = 'É a execução declarada pelo ente ao Tesouro Nacional (SICONFI), não a auditoria; vale o julgamento do tribunal de contas.';

my %UF = (
  11 => 'RO', 12 => 'AC', 13 => 'AM', 14 => 'RR', 15 => 'PA', 16 => 'AP', 17 => 'TO', 21 => 'MA', 22 => 'PI',
  23 => 'CE', 24 => 'RN', 25 => 'PB', 26 => 'PE', 27 => 'AL', 28 => 'SE', 29 => 'BA', 31 => 'MG', 32 => 'ES',
  33 => 'RJ', 35 => 'SP', 41 => 'PR', 42 => 'SC', 43 => 'RS', 50 => 'MS', 51 => 'MT', 52 => 'GO', 53 => 'DF',
);

# A ordem da tabela: as de ensino, depois as de apoio e as demais.
my %ORDEM = (361 => 1, 362 => 2, 363 => 3, 364 => 4, 365 => 5, 366 => 6, 367 => 7, 368 => 8, 306 => 9, 128 => 10, 122 => 11, 999 => 12);

my @VALORES = qw(dotacao_inicial dotacao_atualizada empenhado liquidado pago rp_nao_processados);

# O ente de cada vínculo da rede: o município na municipal, a UF na estadual.
sub entes_dos_vinculos ($class, $vinculos) {
  my (%visto, @out);
  for my $v (@$vinculos) {
    my $estadual = ($v->{tp_dependencia} // 0) == 2;
    my $ente = $estadual ? substr($v->{co_municipio}, 0, 2) : sprintf('%07d', $v->{co_municipio});
    next if $visto{$ente}++;
    push @out, { ente => $ente, esfera => ($estadual ? 'E' : 'M'),
                 nome => ($estadual ? 'Estado (' . ($UF{$ente} // $ente) . ')' : $v->{municipio}) };
  }
  return \@out;
}

# Os exercícios com dado do ente, do mais recente ao mais antigo, com o
# último bimestre de cada um.
sub anos ($class, $dbh, $ente) {
  return $dbh->selectall_arrayref(
    'SELECT exercicio, max(bimestre) AS bimestre FROM clean.siconfi_execucao_educacao
      WHERE ente = ? GROUP BY exercicio ORDER BY exercicio DESC', { Slice => {} }, $ente);
}

# O ano padrão: o último exercício fechado; sem nenhum, o mais recente.
sub ano_padrao ($class, $anos) {
  my ($fechado) = grep { $_->{bimestre} == 6 } @$anos;
  return ($fechado // $anos->[0] // {})->{exercicio};
}

sub _pct ($v, $base) {
  return undef unless defined $v && defined $base && $base > 0;
  return 0 + sprintf('%.1f', 100 * $v / $base);
}

# A execução de um ente num exercício (o último bimestre carregado).
# undef quando não há dado: ausência, nunca zero.
sub por_ente ($class, $dbh, $ente, $ano, $limite = $LIMITE_PAGO) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ente, $ano, $ente, $ano);
    SELECT subfuncao, nome, bimestre, simplificado, dt_snapshot::text AS dt_snapshot,
           dotacao_inicial::float8, dotacao_atualizada::float8, empenhado::float8, liquidado::float8,
           pago::float8, rp_nao_processados::float8
      FROM clean.siconfi_execucao_educacao
     WHERE ente = ? AND exercicio = ?
       AND bimestre = (SELECT max(bimestre) FROM clean.siconfi_execucao_educacao WHERE ente = ? AND exercicio = ?)
    SQL
  return undef unless @$rows;
  my $bim = $rows->[0]{bimestre};
  my $fechado = $bim == 6;
  my (@sub, $total, @alertas);
  for my $r (@$rows) {
    my %l = (subfuncao => 0 + $r->{subfuncao}, nome => $r->{nome}, map { $_ => $r->{$_} } @VALORES);
    my $dot = $l{dotacao_atualizada};
    $l{"pct_$_"} = _pct($l{$_}, $dot) for qw(empenhado liquidado pago);
    my $alerta;
    if ($fechado && defined $dot && $dot > 0) {
      if (defined $l{empenhado} && $l{empenhado} == 0) { $alerta = 'nula' }
      elsif (defined $l{pct_pago} && $l{pct_pago} < $limite) { $alerta = 'baixa' }
    }
    $l{alerta} = $alerta;
    if ($l{subfuncao} == 0) { $total = \%l } else { push @sub, \%l }
  }
  @sub = sort { ($ORDEM{ $a->{subfuncao} } // 50) <=> ($ORDEM{ $b->{subfuncao} } // 50) || $a->{subfuncao} <=> $b->{subfuncao} } @sub;
  # #746 (DM-04): o peso de cada subfunção na dotação da Educação, o valor
  # não pago e o pago acima da dotação (o pago vem do DCA, a dotação do RREO)
  my $dot_total = $total ? $total->{dotacao_atualizada} : undef;
  for my $l (grep { $_ } $total, @sub) {
    $l->{peso} = $l->{subfuncao} ? _pct($l->{dotacao_atualizada}, $dot_total) : undef;
    $l->{nao_pago} = (defined $l->{pago} && defined $l->{dotacao_atualizada}) ? 0 + sprintf('%.2f', $l->{dotacao_atualizada} - $l->{pago}) : undef;
    $l->{pago_acima_dotacao} = (defined $l->{pct_pago} && $l->{pct_pago} > 100) ? \1 : \0;
  }
  for my $l (grep { $_ } $total, @sub) {
    next unless $l->{alerta};
    my $peso = defined $l->{peso} ? sprintf('; %s%% da dotação da Educação', _br_pct($l->{peso})) : '';
    push @alertas, { subfuncao => $l->{subfuncao}, nome => $l->{nome}, tipo => $l->{alerta}, peso => $l->{peso},
      nao_pago => ($l->{alerta} eq 'nula' ? $l->{dotacao_atualizada} : $l->{nao_pago}),
      texto => ($l->{alerta} eq 'nula'
        ? 'dotação sem nenhum empenho no exercício'
        : sprintf('pagou %s%% da dotação atualizada (abaixo de %s%%)', _br_pct($l->{pct_pago}), $limite)) . $peso };
  }
  # #746: o alerta de mais dinheiro não pago primeiro
  @alertas = sort { ($b->{nao_pago} // 0) <=> ($a->{nao_pago} // 0) } @alertas;
  return {
    exercicio => 0 + $ano, bimestre => 0 + $bim, fechado => ($fechado ? \1 : \0),
    simplificado => ($rows->[0]{simplificado} ? \1 : \0), dt_snapshot => $rows->[0]{dt_snapshot},
    tem_pago => ((grep { defined $_->{pago} } @$rows) ? \1 : \0),
    total => $total, subfuncoes => \@sub, alertas => \@alertas,
    metodo => $METODO, limite_pago => 0 + $limite, aviso => $AVISO,
  };
}

sub _br_pct ($v) { (my $s = sprintf('%.1f', $v)) =~ tr/./,/; $s }

# A execução de cada ente da rede. $ano opcional: o pedido, se o ente o
# tiver; senão o padrão do ente.
sub da_rede ($class, $dbh, $vinculos, $ano = undef, $limite = $LIMITE_PAGO) {
  my @out;
  for my $e (@{ $class->entes_dos_vinculos($vinculos) }) {
    my $anos = $class->anos($dbh, $e->{ente});
    my ($pedido) = defined $ano ? grep { $_->{exercicio} == $ano } @$anos : ();
    my $a = $pedido ? $ano : $class->ano_padrao($anos);
    push @out, { %$e,
      anos => [ map { { exercicio => 0 + $_->{exercicio}, bimestre => 0 + $_->{bimestre} } } @$anos ],
      execucao => (defined $a ? $class->por_ente($dbh, $e->{ente}, $a, $limite) : undef),
      minimos => $class->minimos_do_ano($dbh, $e->{ente}, $a) };
  }
  return \@out;
}

# #721: os mínimos do mesmo exercício da execução, se carregados; senão o
# padrão dos mínimos (o último fechado).
sub minimos_do_ano ($class, $dbh, $ente, $ano) {
  require EduMaps::Model::MinimosEducacao;
  my $M = 'EduMaps::Model::MinimosEducacao';
  my $anos = $M->anos($dbh, $ente);
  my ($tem) = defined $ano ? grep { $_->{exercicio} == $ano } @$anos : ();
  return $M->por_ente($dbh, $ente, $tem ? $ano : undef);
}

sub n_alertas ($class, $da_rede) {
  my $n = 0;
  $n += scalar @{ $_->{execucao}{alertas} } for grep { $_->{execucao} } @$da_rede;
  return $n;
}

my %TIPO = (nula => 'execução nula', baixa => 'execução baixa');

sub csv ($class, $da_rede) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $br = sub ($v) { return '' unless defined $v; (my $s = sprintf('%.2f', $v)) =~ tr/./,/; $s };
  my $pc = sub ($v) { defined $v ? _br_pct($v) : '' };
  $csv->combine('Ente', 'Exercício', 'Bimestre', 'Subfunção', 'Código', 'Dotação inicial (R$)', 'Dotação atualizada (R$)',
    'Empenhado (R$)', 'Liquidado (R$)', 'Pago (R$)', 'Restos a pagar não processados (R$)', '% empenhado', '% liquidado',
    '% pago', 'Alerta', 'Método');
  my $out = $csv->string;
  for my $e (@$da_rede) {
    my $x = $e->{execucao} or next;
    for my $l (grep { $_ } $x->{total}, @{ $x->{subfuncoes} }) {
      $csv->combine($e->{nome}, $x->{exercicio}, $x->{bimestre}, ($l->{subfuncao} ? $l->{nome} : 'Educação (total)'),
        $l->{subfuncao}, (map { $br->($l->{$_}) } @VALORES), (map { $pc->($l->{"pct_$_"}) } qw(empenhado liquidado pago)),
        ($l->{alerta} ? $TIPO{ $l->{alerta} } : ''), "$METODO (limite $x->{limite_pago}%)");
      $out .= $csv->string;
    }
  }
  return $out;
}

1;
