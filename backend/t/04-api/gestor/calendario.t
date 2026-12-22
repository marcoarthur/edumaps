# t/04-api/gestor/calendario.t
# #1029: o calendário da escola e da rede. Só leitura: junta os prazos que já
# existem (ações, metas e fim dos planos vigentes; prazos do PDDE e janelas de
# adesão da rede; período eleitoral do Mural; apontes do assessor; reuniões;
# relações e tarefas), com a situação da tela de origem. A rede vê os prazos
# dela e, por dia, as ações das escolas (contagens). O .ics é para baixar.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Encode qw(decode);
use EduMaps::Model::Calendario;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
skip_all('tabelas do calendário ausentes (migrations não aplicadas)')
  unless $dbh->selectrow_array(q{SELECT to_regclass('clean.adesao_janelas') IS NOT NULL AND to_regclass('clean.mural_periodos_eleitorais') IS NOT NULL});

my $M     = 'EduMaps::Model::Calendario';
my $MUN   = 9910291;
my $OUT   = 9910292;
my $A     = '60102901';
my $B     = '60102902';
my $C     = '60102903';    # outra rede
my $P     = sprintf '%04d', $$ % 10000;
my $EMAIL = "cal.gestor.$P\@edumaps.test";
my $REDE  = "cal.rede.$P\@edumaps.test";
my $SENHA = 'senha123';
my $URL   = 'https://www.gov.br/mec/pt-br/assuntos/noticias/teste-1029';
my @I     = ($A, $B, $C);

my $limpar = sub {
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.relacoes WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.relacoes_entidades WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.autoavaliacoes WHERE cod_inep = ANY(?)', {}, \@I) if $dbh->selectrow_array(q{SELECT to_regclass('clean.autoavaliacoes')});
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.rede_pdde_prazos WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.adesao_janelas WHERE co_municipio = ANY(?) OR aviso_url = ?', {}, [ $MUN, $OUT ], $URL);
  $dbh->do('DELETE FROM clean.mural_periodos_eleitorais WHERE co_municipio = ANY(?)', {}, [ $MUN, $OUT ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@I);
  $dbh->do('DELETE FROM clean.gestores WHERE email IN (?, ?)', {}, $EMAIL, $REDE);
};
$limpar->();
END { $limpar->() if $dbh }

my $censo = $dbh->prepare(q{INSERT INTO clean.censo_escolas
  (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
  VALUES (2005, ?, ?, 3, ?, 'Vila 1029', 'ZZ', 1)});
$censo->execute($A, 'Escola Calendário A', $MUN);
$censo->execute($B, 'Escola Calendário B', $MUN);
$censo->execute($C, 'Escola de Outra Rede', $OUT);

# --- os planos -------------------------------------------------------------
my $plano = sub ($inep, $titulo, $sit, %o) {
  my ($pid) = $dbh->selectrow_array(q{INSERT INTO clean.planos_gestao (cod_inep, tipo, titulo, situacao, fim, arquivado_em)
    VALUES (?, 'acao', ?, ?, ?, ?) RETURNING id}, {}, $inep, $titulo, $sit, $o{fim}, $o{arquivado} ? '2094-01-01' : undef);
  my ($obj) = $dbh->selectrow_array(q{INSERT INTO clean.planos_objetivos (plano_id, titulo, ordem) VALUES (?, 'Obj', 1) RETURNING id}, {}, $pid);
  return ($pid, $obj);
};
my $acao = sub ($obj, $desc, $prazo, $sit = 'em_andamento', $exec = undef) {
  my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.planos_acoes (objetivo_id, descricao, situacao, prazo, executado_em, responsavel, concluida_em)
    VALUES (?, ?, ?, ?, ?, 'Coordenação', CASE WHEN ? = 'concluida' THEN now() END) RETURNING id}, {}, $obj, $desc, $sit, $prazo, $exec, $sit);
  return $id;
};
my ($pa, $oa) = $plano->($A, 'Plano 2094', 'vigente', fim => '2094-04-30');
my %a = (
  breve     => $acao->($oa, 'Comprar material', '2094-03-12'),
  prazo     => $acao->($oa, 'Pintar a quadra', '2094-04-20', 'nao_iniciada'),
  atrasada  => $acao->($oa, 'Consertar o portão', '2094-03-05', 'nao_iniciada'),
  executada => $acao->($oa, 'Pagar o eletricista', '2094-03-05', 'em_andamento', '2094-03-04'),
  cancelada => $acao->($oa, 'Ação cancelada', '2094-03-20', 'cancelada'),
  concluida => $acao->($oa, 'Ação concluída', '2094-03-20', 'concluida'),
);
$dbh->do(q{INSERT INTO clean.planos_metas (objetivo_id, descricao, sentido, alvo, prazo)
  VALUES (?, 'Frequência acima de 90%', 'aumentar', 90, '2094-04-01')}, {}, $oa);
my (undef, $or) = $plano->($A, 'Rascunho', 'rascunho');
my $a_rasc = $acao->($or, 'Ação do rascunho', '2094-03-12');
my (undef, $oq) = $plano->($A, 'Arquivado', 'vigente', arquivado => 1);
my $a_arq = $acao->($oq, 'Ação do arquivado', '2094-03-12');
my (undef, $ob) = $plano->($B, 'Plano B', 'vigente');
my $b1 = $acao->($ob, 'Ação da escola B', '2094-03-12');
my (undef, $oc) = $plano->($C, 'Plano C', 'vigente');
$acao->($oc, 'Ação de outra rede', '2094-03-12');

# --- o que a rede informa ------------------------------------------------------
$dbh->do(q{INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_execucao, prazo_prestacao)
  VALUES (3, ?, 2093, '2094-03-31', '2094-06-30')}, {}, $MUN);
$dbh->do(q{INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_execucao, prazo_prestacao)
  VALUES (3, ?, 2093, '2094-03-15', '2094-03-16')}, {}, $OUT);
my ($jid) = $dbh->selectrow_array(q{INSERT INTO clean.adesao_janelas (programa, inicio, fim, aviso_url, tp_dependencia, co_municipio)
  VALUES ('equidade-agua-campo', '2094-03-15', '2094-03-25', ?, 3, ?) RETURNING id}, {}, $URL, $MUN);
my ($eid) = $dbh->selectrow_array(q{INSERT INTO clean.mural_periodos_eleitorais (tp_dependencia, co_municipio, inicio, fim)
  VALUES (3, ?, '2094-04-01', '2094-04-10') RETURNING id}, {}, $MUN);

# --- a conta do gestor (antes da conta da rede: a confirmação vem depois) ----
$t->post_ok('/api/gestor/pesquisas/perfil', json => { cod_inep => $A, nome => 'Gestor Calendário', email => $EMAIL, senha => $SENHA })->status_is(200);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

# --- reuniões, relações e apontes -----------------------------------------------
my ($rid) = $dbh->selectrow_array(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, duracao_min, onde_label)
  VALUES (?, ?, 'Conselho escolar, 1ª reunião', '2094-03-18 19:00-03', 90, 'Sala 2') RETURNING id}, {}, $A, $gid);
$dbh->do(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, status)
  VALUES (?, ?, 'Reunião cancelada', '2094-03-19 19:00-03', 'cancelada')}, {}, $A, $gid);
my ($ent) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes_entidades (cod_inep, nome) VALUES (?, 'Conselho Tutelar') RETURNING id}, {}, $A);
my ($rel) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes (cod_inep, entidade_id, assunto, prazo)
  VALUES (?, ?, 'Ofício sobre transporte', '2094-03-08') RETURNING id}, {}, $A, $ent);
my ($tar) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes_tarefas (relacao_id, descricao, prazo)
  VALUES (?, 'Responder o ofício', '2094-03-14') RETURNING id}, {}, $rel);
my ($ap) = $dbh->selectrow_array(q{INSERT INTO clean.assessor_apontes (cod_inep, sinal, chave, versao, frase, prazo, dados)
  VALUES (?, 'saldo_parado', 'teste-1029', 'v', 'Há saldo do PDDE parado há mais de 120 dias.', '2094-03-25',
          '{"desde": "209310", "valor": 1000, "limiar_dias": 120}') RETURNING id}, {}, $A);
$dbh->do(q{INSERT INTO clean.assessor_apontes (cod_inep, sinal, chave, versao, frase, prazo)
  VALUES (?, 'prestacao_chegando', 'teste-1029', 'v', 'A prestação de contas está chegando.', '2094-03-31')}, {}, $A);

# #1044 (OE-04): o dia da autoavaliação do Indique
my ($av1) = $dbh->selectrow_array(q{INSERT INTO clean.autoavaliacoes (cod_inep, ano, realizada_em)
  VALUES (?, 2094, '2094-03-20') RETURNING id}, {}, $A);
my ($av0) = $dbh->selectrow_array(q{INSERT INTO clean.autoavaliacoes (cod_inep, ano, realizada_em, situacao, concluida_em)
  VALUES (?, 2093, '2094-03-05', 'concluida', now()) RETURNING id}, {}, $A);
$dbh->do(q{INSERT INTO clean.autoavaliacoes (cod_inep, ano, realizada_em) VALUES (?, 2094, '2094-03-21')}, {}, $B);
$dbh->do(q{INSERT INTO clean.autoavaliacoes (cod_inep, ano) VALUES (?, 2092)}, {}, $A);

my $HOJE = '2094-03-10';
my ($p) = $M->periodo($dbh, '2094-03-01', '2094-04-30', $HOJE);
my $por_id = sub ($lista) { +{ map { ($_->{id} => $_) } @$lista } };

subtest 'o período' => sub {
  my ($d) = $M->periodo($dbh, undef, undef, $HOJE);
  is [ @$d{qw(de ate hoje)} ], [ '2094-03-01', '2094-05-09', $HOJE ], 'padrão: do início do mês a 60 dias de hoje';
  is [ $M->periodo($dbh, '2094-13-01') ]->[1], 'Data inválida (AAAA-MM-DD).', 'data impossível';
  is [ $M->periodo($dbh, 'ontem') ]->[1], 'Data inválida (AAAA-MM-DD).', 'formato';
  like [ $M->periodo($dbh, '2094-03-10', '2094-03-01') ]->[1], qr/antes do início/, 'fim antes do início';
  like [ $M->periodo($dbh, '2094-01-01', '2095-12-31') ]->[1], qr/no máximo 400 dias/, 'período longo demais';
};

subtest 'a escola: cada fonte, com a situação da tela de origem' => sub {
  my $c = $M->escola($dbh, $A, $p);
  my $i = $por_id->($c->{itens});
  my $at = $por_id->($c->{atrasados});
  is $c->{escola}{nome}, 'Escola Calendário A', 'a escola';

  is $i->{"acao-$a{breve}"}{situacao}, 'vence_em_breve', 'ação em 2 dias: vence em breve';
  is $i->{"acao-$a{breve}"}{link}, "/gestor/planos/$pa", '…com o link do plano';
  like $i->{"acao-$a{breve}"}{detalhe}, qr/Plano: Plano 2094 · Responsável: Coordenação/, '…e o responsável';
  is $i->{"acao-$a{prazo}"}{situacao}, 'no_prazo', 'ação em 41 dias: no prazo';
  is $at->{"acao-$a{atrasada}"}{situacao}, 'atrasado', 'ação vencida e não iniciada: atrasada, no alto';
  ok !$i->{"acao-$a{atrasada}"}, '…e não repete na lista';
  is $i->{"acao-$a{executada}"}{situacao}, 'feito', 'executada até o prazo: não está atrasada (#760)';
  is $i->{"acao-$a{concluida}"}{situacao}, 'feito', 'concluída: feita';
  ok !$i->{"acao-$a{cancelada}"}, 'cancelada: fora';
  ok !$i->{"acao-$a_rasc"} && !$i->{"acao-$a_arq"}, 'só os planos vigentes e não arquivados';
  ok !$i->{"acao-$b1"}, 'nada de outra escola';
  my ($meta) = grep { $_->{tipo} eq 'meta' } @{ $c->{itens} };
  is [ @$meta{qw(data situacao)} ], [ '2094-04-01', 'evento' ], 'a meta é um marco, sem atraso';
  is $i->{"plano-$pa"}{titulo}, 'Fim da vigência do plano: Plano 2094', 'o fim do plano';

  is $i->{'pdde_execucao-2093'}{situacao}, 'vence_em_breve', 'PDDE em 21 dias: vence em breve (30 dias, como a prestação)';
  is $i->{'pdde_execucao-2093'}{link}, '/gestor/dinheiro', '…com o link do dinheiro';
  ok !$i->{'pdde_prestacao-2093'}, 'a prestação de junho está fora do período';
  is [ @{ $i->{"adesao-$jid"} }{qw(data fim situacao)} ], [ '2094-03-15', '2094-03-25', 'janela' ], 'a janela de adesão da rede';
  is $i->{"eleitoral-$eid"}{fim}, '2094-04-10', 'o período eleitoral do Mural';

  is [ @{ $i->{"reuniao-$rid"} }{qw(data hora situacao)} ], [ '2094-03-18', '19:00', 'evento' ], 'a reunião, na hora local';
  ok !grep({ $_->{titulo} eq 'Reunião: Reunião cancelada' } @{ $c->{itens} }), 'a cancelada fica fora';
  is $at->{"relacao-$rel"}{situacao}, 'atrasado', 'a relação vencida';
  is $i->{"relacao_tarefa-$tar"}{situacao}, 'vence_em_breve', 'a tarefa em 4 dias';
  is $i->{"relacao_tarefa-$tar"}{link}, "/gestor/relacoes/$rel", '…com o link da relação';
  is $i->{"aponte-$ap"}{situacao}, 'no_prazo', 'o aponte do assessor';
  ok !grep({ $_->{tipo} eq 'aponte' && $_->{titulo} =~ /prestação/ } @{ $c->{itens} }), 'o aponte da prestação não repete o prazo do PDDE';

  is [ @{ $i->{"autoavaliacao-$av1"} }{qw(data situacao titulo link)} ],
    [ '2094-03-20', 'evento', 'Autoavaliação da escola (Indique 2094)', '/gestor/autoavaliacao' ], 'o dia da autoavaliação em registro (#1044)';
  is $i->{"autoavaliacao-$av0"}{situacao}, 'feito', 'a concluída: feita';
  is scalar(grep { $_->{tipo} eq 'autoavaliacao' } @{ $c->{itens} }), 2, 'sem data, ou de outra escola: fora';
  is $c->{resumo}{atrasados}, 2, 'resumo: 2 atrasados (a ação e a relação)';
  is $c->{resumo}{proximo}{id}, "acao-$a{breve}", 'o próximo prazo';
  my @datas = map { $_->{data} } @{ $c->{itens} };
  is \@datas, [ sort @datas ], 'em ordem de data';

  my $s = $M->escola($dbh, $A, $p, sem_apontes => 1);
  ok !grep({ $_->{tipo} eq 'aponte' } @{ $s->{itens} }, @{ $s->{atrasados} }), 'sem a conta confirmada, sem os apontes (#897)';
};

subtest 'a rede: os prazos dela e as contagens por dia' => sub {
  my $escolas = [ { cod_inep => $A + 0, nome => 'Escola Calendário A' }, { cod_inep => $B + 0, nome => 'Escola Calendário B' } ];
  my $r = $M->rede($dbh, [ [ 3, $MUN ] ], $escolas, $p);
  my $i = $por_id->($r->{itens});
  is $i->{'pdde_execucao-2093'}{link}, '/rede/dinheiro', 'o prazo do PDDE da rede';
  ok $i->{"adesao-$jid"} && $i->{"eleitoral-$eid"}, 'a janela de adesão e o período eleitoral';
  ok !grep({ $_->{tipo} eq 'acao' } @{ $r->{itens} }), 'nenhuma ação de escola como item (decisão de 20/12)';
  my ($d12) = grep { $_->{data} eq '2094-03-12' } @{ $r->{acoes_por_dia} };
  is $d12->{acoes}, 2, 'dia 12: duas ações (uma de cada escola)';
  is [ sort map { $_->{nome} } @{ $d12->{escolas} } ], [ 'Escola Calendário A', 'Escola Calendário B' ], '…com as escolas';
  ok !grep({ $_->{data} lt $HOJE } @{ $r->{acoes_por_dia} }), 'as de antes de hoje não entram por dia';
  is $r->{escolas_com_atrasos}, [ { cod_inep => $A + 0, nome => 'Escola Calendário A', acoes => 1, desde => '2094-03-05' } ],
     'a escola com ação atrasada';
  is $r->{resumo}{acoes_no_periodo}, 3, '3 ações no período (A: 12/03 e 20/04; B: 12/03)';
};

subtest 'o .ics' => sub {
  my $c = $M->escola($dbh, $A, $p);
  my $txt = $M->ics('EduMaps: Escola, A', $M->preparar_ics($dbh, [ @{ $c->{atrasados} }, @{ $c->{itens} } ]),
                    base => 'https://edumaps.test', uid_sufixo => "-$A", stamp => '20940310T120000Z');
  like $txt, qr/\ABEGIN:VCALENDAR\r\nVERSION:2.0\r\n/, 'o cabeçalho, com CRLF';
  like $txt, qr/X-WR-CALNAME:EduMaps: Escola\\, A\r\n/, 'a vírgula escapada';
  like $txt, qr/UID:acao-$a{breve}-$A\@edumaps\r\n/, 'o UID estável';
  like $txt, qr/DTSTART;VALUE=DATE:20940312\r\nDTEND;VALUE=DATE:20940313\r\n/, 'dia inteiro: o DTEND é o dia seguinte';
  like $txt, qr/DTSTART;VALUE=DATE:20940315\r\nDTEND;VALUE=DATE:20940326\r\n/, 'a janela: do início ao dia seguinte ao fim';
  like $txt, qr/DTSTART;TZID=America\/Sao_Paulo:20940318T190000\r\nDTEND;TZID=America\/Sao_Paulo:20940318T203000\r\n/, 'a reunião: a hora e a duração';
  like $txt, qr/URL:https:\/\/edumaps.test\/gestor\/planos\/$pa\r\n/, 'o link da tela';
  my $n_ev = () = $txt =~ /BEGIN:VEVENT/g;
  is $n_ev, @{ $c->{atrasados} } + @{ $c->{itens} }, 'um evento por item';
  my @longas = grep { length(Encode::encode('UTF-8', $_)) > 75 } split /\r\n/, $txt;
  is \@longas, [], 'nenhuma linha passa de 75 octetos';
  my $longo = $M->ics('x', [ { id => 'l', data => '2094-03-01', fim_ics => '2094-03-02', titulo => 'ação ' x 40 } ]);
  my ($summary) = $longo =~ /(SUMMARY:.*?)\r\n(?! )/s;
  (my $junto = $summary) =~ s/\r\n //g;
  is $junto, 'SUMMARY:' . ('ação ' x 40), 'a linha dobrada volta inteira';
};

# --- as rotas ----------------------------------------------------------------
my $token = $t->post_ok('/api/gestor/login', json => { email => $EMAIL, senha => $SENHA })->status_is(200)->tx->res->json->{token};
my $H = { Authorization => "Bearer $token" };
my $Q = '?de=2094-03-01&ate=2094-04-30';

subtest 'a rota da escola' => sub {
  $t->get_ok("/api/gestor/$A/calendario$Q")->status_is(401);
  $t->get_ok("/api/gestor/$B/calendario$Q", $H)->status_is(403);
  $t->get_ok("/api/gestor/$A/calendario?de=2094-03-40", $H)->status_is(400)->json_like('/error' => qr/Data inválida/);
  $t->get_ok("/api/gestor/$A/calendario$Q", $H)->status_is(200)
    ->json_is('/de' => '2094-03-01')->json_is('/escola/cod_inep' => $A + 0);
  my $j = $t->tx->res->json;
  ok scalar(grep { $_->{id} eq "acao-$a{breve}" } @{ $j->{itens} }), 'a ação no calendário';
  # os apontes: a regra (só com a conta confirmada, #897) é testada no modelo
  # e no subteste da conta não confirmada; aqui o assessor pode reavaliar e
  # encerrar o aponte fictício do teste, então não se conta com ele

  $t->get_ok("/api/gestor/$A/calendario/ics$Q", $H)->status_is(200)
    ->header_like('Content-Type' => qr{^text/calendar; charset=utf-8})
    ->header_like('Content-Disposition' => qr/attachment; filename="calendario-$A\.ics"/)
    ->header_is('Cache-Control' => 'no-store');
  my $body = decode('UTF-8', $t->tx->res->body);
  like $body, qr/BEGIN:VCALENDAR.*SUMMARY:Comprar material.*END:VCALENDAR/s, 'o arquivo com os eventos';
  $t->get_ok("/api/gestor/$B/calendario/ics$Q", $H)->status_is(403);
};

# a conta de rede do município: a do gestor passa a precisar de confirmação
my $pm = $t->app->model('Pesquisa');
my $cr = $pm->rede_conta_criar(undef, { nome => 'Rede Calendário', email => $REDE, cargo => 'Técnica' });
$pm->rede_convite_aceitar($cr->{convite}{token}, $SENHA);
$pm->rede_vinculo_conceder(undef, $cr->{conta}{id}, 3, $MUN);
my $HR = { Authorization => 'Bearer ' . $t->post_ok('/api/gestor/login', json => { email => $REDE, senha => $SENHA })->tx->res->json->{token} };

subtest 'conta ainda não confirmada pela rede: o calendário sem os apontes' => sub {
  my $conf = $pm->gestor_confirmacao($dbh->selectrow_hashref('SELECT * FROM clean.gestores WHERE id = ?', {}, $gid));
  plan skip_all => 'a confirmação não é exigida nesta base' unless $conf->{exigida} && $conf->{situacao} ne 'confirmada';
  $t->get_ok("/api/gestor/$A/calendario$Q", $H)->status_is(200);
  my $j = $t->tx->res->json;
  ok !grep({ $_->{tipo} eq 'aponte' } @{ $j->{itens} }, @{ $j->{atrasados} }), 'os apontes ficam de fora (#897)';
  ok scalar(grep { $_->{id} eq "acao-$a{breve}" } @{ $j->{itens} }), 'o resto continua';
};

subtest 'a rota da rede' => sub {
  $t->get_ok("/api/rede/calendario$Q")->status_is(401);
  $t->get_ok("/api/rede/calendario$Q", $H)->status_is(403);
  $t->get_ok("/api/rede/calendario$Q", $HR)->status_is(200);
  my $j = $t->tx->res->json;
  my ($d12) = grep { $_->{data} eq '2094-03-12' } @{ $j->{acoes_por_dia} };
  is $d12->{acoes}, 2, 'as ações das duas escolas da rede';
  ok !grep({ $_->{nome} eq 'Escola de Outra Rede' } map { @{ $_->{escolas} } } @{ $j->{acoes_por_dia} }), 'nada de outra rede';
  ok scalar(grep { $_->{id} eq 'pdde_execucao-2093' } @{ $j->{itens} }), 'o prazo do PDDE da rede';
  ok !grep({ $_->{data} eq '2094-03-16' } @{ $j->{itens} }), 'nem o prazo do PDDE de outra rede';

  $t->get_ok("/api/rede/calendario/ics$Q", $HR)->status_is(200)->header_like('Content-Type' => qr{^text/calendar});
  my $body = decode('UTF-8', $t->tx->res->body);
  like $body, qr/SUMMARY:2 ações de 2 escolas vencem/, 'um evento por dia com as ações das escolas';
  like $body, qr/Escola Calendário A \(1\)\\; Escola Calendário B \(1\)|Escola Calendário B \(1\)\\; Escola Calendário A \(1\)/, '…com as escolas na descrição';
};

done_testing;
