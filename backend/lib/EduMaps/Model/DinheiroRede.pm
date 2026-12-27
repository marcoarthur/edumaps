package EduMaps::Model::DinheiroRede;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0 uniq);
use Text::CSV;
use EduMaps::Model::PddeEscola;
use EduMaps::Model::PddePrestacao;
use EduMaps::Model::UexEscola;
use EduMaps::Model::ProgramasEducacao;

# #719 (épico #712): "O dinheiro da rede", na visão da secretaria.
#
#   * os totais por programa e ano: a rede MUNICIPAL vê todos os programas da
#     CGU do município (clean.transferencia_educ); a ESTADUAL, só o PDDE das
#     suas escolas no município (os outros repasses ao estado não estão
#     carregados — dito na tela, nunca R$ 0);
#   * a lista de escolas com os indicadores das issues #714 a #718, montada em
#     consultas em LOTE (a rede pode ter centenas de escolas);
#   * as UEx não ligadas dos municípios da conta.

my %ROTULO_LIGACAO = (fnde => 'FNDE', gestor => 'confirmada pelo gestor', automatica => 'pelo nome');

sub _ineps ($escolas) { [ map { 0 + $_->{cod_inep} } @$escolas ] }

# O último ano com repasse nas escolas da rede.
sub ano_padrao ($class, $dbh, $escolas) {
  return undef unless @$escolas;
  my ($a) = $dbh->selectrow_array(
    'SELECT max(left(ano_mes, 4))::int FROM analytics.pdde_escola_mes WHERE codigo_inep = ANY(?)', undef, _ineps($escolas));
  return $a;
}

# Totais por vínculo, ano e programa.
sub totais ($class, $dbh, $vinculos, $escolas) {
  my @out;
  for my $v (@$vinculos) {
    my %t = (tp_dependencia => $v->{tp_dependencia} + 0, co_municipio => $v->{co_municipio} + 0,
             municipio => $v->{municipio}, dependencia => $v->{dependencia});
    my @ineps = map { 0 + $_->{cod_inep} }
      grep { ($_->{co_municipio} // 0) == $v->{co_municipio} && ($_->{dependencia} // '') eq ($v->{dependencia} // '') } @$escolas;
    my $pdde_escolas = sub {
      @ineps ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@ineps) : [];
        SELECT left(ano_mes, 4)::int AS ano, 'PDDE' AS programa, sum(valor)::float8 AS valor
          FROM analytics.pdde_escola_mes WHERE codigo_inep = ANY(?) GROUP BY 1 ORDER BY 1
        SQL
    };
    if ($v->{tp_dependencia} == 3) {
      $t{fonte} = 'cgu_municipio';
      # #748 (DM-06): o PDDE da CGU é o de todas as UEx do município
      # (municipais e estaduais); na rede municipal, entra o das escolas
      # municipais, pela ligação UEx → escola.
      $t{linhas} = [ (grep { $_->{programa} ne 'PDDE' } @{ $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$v->{co_municipio}") }), @{ $pdde_escolas->() } ];
        WITH ult AS (
          SELECT DISTINCT ON (programa, data_inicio, data_fim) programa, data_inicio, valor_transferido
            FROM clean.transferencia_educ WHERE codigo_ibge = ?
           ORDER BY programa, data_inicio, data_fim, dt_snapshot DESC
        )
        SELECT extract(year FROM data_inicio)::int AS ano, programa, sum(valor_transferido)::float8 AS valor
          FROM ult GROUP BY 1, 2 ORDER BY 1, 3 DESC
        SQL
      @{ $t{linhas} } = sort { $a->{ano} <=> $b->{ano} || $b->{valor} <=> $a->{valor} } @{ $t{linhas} };
      $t{cobertura} = $class->cobertura_cgu($dbh, $v->{co_municipio});   # #1067
      $t{nota} = 'Repasses federais ao município (CGU, Portal da Transparência): todos os programas da função Educação. '
        . 'O PDDE é o das UEx das escolas municipais (pela ligação UEx → escola); o das estaduais está na rede estadual, e o que não foi ligado, em "UEx sem escola ligada".';
    }
    else {
      $t{fonte} = 'pdde_escolas';
      $t{linhas} = $pdde_escolas->();
      $t{cobertura} = $class->cobertura_pdde($dbh, \@ineps);   # #1067
      $t{nota} = 'Só o PDDE das escolas desta rede no município. Os outros repasses ao estado (FUNDEB, PNAE, PNATE…) não estão carregados no EduMaps.';
    }
    $_->{valor} = 0 + sprintf('%.2f', $_->{valor}) for @{ $t{linhas} };
    EduMaps::Model::ProgramasEducacao->rotular($dbh, $t{linhas});   # #744
    $t{lacunas} = EduMaps::Model::ProgramasEducacao->lacunas($t{linhas});   # #772
    push @out, \%t;
  }
  return \@out;
}

# #1067 (TR-01): até que mês vai cada ano dos repasses. Um ano está completo
# quando chega a dezembro E foi carregado depois de acabar (a CGU publica o
# mês com atraso; o arquivo de dezembro baixado em 18/12 ainda é parcial).
# Sem isso, "os repasses de 2026" pareciam o ano inteiro.
#   ate_mes     o último mês com repasse no ano
#   completo    1 se o ano está fechado na base
#   mes_parcial 1 se a carga foi feita durante o próprio último mês
sub _cobertura ($rows) {
  return [ map {
    my ($ano, $mes, $snap) = @$_{qw(ano ate_mes snap)};
    my ($sa, $sm) = ($snap // '') =~ /^(\d{4})-(\d{2})/;
    my $depois = defined $sa && $sa > $ano;
    +{ ano => 0 + $ano, ate_mes => 0 + $mes,
       completo    => ($mes == 12 && $depois) ? \1 : \0,
       mes_parcial => (defined $sa && $sa == $ano && $sm == $mes) ? \1 : \0 };
  } @$rows ];
}

sub cobertura_cgu ($class, $dbh, $codigo_ibge) {
  _cobertura($dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$codigo_ibge"));
    SELECT extract(year FROM data_inicio)::int AS ano, max(extract(month FROM data_inicio))::int AS ate_mes,
           max(dt_snapshot)::date::text AS snap
      FROM clean.transferencia_educ WHERE codigo_ibge = ? GROUP BY 1 ORDER BY 1
    SQL
}

# O PDDE das escolas (redes não municipais). #1079 (ES-01): o mês é o da
# base, não o do último pagamento às escolas da rede (o PDDE não sai todo
# mês: um ano fechado sem pagamento em dezembro aparecia "até setembro").
# Com o registro da carga do PDDE, o critério da #1077 (o ano da carga até o
# último mês carregado; os anteriores, completos). Sem ele, os anos passados
# são completos e o corrente (ou depois) vai até o último mês da base inteira.
sub cobertura_pdde ($class, $dbh, $ineps) {
  return [] unless @$ineps;
  require EduMaps::Model::PddeEscola;
  my $aberto = EduMaps::Model::PddeEscola->ano_aberto($dbh);
  my $corrente = (localtime)[5] + 1900;
  my $anos = $dbh->selectcol_arrayref(<<~'SQL', undef, $ineps);
    SELECT DISTINCT left(ano_mes, 4)::int FROM analytics.pdde_escola_mes WHERE codigo_inep = ANY(?) ORDER BY 1
    SQL
  my $mes_base = sub ($ano) {
    ($dbh->selectrow_array(q{SELECT max(right(ano_mes, 2)::int) FROM clean.pdde_uex WHERE left(ano_mes, 4) = ?}, undef, "$ano"))[0];
  };
  return [ map {
    my $ano = 0 + $_;
    my $em_aberto = $aberto ? $ano == $aberto->{ano} : $ano >= $corrente;
    !$em_aberto ? +{ ano => $ano, ate_mes => 12, completo => \1, mes_parcial => \0 }
      : $aberto ? +{ ano => $ano, ate_mes => $aberto->{ate_mes}, completo => \0, mes_parcial => $aberto->{mes_parcial} }
      :           +{ ano => $ano, ate_mes => 0 + ($mes_base->($ano) // 12), completo => \0, mes_parcial => \0 };
  } @$anos ];
}

# Uma linha por escola, com os indicadores e os alertas. $dias: o saldo parado.
sub escolas ($class, $dbh, $escolas, $ano, $dias) {
  return [] unless @$escolas && $ano;
  my $ineps = _ineps($escolas);
  my $h = sub ($sql, $key, @b) { $dbh->selectall_hashref($sql, $key, undef, @b) };

  my $lig = $h->(<<~'SQL', 'codigo_inep', $ineps);
    SELECT DISTINCT ON (codigo_inep) codigo_inep, origem FROM analytics.pdde_escola_mes
     WHERE codigo_inep = ANY(?) ORDER BY codigo_inep, ano_mes DESC
    SQL
  my $sem_uex = $h->(q{SELECT codigo_inep FROM clean.uex_escola_confirmacao WHERE codigo_inep = ANY(?) AND cnpj_uex IS NULL}, 'codigo_inep', $ineps);
  my $rec = $h->(<<~'SQL', 'codigo_inep', "$ano", $ineps);
    SELECT codigo_inep, sum(valor)::float8 AS recebido,
           min(right(ano_mes, 2)::int) FILTER (WHERE valor > 0) AS primeira
      FROM (SELECT codigo_inep, ano_mes, sum(valor) AS valor FROM analytics.pdde_escola_mes
             WHERE left(ano_mes, 4) = ? AND codigo_inep = ANY(?) GROUP BY 1, 2) m
     GROUP BY 1
    SQL
  my ($p75) = $dbh->selectrow_array('SELECT mes_p75 FROM analytics.pdde_calendario WHERE ano = ?', undef, $ano);
  my $exe = $h->(<<~'SQL', 'cod_inep', $ineps, "$ano");
    SELECT p.cod_inep, sum(a.custo_executado)::float8 AS executado
      FROM clean.planos_gestao p JOIN clean.planos_objetivos o ON o.plano_id = p.id JOIN clean.planos_acoes a ON a.objetivo_id = o.id
     WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
       AND to_char(a.executado_em, 'YYYY') = ?
     GROUP BY 1
    SQL
  my $mat = $h->(<<~'SQL', 'co_entidade', $ineps);
    SELECT DISTINCT ON (co_entidade) co_entidade, qt_mat_bas FROM clean.censo_matriculas
     WHERE co_entidade = ANY(?) AND qt_mat_bas > 0 ORDER BY co_entidade, nu_ano_censo DESC
    SQL
  my $sit = $h->(<<~'SQL', 'codigo_inep', $ano, $ineps);
    SELECT codigo_inep, bool_or(situacao_uex ~* 'inadimpl') AS inadimplente, bool_or(suspensao_uex) AS suspensao,
           string_agg(DISTINCT programa || ': ' || coalesce(situacao_uex, '?'), '; ') AS situacoes
      FROM clean.pdde_fnde_prestacao WHERE ano = ? AND codigo_inep = ANY(?) GROUP BY 1
    SQL
  my $pend = EduMaps::Model::PddePrestacao->_pendencias($dbh, $ineps);   # #762: UEx × EEx
  my $nec = $h->(<<~'SQL', 'cod_inep', $ineps);
    SELECT cod_inep, count(*) FILTER (WHERE categoria = 'essencial') AS essenciais
      FROM clean.manutencao_necessidades WHERE cod_inep = ANY(?) AND situacao IN ('aberta', 'no_plano') GROUP BY 1
    SQL
  my $parado = EduMaps::Model::PddeEscola->saldo_parado($dbh, $ineps, $dias);
  # Quem não registra ações do PDDE no plano não tem a execução no EduMaps: o
  # saldo seria o recebido inteiro, e o "parado", só falta de registro. Na rede,
  # o saldo e o alerta valem para quem acompanha o PDDE no plano (a mesma regra
  # da escola, #743); as demais aparecem como "não acompanhado", sem valor (#761).
  my $com_plano = EduMaps::Model::PddeEscola->acompanham_pdde($dbh, $ineps);

  my @l;
  for my $e (@$escolas) {
    my $i = 0 + $e->{cod_inep};
    my $r = $rec->{$i};
    my $recebido = $r ? 0 + sprintf('%.2f', $r->{recebido}) : undef;
    my $m = $mat->{$i} ? $mat->{$i}{qt_mat_bas} : undef;
    my $origem = $sem_uex->{$i} ? 'sem_uex' : $lig->{$i} ? $lig->{$i}{origem} : undef;
    my $s = $sit->{$i};
    my $depois = ($r && $r->{primeira} && $p75) ? ($r->{primeira} > $p75 ? 1 : 0) : undef;
    my %a = (
      depois_do_calendario => $depois ? 1 : 0,
      saldo_parado         => ($parado->{$i} && $com_plano->{$i}) ? 1 : 0,
      inadimplente         => ($s && $s->{inadimplente}) ? 1 : 0,
      suspensao            => ($s && $s->{suspensao}) ? 1 : 0,
      pendencia            => ($pend->{$i} && $pend->{$i}{alguma}) ? 1 : 0,
      sem_uex              => (!$origem || $origem eq 'sem_uex') ? 1 : 0,
    );
    push @l, {
      cod_inep => $i, nome => $e->{nome}, municipio => $e->{municipio}, dependencia => $e->{dependencia},
      co_municipio => $e->{co_municipio},
      ligacao => $origem, ligacao_rotulo => $origem ? ($ROTULO_LIGACAO{$origem} // 'sem UEx') : 'sem UEx ligada',
      recebido => $recebido,
      por_aluno => (defined $recebido && $m) ? 0 + sprintf('%.2f', $recebido / $m) : undef,
      primeira_parcela => $r ? $r->{primeira} : undef,
      depois_do_calendario => defined $depois ? ($depois ? \1 : \0) : undef,
      saldo_estimado => (defined $recebido && $com_plano->{$i})
        ? 0 + sprintf('%.2f', $recebido - ($exe->{$i} ? $exe->{$i}{executado} // 0 : 0)) : undef,
      acompanha_execucao => $com_plano->{$i} ? \1 : \0,
      saldo_parado_dias => ($parado->{$i} && $com_plano->{$i}) ? $parado->{$i}{dias} : undef,
      saldo_parado_valor => ($parado->{$i} && $com_plano->{$i}) ? $parado->{$i}{valor} : undef,
      situacao_fnde => $s ? $s->{situacoes} : undef,
      pendencia_atual => $a{pendencia} ? \1 : \0,
      pendencia_uex => $pend->{$i} ? EduMaps::Model::PddePrestacao::_b($pend->{$i}{uex}) : undef,
      pendencia_eex => $pend->{$i} ? EduMaps::Model::PddePrestacao::_b($pend->{$i}{eex}) : undef,
      pendencia_exercicio => $pend->{$i} ? $pend->{$i}{exercicio} : undef,
      essenciais_abertas => $nec->{$i} ? 0 + $nec->{$i}{essenciais} : 0,
      alertas => [ grep { $a{$_} } sort keys %a ],
    };
  }
  return \@l;
}

# #761: o saldo estimado só soma quem acompanha o PDDE no plano.
sub resumo_saldo ($class, $linhas) {
  my @com = grep { ${ $_->{acompanha_execucao} } } @$linhas;
  return { n_acompanham => scalar @com, n_sem_acompanhamento => @$linhas - @com,
           saldo_estimado_acompanhadas => 0 + sprintf('%.2f', sum0(map { $_->{saldo_estimado} // 0 } @com)) };
}

# Filtros: alerta (só com alerta), dep (tp_dependencia), mun (co_municipio), q (nome ou INEP).
sub filtrar ($class, $linhas, $f) {
  my $q = lc($f->{q} // '');
  $q =~ s/^\s+|\s+$//g;
  my %dep = (1 => 'Federal', 2 => 'Estadual', 3 => 'Municipal');
  return [ grep {
    (!$f->{alerta} || @{ $_->{alertas} })
      && (!$f->{mun} || ($_->{co_municipio} // 0) == $f->{mun})
      && (!$f->{dep} || ($_->{dependencia} // '') eq ($dep{ $f->{dep} } // ''))
      && (!length $q || index(lc($_->{nome} // ''), $q) >= 0 || index("$_->{cod_inep}", $q) == 0)
  } @$linhas ];
}

sub nao_ligadas ($class, $dbh, $vinculos) {
  return [ map { EduMaps::Model::UexEscola->nao_ligadas($dbh, $_) } uniq map { $_->{co_municipio} } @$vinculos ];
}

my %ALERTA = (depois_do_calendario => 'parcela depois do calendário', saldo_parado => 'saldo parado',
              inadimplente => 'inadimplente', suspensao => 'pagamento suspenso', pendencia => 'pendência no FNDE',
              sem_uex => 'sem UEx ligada');

sub csv ($class, $linhas, $ano) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $br = sub ($v) { return '' unless defined $v; (my $s = sprintf('%.2f', $v)) =~ tr/./,/; $s };
  my $out = '';
  $csv->combine('INEP', 'Escola', 'Município', 'Rede', 'Ligação da UEx', "PDDE recebido $ano (R\$)", 'PDDE por aluno (R$)',
    'Mês da 1ª parcela', 'Depois do calendário usual', 'Saldo estimado (R$; vazio se não acompanha)', 'Acompanha o PDDE no plano', 'Saldo parado (dias)',
    'Situação no FNDE', 'Pendência atual', 'Pendência da UEx (escola)', 'Pendência da EEx/EM (rede)', 'Exercício da pendência', 'Necessidades essenciais abertas', 'Alertas');
  $out .= $csv->string;
  for my $l (@$linhas) {
    $csv->combine($l->{cod_inep}, $l->{nome}, $l->{municipio}, $l->{dependencia}, $l->{ligacao_rotulo},
      $br->($l->{recebido}), $br->($l->{por_aluno}), $l->{primeira_parcela} // '',
      defined $l->{depois_do_calendario} ? (${ $l->{depois_do_calendario} } ? 'sim' : 'não') : '',
      $br->($l->{saldo_estimado}), (${ $l->{acompanha_execucao} } ? 'sim' : 'não'), $l->{saldo_parado_dias} // '', $l->{situacao_fnde} // '',
      ${ $l->{pendencia_atual} } ? 'sim' : 'não',
      (map { defined $_ ? ($$_ ? 'sim' : 'não') : '' } @{$l}{qw(pendencia_uex pendencia_eex)}), $l->{pendencia_exercicio} // '',
      $l->{essenciais_abertas},
      join(', ', map { $ALERTA{$_} // $_ } @{ $l->{alertas} }));
    $out .= $csv->string;
  }
  return $out;
}

1;
