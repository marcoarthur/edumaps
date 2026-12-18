use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use lib 't/lib';
use EduMaps::Model::IdebDecomposto;

# #871: onde o IDEB perde. IDEB = N × P (Fernandes, 2007). O fluxo tira
# N × (1 − P); o caso separa o aprendizado, o fluxo e os dois.

my $M = 'EduMaps::Model::IdebDecomposto';

subtest 'a decomposição e o caso' => sub {
  my $d = $M->decompor(4.53, 0.986353, 4.5);
  is $d->{sem_fluxo}, 4.53, 'sem reprovação nem abandono, o IDEB seria N';
  ok abs($d->{perda_fluxo} - 0.0618) < 0.001, 'o fluxo tira N × (1 − P)';
  is $M->caso($d, 5.67), 'aprendizado', 'fluxo alto, IDEB baixo: aprendizado';
  my $f = $M->decompor(5.8, 0.85, 4.9);
  is $M->caso($f, 5.5), 'fluxo', 'N na mediana ou acima e o fluxo pesa: fluxo';
  is $M->caso($f, 6.0), 'os_dois', 'N abaixo e o fluxo pesa: os dois';
  is $M->caso($f), 'fluxo', 'sem a mediana do município: fluxo';
  is $M->decompor(undef, 0.9, undef), undef, 'sem o SAEB: não decompõe';
};

subtest '#881: a conta da variação e a frase da série' => sub {
  my $c = $M->contribuicoes(4.0, 0.8, 5.0, 0.9);
  ok abs($c->{nota} + $c->{rendimento} - (5.0 * 0.9 - 4.0 * 0.8)) < 1e-9, 'as duas partes somam a variação de N × P (exata)';
  is $M->frase_serie([ { ano => 2019, n => 4.0, p => 0.8 }, { ano => 2023, n => 4.1, p => 0.99 } ]),
    'De 2019 a 2023, a escola foi de 4,00 para 4,10 na nota padronizada e de 0,80 para 0,99 no rendimento. Na conta do IDEB (N × P), a nota mudou o índice em +0,1 e o rendimento em +0,8: a variação veio mais do rendimento (a aprovação).',
    'a alta que veio da aprovação';
  like $M->frase_serie([ { ano => 2019, n => 5.31, p => 0.99 }, { ano => 2023, n => 4.53, p => 0.99 } ]), qr/a nota mudou o índice em −0,8 .* veio mais da nota/, 'a queda da nota, com o sinal';
  like $M->frase_serie([ { ano => 2019, n => 5.0, p => 0.9 }, { ano => 2023, n => 5.02, p => 0.9 } ]), qr/quase não mudaram o índice\.$/, 'quase igual';
  is $M->frase_serie([ { ano => 2023, n => 5, p => 1 } ]), undef, 'uma edição só: sem frase';
};

subtest 'as frases' => sub {
  my $m = { escolas => 456, n => 5.67, rede => 'Municipal' };
  is $M->frase('fundamental_i', 2023, $M->decompor(4.53, 0.986353, 4.5), 'aprendizado', $m),
    'IDEB de anos iniciais em 2023: 4,5. O fluxo tira só 0,1 ponto: quase todos são aprovados (rendimento 0,99). O IDEB é quase todo aprendizado: a nota padronizada do SAEB é 4,53, abaixo da mediana das 456 escolas municipais do município (5,67).',
    'o aprendizado (o caso do diretor, 35053454)';
  like $M->frase('fundamental_ii', 2019, $M->decompor(5.8, 0.85, 4.9), 'fluxo', { %$m, n => 5.5 }),
    qr/^IDEB de anos finais em 2019: 4,9\. A reprovação ou o abandono tiram 0,9 ponto \(rendimento 0,85\): sem eles, o IDEB seria 5,8\. O aprendizado \(nota padronizada 5,80\) está na ou acima da mediana/, 'o fluxo';
  like $M->frase('ensino_medio', 2023, $M->decompor(3.0, 0.8, 2.4), 'os_dois', { %$m, n => 4.0, rede => 'Estadual' }),
    qr/O IDEB perde nos dois: a reprovação ou o abandono tiram 0,6 ponto .* está abaixo da mediana das 456 escolas estaduais do município \(4,00\)\.$/, 'os dois';
  like $M->frase('fundamental_i', 2023, $M->decompor(5.0, 0.9, 4.5), 'fluxo'), qr/está sem a comparação com o município\.$/, 'sem a mediana';
  like $M->frase('fundamental_i', 2023, $M->decompor(6.0, 0.75, 4.5), 'fluxo'), qr/tiram 1,5 pontos/, 'o plural';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('indicador_rendimento ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT 1 FROM information_schema.columns WHERE table_schema = 'clean' AND table_name = 'ideb_notas_escolas' AND column_name = 'indicador_rendimento'});

# Só as escolas reais: o INEP começa pelo código de uma UF (11 a 53). Os
# outros testes gravam IDEB sem rendimento em INEPs de teste (prefixo 60, que
# não é UF) e, com -j4, essas linhas aparecem no meio desta conferência.
my $REAIS = q{id_escola::text ~ '^(1[1-7]|2[1-9]|3[1-5]|4[1-3]|5[0-3])[0-9]{6}$'};

subtest 'a decomposição bate com o IDEB publicado (o arredondamento do INEP)' => sub {
  my ($n, $fora) = $dbh->selectrow_array(<<~"SQL");
    SELECT count(*), count(*) FILTER (WHERE abs(nota_media * indicador_rendimento - ideb_observado) > 0.06)
      FROM clean.ideb_notas_escolas
     WHERE nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL AND ideb_observado IS NOT NULL AND $REAIS
    SQL
  ok $n > 0, "as linhas com N, P e IDEB ($n)";
  is $fora, 0, 'N × P a até 0,06 do IDEB (a N guardada tem duas casas)';
  my ($sem_p) = $dbh->selectrow_array("SELECT count(*) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL AND indicador_rendimento IS NULL AND $REAIS");
  is $sem_p, 0, 'todo IDEB tem o rendimento';
};

my %E   = (alvo => '60871001', b => '60871002', c => '60871003', d => '60871004');
my $MUN = 9987101;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', undef, [ values %E ]);
  $dbh->do('DELETE FROM clean.ideb_redes WHERE codigo_ibge = ?', undef, $MUN);
};
$limpar->();
END { $limpar->() if $dbh }

subtest 'para a escola: a mediana, as semelhantes e o sem SAEB' => sub {
  my $ins = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa,
                            nota_media, indicador_rendimento, ideb_observado) VALUES (?, 'ZZ', ?, 'Vila 871', ?, 'Municipal', ?, ?, ?, ?, ?)});
  $ins->execute($E{alvo}, $MUN, 'Alvo', 2019, 'fundamental_i', 5.0, 0.8, 4.0);
  $ins->execute($E{alvo}, $MUN, 'Alvo', 2021, 'fundamental_i', 5.8, 0.85, 4.9);
  $ins->execute($E{alvo}, $MUN, 'Alvo', 2023, 'fundamental_i', undef, 0.9, undef);
  $ins->execute($E{b}, $MUN, 'B', 2021, 'fundamental_i', 5.0, 0.98, 4.9);
  $ins->execute($E{c}, $MUN, 'C', 2021, 'fundamental_i', 5.5, 0.97, 5.3);
  $ins->execute($E{d}, $MUN, 'D', 2021, 'fundamental_i', 6.2, 0.99, 6.1);
  my $r = $M->para_escola($dbh, $E{alvo}, [ $E{c}, $E{d} ]);
  is $r->{versao}, 'ideb-decomposto-v2', 'a versão';
  my ($ai) = @{ $r->{etapas} };
  is [ @$ai{qw(etapa ano caso)} ], [ 'fundamental_i', 2021, 'fluxo' ], 'a última edição com IDEB, e o fluxo pesa';
  is [ map { $_->{ano} } @{ $ai->{serie} } ], [ 2019, 2021 ], '#881: a série de N e P';
  like $ai->{frase_serie}, qr/^De 2019 a 2021, a escola foi de 5,00 para 5,80/, '…e a frase';
  is $ai->{municipio}{escolas}, 4, 'a mediana das 4 escolas municipais';
  is $ai->{municipio}{n}, 5.65, '…a nota padronizada mediana';
  is [ map { $_->{nome} } @{ $ai->{semelhantes} } ], [qw(D C)], 'as semelhantes, pelo IDEB';
  like $ai->{sem_saeb}{frase}, qr/^Em 2023 não há o IDEB de anos iniciais \(sem o SAEB da escola\): o rendimento foi 0,90\.$/, 'a edição sem SAEB';
  is $M->para_escola($dbh, '60871999')->{etapas}, [], 'a escola sem IDEB: nada';

  # #880: a rede (as quatro escolas do município de teste)
  my $r2 = $M->para_rede($dbh, $MUN, 'anos_iniciais');
  is [ @$r2{qw(ano sem_decompor)} ], [ 2021, 0 ], 'a última edição decomposta da rede';
  is $r2->{contagem}, { fluxo => 1, aprendizado => 3, os_dois => 0 }, 'as escolas por caso';
  is $r2->{escolas}[0]{nome}, 'Alvo', 'a ordem: o fluxo que mais tira primeiro';
  like $r2->{frase}, qr/^Nos anos iniciais de 2021, 4 escolas municipais com o IDEB decomposto: o fluxo .* tira 0,3 ponto ou mais em 1\. Nas outras 3/, 'a frase da rede';
  # sem o IDEB oficial da rede (o INEP não divulga): a reserva das medianas
  is $r2->{serie}{origem}, 'mediana_escolas', '#928: sem o oficial, a série das medianas';
  is [ map { [ $_->{ano}, $_->{escolas} ] } @{ $r2->{serie}{edicoes} } ], [ [ 2019, 1 ], [ 2021, 4 ] ], '#881: a série das medianas, com as escolas';
  like $r2->{serie}{aviso}, qr/de 1 a 4/, '…e o aviso da composição';

  # #928 (CR-01): com o oficial, a série é a da rede (N, P e o IDEB do INEP)
  my $insr = $dbh->prepare(q{INSERT INTO clean.ideb_redes (codigo_ibge, sg_uf, rede, etapa, ano, nota_media, indicador_rendimento, ideb_observado)
                             VALUES (?, 'ZZ', 'municipal', 'fundamental_i', ?, ?, ?, ?)});
  $insr->execute($MUN, 2017, 4.8, 0.95, 4.6);   # edição sem escola na base: entra pelo oficial
  $insr->execute($MUN, 2019, 5.1, 0.9, 4.6);
  $insr->execute($MUN, 2021, 5.6, 0.95, 5.3);
  $dbh->do(q{INSERT INTO clean.ideb_redes (codigo_ibge, sg_uf, rede, etapa, ano, indicador_rendimento) VALUES (?, 'ZZ', 'municipal', 'fundamental_i', 2023, 0.97)}, undef, $MUN);
  my $s = $M->para_rede($dbh, $MUN, 'anos_iniciais')->{serie};
  is $s->{origem}, 'inep', 'a origem';
  is [ map { [ @$_{qw(ano n p ideb)} ] } @{ $s->{edicoes} } ], [ [ 2017, 4.8, 0.95, 4.6 ], [ 2019, 5.1, 0.9, 4.6 ], [ 2021, 5.6, 0.95, 5.3 ] ],
     'as edições com N, P e IDEB oficiais (2023, sem a nota, fica de fora)';
  like $s->{frase}, qr/^De 2017 a 2021, a rede municipal foi de 4,80 para 5,60 na nota padronizada/, 'a frase fala da rede';
  ok !exists $s->{aviso}, 'sem o aviso de composição';
  ok !exists $s->{edicoes}[0]{escolas}, '…nem a contagem de escolas';
  $t->get_ok("/api/redes/$MUN/ideb-decomposto?etapa=anos_iniciais")->status_is(200)->json_is('/serie/origem', 'inep');
  is $M->para_rede($dbh, $MUN, 'anos_finais'), undef, 'sem IDEB na etapa: nada';

  # #882: entre as redes (a UF de teste, mínimo baixado para o teste)
  local $EduMaps::Model::IdebDecomposto::MIN_REDE = 4;
  my $e = $M->entre_redes($dbh, 'anos_iniciais', 'ZZ', ano => 2021);
  is $e->{n_redes}, 1, 'a rede de teste entra com 4 escolas';
  is $e->{redes}[0]{escolas_fluxo}, 1, '…com 1 escola onde o fluxo pesa';
  like $e->{frase}, qr/em 0 das 1 redes municipais de ZZ com 4 escolas ou mais/, 'a frase';

  $t->get_ok("/api/redes/$MUN/ideb-decomposto?etapa=anos_iniciais")->status_is(200)->json_is('/contagem/fluxo', 1);
  $t->get_ok("/api/redes/$MUN/ideb-decomposto?etapa=anos_finais")->status_is(404);
  $t->get_ok("/api/redes/$MUN/ideb-decomposto?rede=privada")->status_is(400);
  $t->get_ok('/api/ideb-decomposto/redes?etapa=anos_finais&uf=ZZ')->status_is(200)->json_is('/n_redes', 0);
  $t->get_ok('/api/ideb-decomposto/redes?etapa=medio')->status_is(400);
  $t->get_ok('/api/ideb-decomposto/redes?uf=sp')->status_is(400);
};

done_testing;
