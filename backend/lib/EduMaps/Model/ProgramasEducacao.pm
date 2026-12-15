package EduMaps::Model::ProgramasEducacao;
use Mojo::Base -strict, -signatures;
use utf8;

# #744 (DM-02): o rótulo legível de cada programa das transferências da
# União (clean.transferencia_educ, job CGU), no lugar do código interno
# (APOIO_EDUC_BASICA, ACAO_00VI...). A ação orçamentária vai na dica. O
# programa sem rótulo próprio (ACAO_XXXX) usa o nome oficial da ação que a
# carga da CGU registrou (clean.cgu_acao_nome); sem ele, "Outra ação de
# educação (código XXXX)".

my %ROTULO = (
  FUNDEB                     => [ 'Complementação da União ao Fundeb (parte do Fundeb)', '00SB' ],   # #901 (CS-01)
  PNAE                       => [ 'Alimentação escolar (PNAE)', '00PI' ],
  PNATE                      => [ 'Transporte escolar (PNATE)', '0969' ],
  CAMINHO_DA_ESCOLA          => [ 'Ônibus escolares (Caminho da Escola)', '0E53' ],
  PDDE                       => [ 'Dinheiro Direto na Escola (PDDE)', '0515' ],
  PROINFANCIA                => [ 'Escolas de educação infantil (Proinfância)', '12KU, 00SU' ],
  INFRAESTRUTURA_EDUC_BASICA => [ 'Infraestrutura da educação básica', '20RP' ],
  APOIO_EDUC_BASICA          => [ 'Apoio à educação básica', '0509' ],
  MANUTENCAO_EDUC_INFANTIL   => [ 'Manutenção da educação infantil', '00OW' ],
);

sub _cap ($s) {
  my $t = lc $s;
  $t =~ s/^(\w)/\u$1/;
  return $t;
}

# O nome oficial das ações sem rótulo próprio, do banco: { acao => nome }.
sub nomes_oficiais ($class, $dbh) {
  my $r = eval { $dbh->selectall_arrayref('SELECT acao, nome_acao FROM clean.cgu_acao_nome') } // [];
  return { map { $_->[0] => $_->[1] } @$r };
}

# { rotulo, acao } de um programa. $nomes: o retorno de nomes_oficiais.
sub rotulo ($class, $programa, $nomes = {}) {
  if (my $r = $ROTULO{$programa}) { return { rotulo => $r->[0], acao => $r->[1] } }
  if ($programa =~ /^ACAO_(\w+)$/) {
    my $acao = $1;
    my $nome = $nomes->{$acao};
    return { rotulo => ($nome ? _cap($nome) : "Outra ação de educação (código $acao)"), acao => $acao };
  }
  return { rotulo => $programa, acao => undef };
}

# #749/#772: a lacuna de um programa contínuo: o ano sem registro quando o
# programa aparece num ano anterior E num posterior (ex.: o PNAE de 2024 em municípios
# que o têm em 2023 e em 2025). A regra vive só aqui; as telas recebem a
# lista pronta. O arquivo da CGU não diz a causa, só que falta.
our $TEXTO_LACUNA = 'Sem repasse registrado no Portal da Transparência neste ano, embora o programa apareça no ano anterior e no seguinte. '
  . 'A causa mais comum é a suspensão do repasse pelo FNDE (pendência na prestação de contas ou no conselho do programa); o arquivo não diz o motivo.';

# Só os programas de repasse CONTÍNUO, que todo município recebe todo ano
# (merenda, transporte, PDDE, complementação do Fundeb). Os de obra ou
# convênio (Proinfância, infraestrutura, apoio...) são esporádicos: faltar um
# ano é o normal, e a "suspensão pelo FNDE" seria uma leitura falsa (#772).
our @CONTINUOS = qw(PNAE PNATE PDDE FUNDEB);
my %CONTINUO = map { ($_ => 1) } @CONTINUOS;

# $linhas: [{ ano, programa, ... }] de UM município ou rede. $anos: os anos
# a considerar (padrão: os da própria lista; na UF, os carregados). Devolve
# [{ ano, programa }], em ordem de programa e ano.
sub lacunas ($class, $linhas, $anos_uf = undef) {
  my (%anos, %todos);
  $todos{$_} = 1 for @{ $anos_uf // [] };
  for my $l (@$linhas) {
    $todos{ $l->{ano} } = 1;
    $anos{ $l->{programa} }{ $l->{ano} } = 1 if $CONTINUO{ $l->{programa} };
  }
  my @out;
  for my $p (sort keys %anos) {
    my @tem = sort { $a <=> $b } keys %{ $anos{$p} };
    for my $ano (sort { $a <=> $b } keys %todos) {
      next if $anos{$p}{$ano};
      push @out, { ano => 0 + $ano, programa => $p } if $tem[0] < $ano && $tem[-1] > $ano;
    }
  }
  return \@out;
}

# Acrescenta rotulo e acao a cada linha { programa, ... } da lista.
sub rotular ($class, $dbh, $linhas) {
  my $nomes = $class->nomes_oficiais($dbh);
  for my $l (@$linhas) {
    my $r = $class->rotulo($l->{programa}, $nomes);
    @$l{qw(rotulo acao)} = @$r{qw(rotulo acao)};
  }
  return $linhas;
}

1;
