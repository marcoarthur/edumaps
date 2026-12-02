use lib qw(t/lib lib);
use strict;
use warnings;
use utf8;
use Test::More;
use Mojo::Log;
use Mojo::File qw(path);
use Mojo::JSON qw(decode_json false);
use File::Temp qw(tempdir);

# =====================================================================
# #720: a execução orçamentária da educação por subfunção (modo
# `execucao` do job SICONFI). Sem rede: o UA devolve um recorte REAL de
# Taubaté 2024 (RREO Anexo 02 do 6º bimestre e DCA Anexo I-E), salvo em
# t/fixtures/siconfi. O que se verifica:
#   1. as subfunções da educação saem pelo nome (e 'FU12 - ...'), e a soma
#      delas fecha com o total da Educação;
#   2. o bloco intraorçamentário e as outras funções ficam de fora;
#   3. o pago vem do DCA, e o da 'Demais' é o resíduo do total;
#   4. sem DCA, o pago fica nulo (ausência, nunca zero);
#   5. o RREO Simplificado é o fallback do município pequeno;
#   6. os bimestres tentados: o 6º no exercício fechado, o último
#      publicado no ano em curso;
#   7. a carga com BD real é idempotente.
# =====================================================================

my $JOB = 'EduMaps::Ingestion::Job::SICONFI';
require_ok($JOB);

my $FIX = path('t/fixtures/siconfi');
my $RREO = decode_json($FIX->child('rreo_anexo02_3554102_2024_6.json')->slurp);
my $DCA  = decode_json($FIX->child('dca_ie_3554102_2024.json')->slurp);
my $A14  = decode_json($FIX->child('rreo_anexo14_3554102_2024_6.json')->slurp);   # #721
my $A14V = decode_json($FIX->child('rreo_anexo14_2309300_2024_6.json')->slurp);   # com VAAT

{
  package MockRes; sub new { my ($c, $j, $code) = @_; bless { json => $j, code => $code // 200 }, $c }
  sub code { $_[0]{code} } sub json { $_[0]{json} }
  package MockTx; sub new { bless { res => $_[1] }, $_[0] } sub res { $_[0]{res} }
  package MockUA;
  sub new { my ($c, $h) = @_; bless { handler => $h, calls => [] }, $c }
  sub get {
    my ($self, $url, %a) = @_;
    my $form = $a{form} // {};
    push @{ $self->{calls} }, [ $url, {%$form} ];
    return MockTx->new(MockRes->new($self->{handler}->($url, $form)));
  }
}

sub mk_job {
  my ($handler, %extra) = @_;
  return $JOB->new(log => Mojo::Log->new(level => 'fatal'), ua => MockUA->new($handler),
    throttle => 0, max_retries => 0, entes_cache_file => path(tempdir(CLEANUP => 1))->child('entes.json'), %extra);
}

my $VAZIO = { items => [], hasMore => false };
sub handler_taubate {
  my (%o) = @_;
  return sub {
    my ($url, $f) = @_;
    if ($url =~ m{/rreo$}) {
      return $VAZIO if $o{simplificado} && $f->{co_tipo_demonstrativo} eq 'RREO';
      return ($o{sem_a14} ? $VAZIO : $A14) if ($f->{no_anexo} // '') eq 'RREO-Anexo 14';
      return $RREO;
    }
    return $o{sem_dca} ? $VAZIO : $DCA if $url =~ m{/dca$};
    die "url inesperada $url";
  };
}

sub por_sub { my ($rows) = @_; return { map { $_->{subfuncao} => $_ } @$rows } }

subtest 'RREO Anexo 02: subfunções pelo nome, a soma fecha com o total' => sub {
  my $j = mk_job(handler_taubate());
  my $rows = $j->_map_execucao('3554102', 2024, 6, $RREO->{items}, 0, '2026-12-02');
  my $s = por_sub($rows);
  is_deeply([ sort { $a <=> $b } keys %$s ], [ 0, 122, 361 .. 367, 999 ],
    'total, administração geral, as sete de ensino e as demais (nada de Saúde nem do bloco intra)');
  is($s->{0}{dotacao_atualizada}, 884937552.05, 'dotação atualizada da Educação');
  is($s->{0}{empenhado}, 832501724.98, 'empenhado até o bimestre (não o do bimestre)');
  is($s->{0}{liquidado}, 779353348.82, 'liquidado até o bimestre');
  is($s->{366}{dotacao_atualizada}, 208000, 'a EJA');
  is($s->{999}{nome}, 'Demais subfunções', 'nome da demais');
  for my $c (qw(dotacao_atualizada empenhado liquidado)) {
    my $soma = 0; $soma += $s->{$_}{$c} for grep { $_ } keys %$s;
    cmp_ok(abs($soma - $s->{0}{$c}), '<', 0.01, "soma das subfunções = total ($c)");
  }
  is($s->{0}{esfera}, 'M', 'município');
  ok(!defined $s->{0}{pago}, 'sem o DCA ainda, o pago não existe');
};

subtest 'o pago vem do DCA; o da demais é o resíduo' => sub {
  my $j = mk_job(handler_taubate());
  my $rows = $j->_map_execucao('3554102', 2024, 6, $RREO->{items}, 0, '2026-12-02');
  $j->_aplicar_pago($rows, $DCA->{items});
  my $s = por_sub($rows);
  is($s->{0}{pago}, 692693126.62, 'pago da Educação');
  is($s->{366}{pago}, 4452.12, 'pago da EJA');
  cmp_ok(abs($s->{999}{pago} - 10223360.32), '<', 0.01, 'resíduo da demais = a linha FU12 do DCA');
};

subtest 'ingest: 6º bimestre com DCA; sem DCA o pago fica nulo' => sub {
  my $j = mk_job(handler_taubate(), dry_run => 1);
  my @calls;
  no warnings 'redefine';
  my @minimos;
  local *EduMaps::Ingestion::Job::SICONFI::_load_execucao = sub { my ($self, $rows) = @_; push @calls, $rows; scalar @$rows };
  local *EduMaps::Ingestion::Job::SICONFI::_load_minimos = sub { my ($self, $rows) = @_; push @minimos, $rows; scalar @$rows };
  is($j->ingest_ente_execucao(ente => '3554102', exercicio => 2024, strict_zero => 1), 14, '10 da execução e 4 dos mínimos');
  my $c = $j->ua->{calls};
  is($c->[0][1]{nr_periodo}, 6, 'exercício fechado: 6º bimestre');
  is($c->[0][1]{no_anexo}, 'RREO-Anexo 02', 'só o Anexo 02');
  like($c->[1][0], qr{/dca$}, 'depois o DCA');
  is($c->[1][1]{no_anexo}, 'DCA-Anexo I-E', 'só o Anexo I-E');
  is(por_sub($calls[0])->{0}{pago}, 692693126.62, 'pago aplicado');
  is($c->[2][1]{no_anexo}, 'RREO-Anexo 14', '#721: e o Anexo 14');
  is($c->[2][1]{nr_periodo}, 6, 'do mesmo bimestre');
  is($c->[2][1]{co_tipo_demonstrativo}, 'RREO', 'e do mesmo demonstrativo');
  is({ map { $_->{indicador} => $_->{pct_aplicado} } @{ $minimos[0] } }->{mde}, 27.4, 'o MDE');

  my $j2 = mk_job(handler_taubate(sem_dca => 1));
  @calls = ();
  $j2->ingest_ente_execucao(ente => '3554102', exercicio => 2024, strict_zero => 1);
  ok(!defined por_sub($calls[0])->{0}{pago}, 'sem DCA: pago nulo, nunca zero');
};

subtest 'RREO Simplificado é o fallback do município pequeno' => sub {
  my $j = mk_job(handler_taubate(simplificado => 1));
  my ($items, $simpl) = $j->_rreo_anexo02('1707306', 2024, 6);
  ok($items && @$items, 'achou');
  is($simpl, 1, 'marcado como simplificado');
  is_deeply([ map { $_->[1]{co_tipo_demonstrativo} } @{ $j->ua->{calls} } ], [ 'RREO', 'RREO Simplificado' ], 'tentou os dois');
};

subtest 'sem RREO: ente único morre, malha pula' => sub {
  my $j = mk_job(sub { $VAZIO });
  eval { $j->ingest_ente_execucao(ente => '3554102', exercicio => 2024, strict_zero => 1) };
  like($@, qr/sem RREO Anexo 02/, 'ente único morre');
  is(mk_job(sub { $VAZIO })->ingest_ente_execucao(ente => '3554102', exercicio => 2024, strict_zero => 0), 0, 'malha pula');
};

subtest 'bimestres: fechado = 6; ano em curso = o esperado e o anterior' => sub {
  my $j = mk_job(sub { $VAZIO });
  is_deeply([ $j->_bimestres_execucao(2024, undef, [ 126, 11 ]) ], [6], 'exercício fechado');
  is_deeply([ $j->_bimestres_execucao(2026, undef, [ 126, 11 ]) ], [ 5, 4 ], 'dezembro: 5º e 4º');
  is_deeply([ $j->_bimestres_execucao(2026, undef, [ 126, 2 ]) ], [1], 'março: só o 1º');
  is_deeply([ $j->_bimestres_execucao(2026, undef, [ 126, 10 ]) ], [ 5, 4 ], 'novembro: 5º e 4º');
  is_deeply([ $j->_bimestres_execucao(2026, undef, [ 126, 1 ]) ], [], 'fevereiro: nenhum');
  is_deeply([ $j->_bimestres_execucao(2026, undef, [ 126, 0 ]) ], [], 'janeiro: nenhum');
  is_deeply([ $j->_bimestres_execucao(2026, 3, [ 126, 11 ]) ], [3], 'nr_periodo manda');
};

subtest 'entes: estados primeiro, depois os municípios da UF' => sub {
  my $j = mk_job(sub {
    my ($url) = @_;
    return { items => [ { cod_ibge => 3554102, uf => 'SP', esfera => 'M' }, { cod_ibge => 5103403, uf => 'MT', esfera => 'M' },
                        { cod_ibge => 35, uf => 'SP', esfera => 'E' } ], hasMore => false } if $url =~ m{/entes$};
    die $url;
  });
  is_deeply([ $j->_entes_execucao({ uf => 'SP' }) ], [ 35, '3554102' ], 'SP: o estado e o município');
  is_deeply([ $j->_entes_execucao({ cod_ibge => '35,3554102' }) ], [ 35, 3554102 ], 'cod_ibge em lista, UF de 2 dígitos');
  eval { $j->_entes_execucao({ cod_ibge => '355' }) };
  like($@, qr/2 \(UF\) ou 7/, 'código inválido');
  eval { $j->_entes_execucao({}) };
  like($@, qr/informe cod_ibge/, 'sem alvo não carrega o país por acidente');
  is_deeply([ $j->tabelas({ execucao => 1 }) ], [ 'clean.siconfi_execucao_educacao', 'clean.siconfi_minimos_educacao' ], 'tabelas do Runner');
};

subtest '#721: o Anexo 14 vira os quatro indicadores; sem declaração, pct nulo' => sub {
  my $j = mk_job(sub { $VAZIO });
  my %t = map { $_->{indicador} => $_ } @{ $j->_map_minimos('3554102', 2024, 6, $A14->{items}, 0, '2026-12-02') };
  is_deeply([ sort keys %t ], [qw(fundeb_70 mde vaat_capital vaat_infantil)], 'sempre os quatro');
  is($t{mde}{pct_aplicado}, 27.4, 'MDE aplicado');
  is($t{mde}{minimo_declarado}, 0.15, 'o mínimo como o ente declarou (errado), só registro');
  is($t{fundeb_70}{pct_aplicado}, 80.73, 'Fundeb 70%');
  is($t{fundeb_70}{valor_apurado}, 259394111.37, 'valor apurado');
  ok(!defined $t{vaat_infantil}{pct_aplicado}, 'sem VAAT: nulo, não zero');
  my %v = map { $_->{indicador} => $_ } @{ $j->_map_minimos('2309300', 2024, 6, $A14V->{items}, 0, '2026-12-02') };
  is_deeply([ map { $v{$_}{pct_aplicado} } qw(mde fundeb_70 vaat_infantil vaat_capital) ], [ 25.13, 75.02, 53.5, 18.29 ], 'com VAAT');
};

subtest '#721: modo minimos — só o Anexo 14, com fallback do Simplificado' => sub {
  my $j = mk_job(handler_taubate(simplificado => 1));
  my @rows;
  no warnings 'redefine';
  local *EduMaps::Ingestion::Job::SICONFI::_load_minimos = sub { my ($self, $r) = @_; push @rows, @$r; scalar @$r };
  is($j->ingest_ente_minimos(ente => '1707306', exercicio => 2024, strict_zero => 1), 4, 'quatro linhas');
  is_deeply([ map { "$_->[1]{co_tipo_demonstrativo}/$_->[1]{no_anexo}" } @{ $j->ua->{calls} } ],
    [ 'RREO/RREO-Anexo 14', 'RREO Simplificado/RREO-Anexo 14' ], 'só o Anexo 14, completo e depois o Simplificado');
  ok($rows[0]{simplificado}, 'marcado como simplificado');
  is_deeply([ $j->tabelas({ minimos => 1 }) ], ['clean.siconfi_minimos_educacao'], 'tabela do Runner');
  my $k = mk_job(sub { $VAZIO });
  is($k->ingest_ente_minimos(ente => '1707306', exercicio => 2024, strict_zero => 0), 0, 'sem RREO: pula na malha');
};

subtest 'BD real: carga idempotente' => sub {
  plan skip_all => 'sem EDUMAPS_DB_HOST' unless $ENV{EDUMAPS_DB_HOST};
  require EduMaps::Ingestion::App;
  my $app = EduMaps::Ingestion::App->new;
  my $dbh = $app->schema->storage->dbh;
  plan skip_all => 'sem a tabela' unless $dbh->selectrow_array("SELECT to_regclass('clean.siconfi_execucao_educacao')");
  my $j = mk_job(handler_taubate(), app => $app);
  my $rows = $j->_map_execucao('9972091', 2092, 6, $RREO->{items}, 0, '2026-12-02');
  $j->_aplicar_pago($rows, $DCA->{items});
  is($j->_load_execucao($rows), 10, 'primeira carga');
  is($j->_load_execucao($rows), 10, 'de novo, sem violar a PK');
  is($dbh->selectrow_array(q{SELECT count(*) FROM clean.siconfi_execucao_educacao WHERE ente = '9972091'}), 10, '10 linhas');
  is($dbh->selectrow_array(q{SELECT pago FROM clean.siconfi_execucao_educacao WHERE ente = '9972091' AND subfuncao = 366}) + 0, 4452.12, 'pago gravado');
  $dbh->do(q{DELETE FROM clean.siconfi_execucao_educacao WHERE ente = '9972091'});
  if ($dbh->selectrow_array("SELECT to_regclass('clean.siconfi_minimos_educacao')")) {
    my $m = $j->_map_minimos('9972091', 2092, 6, $A14->{items}, 0, '2026-12-02');
    is($j->_load_minimos($m), 4, 'mínimos: primeira carga');
    is($j->_load_minimos($m), 4, 'mínimos: de novo, sem violar a PK');
    is($dbh->selectrow_array(q{SELECT count(*) FROM clean.siconfi_minimos_educacao WHERE ente = '9972091' AND pct_aplicado IS NULL}), 2, 'os dois VAAT nulos');
    $dbh->do(q{DELETE FROM clean.siconfi_minimos_educacao WHERE ente = '9972091'});
  }
};

done_testing;
