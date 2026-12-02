# t/02-models/manutencao_censo.t — #718: a lista curada do Censo (sem banco).
use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Test::More;
use lib 'lib';
use EduMaps::Model::Manutencao;

my $M = 'EduMaps::Model::Manutencao';
my $f = sub { my %c = @_; return { map { $_->{chave} => $_->{falta} } @{ $M->do_censo(\%c) } } };

subtest 'esgotamento: rede OU fossa séptica' => sub {
  is($f->(in_esgoto_rede_publica => 0, in_esgoto_fossa_septica => 1)->{esgotamento}, 0, 'fossa séptica basta');
  is($f->(in_esgoto_rede_publica => 1, in_esgoto_fossa_septica => 0)->{esgotamento}, 0, 'rede basta');
  is($f->(in_esgoto_rede_publica => 0, in_esgoto_fossa_septica => 0)->{esgotamento}, 1, 'sem as duas: falta');
  is($f->(in_esgoto_inexistente => 1, in_esgoto_rede_publica => 1)->{esgotamento}, 1, '"inexistente" no Censo: falta');
};

subtest 'energia: rede, gerador ou renovável' => sub {
  is($f->(in_energia_rede_publica => 0, in_energia_renovavel => 1)->{energia}, 0, 'renovável basta');
  is($f->(in_energia_rede_publica => 0, in_energia_gerador_fossil => 0, in_energia_renovavel => 0)->{energia}, 1, 'sem nenhuma: falta');
};

subtest 'sem dado no Censo nunca é falta' => sub {
  my $r = $f->();
  ok(!defined $r->{$_}, "$_ sem dado: undef") for qw(agua_potavel esgotamento energia banheiro biblioteca);
  is($f->(in_agua_potavel => undef)->{agua_potavel}, undef, 'nulo explícito também');
};

subtest 'os itens agrupados: basta um' => sub {
  is($f->(in_biblioteca => 0, in_biblioteca_sala_leitura => 1)->{biblioteca}, 0, 'sala de leitura basta');
  is($f->(in_patio_coberto => 0, in_patio_descoberto => 0)->{patio}, 1, 'sem pátio: falta');
  is($f->(in_quadra_esportes => 0, in_quadra_esportes_coberta => 1)->{quadra}, 0, 'quadra coberta basta');
};

subtest 'a lista é curada' => sub {
  my %ch = map { $_->{chave} => $_ } @EduMaps::Model::Manutencao::NECESSIDADES;
  ok(!exists $ch{$_}, "$_ fora da lista (depende do prédio ou da etapa)") for qw(elevador auditorio laboratorio_ciencias);
  is(scalar(grep { $_->{categoria} eq 'essencial' } values %ch), 8, 'oito essenciais');
  is(scalar(grep { $_->{categoria} eq 'desejavel' } values %ch), 6, 'seis desejáveis');
  is($EduMaps::Model::Manutencao::VERSAO, 'manutencao-v1', 'a versão');
};

done_testing;
