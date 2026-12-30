package EduMaps::Model::Manutencao;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::PddeEscola;
use Mojo::JSON ();
use EduMaps::Model::Diretrizes::Consulta ();
use List::Util qw(sum0 any);

# #718 (épico #712): o plano de manutenção da escola.
#
# As necessidades vêm de três origens:
#   * o Censo, pela lista CURADA abaixo (manutencao-v2): não é "tudo o que
#     está ausente" — elevador, auditório e laboratórios dependem do prédio e
#     da etapa; esgoto vale rede OU fossa séptica; item sem dado no Censo
#     nunca vira necessidade (ausência de dado não é falta);
#   * o inventário: bem com conservação ruim ou inservível;
#   * o gestor, que pode informar a sua.
# O custo é sempre do gestor (nulo = sem custo informado, nunca R$ 0). Uma
# necessidade vira ação do plano de gestão (no objetivo "Manutenção e
# infraestrutura") e acompanha a situação dela.

our $VERSAO = 'manutencao-v3';
our @HISTORICO = (
  { versao => 'manutencao-v3', data => '2026-12-30', mudou => 'O bem do inventário importado do Censo herda a categoria que a lista do Censo dá ao item (o pátio e a área verde são desejáveis); o bem cadastrado pelo gestor segue essencial (#1156, rodada DO).' },
  { versao => 'manutencao-v2', data => '2026-12-11', mudou => 'A educação especial (#870): o material pedagógico de educação especial (essencial) e a sala de atendimento educacional especializado (desejável), só para a escola com matrícula da educação especial no mesmo ano do Censo.' },
  { versao => 'manutencao-v1', data => '2026-12-03', mudou => 'A lista curada de necessidades do Censo (8 essenciais e 6 desejáveis: água, energia, esgotamento, lixo, banheiro, cozinha, banheiro acessível, rampas; corrimão, sinalização, biblioteca ou sala de leitura, quadra, pátio, área verde) e o bem do inventário com conservação ruim ou inservível (#718).' },
);

our $OBJETIVO = 'Manutenção e infraestrutura';

# falta: sub(linha do Censo) -> 1 (falta), 0 (não falta) ou undef (sem dado).
sub _zero (@v) { return undef unless any { defined } @v; return (grep { defined && $_ } @v) ? 0 : 1 }
sub _inclusao ($c, $col) {
  return undef unless ($c->{qt_mat_esp} // 0) > 0;
  return _zero($c->{$col});
}
# as chaves da educação especial (o aponte próprio do assessor, #870)
our @INCLUSAO = qw(material_educacao_especial sala_aee);
our @NECESSIDADES = (
  { chave => 'agua_potavel',   descricao => 'Água potável',                    categoria => 'essencial', cols => [qw(in_agua_potavel)] },
  { chave => 'energia',        descricao => 'Energia elétrica',                categoria => 'essencial',
    cols => [qw(in_energia_rede_publica in_energia_gerador_fossil in_energia_renovavel in_energia_inexistente)],
    falta => sub ($c) {
      return 1 if $c->{in_energia_inexistente};
      return _zero(@{$c}{qw(in_energia_rede_publica in_energia_gerador_fossil in_energia_renovavel)});
    } },
  { chave => 'esgotamento',    descricao => 'Esgotamento sanitário (rede ou fossa séptica)', categoria => 'essencial',
    cols => [qw(in_esgoto_rede_publica in_esgoto_fossa_septica in_esgoto_inexistente)],
    falta => sub ($c) {
      return 1 if $c->{in_esgoto_inexistente};
      return _zero(@{$c}{qw(in_esgoto_rede_publica in_esgoto_fossa_septica)});
    } },
  { chave => 'coleta_lixo',    descricao => 'Coleta de lixo',                  categoria => 'essencial', cols => [qw(in_lixo_servico_coleta)] },
  { chave => 'banheiro',       descricao => 'Banheiro',                        categoria => 'essencial', cols => [qw(in_banheiro)] },
  { chave => 'cozinha',        descricao => 'Cozinha',                         categoria => 'essencial', cols => [qw(in_cozinha)] },
  { chave => 'banheiro_pne',   descricao => 'Banheiro acessível',              categoria => 'essencial', cols => [qw(in_banheiro_pne)] },
  { chave => 'rampas',         descricao => 'Rampas de acessibilidade',        categoria => 'essencial', cols => [qw(in_acessibilidade_rampas)] },
  { chave => 'corrimao',       descricao => 'Corrimão',                        categoria => 'desejavel', cols => [qw(in_acessibilidade_corrimao)] },
  { chave => 'sinalizacao',    descricao => 'Sinalização de acessibilidade (sonora, tátil ou visual)', categoria => 'desejavel',
    cols => [qw(in_acessibilidade_sinal_sonoro in_acessibilidade_sinal_tatil in_acessibilidade_sinal_visual in_acessibilidade_sinalizacao)] },
  { chave => 'biblioteca',     descricao => 'Biblioteca ou sala de leitura',   categoria => 'desejavel', cols => [qw(in_biblioteca in_biblioteca_sala_leitura)] },
  { chave => 'quadra',         descricao => 'Quadra de esportes',              categoria => 'desejavel', cols => [qw(in_quadra_esportes in_quadra_esportes_coberta in_quadra_esportes_descoberta)] },
  { chave => 'patio',          descricao => 'Pátio (coberto ou descoberto)',   categoria => 'desejavel', cols => [qw(in_patio_coberto in_patio_descoberto)] },
  { chave => 'area_verde',     descricao => 'Área verde',                      categoria => 'desejavel', cols => [qw(in_area_verde)] },
  # #870 (v2): só para quem tem matrícula da educação especial (qt_mat_esp,
  # do mesmo ano do Censo); sem ela, nada (não é falta)
  { chave => 'material_educacao_especial', descricao => 'Material pedagógico de educação especial', categoria => 'essencial',
    cols => [qw(in_material_ped_edu_esp)], falta => sub ($c) { _inclusao($c, 'in_material_ped_edu_esp') } },
  { chave => 'sala_aee', descricao => 'Sala de atendimento educacional especializado', categoria => 'desejavel',
    cols => [qw(in_sala_atendimento_especial)], falta => sub ($c) { _inclusao($c, 'in_sala_atendimento_especial') } },
);

my %CONSERVACAO_RUIM = (ruim => 'ruim', inservivel => 'inservível');

# #1156 (rodada DO, v3): a categoria da necessidade de um bem do inventário. O
# bem importado do Censo (censo_ref) herda a categoria da lista curada pela
# coluna do Censo; fora da lista ou cadastrado pelo gestor, essencial.
sub categoria_do_item ($class, $censo_ref) {
  return 'essencial' unless defined $censo_ref;
  # a coluna do Censo do item importado: in_<chave>, menos as chaves abaixo
  # (o inventário, EduMaps::Roles::Business::Gestor::Inventario, não é
  # carregado aqui: o role só existe composto no modelo Gestor)
  state %col_fora_da_regra = (sala_leitura => 'in_biblioteca_sala_leitura', quadra_coberta => 'in_quadra_esportes_coberta');
  state %cat_da_col = map { my $n = $_; map { ($_ => $n->{categoria}) } @{ $n->{cols} } } @NECESSIDADES;
  return $cat_da_col{ $col_fora_da_regra{$censo_ref} // "in_$censo_ref" } // 'essencial';
}

# As necessidades do Censo para uma linha (função pura, testável).
sub do_censo ($class, $c) {
  my @out;
  for my $n (@NECESSIDADES) {
    my $f = $n->{falta} ? $n->{falta}->($c) : _zero(@{$c}{ @{ $n->{cols} } });
    push @out, { chave => $n->{chave}, descricao => $n->{descricao}, categoria => $n->{categoria}, falta => $f };
  }
  return \@out;
}

sub _censo ($class, $dbh, $inep) {
  my %cols = map { $_ => 1 } map { @{ $_->{cols} } } @NECESSIDADES;
  return $dbh->selectrow_hashref(<<~"SQL", undef, 0 + $inep);
    SELECT e.nu_ano_censo, e.tp_dependencia, e.co_municipio, m.qt_mat_esp, ${\ join ', ', map { "e.$_" } sort keys %cols}
      FROM clean.censo_escolas e
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = e.nu_ano_censo
     WHERE e.co_entidade = ? ORDER BY e.nu_ano_censo DESC LIMIT 1
    SQL
}

# Cria as necessidades novas do Censo e do inventário e atualiza a situação
# das existentes, sem tocar no que o gestor decidiu (custo, fonte, descarte).
sub sincronizar ($class, $dbh, $inep) {
  my $c = $class->_censo($dbh, $inep) // return { censo => undef };
  my $ins = $dbh->prepare(<<~'SQL');
    INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria, versao)
    VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT (cod_inep, origem, chave) DO NOTHING
    SQL
  $dbh->begin_work;
  eval {
    for my $n (@{ $class->do_censo($c) }) {
      next unless defined $n->{falta};    # sem dado: nada
      if ($n->{falta}) {
        $ins->execute(0 + $inep, 'censo', $n->{chave}, $n->{descricao}, $n->{categoria}, $VERSAO);
        # voltou a faltar depois de resolvida pelo Censo: reabre
        $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'aberta', resolvida_por = NULL, atualizado_em = now()
                    WHERE cod_inep = ? AND origem = 'censo' AND chave = ? AND situacao = 'resolvida' AND resolvida_por = 'censo'},
          undef, 0 + $inep, $n->{chave});
      }
      else {
        $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'resolvida', resolvida_por = 'censo', atualizado_em = now()
                    WHERE cod_inep = ? AND origem = 'censo' AND chave = ? AND situacao IN ('aberta', 'no_plano')},
          undef, 0 + $inep, $n->{chave});
      }
    }
    # o inventário: conservação ruim ou inservível
    my $itens = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
      SELECT id, nome, conservacao, censo_ref FROM clean.inventario_itens WHERE cod_inep = ?
      SQL
    for my $it (@$itens) {
      if (my $rot = $CONSERVACAO_RUIM{ $it->{conservacao} // '' }) {
        my $cat = $class->categoria_do_item($it->{censo_ref});
        $ins->execute(0 + $inep, 'inventario', "item:$it->{id}", "Reparar ou substituir: $it->{nome} ($rot)", $cat, $VERSAO);
        # v3: a necessidade aberta antes da v3 passa à categoria do item
        $dbh->do(q{UPDATE clean.manutencao_necessidades SET categoria = ?, atualizado_em = now()
                    WHERE cod_inep = ? AND origem = 'inventario' AND chave = ? AND categoria <> ?},
          undef, $cat, 0 + $inep, "item:$it->{id}", $cat);
        $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'aberta', resolvida_por = NULL, atualizado_em = now()
                    WHERE cod_inep = ? AND origem = 'inventario' AND chave = ? AND situacao = 'resolvida' AND resolvida_por = 'inventario'},
          undef, 0 + $inep, "item:$it->{id}");
      }
      elsif (defined $it->{conservacao}) {
        $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'resolvida', resolvida_por = 'inventario', atualizado_em = now()
                    WHERE cod_inep = ? AND origem = 'inventario' AND chave = ? AND situacao IN ('aberta', 'no_plano')},
          undef, 0 + $inep, "item:$it->{id}");
      }
    }
    # a ação ligada concluída resolve a necessidade; cancelada (ou apagada) devolve à lista
    $dbh->do(<<~'SQL', undef, 0 + $inep);
      UPDATE clean.manutencao_necessidades n SET situacao = 'resolvida', resolvida_por = 'acao', atualizado_em = now()
        FROM clean.planos_acoes a
       WHERE n.acao_id = a.id AND n.cod_inep = ? AND n.situacao = 'no_plano' AND a.situacao = 'concluida'
      SQL
    $dbh->do(<<~'SQL', undef, 0 + $inep);
      UPDATE clean.manutencao_necessidades n SET situacao = 'aberta', acao_id = NULL, atualizado_em = now()
       WHERE n.cod_inep = ? AND n.situacao = 'no_plano'
         AND (n.acao_id IS NULL OR EXISTS (SELECT 1 FROM clean.planos_acoes a WHERE a.id = n.acao_id AND a.situacao = 'cancelada'))
      SQL
    $dbh->commit;
  };
  if (my $err = $@) { eval { $dbh->rollback }; die $err }
  return { censo => $c->{nu_ano_censo} };
}

sub _out ($r) {
  return { %$r, id => $r->{id} + 0, custo_estimado => defined $r->{custo_estimado} ? 0 + $r->{custo_estimado} : undef,
           acao_id => defined $r->{acao_id} ? $r->{acao_id} + 0 : undef };
}

my $COLS = q{n.id, n.origem, n.chave, n.descricao, n.categoria, n.custo_estimado::float8 AS custo_estimado, n.fonte_recurso, n.natureza,
             n.situacao, n.resolvida_por, n.motivo_descarte, n.acao_id, n.versao,
             a.situacao AS acao_situacao, o.plano_id AS acao_plano_id,
             to_char(n.atualizado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS atualizado_em};

sub necessidade ($class, $dbh, $inep, $id) {
  my $r = $dbh->selectrow_hashref(<<~"SQL", undef, 0 + $id, 0 + $inep);
    SELECT $COLS FROM clean.manutencao_necessidades n
      LEFT JOIN clean.planos_acoes a ON a.id = n.acao_id LEFT JOIN clean.planos_objetivos o ON o.id = a.objetivo_id
     WHERE n.id = ? AND n.cod_inep = ?
    SQL
  return $r ? _out($r) : undef;
}

sub listar ($class, $dbh, $inep) {
  my $s = $class->sincronizar($dbh, $inep);
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, 0 + $inep);
    SELECT $COLS FROM clean.manutencao_necessidades n
      LEFT JOIN clean.planos_acoes a ON a.id = n.acao_id LEFT JOIN clean.planos_objetivos o ON o.id = a.objetivo_id
     WHERE n.cod_inep = ?
     ORDER BY CASE n.situacao WHEN 'aberta' THEN 0 WHEN 'no_plano' THEN 1 WHEN 'resolvida' THEN 2 ELSE 3 END,
              CASE n.categoria WHEN 'essencial' THEN 0 ELSE 1 END, n.origem, n.descricao
    SQL
  my @n = map { _out($_) } @$rows;
  # #840: a última consulta às normas do PDDE de cada necessidade
  my $dz = EduMaps::Model::Diretrizes::Consulta->por_necessidade($dbh, [ map { $_->{id} } @n ]);
  for my $x (@n) {
    my $d = $dz->{ $x->{id} } or next;
    $x->{diretrizes} = { %$d, texto_mudou => $d->{acao} ne $x->{descricao} ? Mojo::JSON::true : Mojo::JSON::false };
  }
  my @abertas = grep { $_->{situacao} eq 'aberta' || $_->{situacao} eq 'no_plano' } @n;
  return {
    codigo_inep => 0 + $inep,
    censo       => $s->{censo},
    versao      => $VERSAO,
    necessidades => \@n,
    totais => {
      abertas_essenciais => scalar(grep { $_->{categoria} eq 'essencial' } @abertas),
      abertas_desejaveis => scalar(grep { $_->{categoria} eq 'desejavel' } @abertas),
      # nenhum custo informado: nulo ("—"), nunca R$ 0
      custo_informado    => (grep { defined $_->{custo_estimado} } @abertas)
                              ? 0 + sprintf('%.2f', sum0(map { $_->{custo_estimado} // 0 } @abertas)) : undef,
      sem_custo          => scalar(grep { !defined $_->{custo_estimado} } @abertas),
    },
  };
}

sub criar ($class, $dbh, $inep, $gestor_id, $in) {
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $inep, 'g:' . time . ':' . int(rand(1e6)), @{$in}{qw(descricao categoria custo_estimado fonte_recurso natureza)}, $gestor_id);
    INSERT INTO clean.manutencao_necessidades (cod_inep, origem, chave, descricao, categoria, custo_estimado, fonte_recurso, natureza, gestor_id)
    VALUES (?, 'gestor', ?, ?, ?, ?, ?, ?, ?) RETURNING id
    SQL
  return $class->necessidade($dbh, $inep, $id);
}

# Altera custo, fonte, descrição (só a do gestor), ou descarta / reabre.
sub atualizar ($class, $dbh, $inep, $gestor_id, $id, $in) {
  my $n = $class->necessidade($dbh, $inep, $id) // return undef;
  my %set;
  $set{custo_estimado} = $in->{custo_estimado} if exists $in->{custo_estimado};
  $set{fonte_recurso}  = $in->{fonte_recurso}  if exists $in->{fonte_recurso};
  $set{natureza}       = $in->{natureza}       if exists $in->{natureza};
  $set{descricao}      = $in->{descricao}      if exists $in->{descricao} && $n->{origem} eq 'gestor';
  if (exists $in->{descartar}) {
    if ($in->{descartar}) { @set{qw(situacao motivo_descarte)} = ('descartada', $in->{motivo_descarte}) }
    elsif ($n->{situacao} eq 'descartada') { @set{qw(situacao motivo_descarte)} = ('aberta', undef) }
  }
  return $n unless %set;
  my @k = sort keys %set;
  $dbh->do('UPDATE clean.manutencao_necessidades SET ' . join(', ', map { "$_ = ?" } @k)
    . ', gestor_id = ?, atualizado_em = now() WHERE id = ? AND cod_inep = ?', undef, @set{@k}, $gestor_id, 0 + $id, 0 + $inep);
  return $class->necessidade($dbh, $inep, $id);
}

# Cria a ação no objetivo "Manutenção e infraestrutura" do plano (cria o
# objetivo se faltar), com o custo previsto e a fonte da necessidade.
# $planos: o model Gestor (as regras e a auditoria dos planos).
sub virar_acao ($class, $dbh, $planos, $inep, $gestor_id, $id, $plano_id, $prazo = undef) {
  my $n = $class->necessidade($dbh, $inep, $id) // return undef;
  die { status => 409, error => 'Esta necessidade já está no plano.' } if $n->{situacao} eq 'no_plano';
  die { status => 409, error => 'Necessidade descartada ou resolvida: reabra antes.' } unless $n->{situacao} eq 'aberta';
  my ($oid) = $dbh->selectrow_array('SELECT id FROM clean.planos_objetivos WHERE plano_id = ? AND titulo = ? ORDER BY id LIMIT 1',
    undef, 0 + $plano_id, $OBJETIVO);
  $oid //= $planos->objetivo_criar($inep, $gestor_id, $plano_id,
    { titulo => $OBJETIVO, descricao => 'Necessidades do plano de manutenção da escola (Censo, inventário e as informadas pelo gestor).' })->{id};
  my $acao = $planos->acao_criar($inep, $gestor_id, $plano_id, {
    objetivo_id => $oid, descricao => substr($n->{descricao}, 0, 500), prazo => $prazo,
    custo_previsto => $n->{custo_estimado}, fonte_recurso => $n->{fonte_recurso},
    # a natureza é campo do pagamento do PDDE na ação (#840)
    (($n->{fonte_recurso} // '') eq 'pdde' && $n->{natureza} ? (natureza => $n->{natureza}) : ()),
  });
  EduMaps::Model::Diretrizes::Consulta->ligar_acao($dbh, $id, $acao->{id});
  $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'no_plano', acao_id = ?, gestor_id = ?, atualizado_em = now()
              WHERE id = ? AND cod_inep = ?}, undef, $acao->{id}, $gestor_id, 0 + $id, 0 + $inep);
  return { necessidade => $class->necessidade($dbh, $inep, $id), acao => $acao };
}

# A rede: por escola, as necessidades abertas, o custo, o repasse por aluno e
# o saldo estimado do PDDE. Sem nota composta: a rede ordena.
sub rede ($class, $dbh, $escolas, $ano) {
  my @ineps = map { $_->{cod_inep} } @$escolas;
  return { ano => 0 + $ano, versao => $VERSAO, escolas => [] } unless @ineps;
  $class->sincronizar($dbh, $_) for @ineps;
  my $nec = $dbh->selectall_hashref(<<~'SQL', 'cod_inep', undef, \@ineps);
    SELECT cod_inep,
           count(*) FILTER (WHERE categoria = 'essencial') AS essenciais,
           count(*) FILTER (WHERE categoria = 'desejavel') AS desejaveis,
           sum(custo_estimado)::float8 AS custo_informado,
           count(*) FILTER (WHERE custo_estimado IS NULL) AS sem_custo
      FROM clean.manutencao_necessidades
     WHERE cod_inep = ANY(?) AND situacao IN ('aberta', 'no_plano')
     GROUP BY 1
    SQL
  my $rec = $dbh->selectall_hashref(<<~'SQL', 'codigo_inep', undef, "$ano", \@ineps);
    SELECT codigo_inep, sum(valor)::float8 AS recebido FROM analytics.pdde_escola_mes
     WHERE left(ano_mes, 4) = ? AND codigo_inep = ANY(?) GROUP BY 1
    SQL
  my $exe = $dbh->selectall_hashref(<<~'SQL', 'cod_inep', undef, \@ineps, "$ano");
    SELECT p.cod_inep, sum(a.custo_executado)::float8 AS executado
      FROM clean.planos_gestao p JOIN clean.planos_objetivos o ON o.plano_id = p.id JOIN clean.planos_acoes a ON a.objetivo_id = o.id
     WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
       AND to_char(a.executado_em, 'YYYY') = ?
     GROUP BY 1
    SQL
  my $mat = $dbh->selectall_hashref(<<~'SQL', 'co_entidade', undef, \@ineps);
    SELECT DISTINCT ON (co_entidade) co_entidade, qt_mat_bas FROM clean.censo_matriculas
     WHERE co_entidade = ANY(?) AND qt_mat_bas > 0 ORDER BY co_entidade, nu_ano_censo DESC
    SQL
  # #761: o saldo só de quem acompanha o PDDE no plano; das demais seria o
  # recebido inteiro.
  my $acomp = EduMaps::Model::PddeEscola->acompanham_pdde($dbh, \@ineps);
  my @l;
  for my $e (@$escolas) {
    my $i = $e->{cod_inep};
    my $n = $nec->{$i} // {};
    my $r = $rec->{$i} ? $rec->{$i}{recebido} : undef;
    my $m = $mat->{$i} ? $mat->{$i}{qt_mat_bas} : undef;
    push @l, {
      cod_inep => $i + 0, nome => $e->{nome},
      essenciais => 0 + ($n->{essenciais} // 0), desejaveis => 0 + ($n->{desejaveis} // 0),
      custo_informado => defined $n->{custo_informado} ? 0 + sprintf('%.2f', $n->{custo_informado}) : undef,
      sem_custo => 0 + ($n->{sem_custo} // 0),
      repasse_por_aluno => (defined $r && $m) ? 0 + sprintf('%.2f', $r / $m) : undef,
      saldo_estimado => (defined $r && $acomp->{ 0 + $i }) ? 0 + sprintf('%.2f', $r - ($exe->{$i} ? $exe->{$i}{executado} // 0 : 0)) : undef,
      acompanha_pdde => $acomp->{ 0 + $i } ? \1 : \0,
    };
  }
  # padrão: mais essenciais, menos recurso por aluno (sem dado por último)
  @l = sort { $b->{essenciais} <=> $a->{essenciais}
              || (defined $a->{repasse_por_aluno} ? 0 : 1) <=> (defined $b->{repasse_por_aluno} ? 0 : 1)
              || ($a->{repasse_por_aluno} // 0) <=> ($b->{repasse_por_aluno} // 0)
              || $a->{nome} cmp $b->{nome} } @l;
  return { ano => 0 + $ano, versao => $VERSAO, escolas => \@l };
}

1;
