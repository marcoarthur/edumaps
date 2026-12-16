use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use lib 't/lib';
use EduMaps::Model::Assessor;

# #933 (rodada OS): a oficina do Projeto de Formação do PDDE Escola e
# Comunidade. O aponte puro e, no banco, o perfil (o ano do pagamento, o
# exercício corrente ou o passado, os equipamentos do entorno com nome). O
# Censo da escola é de 2005: um ano futuro viraria o max(nu_ano_censo) global
# do ranking (Rank::School) e quebraria o ranking_recorte.t em paralelo.

my $A = 'EduMaps::Model::Assessor';
my $sinal = sub ($pr) { (grep { $_->{sinal} eq 'oficina_proec' } @{ $A->sinais({ manutencao => { essenciais_abertas => [] }, proec => $pr }) })[0] };

subtest 'o aponte' => sub {
  my $s = $sinal->({ ano => 2025, valor => 2500, equipamentos => [] });
  ok $s, 'dispara';
  is $s->{frase}, 'A escola recebeu R$ 2.500,00 do PDDE Escola e Comunidade em 2025 para o Projeto de Formação: 3 ações ou mais com as famílias e a comunidade (oficina, palestra, visita guiada, roda de conversa), cerca de R$ 833,33 por ação se forem 3. A oficina paga é contratada pela UEx com 3 orçamentos; uma ação pode ter custo zero.', 'a frase, sem equipamento';
  is $s->{chave}, 'ano:2025', 'a chave pelo ano';
  is $s->{dados}{por_acao}, 833.33, 'a ordem de grandeza por ação';
  like $sinal->({ ano => 2025, valor => 3000, equipamentos => [ { nome => 'Biblioteca', categoria => 'amenity=library', distancia_m => 300 } ] })->{frase},
    qr/custo zero, como a visita guiada a um equipamento público do entorno\.$/, 'um equipamento';
  like $sinal->({ ano => 2025, valor => 3000, equipamentos => [ ({ nome => 'X', distancia_m => 1 }) x 2 ] })->{frase},
    qr/a 2 equipamentos públicos do entorno\.$/, 'dois';
  ok !$sinal->(undef), 'sem o repasse: nada';
  my $com = sub ($as, $tot = undef) { (grep { $_->{sinal} eq 'oficina_proec' } @{ $A->sinais({ manutencao => { essenciais_abertas => [] }, proec => { ano => 2025, valor => 2500, equipamentos => [] }, associacoes => $as, associacoes_total => $tot // ($as ? scalar @$as : undef) }) })[0] };
  like $com->([ { cnpj => 1 }, { cnpj => 2 } ])->{frase}, qr/custo zero\. Há 2 associações de cultura, esporte ou educação a até 3 km, para pedir orçamento ou propor parceria\.$/, 'as associações perto (v10)';
  like $com->([ map { { cnpj => $_ } } 1 .. 30 ], 57)->{frase}, qr/Há 57 associações de cultura/, 'o total a até 3 km, não o tamanho da lista';
  is $com->([ { cnpj => 1 } ], 57)->{dados}{associacoes_total}, 57, '…e o cartão recebe o total';
  unlike $com->([])->{frase}, qr/associaç/, 'ninguém perto: a frase não fala delas (o cartão diz)';
  is $com->([])->{dados}{associacoes}, [], '…e o cartão recebe a lista vazia';
  ok !exists $com->(undef)->{dados}{associacoes}, 'sem a carga: sem a chave';
  my $dois = $sinal->({ ano => 2025, valor => 5000, equipamentos => [], ciclos => [ { ciclo => 2024, valor => 2000 }, { ciclo => 2025, valor => 3000 } ] });
  like $dois->{frase}, qr/em 2025 \(ciclos 2024 e 2025, cada um com o seu projeto\) .* cerca de R\$ 1\.000,00 por ação se forem 3 no ciclo 2025\./, 'dois ciclos no ano: o por ação é o do mais recente';
  is $dois->{dados}{por_acao}, 1000, '…nos dados também';
  my $g = $A->guia('oficina_proec', $s->{dados});
  like $g->{fonte}, qr/^PDDE Info \(FNDE\), 2025; Res\. CD\/FNDE 16\/2024 e 15\/2021$/, 'a fonte e as normas';
  is $g->{sugestao}{acao}{natureza}, 'custeio', 'a ação é de custeio';
  is $g->{sugestao}{necessidade}, undef, 'não vira necessidade';
  is $A->ordenar([ { id => 2, sinal => 'programa_elegivel' }, { id => 3, sinal => 'oficina_proec' }, { id => 4, sinal => 'saldo_parado' } ])->[1]{sinal},
    'oficina_proec', 'depois do que a escola resolve, antes dos programas';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $INEP = '60933001';
my $limpar = sub {
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ?', undef, $INEP);
  $dbh->do(q{DELETE FROM clean.associacoes WHERE cnpj LIKE '9330000%'});
};
$limpar->();
END { $limpar->() if $dbh }

subtest 'no banco: o perfil' => sub {
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
             VALUES (2005, ?, 'Escola Proec', 3, 6093301, 'Vila 933', 'ZZ', 1)}, undef, $INEP);
  my $rep = sub ($ano, $dest, $v) {
    $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, destinacao, pago_custeio, pago_total, data_pagamento) VALUES (?, ?, ?, ?, ?, ?)},
             undef, $ano, $INEP, $dest, $v, $v, "$ano-09-10");
  };
  $rep->(2091, 'PDDE QUALIDADE / Escola e Comunidade 2091', 2000);
  $rep->(2093, 'PDDE / PDDE Basico - 1 Parcela', 5000);
  my $P = 'EduMaps::Model::Assessor::Perfil';
  is $P->ler($dbh, $INEP, hoje => '2094-03-01')->{proec}, undef, 'o Escola e Comunidade de dois exercícios atrás não conta';
  $rep->(2093, 'PDDE QUALIDADE / Escola e Comunidade 2092', 500);
  $rep->(2093, 'PDDE QUALIDADE / Escola e Comunidade 2093', 2500);
  my $pr = $P->ler($dbh, $INEP, hoje => '2094-03-01')->{proec};
  is [ @$pr{qw(ano valor)} ], [ 2093, 3000 ], 'o exercício passado, somando os ciclos pagos no ano (não o Básico)';
  is $pr->{ciclos}, [ { ciclo => 2092, valor => 500 }, { ciclo => 2093, valor => 2500 } ], 'os ciclos, pelo ano no nome da destinação';
  is $pr->{equipamentos}, [], 'sem o entorno levantado: nenhum equipamento';
  # As associações: a 1 km entra (pelo CEP, aproximada), a 5 km não
  $dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola, geometry) VALUES (?, 'Escola Proec', ST_SetSRID(ST_MakePoint(-60.0, 2.0), 4674))}, undef, $INEP);
  my $assoc = sub ($cnpj, $nome, $lat, $loc) {
    $dbh->do(q{INSERT INTO clean.associacoes (cnpj, razao_social, natureza_juridica, cnae_principal, cnaes, areas, data_inicio, sigla_uf, geom, localizacao, edicao, versao)
               VALUES (?, ?, '3999', '9312300', '{9312300}', '{cultura,esporte}', '2010-03-15', 'ZZ', ST_SetSRID(ST_MakePoint(-60.0, ?), 4674), ?, '2093-12', 'associacoes-v1')},
             undef, $cnpj, $nome, $lat, $loc);
  };
  $assoc->('93300000000101', 'ASSOCIACAO DE CAPOEIRA PERTO', 2.009, 'cep');
  $assoc->('93300000000202', 'CLUBE LONGE', 2.045, 'endereco');
  my $as = $P->ler($dbh, $INEP, hoje => '2094-03-01')->{associacoes};
  my @nossas = grep { $_->{cnpj} =~ /^9330000/ } @$as;
  is scalar(@nossas), 1, 'só a que está a até 3 km';
  is [ @{ $nossas[0] }{qw(nome area desde aproximada)} ], [ 'ASSOCIACAO DE CAPOEIRA PERTO', 'cultura e arte, esporte', '2010', 1 ], 'o nome, a área, o ano e a marca de aproximada';
  cmp_ok abs($nossas[0]{distancia_m} - 1000), '<', 20, 'a distância (~1 km)';
  cmp_ok $P->ler($dbh, $INEP, hoje => '2094-03-01')->{associacoes_total}, '>=', 1, 'o total a até 3 km';

  my $r = $A->atualizar($dbh, $INEP, hoje => '2094-03-01');
  my ($a) = grep { $_->{sinal} eq 'oficina_proec' } @{ $r->{apontes} };
  ok $a, 'o aponte gravado';
  like $a->{frase}, qr/^A escola recebeu R\$ 3\.000,00 do PDDE Escola e Comunidade em 2093/, '…com o valor do ano';
};

done_testing;
