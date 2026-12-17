# t/02-models/assessor_rede_escola_comunidade.t
# #937 (rodada OF, OF-05): na visão da rede, o PDDE Escola e Comunidade das
# escolas e quantas associações cada uma tem a até 3 km; as com menos de 3 em
# destaque (é ali que a parceria da secretaria ajuda).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use EduMaps::Model::Assessor::Rede;
use utf8;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.associacoes ausente (migration nao aplicada)') unless $dbh->selectrow_array(q{SELECT to_regclass('clean.associacoes') IS NOT NULL});

my %E = (perto => '60937001', poucas => '60937002', sem_ponto => '60937003', sem_proec => '60937004');
my @I = values %E;
my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ANY(?)', {}, \@I);
  $dbh->do(q{DELETE FROM clean.associacoes WHERE cnpj LIKE '9370000%'});
};
$limpar->();
END { $limpar->() if $dbh }

my $esc = $dbh->prepare(q{INSERT INTO clean.escolas (codigo_inep, escola, geometry) VALUES (?, ?, ST_SetSRID(ST_MakePoint(?, ?), 4674))});
$esc->execute($E{perto}, 'Escola Perto', -61.0, 3.0);
$esc->execute($E{poucas}, 'Escola Poucas', -61.5, 3.0);
$dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, 'Escola Sem Ponto')}, undef, $E{sem_ponto});
my $rep = $dbh->prepare(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_total, data_pagamento)
  VALUES (?, ?, 'ZZ', 'PDDE Qualidade / Escola e Comunidade 2093', 'TESTE', ?, ?, '2093-05-01')});
$rep->execute(2093, $E{perto}, 3000, 3000);
$rep->execute(2092, $E{perto}, 9999, 9999);   # o ano anterior não soma
$rep->execute(2093, $E{poucas}, 2500, 2500);
$rep->execute(2093, $E{sem_ponto}, 2500, 2500);
$rep->execute(2080, $E{sem_proec}, 2500, 2500); # fora da janela
my $assoc = $dbh->prepare(q{INSERT INTO clean.associacoes (cnpj, razao_social, natureza_juridica, cnae_principal, cnaes, areas, sigla_uf, geom, localizacao, edicao, versao)
  VALUES (?, 'ASSOC', '3999', '9312300', '{9312300}', '{esporte}', 'ZZ', ST_SetSRID(ST_MakePoint(?, ?), 4674), 'endereco', '2093-12', 'associacoes-v1')});
$assoc->execute("9370000000010$_", -61.0, 3.0 + 0.001 * $_) for 1 .. 4;   # 4 a ~100–450 m de "perto"
$assoc->execute('93700000000201', -61.5, 3.01);                            # 1 a ~1,1 km de "poucas"
$assoc->execute('93700000000202', -61.5, 3.05);                            # a ~5,5 km: não conta

my $r = EduMaps::Model::Assessor::Rede->escola_comunidade($dbh, \@I, 2094, { $E{perto} => 'Nome da Rede' });
my %por = map { ($_->{cod_inep} => $_) } @{ $r->{escolas} };
is [ sort keys %por ], [ sort map { 0 + $_ } @E{qw(perto poucas sem_ponto)} ], 'só as que receberam no exercício ou no anterior';
is [ @{ $por{ $E{perto} } }{qw(escola ano valor associacoes menos_de_tres sem_ponto)} ], [ 'Nome da Rede', 2093, 3000, 4, 0, 0 ],
  'o ano mais recente, o valor dele, o nome da rede e as 4 perto';
is [ @{ $por{ $E{poucas} } }{qw(associacoes menos_de_tres)} ], [ 1, 1 ], 'menos de 3: em destaque';
is [ @{ $por{ $E{sem_ponto} } }{qw(associacoes menos_de_tres sem_ponto ano)} ], [ undef, 0, 1, 2093 ], 'sem ponto: não mede (nem conta como menos de 3)';
is [ map { $_->{cod_inep} } @{ $r->{escolas} } ], [ map { 0 + $E{$_} } qw(sem_ponto poucas perto) ], 'pelo número de associações (as sem medida antes)';
is [ @$r{qw(n_escolas n_menos_tres n_sem_ponto valor ano associacoes_carregadas)} ], [ 3, 1, 1, 8000, 2093, 1 ], 'os totais';
is(EduMaps::Model::Assessor::Rede->escola_comunidade($dbh, [], 2094)->{n_escolas}, 0, 'rede sem escola');

done_testing;
