package EduMaps::Model::Mural::Pdde;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Mural;
use EduMaps::Model::PddeEscola;

# #960 (épico #962): o demonstrativo do PDDE no Mural Público, por exercício
# (a origem é o ano). É a versão digital do demonstrativo que a UEx já afixa
# na escola (Res. CD/FNDE 15/2021, art. 6º, IV, "f").
#
#   * o recebido: dado oficial do FNDE (clean.pdde_fnde_repasse), por
#     destinação, com o custeio, o capital, a data do pagamento, o selo e a
#     fonte;
#   * o gasto: o executado das ações do plano de gestão pagas com o PDDE no
#     exercício, autodeclarado pela gestão (com o selo de autodeclarado);
#   * o saldo estimado (recebido menos o gasto declarado) e a nota do gestor.
#
# Só o agregado: nunca a lista de bens, com marca, modelo ou local de guarda
# (as ações do plano não entram uma a uma).

our $SELO_FNDE = 'Dado oficial do FNDE';
our $SELO_GASTO = 'Dado autodeclarado pela gestão da escola';

sub _ano_ok ($ano) { defined $ano && $ano =~ /^\d{4}$/ && $ano >= 2000 && $ano <= 2100 }
sub _r2 ($v) { 0 + sprintf('%.2f', $v // 0) }
sub _data_br ($v) { defined $v && $v =~ /^(\d{4})-(\d{2})-(\d{2})/ ? "$3/$2/$1" : undef }

sub _recebido ($dbh, $inep, $ano) {
  $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, $ano);
    SELECT destinacao, coalesce(pago_custeio, 0)::float8 AS custeio, coalesce(pago_capital, 0)::float8 AS capital,
           pago_total::float8 AS total, data_pagamento::text AS pago_em
      FROM clean.pdde_fnde_repasse
     WHERE codigo_inep = ? AND ano = ? AND pago_total > 0
     ORDER BY data_pagamento NULLS LAST, destinacao
    SQL
}

sub _fonte ($dbh) {
  my $m = $dbh->selectrow_hashref(<<~'SQL');
    SELECT to_char(import_timestamp AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS data_carga, source_url
      FROM clean.import_metadata WHERE table_name = 'clean.pdde_fnde_repasse'
     ORDER BY import_timestamp DESC LIMIT 1
    SQL
  return {
    nome => 'FNDE, PDDE Info: repasses por escola',
    url  => ($m && $m->{source_url}) || 'https://www.fnde.gov.br/pddeinfo/index.php/pddeinfo/escola/consultar',
    ($m && $m->{data_carga} ? (atualizado => _data_br($m->{data_carga})) : ()),
  };
}

sub _gasto ($dbh, $inep, $ano) {
  my $rp = EduMaps::Model::PddeEscola->recebido_planejado($dbh, $inep, $ano);
  my ($f) = grep { $_->{fonte} eq 'pdde' } @{ $rp->{fontes} // [] };
  return undef unless $f && defined $f->{executado};
  return { total => _r2($f->{executado}), n_acoes => 0 + ($f->{n_executadas} // 0) };
}

sub _nota ($dbh, $inep, $ano) {
  ($dbh->selectrow_array('SELECT nota FROM clean.mural_pdde_publico WHERE cod_inep = ? AND ano = ?', undef, $inep, $ano))[0];
}

sub projetar ($dbh, $inep, $ano) {
  return undef unless _ano_ok($ano);
  my $rec = _recebido($dbh, $inep, $ano);
  return undef unless @$rec;
  my ($tc, $tk, $tt) = (0, 0, 0);
  my @dest = map {
    $tc += $_->{custeio}; $tk += $_->{capital}; $tt += $_->{total};
    { destinacao => $_->{destinacao}, custeio => _r2($_->{custeio}), capital => _r2($_->{capital}),
      total => _r2($_->{total}), (defined $_->{pago_em} ? (pago_em => _data_br($_->{pago_em})) : ()) };
  } @$rec;
  my $gasto = _gasto($dbh, $inep, $ano);
  my $nota  = _nota($dbh, $inep, $ano);
  return {
    titulo    => "PDDE $ano: o recebido e o gasto",
    exercicio => 0 + $ano,
    recebido  => { total => _r2($tt), custeio => _r2($tc), capital => _r2($tk), por_destinacao => \@dest,
                   selo => $SELO_FNDE, fonte => _fonte($dbh) },
    ($gasto ? (gasto => { %$gasto, selo => $SELO_GASTO,
                          base => 'O executado das ações do plano de gestão pagas com o PDDE no exercício.' },
               saldo => _r2($tt - $gasto->{total})) : ()),
    (defined $nota ? (nota => $nota) : ()),
  };
}

# Sem o gasto registrado no plano, não vai ao ar (decisão do developer, 17/12):
# o recebido sozinho daria a impressão de que a escola não gastou.
sub publicavel ($dbh, $inep, $ano, $proj) {
  return 'Não há repasse do PDDE pago pelo FNDE neste exercício.' unless $proj && $proj->{recebido};
  return "Registre no plano de gestão o executado das ações pagas com o PDDE em $ano: o demonstrativo mostra o recebido e o gasto."
    unless $proj->{gasto};
  return undef;
}

sub _total ($dbh, $inep) {
  my ($n) = $dbh->selectrow_array(
    q{SELECT count(DISTINCT ano) FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND pago_total > 0}, undef, $inep);
  return $n;
}

sub campos_ler ($dbh, $inep, $ano) {
  return {} unless _ano_ok($ano);
  return { nota => scalar _nota($dbh, $inep, $ano) };
}

sub campos_salvar ($dbh, $inep, $ano, $d) {
  return 'Exercício inválido.' unless _ano_ok($ano);
  my $n = $d->{nota};
  $n = undef if ref $n;
  if (defined $n) { $n =~ s/^\s+|\s+$//g; $n = undef unless length $n }
  return 'A nota tem de 10 a 500 caracteres.' if defined $n && (length $n < 10 || length $n > 500);
  $dbh->do(<<~'SQL', undef, $inep, $ano, $n);
    INSERT INTO clean.mural_pdde_publico (cod_inep, ano, nota) VALUES (?, ?, ?)
    ON CONFLICT (cod_inep, ano) DO UPDATE SET nota = EXCLUDED.nota, atualizado_em = now()
    SQL
  return undef;
}

EduMaps::Model::Mural->registrar_tipo('pdde',
  rotulo     => 'Dinheiro do PDDE',
  projetar   => \&projetar,
  publicavel => \&publicavel,
  total      => \&_total,
  campos     => { ler => \&campos_ler, salvar => \&campos_salvar },
);

1;
