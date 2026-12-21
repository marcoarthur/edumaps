package EduMaps::Model::ConferenciaCenso;
use Mojo::Base -base, -signatures;
use utf8;
use Time::Local qw(timegm);

# ============================================================================
# A conferência do Censo (#1030, rodada OP, OP-04)
# ============================================================================
#
# "O Censo deste ano vai sair certo?": o que a escola declarou no último
# Censo publicado, ao lado do anterior, com aviso nas mudanças fortes. Só
# leitura do que o INEP publicou: o EduMaps não escreve nem pré-preenche o
# Educacenso e não recebe correção (condição da P5).
#
# Mudança forte (decisões do developer, 21/12/2026):
#   - a matrícula total que caiu 20% ou mais (e ao menos 10 alunos);
#   - a etapa que a escola oferecia e que zerou;
#   - o item ESSENCIAL de infraestrutura que passou de "tem" para "não tem"
#     (água potável, energia, esgoto, banheiro, cozinha, alimentação e
#     internet). Com todos os itens, o aviso marcaria 26% das escolas
#     públicas e perderia o sentido; os demais aparecem como "mudou".
#
# Fontes: clean.censo_matriculas_serie (#773) e clean.censo_escolas_serie.
# As edições são as duas mais recentes da série das escolas.

our $QUEDA_FORTE   = 0.20;
our $QUEDA_MINIMA  = 10;

# [coluna, rótulo]; a primeira é o total
our @MATRICULAS = (
  [ qt_mat_bas     => 'Total da educação básica' ],
  [ qt_mat_inf_cre => 'Creche' ],
  [ qt_mat_inf_pre => 'Pré-escola' ],
  [ qt_mat_fund_ai => 'Ensino fundamental, anos iniciais' ],
  [ qt_mat_fund_af => 'Ensino fundamental, anos finais' ],
  [ qt_mat_med     => 'Ensino médio' ],
  [ qt_mat_prof    => 'Educação profissional' ],
  [ qt_mat_eja     => 'Educação de jovens e adultos (EJA)' ],
  [ qt_mat_esp     => 'Educação especial (também contada nas etapas)' ],
);
# as etapas em que "zerou" é mudança forte (a especial não: é a mesma
# matrícula contada de novo, e zerar pode ser real)
our %ETAPA_ZERA = map { $_ => 1 } qw(qt_mat_inf_cre qt_mat_inf_pre qt_mat_fund_ai qt_mat_fund_af qt_mat_med qt_mat_prof qt_mat_eja);

# [chave, rótulo, colunas somadas]
our @QUANTIDADES = (
  [ docentes     => 'Docentes',                         ['qt_doc_bas'] ],
  [ salas        => 'Salas de aula utilizadas',         ['qt_salas_utilizadas'] ],
  [ computadores => 'Computadores para os alunos',      ['qt_desktop_aluno', 'qt_comp_portatil_aluno'] ],
  [ turmas       => 'Turmas',                           ['qt_tur_bas'] ],
);

# [chave, rótulo, coluna, invertida (a coluna diz "não tem"), essencial]
our @INFRA = (
  [ agua_potavel   => 'Água potável',                    'in_agua_potavel',               0, 1 ],
  [ energia        => 'Energia elétrica',                'in_energia_inexistente',        1, 1 ],
  [ esgoto         => 'Esgoto (rede ou fossa)',          'in_esgoto_inexistente',         1, 1 ],
  [ banheiro       => 'Banheiro',                        'in_banheiro',                   0, 1 ],
  [ cozinha        => 'Cozinha',                         'in_cozinha',                    0, 1 ],
  [ alimentacao    => 'Alimentação escolar',             'in_alimentacao',                0, 1 ],
  [ internet       => 'Internet',                        'in_internet',                   0, 1 ],
  [ internet_alunos=> 'Internet para os alunos',         'in_internet_alunos',            0, 0 ],
  [ banda_larga    => 'Banda larga',                     'in_banda_larga',                0, 0 ],
  [ banheiro_pne   => 'Banheiro acessível',              'in_banheiro_pne',               0, 0 ],
  [ acessibilidade => 'Algum recurso de acessibilidade', 'in_acessibilidade_inexistente', 1, 0 ],
  [ rampas         => 'Rampas',                          'in_acessibilidade_rampas',      0, 0 ],
  [ biblioteca     => 'Biblioteca',                      'in_biblioteca',                 0, 0 ],
  [ sala_leitura   => 'Sala de leitura',                 'in_sala_leitura',               0, 0 ],
  [ lab_ciencias   => 'Laboratório de ciências',         'in_laboratorio_ciencias',       0, 0 ],
  [ lab_informatica=> 'Laboratório de informática',      'in_laboratorio_informatica',    0, 0 ],
  [ quadra         => 'Quadra de esportes',              'in_quadra_esportes',            0, 0 ],
  [ refeitorio     => 'Refeitório',                      'in_refeitorio',                 0, 0 ],
  [ patio_coberto  => 'Pátio coberto',                   'in_patio_coberto',              0, 0 ],
);

my %SITUACAO = (1 => 'em atividade', 2 => 'paralisada', 3 => 'extinta', 4 => 'extinta no ano anterior');

# As duas edições mais recentes da série das escolas: (atual, anterior).
sub anos ($class, $dbh) {
  my $r = $dbh->selectcol_arrayref(
    'SELECT DISTINCT nu_ano_censo FROM clean.censo_escolas_serie ORDER BY 1 DESC LIMIT 2');
  return (map { defined $_ ? 0 + $_ : undef } @$r[0, 1]);
}

# A data de referência do Censo Escolar: a última quarta-feira de maio.
sub data_referencia ($class, $ano) {
  my $t = timegm(0, 0, 12, 31, 4, $ano);          # 31 de maio
  my $dow = (gmtime $t)[6];                         # 0 = domingo
  my $dia = 31 - (($dow - 3) % 7);
  return sprintf '%04d-05-%02d', $ano, $dia;
}

# O próximo Censo a partir de "hoje" (AAAA-MM-DD): o deste ano, se a data
# de referência ainda não passou; senão, o do ano seguinte.
sub proximo_censo ($class, $hoje) {
  my ($a) = $hoje =~ /^(\d{4})/;
  my $d = $class->data_referencia($a);
  return $hoje le $d ? { ano => 0 + $a, data_referencia => $d } : { ano => $a + 1, data_referencia => $class->data_referencia($a + 1) };
}

# ---------------------------------------------------------------------------
# a comparação (pura): as linhas de duas edições de uma escola
# ---------------------------------------------------------------------------

sub _n ($v) { defined $v ? 0 + $v : undef }

sub _pct ($ant, $atu) {
  return undef unless defined $ant && defined $atu && $ant > 0;
  return sprintf('%.1f', 100 * ($atu - $ant) / $ant) + 0;
}

sub _br_pct ($p) { my $s = sprintf('%.0f', abs $p); "$s%" }

# $m{ant,atu}: matrículas; $e{ant,atu}: escolas (hashrefs ou undef)
sub comparar ($class, $anos, $m_ant, $m_atu, $e_ant, $e_atu) {
  my ($atual, $anterior) = @$anos;
  my (@avisos, @mat, @qtd, @infra);

  for my $c (@MATRICULAS) {
    my ($col, $rot) = @$c;
    my ($a, $b) = (_n($m_ant && $m_ant->{$col}), _n($m_atu && $m_atu->{$col}));
    next if !$a && !$b && $col ne 'qt_mat_bas';
    my %l = (chave => $col, rotulo => $rot, anterior => $a, atual => $b,
             diferenca => (defined $a && defined $b) ? $b - $a : undef, variacao_pct => _pct($a, $b), forte => 0);
    if ($col eq 'qt_mat_bas' && defined $a && defined $b && $a - $b >= $QUEDA_MINIMA && $b <= $a * (1 - $QUEDA_FORTE)) {
      $l{forte} = 1;
      push @avisos, { chave => $col, tipo => 'queda',
        texto => sprintf('A matrícula total caiu de %d para %d (%s), de %d para %d.', $a, $b, '−' . _br_pct(_pct($a, $b)), $anterior, $atual) };
    }
    elsif ($ETAPA_ZERA{$col} && ($a // 0) > 0 && defined $b && $b == 0
           || $ETAPA_ZERA{$col} && ($a // 0) > 0 && !defined $b && $m_atu) {
      $l{forte} = 1;
      push @avisos, { chave => $col, tipo => 'etapa',
        texto => sprintf('%s: tinha %d %s em %d e nenhuma em %d.', $rot, $a, $a == 1 ? 'matrícula' : 'matrículas', $anterior, $atual) };
    }
    push @mat, \%l;
  }

  for my $q (@QUANTIDADES) {
    my ($k, $rot, $cols) = @$q;
    my $soma = sub ($e) {
      return undef unless $e;
      my @v = grep { defined } map { $e->{$_} } @$cols;
      return @v ? do { my $s = 0; $s += $_ for @v; $s } : undef;
    };
    my ($a, $b) = ($soma->($e_ant), $soma->($e_atu));
    next unless defined $a && defined $b;     # as turmas de 2025 não estão na base
    push @qtd, { chave => $k, rotulo => $rot, anterior => $a, atual => $b, diferenca => $b - $a, variacao_pct => _pct($a, $b) };
  }

  for my $i (@INFRA) {
    my ($k, $rot, $col, $inv, $ess) = @$i;
    my $tem = sub ($e) {
      return undef unless $e && defined $e->{$col};
      return $inv ? ($e->{$col} ? 0 : 1) : ($e->{$col} ? 1 : 0);
    };
    my ($a, $b) = ($tem->($e_ant), $tem->($e_atu));
    next unless defined $a || defined $b;
    my $mudou = (defined $a && defined $b && $a != $b) ? ($b ? 'apareceu' : 'sumiu') : undef;
    my $forte = ($ess && ($mudou // '') eq 'sumiu') ? 1 : 0;
    push @infra, { chave => $k, rotulo => $rot, anterior => $a, atual => $b, mudou => $mudou, essencial => $ess, forte => $forte };
    push @avisos, { chave => $k, tipo => 'infraestrutura',
      texto => sprintf('%s: tinha em %d e não tem em %d.', $rot, $anterior, $atual) } if $forte;
  }

  my $sit = _n($e_atu && $e_atu->{tp_situacao_funcionamento});
  return {
    avisos         => \@avisos,
    matriculas     => \@mat,
    quantidades    => \@qtd,
    infraestrutura => \@infra,
    situacao       => defined $sit ? ($SITUACAO{$sit} // undef) : undef,
    tem_anterior   => ($m_ant || $e_ant) ? 1 : 0,
    tem_atual      => ($m_atu || $e_atu) ? 1 : 0,
  };
}

# ---------------------------------------------------------------------------
# a escola e a rede
# ---------------------------------------------------------------------------

sub _linhas ($class, $dbh, $tabela, $ineps, $anos) {
  my $rows = $dbh->selectall_arrayref(
    "SELECT * FROM $tabela WHERE co_entidade = ANY(?::bigint[]) AND nu_ano_censo = ANY(?::smallint[])",
    { Slice => {} }, $ineps, [ grep { defined } @$anos ]);
  my %por;
  $por{ $_->{co_entidade} }{ $_->{nu_ano_censo} } = $_ for @$rows;
  return \%por;
}

sub _nome ($class, $dbh, $inep) {
  my ($n) = $dbh->selectrow_array(
    'SELECT no_entidade FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return $n;
}

# %o: anos => [atual, anterior] (os testes fixam), hoje => AAAA-MM-DD
sub escola ($class, $dbh, $inep, %o) {
  my $anos = $o{anos} // [ $class->anos($dbh) ];
  my ($atual, $anterior) = @$anos;
  my $hoje = $o{hoje} // $dbh->selectrow_array(q{SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date::text});
  my %base = (
    escola   => { cod_inep => 0 + $inep, nome => $class->_nome($dbh, $inep) },
    atual    => $atual, anterior => $anterior,
    proximo_censo => $class->proximo_censo($hoje),
    regra    => { queda_pct => 100 * $QUEDA_FORTE, queda_minima => $QUEDA_MINIMA },
  );
  return { %base, sem_dados => 1, avisos => [], matriculas => [], quantidades => [], infraestrutura => [] }
    unless $atual;
  my $m = $class->_linhas($dbh, 'clean.censo_matriculas_serie', [ 0 + $inep ], $anos)->{$inep} // {};
  my $e = $class->_linhas($dbh, 'clean.censo_escolas_serie', [ 0 + $inep ], $anos)->{$inep} // {};
  my $c = $class->comparar($anos, $anterior ? $m->{$anterior} : undef, $m->{$atual}, $anterior ? $e->{$anterior} : undef, $e->{$atual});
  return { %base, sem_dados => $c->{tem_atual} ? 0 : 1, %$c };
}

# A rede: as escolas com mudança forte. $escolas: rede_escolas (cod_inep, nome).
sub rede ($class, $dbh, $escolas, %o) {
  my $anos = $o{anos} // [ $class->anos($dbh) ];
  my ($atual, $anterior) = @$anos;
  my $hoje = $o{hoje} // $dbh->selectrow_array(q{SELECT (now() AT TIME ZONE 'America/Sao_Paulo')::date::text});
  my %out = (atual => $atual, anterior => $anterior, proximo_censo => $class->proximo_censo($hoje),
             regra => { queda_pct => 100 * $QUEDA_FORTE, queda_minima => $QUEDA_MINIMA },
             total_escolas => scalar @$escolas, escolas_com_dados => 0, escolas => []);
  return \%out unless $atual && @$escolas;
  my @ineps = map { 0 + $_->{cod_inep} } @$escolas;
  my $m = $class->_linhas($dbh, 'clean.censo_matriculas_serie', \@ineps, $anos);
  my $e = $class->_linhas($dbh, 'clean.censo_escolas_serie', \@ineps, $anos);
  for my $s (sort { lc($a->{nome} // '') cmp lc($b->{nome} // '') } @$escolas) {
    my $i = $s->{cod_inep};
    my ($mi, $ei) = ($m->{$i} // {}, $e->{$i} // {});
    my $c = $class->comparar($anos, $anterior ? $mi->{$anterior} : undef, $mi->{$atual}, $anterior ? $ei->{$anterior} : undef, $ei->{$atual});
    next unless $c->{tem_atual};
    $out{escolas_com_dados}++;
    next unless @{ $c->{avisos} };
    push @{ $out{escolas} }, { cod_inep => 0 + $i, nome => $s->{nome}, avisos => [ map { $_->{texto} } @{ $c->{avisos} } ] };
  }
  return \%out;
}

1;
