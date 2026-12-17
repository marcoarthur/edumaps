use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use Mojo::File qw(tempdir);
use lib 't/lib';
use EduMaps::Model::Elegibilidade;
use EduMaps::Model::Assessor;

# #866: a que programa do PDDE a escola pode aderir. Os critérios curados
# (backend/share/elegibilidade.yml), o semáforo (EL-01: "atende" só com tudo
# conferível), o gate (EL-08: nenhum "atende" indevido), o aponte (EL-06).

my $E = 'EduMaps::Model::Elegibilidade';
my $C = $E->ler;

subtest 'o arquivo curado' => sub {
  like $C->{versao}, qr/^elegibilidade-v\d+$/, 'a versão';
  my %p = map { ($_->{id} => $_) } @{ $C->{programas} };
  ok $p{$_}, $_ for qw(equidade-srm equidade-agua-campo diversidades-educacao-especial escola-comunidade);
  is scalar @{ $p{'diversidades-eja'}{lista} }, 5, 'as Diversidades: os três comuns e os dois do subeixo';
  is scalar @{ $p{'diversidades-campo'}{lista} }, 5, '…sem vazar de um subeixo para outro (o alias do YAML)';
  my $dir = tempdir;
  my $f = $dir->child('e.yml');
  $f->spew("versao: elegibilidade-v1\nprogramas:\n  - {id: x, nome: X, norma: n, adesao: a, exercicio_de: 2026, recebe: ['%x%'], criterios: [{texto: t, dispositivo: d, confere: inventada}]}\n");
  like dies { $E->ler("$f") }, qr/regra desconhecida: inventada/, 'a regra que não existe';
  $f->spew("versao: elegibilidade-v1\nprogramas:\n  - {id: x, nome: X, norma: n, adesao: a, exercicio_de: 2026, recebe: ['%x%'], criterios: [{texto: t, dispositivo: d, confere: uex, depende: rede}]}\n");
  like dies { $E->ler("$f") }, qr/confere e depende/, 'confere e depende juntos';
};

subtest 'o Marajó pela mesorregião do Censo (v2)' => sub {
  my $pa = { situacao => 1, dependencia => 3, conselho => 1, uf => 'PA' };
  my $g = sub ($e) { (grep { $_->{id} eq 'escola-comunidade' } @{ $E->avaliar($C, $e) })[0]{grupos}[0]{estado} };
  is $g->({ %$pa, mesorregiao => 'Marajó' }), 'atende', 'no Marajó: o grupo A atende';
  is $g->({ %$pa, mesorregiao => 'Nordeste Paraense' }), 'nao_atende', 'no Pará fora do Marajó: não atende';
  is $g->($pa), 'depende', 'no Pará sem a mesorregião: depende';
  is $g->({ %$pa, uf => 'AM', mesorregiao => 'Marajó' }), 'nao_atende', 'fora do Pará: não atende';
};

subtest 'o semáforo' => sub {
  my $base = { situacao => 1, mat_bas => 100, mat_esp => 3, ocupacao => 1, uex => 1, localizacao => 1, diferenciada => 0, conselho => 1, dependencia => 3, uf => 'SP', inse_nivel => 3, destinacoes => [] };
  my %r = map { ($_->{id} => $_) } @{ $E->avaliar($C, $base) };
  is $r{'equidade-srm'}{estado}, 'depende', 'SRM: o conferível passa, a PNEEI depende (EL-01)';
  is $r{'equidade-srm'}{sem_dado}, 0, '…pela rede, não por falta de dado';
  my ($vi) = grep { $_->{dispositivo} =~ /VI$/ } @{ $r{'equidade-srm'}{criterios} };
  like $vi->{motivo}, qr/pergunte à secretaria/, '…com quem resolve (EL-04)';
  is $r{'equidade-agua-campo'}{estado}, 'nao_atende', 'urbana: o Água e Campo não atende (EL-02)';
  my ($iv) = grep { $_->{estado} eq 'falha' } @{ $r{'equidade-agua-campo'}{criterios} };
  like $iv->{texto}, qr/indígena, quilombola ou do campo/, '…com o critério que falta';

  %r = map { ($_->{id} => $_) } @{ $E->avaliar($C, { %$base, destinacoes => ['PDDE EQUIDADE / PDDE SRM 2025'] }) };
  is $r{'equidade-srm'}{recebe}, 1, 'já recebe o SRM (o padrão da destinação)';
  is $r{'equidade-agua-campo'}{recebe}, 0, '…e não o Água e Campo';

  %r = map { ($_->{id} => $_) } @{ $E->avaliar($C, { %$base, ocupacao => undef }) };
  is $r{'equidade-srm'}{estado}, 'depende', 'sem o dado do prédio: depende, nunca "atende" nem "não atende"';
  is $r{'equidade-srm'}{sem_dado}, 1, '…marcado como falta de dado';
  %r = map { ($_->{id} => $_) } @{ $E->avaliar($C, $base) };
  is [ map { $_->{estado} } @{ $r{'escola-comunidade'}{grupos} } ], [qw(nao_atende depende depende)], 'o Escola e Comunidade por grupo (A: fora do PA)';
  is $r{'escola-comunidade'}{estado}, 'depende', '…vale o melhor grupo';
};

subtest '#894 (AE-02): a adesão da rede às políticas' => sub {
  my %pol = map { ($_->{id} => 1) } @{ $C->{politicas} };
  ok $pol{$_}, "a política $_" for qw(pneei pnea_escolar pacto_eja pneerq pneei_tee pronacampo eti);
  my $base = { situacao => 1, mat_bas => 100, mat_esp => 3, ocupacao => 1, uex => 1, localizacao => 1, diferenciada => 0, conselho => 1, dependencia => 3, uf => 'SP', inse_nivel => 3, destinacoes => [] };
  my $r = sub ($pol) { +{ map { ($_->{id} => $_) } @{ $E->avaliar($C, { %$base, politicas => $pol }) } } };

  my $x = $r->({});
  is $x->{'diversidades-educacao-especial'}{estado}, 'depende', 'sem a adesão informada: depende';
  is $x->{'diversidades-educacao-especial'}{so_rede}, 1, '…só da rede';
  is [ map { $_->{id} } @{ $x->{'diversidades-educacao-especial'}{politicas_pendentes} } ], ['pneei'], '…a PNEEI pendente, com o nome';
  like $x->{'diversidades-educacao-especial'}{politicas_pendentes}[0]{nome}, qr/PNEEI/, '…e o nome';
  is $x->{'equidade-srm'}{so_rede}, 0, 'SRM: depende também do professor do AEE (não é só da rede)';

  $x = $r->({ pneei => { aderiu => 1, data_adesao => '2026-03-10' } });
  is $x->{'diversidades-educacao-especial'}{estado}, 'atende', 'a rede informou a adesão à PNEEI: atende';
  my ($c) = grep { $_->{politica} } @{ $x->{'diversidades-educacao-especial'}{criterios} };
  is [ @$c{qw(estado motivo)} ], [ 'ok', 'a rede informou a adesão em 10/03/2026' ], '…o critério com a data';
  is $x->{'equidade-srm'}{estado}, 'depende', '…o SRM ainda depende do professor do AEE';
  is $x->{'equidade-srm'}{politicas_pendentes}, [], '…mas não da PNEEI';

  $x = $r->({ pneei => { aderiu => 0 } });
  is $x->{'diversidades-educacao-especial'}{estado}, 'nao_atende', 'a rede informou que não aderiu: não atende';
  ($c) = grep { $_->{politica} } @{ $x->{'diversidades-educacao-especial'}{criterios} };
  is $c->{motivo}, 'a rede informou que não aderiu', '…com o motivo';

  # o Água e Campo: basta uma das três políticas
  my $campo = sub ($pol) { (grep { $_->{id} eq 'equidade-agua-campo' } @{ $E->avaliar($C, { %$base, localizacao => 2, politicas => $pol }) })[0] };
  my ($v) = grep { $_->{politica} } @{ $campo->({ pneerq => { aderiu => 1 } })->{criterios} };
  is $v->{estado}, 'ok', 'Água e Campo: aderiu a uma das três';
  ($v) = grep { $_->{politica} } @{ $campo->({ pneerq => { aderiu => 0 } })->{criterios} };
  is $v->{estado}, 'depende', '…não aderiu a uma, as outras sem informar: depende';
  ($v) = grep { $_->{politica} } @{ $campo->({ map { ($_ => { aderiu => 0 }) } qw(pronacampo pneei_tee pneerq) })->{criterios} };
  is $v->{estado}, 'falha', '…não aderiu a nenhuma: falha';

  my $dir = tempdir;
  my $f = $dir->child('e.yml');
  $f->spew("versao: elegibilidade-v1\npoliticas:\n  - {id: p1, nome: P1}\nprogramas:\n  - {id: x, nome: X, norma: n, adesao: a, exercicio_de: 2026, recebe: ['%x%'], criterios: [{texto: t, dispositivo: d, depende: rede, politica: [p2]}]}\n");
  like dies { $E->ler("$f") }, qr/política desconhecida: p2/, 'a política tem de estar no catálogo';
  $f->spew("versao: elegibilidade-v1\npoliticas:\n  - {id: p1, nome: P1}\nprogramas:\n  - {id: x, nome: X, norma: n, adesao: a, exercicio_de: 2026, recebe: ['%x%'], criterios: [{texto: t, dispositivo: d, confere: uex, politica: [p1]}]}\n");
  like dies { $E->ler("$f") }, qr/política em critério conferível/, 'política só em critério "depende"';
};

subtest '#893 (AE-01): o aponte de programas diz a que políticas perguntar' => sub {
  my $el = { versao => 'elegibilidade-v3', censo_ano => 2025, pdde_ano => 2025, programas => [
    { id => 'b', nome => 'PDDE Equidade, Programa B', estado => 'depende', recebe => 0, adesao => 'x', criterios => [], so_rede => 1,
      politicas_pendentes => [ { id => 'pneei', nome => 'PNEEI' } ] },
    { id => 'e', nome => 'Programa E', estado => 'depende', recebe => 0, adesao => 'x', criterios => [], so_rede => 1,
      politicas_pendentes => [ { id => 'pneei', nome => 'PNEEI' }, { id => 'pacto_eja', nome => 'Pacto da EJA' } ] },
  ] };
  my ($s) = grep { $_->{sinal} eq 'programa_elegivel' } @{ EduMaps::Model::Assessor->sinais({ elegibilidade => $el }) };
  like $s->{frase}, qr/Pergunte à secretaria se a rede aderiu a: PNEEI; Pacto da EJA\./, 'as políticas, sem repetir';
  is $s->{dados}{fora_do_cartao}, 1, 'só "depende": fora do cartão';
  is [ map { $_->{id} } @{ $s->{dados}{politicas_pendentes} } ], [qw(pneei pacto_eja)], '…as políticas no rastro';
  $el->{programas}[0]{estado} = 'atende';
  ($s) = grep { $_->{sinal} eq 'programa_elegivel' } @{ EduMaps::Model::Assessor->sinais({ elegibilidade => $el }) };
  ok !$s->{dados}{fora_do_cartao}, 'com um programa atendido: no cartão';
};

subtest 'o gate (EL-08): nenhum "atende" indevido' => sub {
  my $r = $E->avaliar_conjunto($C, $E->caminho('avaliacao-elegibilidade-v1.yml'));
  ok $r->{casos} >= 30, "os casos ($r->{casos})";
  is $r->{graves}, [], 'zero "atende" indevido';
  is $r->{erros}, [], 'e o semáforo esperado em todos';
};

subtest 'o aponte (EL-03, EL-06)' => sub {
  my $el = { versao => 'elegibilidade-v1', censo_ano => 2025, pdde_ano => 2025, programas => [
    { id => 'a', nome => 'PDDE Equidade, Programa A', estado => 'atende',     recebe => 0, adesao => 'x', criterios => [] },
    { id => 'b', nome => 'PDDE Equidade, Programa B', estado => 'depende',    recebe => 0, adesao => 'x', criterios => [] },
    { id => 'c', nome => 'Programa C',                estado => 'depende',    recebe => 1, adesao => 'x', criterios => [] },
    { id => 'd', nome => 'Programa D',                estado => 'nao_atende', recebe => 0, adesao => 'x', criterios => [] },
  ] };
  my ($s) = grep { $_->{sinal} eq 'programa_elegivel' } @{ EduMaps::Model::Assessor->sinais({ elegibilidade => $el }) };
  ok $s, 'um aponte';
  like $s->{frase}, qr/^Pelos critérios que o dado confere \(Censo 2025\), a escola atende aos critérios de Programa A; e pode atender, dependendo da adesão da rede ou de dado que o EduMaps não tem, a Programa B\./, 'a frase';
  like $s->{frase}, qr/A prioridade de quem recebe primeiro não é avaliada/, 'a priorização (EL-06)';
  unlike $s->{frase}, qr/tem direito|solicite/i, 'nunca promessa';
  unlike $s->{frase}, qr/Programa C|Programa D/, 'sem o que já recebe e sem o que não atende';
  is [ map { $_->{id} } @{ $s->{dados}{programas} } ], [qw(a b)], 'os programas no rastro';
  is $s->{dados}{nao_atende}, [ { id => 'd', nome => 'Programa D' } ], 'os que não atende, à parte';
  is $s->{chave}, 'elegibilidade:censo:2025', 'a chave pelo Censo';
  my $g = EduMaps::Model::Assessor->guia('programa_elegivel', $s->{dados});
  like $g->{sugestao}{acao}{descricao}, qr/^Conferir com a secretaria a adesão da rede aos programas do PDDE: Programa B$/, 'a sugestão: o que depende da rede';
  is $g->{sugestao}{necessidade}, undef, 'não vira necessidade';
  $_->{recebe} = 1 for @{ $el->{programas} };
  ok !(grep { $_->{sinal} eq 'programa_elegivel' } @{ EduMaps::Model::Assessor->sinais({ elegibilidade => $el }) }), 'recebe todos: nada';
  $_->{recebe} = 0, $_->{sem_dado} = 1 for @{ $el->{programas} };
  $_->{estado} = 'depende' for @{ $el->{programas} };
  ok !(grep { $_->{sinal} eq 'programa_elegivel' } @{ EduMaps::Model::Assessor->sinais({ elegibilidade => $el }) }), 'só "depende" por falta de dado: nada (seria ruído)';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $INEP = '60866001';
my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.rede_politicas_adesao WHERE co_municipio = 6086601');
};
$limpar->();
END { $limpar->() if $dbh }

subtest 'os dados da escola no banco' => sub {
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
             tp_situacao_funcionamento, tp_ocupacao_predio_escolar, tp_localizacao, tp_localizacao_diferenciada, in_orgao_conselho_escolar, no_mesorregiao)
             VALUES (2004, ?, 'Escola Elegível', 3, 6086601, 'Vila 866', 'ZZ', 1, 1, 1, 0, 1, 'Marajó')}, undef, $INEP);
  $dbh->do(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_esp, qt_mat_eja) VALUES (2004, ?, 300, 12, 0)}, undef, $INEP);
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, cnpj_uex, pago_custeio, pago_capital, pago_total)
             VALUES (2094, ?, 'ZZ', 'PDDE EQUIDADE / PDDE SRM 2094', 'TESTE', '12345678000199', 100, 0, 100)}, undef, $INEP);
  my $d = $E->dados($dbh, $INEP);
  is [ @$d{qw(censo_ano situacao ocupacao mat_bas mat_esp uex pdde_ano)} ], [ 2004, 1, 1, 300, 12, 1, 2094 ], 'o Censo, a matrícula e a UEx';
  my %r = map { ($_->{id} => $_) } @{ $E->para_escola($dbh, $INEP)->{programas} };
  is $d->{mesorregiao}, 'Marajó', 'a mesorregião do IBGE no Censo (elegibilidade-v2)';
  is $r{'escola-comunidade'}{grupos}[0]{estado}, 'nao_atende', '…mas o Marajó só vale no Pará (a UF ZZ)';
  is $r{'equidade-srm'}{recebe}, 1, 'recebeu o SRM no PDDE Info';
  is $r{'equidade-srm'}{estado}, 'depende', '…e o semáforo';
  is $E->dados($dbh, '60866999'), undef, 'a escola fora do Censo';
  $dbh->do(q{INSERT INTO clean.rede_politicas_adesao (tp_dependencia, co_municipio, politica, aderiu, data_adesao) VALUES (3, 6086601, 'pneei', true, '2094-02-01')});
  $d = $E->dados($dbh, $INEP);
  is $d->{politicas}, { pneei => { aderiu => 1, data_adesao => '2094-02-01' } }, 'a adesão informada pela rede da escola (#894)';
  %r = map { ($_->{id} => $_) } @{ $E->para_escola($dbh, $INEP)->{programas} };
  is $r{'diversidades-educacao-especial'}{estado}, 'atende', '…decide o critério da PNEEI';
};

done_testing;
