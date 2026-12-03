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
  FUNDEB                     => [ 'Complementação da União ao Fundeb', '00SB' ],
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
