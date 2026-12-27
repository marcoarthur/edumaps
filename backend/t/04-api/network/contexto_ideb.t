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
my $OPO = '6006940';           # #695: rede com a renda no sentido oposto
my @OPOSTA = map { sprintf '600694%02d', $_ } 1 .. 16;
my @ESTADUAL = map { sprintf '600695%02d', $_ } 1 .. 16;   # #826: a rede estadual de $MUN

sub limpar {
  $dbh->do('DELETE FROM analytics.contexto_ideb_redes WHERE codigo_ibge = ANY(?)', {}, [$MUN, $PEQ, $OPO]);
  $dbh->do(q{DELETE FROM analytics.analysis_cache WHERE analysis = 'contexto_ideb_fatores' AND params->>'semente' LIKE '60069%'});   # #1082
  for my $i (@GRANDE, @PEQUENA, @OPOSTA, @ESTADUAL) {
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
# #695: a rede oposta: o IDEB sobe e a renda desce (sinal contrário ao esperado)
for my $k (0 .. $#OPOSTA) {
  my ($i, $inep) = ($k + 1, $OPOSTA[$k]);
  $esc->execute($CENSO, $inep, "Escola O$i", $OPO, $UF);
  $ideb->execute($inep, $UF, $OPO, $ED, 4 + $i / 10);
  $ter->execute($inep, $CENSO, $OPO, 3000 - 100 * $i, 0.1 + 0.01 * $i);
}
# #826: a rede estadual do mesmo município, no ensino médio: o IDEB cai com
# a renda (negativa perfeita), e a distorção do médio sobe com o IDEB.
my $esc_est = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, sg_uf, tp_situacao_funcionamento)
                              VALUES (?, ?, ?, 2, ?, ?, 1)});
my $ideb_est = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado) VALUES (?, ?, ?, 'Estadual', ?, 'ensino_medio', ?)});
my $dis_em = $dbh->prepare(q{INSERT INTO clean.inep_distorcao_escola (cod_inep, ano, etapa, distorcao, carregado_em) VALUES (?, ?, 'em', ?, now())});
for my $k (0 .. $#ESTADUAL) {
  my ($i, $inep) = ($k + 1, $ESTADUAL[$k]);
  $esc_est->execute($CENSO, $inep, "Escola Estadual $i", $MUN, $UF);
  $ideb_est->execute($inep, $UF, $MUN, $ED, 3 + $i / 10);
  $ter->execute($inep, $CENSO, $MUN, 3000 - 100 * $i, 0.2);
  $dis_em->execute($inep, $ED, 10 + $i);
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
  is [ @$j{qw(n_escolas min_escolas versao rede)} ], [16, 15, 'contexto-v4', 'municipal'], 'as 16 escolas, o mínimo, a versão e a rede';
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

subtest '#707: a correlação parcial controlando o INSE' => sub {
  # z = 1..30; y e x = z mais desvios independentes: ρ(x,y) alto só por z
  my @z = (1 .. 30);
  my @e1 = map { ((($_ * 7) % 11) - 5) } 1 .. 30;
  my @e2 = map { ((($_ * 5) % 13) - 6) } 1 .. 30;
  my @y = map { $z[$_] + $e1[$_] } 0 .. 29;
  my @x = map { $z[$_] + $e2[$_] } 0 .. 29;
  my ($rx, $ry, $rz) = map { [ $C->can('postos')->(@$_) ] } \@x, \@y, \@z;
  my $rho = $C->can('pearson')->($rx, $ry);
  my $p = $C->can('parcial')->($rx, $ry, $rz);
  ok $rho > 0.6, "ρ simples alto por meio de z ($rho)";
  ok abs($p) < 0.35, "a parcial perto de zero ($p)";
  is $C->can('parcial')->($rx, $rx, $rz), 1, 'x igual a y: parcial 1';
  is $C->can('intervalo_parcial')->($rx, $ry, $rz, 9, 100), $C->can('intervalo_parcial')->($rx, $ry, $rz, 9, 100), 'o bootstrap se repete';
  # a frase: o território que some com o INSE e a distorção que resiste
  my $f = [
    { id => 'renda_media', grupo => 'territorio', rotulo => 'Renda média do responsável no setor', tipo => 'positiva', rho => 0.47, confirma => \1, parcial => { tipo => 'some' } },
    { id => 'inse', grupo => 'alunos', rotulo => 'Nível socioeconômico (INSE) da escola', tipo => 'positiva', rho => 0.77, confirma => \1 },
    { id => 'distorcao', grupo => 'alunos', rotulo => 'Distorção idade-série da etapa', tipo => 'negativa', rho => -0.55, confirma => \1, parcial => { tipo => 'resiste' } },
    { id => 'infraestrutura', grupo => 'gestao', rotulo => 'Infraestrutura (parte de 5 itens)', tipo => 'nula', rho => 0.02, parcial => { tipo => 'nula_antes' } },
  ];
  my $l = $C->can("leitura")->($f);
  like $l, qr/acompanha o perfil dos alunos e o território, que andam juntos com o nível socioeconômico/, 'a primeira frase não separa o território que some';
  like $l, qr/Com o nível socioeconômico \(INSE\) na conta, renda média do responsável no setor deixa de acompanhar o IDEB; distorção idade-série da etapa continua\./, 'a segunda frase';
  # na API: a rede de fixture sem INSE não tem a parcial (sem dado)
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb")->status_is(200)->tx->res->json;
  my %g = map { ($_->{id} => $_) } @{ $j->{fatores} };
  is $g{renda_media}{parcial}{tipo}, 'sem_dado', 'sem INSE nas escolas: a parcial sem dado';
  ok !exists $g{inse}{parcial}, 'o próprio INSE não tem parcial';
};

subtest '#706: o aviso sobre a variável racial' => sub {
  my $av = $C->can('aviso_cor');
  my $F = sub (%o) { { id => $o{id}, grupo => 'territorio', rotulo => $o{id}, tipo => $o{tipo} // 'negativa', rho => $o{rho}, ($o{parcial} ? (parcial => { tipo => $o{parcial} }) : ()) } };
  my $inse = { id => 'inse', grupo => 'alunos', rotulo => 'INSE', tipo => 'positiva', rho => 0.77 };
  like $av->([ $inse, $F->(id => 'pct_preta', rho => -0.71, parcial => 'some') ]),
    qr/^A cor mede a desigualdade do território e da matrícula, não um atributo dos alunos\. Nesta rede, com o nível socioeconômico \(INSE\) na conta, a relação com a % de pessoas pretas no setor some/,
    'cor entre as mais fortes, some com o INSE';
  like $av->([ $inse, $F->(id => 'pct_preta', rho => -0.71, parcial => 'resiste') ]), qr/continua com o INSE na conta; pode refletir desigualdades/, 'resiste';
  like $av->([ $inse, $F->(id => 'pct_preta', rho => -0.71) ]), qr/acompanha, em geral, a renda/, 'sem parcial: só a base';
  is $av->([ $inse, $F->(id => 'renda_media', rho => 0.5, tipo => 'positiva'), $F->(id => 'pct_preta', rho => -0.2) ]), undef,
    'a cor fora da frase (nem entre as duas mais fortes, nem com parcial): sem aviso';
  like $av->([ $inse, $F->(id => 'renda_media', rho => 0.5, tipo => 'positiva'), $F->(id => 'pct_preta', rho => -0.2, parcial => 'some') ]),
    qr/some/, 'a cor na segunda frase (além do INSE): com aviso';
};

subtest '#708: no limite (o intervalo encosta no zero)' => sub {
  my $nl = sub ($ic) { ${ $C->can('no_limite')->($ic) } };
  is $nl->([-0.59, 0.01]), 1, '+0,01: no limite';
  is $nl->([-0.61, -0.02]), 1, '−0,02: no limite';
  is $nl->([-0.5, -0.15]), 0, '−0,15: fora';
  is $nl->([0.03, 0.4]), 0, '+0,03: fora (a menos de 0,03 é o limite)';
  is $nl->([undef, undef]), 0, 'sem intervalo: não';
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb")->status_is(200)->tx->res->json;
  my %g = map { ($_->{id} => $_) } @{ $j->{fatores} };
  ok exists $g{renda_media}{no_limite}, 'o fator traz a marca';
  is ${ $g{renda_media}{no_limite} }, 0, 'renda perfeita: fora do limite';
};

subtest '#694: os extremos da rede' => sub {
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb?etapa=anos_iniciais")->status_is(200)->tx->res->json;
  my $x = $j->{extremos};
  is $x->{n_por_lado}, 4, 'quatro de cada lado';
  is [ map { $_->{co_entidade} } @{ $x->{maiores} } ], [ @GRANDE[15, 14, 13, 12] ], 'as quatro de maior IDEB, em ordem';
  is [ map { $_->{co_entidade} } @{ $x->{menores} } ], [ @GRANDE[0 .. 3] ], 'as quatro de menor IDEB, em ordem';
  my %c = map { ($_->{id} => $_) } @{ $x->{comparacao} };
  # renda: maiores 2300..2600 (média 2450), menores 1100..1400 (média 1250) => 1,96 vez
  is [ @{ $c{renda_media} }{qw(medida valor n_maiores)} ], ['razao', 1.96, 4], 'renda: a razão das médias';
  # % pretos: maiores 0,18..0,24 (0,21), menores 0,42..0,48 (0,45) => −24 p.p.
  is [ @{ $c{pct_preta} }{qw(medida unidade valor)} ], ['diferenca', 'p.p.', -24], '% pretos: a diferença em p.p.';
  is $c{inse}{valor}, undef, 'sem INSE: sem comparação';
  my $p = $t->get_ok("/api/redes/$PEQ/contexto-ideb")->tx->res->json;
  is [ $p->{extremos}{n_por_lado}, scalar @{ $p->{extremos}{maiores} } ], [0, 0], 'três escolas: sem quadro';
  like $p->{extremos}{motivo}, qr/São 3 escolas/, 'o motivo';
};

subtest '#695: a rede entre as redes da UF' => sub {
  my $j0 = $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes")->status_is(200)->tx->res->json;
  is ${ $j0->{calculado} }, 0, 'antes do cálculo: não calculado, com o motivo';
  my $n = $C->calcular_uf($dbh, $UF);
  ok $n > 0, 'o cálculo da UF grava as linhas';
  is $C->calcular_uf($dbh, $UF), $n, 'idempotente: as mesmas linhas';
  is $dbh->selectrow_array('SELECT count(DISTINCT codigo_ibge) FROM analytics.contexto_ideb_redes WHERE uf = ?', {}, $UF), 2,
     'as duas redes com 15 escolas ou mais (a pequena não entra)';
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes?etapa=anos_iniciais")->status_is(200)->tx->res->json;
  is [ ${ $j->{calculado} }, $j->{n_redes} ], [1, 2], 'calculado, duas redes';
  my %f = map { ($_->{id} => $_) } @{ $j->{fatores} };
  is [ @{ $f{renda_media} }{qw(n_redes mediana parte_sinal_esperado)} ], [2, 0, 0.5], 'renda: +1 e −1, mediana 0, metade com o sinal esperado';
  is [ @{ $f{renda_media}{rede} }{qw(rho percentil)} ], [1, 0.5], 'a posição da rede';
  is [ map { $_->{codigo_ibge} } @{ $f{renda_media}{fogem} } ], [$OPO], 'a rede oposta foge do padrão';
  $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes?porte=mesmo")->status_is(200)->json_is('/filtro_porte', 1);
  $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes?porte=xx")->status_is(400)->json_is('/erro', 'porte_invalido');
  $t->get_ok('/api/redes/6006999/contexto-ideb/entre-redes')->status_is(404);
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
  $t->get_ok("/api/redes/$MUN/territorio?nivel=quarteirao")->status_is(400)->json_is('/erro', 'nivel_invalido')->json_is('/niveis/2', 'bairro');
  $t->get_ok("/api/redes/$MUN/territorio?nivel=bairro")->status_is(200)->json_is('/divisoes', undef);   # #827: sem divisões no município
  $t->get_ok("/api/redes/$MUN/territorio")->status_is(200)->json_is('/resumo/media_ou_acima', 8)->json_is('/resumo/abaixo', 8);
};

subtest '#826: a rede estadual do município, com o ensino médio' => sub {
  $t->get_ok("/api/redes/$MUN/contexto-ideb?rede=xx")->status_is(400)->json_is('/erro', 'rede_invalida');
  $t->get_ok("/api/redes/$MUN/contexto-ideb?rede=estadual&etapa=creche")->status_is(400)->json_is('/erro', 'etapa_invalida')
    ->json_is('/etapas/2', 'medio');
  my $j = $t->get_ok("/api/redes/$MUN/contexto-ideb?rede=estadual&etapa=medio")->status_is(200)->tx->res->json;
  is [ @$j{qw(rede rotulo_rede etapa rotulo_etapa n_escolas versao)} ],
     ['estadual', 'rede estadual', 'medio', 'Ensino médio', 16, 'contexto-v4'], 'as 16 escolas estaduais no ensino médio';
  my %f = map { ($_->{id} => $_) } @{ $j->{fatores} };
  is [ @{ $f{renda_media} }{qw(tipo rho)} ], ['negativa', -1], 'a renda, ao contrário do esperado nesta rede de teste';
  is [ @{ $f{distorcao} }{qw(n tipo rho)} ], [16, 'positiva', 1], 'a distorção do médio (etapa em)';
  # a municipal não muda: as escolas estaduais não entram
  $t->get_ok("/api/redes/$MUN/contexto-ideb")->status_is(200)->json_is('/n_escolas', 16)->json_is('/rede', 'municipal');
  # sem escola estadual com IDEB nos anos iniciais: a rede pequena (0), como na municipal
  $t->get_ok("/api/redes/$MUN/contexto-ideb?rede=estadual")->status_is(200)
    ->json_is('/n_escolas', 0)->json_is('/rede_pequena', 1)->json_like('/leitura', qr/0 escolas/);

  # o mapa do território da rede estadual
  my $m = $t->get_ok("/api/redes/$MUN/territorio?rede=estadual&etapa=medio")->status_is(200)->tx->res->json;
  is [ $m->{rede}, scalar @{ $m->{escolas} } ], ['estadual', 16], 'as 16 escolas estaduais no mapa';
  is [ @{ $m->{resumo} }{qw(abaixo media_ou_acima sem_ideb)} ], [8, 8, 0], 'metade abaixo da média da rede estadual';
  $t->get_ok("/api/redes/$MUN/territorio?rede=xx")->status_is(400)->json_is('/erro', 'rede_invalida');

  # a comparação entre as redes segue municipal
  $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes?rede=estadual")->status_is(400)->json_is('/erro', 'so_rede_municipal');
  $t->get_ok("/api/redes/$MUN/contexto-ideb/entre-redes")->status_is(200)->json_is('/versao', 'contexto-v3')->json_is('/rede', 'municipal');
};

subtest '#1082: os fatores no cache compartilhado entre os processos' => sub {
  require JSON::PP;
  my $canon = sub ($v) { JSON::PP->new->canonical->encode(Mojo::JSON::decode_json(Mojo::JSON::encode_json($v))) };
  my $guardado = sub { $dbh->selectall_arrayref(q{SELECT cache_key, payload::text FROM analytics.analysis_cache
      WHERE analysis = 'contexto_ideb_fatores' AND params->>'semente' = ?}, undef, "$MUN|anos_iniciais") };
  $dbh->do(q{DELETE FROM analytics.analysis_cache WHERE analysis = 'contexto_ideb_fatores' AND params->>'semente' LIKE '60069%'});

  my $conta = $C->sintese($dbh, $MUN, 'anos_iniciais', sem_cache => 1);
  is scalar @{ $guardado->() }, 1, 'a conta grava o resultado no cache compartilhado';
  my $lido = $C->sintese($dbh, $MUN, 'anos_iniciais', sem_cache => 1);
  is $canon->($lido), $canon->($conta), 'o resultado lido do cache é igual ao da conta';
  my ($renda) = grep { $_->{id} eq 'renda_media' } @{ $lido->{fatores} };
  is ref $renda->{confirma}, 'SCALAR', 'os booleanos voltam como \\1 e \\0, os da conta';
  is $lido->{leitura}, $conta->{leitura}, 'a frase de leitura (que testa os booleanos) é a mesma';

  # a leitura vem mesmo do cache: um payload adulterado aparece
  my ($chave) = @{ $guardado->()->[0] };
  $dbh->do(q{UPDATE analytics.analysis_cache SET payload = jsonb_set(payload, '{0,rho}', '0.42') WHERE cache_key = ?}, undef, $chave);
  is $C->sintese($dbh, $MUN, 'anos_iniciais', sem_cache => 1)->{fatores}[0]{rho}, 0.42, 'o segundo pedido lê o cache';

  # dado novo é chave nova: a conta se refaz
  $dbh->do('UPDATE clean.ideb_notas_escolas SET ideb_observado = ideb_observado + 0.5 WHERE id_escola = ? AND ano = ?', undef, $GRANDE[0], $ED);
  isnt $C->sintese($dbh, $MUN, 'anos_iniciais', sem_cache => 1)->{fatores}[0]{rho}, 0.42, 'com o IDEB mudado, a chave muda e a conta se refaz';
  is scalar @{ $guardado->() }, 2, 'duas entradas: a da base de antes e a de agora';
  $dbh->do('UPDATE clean.ideb_notas_escolas SET ideb_observado = ideb_observado - 0.5 WHERE id_escola = ? AND ano = ?', undef, $GRANDE[0], $ED);

  # dentro de uma transação, uma falha do cache não derruba a transação
  $dbh->begin_work;
  $dbh->do('ALTER TABLE analytics.analysis_cache RENAME TO analysis_cache_1082');   # o cache "ausente"; o rollback desfaz
  my $s = $C->sintese($dbh, $OPO, 'anos_iniciais', sem_cache => 1);
  ok $s && @{ $s->{fatores} }, 'sem a tabela do cache, a síntese sai da conta, dentro da transação';
  ok $dbh->selectrow_array('SELECT 1'), 'a transação segue utilizável';
  $dbh->rollback;
};

done_testing;
