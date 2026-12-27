# t/04-api/ranking_recorte.t
# #430 (AN-11): ranking por recorte — escolas de um município e redes
# municipais de uma UF, com o mínimo de escolas, a variação entre edições e o
# INSE como contexto. Municípios e escolas fictícios (UF "XX").
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Regiao;
use EduMaps::Model::Rank::School;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

# A (6000301): 4 escolas em 2023 e em 2021; B (6000302): 3 escolas só em
# 2023; C (6000303): 2 escolas (fica de fora pelo mínimo).
my @ESC = (
  # inep,        mun,      2023, 2021,  inse
  ['60003001', 6000301, 6.0, 5.0, 5.0],
  ['60003002', 6000301, 5.0, 4.0, 5.0],
  ['60003003', 6000301, 7.0, 6.0, 5.0],
  ['60003004', 6000301, 6.0, 5.0, 5.0],
  ['60003005', 6000302, 7.0, undef, 4.0],
  ['60003006', 6000302, 7.0, undef, 4.0],
  ['60003007', 6000302, 7.0, undef, 4.0],
  ['60003008', 6000303, 9.0, undef, 6.0],
  ['60003009', 6000303, 9.0, undef, 6.0],
);
my %NOME = (6000301 => 'Alfa do Teste', 6000302 => 'Beta do Teste', 6000303 => 'Gama do Teste');
my @INEPS = map { $_->[0] } @ESC;
my $ph = join ',', ('?') x @INEPS;

my $limpa = sub {
  $dbh->do("DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN ($ph)", {}, @INEPS);
  $dbh->do("DELETE FROM clean.inse WHERE id_escola IN ($ph)", {}, @INEPS);
  $dbh->do(q{DELETE FROM clean.populacao_municipal WHERE codigo_ibge IN ('6000301', '6000302')});
};
$limpa->();
END { $limpa->() }

# #508 (RB-01): o ranking de redes só conta escolas em funcionamento na
# rede municipal do Censo mais recente. Toda escola de rede dos testes entra
# no Censo por este helper (municipal e em funcionamento, salvo dito).
my ($ANO_CENSO) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
$ANO_CENSO //= 2025;
my @NO_CENSO;
END { $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@NO_CENSO) if @NO_CENSO }
my $ins_censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
   tp_situacao_funcionamento, in_comum_fund_ai)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)});
my $no_censo = sub {
  my ($inep, $mun, $nome, $uf, $dep, $sit) = @_;
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $inep);
  push @NO_CENSO, $inep;
  $ins_censo->execute($ANO_CENSO, $inep, "Escola $inep", $dep // 3, $mun, $nome, $uf, $sit // 1, 1);
};

my $ins = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas
  (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
  VALUES (?, 'XX', ?, ?, ?, 'Municipal', ?, 'fundamental_i', ?)});
my $inse = $dbh->prepare(q{INSERT INTO clean.inse (nu_ano_saeb, id_escola, media_inse) VALUES (2023, ?, ?)});
for my $e (@ESC) {
  my ($inep, $mun, $v23, $v21, $nse) = @$e;
  $ins->execute($inep, $mun, $NOME{$mun}, "Escola $inep", 2023, $v23);
  $ins->execute($inep, $mun, $NOME{$mun}, "Escola $inep", 2021, $v21) if defined $v21;
  $inse->execute($inep, $nse);
  $no_censo->($inep, $mun, $NOME{$mun}, 'XX');
}

# Porte (#439): Alfa com 5.000 habitantes (limite de "até 5 mil"), Beta com
# 15 mil; Gama sem população carregada.
$dbh->do(q{INSERT INTO clean.populacao_municipal (nome_municipio, populacao_estimada, codigo_ibge)
           VALUES ('Alfa do Teste', 5000, '6000301'), ('Beta do Teste', 15000, '6000302')});

subtest 'redes municipais da UF' => sub {
  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX')->status_is(200)->tx->res->json;
  is $r->{ano}, 2023, 'edição atual';
  is $r->{ano_anterior}, 2021, 'edição anterior';
  is $r->{minimo_escolas}, 3, 'mínimo de escolas';
  is $r->{fora_por_poucas_escolas}, 1, 'Gama (2 escolas) fora';
  is [map { $_->{municipio} } @{ $r->{redes} }], ['Beta do Teste', 'Alfa do Teste'], 'ordem pela média';

  my %rede = map { $_->{municipio} => $_ } @{ $r->{redes} };
  is $rede{'Beta do Teste'}{media}, 7, 'média simples das escolas';
  is $rede{'Alfa do Teste'}{media}, 6, 'média de Alfa';
  is $rede{'Alfa do Teste'}{variacao}, 1, 'variação 2021→2023';
  is $rede{'Beta do Teste'}{variacao}, undef, 'sem edição anterior: sem variação';
  is $rede{'Alfa do Teste'}{escolas}, 4, 'escolas contadas';
  is $rede{'Alfa do Teste'}{inse}, 5, 'INSE médio das escolas da rede';
  ok defined $rede{'Alfa do Teste'}{quinto_inse}, 'quinto de INSE';
  is $rede{'Alfa do Teste'}{posicao}, 2, 'posição';
};

subtest 'porte do município (#439)' => sub {
  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX')->status_is(200)->tx->res->json;
  my %rede = map { $_->{municipio} => $_ } @{ $r->{redes} };
  is $rede{'Alfa do Teste'}{populacao}, 5000, 'população';
  is $rede{'Alfa do Teste'}{porte}, 'ate_5mil', '5.000 entra em "até 5 mil"';
  is $rede{'Beta do Teste'}{porte}, '10_20mil', '15 mil: de 10 a 20 mil';
  is scalar @{ $r->{portes} }, 7, 'as sete classes do IBGE';
  is $r->{populacao_fonte}{ano}, '2025', 'ano da estimativa, do catálogo de fontes';

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&porte=ate_5mil')
    ->status_is(200)->tx->res->json;
  is [map { $_->{municipio} } @{ $r->{redes} }], ['Alfa do Teste'], 'só as redes do porte';
  is $r->{redes}[0]{posicao}, 1, 'posição entre as do mesmo porte';
  is $r->{recorte}{porte}, 'ate_5mil', 'porte no recorte';
  is $r->{fora_por_poucas_escolas}, 0, 'Gama (sem população) não conta no porte';

  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&porte=mais_500mil')
    ->status_is(200)->json_is('/total' => 0, 'porte sem rede: lista vazia, não erro');
  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&porte=enorme')->status_is(400);
};

# Salto atípico (#437): UF "XY", 8 redes de 3 escolas com 2021 e 2023;
# sete variam pouco (0 a 0,3) e uma salta 3 pontos.
my @ATIP;
for my $m (0 .. 7) {
  my $mun = 6000311 + $m;
  my $salto = $m == 7 ? 3 : $m * 0.04;
  for my $k (1 .. 3) {
    push @ATIP, [sprintf('600031%02d', $m * 3 + $k), $mun, 5 + $salto, 5];
  }
}
my @INEPS_ATIP = map { $_->[0] } @ATIP;
my $ph2 = join ',', ('?') x @INEPS_ATIP;
my $limpa2 = sub { $dbh->do("DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN ($ph2)", {}, @INEPS_ATIP) };
$limpa2->();
END { $limpa2->() }
my $ins2 = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas
  (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
  VALUES (?, 'XY', ?, ?, 'Escola', 'Municipal', ?, 'fundamental_i', ?)});
for my $e (@ATIP) {
  $ins2->execute($e->[0], $e->[1], "Mun $e->[1]", 2023, $e->[2]);
  $ins2->execute($e->[0], $e->[1], "Mun $e->[1]", 2021, $e->[3]);
  $no_censo->($e->[0], $e->[1], "Mun $e->[1]", 'XY');
}

subtest 'salto atípico e mínimo ajustável (#437)' => sub {
  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XY')->status_is(200)->tx->res->json;
  is $r->{total}, 8, 'oito redes';
  is $r->{atipico}{desvios}, 2, 'regra de 2 desvios';
  is $r->{atipico}{marcadas}, 1, 'uma rede marcada';
  my @marcadas = map { $_->{codigo_ibge} } grep { $_->{atipico} } @{ $r->{redes} };
  is \@marcadas, ['6000318'], 'só a que saltou 3 pontos';
  ok $r->{atipico}{limite_superior} < 3, 'limite abaixo do salto';

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&minimo=4')->status_is(200)->tx->res->json;
  is $r->{minimo_escolas}, 4, 'mínimo vindo do parâmetro';
  is [map { $_->{municipio} } @{ $r->{redes} }], ['Alfa do Teste'], 'só Alfa tem 4 escolas';
  is $r->{fora_por_poucas_escolas}, 2, 'Beta e Gama fora';
  is $r->{atipico}{marcadas}, 0, 'com uma variação só, ninguém é marcado';

  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&minimo=2')->status_is(400);
  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&minimo=31')->status_is(400);
  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&minimo=3.5')->status_is(400);
};

# #499 (RF-01): a variação é nas MESMAS escolas. Rede Delta (UF "XZ"):
# três escolas nas duas edições, que caem 0,5 cada; em 2023 entram três
# escolas novas de IDEB alto e em 2021 havia uma escola fraca que saiu. A
# diferença das médias (2023 − 2021) seria positiva; nas mesmas escolas, −0,5.
# Rede Épsilon: só duas escolas nas duas edições (abaixo do mínimo 3).
my @PAR = (
  # inep,       mun,     2023,  2021
  ['60004991', 6000491, 5.0,  5.5],
  ['60004992', 6000491, 5.0,  5.5],
  ['60004993', 6000491, 5.0,  5.5],
  ['60004994', 6000491, 8.0,  undef],
  ['60004995', 6000491, 8.0,  undef],
  ['60004996', 6000491, 8.0,  undef],
  ['60004997', 6000491, undef, 2.0],
  ['60004998', 6000492, 6.0,  5.0],
  ['60004999', 6000492, 6.0,  5.0],
  ['60004990', 6000492, 6.0,  undef],
);
my @INEPS_PAR = map { $_->[0] } @PAR;
my $ph3 = join ',', ('?') x @INEPS_PAR;
my $limpa3 = sub { $dbh->do("DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN ($ph3)", {}, @INEPS_PAR) };
$limpa3->();
END { $limpa3->() }
my $ins4 = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas
  (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
  VALUES (?, 'XZ', ?, ?, 'Escola', 'Municipal', ?, 'fundamental_i', ?)});
my %NOME_PAR = (6000491 => 'Delta do Teste', 6000492 => 'Épsilon do Teste');
for my $e (@PAR) {
  my ($inep, $mun, $v23, $v21) = @$e;
  $ins4->execute($inep, $mun, $NOME_PAR{$mun}, 2023, $v23) if defined $v23;
  $ins4->execute($inep, $mun, $NOME_PAR{$mun}, 2021, $v21) if defined $v21;
  $no_censo->($inep, $mun, $NOME_PAR{$mun}, 'XZ');
}

subtest 'variação nas mesmas escolas (#499)' => sub {
  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XZ')->status_is(200)->tx->res->json;
  is $r->{variacao_regra}, 'mesmas_escolas', 'regra no payload';
  my %rede = map { $_->{municipio} => $_ } @{ $r->{redes} };
  my $d = $rede{'Delta do Teste'};
  is $d->{escolas}, 6, 'seis escolas em 2023';
  is $d->{media}, 6.5, 'valor da edição: todas as escolas de 2023';
  is $d->{escolas_variacao}, 3, 'três escolas nas duas edições';
  is $d->{variacao}, -0.5, 'variação nas mesmas escolas: −0,5 (a diferença das médias daria +1,875)';

  my $e = $rede{'Épsilon do Teste'};
  is $e->{escolas}, 3, 'Épsilon entra no ranking (3 escolas em 2023)';
  is $e->{escolas_variacao}, 2, 'duas nas duas edições';
  is $e->{variacao}, undef, 'abaixo do mínimo nas duas edições: sem variação';
  is $e->{posicao_variacao}, undef, 'sem posição pela variação';
  is $d->{posicao_variacao}, 1, 'Delta é a única com variação';

  my $alfa = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX')->tx->res->json;
  my ($a) = grep { $_->{municipio} eq 'Alfa do Teste' } @{ $alfa->{redes} };
  is $a->{escolas_variacao}, 4, 'Alfa: as quatro escolas nas duas edições';
  is $a->{variacao}, 1, 'mesma variação de antes quando as escolas são as mesmas';
};

# Região (#445): uma região fictícia "TT" com as UFs de teste XX e XY. A
# região só restringe as UFs; posição, INSE e salto atípico são dela.
subtest 'região (#445)' => sub {
  is [EduMaps::Regiao->ids], [qw(N NE SE S CO)], 'as cinco regiões do IBGE';
  is(EduMaps::Regiao->ufs('NE'), [qw(AL BA CE MA PB PE PI RN SE)], 'UFs do Nordeste');
  my %todas; $todas{$_}++ for map { @{ $_->{ufs} } } @{ EduMaps::Regiao->lista };
  is [sort keys %todas], [sort qw(AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO)],
    'as 27 UFs, cada uma numa região';
  ok !(grep { $_ > 1 } values %todas), 'nenhuma UF em duas regiões';

  # #448: o CASE SQL da base de análise dá a região de cada UF.
  my $case = EduMaps::Regiao->case_sql('u');
  my $got = $dbh->selectall_arrayref("SELECT u, $case FROM unnest(?::text[]) u", undef, [sort keys %todas]);
  my %esperado = map { my $r = $_; map { $_ => $r->{label} } @{ $r->{ufs} } } @{ EduMaps::Regiao->lista };
  is { map { @$_ } @$got }, \%esperado, 'case_sql: a região das 27 UFs';
  is scalar $dbh->selectrow_array("SELECT $case FROM (SELECT 'XX'::text u) t"), undef, 'UF desconhecida: sem região';

  local @EduMaps::Regiao::REGIOES = (@EduMaps::Regiao::REGIOES, { id => 'TT', label => 'Teste', ufs => [qw(XX XY)] });

  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&regiao=TT')->status_is(200)->tx->res->json;
  is $r->{total}, 10, 'as redes das duas UFs (2 de XX e 8 de XY)';
  is [sort { $a cmp $b } keys %{{ map { $_->{uf} => 1 } @{ $r->{redes} } }}], [qw(XX XY)], 'só UFs da região';
  is $r->{recorte}{regiao}, { id => 'TT', nome => 'Teste' }, 'região no recorte';
  ok !exists $r->{recorte}{nacional}, 'não é o nacional';
  is $r->{fora_por_poucas_escolas}, 1, 'Gama fora pelo mínimo';
  my %rede = map { $_->{municipio} => $_ } @{ $r->{redes} };
  is $r->{redes}[0]{uf}, 'XY', 'a rede com o salto (8,0) lidera a região';
  is $rede{'Beta do Teste'}{posicao}, 2, 'Beta (7,0), primeira na UF, é a segunda na região';
  is $r->{atipico}{marcadas}, 1, 'salto atípico medido na região';
  ok( (grep { $_->{id} eq 'TT' } @{ $r->{regioes} }), 'lista de regiões na resposta');

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&regiao=TT&porte=ate_5mil')->status_is(200)->tx->res->json;
  is [map { $_->{municipio} } @{ $r->{redes} }], ['Alfa do Teste'], 'região com porte';

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XX&regiao=TT&nacional=1')->status_is(200)->tx->res->json;
  is $r->{total}, 2, 'a UF vence a região e o nacional';
  is $r->{recorte}{uf}, 'XX', 'recorte da UF';

  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&regiao=ZZ')->status_is(400);
  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais&regiao=ne')->status_is(400);
};

# Destaque (#449): a rede de um município na lista, ou o motivo de não estar.
subtest 'município destacado (#449)' => sub {
  my $url = '/api/ranking/redes?indicador=ideb_anos_iniciais';
  my $d = $t->get_ok("$url&uf=XX&destaque=6000302")->status_is(200)->tx->res->json->{destaque};
  is $d->{situacao}, 'no_ranking', 'Beta está no ranking da UF';
  is $d->{posicao}, 1, 'com a posição';
  is $d->{municipio}, 'Beta do Teste', 'nome';
  is $d->{porte}, '10_20mil', 'porte';
  is $d->{escolas}, 3, 'escolas com dado';

  $d = $t->get_ok("$url&uf=XX&destaque=6000303")->tx->res->json->{destaque};
  is $d->{situacao}, 'poucas_escolas', 'Gama: poucas escolas';
  is $d->{escolas}, 2, 'duas escolas com dado';
  ok !defined $d->{posicao}, 'sem posição';

  is $t->get_ok("$url&uf=XX&destaque=6000311")->tx->res->json->{destaque}{situacao}, 'fora_do_recorte',
    'município de XY com o recorte XX';
  is $t->get_ok("$url&uf=XX&porte=ate_5mil&destaque=6000302")->tx->res->json->{destaque}{situacao}, 'fora_do_porte',
    'Beta (15 mil) fora do porte até 5 mil';
  is $t->get_ok("$url&uf=XX&porte=ate_5mil&destaque=6000303")->tx->res->json->{destaque}{situacao}, 'sem_populacao',
    'Gama sem população com filtro de porte';
  is $t->get_ok("$url&uf=XX&destaque=6000398")->tx->res->json->{destaque}{situacao}, 'sem_dado',
    'município desconhecido: sem dado';
  ok !exists $t->get_ok("$url&uf=XX")->tx->res->json->{destaque}, 'sem destaque na URL, sem o bloco';
  $t->get_ok("$url&uf=XX&destaque=123")->status_is(400);

  is(EduMaps::Regiao->de_uf('SE'), 'NE', 'de_uf: Sergipe no Nordeste');
  ok !defined EduMaps::Regiao->de_uf('XX'), 'de_uf: UF desconhecida';
};

# Infraestrutura básica (#457): município fictício 6000392 com três escolas
# no Censo — completa, sem esgoto (fossa conta como tem, então "inexistente")
# e sem água, energia e esgoto — mais uma fechada e uma sem resposta.
subtest 'infraestrutura básica (#457)' => sub {
  my $MUNB = 6000392;
  my @IB = ('60003921', '60003922', '60003923', '60003924', '60003925');
  my $ph3 = join ',', ('?') x @IB;
  my $limpa3 = sub { $dbh->do("DELETE FROM clean.censo_escolas WHERE co_entidade IN ($ph3)", {}, @IB) };
  $limpa3->();
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas') // 2025;
  my $ins3 = $dbh->prepare(q{INSERT INTO clean.censo_escolas
    (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento,
     in_agua_inexistente, in_energia_inexistente, in_esgoto_inexistente, in_banheiro)
    VALUES (?, ?, ?, ?, ?, 'Basica do Teste', 'XX', ?, ?, ?, ?, ?)});
  $ins3->execute($ano, $IB[0], 'Completa',      3, $MUNB, 1, 0, 0, 0, 1);
  $ins3->execute($ano, $IB[1], 'Sem esgoto',    2, $MUNB, 1, 0, 0, 1, 1);
  $ins3->execute($ano, $IB[2], 'Sem tres',      3, $MUNB, 1, 1, 1, 1, 1);
  $ins3->execute($ano, $IB[3], 'Fechada',       3, $MUNB, 2, 1, 1, 1, 0);
  $ins3->execute($ano, $IB[4], 'Sem resposta',  3, $MUNB, 1, 0, 0, undef, 1);

  my $r = $t->get_ok("/api/ranking/escolas?codigo_ibge=$MUNB&indicador=infraestrutura_basica")->status_is(200)->tx->res->json;
  is $r->{total}, 3, 'só as em funcionamento e com os quatro itens respondidos';
  is $r->{indicador}{maximo}, 4, 'de 4 itens';
  ok !exists $r->{indicador}{versao}, 'contagem de itens do Censo: sem versão de fórmula';
  like $r->{indicador}{metodo}, qr/Quantos dos 4 itens básicos.*poço, gerador/s, 'método';
  my %e = map { $_->{co_entidade} => $_ } @{ $r->{escolas} };
  is [ @{ $e{$IB[0]} }{qw(valor posicao)} ], [4, 1], 'completa: 4 de 4, primeira';
  is $e{$IB[0]}{faltam}, [], 'sem faltas';
  is [ @{ $e{$IB[1]} }{qw(valor posicao)} ], [3, 2], 'sem esgoto: 3 de 4';
  is $e{$IB[1]}{faltam}, ['esgoto'], 'falta esgoto';
  is [ @{ $e{$IB[2]} }{qw(valor posicao)} ], [1, 3], 'sem água, energia e esgoto: 1 de 4, última';
  is $e{$IB[2]}{faltam}, ['água', 'energia', 'esgoto'], 'as três faltas, na ordem';

  is $t->get_ok("/api/ranking/escolas?codigo_ibge=$MUNB&indicador=infraestrutura_basica&rede=estadual")
    ->tx->res->json->{total}, 1, 'filtro de rede';

  require EduMaps::Model::Rank::School;
  my $mv = EduMaps::Model::Rank::School->new(schema => $t->app->schema);
  ok !exists $mv->indicator_registry->{infraestrutura_basica}, 'fora do registro geral (job e painel não veem)';
  like $mv->indicator_registry->{infraestrutura}{metodo}, qr/Não é infraestrutura básica/, 'método do índice antigo';
  like $mv->indicator_registry->{diversidade_discente}{metodo}, qr/educação especial em classe comum.*da inclusão na indices-v2/, 'diversidade: inclusão corrigida (#459)';
  like $mv->indicator_registry->{diversidade_discente}{metodo}, qr/com cor declarada.*corrigida na versão indices-v4/, 'diversidade: cor/raça sobre os declarados (#471)';
  like $mv->indicator_registry->{capacidade_atendimento}{metodo}, qr/alunos por sala e por turno.*indices-v5/, 'atendimento: lotação por turno (#473)';
  $limpa3->();
};

# #508 (RB-01): UF "XV". Zeta (6005081): três escolas municipais em
# funcionamento (6,0; de 5,0 em 2021), uma municipal no Censo que o IDEB
# registra como estadual (9,0; a rede vem do Censo) e três que saem: uma
# paralisada, uma fora do Censo e uma que hoje é estadual (2,0 cada). Eta
# (6005082): duas em funcionamento e uma extinta: com ela teria 3 escolas,
# sem ela fica abaixo do mínimo.
my @FUNC = (
  # inep,       mun,     2023, 2021,  rede no IDEB, no Censo: [dep, situação] ou undef
  ['60050811', 6005081, 6.0, 5.0,   'Municipal', [3, 1]],
  ['60050812', 6005081, 6.0, 5.0,   'Municipal', [3, 1]],
  ['60050813', 6005081, 6.0, 5.0,   'Municipal', [3, 1]],
  ['60050814', 6005081, 9.0, undef, 'Estadual',  [3, 1]],
  ['60050815', 6005081, 2.0, 1.0,   'Municipal', [3, 2]],
  ['60050816', 6005081, 2.0, undef, 'Municipal', undef],
  ['60050817', 6005081, 2.0, undef, 'Municipal', [2, 1]],
  ['60050821', 6005082, 5.0, undef, 'Municipal', [3, 1]],
  ['60050822', 6005082, 5.0, undef, 'Municipal', [3, 1]],
  ['60050823', 6005082, 5.0, undef, 'Municipal', [3, 3]],
);
my %NOME_FUNC = (6005081 => 'Zeta do Teste', 6005082 => 'Eta do Teste');
my @INEPS_FUNC = map { $_->[0] } @FUNC;
my $limpa5 = sub { $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', {}, \@INEPS_FUNC) };
$limpa5->();
END { $limpa5->() }
my $ins5 = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas
  (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
  VALUES (?, 'XV', ?, ?, 'Escola', ?, ?, 'fundamental_i', ?)});
for my $e (@FUNC) {
  my ($inep, $mun, $v23, $v21, $rede, $censo) = @$e;
  $ins5->execute($inep, $mun, $NOME_FUNC{$mun}, $rede, 2023, $v23);
  $ins5->execute($inep, $mun, $NOME_FUNC{$mun}, $rede, 2021, $v21) if defined $v21;
  if ($censo) { $no_censo->($inep, $mun, $NOME_FUNC{$mun}, 'XV', @$censo) }
  else        { $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $inep) }
}

subtest 'só escolas em funcionamento na rede municipal (#508)' => sub {
  my $url = '/api/ranking/redes?indicador=ideb_anos_iniciais&uf=XV';
  my $r = $t->get_ok($url)->status_is(200)->tx->res->json;
  is $r->{ano_censo}, $ANO_CENSO, 'o Censo da regra';
  is $r->{total}, 1, 'só Zeta: Eta fica abaixo do mínimo sem a extinta';
  is $r->{fora_por_poucas_escolas}, 1, 'Eta conta como fora por poucas escolas';
  is $r->{escolas_fora}, 4, 'quatro escolas com IDEB fora de funcionamento no recorte';
  my $z = $r->{redes}[0];
  is $z->{municipio}, 'Zeta do Teste', 'Zeta';
  is $z->{escolas}, 4, 'as três municipais e a que o IDEB registra como estadual';
  is $z->{media}, 6.75, 'média sem a paralisada, a fora do Censo e a hoje estadual';
  is $z->{escolas_fora}, 3, 'três de Zeta fora';
  is $z->{escolas_variacao}, 3, 'variação nas três em funcionamento com 2021';
  is $z->{variacao}, 1, 'a paralisada (1,0 → 2,0) não entra na variação';
  my $d = $t->get_ok("$url&destaque=6005082")->tx->res->json->{destaque};
  is [@$d{qw(situacao escolas)}], ['poucas_escolas', 2], 'destaque de Eta: duas em funcionamento';
};

subtest 'validações das redes' => sub {
  $t->get_ok('/api/ranking/redes?indicador=ideb_anos_iniciais')->status_is(400);
  $t->get_ok('/api/ranking/redes?indicador=infraestrutura&uf=XX')->status_is(400)
    ->json_like('/error' => qr/IDEB\/SAEB/);
  $t->get_ok('/api/ranking/redes?indicador=ideb_ensino_medio&uf=XX')->status_is(404);
};

# #503: a lista do IDEB só tem escolas em funcionamento no Censo mais
# recente; as quatro de Alfa já estão no Censo (helper do #508).

subtest 'escolas de um município' => sub {
  my $r = $t->get_ok('/api/ranking/escolas?codigo_ibge=6000301&indicador=ideb_anos_iniciais')
    ->status_is(200)->tx->res->json;
  is $r->{ano}, 2023, 'edição mais recente';
  is $r->{total}, 4, 'quatro escolas';
  is $r->{escolas}[0]{co_entidade}, '60003003', 'maior IDEB primeiro';
  is [map { $_->{posicao} } @{ $r->{escolas} }], [1, 2, 2, 4], 'empate divide a posição';
  is $r->{escolas}[0]{inse}, 5, 'INSE ao lado';
  ok !exists $r->{indicador}{versao}, 'IDEB é do INEP: sem versão dos índices (#462)';

  # #462: os índices do Censo dizem a versão da fórmula.
  my ($mun_mv) = $dbh->selectrow_array(q{SELECT min(e.co_municipio) FROM clean.mv_escolas_scores s
    JOIN clean.censo_escolas e ON e.co_entidade = s.co_entidade AND e.nu_ano_censo = s.nu_ano_censo});
  SKIP: {
    skip 'MV de índices vazia', 2 unless $mun_mv;
    my $mv = $t->get_ok("/api/ranking/escolas?codigo_ibge=$mun_mv&indicador=diversidade_discente")
      ->status_is(200)->tx->res->json->{indicador};
    is [ @$mv{qw(versao versao_data)} ],
      [ $EduMaps::Model::Rank::School::INDICES_VERSAO, $EduMaps::Model::Rank::School::INDICES_HISTORICO[0]{data} ],
      'índice do Censo: versão e data da fórmula';
  }

  # #503 (RD-01): cobertura e método do IDEB
  is $r->{cobertura}{oferecem}, 4, 'quatro oferecem os anos iniciais no Censo';
  is $r->{cobertura}{com_indicador}, 4, 'as quatro têm IDEB';
  is $r->{cobertura}{ano_censo}, $ANO_CENSO, 'ano do Censo';
  like $r->{indicador}{metodo}, qr/IDEB observado.*INEP.*edição 2023.*anos iniciais.*em funcionamento.*não é aleatória/s,
    'método do IDEB com edição, etapa e o aviso';

  # #503 (RD-02 e RD-01): uma escola extinta com IDEB sai da lista; uma que
  # oferece a etapa sem IDEB e uma privada contam na cobertura.
  my @EXTRA = (['60005031', 3, 3, 1, 6.8], ['60005032', 3, 1, 1, undef], ['60005033', 4, 1, 1, undef]);
  my $phx = join ',', ('?') x @EXTRA;
  my @ix = map { $_->[0] } @EXTRA;
  my $limpa_x = sub {
    $dbh->do("DELETE FROM clean.censo_escolas WHERE co_entidade IN ($phx)", {}, @ix);
    $dbh->do("DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN ($phx)", {}, @ix);
  };
  $limpa_x->();
  for my $x (@EXTRA) {
    my ($inep, $dep, $sit, $ai, $ideb) = @$x;
    $ins_censo->execute($ANO_CENSO, $inep, "Escola $inep", $dep, 6000301, 'Alfa do Teste', 'XX', $sit, $ai);
    $ins->execute($inep, 6000301, 'Alfa do Teste', "Escola $inep", 2023, $ideb) if defined $ideb;
  }
  $r = $t->get_ok('/api/ranking/escolas?codigo_ibge=6000301&indicador=ideb_anos_iniciais')->status_is(200)->tx->res->json;
  is $r->{total}, 4, 'a extinta com IDEB 6,8 fica fora da lista';
  ok !(grep { $_->{co_entidade} eq '60005031' } @{ $r->{escolas} }), 'extinta ausente';
  is $r->{cobertura}{oferecem}, 6, 'seis em funcionamento oferecem a etapa (a extinta não conta)';
  is $r->{cobertura}{publicas}, { oferecem => 5, com_indicador => 4 }, 'públicas: 5 oferecem, 4 com IDEB';
  is $r->{cobertura}{privadas}, { oferecem => 1, com_indicador => 0 }, 'privadas: 1 oferece, nenhuma com IDEB';

  $r = $t->get_ok('/api/ranking/escolas?codigo_ibge=6000301&indicador=ideb_anos_iniciais&rede=municipal')->tx->res->json;
  is $r->{cobertura}{oferecem}, 5, 'rede municipal: cobertura só dela';
  is $r->{cobertura}{privadas}{oferecem}, 0, 'sem privadas no filtro municipal';
  $t->get_ok('/api/ranking/escolas?codigo_ibge=6000301&indicador=ideb_anos_iniciais&rede=privada')
    ->status_is(404, 'rede privada sem IDEB: lista vazia, como antes');
  $limpa_x->();

  $t->get_ok('/api/ranking/escolas?codigo_ibge=6000399&indicador=ideb_anos_iniciais')->status_is(404);
  $t->get_ok('/api/ranking/escolas?codigo_ibge=123&indicador=ideb_anos_iniciais')->status_is(400);
  $t->get_ok('/api/ranking/escolas?codigo_ibge=6000301&indicador=nao_existe')->status_is(400);
};

# #1085 (ET-01): a rede estadual de cada município, com a mesma regra da
# municipal. UF "XE": Delta (6010851) com 3 escolas estaduais e 1 municipal
# no ensino médio, Épsilon (6010852) com 2 estaduais (fora pelo mínimo).
subtest 'a rede estadual de cada município (#1085)' => sub {
  my $INEP_D1 = '60108501'; my $INEP_D2 = '60108502'; my $INEP_D3 = '60108503';
  my $INEP_DM = '60108504'; my $INEP_E1 = '60108505'; my $INEP_E2 = '60108506';
  my $INEP_DX = '60108507';
  my @EST = (
    # inep,      mun,     dep, rede IDEB,   2023, 2021
    [$INEP_D1, 6010851, 2, 'Estadual',  4.0, 3.0],
    [$INEP_D2, 6010851, 2, 'Estadual',  5.0, 4.0],
    [$INEP_D3, 6010851, 2, 'Estadual',  6.0, 5.0],
    [$INEP_DM, 6010851, 3, 'Municipal', 9.0, undef],
    [$INEP_E1, 6010852, 2, 'Estadual',  7.0, undef],
    [$INEP_E2, 6010852, 2, 'Estadual',  7.0, undef],
  );
  my %NOME_E = (6010851 => 'Delta do Teste', 6010852 => 'Épsilon do Teste');
  my @ie = ((map { $_->[0] } @EST), $INEP_DX);
  my $phe = join ',', ('?') x @ie;
  my $limpa_e = sub {
    $dbh->do("DELETE FROM clean.censo_escolas WHERE co_entidade IN ($phe)", {}, @ie);
    $dbh->do("DELETE FROM clean.ideb_notas_escolas WHERE id_escola IN ($phe)", {}, @ie);
  };
  $limpa_e->();
  my $ins_em = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas
    (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
    VALUES (?, 'XE', ?, ?, ?, ?, ?, 'ensino_medio', ?)});
  for my $e (@EST) {
    my ($inep, $mun, $dep, $rede, $v23, $v21) = @$e;
    $ins_censo->execute($ANO_CENSO, $inep, "Escola $inep", $dep, $mun, $NOME_E{$mun}, 'XE', 1, 0);
    $ins_em->execute($inep, $mun, $NOME_E{$mun}, "Escola $inep", $rede, 2023, $v23);
    $ins_em->execute($inep, $mun, $NOME_E{$mun}, "Escola $inep", $rede, 2021, $v21) if defined $v21;
  }
  # estadual com IDEB em 2023, hoje paralisada: fica de fora e é contada
  $ins_censo->execute($ANO_CENSO, $INEP_DX, "Escola $INEP_DX", 2, 6010851, 'Delta do Teste', 'XE', 2, 0);
  $ins_em->execute($INEP_DX, 6010851, 'Delta do Teste', "Escola $INEP_DX", 'Estadual', 2023, 9.5);

  my $r = $t->get_ok('/api/ranking/redes?indicador=ideb_ensino_medio&uf=XE&rede=estadual')
    ->status_is(200)->tx->res->json;
  is $r->{rede}, { id => 'estadual', rotulo => 'rede estadual', escolas => 'escolas estaduais' }, 'a rede na resposta';
  is [map { $_->{municipio} } @{ $r->{redes} }], ['Delta do Teste'], 'só Delta: Épsilon tem 2 estaduais';
  my $d = $r->{redes}[0];
  is $d->{escolas}, 3, 'as 3 estaduais (a municipal e a paralisada não entram)';
  is $d->{media}, 5, 'média simples das estaduais';
  is $d->{variacao}, 1, 'variação nas mesmas escolas';
  is $d->{escolas_fora}, 1, 'a estadual paralisada, contada no município';
  is $r->{fora_por_poucas_escolas}, 1, 'Épsilon fora pelo mínimo';
  is $r->{escolas_fora}, 1, 'escolas fora de funcionamento no recorte';

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_ensino_medio&uf=XE')->status_is(200)->tx->res->json;
  is $r->{rede}{id}, 'municipal', 'sem o parâmetro: a municipal, como antes';
  is $r->{total}, 0, 'nenhuma rede municipal com 3 escolas';
  is $r->{fora_por_poucas_escolas}, 1, 'Delta (1 municipal) fora pelo mínimo';

  $r = $t->get_ok('/api/ranking/redes?indicador=ideb_ensino_medio&uf=XE&rede=estadual&destaque=6010852')
    ->status_is(200)->tx->res->json;
  is $r->{destaque}{situacao}, 'poucas_escolas', 'o destaque conta as estaduais';
  is $r->{destaque}{escolas}, 2, 'as 2 estaduais de Épsilon';

  $t->get_ok('/api/ranking/redes?indicador=ideb_ensino_medio&uf=XE&rede=federal')->status_is(400, 'rede desconhecida');
  $t->get_ok('/api/ranking/redes?indicador=atendimento_creche&uf=XE&rede=estadual')
    ->status_is(400)->json_like('/error' => qr/taxa de atendimento/, 'a taxa de atendimento não tem rede estadual');
  $limpa_e->();
};

done_testing;
