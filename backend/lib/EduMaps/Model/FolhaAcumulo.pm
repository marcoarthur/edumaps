package EduMaps::Model::FolhaAcumulo;
use utf8;
use Mojo::Base -base, -signatures;
use EduMaps::Porte;

# #1117 (rodada BP, BP-02): o indício de acúmulo na folha do SIOPE, por rede
# municipal. Duas leituras:
#  * uf: em público, só as contagens de cada rede da UF (decisão D-BP-1,
#    2026-12-30): quantos profissionais têm a carga somada acima de 60 h e
#    quantos estão na folha de outro município;
#  * rede: para a conta da própria rede, os nomes dessas pessoas.
# A pessoa é o CPF mascarado mais o nome, contada uma vez por município,
# escola, categoria e carga (o SIOPE repete a pessoa em linhas por fonte).
# Calculado aos pedaços pela analytics.refresh_folha_acumulo().

our $METODO = 'acumulo-v1';
# #1149 (rodada FM): o histórico do método, para o cartão de /fontes.
our @HISTORICO = (
  { versao => 'acumulo-v1', data => '2026-12-30', mudou => 'O indício de acúmulo por rede: a carga somada acima de 60 horas semanais e a presença na folha de outro município, no mês de referência, com a pessoa contada uma vez por escola, função e carga (#1117).' },
);
our $LIMITE_HORAS = 60;
our $AVISO = 'É indício, não irregularidade. A pessoa é o CPF mascarado mais o nome, '
  . 'e duas pessoas diferentes podem coincidir. A Constituição permite dois cargos de professor, '
  . 'ou um de professor e outro técnico ou científico, com horários compatíveis (art. 37, XVI). '
  . 'A carga horária é a que o município declarou ao SIOPE.';
our $COMO = 'A pessoa conta uma vez por município, escola, função e carga: o SIOPE repete a mesma pessoa '
  . 'na mesma escola em linhas por fonte de recurso, e somar as linhas inventaria acúmulos. '
  . 'A carga é somada em todos os municípios da base, no mesmo mês. O mês de cada rede é o mais recente com a maior parte da folha em escola, fora janeiro (nas férias, os temporários ainda não foram contratados), o mesmo da equipe das escolas. '
  . 'Uma pessoa que está em duas redes conta nas duas.';

my %MES = (1 => 'janeiro', 2 => 'fevereiro', 3 => 'março', 4 => 'abril', 5 => 'maio', 6 => 'junho',
           7 => 'julho', 8 => 'agosto', 9 => 'setembro', 10 => 'outubro', 11 => 'novembro', 12 => 'dezembro');
sub nome_mes ($class, $m) { defined $m ? $MES{$m} : undef }

sub _pct ($n, $d) { $d ? 0 + sprintf('%.2f', 100 * $n / $d) : undef }

# Os anos com o cálculo para as redes dadas, do mais recente ao mais antigo,
# e o padrão: o ano com mais redes (no empate, o mais recente). Um ano novo
# com poucas redes carregadas não vira a comparação da UF.
sub anos ($class, $dbh, $cod6s) {
  # #1120: o padrão é o ano com mais redes de mês completo (analytics.folha_mes_ref),
  # o mais recente no empate; um ano só de meses parciais não vira o padrão
  my $r = $dbh->selectall_arrayref(<<~'SQL', undef, $cod6s);
    SELECT a.ano, count(DISTINCT a.cod6) FILTER (WHERE m.completo), count(DISTINCT a.cod6)
      FROM analytics.folha_acumulo_rede a
      LEFT JOIN analytics.folha_mes_ref m ON m.cod6 = a.cod6 AND m.ano = a.ano
     WHERE a.cod6 = ANY(?) GROUP BY 1 ORDER BY 1 DESC
    SQL
  my ($padrao) = map { $_->[0] } sort { $b->[1] <=> $a->[1] || $b->[2] <=> $a->[2] || $b->[0] <=> $a->[0] } @$r;
  return wantarray ? ([ map { 0 + $_->[0] } @$r ], defined $padrao ? 0 + $padrao : undef) : [ map { 0 + $_->[0] } @$r ];
}

# As contagens de cada rede no mês de referência do ano (#1120: o da
# analytics.folha_mes_ref, a mesma regra da equipe; sem ele, o último mês).
sub contagens ($class, $dbh, $cod6s, $ano) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ano, $cod6s, $ano);
    WITH r AS (
      SELECT cod6, mes, sum(pessoas)::int AS pessoas, sum(acima_60)::int AS acima_60,
             sum(acima_80)::int AS acima_80, sum(outro_municipio)::int AS outro_municipio,
             sum(algum)::int AS algum
        FROM analytics.folha_acumulo_rede
       WHERE ano = ? AND cod6 = ANY(?)
       GROUP BY 1, 2
    )
    SELECT DISTINCT ON (r.cod6) r.* FROM r
      LEFT JOIN analytics.folha_mes_ref m ON m.cod6 = r.cod6 AND m.ano = ?
     ORDER BY r.cod6, (r.mes = m.mes) DESC NULLS LAST, r.mes DESC
    SQL
  return { map { ($_->{cod6} => $_) } @$rows };
}

# Em público: as redes municipais da UF (com o filtro de porte), na ordem da
# parte com indício.
sub uf ($class, $dbh, $uf, %o) {
  require EduMaps::Model::Redes;
  my (undef, $redes) = EduMaps::Model::Redes->redes_municipais_uf($dbh, $uf);
  my @redes = grep { !defined $o{porte} || ($_->{porte} // '') eq $o{porte} } @$redes;
  my %rede = map { (substr($_->{codigo_ibge}, 0, 6) => $_) } @redes;
  my ($anos, $padrao) = $class->anos($dbh, [ keys %rede ]);
  my $ano = defined $o{ano} && grep({ $_ == $o{ano} } @$anos) ? 0 + $o{ano} : $padrao;
  my $c = defined $ano ? $class->contagens($dbh, [ keys %rede ], $ano) : {};
  my @linhas;
  for my $cod6 (keys %$c) {
    my ($x, $r) = ($c->{$cod6}, $rede{$cod6});
    push @linhas, {
      codigo_ibge => $r->{codigo_ibge}, municipio => $r->{municipio}, porte => $r->{porte},
      mes => 0 + $x->{mes}, pessoas => $x->{pessoas},
      acima_60 => $x->{acima_60}, acima_80 => $x->{acima_80},
      outro_municipio => $x->{outro_municipio}, algum => $x->{algum},
      pct_algum => _pct($x->{algum}, $x->{pessoas}),
    };
  }
  @linhas = sort { ($b->{pct_algum} // 0) <=> ($a->{pct_algum} // 0) || $b->{algum} <=> $a->{algum}
                   || $a->{municipio} cmp $b->{municipio} } @linhas;
  my %t = (pessoas => 0, acima_60 => 0, outro_municipio => 0, algum => 0);
  for my $l (@linhas) { $t{$_} += $l->{$_} for keys %t }
  return {
    uf => $uf, porte => $o{porte}, ano => $ano, anos => $anos,
    redes => \@linhas,
    redes_uf => scalar @redes,
    redes_sem_indicio => scalar(grep { !$_->{algum} } @linhas),
    totais => \%t,
    limite_horas => $LIMITE_HORAS,
    metodo => $METODO, aviso => $AVISO, como => $COMO,
  };
}

# Para a conta da rede: as pessoas com indício nas redes municipais do
# vínculo, com os outros municípios pelo nome. A rede estadual não tem a
# folha no SIOPE.
sub rede ($class, $dbh, $vinculos, %o) {
  my @mun = grep { 0 + $_->{tp_dependencia} == 3 } @$vinculos;
  my $estadual = scalar grep { 0 + $_->{tp_dependencia} == 2 } @$vinculos;
  my @cod6 = map { substr($_->{co_municipio}, 0, 6) } @mun;
  my ($anos, $padrao) = @cod6 ? $class->anos($dbh, \@cod6) : ([], undef);
  my $ano = defined $o{ano} && grep({ $_ == $o{ano} } @$anos) ? 0 + $o{ano} : $padrao;
  my $c = defined $ano ? $class->contagens($dbh, \@cod6, $ano) : {};
  my %nome = map { ($_->[0] => $_->[1]) } @{ $dbh->selectall_arrayref(
    q{SELECT left(codigo_ibge::text, 6), nome_municipio || ' (' || sigla_uf || ')' FROM clean.malha_municipio}) };
  my $nome_de = sub ($cod6) {   # fora da malha: o nome do Censo; senão, o código
    $nome{$cod6} //= $dbh->selectrow_array(q{SELECT no_municipio || ' (' || sg_uf || ')' FROM clean.censo_escolas
      WHERE left(co_municipio::text, 6) = ? ORDER BY nu_ano_censo DESC LIMIT 1}, undef, $cod6) // $cod6;
  };
  my @redes;
  for my $v (@mun) {
    my $cod6 = substr($v->{co_municipio}, 0, 6);
    my $x = $c->{$cod6};
    my $pessoas = $x ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ano, $x->{mes}, $cod6) : [];
      SELECT nome_profissional AS nome, carga_rede, carga_total, escolas_rede, municipios,
             outros_cod6, acima_60, outro_municipio
        FROM clean.folha_acumulo_pessoa
       WHERE ano = ? AND mes = ? AND cod6 = ?
       ORDER BY carga_total DESC NULLS LAST, nome_profissional
      SQL
    for my $p (@$pessoas) {
      $p->{outros} = [ map { $nome_de->($_) } @{ delete $p->{outros_cod6} // [] } ];
      $p->{$_} = $p->{$_} ? \1 : \0 for qw(acima_60 outro_municipio);
    }
    push @redes, {
      co_municipio => 0 + $v->{co_municipio}, municipio => $nome{$cod6} // ($v->{no_municipio} ? "$v->{no_municipio} ($v->{sg_uf})" : $nome_de->($cod6)),
      mes => ($x ? 0 + $x->{mes} : undef),
      pessoas_folha => ($x ? $x->{pessoas} : undef),
      acima_60 => ($x ? $x->{acima_60} : undef), acima_80 => ($x ? $x->{acima_80} : undef),
      outro_municipio => ($x ? $x->{outro_municipio} : undef), algum => ($x ? $x->{algum} : undef),
      pessoas => $pessoas,
    };
  }
  return {
    ano => $ano, anos => $anos, redes => \@redes,
    estadual_sem_folha => ($estadual ? \1 : \0),
    limite_horas => $LIMITE_HORAS,
    metodo => $METODO, aviso => $AVISO, como => $COMO,
  };
}

1;
