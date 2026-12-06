# t/04-api/network/comparar_redes.t
# #648 (QG-04 da P5): as redes municipais da UF lado a lado. A folha inteira
# do SIOPE por aluno da rede municipal, a parte do Fundeb (DCA) paga pela
# parcela de 70%, o IDEB da rede por etapa e quem ficou sem folha.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Redes;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;

plan skip_all => 'clean.siconfi_receita ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_receita')");

my $UF  = 'AC';
my $ANO = 2025;
# três redes de teste: A e B com folha, C sem; #654: D a G no porte de A
# (até 5 mil), para os quartis do porte (5 redes)
my %MUN = (A => '6006481', B => '6006491', C => '6006501',
           D => '6006511', E => '6006521', F => '6006531', G => '6006541');
my %INEP = map { ($_ => $MUN{$_} . '1') } keys %MUN;
my $SEC = 99999999;

sub limpar {
  for my $k (keys %MUN) {
    $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio::text = ?', {}, substr($MUN{$k}, 0, 6));
    $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.inse WHERE id_escola = ?', {}, $INEP{$k});
    $dbh->do('DELETE FROM clean.siconfi_receita WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ?', {}, $MUN{$k});   # #723
    $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, $MUN{$k});
    $dbh->do('DELETE FROM clean.amazonia_legal WHERE codigo_ibge = ?', {}, $MUN{$k})
      if $dbh->selectrow_array("SELECT to_regclass('clean.amazonia_legal')");
    $dbh->do('DELETE FROM clean.siconfi_minimos_educacao WHERE ente = ?', {}, $MUN{$k})   # #770
      if $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_minimos_educacao')");
  }
}
limpar();
END { limpar(); $dbh->do('SELECT analytics.refresh_salario_rede()') if $dbh }

my ($censo) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my ($ideb_ed) = $dbh->selectrow_array(q{SELECT max(ano) FROM clean.ideb_notas_escolas WHERE etapa = 'fundamental_i' AND sg_uf = ?}, {}, $UF);
$ideb_ed //= 2023;
my %POP = (A => 4_000, B => 30_000, C => 8_000, map { ($_ => 3_000) } qw(D E F G));
my %MAT = (A => 50, B => 400, C => 50, map { ($_ => 20) } qw(D E F G));
for my $k (sort keys %MUN) {
  $dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
            VALUES (?, ?, ?, 3, ?, ?, ?, 1)', {}, $censo, $INEP{$k}, "Escola $k", $MUN{$k}, "Rede Teste $k", $UF);
  $dbh->do('INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas) VALUES (?, ?, ?)', {}, $censo, $INEP{$k}, $MAT{$k});
  $dbh->do('INSERT INTO clean.populacao_municipal (nome_municipio, populacao_estimada, codigo_ibge) VALUES (?, ?, ?)',
           {}, "Rede Teste $k", $POP{$k}, $MUN{$k});
  $dbh->do('INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, ?, ?)', {}, $MUN{$k}, "Rede Teste $k", $UF);
}
my $f = $dbh->prepare('INSERT INTO clean.remuneracao_municipal
   (ano, mes, nome_profissional, cpf, cod_inep, escola, cod_municipio, rede, categoria, tipo, salario_total,
    salario_fundeb_max, salario_fundeb_min, salario_outros)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
# A: R$ 1.000 na escola e R$ 500 na Secretaria (a folha inteira conta), R$ 1.200 da parcela de 70%
$f->execute($ANO, 'Janeiro', 'ANA', 'xxx.ANA.648-xx', $INEP{A}, 'Escola A', '600648', 'Municipal', 'Docente', 'Profissionais do magistério', 1000, 800, 100, 100);
$f->execute($ANO, 'Janeiro', 'BIA', 'xxx.BIA.648-xx', $SEC, 'SEC MUN', '600648', 'Municipal', 'Docente', 'Profissionais do magistério', 500, 400, 50, 50);
# B: R$ 2.000 na escola
$f->execute($ANO, 'Janeiro', 'CAU', 'xxx.CAU.648-xx', $INEP{B}, 'Escola B', '600649', 'Municipal', 'Docente', 'Profissionais do magistério', 2000, 2000, 0, 0);

# #654: D a G, um profissional e 20 alunos cada; folha por aluno 20, 25, 35 e 60
my %FOLHA = (D => 400, E => 500, F => 700, G => 1200);
$f->execute($ANO, 'Janeiro', "P$_", "xxx.P$_.654-xx", $INEP{$_}, "Escola $_", substr($MUN{$_}, 0, 6), 'Municipal', 'Docente',
  'Profissionais do magistério', $FOLHA{$_}, $FOLHA{$_}, 0, 0) for qw(D E F G);

# #677: o INSE das escolas (B sem INSE); 1º quartil de 4,0 4,2 4,5 5,0 5,6 = 4,2
my %INSE = (A => 5.6, D => 4.0, E => 4.5, F => 5.0, G => 4.2);
$dbh->do('INSERT INTO clean.inse (nu_ano_saeb, id_escola, media_inse) VALUES (2023, ?, ?)', {}, $INEP{$_}, $INSE{$_}) for sort keys %INSE;

# #650: a contagem do magistério vem da matview
$dbh->do('SELECT analytics.refresh_salario_rede()');

my $r = $dbh->prepare(q{INSERT INTO clean.siconfi_receita
   (codigo_ibge, exercicio, tipo_receita, coluna_receita, descricao_receita, valor, classificacao, dt_snapshot)
   VALUES (?, ?, 'fundeb', ?, 'x', ?, 'realizada', ?)});
# só A tem DCA do ano; o snapshot mais recente vale e a complementação soma
$r->execute($MUN{A}, $ANO, '1.7.5.1.00.0.0', 9999, '2026-01-01');
$r->execute($MUN{A}, $ANO, '1.7.5.1.00.0.0', 1500, '2026-05-01');
$r->execute($MUN{A}, $ANO, '1.7.1.5.00.0.0', 500, '2026-05-01');

my $i = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
   VALUES (?, ?, ?, 'Municipal', ?, ?, ?)});
$i->execute($INEP{A}, $UF, $MUN{A}, $ideb_ed, 'fundamental_i', 5.4);
$i->execute($INEP{B}, $UF, $MUN{B}, $ideb_ed, 'fundamental_i', 6.1);
my %IDEB = (D => 6.0, E => 5.8, F => 5.6, G => 4.0);
$i->execute($INEP{$_}, $UF, $MUN{$_}, $ideb_ed, 'fundamental_i', $IDEB{$_}) for qw(D E F G);
# #684 (QG-22 da P5): três edições anteriores. Na de -2 e na de -4, as 5
# redes do porte (1º quartil 5,4 e 5,0): G abaixo; A no corte. Na de -6,
# só 3 redes com nota: sem comparação.
my %ANT = ($ideb_ed - 2 => { A => 5.4, D => 6.0, E => 5.8, F => 5.6, G => 4.0 },
           $ideb_ed - 4 => { A => 5.0, D => 6.0, E => 5.8, F => 5.6, G => 4.5 },
           $ideb_ed - 6 => { A => 5.0, D => 6.0, G => 3.9 });
for my $ed (sort keys %ANT) {
  $i->execute($INEP{$_}, $UF, $MUN{$_}, $ed, 'fundamental_i', $ANT{$ed}{$_}) for sort keys %{ $ANT{$ed} };
}

subtest 'as redes da UF lado a lado' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->status_is(200)->tx->res->json;
  is $j->{ano}, $ANO, 'o ano pedido';
  ok((grep { $_ == $ANO } @{ $j->{anos} }), 'o ano entre os anos com folha');
  my %r = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  my ($a, $b) = @r{ @MUN{qw(A B)} };
  ok $a && $b, 'as duas redes com folha';
  ok !$r{ $MUN{C} }, 'a rede sem folha fora da tabela';
  is [ @$a{qw(folha_total matriculas folha_por_aluno parte_secretaria)} ], [1500, 50, 30, 33.3],
     'A: R$ 1.500 (com a Secretaria) por 50 matrículas';
  is [ @$a{qw(fundeb_receita fundeb_parte_70)} ], [2000, 60], 'A: R$ 1.200 de R$ 2.000 do Fundeb';
  is [ @$b{qw(folha_por_aluno fundeb_parte_70)} ], [5, undef], 'B: R$ 5 por aluno, sem DCA';
  # #675: as escolas sem folha na comparação (A tem uma escola, com folha)
  is [ @{ $a->{escolas_sem_folha} }{qw(n escolas matriculas pct)}, ${ $a->{escolas_sem_folha}{aviso} } ], [0, 1, 0, 0, 0], 'A: nenhuma escola sem folha';
  # #650: B tem 400 alunos para 1 profissional do magistério; A, 25 para 2
  is $a->{declaracao_parcial}, undef, 'A: sem a marca (25 alunos por profissional)';
  is [ @{ $b->{declaracao_parcial} }{qw(razao matriculas magisterio)} ], [400, 400, 1], 'B: declaração parcial provável';
  is [ @{ $j->{criterio_parcial} }{qw(base limite)} ], ['fixo', 30], 'com menos de 10 redes, o corte fixo de 30';
  is $a->{fundeb_nota}, undef, 'A: Fundeb de 60%, sem nota';
  # #651: a folha por aluno contra a mediana do porte (sem as de declaração parcial)
  is [ @$a{qw(mediana_porte redes_porte vs_mediana_porte)} ], [30, 5, 0], 'A: a mediana das 5 redes do porte (20, 25, 30, 35, 60)';
  is $b->{vs_mediana_porte}, undef, 'B: declaração parcial, sem a diferença';
  is $a->{ideb}{anos_iniciais}{ideb}, 5.4, 'o IDEB da rede A';
  is $b->{ideb}{anos_finais}, undef, 'sem IDEB dos anos finais';
  is [ @$a{qw(porte populacao)} ], ['ate_5mil', 4000], 'o porte pela população';
  is $j->{ideb_edicao}{anos_iniciais}, $ideb_ed, 'a edição do IDEB';
  my @ord = map { $_->{codigo_ibge} } grep { $_->{codigo_ibge} =~ /^600(64[89]|650)/ } @{ $j->{redes} };
  is \@ord, [ @MUN{qw(A B)} ], 'da maior folha por aluno para a menor';
  ok((grep { $_->{codigo_ibge} eq $MUN{C} && $_->{matriculas} == 50 } @{ $j->{sem_folha} }), 'C entre as redes sem folha');
  ok $j->{cobertura}{redes_municipais} >= 3 && $j->{cobertura}{com_folha} >= 2, 'a cobertura conta as redes';
};

subtest '#677: o INSE das redes e o 1º quartil da UF' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->status_is(200)->tx->res->json;
  my %r = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  is [ @{ $j->{criterio_inse} }{qw(n p25 med)} ], [5, 4.2, 4.5], 'o 1º quartil e a mediana do INSE das 5 redes com INSE';
  is [ @{ $r{ $MUN{G} }{inse} }{qw(media escolas_com escolas)}, ${ $r{ $MUN{G} }{inse}{baixo} } ], [4.2, 1, 1, 1], 'G: INSE 4,2, no 1º quartil';
  is ${ $r{ $MUN{A} }{inse}{baixo} }, 0, 'A: 5,6, fora do 1º quartil';
  is [ @{ $r{ $MUN{B} }{inse} }{qw(media escolas_com escolas)} ], [undef, 0, 1], 'B: sem INSE, com a cobertura';
  ok !exists $r{ $MUN{B} }{inse}{baixo}, 'B: sem a marca';
  # #679: com INSE parecido, os grupos do porte (até a mediana 4,5: D, E e G; acima: A e F) têm menos de 5 redes
  is $j->{criterio_inse_parecido}, { mediana => 4.5, min_redes => 5 }, 'o grupo: a metade do INSE da UF e o mínimo';
  ok !defined $r{ $MUN{G} }{gasta_mais_entrega_menos_inse}{anos_iniciais}, 'G: grupo com 3 redes, sem a comparação';
  ok !defined $r{ $MUN{B} }{gasta_mais_entrega_menos_inse}{anos_iniciais}, 'B: sem INSE, sem a comparação';

};

subtest '#654: gasta mais e entrega menos que as semelhantes' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&porte=ate_5mil")->status_is(200)->tx->res->json;
  my %r = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  my @marc = sort grep { /^6006/ && ${ $r{$_}{gasta_mais_entrega_menos}{anos_iniciais} } } keys %r;
  is \@marc, [ $MUN{G} ], 'só G: folha 60 (3º quartil 35) e IDEB 4,0 (1º quartil 5,4)';
  is $r{ $MUN{G} }{ideb_vs_mediana_porte}{anos_iniciais}, -1.6, 'G: 1,6 abaixo da mediana do porte (5,6)';
  is ${ $r{ $MUN{G} }{gasta_mais_entrega_menos}{anos_finais} }, 0, 'sem IDEB dos anos finais, sem a marca';
  # #663: sem mês estimado, a declarada marca igual e a estimativa não é frágil
  is ${ $r{ $MUN{G} }{gasta_mais_entrega_menos_declarada}{anos_iniciais} }, 1, 'G: marcada também pela declarada';
  is ${ $r{ $MUN{G} }{estimativa_fragil} }, 0, 'G: sem mês estimado, não é frágil';
  is $j->{criterio_gasta}{fragil_min_peso}, 10, '#667: o corte da estimativa frágil, pelo peso';
  is $r{ $MUN{G} }{peso_estimativa}, 0, 'G: peso 0%';
  is [ @{ $j->{criterio_gasta}{portes}{ate_5mil}{folha_declarada} }{qw(n p75)} ], [5, 35], 'os quartis da declarada';
  # #671 (QG-15 da P5): os cortes publicados são os quartis das redes do porte (sem as de declaração parcial)
  my $tp = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->tx->res->json;
  for my $porte (sort keys %{ $tp->{criterio_gasta}{portes} }) {
    my @base = grep { $_->{porte} eq $porte && !$_->{declaracao_parcial} && defined $_->{folha_por_aluno} } @{ $tp->{redes} };
    my $q = $tp->{criterio_gasta}{portes}{$porte}{folha};
    is [ $q->{n}, $q->{p75} ], [ scalar @base, 0 + sprintf('%.2f', EduMaps::Model::Redes::_quantil(0.75, map { $_->{folha_por_aluno} } @base)) ],
       "$porte: o 3º quartil publicado é o das redes do porte";
  }
  # #668 (QG-14 da P5): a excluída pela estimativa sai pelo corte, não pela própria folha
  my $todas = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->tx->res->json;
  my @abaixo = grep { defined $_->{folha_por_aluno_declarada} && $_->{folha_por_aluno} < $_->{folha_por_aluno_declarada} } @{ $todas->{redes} };
  is scalar @abaixo, 0, 'a estimada de nenhuma rede fica abaixo da declarada';
  for my $r (grep { ${ $_->{gasta_mais_entrega_menos_declarada}{anos_iniciais} } && !${ $_->{gasta_mais_entrega_menos}{anos_iniciais} } } @{ $todas->{redes} }) {
    my $q = $todas->{criterio_gasta}{portes}{ $r->{porte} };
    ok $q->{folha}{p75} > $q->{folha_declarada}{p75}, "$r->{municipio}: excluída porque o corte subiu";
  }
  my $q = $j->{criterio_gasta}{portes}{ate_5mil};
  is [ $j->{criterio_gasta}{min_redes}, @{ $q->{folha} }{qw(n p25 med p75)} ], [5, 5, 25, 30, 35], 'os quartis da folha do porte';
  is [ @{ $q->{ideb}{anos_iniciais} }{qw(n p25 med p75)} ], [5, 5.4, 5.6, 5.8], 'os quartis do IDEB';
  my $b = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->tx->res->json;
  my ($rb) = grep { $_->{codigo_ibge} eq $MUN{B} } @{ $b->{redes} };
  is ${ $rb->{gasta_mais_entrega_menos}{anos_iniciais} }, 0, 'B: porte com menos de 5 redes, sem a marca';
};

subtest '#658: a folha estimada com os meses pela metade e os ausentes' => sub {
  my $R = 'EduMaps::Model::Redes';
  my %m = map { ($_ => 100) } 1 .. 11;
  $m{12} = 200;          # dezembro com o 13º, fora do mês típico
  $m{4} = 40;            # abril pela metade
  delete $m{6};          # junho sem registro
  my ($tot, $est) = $R->estimar_ano(\%m, [4]);
  is [ $tot, $est ], [100 * 9 + 40 + 200 + 60 + 100, [4, 6]], 'abril sobe 60 e junho entra com 100 (o mês típico)';
  my ($t2, $e2) = $R->estimar_ano({ 1 => 100, 2 => 100, 3 => 50 }, []);
  is [ $t2, $e2 ], [250, []], 'ano em curso: os meses depois do último declarado não entram';
  my ($t3) = $R->estimar_ano({ 1 => 100, 12 => 300 }, [1]);
  is $t3, undef, 'sem mês típico (só dezembro completo), sem estimativa';
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->tx->res->json;
  my ($a) = grep { $_->{codigo_ibge} eq $MUN{A} } @{ $j->{redes} };
  is [ @$a{qw(folha_por_aluno folha_por_aluno_declarada folha_total_estimada)}, $a->{meses_estimados} ], [30, 30, 1500, []],
     'A: um mês só, sem estimativa (a estimada é a declarada)';
};

subtest '#659: o painel da rede com a mesma folha por aluno da comparação' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->tx->res->json;
  for my $k (qw(A G)) {
    my ($c) = grep { $_->{codigo_ibge} eq $MUN{$k} } @{ $j->{redes} };
    my $p = $t->get_ok("/api/city/$MUN{$k}/finance?ano=$ANO")->status_is(200)->tx->res->json->{folha_por_aluno_rede};
    is [ @$p{qw(folha_por_aluno folha_por_aluno_declarada matriculas uf)} ],
       [ @$c{qw(folha_por_aluno folha_por_aluno_declarada matriculas)}, $UF ], "$k: o mesmo número no painel e na comparação";
    is [ $p->{peso_estimativa}, ${ $p->{estimativa_fragil} } ], [ $c->{peso_estimativa}, ${ $c->{estimativa_fragil} } ],
       "$k: #667, o mesmo peso e a mesma marca no painel";
  }
  my $p = $t->get_ok("/api/city/$MUN{A}/finance?ano=$ANO")->tx->res->json->{folha_por_aluno_rede};
  is [ @$p{qw(folha_total folha_por_aluno)} ], [1500, 30], 'A: a folha inteira (escola e Secretaria) por 50 matrículas';
};

subtest 'o filtro de porte' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&porte=20_50mil")->status_is(200)->tx->res->json;
  my @nossas = grep { /^600(64[89]|650)/ } map { $_->{codigo_ibge} } @{ $j->{redes} };
  is \@nossas, [ $MUN{B} ], 'só a rede B (30 mil habitantes)';
  ok !(grep { $_->{codigo_ibge} eq $MUN{C} } @{ $j->{sem_folha} }), 'C (8 mil) fora do porte';
  is $j->{porte}, '20_50mil', 'o porte devolvido';
  # #651: a mediana do porte é da UF inteira, com ou sem o filtro
  my ($b) = grep { $_->{codigo_ibge} eq $MUN{B} } @{ $j->{redes} };
  is $b->{declaracao_parcial}{razao}, 400, 'B continua marcada com o filtro';
};

subtest '#650: o critério com 10 redes ou mais e a nota do Fundeb' => sub {
  my %redes = map { ("c$_" => { razao => 10 + $_ }) } 1 .. 9;
  $redes{x} = { razao => 100 };
  my $med = EduMaps::Model::Redes::_mediana(map { $_->{razao} } values %redes);
  is $med, 15.5, 'a mediana de 10 redes';
  my $R = 'EduMaps::Model::Redes';
  is $R->parcial({ redes => \%redes, limite => 2.5 * $med, mediana => $med, base => 'uf', n => 10 }, 'x')->{razao},
     100, 'acima de 2,5x a mediana: marcada';
  is $R->parcial({ redes => \%redes, limite => 2.5 * $med }, 'c9'), undef, 'abaixo: sem a marca';
  # #664: a estimada acima de 100% com a declarada abaixo volta à declarada
  is [ $R->fundeb_parte(122.4, 98.0) ], [98.0, 122.4], 'estimada 122,4% descartada, vale a declarada';
  is [ $R->fundeb_parte(111.2, 102.4) ], [111.2, undef], 'as duas acima de 100%: fica a estimada (nota da declaração)';
  is [ $R->fundeb_parte(80, 75) ], [80, undef], 'abaixo de 100%: a estimada';
  is [ $R->fundeb_parte(undef, 75) ], [75, undef], 'sem estimada: a declarada';
  # #667: o peso da estimativa decide a marca, não os meses
  is [ map { $R->peso_estimativa(@$_) } [1000, 1000], [1182, 1000], [1101, 1000], [990, 1000], [100, undef] ],
     [0, 18.2, 10.1, 0, undef], 'o peso: o quanto a estimada soma à declarada';
  is [ map { ${ $R->estimativa_fragil($_) } } 0, 10, 10.1, 22.9, undef ], [0, 0, 1, 1, 0], 'frágil acima de 10%';
  my ($tab, $mt) = $R->estimar_ano({ (map { ($_ => 100) } 1 .. 6), (map { ($_ => 120) } 7 .. 12) }, [7 .. 12]);
  is [ scalar @$mt, ${ $R->estimativa_fragil($R->peso_estimativa($tab, 1320)) } ], [6, 0],
     '6 meses pela metade já acima do mês típico: peso 0, não é frágil';
  is [ map { EduMaps::Model::Redes->fundeb_nota($_) } 102.4, 49.9, 50, 100, undef ],
     ['acima_100', 'abaixo_50', undef, undef, undef], 'a nota do Fundeb';
};

subtest '#650: a marca no painel da rede' => sub {
  my $f = $t->get_ok("/api/city/$MUN{B}/finance?ano=$ANO")->status_is(200)->tx->res->json;
  is $f->{declaracao_parcial}{razao}, 400, 'B: a mesma marca no painel';
  my $fa = $t->get_ok("/api/city/$MUN{A}/finance?ano=$ANO")->status_is(200)->tx->res->json;
  is $fa->{declaracao_parcial}, undef, 'A: sem a marca';
};

subtest '#770 (DR-01): os mínimos legais de todas as redes da UF' => sub {
  plan skip_all => 'clean.siconfi_minimos_educacao ausente'
    unless $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_minimos_educacao')");
  my $m = $dbh->prepare(q{INSERT INTO clean.siconfi_minimos_educacao
    (ente, esfera, exercicio, bimestre, indicador, pct_aplicado, simplificado, dt_snapshot) VALUES (?, 'M', ?, ?, ?, ?, false, '2026-12-01')});
  # 2091 fechado: A abaixo no MDE, B na margem, C cumpre (e abaixo no Fundeb), D sem o MDE
  $m->execute($MUN{A}, 2091, 6, 'mde', 24.5);  $m->execute($MUN{A}, 2091, 6, 'fundeb_70', 75);
  $m->execute($MUN{B}, 2091, 6, 'mde', 25.4);  $m->execute($MUN{B}, 2091, 6, 'fundeb_70', 71.2);
  $m->execute($MUN{C}, 2091, 6, 'mde', 30);    $m->execute($MUN{C}, 2091, 6, 'fundeb_70', 65);
  $m->execute($MUN{D}, 2091, 6, 'mde', undef);
  # #778: E declarou o valor em reais no campo do percentual (fora do plausível)
  $m->execute($MUN{E}, 2091, 6, 'mde', 6297270.99);
  # 2092: só um ente fechado (uma carga em andamento): não vira o padrão
  $m->execute($MUN{A}, 2092, 6, 'mde', 26);
  # 2093: só o 3º bimestre (em curso): fora da lista
  $m->execute($MUN{A}, 2093, 3, 'mde', 10);

  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->status_is(200)->tx->res->json->{minimos};
  is $j->{exercicio}, 2091, 'o padrão: o último fechado com cobertura (2092 tem um ente só)';
  is $j->{exercicios}, [2092, 2091], 'só os exercícios fechados';
  my %todas = map { ($_->{codigo_ibge} => 1) } @{ $j->{redes} };
  is [ grep { !$todas{$_} } values %MUN ], [], 'todas as redes municipais da UF, com ou sem folha';
  is $j->{n_redes}, scalar @{ $j->{redes} }, 'n_redes conta a lista';
  is [ @{$j}{qw(n_declararam n_abaixo n_na_margem n_fora_do_plausivel)} ], [4, 2, 1, 1], 'cobertura e contagens (C abaixo no Fundeb; E fora do plausível, fora das contagens)';
  is $j->{metodo}, 'minimos-v3', 'o método';
  like $j->{aviso}, qr/Não é a verificação legal/, 'o aviso';
  my %R = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  is $R{ $MUN{A} }{mde}, { pct => 24.5, marca => 'abaixo' }, 'A abaixo';
  is $R{ $MUN{B} }{mde}, { pct => 25.4, marca => 'na_margem' }, 'B na margem (até 1 ponto)';
  is $R{ $MUN{C} }{fundeb_70}{marca}, 'abaixo', 'C abaixo no Fundeb 70%';
  is $R{ $MUN{D} }{mde}, { pct => undef, marca => 'nao_declarado' }, 'D: declarado nulo, nunca 0';
  is $R{ $MUN{E} }{mde}, { pct => 6297270.99, marca => 'fora_do_plausivel' }, '#778: E fora do plausível, com o valor visível';
  is $R{ $MUN{F} }{mde}{marca}, 'nao_declarado', 'F: sem linha também é não declarado';
  is $j->{faixa_plausivel}, { mde => [0, 60], fundeb_70 => [0, 150] }, '#778: a faixa na resposta';

  my $p = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&ano_minimos=2092")->tx->res->json->{minimos};
  is $p->{exercicio}, 2092, 'o exercício pedido';
  is $p->{n_declararam}, 1, 'com a cobertura dele';
  my $f = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&porte=20_50mil")->tx->res->json->{minimos};
  is [ map { $_->{codigo_ibge} } @{ $f->{redes} } ], [ $MUN{B} ], 'o filtro de porte vale na lista';
  $t->get_ok("/api/redes/comparar?uf=$UF&ano_minimos=20x1")->status_is(400);
};

subtest 'parâmetros inválidos' => sub {
  $t->get_ok('/api/redes/comparar?uf=XX')->status_is(400)->json_is('/erro', 'uf_invalida');
  $t->get_ok('/api/redes/comparar')->status_is(400);
  $t->get_ok("/api/redes/comparar?uf=$UF&porte=gigante")->status_is(400)->json_is('/erro', 'porte_invalido');
  $t->get_ok("/api/redes/comparar?uf=$UF&ano=25")->status_is(400)->json_is('/erro', 'ano_invalido');
};

subtest '#684: a entrega menor nas edições anteriores do IDEB' => sub {
  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO")->status_is(200)->tx->res->json;
  my %r = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  is $j->{criterio_persistencia}{edicoes}{anos_iniciais}, [ $ideb_ed - 6, $ideb_ed - 4, $ideb_ed - 2 ], 'as três edições anteriores, da mais antiga';
  is [ @{ $j->{criterio_persistencia} }{qw(min_edicoes min_redes)} ], [2, 5], 'o mínimo de edições e de redes';
  my $g = $r{ $MUN{G} }{ideb_anteriores}{anos_iniciais};
  is [ map { $_->{ano} } @$g ], [ $ideb_ed - 6, $ideb_ed - 4, $ideb_ed - 2 ], 'G: uma entrada por edição';
  is [ map { [ $_->{ideb}, $_->{escolas}, $_->{p25}, $_->{n}, defined $_->{abaixo} ? 0 + ${ $_->{abaixo} } : undef ] } @$g ],
     [ [3.9, 1, 4.45, 3, undef], [4.5, 1, 5, 5, 1], [4, 1, 5.4, 5, 1] ], 'G: o IDEB, o 1º quartil das redes do porte e a marca de cada edição';
  is ${ $r{ $MUN{G} }{entrega_persistente}{anos_iniciais} }, 1, 'G: abaixo nas duas edições comparáveis, persistente';
  my $a = $r{ $MUN{A} }{ideb_anteriores}{anos_iniciais};
  is [ map { defined $_->{abaixo} ? 0 + ${ $_->{abaixo} } : undef } @$a ], [undef, 0, 0], 'A: no corte não é abaixo';
  is ${ $r{ $MUN{A} }{entrega_persistente}{anos_iniciais} }, 0, 'A: não persistente';
  ok !defined $r{ $MUN{B} }{entrega_persistente}{anos_iniciais}, 'B: porte com menos de 5 redes, sem a leitura';
  is $r{ $MUN{B} }{ideb_anteriores}{anos_iniciais}[0]{ideb}, undef, 'B: sem nota nas edições anteriores';
  ok !defined $r{ $MUN{G} }{entrega_persistente}{anos_finais}, 'G: sem edições dos anos finais, sem a leitura';
};

# #723: o repasse federal por aluno de TODAS as redes da UF (com e sem folha)
# e a marca da Amazônia Legal. Ano 2096: nenhum outro teste usa, e o cache é
# por UF e ano.
subtest '#723: o repasse federal por aluno e a Amazônia Legal' => sub {
  plan skip_all => 'clean.amazonia_legal ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.amazonia_legal')");
  my $te = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                           VALUES (?, 'x', ?, ?, ?, ?, ?)});
  # A (50 alunos): 1.000 de PNAE e 500 de complementação do Fundeb; um snapshot antigo não conta
  $te->execute($MUN{A}, 'PNAE',   900, '2096-01-01', '2096-01-31', '2096-06-01');
  $te->execute($MUN{A}, 'PNAE',  1000, '2096-01-01', '2096-01-31', '2096-12-01');
  $te->execute($MUN{A}, 'FUNDEB', 500, '2096-02-01', '2096-02-28', '2096-12-01');
  # C (sem folha, 50 alunos): 250 de PNAE
  $te->execute($MUN{C}, 'PNAE',   250, '2096-03-01', '2096-03-31', '2096-12-01');
  # D e E (porte de A, 20 alunos): 600 de PNAE → 30 por aluno; três redes no porte
  $te->execute($MUN{$_}, 'PNAE',  600, '2096-03-01', '2096-03-31', '2096-12-01') for qw(D E);
  # #747: F e G (porte de A, 20 alunos, na Amazônia Legal): 900 → 45 por aluno
  $te->execute($MUN{$_}, 'PNAE',  900, '2096-03-01', '2096-03-31', '2096-12-01') for qw(F G);
  $dbh->do(q{INSERT INTO clean.amazonia_legal (codigo_ibge, sigla_uf, edicao) VALUES (?, 'AC', 2024), (?, 'AC', 2024), (?, 'AC', 2024), (?, 'AC', 2024)},
           {}, $MUN{A}, $MUN{C}, $MUN{F}, $MUN{G});

  my $j = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&ano_repasse=2096")->status_is(200)->tx->res->json;
  my $rep = $j->{repasse};
  is $rep->{ano}, 2096, 'o ano do repasse';
  my %r = map { ($_->{codigo_ibge} => $_) } grep { exists $MUN{ substr($_->{municipio}, -1) } } @{ $rep->{redes} };
  is scalar(keys %r), 7, 'todas as redes de teste, com e sem folha';
  is $r{ $MUN{A} }{repasse_total}, 1500, 'A: o snapshot mais recente (1.000 + 500)';
  is $r{ $MUN{A} }{repasse_por_aluno}, 30, 'A: 1.500 / 50 alunos';
  is $r{ $MUN{A} }{complementacao_fundeb_por_aluno}, 10, 'A: a complementação, 500 / 50';
  ok defined $r{ $MUN{A} }{folha_por_aluno}, 'A: a folha por aluno ao lado';
  is $r{ $MUN{C} }{repasse_por_aluno}, 5, 'C: sem folha, mas com repasse';
  is $r{ $MUN{C} }{folha_por_aluno}, undef, 'C: a folha nula, não zero';
  is $r{ $MUN{C} }{complementacao_fundeb_por_aluno}, 0, 'C: com repasse e sem complementação: 0';
  is $r{ $MUN{B} }{repasse_por_aluno}, undef, 'B: sem repasse no ano: nulo';
  ok ${ $r{ $MUN{A} }{amazonia_legal} }, 'A na Amazônia Legal';
  ok !${ $r{ $MUN{B} }{amazonia_legal} }, 'B fora';
  is $r{ $MUN{A} }{repasse_vs_mediana_porte}, 0, 'A na mediana do porte (A, D e E com 30, F e G com 45 por aluno)';
  is $r{ $MUN{C} }{repasse_vs_mediana_porte}, undef, 'C: sozinha no porte, sem comparação consigo mesma';
  my ($porte_a) = map { $_->{porte} } grep { $_->{codigo_ibge} eq $MUN{A} } @{ $rep->{redes} };
  is $rep->{medianas_porte}{$porte_a}{n}, 5, 'a mediana do porte com as cinco redes com repasse';
  # #747: dentro × fora da Amazônia Legal
  my ($pa) = grep { $_->{porte} eq $porte_a } @{ $rep->{amazonia_por_porte} };
  is [ $pa->{dentro}{n}, $pa->{dentro}{repasse_por_aluno} ], [ 3, 45 ], 'dentro: A, F e G; mediana 45';
  is [ $pa->{fora}{n}, $pa->{fora}{repasse_por_aluno} ], [ 2, undef ], 'fora: D e E, poucas redes, sem mediana';
  like $rep->{denominador}, qr/sem as creches e pré-escolas conveniadas/, 'o denominador dito';
  is $rep->{min_redes_mediana}, 3, 'o mínimo de redes para comparar';
  my %f = map { ($_->{codigo_ibge} => $_) } @{ $j->{redes} };
  ok ${ $f{ $MUN{A} }{amazonia_legal} }, 'a marca também na tabela da folha';
  is $rep->{amazonia_legal_edicao}, 2024, 'a edição da lista do IBGE';
  $t->get_ok("/api/redes/comparar?uf=$UF&ano_repasse=96")->status_is(400)->json_is('/erro', 'ano_invalido');
};

# #772 (DR-03): os programas contínuos sem registro num ano, rede a rede.
# Anos 2095 e 2097: nenhum outro teste usa; o cache é por UF e ano.
subtest '#772: a lista dos programas sem registro na UF' => sub {
  my $te = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                           VALUES (?, 'x', ?, 100, ?, ?, '2097-12-01')});
  # B: PNAE em 2095 e 2097, sem 2096 -> lacuna; Proinfância também, mas é esporádico -> não
  for my $p (qw(PNAE PROINFANCIA)) {
    $te->execute($MUN{B}, $p, "$_-03-01", "$_-03-31") for 2095, 2097;
  }
  my $rep = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&ano_repasse=2097")->status_is(200)->tx->res->json->{repasse};
  my @b = grep { $_->{codigo_ibge} eq $MUN{B} } @{ $rep->{lacunas} };
  is [ map { [ $_->{programa}, $_->{ano} ] } @b ], [ [ 'PNAE', 2096 ] ], 'só o programa contínuo, no ano entre dois com registro';
  is $b[0]{rotulo}, 'Alimentação escolar (PNAE)', 'com o rótulo';
  is $b[0]{municipio}, 'Rede Teste B', 'e o município';
  like $rep->{texto_lacuna}, qr/suspensão do repasse pelo FNDE/, 'o texto da causa provável';
  my $f = $t->get_ok("/api/redes/comparar?uf=$UF&ano=$ANO&ano_repasse=2097&porte=ate_5mil")->tx->res->json->{repasse};
  ok !(grep { $_->{codigo_ibge} eq $MUN{B} } @{ $f->{lacunas} }), 'o filtro de porte vale (B não é até 5 mil)';
};

done_testing;
