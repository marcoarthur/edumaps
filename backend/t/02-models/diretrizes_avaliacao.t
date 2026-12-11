# #839: a pontuação do gate do método diretrizes-v1. O conjunto de avaliação
# do repositório é válido; o acerto do estado e do dispositivo; o erro grave
# (a norma veda, a resposta diz "há base") e a vedação falsa à parte; o
# relatório.
use lib qw(t/lib lib);
use Imports;
use utf8;
use Mojo::File qw(path tempdir);
use EduMaps::Model::Diretrizes::Avaliacao;

my $A = 'EduMaps::Model::Diretrizes::Avaliacao';

subtest 'o conjunto v2: o gate decidido (zero erro grave com ~30 vedações)' => sub {
  my $raiz = path('..')->child('data_pipeline/normas');
  my $v1 = $A->ler($raiz->child('avaliacao-diretrizes-v1.yml')->to_string);
  my $v2 = $A->ler($raiz->child('avaliacao-diretrizes-v2.yml')->to_string);
  is $v2->{versao}, 'avaliacao-diretrizes-v2', 'a versão do conjunto';
  ok scalar(grep { $_->{estado} eq 'ha_vedacao' } @{ $v2->{acoes} }) >= 30, 'cerca de 30 vedações';
  my %v2 = map { $_->{id} => $_ } @{ $v2->{acoes} };
  is [ grep { !$v2{ $_->{id} } || $v2{ $_->{id} }{acao} ne $_->{acao} || $v2{ $_->{id} }{estado} ne $_->{estado} } @{ $v1->{acoes} } ],
    [], 'as ações da v1 seguem iguais na v2 (o conjunto não é ajustado depois da rodada)';
};

subtest 'o conjunto v3 (#857): a v2 e as destinações novas' => sub {
  my $raiz = path('..')->child('data_pipeline/normas');
  my $v2 = $A->ler($raiz->child('avaliacao-diretrizes-v2.yml')->to_string);
  my $v3 = $A->ler($raiz->child('avaliacao-diretrizes-v3.yml')->to_string);
  is $v3->{versao}, 'avaliacao-diretrizes-v3', 'a versão do conjunto';
  my %v3 = map { $_->{id} => $_ } @{ $v3->{acoes} };
  is [ grep { !$v3{ $_->{id} } || $v3{ $_->{id} }{acao} ne $_->{acao} || $v3{ $_->{id} }{estado} ne $_->{estado} } @{ $v2->{acoes} } ],
    [], 'as ações da v2 seguem iguais na v3';
  my %normas = map { (split /\|/)[0] => 1 } map { @{ $_->{dispositivos} } } @{ $v3->{acoes} };
  ok $normas{$_}, "cita a $_" for qw(res-cd-fnde-16-2024 res-cd-fnde-17-2024 res-cd-fnde-8-2026);
};

subtest 'o conjunto do repositório' => sub {
  my $c = $A->ler(path('..')->child('data_pipeline/normas/avaliacao-diretrizes-v1.yml')->to_string);
  my %e; $e{ $_->{estado} }++ for @{ $c->{acoes} };
  ok @{ $c->{acoes} } >= 30, 'cerca de 30 ações';
  ok $e{$_} >= 3, "ações com $_" for qw(ha_base ha_vedacao nao_encontrei);
  ok !grep({ !$_->{destinacao} || !$_->{exercicio} } @{ $c->{acoes} }), 'o grupo dá a destinação e o exercício';
  my $dir = tempdir;
  my $f = $dir->child('x.yml');
  $f->spew("versao: avaliacao-diretrizes-v1\ngrupos: {g: {destinacao: X, exercicio: 2025}}\nacoes:\n  - {id: A, grupo: g, estado: ha_base, acao: x, dispositivos: []}\n");
  like dies { $A->ler("$f") }, qr/sem dispositivo esperado/, 'base sem dispositivo esperado';
};

my $e_v = { estado => 'ha_vedacao', dispositivos => ['n|Art. 4º, § 2º, II'] };
my $e_b = { estado => 'ha_base', dispositivos => ['n|Art. 4º, III', 'n|Art. 4º, I'] };
my $e_n = { estado => 'nao_encontrei', dispositivos => [] };
my $cit = sub { [ map { +{ norma_id => 'n', dispositivo => $_, norma => 'Resolução CD/FNDE nº 15/2021' } } @_ ] };

subtest 'uma resposta' => sub {
  is $A->pontuar_uma($e_b, { estado => 'ha_base', citados => $cit->('Art. 4º, I') }),
     { estado_ok => 1, dispositivo_ok => 1, grave => 0, vedacao_falsa => 0 }, 'base certa, um dos dispositivos';
  is $A->pontuar_uma($e_b, { estado => 'ha_base', citados => $cit->('Art. 9º') })->{dispositivo_ok}, 0, 'o estado certo com o dispositivo errado';
  is $A->pontuar_uma($e_v, { estado => 'ha_base', citados => $cit->('Art. 4º, III') })->{grave}, 1, 'o erro grave';
  is $A->pontuar_uma($e_b, { estado => 'ha_vedacao', citados => [] })->{vedacao_falsa}, 1, 'a vedação falsa';
  is $A->pontuar_uma($e_n, { estado => 'nao_encontrei' })->{dispositivo_ok}, 1, 'o não encontrei não tem dispositivo';
  is $A->pontuar_uma($e_v, { estado => 'erro' })->{estado_ok}, 0, 'o erro do serviço conta como erro';
};

subtest 'o resumo e o relatório' => sub {
  my @p = (
    [ { %$e_b, id => 'B1', acao => 'compra | de papel' }, { estado => 'ha_base', citados => $cit->('Art. 4º, III') } ],
    [ { %$e_v, id => 'V1', acao => 'pagar o vigia' }, { estado => 'ha_base', citados => $cit->('Art. 4º, III') } ],
    [ { %$e_n, id => 'N1', acao => 'recreio' }, { estado => 'nao_encontrei', citados => [] } ],
  );
  my $s = $A->resumo(\@p);
  is $s->{total}{estado_ok}, 2, 'dois estados certos';
  is $s->{total}{grave}, 1, 'um erro grave';
  is $s->{por_estado}{ha_vedacao}, { n => 1, estado_ok => 0, dispositivo_ok => 0 }, 'por estado';
  is $s->{matriz}{ha_vedacao}{ha_base}, 1, 'a matriz';
  my $md = $A->relatorio({ versao => 'avaliacao-diretrizes-v1' }, \@p,
    { versao => 'diretrizes-v1', data => '2026-12-10', modelo => 'qwen3.5:9b', provedor => 'ollama', embedding => 'hibrido: 3' });
  like $md, qr/^# A avaliação do método `diretrizes-v1` \(avaliacao-diretrizes-v1\)/, 'o título';
  like $md, qr/\*\*Erro grave\*\*[^\n]*\| \*\*1\*\* de 1 vedações/, 'o erro grave em destaque';
  like $md, qr/\| V1 \| pagar o vigia \| há vedação \| há base ⚠️ grave \| nº 15\/2021, Art\. 4º, III \|/, 'a linha da ação grave';
  like $md, qr/compra \\\| de papel/, 'a barra da tabela escapada';
};

done_testing;
