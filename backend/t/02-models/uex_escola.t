# t/02-models/uex_escola.t
# #714 (épico #712): a pontuação da ligação UEx -> escola (Perl puro, sem banco).
use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Test::More;
use lib 'lib';
use EduMaps::Model::UexEscola;

my $M = 'EduMaps::Model::UexEscola';

subtest 'normalizar: tira a associação, o tipo, os títulos e os acentos' => sub {
  my $n = $M->normalizar('CONSELHO ESCOLAR DA EMEFI PROFª MARIA GOMIDE SANTOS DE SOUZA');
  is_deeply([ sort @{ $n->{tokens} } ], [qw(GOMIDE MARIA SANTOS SOUZA)], 'só o nome próprio');
  is_deeply($n->{marcas}, { municipal => 1, infantil => 1, fundamental => 1 }, 'EMEFI: municipal, infantil e fundamental');

  my $c = $M->normalizar('MARIA GOMIDE SANTOS DE SOUZA PROFA EMEFI');
  is_deeply([ sort @{ $c->{tokens} } ], [ sort @{ $n->{tokens} } ], 'a ordem do Censo dá o mesmo conjunto');

  is_deeply($M->normalizar('A P M F DO COLÉGIO ESTADUAL BALDOMERO BITTENCOURT')->{tokens},
    [qw(BALDOMERO BITTENCOURT)], 'siglas soltas e acentos');
  is_deeply($M->normalizar('CX ESC STA RITA')->{tokens}, [qw(SANTA RITA)], 'abreviações do nome');
  ok($M->normalizar('APM EE MAURO DE OLIVEIRA')->{marcas}{estadual}, 'EE: estadual');
};

my @ESC = (
  { codigo_inep => 1, nome => 'MARIA GOMIDE SANTOS DE SOUZA PROFA EMEFI', dependencia => 3 },
  { codigo_inep => 2, nome => 'EE PROF JOSE DA SILVA',                    dependencia => 2 },
  { codigo_inep => 3, nome => 'EMEF PROF JOSE DA SILVA',                  dependencia => 3 },
  { codigo_inep => 4, nome => 'EMEI PROFESSORA ANA MARIA',                dependencia => 3 },
  { codigo_inep => 5, nome => 'EMEF ANA MARIA',                           dependencia => 3 },
  { codigo_inep => 6, nome => 'ESCOLA MUNICIPAL SANTA RITA',              dependencia => 3 },
  { codigo_inep => 7, nome => 'ESCOLA MUNICIPAL SANTA RITA',              dependencia => 3 },
  { codigo_inep => 8, nome => 'EMEF MONTEIRO LOBATO',                     dependencia => 3 },
  { codigo_inep => 9, nome => 'EMEF MONTEIRO LOBATO II',                  dependencia => 3 },
);

my %R = map { $_->{cnpj_uex} => $_ } @{ $M->ligar([
  { cnpj_uex => 'ordem',     nome_uex => 'CONSELHO ESCOLAR DA EMEFI PROFA MARIA GOMIDE SANTOS DE SOUZA' },
  { cnpj_uex => 'estadual',  nome_uex => 'ASSOCIACAO DE PAIS E MESTRES DA ESCOLA ESTADUAL PROFESSOR JOSE DA SILVA' },
  { cnpj_uex => 'municipal', nome_uex => 'APM DA EMEF PROF JOSE DA SILVA' },
  { cnpj_uex => 'infantil',  nome_uex => 'CAIXA ESCOLAR DA EMEI ANA MARIA' },
  { cnpj_uex => 'igual',     nome_uex => 'CAIXA ESCOLAR SANTA RITA' },
  { cnpj_uex => 'sem',       nome_uex => 'CIRCULO DE PAIS E MESTRES DA ESCOLA PEDACINHO DO CEU' },
  { cnpj_uex => 'typo',      nome_uex => 'APM EMEF PROF MARIA GOMIDE SANTOS DE SOUSA' },
  { cnpj_uex => 'parecido',  nome_uex => 'APM EMEF MONTEIRO LOBATO' },
  { cnpj_uex => 'parecido2', nome_uex => 'APM EMEF MONTEIRO LOBATO II' },
], \@ESC) };

subtest 'ligar: a ordem invertida do Censo liga com confiança alta' => sub {
  is($R{ordem}{codigo_inep}, 1, 'a escola certa');
  is($R{ordem}{confianca}, 'alta', 'alta');
  is($R{ordem}{pontuacao}, 1, 'a pontuação exibida não passa de 1');
};

subtest 'ligar: o tipo desempata o mesmo nome em escolas diferentes' => sub {
  is($R{estadual}{codigo_inep}, 2, 'a UEx da escola estadual vai para a EE');
  is($R{municipal}{codigo_inep}, 3, 'a da municipal vai para a EMEF');
  is($R{infantil}{codigo_inep}, 4, 'EMEI × EMEF com o mesmo nome: a etapa desempata');
  is($R{$_}{confianca}, 'alta', "$_: alta") for qw(estadual municipal infantil);
};

subtest 'ligar: nome igual em escolas diferentes nunca é alta nem média' => sub {
  is($R{igual}{confianca}, 'baixa', 'empate: baixa');
  is($R{igual}{margem}, 0, 'margem zero');
  ok($R{igual}{segundo_inep}, 'o segundo candidato fica registrado');
};

subtest 'ligar: UEx sem escola' => sub {
  is($R{sem}{codigo_inep}, undef, 'sem escola');
  is($R{sem}{confianca}, 'sem_candidato', 'sem_candidato');
};

subtest 'ligar: uma letra de diferença ainda liga' => sub {
  is($R{typo}{codigo_inep}, 1, 'SOUSA × SOUZA');
};

subtest 'ligar: nome parecido (um tem uma palavra a mais)' => sub {
  is($R{parecido}{codigo_inep}, 8, 'sem o "II": a escola sem o "II"');
  is($R{parecido2}{codigo_inep}, 9, 'com o "II": a escola com o "II"');
  is($R{$_}{segundo_inep}, ($_ eq 'parecido' ? 9 : 8), "$_: a outra fica como segundo candidato") for qw(parecido parecido2);
};

subtest 'confianca: os limiares' => sub {
  is($M->confianca(0.90, 0.20), 'alta',  'alta');
  is($M->confianca(0.90, 0.12), 'media', 'margem curta: média');
  is($M->confianca(0.70, 0.30), 'media', 'pontuação média');
  is($M->confianca(0.60, 0.60), 'baixa', 'pontuação baixa');
  is($M->confianca(0, 0), 'sem_candidato', 'sem candidato');
};

done_testing;
