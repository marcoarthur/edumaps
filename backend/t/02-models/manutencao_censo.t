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
  is(scalar(grep { $_->{categoria} eq 'essencial' } values %ch), 9, 'nove essenciais (v2: o material de educação especial)');
  is(scalar(grep { $_->{categoria} eq 'desejavel' } values %ch), 7, 'sete desejáveis (v2: a sala de AEE)');
  is($EduMaps::Model::Manutencao::VERSAO, 'manutencao-v3', 'a versão');
  is($EduMaps::Model::Manutencao::HISTORICO[0]{versao}, $EduMaps::Model::Manutencao::VERSAO, 'o histórico começa na atual');
};

subtest '#1156 (v3): a categoria do bem do inventário' => sub {
  my $c = sub { EduMaps::Model::Manutencao->categoria_do_item(@_) };
  is($c->('area_verde'), 'desejavel', 'a área verde do Censo é desejável');
  is($c->('patio_coberto'), 'desejavel', 'o pátio coberto do Censo é desejável');
  is($c->(undef), 'essencial', 'o bem cadastrado pelo gestor segue essencial');
  is($c->('nao_existe'), 'essencial', 'fora da lista: essencial');
  is($c->('sala_leitura'), 'desejavel', 'a sala de leitura (chave fora da regra in_<chave>)');
  is($c->('quadra_coberta'), 'desejavel', 'a quadra coberta (chave fora da regra)');
  is($c->('banheiro_pne'), 'essencial', 'o banheiro acessível é essencial');
};

subtest '#870: a educação especial só com matrícula da educação especial' => sub {
  my $r = $f->(qt_mat_esp => 12, in_material_ped_edu_esp => 0, in_sala_atendimento_especial => 0);
  is($r->{material_educacao_especial}, 1, 'com matrícula e sem material: falta');
  is($r->{sala_aee}, 1, 'com matrícula e sem sala de AEE: falta');
  $r = $f->(qt_mat_esp => 12, in_material_ped_edu_esp => 1, in_sala_atendimento_especial => 1);
  is($r->{material_educacao_especial}, 0, 'o Censo declara o material: não falta');
  is($r->{sala_aee}, 0, '…nem a sala');
  $r = $f->(qt_mat_esp => 0, in_material_ped_edu_esp => 0, in_sala_atendimento_especial => 0);
  ok(!defined $r->{$_}, "$_ sem matrícula da educação especial: nada") for qw(material_educacao_especial sala_aee);
  $r = $f->(in_material_ped_edu_esp => 0);
  ok(!defined $r->{material_educacao_especial}, 'sem o dado da matrícula: nada');
  $r = $f->(qt_mat_esp => 3, in_material_ped_edu_esp => undef);
  ok(!defined $r->{material_educacao_especial}, 'sem o dado do material: nada');
};

done_testing;
