# t/02-models/assessor.t
# #855 (épico #854): o perfil da escola e os sinais de regra do assessor
# (assessor-v1). Cada regra dispara e não dispara; "parado" só para quem
# registra o PDDE no plano (AS-02); o rastro grava e encerra; a versão é a
# mesma no modelo e no documento de método.
use lib qw(t/lib lib);
use Imports;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::File qw(path);
use Test::Mojo;
use EduMaps::Model::Assessor;

my $M = 'EduMaps::Model::Assessor';
my $V = $EduMaps::Model::Assessor::Versao::VERSAO;

sub sinais ($p) { +{ map { ($_->{sinal} => $_) } @{ $M->sinais($p) } } }

# um perfil mínimo, com o que cada regra lê
sub perfil (%o) {
  return {
    pdde => { ano => 2085, acompanha => 0, saldo_parado => undef, saldo_parado_dias => 120,
              recebido => { total => 5000, custeio => 3000, capital => 2000 }, ultimo_pagamento => '2085-04-10',
              pendencia => undef, %{ $o{pdde} // {} } },
    manutencao => { essenciais_abertas => $o{nec} // [] },
    prestacao  => $o{prestacao} // [],
  };
}

subtest 'versão' => sub {
  like $V, qr/^assessor-v\d+$/, 'formato assessor-vN';
  my @h = @EduMaps::Model::Assessor::Versao::HISTORICO;
  is $h[0]{versao}, $V, 'topo do histórico';
  my $doc = path('..')->child('docs/analises/assessor.md')->slurp('UTF-8');
  my ($no_doc) = $doc =~ /\*\*Versão do método\*\*: `([^`]+)`/;
  is $no_doc, $V, 'cabeçalho de docs/analises/assessor.md';
};

subtest 'o dinheiro: parado só para quem registra (AS-02)' => sub {
  my $s = sinais(perfil());
  ok $s->{pdde_sem_registro}, 'não registra e recebeu: sem registro';
  ok !$s->{saldo_parado}, '…e nunca "parado"';
  unlike $s->{pdde_sem_registro}{frase}, qr/parad/i, 'a frase não diz parado';
  like $s->{pdde_sem_registro}{frase}, qr/R\$ 5\.000,00 do PDDE em 2085 \(último pagamento em 10\/04\/2085\)/, 'o valor, o ano e a data';
  is $s->{pdde_sem_registro}{chave}, 'ano:2085', 'chave pelo ano';

  ok !sinais(perfil(pdde => { recebido => { total => 0, custeio => 0, capital => 0 } }))->{pdde_sem_registro}, 'sem repasse: nada';
  ok !sinais(perfil(pdde => { ano => undef }))->{pdde_sem_registro}, 'sem ano de repasse: nada';

  $s = sinais(perfil(pdde => { acompanha => 1, saldo_parado => { valor => 1234.5, desde => '208503', dias => 150 } }));
  ok $s->{saldo_parado}, 'registra e tem saldo parado';
  ok !$s->{pdde_sem_registro}, '…sem o aponte de quem não registra';
  like $s->{saldo_parado}{frase}, qr/R\$ 1\.234,50 do PDDE sem gasto registrado no plano desde março de 2085 \(há 150 dias\)/, 'a frase';
  is $s->{saldo_parado}{dados}{limiar_dias}, 120, 'o limiar no rastro';
  ok !sinais(perfil(pdde => { acompanha => 1 }))->{saldo_parado}, 'registra e gasta: nada';
};

subtest 'as necessidades essenciais sem fonte, num aponte só (AS-01)' => sub {
  my @nec = map { +{ id => $_, descricao => "Item $_", fonte_recurso => undef } } 1 .. 5;
  my $s = sinais(perfil(nec => [ @nec, { id => 9, descricao => 'Com fonte', fonte_recurso => 'pdde' } ]));
  my $a = $s->{necessidade_sem_fonte};
  ok $a, 'dispara';
  like $a->{frase}, qr/^5 necessidade\(s\) .* \(Item 1, Item 2, Item 3 e mais 2\)\. Em 2085 .* R\$ 3\.000,00 de custeio e R\$ 2\.000,00 de capital/, 'uma frase, a lista curta e o recebido';
  is scalar @{ $a->{dados}{necessidades} }, 5, 'a com fonte fica fora';
  ok !sinais(perfil(nec => [ { id => 9, descricao => 'Com fonte', fonte_recurso => 'fundeb' } ]))->{necessidade_sem_fonte}, 'todas com fonte: nada';
  ok !sinais(perfil(nec => \@nec, pdde => { recebido => { total => 0, custeio => 0, capital => 0 } }))->{necessidade_sem_fonte}, 'sem PDDE: nada';
};

subtest 'a prestação chegando (AS-05)' => sub {
  my $x = { exercicio => 2085, acoes => 3, sem_consulta => 2, vedacao_sem_decisao => 1, prazo => '2085-12-31', prazo_fonte => 'fim_do_exercicio', dias => 30 };
  my $a = sinais(perfil(prestacao => [$x]))->{prestacao_chegando};
  ok $a, 'dispara a 30 dias';
  like $a->{frase}, qr/termina em 31\/12\/2085 \(a rede não informou o prazo.*2 ação\(ões\) PDDE sem consulta às normas e 1 com a vedação apontada e sem decisão/, 'sem o prazo da rede, o fim do exercício';
  is $a->{prazo}, '2085-12-31', 'o prazo';
  $a = sinais(perfil(prestacao => [{ %$x, prazo => '2085-11-30', prazo_fonte => 'rede' }]))->{prestacao_chegando};
  like $a->{frase}, qr/vence em 30\/11\/2085 \(prazo da rede\)/, 'com o prazo da rede';
  ok !sinais(perfil(prestacao => [{ %$x, dias => 61 }]))->{prestacao_chegando}, 'longe do prazo: nada';
  ok !sinais(perfil(prestacao => [{ %$x, dias => -1 }]))->{prestacao_chegando}, 'prazo vencido: nada';
  ok !sinais(perfil(prestacao => [{ %$x, sem_consulta => 0, vedacao_sem_decisao => 0 }]))->{prestacao_chegando}, 'tudo consultado e decidido: nada';
};

subtest 'a pendência no FNDE' => sub {
  my $a = sinais(perfil(pdde => { pendencia => { uex => 0, eex => 1, exercicio => 2084 } }))->{pendencia_fnde};
  like $a->{frase}, qr/pendência da rede \(EEx\/EM\).*exercício 2084\. A pendência é da prefeitura/, 'a da rede';
  is $a->{chave}, 'exercicio:2084:eex', 'chave';
  $a = sinais(perfil(pdde => { pendencia => { uex => 1, eex => 0, exercicio => 2084 } }))->{pendencia_fnde};
  like $a->{frase}, qr/da escola \(UEx\).*Confira no PDDE Info/, 'a da escola';
  ok !sinais(perfil())->{pendencia_fnde}, 'sem pendência: nada';
  # #893 (AE-03): o que já custou
  $a = sinais(perfil(pdde => { ano => 2085, recebido => { total => 0, custeio => 0, capital => 0 }, pendencia => { uex => 1, eex => 0, exercicio => 2085 } }))->{pendencia_fnde};
  like $a->{frase}, qr/exercício 2085\. O PDDE Info não registra pagamento à escola em 2085\. Confira/, 'sem pagamento no exercício da pendência: dito';
  is $a->{dados}{sem_pagamento_no_ano}, 1, '…no rastro';
  $a = sinais(perfil(pdde => { ano => 2085, pendencia => { uex => 1, eex => 0, exercicio => 2084 } }))->{pendencia_fnde};
  unlike $a->{frase}, qr/não registra pagamento/, 'pendência de outro exercício: nada a dizer do pagamento';
};

subtest '#893 (AE-01, AE-03): a ordem fixa dos sem prazo, sem nota' => sub {
  my $i = 0;
  my @a = map { +{ id => ++$i, sinal => $_->[0], prazo => $_->[1] } }
    ([programa_elegivel => undef], [pdde_sem_registro => undef], [necessidade_sem_fonte => undef], [pendencia_fnde => undef],
     [prestacao_chegando => '2085-11-30'], [adesao_aberta => '2085-10-01']);
  is [ map { $_->{sinal} } @{ $M->ordenar(\@a) } ],
     [qw(adesao_aberta prestacao_chegando pendencia_fnde necessidade_sem_fonte pdde_sem_registro programa_elegivel)],
     'o prazo primeiro; depois a pendência, o que a escola resolve e os convites';
};

subtest '#867: custeio ou capital acima do recebido' => sub {
  my $nat = sub (%x) { [ { exercicio => 2085, acoes => 3, sem_natureza => 0, sem_valor => 0,
                           recebido => { custeio => 600, capital => 400 }, planejado => { custeio => 0, capital => 0 }, %x } ] };
  my $p = perfil(); $p->{natureza} = $nat->(planejado => { custeio => 500, capital => 450.5 });
  my $a = sinais($p)->{natureza_excede};
  ok $a, 'capital acima do recebido: dispara';
  is $a->{chave}, 'exercicio:2085', 'chave pelo exercício';
  is $a->{dados}{excede}, ['capital'], 'só o capital excede';
  like $a->{frase}, qr/O plano usa R\$ 450,50 de capital do PDDE em 2085, e a escola recebeu R\$ 400,00 de capital no ano\./, 'os dois valores';
  like $a->{frase}, qr/saldo reprogramado de anos anteriores não entra na conta/, 'o aviso do reprogramado';
  unlike $a->{frase}, qr/sem a natureza/, 'sem ação sem natureza: não diz';
  unlike $a->{frase}, qr/compre|solicite/i, 'aponta, não prescreve';

  $p->{natureza} = $nat->(planejado => { custeio => 700, capital => 450 }, sem_natureza => 2);
  $a = sinais($p)->{natureza_excede};
  is $a->{dados}{excede}, [qw(custeio capital)], 'as duas categorias';
  like $a->{frase}, qr/R\$ 700,00 de custeio.*R\$ 450,00 de capital/s, 'as duas na frase';
  like $a->{frase}, qr/2 ação\(ões\) PDDE do ano sem a natureza informada/, 'as sem natureza, à parte';

  $p->{natureza} = $nat->(planejado => { custeio => 600, capital => 400 }, sem_natureza => 5);
  ok !sinais($p)->{natureza_excede}, 'fecha (igual ao recebido) e só há ações sem natureza: nada';
  $p->{natureza} = $nat->(planejado => { custeio => 900, capital => 0 }, recebido => { custeio => 0, capital => 0 });
  ok !sinais($p)->{natureza_excede}, 'sem repasse no ano: nada';
  $p->{natureza} = $nat->(planejado => { custeio => 0, capital => 10 }, recebido => { custeio => 600, capital => 0 });
  like sinais($p)->{natureza_excede}{frase}, qr/recebeu R\$ 0,00 de capital/, 'recebeu só custeio e planeja capital: dispara';

  my $g = $M->guia('natureza_excede', { ano => 2085 });
  like $g->{sugestao}{acao}{descricao}, qr/Rever a natureza \(custeio ou capital\) e o valor das ações PDDE de 2085/, 'a sugestão';
  is $g->{sugestao}{necessidade}, undef, 'não vira necessidade';
  is $g->{link}, '/gestor/dinheiro', 'a tela do dinheiro';
};

# --- integração: o perfil lido do banco, o rastro e a API ------------------
my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('clean.assessor_apontes ausente (migration nao aplicada)')
  unless $dbh->selectrow_array("SELECT to_regclass('clean.assessor_apontes')");

my $A     = '60855001';
my $B     = '60855002';
my $MUN   = 9985501;
my $EMAIL = sprintf 'assessor.%d@edumaps.test', $$;
my $SENHA = 'senha123';
my $limpar = sub {
  my $i = [ $A, $B ];
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?)', {}, $i);
  $dbh->do('DELETE FROM clean.rede_pdde_prazos WHERE co_municipio = ?', {}, $MUN);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, $i);
};
$limpar->();
END { $limpar->() if $limpar; $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL) if $dbh }

$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
           VALUES (2025, ?, 'Escola Assessor', 3, ?, 'Vila Assessor', 'ZZ', 1), (2025, ?, 'Outra', 3, ?, 'Vila Assessor', 'ZZ', 1)}, {}, $A, $MUN, $B, $MUN);
$dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_capital, pago_total, data_pagamento, pc_texto)
           VALUES (2085, ?, 'ZZ', 'PDDE / PDDE Basico - 1 Parcela', 'TESTE', 600, 400, 1000, '2085-05-02',
                   'UEx: Há pendência de prestação de contas | EEx/EM: Não foi identificada pendência')}, {}, $A);
$dbh->do(q{INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria) VALUES (?, 'gestor', 'teste855', 'Telhado da cozinha', 'essencial')}, {}, $A);
my ($p) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo) VALUES (?, 'acao', 'Plano') RETURNING id}, {}, $A);
my ($o) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'PDDE', 1) RETURNING id}, {}, $p);
my ($acao) = $dbh->selectrow_array(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, fonte_recurso, prazo, situacao)
                                      VALUES (?, 'Comprar material', 'pdde', '2085-11-01', 'nao_iniciada') RETURNING id}, {}, $o);

subtest 'o perfil e o rastro' => sub {
  my $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  is $r->{versao}, $V, 'versão';
  my $pf = $r->{perfil};
  is $pf->{escola}{procedencia}{ano}, 2025, 'procedência do Censo';
  is $pf->{pdde}{recebido}, { total => 1000, custeio => 600, capital => 400 }, 'o recebido de 2085';
  is $pf->{pdde}{procedencia}{ano}, 2085, 'procedência do PDDE';
  ok $pf->{pdde}{acompanha}, 'tem ação PDDE: acompanha';
  my ($ex) = grep { $_->{exercicio} == 2085 } @{ $pf->{prestacao} };
  is [ @$ex{qw(acoes sem_consulta prazo prazo_fonte dias)} ], [ 1, 1, '2085-12-31', 'fim_do_exercicio', 30 ], 'a prestação de 2085';

  my %a = map { ($_->{sinal} => $_) } @{ $r->{apontes} };
  is [ sort keys %a ], [qw(necessidade_sem_fonte pendencia_fnde prestacao_chegando)], 'os apontes (acompanha: sem o de quem não registra)';
  is $a{pendencia_fnde}{dados}{uex}, 1, 'os dados no rastro';
  my ($versao) = $dbh->selectrow_array(q{SELECT DISTINCT versao FROM clean.assessor_apontes WHERE cod_inep = ?}, {}, $A);
  is $versao, $V, 'a versão gravada';

  # com o prazo da rede, a frase muda e o aponte é o mesmo (atualizado)
  $dbh->do(q{INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_prestacao) VALUES (3, ?, 2085, '2085-12-20')}, {}, $MUN);
  $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  my ($pc) = grep { $_->{sinal} eq 'prestacao_chegando' } @{ $r->{apontes} };
  like $pc->{frase}, qr/vence em 20\/12\/2085 \(prazo da rede\)/, 'o prazo da rede';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.assessor_apontes WHERE cod_inep = ? AND sinal = 'prestacao_chegando'}, {}, $A), 1, 'upsert, não duplica';

  # deixou de valer: encerra
  $dbh->do(q{UPDATE clean.manutencao_necessidades SET fonte_recurso = 'pdde' WHERE cod_inep = ?}, {}, $A);
  $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  ok !(grep { $_->{sinal} eq 'necessidade_sem_fonte' } @{ $r->{apontes} }), 'a necessidade com fonte some dos abertos';
  is $dbh->selectrow_array(q{SELECT situacao FROM clean.assessor_apontes WHERE cod_inep = ? AND sinal = 'necessidade_sem_fonte'}, {}, $A), 'encerrado', '…e fica encerrada no rastro';

  # sem plano PDDE: "sem registro", nunca "parado"
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ?', {}, $A);
  $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  my %b = map { ($_->{sinal} => 1) } @{ $r->{apontes} };
  ok $b{pdde_sem_registro} && !$b{saldo_parado}, 'sem plano: sem registro';
  is $M->atualizar($dbh, '60855999')->{perfil}, undef, 'escola que não existe: sem perfil';
};

subtest '#867: o perfil soma as ações PDDE por natureza' => sub {
  my ($pl) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo) VALUES (?, 'acao', 'Plano 867') RETURNING id}, {}, $A);
  my ($ob) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'PDDE', 1) RETURNING id}, {}, $pl);
  my $ins = $dbh->prepare(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, fonte_recurso, natureza, prazo, situacao, custo_previsto, custo_executado, executado_em)
                            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id});
  $ins->execute($ob, 'Estante', 'pdde', 'capital', '2085-06-01', 'nao_iniciada', 300, undef, undef);
  $ins->execute($ob, 'Projetor', 'pdde', 'capital', '2085-06-01', 'em_andamento', 999, 250, '2085-07-01');   # conta o executado
  $ins->execute($ob, 'Papel', 'pdde', 'custeio', '2085-06-01', 'nao_iniciada', 100, undef, undef);
  $ins->execute($ob, 'Sem natureza', 'pdde', undef, '2085-06-01', 'nao_iniciada', 80, undef, undef);
  $ins->execute($ob, 'Sem valor', 'pdde', 'custeio', '2085-06-01', 'nao_iniciada', undef, undef, undef);
  $ins->execute($ob, 'Cancelada', 'pdde', 'capital', '2085-06-01', 'cancelada', 5000, undef, undef);
  $ins->execute($ob, 'Fundeb', 'fundeb', 'capital', '2085-06-01', 'nao_iniciada', 5000, undef, undef);
  $ins->execute($ob, 'Outro ano', 'pdde', 'capital', '2083-06-01', 'nao_iniciada', 5000, undef, undef);

  my $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  my ($n) = grep { $_->{exercicio} == 2085 } @{ $r->{perfil}{natureza} };
  is $n->{planejado}, { custeio => 100, capital => 550 }, 'o executado no lugar do previsto; sem cancelada, sem outra fonte, sem outro ano';
  is $n->{recebido}, { custeio => 600, capital => 400 }, 'o recebido no ano';
  is [ @$n{qw(acoes sem_natureza sem_valor)} ], [ 5, 1, 1 ], 'as ações, as sem natureza e as sem valor';
  my ($a) = grep { $_->{sinal} eq 'natureza_excede' } @{ $r->{apontes} };
  ok $a, 'o aponte aberto';
  like $a->{frase}, qr/R\$ 550,00 de capital.*R\$ 400,00 de capital.*1 ação\(ões\) PDDE do ano sem a natureza/s, 'a frase';
  ok exists $a->{normas}, 'o que a norma permite (#858)';
  is $a->{link}, '/gestor/dinheiro', 'a tela';

  # o gestor corrige: o capital fecha e o aponte encerra
  $dbh->do(q{UPDATE clean.planos_acoes SET custo_previsto = 150 WHERE objetivo_id = ? AND descricao = 'Estante'}, {}, $ob);
  $r = $M->atualizar($dbh, $A, hoje => '2085-12-01');
  ok !(grep { $_->{sinal} eq 'natureza_excede' } @{ $r->{apontes} }), 'fecha: some dos abertos';
  is $dbh->selectrow_array(q{SELECT situacao FROM clean.assessor_apontes WHERE cod_inep = ? AND sinal = 'natureza_excede'}, {}, $A),
    'encerrado', '…e encerra no rastro';
  $dbh->do('DELETE FROM clean.planos_gestao WHERE id = ?', {}, $pl);
};

subtest 'a API: só a escola da conta' => sub {
  $t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Assessor', email => $EMAIL, senha => $SENHA })->status_is(200);
  my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
  my $auth = { Authorization => "Bearer $token" };
  $t->get_ok("/api/gestor/$A/assessor", $auth)->status_is(200)->json_is('/versao', $V)
    ->json_is('/perfil/escola/cod_inep', $A)->json_has('/apontes/0/frase');
  $t->get_ok("/api/gestor/$B/assessor", $auth)->status_is(403);
  $t->get_ok("/api/gestor/$A/assessor")->status_is(401);
};

done_testing;
