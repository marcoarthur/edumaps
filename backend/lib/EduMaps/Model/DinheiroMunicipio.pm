package EduMaps::Model::DinheiroMunicipio;
use Mojo::Base -strict, -signatures;
use utf8;
use Text::CSV;
use EduMaps::Model::PddeEscola;
use EduMaps::Model::ExecucaoEducacao;
use EduMaps::Model::ProgramasEducacao;

# #722 (épico #712): a página PÚBLICA "o dinheiro da educação no município".
# A mesma estrutura para todo município, só com dado público e agregado
# (D7): os repasses federais (CGU), o PDDE das escolas por rede, a execução
# orçamentária da educação (SICONFI, #720), os mínimos legais (#721; até lá,
# "não carregado") e o resumo da folha da rede municipal. Cada seção diz a
# fonte e a data da carga; seção sem dado diz que não há (nunca zero).
# Nada dos planos de gestão das escolas.

my @MESES = qw(janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro);
my %REDE = (1 => 'federal', 2 => 'estadual', 3 => 'municipal', 4 => 'privada');

sub municipio ($class, $dbh, $ibge) {
  return $dbh->selectrow_hashref(
    'SELECT codigo_ibge, nome_municipio AS nome, sigla_uf AS uf FROM clean.malha_municipio WHERE codigo_ibge = ?', undef, "$ibge");
}

# Os repasses federais da educação ao município, por programa e ano, com o
# snapshot mais recente de cada período (o mesmo critério da #719).
sub repasses ($class, $dbh, $ibge) {
  my $linhas = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$ibge");
    WITH ult AS (
      SELECT DISTINCT ON (programa, data_inicio, data_fim) programa, data_inicio, valor_transferido
        FROM clean.transferencia_educ WHERE codigo_ibge = ?
       ORDER BY programa, data_inicio, data_fim, dt_snapshot DESC
    )
    SELECT extract(year FROM data_inicio)::int AS ano, programa, round(sum(valor_transferido), 2)::float8 AS valor
      FROM ult GROUP BY 1, 2 ORDER BY 1, 3 DESC
    SQL
  my ($carga) = $dbh->selectrow_array(
    q{SELECT max(dt_snapshot)::text FROM clean.transferencia_educ WHERE codigo_ibge = ?}, undef, "$ibge");
  EduMaps::Model::ProgramasEducacao->rotular($dbh, $linhas);   # #744
  return {
    linhas => $linhas,
    lacunas => EduMaps::Model::ProgramasEducacao->lacunas($linhas),   # #772: a regra no servidor
    # #1071 (MD-01): até que mês vai cada ano (o mesmo cálculo das telas da rede, #1067)
    cobertura => do { require EduMaps::Model::DinheiroRede; EduMaps::Model::DinheiroRede->cobertura_cgu($dbh, $ibge) },
    # #748 (DM-06): o PDDE da CGU soma as UEx de todas as escolas do município
    nota_pdde => 'O PDDE desta tabela é o de todas as UEx do município (escolas municipais e estaduais); a divisão por rede está na seção 2.',
    fonte  => { nome => 'CGU, Portal da Transparência: transferências da União ao município (função Educação)',
                url => 'https://portaldatransparencia.gov.br/download-de-dados/transferencias', data_carga => $carga },
  };
}

# O PDDE às escolas do município, por ano: o total das UEx (CGU), quanto
# chegou às escolas de cada rede pela ligação UEx → escola (uex-escola-v2), o
# que ficou em UEx sem escola ligada e o mês usual da 1ª parcela.
sub pdde ($class, $dbh, $ibge, $exercicio = undef) {   # #810: o exercício do PDDE retido
  my $uex = $dbh->selectall_hashref(<<~'SQL', 'ano', undef, "$ibge");
    SELECT left(ano_mes, 4)::int AS ano, count(DISTINCT cnpj_uex)::int AS n_uex, round(sum(valor), 2)::float8 AS total
      FROM clean.pdde_uex WHERE codigo_ibge = ? GROUP BY 1
    SQL
  my $redes = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$ibge");
    WITH dep AS (
      SELECT DISTINCT ON (co_entidade) co_entidade, tp_dependencia
        FROM clean.censo_escolas ORDER BY co_entidade, nu_ano_censo DESC
    )
    SELECT left(p.ano_mes, 4)::int AS ano, d.tp_dependencia::int AS tp_dependencia,
           count(DISTINCT p.codigo_inep)::int AS n_escolas, round(sum(p.valor), 2)::float8 AS valor
      FROM analytics.pdde_escola_mes p
      LEFT JOIN dep d ON d.co_entidade = p.codigo_inep
     WHERE p.codigo_ibge = ?
     GROUP BY 1, 2 ORDER BY 1, 2
    SQL
  my $prim = $dbh->selectall_hashref(<<~'SQL', 'ano', undef, "$ibge");
    WITH m AS (
      SELECT cnpj_uex, left(ano_mes, 4)::int AS ano, right(ano_mes, 2)::int AS mes
        FROM clean.pdde_uex WHERE codigo_ibge = ?
       GROUP BY 1, 2, 3 HAVING sum(valor) > 0
    ), p AS (SELECT cnpj_uex, ano, min(mes) AS mes FROM m GROUP BY 1, 2)
    SELECT ano, percentile_disc(0.5) WITHIN GROUP (ORDER BY mes)::int AS mes_mediano FROM p GROUP BY 1
    SQL
  my $cal = $dbh->selectall_hashref('SELECT ano, mes_mediano, mes_p75 FROM analytics.pdde_calendario', 'ano');

  my %por_ano;
  for my $r (@$redes) {
    push @{ $por_ano{ $r->{ano} }{redes} }, {
      rede => (defined $r->{tp_dependencia} ? $REDE{ $r->{tp_dependencia} } // 'outra' : 'sem cadastro no Censo'),
      n_escolas => $r->{n_escolas}, valor => $r->{valor} };
  }
  my @anos;
  for my $ano (sort { $b <=> $a } keys %$uex) {
    my $u = $uex->{$ano};
    my $redes_ano = $por_ano{$ano}{redes} // [];
    my $ligado = 0; $ligado += $_->{valor} for @$redes_ano;
    my $sem = $u->{total} - $ligado;
    my $mm = $prim->{$ano} ? $prim->{$ano}{mes_mediano} : undef;
    my $c = $cal->{$ano};
    push @anos, {
      ano => 0 + $ano, total_uex => $u->{total}, n_uex => $u->{n_uex}, redes => $redes_ano,
      sem_escola_ligada => ($sem > 0.005 ? 0 + sprintf('%.2f', $sem) : 0),
      mes_usual_municipio => $mm, mes_usual_municipio_nome => ($mm ? $MESES[ $mm - 1 ] : undef),
      mes_usual_pais => ($c ? $c->{mes_mediano} + 0 : undef), mes_p75_pais => ($c ? $c->{mes_p75} + 0 : undef),
    };
  }
  return {
    anos => \@anos,
    fnde => $class->fnde($dbh, $ibge, $exercicio),   # #779; #810: o exercício
    fonte => EduMaps::Model::PddeEscola->_fonte($dbh),
    metodo => 'ligação UEx → escola uex-escola-v2 (FNDE, gestor e nome, confiança alta e média); calendário pdde-calendario-v1',
  };
}

# #779 (DS-02): a situação das escolas MUNICIPAIS em funcionamento no FNDE
# (PDDE Info, dado público): quantas têm pendência de prestação de contas da
# própria escola (UEx) e quantas da prefeitura (EEx/EM), com o exercício e a
# lista. A regra é a de PddePrestacao->pendencia_partes (#762). Sem dado do
# PDDE Info: com_dado 0, nunca "0 pendências".
# #810 (pdde-retido-v2): o exercício escolhido (padrão: o mais recente com
# dado); as pendências e o retido são os do registro daquele exercício.
sub fnde ($class, $dbh, $ibge, $exercicio = undef) {
  require EduMaps::Model::PddePrestacao;
  my $P = 'EduMaps::Model::PddePrestacao';
  my $esc = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$ibge");
    SELECT co_entidade::bigint AS cod_inep, no_entidade AS nome FROM clean.censo_escolas
     WHERE co_municipio::text = ? AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1
       AND nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas)
    SQL
  my @ineps = map { $_->{cod_inep} } @$esc;
  # o exercício pedido (o controller já validou) ou o mais recente das escolas do município
  my $ex = (defined $exercicio ? $P->exercicio_retido($dbh, $exercicio, ineps => \@ineps) : undef)
    // $P->exercicio_retido($dbh, undef, ineps => \@ineps);
  my $p = defined $ex ? $P->_pendencias($dbh, \@ineps, $ex) : {};
  # #788 (DT-01): o devido e o pago no exercício da pendência, pelo dono
  my $ret = $P->retido_por_dono($dbh, [ map { $_->{cod_inep} } @$esc ], $p, $ex);
  my $pv = delete $ret->{por_escola};
  my (@lista, %ex);
  my %n = (escolas => scalar @$esc, com_dado => 0, com_pendencia_uex => 0, com_pendencia_eex => 0);
  for my $e (sort { $a->{nome} cmp $b->{nome} } @$esc) {
    my $x = $p->{ $e->{cod_inep} } or next;
    $n{com_dado}++;
    $n{com_pendencia_uex}++ if $x->{uex};
    $n{com_pendencia_eex}++ if $x->{eex};
    next unless $x->{alguma};
    $ex{ $x->{exercicio} } = 1;
    push @lista, { cod_inep => 0 + $e->{cod_inep}, nome => $e->{nome},
                   pendencia_uex => EduMaps::Model::PddePrestacao::_b($x->{uex}),
                   pendencia_eex => EduMaps::Model::PddePrestacao::_b($x->{eex}),
                   pendencia_exercicio => $x->{exercicio},
                   devido => $pv->{ $e->{cod_inep} } ? $pv->{ $e->{cod_inep} }{devido} : undef,
                   pago   => $pv->{ $e->{cod_inep} } ? $pv->{ $e->{cod_inep} }{pago} : undef };
  }
  my ($carga) = $dbh->selectrow_array(<<~'SQL');
    SELECT to_char(max(import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata
     WHERE table_name = 'clean.pdde_fnde_repasse'
    SQL
  return { %n, retido => $ret, exercicios => [ sort { $b <=> $a } map { 0 + $_ } keys %ex ], escolas_com_pendencia => \@lista,
           exercicio => $ex, exercicios_disponiveis => $P->exercicios_retido($dbh, ineps => \@ineps),   # #810
           fonte => { nome => 'FNDE, PDDE Info: a prestação de contas do PDDE por escola', data_carga => $carga } };
}

# A execução orçamentária da educação do próprio município (#720).
sub execucao ($class, $dbh, $ibge, $ano = undef, $limite = $EduMaps::Model::ExecucaoEducacao::LIMITE_PAGO) {
  my $M = 'EduMaps::Model::ExecucaoEducacao';
  my $anos = $M->anos($dbh, sprintf('%07d', $ibge));
  my ($pedido) = defined $ano ? grep { $_->{exercicio} == $ano } @$anos : ();
  my $a = $pedido ? $ano : $M->ano_padrao($anos);
  return {
    anos => [ map { { exercicio => 0 + $_->{exercicio}, bimestre => 0 + $_->{bimestre} } } @$anos ],
    execucao => (defined $a ? $M->por_ente($dbh, sprintf('%07d', $ibge), $a, $limite) : undef),
    fonte => { nome => 'SICONFI (Tesouro Nacional): RREO Anexo 02 e DCA Anexo I-E', url => 'https://siconfi.tesouro.gov.br' },
  };
}

# Os mínimos legais (#721), do mesmo exercício da execução mostrada, quando
# carregados (RREO Anexo 14); ao lado, o Fundeb na remuneração que a folha
# já calcula, se houver. Sem carga: "não carregado" (nunca zero).
sub minimos ($class, $dbh, $ibge, $ano = undef, $folha_fundeb = undef) {
  my $m = EduMaps::Model::ExecucaoEducacao->minimos_do_ano($dbh, sprintf('%07d', $ibge), $ano);
  return {
    estado => ($m ? 'carregado' : 'nao_carregado'),
    texto  => ($m ? undef : 'Os mínimos legais declarados pelo município (25% em MDE, 70% do Fundeb na remuneração e as partes do VAAT) não estão carregados no EduMaps para este município.'),
    minimos => $m,
    fundeb_folha => $folha_fundeb,
  };
}

# O resumo da folha da rede municipal a partir do painel financeiro (#614).
sub resumo_folha ($class, $r) {
  return undef unless $r && !$r->{error};
  my $f = $r->{fundeb} // {};
  my $parte = $f->{parte_70} // $f->{parte_70_estimada};
  return {
    ano => $r->{ano}, anos => $r->{anos}, meses => ($r->{periodo} // {})->{meses},
    total => ($r->{por_fonte} // {})->{total}, fundeb_70 => ($r->{por_fonte} // {})->{fundeb_70},
    profissionais => $r->{total_profissionais}, data_carga => $r->{carga_folha},
    fundeb => (defined $parte ? { parte_70 => $parte, estimada => (defined $f->{parte_70} ? \0 : \1),
                                  ano_receita => $f->{ano_receita}, fonte => $f->{fonte} } : undef),
    fonte => { nome => 'SIOPE (FNDE): remuneração dos profissionais da educação da rede municipal' },
  };
}

# #723: a marca da Amazônia Legal (lista do IBGE) e o repasse federal por
# aluno do município contra a mediana das redes do mesmo porte na UF (o
# mesmo cálculo da comparação de redes).
sub amazonia_legal ($class, $dbh, $ibge) {
  my ($e) = eval { $dbh->selectrow_array('SELECT edicao FROM clean.amazonia_legal WHERE codigo_ibge = ?', undef, "$ibge") };
  return { dentro => ($e ? \1 : \0), edicao => $e,
           fonte => 'IBGE: Municípios da Amazônia Legal' };
}

sub repasse_por_aluno ($class, $dbh, $ibge, $uf) {
  require EduMaps::Model::Redes;
  my $rep = eval { EduMaps::Model::Redes->repasse_federal($dbh, $uf) } or return undef;
  my ($l) = grep { $_->{codigo_ibge} eq "$ibge" } @{ $rep->{redes} } or return undef;
  return undef unless defined $l->{repasse_por_aluno};
  my $m = defined $l->{porte} ? $rep->{medianas_porte}{ $l->{porte} } : undef;
  $m = undef if $m && $m->{n} < $EduMaps::Model::Redes::REPASSE_MIN_REDES;   # com 1 ou 2 redes, sem comparação
  return {
    ano => $rep->{ano}, ano_censo => $rep->{ano_censo}, porte => $l->{porte}, matriculas => $l->{matriculas},
    repasse_por_aluno => $l->{repasse_por_aluno}, complementacao_fundeb_por_aluno => $l->{complementacao_fundeb_por_aluno},
    mediana_porte => ($m ? $m->{repasse_por_aluno} : undef), redes_porte => ($m ? $m->{n} : undef),
    vs_mediana_porte => $l->{repasse_vs_mediana_porte},
  };
}


# #1071: "até novembro", "até dezembro, parcial"; undef no ano completo.
sub _ate_mes ($c) {
  return undef if !$c->{ate_mes} || ${ $c->{completo} };
  return 'até ' . $MESES[ $c->{ate_mes} - 1 ] . (${ $c->{mes_parcial} } ? ', parcial' : '');
}

sub csv ($class, $d) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $br = sub ($v) { return '' unless defined $v; (my $s = sprintf('%.2f', $v)) =~ tr/./,/; $s };
  my $out = '';
  my $linha = sub (@c) { $csv->combine(@c); $out .= $csv->string };
  $linha->('Seção', 'Ano', 'Item', 'Indicador', 'Valor', 'Fonte', 'Data da carga');
  my $rf = $d->{repasses}{fonte};
  if (my $p = $d->{repasse_por_aluno}) {
    $linha->('Repasse federal por aluno', $p->{ano}, 'rede municipal', 'repasse federal por aluno (R$)', $br->($p->{repasse_por_aluno}), $rf->{nome}, $rf->{data_carga} // '');
    $linha->('Repasse federal por aluno', $p->{ano}, 'rede municipal', 'complementação da União ao Fundeb por aluno (R$)', $br->($p->{complementacao_fundeb_por_aluno}), $rf->{nome}, $rf->{data_carga} // '');
    $linha->('Repasse federal por aluno', $p->{ano}, "mediana das redes do porte na UF ($p->{redes_porte})", 'repasse federal por aluno (R$)', $br->($p->{mediana_porte}), $rf->{nome}, $rf->{data_carga} // '')
      if defined $p->{mediana_porte};
  }
  $linha->('Amazônia Legal', $d->{amazonia_legal}{edicao} // '', '', 'município na Amazônia Legal', (${ $d->{amazonia_legal}{dentro} } ? 'sim' : 'não'), $d->{amazonia_legal}{fonte}, '');
  # #1071 (MD-01): o ano aberto ganha uma linha que diz até que mês vai (a
  # coluna Ano segue só com o número, para quem soma por ano)
  for my $c (@{ $d->{repasses}{cobertura} // [] }) {
    my $ate = _ate_mes($c) or next;
    $linha->('Repasses federais', $c->{ano}, 'ano ainda aberto na base', 'meses com repasse', $ate, $rf->{nome}, $rf->{data_carga} // '');
  }
  $linha->('Repasses federais', $_->{ano}, $_->{rotulo} . (defined $_->{acao} ? " (ação $_->{acao})" : ''), 'valor transferido (R$)', $br->($_->{valor}), $rf->{nome}, $rf->{data_carga} // '')
    for @{ $d->{repasses}{linhas} };
  my $pf = $d->{pdde}{fonte};
  # #1075 (PU-01): o PDDE vem dos mesmos arquivos mensais da CGU; o ano aberto
  # dos repasses é o ano aberto do PDDE (o último mês pago não serve: o PDDE
  # não sai todo mês)
  my %ate_pdde = map { my $t = _ate_mes($_); $t ? ($_->{ano} => $t) : () } @{ $d->{repasses}{cobertura} // [] };
  for my $a (@{ $d->{pdde}{anos} }) {
    $linha->('PDDE', $a->{ano}, 'ano ainda aberto na base', 'meses na base', $ate_pdde{ $a->{ano} }, $pf->{nome}, $pf->{data_carga} // '')
      if $ate_pdde{ $a->{ano} };
    $linha->('PDDE', $a->{ano}, 'todas as UEx do município', 'valor (R$)', $br->($a->{total_uex}), $pf->{nome}, $pf->{data_carga} // '');
    $linha->('PDDE', $a->{ano}, 'todas as UEx do município', 'UEx que receberam', $a->{n_uex}, $pf->{nome}, $pf->{data_carga} // '');
    for my $r (@{ $a->{redes} }) {
      $linha->('PDDE', $a->{ano}, "escolas da rede $r->{rede}", 'valor (R$)', $br->($r->{valor}), $pf->{nome}, $pf->{data_carga} // '');
      $linha->('PDDE', $a->{ano}, "escolas da rede $r->{rede}", 'escolas', $r->{n_escolas}, $pf->{nome}, $pf->{data_carga} // '');
    }
    $linha->('PDDE', $a->{ano}, 'UEx sem escola ligada', 'valor (R$)', $br->($a->{sem_escola_ligada}), $pf->{nome}, $pf->{data_carga} // '');
  }
  if (my $f = $d->{pdde}{fnde}) {   # #779
    my $ex = join(', ', @{ $f->{exercicios} });
    $linha->('PDDE no FNDE', $ex, 'escolas municipais', 'escolas com dado do PDDE Info', $f->{com_dado}, $f->{fonte}{nome}, $f->{fonte}{data_carga} // '');
    $linha->('PDDE no FNDE', $ex, 'escolas municipais', 'com pendência da própria escola (UEx)', $f->{com_pendencia_uex}, $f->{fonte}{nome}, $f->{fonte}{data_carga} // '');
    $linha->('PDDE no FNDE', $ex, 'escolas municipais', 'com pendência da prefeitura (EEx/EM)', $f->{com_pendencia_eex}, $f->{fonte}{nome}, $f->{fonte}{data_carga} // '');
    if (my $r = $f->{retido}) {   # #788
      my $rex = join(', ', @{ $r->{exercicios} });
      for my $l (grep { $_->{escolas} } @{ $r->{linhas} }) {
        $linha->('PDDE no FNDE', $rex, "escolas municipais com $l->{rotulo}", $_->[1], $_->[0] eq 'escolas' ? $l->{escolas} : $br->($l->{ $_->[0] }),
          $f->{fonte}{nome} . " ($r->{metodo})", $f->{fonte}{data_carga} // '')
          for [escolas => 'escolas'], [devido => 'devido (R$)'], [pago => 'pago (R$)'], [sem_pagar => 'sem pagar (R$)'];
      }
    }
  }
  if (my $x = $d->{execucao}{execucao}) {
    my %ind = (dotacao_atualizada => 'dotação atualizada (R$)', empenhado => 'empenhado (R$)', liquidado => 'liquidado (R$)', pago => 'pago (R$)');
    my $per = $x->{fechado} ? $x->{exercicio} : "$x->{exercicio} (até o $x->{bimestre}º bimestre)";
    for my $l (grep { $_ } $x->{total}, @{ $x->{subfuncoes} }) {
      $linha->('Execução orçamentária da educação', $per, ($l->{subfuncao} ? $l->{nome} : 'Educação (total)'), $ind{$_},
        $br->($l->{$_}), $d->{execucao}{fonte}{nome}, $x->{dt_snapshot} // '') for qw(dotacao_atualizada empenhado liquidado pago);
    }
  }
  if (my $mm = $d->{minimos}{minimos}) {
    my $per = $mm->{fechado} ? $mm->{exercicio} : "$mm->{exercicio} (até o $mm->{bimestre}º bimestre)";
    for my $i (@{ $mm->{indicadores} }) {
      $linha->('Mínimos legais', $per, $i->{nome}, "% aplicado (mínimo legal $i->{minimo_legal}%)",
        (defined $i->{pct_aplicado} ? $br->($i->{pct_aplicado}) : 'não declarado'), $mm->{fonte}{nome}, $mm->{dt_snapshot} // '');
    }
    # #907 (FU-03): o Fundeb do exercício, como na tela; sem o total, sem a linha
    if (my $fb = $mm->{fundeb}) {
      my $calc = ${ $fb->{calculada} };
      $linha->('Mínimos legais', $fb->{exercicio},
        ($calc ? 'Base dos 70% do Fundeb declarada no RREO (não é o Fundeb inteiro quando há complementação)' : 'Fundeb do exercício (receita realizada, DCA)'),
        'valor (R$)', $br->($fb->{receita}), "$fb->{fonte} Método $fb->{metodo}.", ($calc ? $mm->{dt_snapshot} // '' : ''));
      $linha->('Mínimos legais', $fb->{exercicio}, 'Complementação da União ao Fundeb (parte do Fundeb)', 'valor (R$)', $br->($fb->{complementacao}),
        ($fb->{fonte_complementacao} eq 'DCA' ? 'SICONFI (Tesouro Nacional), DCA, Anexo I-C' : $rf->{nome}), ($fb->{fonte_complementacao} eq 'DCA' ? '' : $rf->{data_carga} // ''))
        if defined $fb->{complementacao};
      $linha->('Mínimos legais', $fb->{exercicio}, 'Precisão da base declarada', 'texto', $fb->{precisao}{texto}, "EduMaps, método $fb->{metodo}", '')
        if $calc && $fb->{precisao};
    }
  }
  else {
    $linha->('Mínimos legais', '', '', 'situação', 'não carregado', 'SICONFI: RREO Anexo 14', '');
  }
  if (my $f = $d->{folha}) {
    $linha->('Folha da rede municipal', $f->{ano}, 'total do ano', 'valor (R$)', $br->($f->{total}), $f->{fonte}{nome}, $f->{data_carga} // '');
    $linha->('Folha da rede municipal', $f->{ano}, 'paga com o Fundeb 70%', 'valor (R$)', $br->($f->{fundeb_70}), $f->{fonte}{nome}, $f->{data_carga} // '');
  }
  return $out;
}

1;
