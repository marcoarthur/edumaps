package EduMaps::Model::Assessor::Perfil;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::PddeEscola;
use EduMaps::Model::PddePrestacao;
use EduMaps::Model::Diretrizes::Consulta;

# #855 (épico #854): o perfil da escola numa leitura só, para o assessor do
# gestor. Junta o que já existe (AS-12: reaproveita, não recalcula) e diz,
# em cada bloco, de onde veio o dado (a fonte, o ano e a data da carga).
# Não tem tela própria: é a base dos apontes e, depois, do Assistente.
# Só dado da escola e público; nada pessoal.

sub _existe ($dbh, $tabela) { scalar $dbh->selectrow_array('SELECT to_regclass(?) IS NOT NULL', undef, $tabela) }

sub _hoje ($o) {
  return $o->{hoje} if $o->{hoje};
  my @t = localtime;
  return sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3];
}

# $o: hoje (AAAA-MM-DD, para os testes) e saldo_parado_dias (o do Painel).
sub ler ($class, $dbh, $inep, %o) {
  $inep = 0 + $inep;
  my $hoje = _hoje(\%o);
  my $dias = $o{saldo_parado_dias} // $EduMaps::Model::PddeEscola::SALDO_PARADO_DIAS;
  my $esc = $dbh->selectrow_hashref(<<~'SQL', undef, $inep) or return undef;
    SELECT co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, nu_ano_censo
      FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  return {
    hoje       => $hoje,
    escola     => {
      cod_inep => $inep, nome => $esc->{no_entidade}, municipio => $esc->{no_municipio}, uf => $esc->{sg_uf},
      tp_dependencia => 0 + $esc->{tp_dependencia}, co_municipio => 0 + $esc->{co_municipio},
      procedencia => { fonte => 'Censo Escolar (INEP)', ano => 0 + $esc->{nu_ano_censo} },
    },
    ivet       => $class->_ivet($dbh, $inep),
    inse       => $class->_inse($dbh, $inep),
    ideb       => $class->_ideb($dbh, $inep),
    matriculas => $class->_matriculas($dbh, $inep),
    pdde       => $class->_pdde($dbh, $inep, $dias, $hoje),
    manutencao => $class->_manutencao($dbh, $inep),
    prestacao  => $class->_prestacao($dbh, $inep, $esc, $hoje),
    natureza   => $class->_natureza($dbh, $inep, $hoje),
    elegibilidade => $class->_elegibilidade($dbh, $inep),
    adesoes    => $class->_adesoes($dbh, $inep, $hoje),
    proec      => $class->_proec($dbh, $inep, $hoje),
    associacoes => $class->_associacoes($dbh, $inep),
  };
}

# #932, #939, #936: as associações de cultura, esporte e educação em volta da
# escola (CNPJ da Receita localizado pelo CNEFE), pela distância, sem nota.
# undef sem a carga. Senão:
#   { escola_sem_ponto, perto (até 30, a até 3 km), total (a até 3 km),
#     longe (até 5, de 3 a 20 km, só com menos de três perto),
#     municipio_total, municipio (até 30 pelo nome, só sem o ponto), edicao }
# A lista dos 3 km nunca é completada com quem está longe: "longe" vem à parte.
# A caixa (&&) usa o índice espacial; 0,04° e 0,25° cobrem 3 e 20 km em
# qualquer latitude do Brasil (#939: 688 ms → 9 ms).
our $ASSOCIACOES_RAIO_M   = 3000;
our $ASSOCIACOES_LONGE_M  = 20000;
our $ASSOCIACOES_MAX      = 30;   # a busca pelo nome percorre estas; o cartão mostra 10
our $ASSOCIACOES_MIN      = 3;    # os três orçamentos (Res. 15/2021, Art. 23)
my %ROT_AREA = (cultura => 'cultura e arte', esporte => 'esporte', educacao => 'educação');
sub _assoc_linha ($r) {
  +{ %$r, area => join(', ', map { $ROT_AREA{$_} // $_ } @{ $r->{areas} }),
     aproximada => ($r->{localizacao} // '') eq 'cep' ? 1 : 0 };
}
sub _associacoes ($class, $dbh, $inep) {
  return undef unless _existe($dbh, 'clean.associacoes')
    && $dbh->selectrow_array('SELECT EXISTS (SELECT 1 FROM clean.associacoes)');
  my $COLS = q{a.cnpj, coalesce(a.nome_fantasia, a.razao_social) AS nome, a.razao_social, a.areas, a.localizacao,
               to_char(a.data_inicio, 'YYYY') AS desde, a.edicao};
  my ($mun) = $dbh->selectrow_array(
    'SELECT co_municipio::text FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $inep);
  my ($edicao) = $dbh->selectrow_array('SELECT max(edicao) FROM clean.associacoes');
  my $mun_total = defined $mun ? 0 + $dbh->selectrow_array('SELECT count(*) FROM clean.associacoes WHERE codigo_ibge = ?', undef, $mun) : 0;
  my $tem_ponto = $dbh->selectrow_array('SELECT 1 FROM clean.escolas WHERE codigo_inep = ? AND geometry IS NOT NULL', undef, $inep);
  my %r = (escola_sem_ponto => $tem_ponto ? 0 : 1, municipio_total => $mun_total, edicao => $edicao,
           perto => [], total => 0, longe => [], municipio => []);
  unless ($tem_ponto) {
    $r{municipio} = [ map { _assoc_linha($_) } @{ $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $mun, $ASSOCIACOES_MAX) } ] if defined $mun;
      SELECT $COLS FROM clean.associacoes a WHERE a.codigo_ibge = ? ORDER BY 2, a.cnpj LIMIT ?
      SQL
    return \%r;
  }
  my $ESC = 'WITH e AS (SELECT geometry AS p, geometry::geography AS g FROM clean.escolas WHERE codigo_inep = ? AND geometry IS NOT NULL LIMIT 1)';
  $r{perto} = [ map { _assoc_linha($_) } @{ $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $inep, $ASSOCIACOES_RAIO_M, $ASSOCIACOES_MAX) } ];
    $ESC
    SELECT $COLS, round(ST_Distance(a.geom::geography, e.g))::int AS distancia_m
      FROM clean.associacoes a, e
     WHERE a.geom && ST_Expand(e.p, 0.04) AND ST_DWithin(a.geom::geography, e.g, ?)
     ORDER BY distancia_m, a.cnpj LIMIT ?
    SQL
  $r{total} = 0 + $dbh->selectrow_array(<<~"SQL", undef, $inep, $ASSOCIACOES_RAIO_M);
    $ESC
    SELECT count(*) FROM clean.associacoes a, e WHERE a.geom && ST_Expand(e.p, 0.04) AND ST_DWithin(a.geom::geography, e.g, ?)
    SQL
  if ($r{total} < $ASSOCIACOES_MIN) {
    $r{longe} = [ map { _assoc_linha($_) } @{ $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $inep, $ASSOCIACOES_LONGE_M, $ASSOCIACOES_RAIO_M) } ];
      $ESC
      SELECT $COLS, round(ST_Distance(a.geom::geography, e.g))::int AS distancia_m
        FROM clean.associacoes a, e
       WHERE a.geom && ST_Expand(e.p, 0.25) AND ST_DWithin(a.geom::geography, e.g, ?)
         AND NOT ST_DWithin(a.geom::geography, e.g, ?)
       ORDER BY distancia_m, a.cnpj LIMIT 5
      SQL
  }
  return \%r;
}

# #933: o PDDE Escola e Comunidade (o Projeto de Formação) pago no exercício
# corrente ou no passado, e os equipamentos de cultura e lazer do entorno já
# levantados pelo OSM (as saídas de custo zero: a visita guiada). A destinação
# traz o ano do ciclo no nome; o que conta aqui é o ano do pagamento.
our @EQUIPAMENTOS_VISITA = qw(amenity=library amenity=theatre amenity=arts_centre amenity=community_centre
                              amenity=cinema tourism=museum tourism=gallery leisure=park);
sub _proec ($class, $dbh, $inep, $hoje) {
  my $ex = 0 + substr($hoje, 0, 4);
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $inep, $ex - 1) or return undef;
    SELECT ano, sum(pago_total)::float8 AS valor, max(data_pagamento)::text AS ultimo_pagamento,
           string_agg(DISTINCT destinacao, '; ') AS destinacao,
           to_char(max(carregado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS carga
      FROM clean.pdde_fnde_repasse
     WHERE codigo_inep = ? AND destinacao ~* 'Escola e Comunidade' AND ano >= ?
     GROUP BY ano HAVING sum(pago_total) > 0 ORDER BY ano DESC LIMIT 1
    SQL
  # Num ano podem vir dois ciclos (o atrasado e o do ano): cada um é um projeto
  my $ciclos = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, $r->{ano});
    SELECT coalesce(substring(destinacao FROM '(\d{4})\s*$'), '') AS ciclo, sum(pago_total)::float8 AS valor
      FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ? AND destinacao ~* 'Escola e Comunidade'
     GROUP BY 1 HAVING sum(pago_total) > 0 ORDER BY 1
    SQL
  my $eq = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, \@EQUIPAMENTOS_VISITA);
    SELECT DISTINCT ON (f.osm_type, f.osm_id) f.category AS categoria, f.properties->>'name' AS nome,
           round(s.distance_m)::int AS distancia_m
      FROM clean.school_osm_feature s JOIN clean.osm_feature f USING (osm_type, osm_id)
     WHERE s.co_entidade = ? AND f.category = ANY(?) AND f.properties->>'name' IS NOT NULL
     ORDER BY f.osm_type, f.osm_id, s.nu_ano_censo DESC
    SQL
  my @eq = (sort { $a->{distancia_m} <=> $b->{distancia_m} } @$eq)[0 .. ($#$eq < 4 ? $#$eq : 4)];
  return {
    ano => 0 + $r->{ano}, valor => 0 + sprintf('%.2f', $r->{valor}), ultimo_pagamento => $r->{ultimo_pagamento},
    destinacao => $r->{destinacao},
    ciclos => [ map { +{ ciclo => $_->{ciclo} eq '' ? undef : 0 + $_->{ciclo}, valor => 0 + sprintf('%.2f', $_->{valor}) } } @$ciclos ],
    equipamentos => [ grep { defined } @eq ],
    procedencia => { fonte => 'PDDE Info (FNDE)', ano => 0 + $r->{ano}, carga => $r->{carga} },
  };
}

sub _ivet ($class, $dbh, $inep) {
  return undef unless _existe($dbh, 'analytics.ivet_escola');
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $inep) or return undef;
    SELECT ivet::float8 AS valor, nu_ano_censo, dt_snapshot::text AS dt_snapshot
      FROM analytics.ivet_escola WHERE co_entidade = ? ORDER BY dt_snapshot DESC LIMIT 1
    SQL
  return { valor => $r->{valor}, procedencia => { fonte => 'IVET do EduMaps', ano => $r->{nu_ano_censo}, carga => $r->{dt_snapshot} } };
}

sub _inse ($class, $dbh, $inep) {
  return undef unless _existe($dbh, 'clean.inse');
  my $r = $dbh->selectrow_hashref(<<~'SQL', undef, $inep) or return undef;
    SELECT nu_ano_saeb, media_inse::float8 AS media, inse_classificacao FROM clean.inse
     WHERE id_escola = ? ORDER BY nu_ano_saeb DESC LIMIT 1
    SQL
  return { media => $r->{media}, classificacao => $r->{inse_classificacao},
           procedencia => { fonte => 'INSE (INEP)', ano => 0 + $r->{nu_ano_saeb} } };
}

sub _ideb ($class, $dbh, $inep) {
  return [] unless _existe($dbh, 'clean.ideb_notas_escolas');
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep);
    SELECT DISTINCT ON (etapa) etapa, ano, ideb_observado::float8 AS observado, ideb_projecao::float8 AS projecao
      FROM clean.ideb_notas_escolas WHERE id_escola = ? AND ideb_observado IS NOT NULL
     ORDER BY etapa, ano DESC
    SQL
  return [ map { { %$_, ano => 0 + $_->{ano}, procedencia => { fonte => 'IDEB (INEP)', ano => 0 + $_->{ano} } } } @$rows ];
}

sub _matriculas ($class, $dbh, $inep) {
  my $m = EduMaps::Model::PddeEscola->_matriculas($dbh, [$inep])->{$inep} or return undef;
  return { total => 0 + $m->{matriculas}, procedencia => { fonte => 'Censo Escolar (INEP)', ano => 0 + $m->{ano_censo} } };
}

# O PDDE: o último ano com repasse, as destinações com o custeio e o capital
# pagos, se a escola acompanha o PDDE no plano, o saldo parado e a pendência.
sub _pdde ($class, $dbh, $inep, $dias, $hoje) {
  my $P = 'EduMaps::Model::PddeEscola';
  my ($ano, $carga) = $dbh->selectrow_array(<<~'SQL', undef, $inep);
    SELECT max(ano), to_char(max(carregado_em) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD')
      FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?
    SQL
  my $dest = defined $ano ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, $ano) : [];
    SELECT destinacao, coalesce(sum(pago_custeio), 0)::float8 AS custeio, coalesce(sum(pago_capital), 0)::float8 AS capital,
           coalesce(sum(pago_total), 0)::float8 AS total, max(data_pagamento)::text AS ultimo_pagamento
      FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ?
     GROUP BY destinacao ORDER BY destinacao
    SQL
  my %s = (custeio => 0, capital => 0, total => 0);
  for my $d (@$dest) { $s{$_} += $d->{$_} for keys %s }
  my ($ult) = sort { $b cmp $a } grep { defined } map { $_->{ultimo_pagamento} } @$dest;
  my $pend = EduMaps::Model::PddePrestacao->_pendencias($dbh, [$inep])->{$inep};
  return {
    ano              => defined $ano ? 0 + $ano : undef,
    destinacoes      => $dest,
    recebido         => { map { ($_ => 0 + sprintf('%.2f', $s{$_})) } keys %s },
    ultimo_pagamento => $ult,
    acompanha        => $P->acompanham_pdde($dbh, [$inep])->{$inep} ? 1 : 0,
    saldo_parado     => $P->saldo_parado($dbh, [$inep], $dias, $hoje)->{$inep},
    saldo_parado_dias => 0 + $dias,
    pendencia        => $pend && $pend->{alguma} ? { uex => $pend->{uex} ? 1 : 0, eex => $pend->{eex} ? 1 : 0, exercicio => $pend->{exercicio} } : undef,
    procedencia      => { fonte => 'PDDE Info (FNDE)', ano => defined $ano ? 0 + $ano : undef, carga => $carga },
  };
}

sub _manutencao ($class, $dbh, $inep) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep);
    SELECT id, chave, descricao, origem, fonte_recurso, natureza FROM clean.manutencao_necessidades
     WHERE cod_inep = ? AND categoria = 'essencial' AND situacao = 'aberta' ORDER BY id
    SQL
  $_->{id} += 0 for @$rows;
  # #870: a educação especial — as necessidades do Censo abertas (o material
  # e a sala de AEE) e a matrícula da educação especial nos dois últimos Censos
  require EduMaps::Model::Manutencao;
  my $inc = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, \@EduMaps::Model::Manutencao::INCLUSAO);
    SELECT id, chave, descricao, categoria FROM clean.manutencao_necessidades
     WHERE cod_inep = ? AND origem = 'censo' AND situacao = 'aberta' AND chave = ANY(?) ORDER BY categoria, id
    SQL
  $_->{id} += 0 for @$inc;
  my $esp = @$inc ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep) : [];
    SELECT nu_ano_censo AS ano, qt_mat_esp AS matriculas FROM clean.censo_matriculas
     WHERE co_entidade = ? AND qt_mat_esp IS NOT NULL ORDER BY nu_ano_censo DESC LIMIT 2
    SQL
  $_->{ano} += 0, $_->{matriculas} += 0 for @$esp;
  my %chaves = map { ($_ => 1) } @EduMaps::Model::Manutencao::INCLUSAO;
  return { essenciais_abertas => [ grep { !($_->{origem} eq 'censo' && $chaves{ $_->{chave} // '' }) } @$rows ],
           inclusao => { necessidades => $inc, matricula_especial => $esp },
           procedencia => { fonte => 'Plano de manutenção da escola (Censo, inventário e gestor)' } };
}

# A prestação de contas do exercício passado e do corrente: o prazo (o da
# rede; sem ele, o fim do exercício, AS-05) e as ações PDDE do exercício sem
# consulta às normas ou com a vedação sem decisão (a última consulta).
sub _prestacao ($class, $dbh, $inep, $esc, $hoje) {
  my $E = 0 + substr($hoje, 0, 4);
  my @out;
  for my $ex ($E - 1, $E) {
    my $acoes = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $inep, "$ex", "$ex");
      SELECT a.id, a.descricao FROM clean.planos_gestao p
        JOIN clean.planos_objetivos o ON o.plano_id = p.id
        JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
       WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
         AND (to_char(a.prazo, 'YYYY') = ? OR to_char(a.executado_em, 'YYYY') = ?)
       ORDER BY a.id
      SQL
    my $n = EduMaps::Model::Diretrizes::Consulta->relatorio($dbh, $acoes);
    my $sem = grep { $_->{situacao} eq 'nao_consultada' } @$n;
    my $ved = grep { $_->{situacao} eq 'consultada' && ($_->{estado} // '') eq 'ha_vedacao' && !$_->{decisao} } @$n;
    my $pz = EduMaps::Model::PddePrestacao->prazos($dbh, $esc->{tp_dependencia}, $esc->{co_municipio}, $ex);
    my ($prazo, $fonte) = $pz && $pz->{prazo_prestacao} ? ($pz->{prazo_prestacao}, 'rede') : ("$ex-12-31", 'fim_do_exercicio');
    my ($dias) = $dbh->selectrow_array('SELECT (?::date - ?::date)', undef, $prazo, $hoje);
    push @out, { exercicio => $ex, acoes => scalar(@$acoes), sem_consulta => 0 + $sem, vedacao_sem_decisao => 0 + $ved,
                 prazo => $prazo, prazo_fonte => $fonte, dias => 0 + $dias };
  }
  return \@out;
}


# #867: o custeio e o capital do plano contra o recebido, no exercício
# passado e no corrente. As ações PDDE (o recorte da prestação de contas:
# não canceladas, prazo ou execução no ano) contam pelo executado e, sem ele,
# pelo previsto; as sem natureza e as sem valor contam à parte. O recebido é
# o do PDDE Info no ano: o saldo reprogramado de anos anteriores não entra.
sub _natureza ($class, $dbh, $inep, $hoje) {
  my $E = 0 + substr($hoje, 0, 4);
  my @out;
  for my $ex ($E - 1, $E) {
    my ($rc, $rk) = $dbh->selectrow_array(<<~'SQL', undef, $inep, $ex);
      SELECT coalesce(sum(pago_custeio), 0)::float8, coalesce(sum(pago_capital), 0)::float8
        FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND ano = ?
      SQL
    my $a = $dbh->selectrow_hashref(<<~'SQL', undef, $inep, "$ex", "$ex");
      SELECT coalesce(sum(v) FILTER (WHERE natureza = 'custeio'), 0)::float8 AS custeio,
             coalesce(sum(v) FILTER (WHERE natureza = 'capital'), 0)::float8 AS capital,
             count(*) FILTER (WHERE natureza IS NULL)::int AS sem_natureza,
             count(*) FILTER (WHERE natureza IS NOT NULL AND v IS NULL)::int AS sem_valor,
             count(*)::int AS acoes
        FROM (SELECT a.natureza, coalesce(a.custo_executado, a.custo_previsto) AS v
                FROM clean.planos_gestao p
                JOIN clean.planos_objetivos o ON o.plano_id = p.id
                JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
               WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
                 AND (to_char(a.prazo, 'YYYY') = ? OR to_char(a.executado_em, 'YYYY') = ?)) x
      SQL
    push @out, {
      exercicio => $ex,
      recebido  => { custeio => 0 + sprintf('%.2f', $rc), capital => 0 + sprintf('%.2f', $rk) },
      planejado => { custeio => 0 + sprintf('%.2f', $a->{custeio}), capital => 0 + sprintf('%.2f', $a->{capital}) },
      acoes => $a->{acoes}, sem_natureza => $a->{sem_natureza}, sem_valor => $a->{sem_valor},
    };
  }
  return \@out;
}


# #869: as janelas de adesão abertas hoje (as nacionais, do admin, e as da
# rede da escola). Sem a tabela (base antiga): nenhuma.
sub _adesoes ($class, $dbh, $inep, $hoje) {
  return [] unless _existe($dbh, 'clean.adesao_janelas');
  require EduMaps::Model::AdesaoJanelas;
  return EduMaps::Model::AdesaoJanelas->abertas($dbh, $inep, $hoje);
}

# #866: a que programa do PDDE a escola pode aderir (os critérios curados de
# backend/share/elegibilidade.yml, conferidos pelo Censo, o PDDE Info e o
# INSE). Sem o arquivo ou sem a escola no Censo: undef (o aponte não dispara).
sub _elegibilidade ($class, $dbh, $inep) {
  require EduMaps::Model::Elegibilidade;
  my $r = eval { EduMaps::Model::Elegibilidade->para_escola($dbh, $inep) };
  return $r;
}

1;
