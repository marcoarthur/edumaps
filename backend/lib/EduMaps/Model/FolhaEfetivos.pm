package EduMaps::Model::FolhaEfetivos;
use utf8;
use Mojo::Base -base, -signatures;

# #1121 (rodada EQ, EQ-01): os efetivos da folha de cada rede municipal, pela
# estratégia 18.1 do PNE (Lei 13.005/2014, meta 18): ao menos 90% do
# magistério e 50% dos não docentes em cargo efetivo. Por rede, no mês de
# referência (analytics.folha_mes_ref, #1120). Só contagens.
# Referência, não veredito (D-EQ-2): a tela diz "efetivos na folha declarada
# ao SIOPE" e mostra a meta ao lado, sem "cumpre" nem "descumpre".

our $METODO   = 'efetivos-v1';
# #1149 (rodada FM): o histórico do método, para o cartão de /fontes.
our @HISTORICO = (
  { versao => 'efetivos-v1', data => '2026-12-30', mudou => 'A parte do magistério e a dos não docentes com vínculo efetivo na folha de cada rede, no mês de referência, ao lado da estratégia 18.1 do PNE (90% e 50%); a rede de vínculo incerto fica sem a parte (#1121).' },
);
our $META_MAG = 90;
our $META_ND  = 50;
our $AVISO = 'É a folha que o município declarou ao SIOPE, não o quadro de pessoal da rede: cedidos e comissionados '
  . 'contam como não efetivos, e quem é pago por outra fonte não aparece. A meta do PNE serve de referência; a tela não '
  . 'diz se a rede cumpre a lei.';
our $COMO = 'A pessoa é o CPF mascarado mais o nome, contada uma vez na rede, em todas as escolas e no total da '
  . 'Secretaria. Magistério é o tipo que o município declarou ao SIOPE; o resto é não docente. Efetiva é a pessoa com '
  . 'ao menos um vínculo efetivo na função no mês. O mês de cada rede é o mais recente com a maior parte da folha em '
  . 'escola, fora janeiro (nas férias, os temporários ainda não foram contratados). A rede que declarou a maior parte '
  . 'da folha sem vínculo efetivo nem temporário (como "Outros") fica marcada, sem a parte de efetivos, e fora dos totais.';

my %MES = (1 => 'janeiro', 2 => 'fevereiro', 3 => 'março', 4 => 'abril', 5 => 'maio', 6 => 'junho', 7 => 'julho',
  8 => 'agosto', 9 => 'setembro', 10 => 'outubro', 11 => 'novembro', 12 => 'dezembro');

sub _pct ($n, $d) { $d ? 0 + sprintf('%.1f', 100 * $n / $d) : undef }

# A rede que declarou a maior parte da folha sem vínculo ('Outros', cedido,
# comissionado) não tem a parte de efetivos legível: vai marcada e sem a meta.
sub _linha ($x) {
  my $incerto = $x->{pessoas} && 2 * $x->{sem_vinculo} > $x->{pessoas} ? 1 : 0;
  my $pm = $incerto ? undef : _pct($x->{magisterio_efetivos}, $x->{magisterio});
  my $pn = $incerto ? undef : _pct($x->{nao_docentes_efetivos}, $x->{nao_docentes});
  return {
    pessoas => $x->{pessoas}, sem_vinculo => $x->{sem_vinculo}, pct_sem_vinculo => _pct($x->{sem_vinculo}, $x->{pessoas}),
    vinculo_incerto => ($incerto ? \1 : \0),
    mes => 0 + $x->{mes}, mes_nome => $MES{ $x->{mes} },
    magisterio => $x->{magisterio}, magisterio_efetivos => $x->{magisterio_efetivos}, pct_magisterio => $pm,
    nao_docentes => $x->{nao_docentes}, nao_docentes_efetivos => $x->{nao_docentes_efetivos}, pct_nao_docentes => $pn,
    meta_magisterio => (defined $pm ? ($pm >= $META_MAG ? \1 : \0) : undef),
    meta_nao_docentes => (defined $pn ? ($pn >= $META_ND ? \1 : \0) : undef),
  };
}

# Os anos com dado e o padrão: o ano com mais redes de mês completo, o mais
# recente no empate (a mesma regra do indício de acúmulo).
sub anos ($class, $dbh, $cod6s) {
  my $r = $dbh->selectall_arrayref(<<~'SQL', undef, $cod6s);
    SELECT e.ano, count(DISTINCT e.cod6) FILTER (WHERE m.completo), count(DISTINCT e.cod6)
      FROM analytics.folha_efetivos_rede e
      LEFT JOIN analytics.folha_mes_ref m ON m.cod6 = e.cod6 AND m.ano = e.ano
     WHERE e.cod6 = ANY(?) GROUP BY 1 ORDER BY 1 DESC
    SQL
  my ($padrao) = map { $_->[0] } sort { $b->[1] <=> $a->[1] || $b->[2] <=> $a->[2] || $b->[0] <=> $a->[0] } @$r;
  return ([ map { 0 + $_->[0] } @$r ], defined $padrao ? 0 + $padrao : undef);
}

# As contagens de cada rede no mês de referência do ano (ou no último mês).
sub contagens ($class, $dbh, $cod6s, $ano) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ano, $ano, $cod6s);
    SELECT DISTINCT ON (e.cod6) e.*
      FROM analytics.folha_efetivos_rede e
      LEFT JOIN analytics.folha_mes_ref m ON m.cod6 = e.cod6 AND m.ano = ?
     WHERE e.ano = ? AND e.cod6 = ANY(?)
     ORDER BY e.cod6, (e.mes = m.mes) DESC NULLS LAST, e.mes DESC
    SQL
  return { map { ($_->{cod6} => $_) } @$rows };
}

# Uma rede num ano e mês dados (a conta da rede, no mês da equipe).
sub rede_mes ($class, $dbh, $cod6, $ano, $mes) {
  my $x = $dbh->selectrow_hashref('SELECT * FROM analytics.folha_efetivos_rede WHERE ano = ? AND mes = ? AND cod6 = ?',
    undef, $ano, $mes, $cod6);
  return $x ? { %{ _linha($x) }, meta_pct_magisterio => $META_MAG, meta_pct_nao_docentes => $META_ND } : undef;
}

# Em público: as redes municipais da UF (e do porte), com a meta ao lado.
sub uf ($class, $dbh, $uf, %o) {
  require EduMaps::Model::Redes;
  my (undef, $redes) = EduMaps::Model::Redes->redes_municipais_uf($dbh, $uf);
  my @redes = grep { !defined $o{porte} || ($_->{porte} // '') eq $o{porte} } @$redes;
  my %rede = map { (substr($_->{codigo_ibge}, 0, 6) => $_) } @redes;
  my ($anos, $padrao) = $class->anos($dbh, [ keys %rede ]);
  my $ano = defined $o{ano} && grep({ $_ == $o{ano} } @$anos) ? 0 + $o{ano} : $padrao;
  my $c = defined $ano ? $class->contagens($dbh, [ keys %rede ], $ano) : {};
  my @linhas = map {
    my $r = $rede{$_};
    +{ codigo_ibge => $r->{codigo_ibge}, municipio => $r->{municipio}, porte => $r->{porte}, %{ _linha($c->{$_}) } }
  } keys %$c;
  @linhas = sort { ($a->{pct_magisterio} // 101) <=> ($b->{pct_magisterio} // 101) || $a->{municipio} cmp $b->{municipio} } @linhas;
  # os totais da UF sem as redes de vínculo incerto
  my %t = (magisterio => 0, magisterio_efetivos => 0, nao_docentes => 0, nao_docentes_efetivos => 0);
  for my $l (grep { !${ $_->{vinculo_incerto} } } @linhas) { $t{$_} += $l->{$_} for keys %t }
  return {
    uf => $uf, porte => $o{porte}, ano => $ano, anos => $anos,
    redes => \@linhas, redes_uf => scalar @redes,
    redes_vinculo_incerto => scalar(grep { ${ $_->{vinculo_incerto} } } @linhas),
    redes_meta_magisterio => scalar(grep { $_->{meta_magisterio} && ${ $_->{meta_magisterio} } } @linhas),
    redes_meta_nao_docentes => scalar(grep { $_->{meta_nao_docentes} && ${ $_->{meta_nao_docentes} } } @linhas),
    redes_meta_ambas => scalar(grep { $_->{meta_magisterio} && ${ $_->{meta_magisterio} } && $_->{meta_nao_docentes} && ${ $_->{meta_nao_docentes} } } @linhas),
    totais => { %t, pct_magisterio => _pct($t{magisterio_efetivos}, $t{magisterio}),
                pct_nao_docentes => _pct($t{nao_docentes_efetivos}, $t{nao_docentes}) },
    meta_pct_magisterio => $META_MAG, meta_pct_nao_docentes => $META_ND,
    metodo => $METODO, aviso => $AVISO, como => $COMO,
  };
}

1;
