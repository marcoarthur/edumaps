# t/02-models/xlsx.t — #729: o leitor mínimo de .xlsx (sem banco).
use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Test::More;
use File::Temp qw(tempdir);
use lib qw(t/lib lib);
use XlsxFixture;
use EduMaps::Util::Xlsx;

my $d = tempdir(CLEANUP => 1);
my $f = XlsxFixture::escrever("$d/a.xlsx",
  [ ['Título'], undef, ['UF', 'Cod. Escola', 'Valor & cia', 'Ação'], ['AC', '12000124', '864.5', 'ÁGUA <limpa>'], [undef, undef, '3'] ],
  [ ['Contas bancárias'], ['12000124', '0001041606', '1761.45'] ],
);

my $l = EduMaps::Util::Xlsx->linhas($f);
is(scalar @$l, 5, 'cinco linhas (a vazia no meio fica [])');
is_deeply($l->[1], [], 'linha vazia');
is_deeply($l->[2], ['UF', 'Cod. Escola', 'Valor & cia', 'Ação'], 'cabeçalho, com acento e entidade');
is_deeply($l->[3], ['AC', '12000124', '864.5', 'ÁGUA <limpa>'], 'texto e número');
is($l->[4][2], 3, 'a coluna pela referência (C5), não pela posição');
ok(!defined $l->[4][0], 'célula ausente fica undef');
ok(!grep({ grep { defined && /0001041606/ } @$_ } @$l), 'a aba 2 (contas) não é lida');
is(EduMaps::Util::Xlsx->linhas($f, aba => 2)->[1][1], '0001041606', 'só se pedir a aba explicitamente');
eval { EduMaps::Util::Xlsx->linhas($f, aba => 3) };
like($@, qr/aba 3 ausente/, 'aba inexistente morre com o motivo');

done_testing;
