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

subtest 'a decomposição bate com o IDEB publicado (o arredondamento do INEP)' => sub {
  my ($n, $fora) = $dbh->selectrow_array(<<~'SQL');
    SELECT count(*), count(*) FILTER (WHERE abs(nota_media * indicador_rendimento - ideb_observado) > 0.06)
      FROM clean.ideb_notas_escolas
     WHERE nota_media IS NOT NULL AND indicador_rendimento IS NOT NULL AND ideb_observado IS NOT NULL
    SQL
  ok $n > 0, "as linhas com N, P e IDEB ($n)";
  is $fora, 0, 'N × P a até 0,06 do IDEB (a N guardada tem duas casas)';
  my ($sem_p) = $dbh->selectrow_array('SELECT count(*) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL AND indicador_rendimento IS NULL');
  is $sem_p, 0, 'todo IDEB tem o rendimento';
};

my %E   = (alvo => '60871001', b => '60871002', c => '60871003', d => '60871004');
my $MUN = 9987101;
my $limpar = sub { $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', undef, [ values %E ]) };
$limpar->();
END { $limpar->() if $dbh }

subtest 'para a escola: a mediana, as semelhantes e o sem SAEB' => sub {
  my $ins = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa,
                            nota_media, indicador_rendimento, ideb_observado) VALUES (?, 'ZZ', ?, 'Vila 871', ?, 'Municipal', ?, ?, ?, ?, ?)});
  $ins->execute($E{alvo}, $MUN, 'Alvo', 2093, 'fundamental_i', 5.8, 0.85, 4.9);
  $ins->execute($E{alvo}, $MUN, 'Alvo', 2095, 'fundamental_i', undef, 0.9, undef);
  $ins->execute($E{b}, $MUN, 'B', 2093, 'fundamental_i', 5.0, 0.98, 4.9);
  $ins->execute($E{c}, $MUN, 'C', 2093, 'fundamental_i', 5.5, 0.97, 5.3);
  $ins->execute($E{d}, $MUN, 'D', 2093, 'fundamental_i', 6.2, 0.99, 6.1);
  my $r = $M->para_escola($dbh, $E{alvo}, [ $E{c}, $E{d} ]);
  is $r->{versao}, 'ideb-decomposto-v1', 'a versão';
  my ($ai) = @{ $r->{etapas} };
  is [ @$ai{qw(etapa ano caso)} ], [ 'fundamental_i', 2093, 'fluxo' ], 'a última edição com IDEB, e o fluxo pesa';
  is $ai->{municipio}{escolas}, 4, 'a mediana das 4 escolas municipais';
  is $ai->{municipio}{n}, 5.65, '…a nota padronizada mediana';
  is [ map { $_->{nome} } @{ $ai->{semelhantes} } ], [qw(D C)], 'as semelhantes, pelo IDEB';
  like $ai->{sem_saeb}{frase}, qr/^Em 2095 não há o IDEB de anos iniciais \(sem o SAEB da escola\): o rendimento foi 0,90\.$/, 'a edição sem SAEB';
  is $M->para_escola($dbh, '60871999')->{etapas}, [], 'a escola sem IDEB: nada';
};

done_testing;
