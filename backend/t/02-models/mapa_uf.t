# t/02-models/mapa_uf.t
# #825 (GE-01): as regras do mapa da UF, sem banco: as classes (divergente
# com quebras fixas, quintis, PDDE com "sem pendência"), os textos da legenda,
# a etapa do indicador e a concentração regional pela parte (não pela contagem).
use lib qw(t/lib lib);
use Test::More;
use utf8;
use feature qw(signatures);
binmode Test::More->builder->$_, ":utf8" for qw(output failure_output todo_output);
use EduMaps::Model::MapaUf;

my $M = 'EduMaps::Model::MapaUf';

subtest 'divergente: quebras fixas, a 1 é a queda mais forte' => sub {
  my $q = [-15, -5, 5, 15];
  is $M->classe_divergente(-30, $q), 1, 'queda de 30%';
  is $M->classe_divergente(-15, $q), 1, 'a quebra −15 é da queda forte';
  is $M->classe_divergente(-14.9, $q), 2, '−14,9';
  is $M->classe_divergente(-5, $q), 2, '−5 é queda';
  is $M->classe_divergente(0, $q), 3, 'estável';
  is $M->classe_divergente(4.9, $q), 3, '+4,9 estável';
  is $M->classe_divergente(5, $q), 4, '+5 é alta';
  is $M->classe_divergente(15, $q), 5, '+15 é alta forte';
  is $M->classe_divergente(undef, $q), undef, 'sem dado';
};

subtest 'quintis: os cortes e a classe' => sub {
  is $M->cortes_quintis(1 .. 4), undef, 'menos de 5 valores: sem quintis';
  my $c = $M->cortes_quintis(1 .. 10);
  is_deeply $c, [2.8, 4.6, 6.4, 8.2], 'cortes de 1..10';
  is $M->classe_quintil(1, $c), 1, 'o menor no 1º';
  is $M->classe_quintil(2.8, $c), 1, 'no corte: a classe de baixo';
  is $M->classe_quintil(10, $c), 5, 'o maior no 5º';
  is $M->classe_quintil(5, undef), undef, 'sem cortes: sem classe';
};

subtest 'PDDE: a parte sem pagamento e o "sem pendência"' => sub {
  is $M->classe_pdde(100), 1, '100%';
  is $M->classe_pdde(75), 1, '75%';
  is $M->classe_pdde(60), 2, '60%';
  is $M->classe_pdde(25), 3, '25%';
  is $M->classe_pdde(10), 4, '10%';
  is $M->classe_pdde(undef, 0), 5, 'sem pendência: classe própria';
  is $M->classe_pdde(undef, 1), undef, 'com pendência e sem devido: sem dado';
};

subtest 'os textos da legenda' => sub {
  is $M->textos('divergente', 'pct')->[0], 'queda de 15% ou mais', 'pct, classe 1';
  is $M->textos('divergente', 'pct')->[2], 'entre −5% e +5%', 'pct, classe 3';
  is $M->textos('divergente', 'pp')->[0], '5 pp ou mais abaixo', 'pp, classe 1';
  is $M->textos('quintis', 'ideb', [5.2, 5.6, 6, 6.4])->[0], '1º quintil (até 5,2)', 'quintil com o corte';
  is $M->textos('quintis', 'ideb', [5.2, 5.6, 6, 6.4])->[4], '5º quintil (acima de 6,4)', '5º quintil';
  is $M->textos('pdde', 'pct')->[4], 'sem pendência da prefeitura', 'PDDE, classe 5';
  is $M->textos('divergente', 'ideb')->[0], '0,6 ponto ou mais abaixo do esperado', '#825: o resíduo do IDEB, classe 1';
  is $M->classe_divergente(-0.6, \@EduMaps::Model::MapaUf::QUEBRAS_IDEB), 1, '−0,6 é a classe 1';
  is $M->classe_divergente(0.19, \@EduMaps::Model::MapaUf::QUEBRAS_IDEB), 3, '+0,19 é a do meio';
};

subtest 'a etapa do indicador' => sub {
  my $ideb = $M->indicador('ideb');
  is $M->etapa($ideb), 'anos_iniciais', 'sem pedir: a primeira';
  is $M->etapa($ideb, 'anos_finais'), 'anos_finais', 'pedida';
  is $M->etapa($ideb, 'creche'), undef, 'etapa de outro indicador: inválida';
  my $pdde = $M->indicador('pdde_retido');
  is $M->etapa($pdde), undef, 'o PDDE não tem etapa';
  is $M->etapa($pdde, 'creche'), undef, 'e etapa pedida no PDDE é inválida';
  is $M->indicador('nada'), undef, 'indicador desconhecido';
};

subtest 'a rede (#826)' => sub {
  is $M->rede(undef), 'municipal', 'sem pedir: a municipal';
  is $M->rede('estadual'), 'estadual', 'a estadual';
  is $M->rede('federal'), undef, 'outra: inválida';
  my $ideb = $M->indicador('ideb', 'estadual');
  like $ideb->{rotulo}, qr/rede estadual/, 'o rótulo da rede estadual';
  like $ideb->{explica}, qr/escolas estaduais/, 'e a explicação';
  unlike $M->indicador('ideb')->{rotulo}, qr/estadual/, 'o indicador da municipal não muda';
  is $M->etapa($ideb, 'medio', 'estadual'), 'medio', 'o ensino médio na estadual';
  is $M->etapa($M->indicador('ideb'), 'medio'), undef, 'e não na municipal';
  is $M->etapa($M->indicador('matriculas'), 'creche', 'estadual'), undef, 'sem creche na estadual';
  ok !$M->na_rede($M->indicador('pdde_retido'), 'estadual'), 'o PDDE é da prefeitura';
  ok !$M->na_rede($M->indicador('geracao'), 'estadual'), 'a geração é do município';
  is_deeply [ map { $_->{id} } @{ $M->catalogo('estadual') } ], [qw(matriculas ideb ideb_inse)], 'o catálogo da estadual';
  is scalar @{ $M->catalogo }, 8, 'e o da municipal (com o magistério efetivo, #1133)';
  ok !$M->na_rede($M->indicador('magisterio_efetivo'), 'estadual'), 'a folha do SIOPE é do município';
  is_deeply [ map { $_->{id} } @{ $M->catalogo('estadual')->[2]{etapas} } ], [qw(anos_iniciais anos_finais medio)], '#825: o IDEB contra o INSE com o médio na estadual';
  is_deeply [ map { $_->{id} } @{ $M->catalogo('estadual')->[1]{etapas} } ], [qw(anos_iniciais anos_finais medio)], 'as etapas do IDEB na estadual';
};

subtest 'a concentração: pela parte da região, não pela contagem' => sub {
  my @m;
  my $n = 0;
  my $add = sub ($rg, $total, $crit) {
    push @m, map { +{ codigo_ibge => ++$n, cd_rgint => $rg, nm_rgint => "Região $rg", classe => ($_ <= $crit ? 1 : 3) } } 1 .. $total;
  };
  # a grande tem mais municípios críticos, mas a mesma parte da UF; a pequena, o dobro
  $add->('G', 100, 30);
  $add->('P', 20, 12);
  $add->('O', 80, 18);
  push @m, { codigo_ibge => ++$n, cd_rgint => 'O', nm_rgint => 'Região O', classe => undef };   # sem dado fica fora
  my $c = $M->concentracao(\@m);
  is $c->{n}, 200, 'os municípios com dado';
  is $c->{n_critica}, 60, 'os da classe crítica';
  is $c->{pct_uf}, 30, 'a parte da UF';
  is $c->{destaque}{regiao}, 'Região P', 'a pequena, com 60%, é o destaque';
  is $c->{destaque}{razao}, 2, 'o dobro da UF';
  is $c->{regioes}[0]{regiao}, 'Região P', 'as regiões pela parte';
  is ${ $c->{espalhada} }, 0, 'não espalhada';

  # todas perto da parte da UF: espalhada
  @m = (); $n = 0;
  $add->('A', 50, 10); $add->('B', 50, 12); $add->('C', 50, 8);
  $c = $M->concentracao(\@m);
  is $c->{destaque}, undef, 'sem destaque';
  is ${ $c->{espalhada} }, 1, 'espalhada';

  # a de maior parte com menos de 3 críticos não conta
  @m = (); $n = 0;
  $add->('A', 4, 2); $add->('B', 100, 10); $add->('C', 100, 5);
  $c = $M->concentracao(\@m);
  is $c->{destaque}{regiao}, undef, 'a região com 2 críticos (50%) não é destaque';
  is ${ $c->{espalhada} }, 1, 'e a próxima (10%, 1,2 vez) não chega a 1,5';

  is $M->concentracao([]), undef, 'sem municípios';
};

done_testing;
