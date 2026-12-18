# t/04-api/gestor/relacoes_associacoes.t
# #989: as associações do entorno (CNPJ aberto da Receita, associacoes-v1)
# nas Relações institucionais.
#   * a busca: até 3 km pela distância, o nome sem acento, a área; com menos
#     de três, as mais longe à parte; sem localização, as do município;
#   * só o institucional (OS-06) e se já é entidade da escola;
#   * registrar: a entidade com o CNPJ e a relação de parceria; de novo,
#     reaproveita; o nome de outra entidade com outro CNPJ dá 409;
#   * 400, 404, 401 e 403 (a escola de outro gestor);
#   * a medida (OS-09) só nos indicadores da própria escola.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.associacoes ausente (migration nao aplicada)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.associacoes')});

my $A     = '60989001';   # com localização
my $B     = '60989002';   # sem localização, no mesmo município
my $MUN   = '9998901';
my $EA    = sprintf 'rel.assoc.a.%d@edumaps.test', $$;
my $EB    = sprintf 'rel.assoc.b.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my ($LON, $LAT) = (-63.7, 4.2);   # um ponto só deste arquivo

# CNPJ com os dígitos verificadores certos (a parceria no Mural exige).
sub cnpj ($base12) {
  my @d = split //, $base12;
  for my $p ([5,4,3,2,9,8,7,6,5,4,3,2], [6,5,4,3,2,9,8,7,6,5,4,3,2]) {
    my $s = 0; $s += $d[$_] * $p->[$_] for 0 .. $#$p;
    my $r = $s % 11; push @d, $r < 2 ? 0 : 11 - $r;
  }
  join '', @d;
}
my %C = map { ($_ => cnpj(sprintf '989%05d0001', $_)) } 1 .. 6;

my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.relacoes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.relacoes_entidades WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.relacoes_categorias WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2005', {}, $i);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ANY(?)', {}, $i);
  $dbh->do(q{DELETE FROM clean.associacoes WHERE versao = 'teste-989'});
};
$limpar->();
END {
  return unless $dbh;
  $limpar->();
  $dbh->do('DELETE FROM clean.gestores WHERE email = ANY(?)', {}, [ $EA, $EB ]);
}

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2005, ?, 'Escola Relações A', 3, ?, 'Vila 989', 'ZZ', 1), (2005, ?, 'Escola Relações B', 3, ?, 'Vila 989', 'ZZ', 1)},
         {}, $A, $MUN, $B, $MUN);
$dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola, geometry) VALUES (?, 'Escola Relações A', ST_SetSRID(ST_MakePoint(?, ?), 4674))},
         {}, $A, $LON, $LAT);

# $dlat em graus: 0,009° ≈ 1 km.
my $assoc = sub ($cnpj, $razao, $fantasia, $areas, $dlat, $bairro = 'Centro') {
  $dbh->do(q{INSERT INTO clean.associacoes (cnpj, razao_social, nome_fantasia, natureza_juridica, cnae_principal, cnaes, areas, data_inicio,
                                            bairro, cep, sigla_uf, codigo_ibge, geom, localizacao, edicao, versao)
             VALUES (?, ?, ?, '3999', '9312300', '{9312300}', ?, '2010-03-15', ?, '69000000', 'ZZ', ?,
                     ST_SetSRID(ST_MakePoint(?, ?), 4674), 'endereco', '2005-12', 'teste-989')},
           {}, $cnpj, $razao, $fantasia, $areas, $bairro, $MUN, $LON, $LAT + $dlat);
};
$assoc->($C{1}, 'ASSOCIACAO DE CAPOEIRA AGUA DE BEBER', 'Capoeira Água de Beber', '{cultura,esporte}', 0.005, 'Jardim das Flores');
$assoc->($C{2}, 'CLUBE DE FUTEBOL DO BAIRRO', undef, '{esporte}', 0.010);
$assoc->($C{3}, 'INSTITUTO LEITURA VIVA', 'Leitura Viva', '{educacao}', 0.020);
$assoc->($C{4}, 'GRUPO DE TEATRO DISTANTE', undef, '{cultura}', 0.090);   # ~10 km

my $login = sub ($inep, $email) {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $inep, nome => 'Gestora Rel', email => $email, senha => $SENHA })->status_is(200);
  my $tk = $t->post_ok('/api/gestor/login', json => { email => $email, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  return { Authorization => "Bearer $tk" };
};
my $HA = $login->($A, $EA);
my $HB = $login->($B, $EB);
my $busca = sub ($inep, $h, %q) { $t->get_ok("/api/gestor/$inep/relacoes/associacoes", $h, form => \%q)->status_is(200)->tx->res->json };

subtest 'acesso' => sub {
  $t->get_ok("/api/gestor/$A/relacoes/associacoes")->status_is(401);
  $t->get_ok("/api/gestor/$A/relacoes/associacoes", $HB)->status_is(403, 'a escola de outro gestor');
  $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{1}", $HB)->status_is(403);
};

subtest 'a busca: perto, pela distância, só o institucional' => sub {
  my $r = $busca->($A, $HA);
  is $r->{disponivel}, T();
  is [ map { $_->{cnpj} } @{ $r->{perto} } ], [ @C{1, 2, 3} ], 'até 3 km, a mais perto primeiro';
  is $r->{total}, 3;
  is $r->{longe}, [], 'com três perto, nada de longe';
  my $p = $r->{perto}[0];
  is $p->{nome}, 'Capoeira Água de Beber';
  is $p->{area}, 'cultura e arte, esporte';
  is $p->{bairro}, 'Jardim das Flores';
  ok $p->{distancia_m} > 500 && $p->{distancia_m} < 600, "a distância ($p->{distancia_m} m)";
  is $p->{entidade_id}, undef, 'ainda não é entidade da escola';
  is [ sort keys %$p ], [ sort qw(cnpj nome razao_social areas area bairro desde edicao distancia_m aproximada entidade_id) ],
    'só o institucional: sem o ponto, o CEP nem o município';
  is [ map { $_->{area} } @{ $r->{areas} } ], [qw(cultura esporte educacao)];
};

subtest 'a busca: o nome sem acento, a área e menos de três' => sub {
  is [ map { $_->{cnpj} } @{ $busca->($A, $HA, q => 'agua')->{perto} } ], [ $C{1} ], 'o nome sem acento';
  is [ map { $_->{cnpj} } @{ $busca->($A, $HA, q => 'CAPOEIRA')->{perto} } ], [ $C{1} ];
  is $busca->($A, $HA, q => '100%')->{perto}, [], 'o % é texto, não curinga';
  my $c = $busca->($A, $HA, area => 'cultura');
  is [ map { $_->{cnpj} } @{ $c->{perto} } ], [ $C{1} ], 'a área';
  is $c->{total}, 1;
  is [ map { $_->{cnpj} } @{ $c->{longe} } ], [ $C{4} ], 'com menos de três, as mais longe à parte';
  is $busca->($A, $HA, area => 'xadrez')->{total}, 3, 'área desconhecida não filtra';
};

subtest 'a escola sem localização: as do município, pelo nome' => sub {
  my $r = $busca->($B, $HB);
  is $r->{escola_sem_ponto}, 1;
  is $r->{perto}, [];
  # a ordem pelo nome segue o idioma do banco: confere o conjunto
  is [ sort map { $_->{cnpj} } @{ $r->{municipio} } ], [ sort @C{1 .. 4} ], 'as quatro do município';
  ok !exists $r->{municipio}[0]{distancia_m}, 'sem distância';
  is $r->{municipio_total}, 4;
};

my ($eid, $rid);
subtest 'registrar nas relações' => sub {
  $t->post_ok("/api/gestor/$A/relacoes/associacoes/123", $HA)->status_is(400);
  $t->post_ok("/api/gestor/$A/relacoes/associacoes/" . cnpj('98999999' . '0001'), $HA)->status_is(404, 'fora da base (UEx e outras naturezas não estão nela)');
  my $r = $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{1}", $HA)->status_is(201)->tx->res->json;
  is $r->{entidade_nova}, 1;
  is $r->{relacao_nova}, 1;
  my $e = $r->{entidade};
  is $e->{nome}, 'Capoeira Água de Beber';
  is $e->{tipo}, 'Instituições parceiras';
  like $e->{identificador}, qr{^\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}$}, 'o CNPJ formatado';
  (my $dig = $e->{identificador}) =~ s/\D//g;
  is $dig, $C{1};
  is $e->{atributos}{origem}, 'associacoes-v1';
  is $e->{atributos}{bairro}, 'Jardim das Flores';
  is $e->{$_}, undef, "sem $_ (a associação informa)" for qw(telefone email endereco responsavel_externo);
  like $e->{observacoes}, qr/cadastro público de CNPJ.*edição 2005-12/;
  my $rel = $r->{relacao};
  is $rel->{finalidade}, 'Parceria';
  is $rel->{assunto}, 'Parceria com Capoeira Água de Beber';
  is $rel->{status}, 'aberta';
  is $rel->{atributos}{origem}, 'associacoes-v1';
  ($eid, $rid) = ($e->{id}, $rel->{id});

  my $de_novo = $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{1}", $HA)->status_is(200, 'de novo: reaproveita')->tx->res->json;
  is [ $de_novo->{entidade}{id}, $de_novo->{relacao}{id}, $de_novo->{entidade_nova}, $de_novo->{relacao_nova} ], [ $eid, $rid, 0, 0 ];
  my ($n) = $dbh->selectrow_array('SELECT count(*) FROM clean.relacoes WHERE cod_inep = ?', {}, $A);
  is $n, 1, 'uma relação só';

  my ($p) = grep { $_->{cnpj} eq $C{1} } @{ $busca->($A, $HA)->{perto} };
  is $p->{entidade_id}, $eid, 'a busca diz que já é entidade da escola';

  # Concluída a relação, um novo registro abre outra, na mesma entidade.
  $dbh->do(q{UPDATE clean.relacoes SET status = 'concluida' WHERE id = ?}, {}, $rid);
  my $nova = $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{1}", $HA)->status_is(201)->tx->res->json;
  is [ $nova->{entidade}{id}, $nova->{entidade_nova} ], [ $eid, 0 ];
  isnt $nova->{relacao}{id}, $rid;
};

subtest 'o nome que já está nas relações' => sub {
  # Sem identificador: a entidade é reaproveitada e ganha o CNPJ.
  my ($sem) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes_entidades (cod_inep, tipo, nome) VALUES (?, 'Comunidade', 'Leitura Viva') RETURNING id}, {}, $A);
  my $r = $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{3}", $HA)->status_is(201)->tx->res->json;
  is [ $r->{entidade}{id}, $r->{entidade_nova}, $r->{entidade}{tipo} ], [ $sem, 0, 'Comunidade' ], 'o tipo da escola fica';
  (my $dig = $r->{entidade}{identificador}) =~ s/\D//g;
  is $dig, $C{3};
  # Com outro CNPJ: 409, nada muda.
  $dbh->do(q{INSERT INTO clean.relacoes_entidades (cod_inep, nome, identificador) VALUES (?, 'CLUBE DE FUTEBOL DO BAIRRO', '11.222.333/0001-81')}, {}, $A);
  $t->post_ok("/api/gestor/$A/relacoes/associacoes/$C{2}", $HA)->status_is(409)->json_like('/error', qr/outro CNPJ/);
};

subtest 'a medida (OS-09): só nos indicadores da escola' => sub {
  my $i = $t->get_ok("/api/gestor/$A/relacoes/indicadores", $HA)->status_is(200)->tx->res->json;
  is $i->{da_busca_associacoes}, { total => 3, abertas => 2, concluidas => 1 };
  is $t->get_ok("/api/gestor/$B/relacoes/indicadores", $HB)->status_is(200)->tx->res->json->{da_busca_associacoes},
    { total => 0, abertas => 0, concluidas => 0 }, 'a outra escola não vê a da A';
  $t->get_ok("/api/gestor/$A/relacoes/indicadores", $HB)->status_is(403);
  $t->get_ok("/mural/$A")->content_unlike(qr/associacoes-v1|da_busca/, 'nada na página pública');
};

done_testing;
