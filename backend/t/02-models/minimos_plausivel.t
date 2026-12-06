# t/02-models/minimos_plausivel.t
# #778 (DS-01): a faixa plausível de cada mínimo. Fora dela, a declaração é
# impossível e não vira "cumpre" nem "abaixo" (minimos-v3).
use lib qw(t/lib lib);
use Imports;
use EduMaps::Model::MinimosEducacao;

my $M = 'EduMaps::Model::MinimosEducacao';
is $EduMaps::Model::MinimosEducacao::METODO, 'minimos-v3', 'o método';
ok  $M->plausivel(mde => 27.4), 'MDE comum';
ok  $M->plausivel(mde => 0), 'MDE 0 no limite';
ok  $M->plausivel(mde => 60), 'MDE 60 no limite';
ok !$M->plausivel(mde => 60.01), 'MDE acima de 60';
ok !$M->plausivel(mde => -2.72), 'MDE negativo (Jambeiro)';
ok !$M->plausivel(mde => 6297270.99), 'o valor em reais no campo do percentual';
ok  $M->plausivel(fundeb_70 => 111.53), 'Fundeb acima de 100% com o saldo do ano anterior';
ok !$M->plausivel(fundeb_70 => 5569.93), 'Fundeb de 5.569,93% (Arealva)';
ok !$M->plausivel(vaat_capital => 101), 'VAAT acima de 100%';
ok  $M->plausivel(mde => undef), 'não declarado não é implausível (é não declarado)';
ok  $M->plausivel(outro => 9999), 'indicador sem faixa: sem checagem';

done_testing;
