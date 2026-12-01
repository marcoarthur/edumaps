# t/04-api/network/contexto_ideb.t
# #691 (épico #689): o que pesa no IDEB da rede. A síntese de correlações
# dentro da rede municipal (Spearman, intervalo por bootstrap, tipo e
# direção esperada), a rede pequena sem coeficiente e o 404.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::ContextoIdeb;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'analytics.escola_territorio ausente'
  unless $dbh->selectrow_array("SELECT to_regclass('analytics.escola_territorio')");

my $C = 'EduMaps::Model::ContextoIdeb';
my $UF = 'ZZ';                 # UF fictícia: a edição do IDEB é só destas escolas
my $MUN = '6006910';           # rede com 16 escolas
my $PEQ = '6006920';           # rede com 3 escolas
my $INEP_BASE = '60069100';    # 60069101..60069116 e 60069201..60069203
my $ED = 2023;
my ($CENSO) = $dbh->selectrow_array('SELECT coalesce(max(nu_ano_censo), 2025) FROM clean.censo_escolas');
my @GRANDE = map { sprintf '600691%02d', $_ } 1 .. 16;
my @PEQUENA = map { sprintf '600692%02d', $_ } 1 .. 3;

sub limpar {
  for my $i (@GRANDE, @PEQUENA) {
    $dbh->do("DELETE FROM $_ WHERE co_entidade = ?", {}, $i) for qw(analytics.escola_territorio clean.censo_escolas);
    $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ?', {}, $i);
    $dbh->do('DELETE FROM clean.inse WHERE id_escola = ?', {}, $i);
    $dbh->do('DELETE FROM clean.inep_distorcao_escola WHERE cod_inep = ?', {}, $i);
  }
}
limpar();
END { limpar() if $dbh }

# Grande: IDEB 4,1..5,6 (sobe com i); renda sobe com i (positiva perfeita);
# % pretos cai com i (negativa perfeita); distorção embaralhada (nula).
my @DIST = (9, 3, 14, 6, 1, 12, 8, 16, 4, 11, 2, 15, 7, 13, 5, 10);
my $esc = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, sg_uf, tp_situacao_funcionamento)
                          VALUES (?, ?, ?, 3, ?, ?, 1)});
my $ideb = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado) VALUES (?, ?, ?, 'Municipal', ?, 'fundamental_i', ?)});
my $ter = $dbh->prepare(q{INSERT INTO analytics.escola_territorio (co_entidade, nu_ano_censo, codigo_ibge, codigo_setor, renda_media, pct_preta) VALUES (?, ?, ?, 'TST691', ?, ?)});
my $dis = $dbh->prepare(q{INSERT INTO clean.inep_distorcao_escola (cod_inep, ano, etapa, distorcao, carregado_em) VALUES (?, ?, 'ai', ?, now())});
for my $k (0 .. $#GRANDE) {
  my ($i, $inep) = ($k + 1, $GRANDE[$k]);
  $esc->execute($CENSO, $inep, "Escola $i", $MUN, $UF);
  $ideb->execute($inep, $UF, $MUN, $ED, 4 + $i / 10);
  $ter->execute($inep, $CENSO, $MUN, 1000 + 100 * $i, 0.5 - 0.02 * $i);
  $dis->execute($inep, $ED, $DIST[$k]);
}
for my $k (0 .. $#PEQUENA) {
  $esc->execute($CENSO, $PEQUENA[$k], "Escola P$k", $PEQ, $UF);
  $ideb->execute($PEQUENA[$k], $UF, $PEQ, $ED, 5 + $k / 10);
}

subtest 'estatística' => sub {
  is [ $C->can('postos')->(10, 20, 20, 30) ], [1, 2.5, 2.5, 4], 'postos médios nos empates';
  is $C->can('spearman')->([1, 2, 3, 4], [10, 20, 30, 40]), 1, 'Spearman de relação monótona é 1';
  my @a = (1 .. 20); my @b = reverse 1 .. 20;
  is $C->can('intervalo')->(\@a, \@a, 42, 200), $C->can('intervalo')->(\@a, \@a, 42, 200), 'o bootstrap se repete com a mesma semente';
  is $C->can('forca')->(-0.55), 'forte', 'a força pelo valor absoluto';
};

subtest 'a síntese da rede' => sub {
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb?etapa=anos_iniciais")->status_is(200)->tx->res->json;
  is [ @$j{qw(n_escolas min_escolas versao)} ], [16, 15, 'contexto-v2'], 'as 16 escolas, o mínimo e a versão';
  is ${ $j->{rede_pequena} }, 0, 'não é rede pequena';
  is $j->{anos}{ideb}, $ED, 'a edição do IDEB';
  my %f = map { ($_->{id} => $_) } @{ $j->{fatores} };
  is [ @{ $f{renda_media} }{qw(tipo rho forca)} ], ['positiva', 1, 'forte'], 'renda: positiva perfeita';
  is ${ $f{renda_media}{confirma} }, 1, 'renda: confirma a literatura';
  is [ @{ $f{pct_preta} }{qw(tipo rho)} ], ['negativa', -1], '% pretos: negativa perfeita';
  is $f{distorcao}{tipo}, 'nula', 'distorção embaralhada: nula (o intervalo cruza o zero)';
  is $f{distorcao}{ano}, $ED, 'distorção do ano da edição';
  is $f{inse}{tipo}, 'sem_dado', 'sem INSE: sem dado, sem coeficiente';
  is $f{ird}{tipo}, 'a_carregar', 'IRD: dado a carregar (#698)';
  like $j->{leitura}, qr/acompanha o território e o perfil dos alunos/, 'a frase de leitura';
  ok scalar(@{ $j->{avisos} }) >= 2, 'os avisos (causa, falácia ecológica)';
};

subtest 'rede pequena, etapa inválida e 404' => sub {
  my $p = $t->get_ok("/api/redes/$PEQ/contexto-ideb")->status_is(200)->tx->res->json;
  is [ ${ $p->{rede_pequena} }, scalar @{ $p->{fatores} } ], [1, 0], 'rede pequena: sem coeficiente';
  like $p->{leitura}, qr/Rede pequena demais para esta leitura: 3 escolas/, 'a frase da rede pequena';
  $t->get_ok("/api/redes/$MUN/contexto-ideb?etapa=medio")->status_is(400)->json_is('/erro', 'etapa_invalida');
  $t->get_ok('/api/redes/6006999/contexto-ideb')->status_is(404);
  $t->get_ok('/api/redes/123/contexto-ideb')->status_is(404);
  # #693: o mapa da rede, os parâmetros
  $t->get_ok("/api/redes/$MUN/territorio?indicador=xx")->status_is(400)->json_is('/erro', 'indicador_invalido');
  $t->get_ok("/api/redes/$MUN/territorio?etapa=medio")->status_is(400)->json_is('/erro', 'etapa_invalida');
  $t->get_ok('/api/redes/6006999/territorio')->status_is(404);
  $t->get_ok("/api/redes/$MUN/territorio")->status_is(200)->json_is('/resumo/media_ou_acima', 8)->json_is('/resumo/abaixo', 8);
};

done_testing;
