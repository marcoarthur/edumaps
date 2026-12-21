package EduMaps::Roles::Business::School::Finance;
use Mojo::Base -role, -signatures;
use Mojo::Exception qw(raise);
use DateTime;
use DateTime::Format::Strptime;
use Carp qw(croak);
use EduMaps::BaseAnalise ();   # #557: meses incompletos da folha
use EduMaps::Model::Redes ();   # #650: a declaração parcial provável
use Mojo::Collection ();
use List::Util ();

requires qw(schema default_columns);

with 'EduMaps::Model::Role::CensoLabels';   # rótulos canônicos (issue #228)

has parser => sub {
  DateTime::Format::Strptime->new(
    pattern   => '%m-%Y',
    locale    => 'pt_BR',
    on_error  => 'croak',
  );
};

# #491 (RJ-01): a pessoa é o CPF mascarado E o nome. O SIOPE publica o CPF
# como `xxx.NNN.NNN-xx`; dos seis dígitos, o último é a região fiscal, quase
# sempre a mesma no município. Sobram ~100 mil combinações, e contar só pelo
# CPF juntava pessoas diferentes (Cuiabá 2025: 10.120 em vez de 10.557).
# Mesma chave do perfil da cidade (City::Profile).
our $PESSOA = '(cpf, nome_profissional)';

sub payroll($self, $cod_inep, $dt = DateTime->now(locale => 'pt')) {
  my $rs = $self->schema->resultset('Escolas');

  my $SQL =<<~'EOQ';
  WITH dados_escola AS (
      SELECT DISTINCT
          e.escola,
          e.codigo_inep,
          e.uf,
          e.municipio,
          e.localizacao,
          e.endereco,
          e.telefone,
          e.dependencia_administrativa,
          e.porte_escola
      FROM clean.escolas e
      WHERE e.codigo_inep = :cod_inep
  ),
  totais_gerais AS (
      SELECT 
          COUNT(DISTINCT (r.cpf, r.nome_profissional)) AS total_profissionais,
          COUNT(*) AS total_registros,
          SUM(r.salario_total) AS total_salario_geral,
          ROUND(AVG(r.salario_total), 2) AS media_salario
      FROM clean.remuneracao_municipal r
      WHERE r.cod_inep = :cod_inep
        AND r.ano = :ano
        AND r.mes = :mes
  ),
  profissionais_detalhados AS (
      SELECT 
          JSON_AGG(
              JSONB_BUILD_OBJECT(
                  'nome', r.nome_profissional,
                  'cpf', r.cpf,
                  'categoria', r.categoria,
                  'tipo', r.tipo,
                  'segmento_ensino', r.segmento_ensino,
                  'carga_horaria', r.carga_horaria,
                  'situacao', r.situacao,
                  'salario_base', r.salario_base,
                  'salario_fundeb_max', r.salario_fundeb_max,
                  'salario_fundeb_min', r.salario_fundeb_min,
                  'salario_outros', r.salario_outros,
                  'salario_total', r.salario_total
              )
              ORDER BY r.categoria, r.nome_profissional
          ) AS profissionais
      FROM clean.remuneracao_municipal r
      WHERE r.cod_inep = :cod_inep
        AND r.ano = :ano
        AND r.mes = :mes
  ),
  resumo_categoria AS (
      SELECT 
          JSON_AGG(
              JSONB_BUILD_OBJECT(
                  'categoria', categoria,
                  'profissionais', profissionais,
                  'total_salarios', total_salarios
              )
          ) AS resumo_categoria
      FROM (
          SELECT 
              categoria,
              COUNT(DISTINCT (cpf, nome_profissional)) AS profissionais,
              SUM(salario_total) AS total_salarios
          FROM clean.remuneracao_municipal
          WHERE cod_inep = :cod_inep
            AND ano = :ano
            AND mes = :mes
          GROUP BY categoria
          ORDER BY categoria
      ) cat
  ),
  resumo_segmento AS (
      SELECT 
          JSON_AGG(
              JSONB_BUILD_OBJECT(
                  'segmento', segmento_ensino,
                  'profissionais', profissionais,
                  'total_salarios', total_salarios
              )
          ) AS resumo_segmento
      FROM (
          SELECT 
              segmento_ensino,
              COUNT(DISTINCT (cpf, nome_profissional)) AS profissionais,
              SUM(salario_total) AS total_salarios
          FROM clean.remuneracao_municipal
          WHERE cod_inep = :cod_inep
            AND ano = :ano
            AND mes = :mes
          GROUP BY segmento_ensino
          ORDER BY segmento_ensino
      ) seg
  )
  SELECT 
      e.*,
      :ano AS ano,
      :mes AS mes,
      t.*,
      p.profissionais,
      c.resumo_categoria,
      s.resumo_segmento
  FROM 
      dados_escola e
  CROSS JOIN 
      totais_gerais t
  CROSS JOIN 
      profissionais_detalhados p
  CROSS JOIN 
      resumo_categoria c
  CROSS JOIN 
      resumo_segmento s
  EOQ

  my ($year, $month) = ($dt->year, ucfirst($dt->month_name));
  my $params = {cod_inep => $cod_inep , ano => $year, mes => $month};
  my $resolved = $self->resolve_bindings($SQL, $params);
  my ($aggregates, $school_data) = (
    [qw(profissionais resumo_segmento resumo_categoria)],
    [qw(ano mes escola codigo_inep endereco telefone dependencia_administrativa)]
  );

  my $payroll = $rs->custom_query(
    $resolved->{sql},
    [@$aggregates, @$school_data],
    $resolved->{bind_values},
  )->as_hash->first;

  return unless $payroll;

  # reorganize school data under escola key
  my %data = map { 
    my ($k, $v) = ($_ , delete $payroll->{$_});
    $k => $v;
  } @$school_data;
  $payroll->{escola} = \%data;

  return $payroll;

  # unless ($payroll) {
  #   return $self->json->encode({
  #       error => "Nenhum dado encontrado para a escola $cod_inep em $month/$year",
  #       escola => $cod_inep,
  #       periodo => "$month/$year"
  #     });
  # }
  #
  # my $null = "null";
  # my %dados_escola = map { $_ => $payroll->{$_} } @$school_data;
  # my $json = sprintf q/{"escola":%s, "profissionais":%s, "resumo_categoria":%s, "resumo_segmento":%s}/,
  # $self->json->encode(\%dados_escola),
  # $payroll->{profissionais}     || $null,
  # $payroll->{resumo_categoria}  || $null,
  # $payroll->{resumo_segmento}   || $null;
  #
  # return $json;
}

sub payroll_monthly($self, $cod_inep, $months, $year) {
  my @dates = map { 
    raise 'EduMaps::Exception::Date', "$_ month is out of range" if ($_ < 1 || $_ > 12);
    DateTime->new(year => $year, month => $_, locale => 'pt');
  } $months->@*;
  my @reports = map {$self->payroll($cod_inep, $_)} @dates;
  return sprintf "[%s]", join(',', @reports);
}

sub school_payroll($self, $params) {
  croak "need date %m-%Y" unless $params->{date};
  croak "need cod_inep" unless $params->{cod_inep};

  my $rs = $self->schema->resultset('RemuneracaoMunicipal');
  my $dt = $self->parser->parse_datetime($params->{date});
  my ($year, $month) = ($dt->year, ucfirst($dt->month_name));
  my $cod = $params->{cod_inep};

  my $results = $rs->search_rs({ano => $year, mes => $month, cod_inep => $cod})
  ->as_hash->get_all->each(
    # force numeric values
    sub {
      $_->{salario_base} += 0;
      $_->{salario_total} += 0;
      $_->{salario_fundeb_max} += 0;
      $_->{salario_fundeb_min} += 0;
      $_->{salario_outros} += 0;
    }
  );

  return $self->_marca_piso($results, $year, $month, $cod);
}

# #598 (QB-02 da P2): em cada linha do magistério, a base por 40 h da pessoa
# no ano (mês típico, toda a folha do município) e se ela fica abaixo do
# piso pela regra da contagem da rede. Sem a conta (ano sem piso, carga fora
# de horas, outro tipo de profissional): os dois campos vêm vazios; com
# menos de 3 meses, a marca é falsa, como na contagem.
sub _marca_piso($self, $results, $year, $month, $cod_inep) {
  my $first = $results->first or return $results;
  my $cod6 = $first->{cod_municipio} // return $results;
  my $m = EduMaps::BaseAnalise->piso_pessoas($self->schema->storage->dbh, $cod6, $year, $month, $cod_inep);
  return $results->each(sub {
    my $p = $m->{"$_->{cpf}|$_->{nome_profissional}"};
    $_->{base_40h_ano}    = $p ? $p->{base_40h} : undef;
    $_->{abaixo_piso_ano} = $p ? ($p->{abaixo} ? \1 : \0) : undef;
  });
}

# #585 (QE-01 da P2): a folha detalhada do total da Secretaria (código
# 99999999) do município da escola, no mês: as pessoas sem escola informada
# no SIOPE. Só para escola da rede municipal (o SIOPE é a folha municipal).
# Pública, pela mesma decisão da folha por escola.
sub secretaria_payroll($self, $params) {
  croak "need date %m-%Y" unless $params->{date};
  croak "need cod_inep" unless $params->{cod_inep};
  my $siope = $self->siope_status($params->{cod_inep});
  return Mojo::Collection->new unless $siope->{habilitado};

  my $dt = $self->parser->parse_datetime($params->{date});
  my ($year, $month) = ($dt->year, ucfirst($dt->month_name));
  my $results = $self->schema->resultset('RemuneracaoMunicipal')
    ->search_rs({ ano => $year, mes => $month, cod_inep => 99999999, cod_municipio => "$siope->{cod_municipio}" })
    ->as_hash->get_all->each(sub {
      $_->{salario_base} += 0;
      $_->{salario_total} += 0;
      $_->{salario_fundeb_max} += 0;
      $_->{salario_fundeb_min} += 0;
      $_->{salario_outros} += 0;
    });
  return $self->_marca_piso($results, $year, $month, 99999999);
}

# #610 (QE-01 da P2): a folha detalhada de toda a rede municipal no mês
# (escolas e total da Secretaria), a do painel da rede, com a marca do piso.
sub rede_payroll($self, $params) {
  croak "need date %m-%Y" unless $params->{date};
  # #614: pela escola ou pelo município (codigo_ibge)
  croak "need cod_inep or codigo_ibge" unless $params->{cod_inep} || $params->{codigo_ibge};
  my $siope = $params->{codigo_ibge} ? $self->_siope_municipio($params->{codigo_ibge})
                                     : $self->siope_status($params->{cod_inep});
  return Mojo::Collection->new unless $siope->{habilitado};

  my $dt = $self->parser->parse_datetime($params->{date});
  my ($year, $month) = ($dt->year, ucfirst($dt->month_name));
  my $results = $self->schema->resultset('RemuneracaoMunicipal')
    ->search_rs({ ano => $year, mes => $month, cod_municipio => "$siope->{cod_municipio}" })
    ->as_hash->get_all->each(sub {
      $_->{salario_base} += 0;
      $_->{salario_total} += 0;
      $_->{salario_fundeb_max} += 0;
      $_->{salario_fundeb_min} += 0;
      $_->{salario_outros} += 0;
    });
  return $self->_marca_piso($results, $year, $month, undef);
}

sub payroll_dates($self, $params) {
  croak "need cod_inep" unless $params->{cod_inep};
  my %months = (
      'Janeiro'   => 1,
      'Fevereiro' => 2,
      'Março'     => 3,
      'Abril'     => 4,
      'Maio'      => 5,
      'Junho'     => 6,
      'Julho'     => 7,
      'Agosto'    => 8,
      'Setembro'  => 9,
      'Outubro'   => 10,
      'Novembro'  => 11,
      'Dezembro'  => 12,
  );

 return $self->schema->resultset('RemuneracaoMunicipal')
  ->search_rs(
    {cod_inep => $params->{cod_inep}}
  )->columns([qw(ano mes)])->distinct
  ->as_hash->get_all->map(
    sub {
      # Março pode estar em latin1 então qualquer falha se deve a ele
      my $dt_str = sprintf "%s-%s", $months{$_->{mes}} // 3, $_->{ano};
      $self->parser->parse_datetime($dt_str);
    }
  );
}

# ---------------------------------------------------------------------------
# SIOPE (remuneração municipal): rede da escola, município e anos já baixados.
# Só a rede municipal tem dados (o SIOPE é o agregado do município). A unidade
# do download é o código antigo do IBGE (6 dígitos) do MUNICÍPIO da escola —
# não o prefixo do cod_inep.
# ---------------------------------------------------------------------------

sub _rede_escola($self, $cod_inep) {
  my $dbh = $self->schema->storage->dbh;
  my ($rede) = $dbh->selectrow_array(
    'SELECT dependencia_administrativa FROM clean.escolas WHERE codigo_inep = ? LIMIT 1',
    undef, $cod_inep,
  );
  return $rede if defined $rede;

  my ($tp) = $dbh->selectrow_array(
    'SELECT tp_dependencia FROM clean.censo_escolas WHERE co_entidade = ? LIMIT 1',
    undef, $cod_inep,
  );
  return undef unless defined $tp;
  return $self->censo_labels->rede_label($tp);
}

sub _siope_anos_presentes($self, $cod_municipio) {
  my $rows = $self->schema->storage->dbh->selectall_arrayref(
    'SELECT DISTINCT ano FROM clean.remuneracao_municipal
     WHERE cod_municipio::text = ? ORDER BY ano',
    undef, $cod_municipio,
  );
  return [ map { $_->[0] + 0 } @$rows ];
}

# Código antigo do IBGE (6 dígitos) do município da escola. NÃO é o prefixo do
# cod_inep (ex.: INEP 51065592 é de Cuiabá, cujo código antigo é 510340).
# Fonte primária: clean.censo_escolas.co_municipio (7 dígitos) -> 6 dígitos.
# Fallback: nome+UF da escola curada mapeados em raw.br_municipios_2024.
sub _cod_municipio_escola($self, $cod_inep) {
  my $dbh = $self->schema->storage->dbh;

  my ($co_mun) = $dbh->selectrow_array(
    'SELECT co_municipio FROM clean.censo_escolas WHERE co_entidade = ? LIMIT 1',
    undef, $cod_inep,
  );
  return substr("$co_mun", 0, 6) if defined $co_mun;

  my ($nome, $uf) = $dbh->selectrow_array(
    'SELECT municipio, uf FROM clean.escolas WHERE codigo_inep = ? LIMIT 1',
    undef, $cod_inep,
  );
  return undef unless defined $nome && defined $uf;

  my $cd = eval {
    my ($v) = $dbh->selectrow_array(
      'SELECT cd_mun FROM raw.br_municipios_2024
       WHERE nm_mun ILIKE ? AND sigla_uf = ? LIMIT 1',
      undef, $nome, $uf,
    );
    $v;
  };
  return defined $cd ? substr("$cd", 0, 6) : undef;
}

# Metadados do SIOPE para uma escola (usado pelo painel financeiro).
sub siope_status($self, $cod_inep) {
  my $rede          = $self->_rede_escola($cod_inep);
  my $cod_municipio = $self->_cod_municipio_escola($cod_inep);
  my $eh_municipal  = defined $rede && $rede =~ /municipal/i;
  my $pode          = $eh_municipal && defined $cod_municipio;

  return {
    escola_existe  => defined $rede ? 1 : 0,
    rede           => $rede,
    habilitado     => $pode ? 1 : 0,
    cod_municipio  => $cod_municipio,
    anos_presentes => $pode ? $self->_siope_anos_presentes($cod_municipio) : [],
  };
}

# #614 (QF-01 da P2): o mesmo resumo do SIOPE, pelo município (7 dígitos).
# O SIOPE é a folha da rede municipal: o painel é sempre o da rede.
sub _siope_municipio($self, $ibge) {
  my $cod6 = substr("$ibge", 0, 6);
  my $dbh = $self->schema->storage->dbh;
  my ($nome, $uf) = $dbh->selectrow_array(
    'SELECT nome_municipio, sigla_uf FROM clean.malha_municipio WHERE codigo_ibge = ?', undef, "$ibge");
  ($nome, $uf) = $dbh->selectrow_array(
    'SELECT no_municipio, sg_uf FROM clean.censo_escolas WHERE co_municipio::text = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, "$ibge")
    unless defined $nome;
  return {
    escola_existe  => 1,
    rede           => 'Municipal',
    habilitado     => 1,
    cod_municipio  => $cod6,
    anos_presentes => $self->_siope_anos_presentes($cod6),
    nome_municipio => $nome,
    uf             => $uf,
  };
}

# #614: os anos com folha do município (para o perfil da rede mostrar o link).
sub rede_anos($self, $ibge) {
  return $self->_siope_anos_presentes(substr("$ibge", 0, 6));
}

# Pode enfileirar o download do SIOPE para a escola/ano? (regras de negócio)
sub siope_disponivel($self, $cod_inep, $ano) {
  my $st = $self->siope_status($cod_inep);
  return { error => 'escola_inexistente' } unless $st->{escola_existe};
  return { error => 'nao_municipal' }     unless $st->{habilitado};
  return { error => 'ano_existente' }
    if grep { $_ == $ano } @{ $st->{anos_presentes} };
  return { ok => 1, cod_municipio => $st->{cod_municipio} };
}

# Cobertura da folha (#422): um item por município com remuneração
# carregada. `escolas` conta as unidades com folha própria; 0 quando o SIOPE
# só traz o agregado da secretaria (código 99999999).
sub folha_cobertura($self) {
  my $dbh = $self->schema->storage->dbh;
  # Agrega a folha antes e busca o nome na malha municipal local (#591): a
  # raw.br_municipios_2024 é tabela estrangeira (relê o arquivo da malha a
  # cada consulta: 2,5 s em todo painel financeiro).
  # #1025: da folha agregada (analytics.mv_folha_mes, #947), não da folha
  # bruta: com os 32,5 mi de linhas do LXC, o GROUP BY passava de 60 s.
  my $sql_nome = <<~'SQL';
    WITH a AS (
      SELECT cod6 AS cod_municipio,
             MIN(ano)::int AS ano_inicial,
             MAX(ano)::int AS ano_final,
             (COUNT(DISTINCT cod_inep) FILTER (WHERE cod_inep <> 99999999))::int AS escolas
        FROM analytics.mv_folha_mes
       GROUP BY cod6
    )
    SELECT a.cod_municipio, m.nome_municipio AS municipio, m.sigla_uf AS uf,
           a.ano_inicial, a.ano_final, a.escolas
      FROM a
      LEFT JOIN clean.malha_municipio m ON left(m.codigo_ibge::text, 6) = a.cod_municipio
     ORDER BY m.nome_municipio NULLS LAST, a.cod_municipio
  SQL
  # Sem a tabela de municípios (ambiente parcial), sai sem o nome.
  my $rows = eval { $dbh->selectall_arrayref($sql_nome, { Slice => {} }) }
    // eval {
      $dbh->selectall_arrayref(<<~'SQL', { Slice => {} });
        SELECT cod6 AS cod_municipio, NULL AS municipio, NULL AS uf,
               MIN(ano)::int AS ano_inicial, MAX(ano)::int AS ano_final,
               (COUNT(DISTINCT cod_inep) FILTER (WHERE cod_inep <> 99999999))::int AS escolas
          FROM analytics.mv_folha_mes
         GROUP BY cod6 ORDER BY cod6
        SQL
    }
    // [];
  return { municipios => scalar(@$rows), lista => $rows };
}

sub financial_summary($self, $params) {
  # #614 (QF-01 da P2): o painel da rede também se abre pelo município
  # (codigo_ibge, 7 dígitos), sem depender de uma escola fora da folha.
  my $ibge = $params->{codigo_ibge};
  croak "need cod_inep or codigo_ibge" unless $params->{cod_inep} || $ibge;

  my $cod = $params->{cod_inep};
  my $dbh = $self->schema->storage->dbh;

  my ($nome) = $cod ? $dbh->selectrow_array(
    'SELECT escola FROM clean.escolas WHERE codigo_inep = ? LIMIT 1',
    undef, $cod,
  ) : ();

  # O mês é texto em PT ("Janeiro".."Dezembro"), com um caso conhecido de
  # latin1 ("Março"). Derivamos o número pelo prefixo (robusto a encoding)
  # apenas para ordenar a linha do tempo.
  my @month_whens = map {
    sprintf "        WHEN mes LIKE '%s%%' THEN %d", $_->[0], $_->[1]
  } (
    ['Jan', 1], ['Fev', 2], ['Mar', 3], ['Abr', 4], ['Mai', 5], ['Jun', 6],
    ['Jul', 7], ['Ago', 8], ['Set', 9], ['Out', 10], ['Nov', 11], ['Dez', 12],
  );

  my $month_case = join "\n",
    '      CASE',
    @month_whens,
    '        ELSE 0',
    '      END';

  # A folha pode estar na própria escola OU agregada no município (código
  # 99999999 = "SEC MUN DE EDUC ..."), quando o SIOPE não declara por escola.
  # Tenta a escola; se não houver, cai para o agregado do município.
  my ($tem_escola) = $cod ? $dbh->selectrow_array(
    'SELECT 1 FROM clean.remuneracao_municipal WHERE cod_inep = ? LIMIT 1',
    undef, $cod,
  ) : ();

  # #422: o agregado só vale para escola da REDE MUNICIPAL (o SIOPE é a
  # remuneração municipal) e soma só as linhas da secretaria (99999999).
  # Antes somava o município inteiro e valia para qualquer rede: uma escola
  # estadual de Cuiabá aparecia com a folha municipal toda (13.547
  # profissionais) rotulada como "Folha da Secretaria".
  # #610 (QE-01 da P2): o painel da rede soma TODA a folha do município
  # (escolas, Secretaria e escolas fora da lista do Censo), não só o código
  # da Secretaria: em Cuiabá 2025 o painel dizia R$ 17,1 mi de um total
  # declarado de R$ 489,5 mi. A regra da #422 fica: só para escola da rede
  # municipal.
  my $siope  = $ibge ? $self->_siope_municipio($ibge) : $self->siope_status($cod);
  my $origem = 'escola';
  my $where  = 'cod_inep = ?';
  my @bind   = ($cod);
  if ($ibge || (!$tem_escola && $siope->{habilitado})) {
    $where  = 'cod_municipio::text = ?';
    @bind   = ($siope->{cod_municipio});
    $origem = 'rede';
  }

  # #491 (RJ-02): tudo é de um ano (exercício). Sem o ano pedido, o mais
  # recente; ano sem folha é erro do pedido (o controller dá 400).
  my $anos = $dbh->selectcol_arrayref(
    "SELECT DISTINCT ano FROM clean.remuneracao_municipal WHERE $where ORDER BY ano DESC",
    undef, @bind,
  );
  $anos = [ map { 0 + $_ } @$anos ];
  my $ano = $params->{ano};
  if (defined $ano && @$anos && !grep { $_ == $ano } @$anos) {
    return { error => 'ano_sem_folha', anos => $anos };
  }
  $ano //= $anos->[0];
  if (defined $ano) {
    $where .= ' AND ano = ?';
    push @bind, $ano;
  }

  # #610: a rede inteira tem ~100 mil linhas por ano (Cuiabá); contar as
  # pessoas agrupando antes por pessoa (agregação por hash) é ~3x mais rápido
  # que o COUNT(DISTINCT (cpf, nome)).
  my $series = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, @bind);
    SELECT
      ano,
      mes,
      $month_case AS mes_num,
      COALESCE(SUM(v), 0)::float AS total_salario,
      COUNT(*)::int              AS total_profissionais,
      -- #610: a parte do mês no total da Secretaria (sem escola)
      COALESCE(SUM(vs), 0)::float AS total_secretaria
    FROM (SELECT ano, mes, cpf, nome_profissional, SUM(salario_total) AS v,
                 SUM(salario_total) FILTER (WHERE cod_inep = 99999999) AS vs
            FROM clean.remuneracao_municipal
           WHERE $where
           GROUP BY 1, 2, 3, 4) x
    GROUP BY ano, mes
    ORDER BY ano, mes_num
  SQL

  my $categorias = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, @bind);
    SELECT
      categoria,
      tipo,
      COALESCE(SUM(v), 0)::float AS total_salario,
      COUNT(*)::int              AS total_profissionais
    FROM (SELECT categoria, tipo, cpf, nome_profissional, SUM(salario_total) AS v
            FROM clean.remuneracao_municipal
           WHERE $where
           GROUP BY 1, 2, 3, 4) x
    GROUP BY categoria, tipo
    ORDER BY total_salario DESC
  SQL

  # #553 (QS-01 da P5): a folha do ano por fonte de recurso, como o SIOPE a
  # declara em cada pagamento: a parcela de 70% do Fundeb, a de 30% e as
  # outras fontes. As três somam o salário total; o que faltar (campo vazio
  # numa carga) vai em nao_informado, para a soma sempre fechar.
  my $fonte = $dbh->selectrow_hashref(<<~"SQL", undef, @bind);
    SELECT COALESCE(SUM(salario_fundeb_max), 0)::float AS fundeb_70,
           COALESCE(SUM(salario_fundeb_min), 0)::float AS fundeb_30,
           COALESCE(SUM(salario_outros), 0)::float     AS outras,
           COALESCE(SUM(salario_total), 0)::float      AS total
      FROM clean.remuneracao_municipal
     WHERE $where
  SQL
  my $por_fonte;
  if ($fonte && $fonte->{total} > 0) {
    my $resto = $fonte->{total} - $fonte->{fundeb_70} - $fonte->{fundeb_30} - $fonte->{outras};
    $por_fonte = { %$fonte, nao_informado => (abs($resto) < 0.01 ? 0 : 0 + sprintf('%.2f', $resto)) };
  }

  # Total de profissionais distintos no ano — o card do painel usa este
  # total; a competência mais recente pode ter 1 servidor e parecer que a
  # escola só tem 1.
  my ($total_profissionais) = $dbh->selectrow_array(
    "SELECT COUNT(*)::int FROM (SELECT DISTINCT cpf, nome_profissional FROM clean.remuneracao_municipal WHERE $where) x",
    undef, @bind,
  );

  # #422: sem série, dizer POR QUE (ausência não é erro nem zero, #154).
  my $ausencia;
  if (!@{ $series // [] }) {
    $ausencia = !$siope->{escola_existe}          ? 'escola_inexistente'
              : !$siope->{habilitado}             ? 'nao_municipal'
              : @{ $siope->{anos_presentes} // [] } ? 'escola_sem_folha'
              :                                     'municipio_sem_carga';
    $origem = 'escola' unless $ibge;   # nada veio do agregado
  }

  # #610: no painel da rede, de onde vem o total do ano (escolas da lista do
  # Censo, total da Secretaria, escolas que o Censo não lista) e como o
  # município declarou: por escola em todos os meses, em parte ou só na
  # Secretaria (pela maior parte do valor do mês, #558).
  my $rede;
  if ($origem eq 'rede' && defined $ano) {
    my ($ano_censo) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
    my $p = $dbh->selectrow_hashref(<<~'SQL', undef, $siope->{cod_municipio}, $ano, $ano_censo);
      WITH p AS (
        SELECT cod_inep, SUM(salario_total) AS v FROM clean.remuneracao_municipal
         WHERE cod_municipio::text = ? AND ano = ? GROUP BY 1
      ), c AS (
        SELECT p.*, (p.cod_inep <> 99999999 AND EXISTS (
                  SELECT 1 FROM clean.censo_escolas e
                   WHERE e.co_entidade = p.cod_inep AND e.nu_ano_censo = ? AND e.tp_situacao_funcionamento = 1)) AS lista
          FROM p
      )
      SELECT COALESCE(SUM(v) FILTER (WHERE lista), 0)::float AS escolas,
             COALESCE(SUM(v) FILTER (WHERE cod_inep = 99999999), 0)::float AS secretaria,
             COALESCE(SUM(v) FILTER (WHERE cod_inep <> 99999999 AND NOT lista), 0)::float AS fora,
             (COUNT(*) FILTER (WHERE cod_inep <> 99999999))::int AS escolas_com_folha
        FROM c
      SQL
    my $l = EduMaps::BaseAnalise->meses_por_lugar($dbh, "$siope->{cod_municipio}")->{"$siope->{cod_municipio}|$ano"}
      // { escola => [], secretaria => [] };
    $rede = {
      partes => { map { ($_ => 0 + sprintf('%.2f', $p->{$_} // 0)) } qw(escolas secretaria fora) },
      escolas_com_folha => $p->{escolas_com_folha} // 0,
      meses_escola => $l->{escola}, meses_secretaria => $l->{secretaria},
      declaracao => (!@{ $l->{secretaria} } ? 'escola' : !@{ $l->{escola} } ? 'secretaria' : 'misto'),
    };
  }

  my $salario_rede = (defined $ano && $siope->{cod_municipio}
    ? EduMaps::BaseAnalise->salario_rede($dbh, "$siope->{cod_municipio}")->{"$siope->{cod_municipio}|$ano"}
    : undef);

  # #557: os meses do ano em que a folha veio pela metade
  my $incompletos = (defined $ano && $siope->{cod_municipio}
    ? (EduMaps::BaseAnalise->meses_incompletos($dbh, "$siope->{cod_municipio}")->{"$siope->{cod_municipio}|$ano"} // [])
    : []);

  # #619 (QG-02 da P5): a folha por aluno nas escolas da rede, pela necessidade
  my $por_aluno = $origem eq 'rede' && defined $ano && $rede
    ? $self->_folha_por_aluno($dbh, $siope->{cod_municipio}, $ano, $rede->{meses_escola}, [ map { $_->{mes} } @$incompletos ])
    : undef;

  # #611 (QE-02 da P2): a folha e o Fundeb, só no painel da rede.
  my $fundeb = $origem eq 'rede' && defined $ano
    ? $self->_folha_fundeb($dbh, $siope->{cod_municipio}, $ano, $por_fonte, $salario_rede, scalar @{ $series // [] },
        [ map { $_->{mes} } @$incompletos ])
    : undef;

  # #650 (QG-05 da P5): a declaração parcial provável e a nota do Fundeb,
  # na mesma conta da comparação das redes da UF (só no painel da rede).
  my $parcial = $origem eq 'rede' && defined $ano && $siope->{cod_municipio}
    ? do {
        my ($uf) = $dbh->selectrow_array(
          'SELECT sg_uf FROM clean.censo_escolas WHERE left(co_municipio::text, 6) = ? ORDER BY nu_ano_censo DESC LIMIT 1',
          undef, "$siope->{cod_municipio}");
        $uf ? EduMaps::Model::Redes->parcial(EduMaps::Model::Redes->razoes_uf($dbh, $uf, $ano), "$siope->{cod_municipio}") : undef;
      }
    : undef;
  $fundeb->{nota} = $fundeb->{estimada_descartada} ? 'estimativa_acima_100'
    : EduMaps::Model::Redes->fundeb_nota($fundeb->{parte_70}) if $fundeb;   # #650/#664

  # #659 (QG-10 da P5): a folha por aluno da rede inteira, a mesma conta da
  # comparação das redes (estimada e declarada), só no painel da rede
  my $fpa_rede = $origem eq 'rede' && defined $ano && $siope->{cod_municipio}
    ? do {
        my $ib = $ibge // scalar $dbh->selectrow_array(
          'SELECT co_municipio::text FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $cod);
        $ib ? EduMaps::Model::Redes->folha_por_aluno_rede($dbh, $ib, $ano, [ map { $_->{mes} } @$incompletos ]) : undef;
      }
    : undef;

  # #675 (QG-17 da P5): as escolas municipais do Censo sem folha no ano, só no painel da rede
  my $sem_folha = $origem eq 'rede' && defined $ano && $siope->{cod_municipio} && $fpa_rede && $fpa_rede->{uf}
    ? EduMaps::Model::Redes->escolas_sem_folha($dbh, $fpa_rede->{uf}, $ano, ["$siope->{cod_municipio}"])->{"$siope->{cod_municipio}"}
    : undef;

  return {
    escolas_sem_folha => $sem_folha,   # #675
    folha_por_aluno_rede => $fpa_rede,   # #659
    declaracao_parcial => $parcial,   # #650
    escola     => ($ibge ? undef : {
      codigo_inep                => $cod,
      nome                       => $nome,
      dependencia_administrativa => $siope->{rede},
      cod_municipio              => $siope->{cod_municipio},
    }),
    # #614: o painel aberto pelo município
    municipio  => ($ibge ? { codigo_ibge => "$ibge", nome => $siope->{nome_municipio}, uf => $siope->{uf} } : undef),
    # origem: 'escola' (folha da própria unidade) ou 'rede' (#610: a escola
    # não tem folha própria; o painel é o da rede municipal inteira).
    origem     => $origem,
    rotulo_origem => $origem eq 'rede'
      ? ($ibge ? 'Folha de toda a rede municipal'
               : 'Folha de toda a rede municipal (esta escola não tem folha própria no SIOPE)')
      : undef,
    rede       => $rede,   # #610
    fundeb     => $fundeb, # #611
    folha_por_aluno => $por_aluno, # #619
    # #622 (P1-FA-01): a folha por aluno da escola contra a rede (só no painel da escola municipal)
    folha_por_aluno_escola => ($origem eq 'escola' && defined $ano && $siope->{habilitado} && $siope->{cod_municipio}
      ? $self->_folha_por_aluno_escola($dbh, $siope->{cod_municipio}, $ano,
          (EduMaps::BaseAnalise->meses_por_lugar($dbh, "$siope->{cod_municipio}")->{"$siope->{cod_municipio}|$ano"} // {})->{escola},
          [ map { $_->{mes} } @$incompletos ], $cod)
      : undef),
    total_profissionais => ($total_profissionais // 0) + 0,
    # null quando há dado; senão 'escola_inexistente', 'nao_municipal' (o
    # SIOPE só cobre a remuneração da rede municipal), 'escola_sem_folha' (o
    # município tem folha carregada, mas não desta escola nem agregado da
    # secretaria) ou 'municipio_sem_carga'.
    ausencia   => $ausencia,
    # Onde há folha carregada: municípios, anos e se o SIOPE detalha por
    # escola ou só pelo agregado da secretaria. #1025: só sem folha a
    # mostrar, o único caso em que a tela usa (o aviso de ausência).
    cobertura  => (@{ $series // [] } ? undef : $self->folha_cobertura),
    # #491 (RJ-02): o ano mostrado, os anos com folha e o período do ano.
    ano        => $ano,
    anos       => $anos,
    periodo    => _periodo($series),
    series     => $series     // [],
    categorias => $categorias // [],
    por_fonte  => $por_fonte,
    # #558 (QT-02 da P2): os meses do ano em que o município declarou a
    # folha (quase) só no total da Secretaria: neles a folha da escola não
    # aparece. Só faz sentido quando o painel é da escola.
    # #576 (QH-02 da P5): a data da carga registrada do município e ano (os
    # dados são os da planilha baixada nessa data); sem registro, undef.
    carga_folha => (defined $ano && $siope->{cod_municipio}
      ? EduMaps::BaseAnalise->cargas_folha($dbh)->{"$siope->{cod_municipio}|$ano"}
      : undef),
    # #571 (QI-01 da P3): o salário do magistério da rede inteira no ano,
    # com a folha da Secretaria (vale também no painel da Secretaria).
    # #601 (QC-01 da P2): o código IBGE (7 dígitos) do município, para o
    # link da lista do ano dos abaixo do piso
    municipio_ibge => ($ibge ? "$ibge" : scalar $dbh->selectrow_array(
      'SELECT co_municipio::text FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $cod)),
    salario_rede => $salario_rede,
    # #589 (P1-FL-03): o salário do magistério da escola, na mesma conta da
    # rede (só no painel da escola)
    salario_escola => ($origem eq 'escola' && defined $ano
      ? EduMaps::BaseAnalise->salario_escola($dbh, $cod, $ano) : undef),
    # #567 (P1-FL-01): os docentes do Censo ao lado da folha, e quantos
    # profissionais do magistério do município estão só no total da
    # Secretaria (sem escola). Só no painel da escola.
    ($origem eq 'escola' && defined $ano ? (docentes => $self->_docentes_folha_censo($dbh, $cod, $ano, $siope->{cod_municipio})) : ()),
    meses_secretaria => (defined $ano && $siope->{cod_municipio} && $origem eq 'escola'
      ? ((EduMaps::BaseAnalise->meses_por_lugar($dbh, "$siope->{cod_municipio}")->{"$siope->{cod_municipio}|$ano"} // {})->{secretaria} // [])
      : []),
    # #557 (QT-01 da P2): os meses do ano em que a folha do município veio
    # pela metade (vale para todas as escolas dele).
    meses_incompletos => $incompletos,
    siope      => {
      habilitado     => $siope->{habilitado},
      cod_municipio  => $siope->{cod_municipio},
      ano_inicial    => 2020,
      ano_atual      => DateTime->now->year,
      anos_presentes => $siope->{anos_presentes},
    },
  };
}

# #611 (QE-02 da P2): a folha e o Fundeb. A receita do Fundeb do município
# é a do DCA (SICONFI, Anexo I-C: Fundeb + complementação da União, receita
# bruta realizada), anual: o DCA de um ano sai até 30/4 do ano seguinte.
# - Ano com DCA: a parte da receita paga na remuneração pela parcela de 70%
#   (como o município declara ao SIOPE) e a parte com a adequação ao piso
#   (#605, em 13 salários) somada.
# - Ano sem DCA: só a adequação, medida contra a receita do último ano com
#   DCA (referencia = 1, o texto diz o ano).
# Não é a verificação legal (despesa liquidada, base da lei sem o VAAR).
# #618 (QG-01 da P5): com mês que veio pela metade, a parte da tela fica
# abaixo da real. Estimativa: cada mês incompleto vale um mês típico da
# parcela de 70% (a mediana dos meses completos, sem dezembro, que tem o
# 13º). Cuiabá 2025: setembro e outubro; 77,8% na tela, ~83% estimado.
# #1024: o resumo da folha da rede para a página do dinheiro do município,
# sem o painel financeiro inteiro. Lê a folha agregada (analytics.mv_folha_mes,
# #947) para os anos, os meses e as fontes; só a contagem das pessoas vai à
# folha bruta. No LXC, o painel inteiro levava 23 s em São Paulo (as
# categorias, as partes da rede e a folha por aluno, que a página não usa).
# Devolve as chaves que o DinheiroMunicipio->resumo_folha lê.
sub folha_resumo_rede ($self, $ibge, $ano = undef) {
  my $dbh  = $self->schema->storage->dbh;
  my $cod6 = substr("$ibge", 0, 6);
  my $anos = [ map { 0 + $_ } @{ $dbh->selectcol_arrayref(
    'SELECT DISTINCT ano FROM analytics.mv_folha_mes WHERE cod6 = ? ORDER BY ano DESC', undef, $cod6) } ];
  return { error => 'ano_sem_folha', anos => $anos } if defined $ano && !grep { $_ == $ano } @$anos;
  $ano //= $anos->[0];
  return { ano => undef, anos => $anos, total_profissionais => 0 } unless defined $ano;

  my $mes = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $cod6, $ano);
    SELECT mes AS m, SUM(f70)::float AS v, SUM(f30)::float AS f30, SUM(fo)::float AS fo, SUM(total)::float AS total
      FROM analytics.mv_folha_mes WHERE cod6 = ? AND ano = ? GROUP BY mes ORDER BY mes
    SQL
  my %f = (fundeb_70 => 0, fundeb_30 => 0, outras => 0, total => 0);
  for my $r (@$mes) {
    $f{fundeb_70} += $r->{v} // 0; $f{fundeb_30} += $r->{f30} // 0;
    $f{outras} += $r->{fo} // 0;   $f{total} += $r->{total} // 0;
  }
  my $por_fonte;
  if ($f{total} > 0) {
    my $resto = $f{total} - $f{fundeb_70} - $f{fundeb_30} - $f{outras};
    $por_fonte = { %f, nao_informado => (abs($resto) < 0.01 ? 0 : 0 + sprintf('%.2f', $resto)) };
  }
  my ($pessoas) = $dbh->selectrow_array(
    'SELECT COUNT(*)::int FROM (SELECT DISTINCT cpf, nome_profissional FROM clean.remuneracao_municipal WHERE cod_municipio::text = ? AND ano = ?) x',
    undef, $cod6, $ano);
  my $salario_rede = EduMaps::BaseAnalise->salario_rede($dbh, $cod6)->{"$cod6|$ano"};
  my $incompletos  = EduMaps::BaseAnalise->meses_incompletos($dbh, $cod6)->{"$cod6|$ano"} // [];
  my $series = [ map { +{ mes_num => $_->{m} } } @$mes ];
  my $fundeb = $self->_folha_fundeb($dbh, $cod6, $ano, $por_fonte, $salario_rede, scalar @$series,
    [ map { $_->{mes} } @$incompletos ], [ map { +{ m => $_->{m}, v => $_->{v} // 0 } } @$mes ]);
  $fundeb->{nota} = $fundeb->{estimada_descartada} ? 'estimativa_acima_100'
    : EduMaps::Model::Redes->fundeb_nota($fundeb->{parte_70}) if $fundeb;
  return {
    ano => $ano, anos => $anos, periodo => _periodo($series), por_fonte => $por_fonte,
    total_profissionais => ($pessoas // 0) + 0, fundeb => $fundeb,
    carga_folha => EduMaps::BaseAnalise->cargas_folha($dbh)->{"$cod6|$ano"},
  };
}

# $mes_f70 (#1024): a parcela de 70% por mês já agregada ({ m, v }); sem
# ela, soma da folha bruta.
sub _folha_fundeb ($self, $dbh, $cod6, $ano, $por_fonte, $salario_rede, $meses, $incompletos = [], $mes_f70 = undef) {
  return undef unless $cod6;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$cod6", $ano);
    SELECT exercicio::int AS ano, SUM(valor)::float AS receita,
           SUM(valor) FILTER (WHERE coluna_receita = '1.7.1.5.00.0.0')::float AS complementacao
      FROM (SELECT DISTINCT ON (codigo_ibge, exercicio, coluna_receita) *
              FROM clean.siconfi_receita
             WHERE tipo_receita = 'fundeb' AND classificacao = 'realizada'
               AND left(codigo_ibge, 6) = ? AND exercicio <= ?
             ORDER BY codigo_ibge, exercicio, coluna_receita, dt_snapshot DESC) r
     GROUP BY 1
     ORDER BY 1 DESC
     LIMIT 1
    SQL
  my $r = $rows->[0];
  return undef unless $r && $r->{receita} && $r->{receita} > 0;

  my ($carregado) = $dbh->selectrow_array(
    "SELECT to_char(retrieved_at, 'YYYY-MM-DD') FROM clean.import_metadata WHERE table_name = 'clean.siconfi_receita#fundeb'");
  my $custo = $salario_rede && $salario_rede->{abaixo_piso_diferenca_mensal}
    ? 0 + sprintf('%.2f', $salario_rede->{abaixo_piso_diferenca_mensal} * 13) : 0;
  my $mesmo = $r->{ano} == $ano;
  my $pago  = $mesmo && $por_fonte ? $por_fonte->{fundeb_70} : undef;
  my $pct   = sub ($v) { defined $v ? 0 + sprintf('%.1f', 100 * $v / $r->{receita}) : undef };

  my ($pago_est, @inc);
  if ($mesmo && defined $pago) {
    my %inc = map { $_ => 1 } @$incompletos;
    my $mes = $mes_f70 ? [ map { +{ %$_ } } @$mes_f70 ] : $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$cod6", $ano);
      SELECT CASE left(mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8 WHEN 'Set' THEN 9
               WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS m,
             COALESCE(SUM(salario_fundeb_max), 0)::float AS v
        FROM clean.remuneracao_municipal
       WHERE cod_municipio::text = ? AND ano = ?
       GROUP BY 1
      SQL
    # #658 (QG-09 da P5): o mês sem registro nenhum (até o último declarado)
    # também entra como mês típico, como na comparação das redes
    my %tem = map { ($_->{m} => 1) } grep { defined $_->{m} } @$mes;
    my ($ult) = sort { $b <=> $a } keys %tem;
    my @ausentes = grep { !$tem{$_} } 1 .. ($ult // 0);
    $inc{$_} = 1 for @ausentes;
    push @$mes, map { +{ m => $_, v => 0 } } @ausentes;
    my @tipicos = sort { $a <=> $b } map { $_->{v} } grep { defined $_->{m} && !$inc{ $_->{m} } && $_->{m} != 12 } @$mes;
    if (@tipicos && %inc) {   # sem mês pela metade nem ausente, sem estimativa
      my $md = @tipicos % 2 ? $tipicos[$#tipicos / 2] : ($tipicos[@tipicos / 2 - 1] + $tipicos[@tipicos / 2]) / 2;
      @inc = sort { $a <=> $b } grep { $inc{$_} } map { $_->{m} } grep { defined $_->{m} } @$mes;
      $pago_est = $pago + List::Util::sum0(map { my $m = $_; my ($x) = grep { ($_->{m} // 0) == $m } @$mes; $md > $x->{v} ? $md - $x->{v} : 0 } @inc);
    }
  }
  # #664 (QG-12 da P5): a estimada acima de 100% com a declarada abaixo:
  # vale a declarada; a estimada fica como descartada
  my $parte_est = $pct->($pago_est);
  my ($m, $desc) = EduMaps::Model::Redes->fundeb_parte($parte_est, $pct->($pago));
  if ($desc) { $pago_est = undef; $parte_est = undef }
  return {
    estimada_descartada => $desc,   # #664
    ano_receita    => $r->{ano},
    referencia     => $mesmo ? 0 : 1,
    receita        => 0 + sprintf('%.2f', $r->{receita}),
    complementacao => 0 + sprintf('%.2f', $r->{complementacao} // 0),
    fonte          => 'SICONFI (Tesouro Nacional), DCA, Anexo I-C: receita bruta realizada do Fundeb e da complementação da União',
    carregado_em   => $carregado,
    meses_folha    => $meses,
    pago_70        => (defined $pago ? 0 + sprintf('%.2f', $pago) : undef),
    parte_70       => $pct->($pago),
    custo_piso_ano => $custo,
    parte_custo_piso => ($custo ? $pct->($custo) : undef),
    parte_70_com_piso => (defined $pago && $custo ? $pct->($pago + $custo) : undef),
    # #618: os meses pela metade e a parte estimada com eles num mês típico
    meses_incompletos => \@inc,
    pago_70_estimado  => (defined $pago_est ? 0 + sprintf('%.2f', $pago_est) : undef),
    parte_70_estimada => $parte_est,
  };
}

# #619 (QG-02 da P5): "o recurso chegou às escolas que mais precisam?". A
# folha de cada escola da rede por aluno, pelo nível socioeconômico (INSE)
# da escola, separando as só de educação infantil (creche custa mais por
# aluno). Só nos meses declarados por escola e completos, levados a 12
# meses; matrículas do Censo do ano (ou o mais recente antes dele). Com
# menos de 6 meses por escola no ano, não calcula e diz por quê.
my $MIN_MESES_POR_ALUNO = 6;
my $MIN_ESCOLAS_NIVEL   = 3;

sub _mediana (@v) {
  my @s = sort { $a <=> $b } @v;
  return undef unless @s;
  return @s % 2 ? $s[$#s / 2] : ($s[@s / 2 - 1] + $s[@s / 2]) / 2;
}

# #619/#622: a folha por aluno de cada escola da rede nos meses dados (por
# escola e completos), levada a 12 meses, com as matrículas do Censo, o
# INSE, se é só de educação infantil e as pessoas da folha (para os
# profissionais por 100 alunos). Devolve (linhas, sem matrícula, ano do Censo).
sub _por_aluno_escolas ($self, $dbh, $cod6, $ano, $meses) {
  my ($ano_censo) = $dbh->selectrow_array(
    'SELECT coalesce(max(nu_ano_censo) FILTER (WHERE nu_ano_censo <= ?), max(nu_ano_censo)) FROM clean.censo_matriculas', undef, $ano);
  return ([], 0, undef) unless $ano_censo;

  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$cod6", $ano, $meses, $ano_censo);
    WITH p AS (
      SELECT cod_inep, cpf, nome_profissional, SUM(salario_total) AS s
        FROM clean.remuneracao_municipal
       WHERE cod_municipio::text = ? AND ano = ? AND cod_inep <> 99999999
         AND (CASE left(mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
                WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8 WHEN 'Set' THEN 9
                WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END) = ANY(?::int[])
       GROUP BY 1, 2, 3
    ), f AS (
      SELECT cod_inep, SUM(s) AS s, COUNT(*) AS pessoas FROM p GROUP BY 1
    ), i AS (
      SELECT DISTINCT ON (id_escola) id_escola, inse_classificacao
        FROM clean.inse ORDER BY id_escola, nu_ano_saeb DESC
    )
    SELECT f.cod_inep::text AS cod_inep, f.s::float AS folha, f.pessoas::int AS pessoas, m.qt_mat_bas::int AS matriculas,
           (coalesce(m.qt_mat_inf, 0) >= m.qt_mat_bas) AS infantil,
           i.inse_classificacao AS nivel,
           (SELECT no_entidade FROM clean.censo_escolas e WHERE e.co_entidade = f.cod_inep
             ORDER BY nu_ano_censo DESC LIMIT 1) AS escola
      FROM f
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = f.cod_inep AND m.nu_ano_censo = ?
      LEFT JOIN i ON i.id_escola = f.cod_inep
    SQL

  my $fator = 12 / @$meses;
  my (@ok, $sem_matricula);
  for my $r (@$rows) {
    if (!$r->{matriculas} || $r->{matriculas} <= 0) { $sem_matricula++; next }
    push @ok, { %$r, por_aluno => $r->{folha} * $fator / $r->{matriculas},
                prof_100 => 100 * $r->{pessoas} / $r->{matriculas} };
  }
  return (\@ok, $sem_matricula // 0, $ano_censo);
}

# #627 (QR-01 da P4): "as escolas que recebem mais por aluno têm IDEB
# maior?". Para cada etapa do IDEB, as escolas da conta (sem as só de
# educação infantil) com o IDEB da edição mais recente da etapa (#631): os pontos, a correlação de
# Pearson, o IDEB médio na metade com menos e na com mais folha por aluno e
# quantas ficaram sem IDEB. Associação, não causa; anos diferentes.
my %ETAPA_IDEB = (fundamental_i => 'anos iniciais', fundamental_ii => 'anos finais', ensino_medio => 'ensino médio');

sub _pearson ($x, $y) {
  my $n = @$x;
  return undef if $n < 3;
  my ($mx, $my) = (List::Util::sum0(@$x) / $n, List::Util::sum0(@$y) / $n);
  my ($sxy, $sxx, $syy) = (0, 0, 0);
  for my $i (0 .. $n - 1) {
    my ($dx, $dy) = ($x->[$i] - $mx, $y->[$i] - $my);
    $sxy += $dx * $dy; $sxx += $dx * $dx; $syy += $dy * $dy;
  }
  return ($sxx > 0 && $syy > 0) ? $sxy / sqrt($sxx * $syy) : undef;
}

sub _folha_e_ideb ($self, $dbh, $ok) {
  my @esc = grep { !$_->{infantil} } @$ok;
  return [] unless @esc;
  my %por = map { $_->{cod_inep} => $_ } @esc;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { 0 + $_ } keys %por ]);
    SELECT DISTINCT ON (id_escola, etapa) id_escola::text AS cod_inep, etapa, ano::int AS ano, ideb_observado::float AS ideb
      FROM clean.ideb_notas_escolas
     WHERE id_escola = ANY(?::bigint[]) AND ideb_observado IS NOT NULL
     ORDER BY id_escola, etapa, ano DESC
    SQL
  # Só a edição mais recente do IDEB de cada etapa: o último IDEB de uma
  # escola pode ser de 2005 (Cuiabá, anos finais) e não se compara ao de 2023.
  my %ult;
  for (@$rows) { $ult{ $_->{etapa} } = $_->{ano} if !defined $ult{ $_->{etapa} } || $_->{ano} > $ult{ $_->{etapa} } }
  my %et;
  push @{ $et{ $_->{etapa} } }, $_ for grep { $_->{ano} == $ult{ $_->{etapa} } } @$rows;
  my @out;
  for my $etapa (grep { $et{$_} } qw(fundamental_i fundamental_ii ensino_medio)) {
    my @p = sort { $a->{por_aluno} <=> $b->{por_aluno} }
            map { my $e = $por{ $_->{cod_inep} }; { cod_inep => $_->{cod_inep}, escola => $e->{escola}, nivel => $e->{nivel},
                    por_aluno => 0 + sprintf('%.0f', $e->{por_aluno}), ideb => $_->{ideb}, ano => $_->{ano} } } @{ $et{$etapa} };
    my $r = _pearson([ map { $_->{por_aluno} } @p ], [ map { $_->{ideb} } @p ]);
    my $md = _mediana(map { $_->{por_aluno} } @p);
    my @menor = map { $_->{ideb} } grep { $_->{por_aluno} < $md } @p;
    my @maior = map { $_->{ideb} } grep { $_->{por_aluno} >= $md } @p;
    my $media = sub (@v) { @v ? 0 + sprintf('%.2f', List::Util::sum0(@v) / @v) : undef };
    push @out, {
      etapa        => $etapa,
      rotulo       => $ETAPA_IDEB{$etapa},
      ano_ideb     => List::Util::max(map { $_->{ano} } @p),
      escolas      => scalar @p,
      sem_ideb     => @esc - @p,
      correlacao   => (defined $r ? 0 + sprintf('%.2f', $r) : undef),
      ideb_metade_menor => $media->(@menor),
      ideb_metade_maior => $media->(@maior),
      pontos       => \@p,
    };
  }
  return \@out;
}

# #631 (P1-FA-02 da P1): por etapa do IDEB em que a escola tem nota, o IDEB
# dela, a mediana das escolas do mesmo nível de INSE (com 3 ou mais) e a da
# rede, e o grupo inteiro para o gráfico com a escola destacada.
sub _ideb_da_escola ($self, $dbh, $ok, $eu) {
  my @out;
  for my $g (@{ $self->_folha_e_ideb($dbh, $ok) }) {
    my ($p) = grep { $_->{cod_inep} eq $eu->{cod_inep} } @{ $g->{pontos} };
    next unless $p;
    my @niv = defined $eu->{nivel} ? map { $_->{ideb} } grep { ($_->{nivel} // '') eq $eu->{nivel} } @{ $g->{pontos} } : ();
    push @out, {
      etapa         => $g->{etapa},
      rotulo        => $g->{rotulo},
      ano           => $p->{ano},
      ideb_escola   => $p->{ideb},
      escolas_nivel => (@niv >= $MIN_ESCOLAS_NIVEL ? scalar @niv : undef),
      mediana_nivel => (@niv >= $MIN_ESCOLAS_NIVEL ? 0 + sprintf('%.2f', _mediana(@niv)) : undef),
      escolas       => $g->{escolas},
      mediana_rede  => 0 + sprintf('%.2f', _mediana(map { $_->{ideb} } @{ $g->{pontos} })),
      grupo         => $g,
    };
  }
  return \@out;
}

# #622 (P1-FA-01 da P1): no painel da escola, a folha por aluno da escola
# contra a mediana das escolas da mesma etapa (e do mesmo INSE, com 3 ou
# mais), a posição (1 = a menor) e os profissionais por 100 alunos, a mesma
# conta do bloco da rede (#619).
sub _folha_por_aluno_escola ($self, $dbh, $cod6, $ano, $meses_escola, $incompletos, $cod_inep) {
  return undef unless $cod6;
  my %inc   = map { $_ => 1 } @{ $incompletos // [] };
  my @meses = grep { !$inc{$_} } @{ $meses_escola // [] };
  return { indisponivel => 'poucos_meses_por_escola', meses => scalar @meses, minimo => $MIN_MESES_POR_ALUNO }
    if @meses < $MIN_MESES_POR_ALUNO;
  my ($ok, undef, $ano_censo) = $self->_por_aluno_escolas($dbh, $cod6, $ano, \@meses);
  return undef unless $ano_censo;
  my ($eu) = grep { $_->{cod_inep} eq "$cod_inep" } @$ok;
  return { indisponivel => 'sem_matricula_ou_folha' } unless $eu;

  my @etapa = sort { $a->{por_aluno} <=> $b->{por_aluno} } grep { !!$_->{infantil} == !!$eu->{infantil} } @$ok;
  my ($pos) = grep { $etapa[$_]{cod_inep} eq "$cod_inep" } 0 .. $#etapa;
  my @nivel = defined $eu->{nivel} ? grep { ($_->{nivel} // '') eq $eu->{nivel} } @etapa : ();
  my $r0 = sub ($v) { defined $v ? 0 + sprintf('%.0f', $v) : undef };
  my $r1 = sub ($v) { defined $v ? 0 + sprintf('%.1f', $v) : undef };
  return {
    ano_censo        => 0 + $ano_censo,
    meses            => [ sort { $a <=> $b } @meses ],
    etapa            => ($eu->{infantil} ? 'infantil' : 'outras'),
    nivel            => $eu->{nivel},
    matriculas       => $eu->{matriculas},
    por_aluno        => $r0->($eu->{por_aluno}),
    escolas_etapa    => scalar @etapa,
    posicao          => $pos + 1,
    mediana_etapa    => $r0->(_mediana(map { $_->{por_aluno} } @etapa)),
    escolas_nivel    => (@nivel >= $MIN_ESCOLAS_NIVEL ? scalar @nivel : undef),
    mediana_nivel    => (@nivel >= $MIN_ESCOLAS_NIVEL ? $r0->(_mediana(map { $_->{por_aluno} } @nivel)) : undef),
    prof_100         => $r1->($eu->{prof_100}),
    prof_100_mediana => $r1->(_mediana(map { $_->{prof_100} } @etapa)),
    # #631 (P1-FA-02): o IDEB da escola contra o das escolas do mesmo INSE e da rede
    ideb             => ($eu->{infantil} ? [] : $self->_ideb_da_escola($dbh, $ok, $eu)),
  };
}

sub _folha_por_aluno ($self, $dbh, $cod6, $ano, $meses_escola, $incompletos) {
  return undef unless $cod6;
  my %inc   = map { $_ => 1 } @{ $incompletos // [] };
  my @meses = grep { !$inc{$_} } @{ $meses_escola // [] };
  return { indisponivel => 'poucos_meses_por_escola', meses => scalar @meses, minimo => $MIN_MESES_POR_ALUNO }
    if @meses < $MIN_MESES_POR_ALUNO;

  my ($ok, $sem_matricula, $ano_censo) = $self->_por_aluno_escolas($dbh, $cod6, $ano, \@meses);
  return undef unless $ano_censo;
  my @ok = @$ok;
  my ($sec) = $dbh->selectrow_array(<<~'SQL', undef, "$cod6", $ano, \@meses);
    SELECT coalesce(sum(salario_total), 0)::float FROM clean.remuneracao_municipal
     WHERE cod_municipio::text = ? AND ano = ? AND cod_inep = 99999999
       AND (CASE left(mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
              WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8 WHEN 'Set' THEN 9
              WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END) = ANY(?::int[])
    SQL

  my $r2 = sub ($v) { defined $v ? 0 + sprintf('%.0f', $v) : undef };
  my $esc = sub ($x) { { cod_inep => $x->{cod_inep}, escola => $x->{escola}, nivel => $x->{nivel}, por_aluno => $r2->($x->{por_aluno}) } };
  my @grupos;
  for my $etapa (qw(outras infantil)) {
    my @e = grep { ($etapa eq 'infantil') == !!$_->{infantil} } @ok;
    next unless @e;
    my %niv;
    push @{ $niv{ $_->{nivel} // 'sem INSE' } }, $_ for @e;
    my @sorted = sort { $a->{por_aluno} <=> $b->{por_aluno} } @e;
    push @grupos, {
      etapa    => $etapa,
      escolas  => scalar @e,
      mediana  => $r2->(_mediana(map { $_->{por_aluno} } @e)),
      menor    => $esc->($sorted[0]),
      maior    => $esc->($sorted[-1]),
      niveis   => [ map { my @v = map { $_->{por_aluno} } @{ $niv{$_} };
                          { nivel => $_, escolas => scalar @v, mediana => $r2->(_mediana(@v)),
                            min => $r2->(List::Util::min(@v)), max => $r2->(List::Util::max(@v)),
                            poucas => (@v < $MIN_ESCOLAS_NIVEL ? \1 : \0) } }
                    sort { ($a eq 'sem INSE') <=> ($b eq 'sem INSE') || $a cmp $b } keys %niv ],
    };
  }
  return {
    ano_censo      => 0 + $ano_censo,
    meses          => [ sort { $a <=> $b } @meses ],
    escolas        => scalar @ok,
    sem_matricula  => $sem_matricula // 0,
    secretaria     => 0 + sprintf('%.2f', $sec // 0),
    grupos         => \@grupos,
    # #627 (QR-01 da P4): a folha por aluno e o IDEB das escolas
    ideb           => $self->_folha_e_ideb($dbh, \@ok),
    # #625 (QV-02 da P6): as escolas por trás das medianas, para conferir na tela
    lista          => [ map { { cod_inep => $_->{cod_inep}, escola => $_->{escola}, nivel => $_->{nivel},
                                etapa => ($_->{infantil} ? 'infantil' : 'outras'), matriculas => $_->{matriculas},
                                por_aluno => $r2->($_->{por_aluno}), prof_100 => 0 + sprintf('%.1f', $_->{prof_100}) } }
                        sort { $a->{por_aluno} <=> $b->{por_aluno} } @ok ],
  };
}

# #567 (P1-FL-01 da P1): folha e Censo lado a lado. A folha conta as pessoas
# do magistério pagas no ano e a média por mês (a mais perto do Censo, que é
# a fotografia de um dia de maio); o Censo, os docentes da educação básica da
# escola no ano mais recente. Do município no ano: os profissionais do
# magistério só no total da Secretaria (99999999), sem nenhuma escola.
sub _docentes_folha_censo ($self, $dbh, $cod, $ano, $cod_mun) {
  my $folha = $dbh->selectrow_hashref(<<~"SQL", undef, $cod, $ano);
    SELECT count(DISTINCT $PESSOA)::int AS ano,
           round(count(*)::numeric / NULLIF(count(DISTINCT left(mes, 3)), 0), 1)::float8 AS por_mes
      FROM (SELECT DISTINCT left(mes, 3) AS mes, cpf, nome_profissional
              FROM clean.remuneracao_municipal
             WHERE cod_inep = ? AND ano = ? AND tipo = 'Profissionais do magistério') x
    SQL
  my $censo = $dbh->selectrow_hashref(
    'SELECT qt_doc_bas::int AS docentes, nu_ano_censo::int AS ano FROM clean.censo_docentes
      WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, $cod);
  my $sec = $cod_mun ? $dbh->selectrow_hashref(q{
    SELECT count(*)::int AS total, (count(*) FILTER (WHERE sec AND NOT esc))::int AS so_secretaria
      FROM (SELECT bool_or(cod_inep = 99999999) AS sec, bool_or(cod_inep <> 99999999) AS esc
              FROM clean.remuneracao_municipal
             WHERE cod_municipio::text = ? AND ano = ? AND tipo = 'Profissionais do magistério'
             GROUP BY cpf, nome_profissional) p
  }, undef, "$cod_mun", $ano) : undef;
  return {
    folha_ano     => ($folha->{ano} // 0) + 0,
    folha_por_mes => $folha->{por_mes},
    censo         => $censo ? { docentes => $censo->{docentes}, ano => $censo->{ano} } : undef,
    municipio     => $sec && $sec->{total} ? {
      magisterio    => $sec->{total},
      so_secretaria => $sec->{so_secretaria},
      # B1: o aviso só com 10% ou mais só na Secretaria
      avisar        => ($sec->{so_secretaria} >= 0.1 * $sec->{total} ? \1 : \0),
    } : undef,
  };
}

# Período coberto pela série de um ano: primeiro e último mês e quantos meses.
sub _periodo ($series) {
  my @m = sort { $a <=> $b } grep { $_ } map { $_->{mes_num} } @{ $series // [] };
  return undef unless @m;
  return { mes_inicial => 0 + $m[0], mes_final => 0 + $m[-1], meses => scalar @m };
}

sub last_payroll_available($self, $params) {
  croak "need cod_inep" unless $params->{cod_inep};
  my $dates = $self->payroll_dates({ cod_inep => $params->{cod_inep} });
  return $dates unless $dates->size > 0;

  my $max = $dates->reduce(sub{$a > $b ? $a : $b});
  return $self->schema->resultset('RemuneracaoMunicipal')->search_rs(
    { 
      cod_inep => $params->{cod_inep},
      ano => $max->year, mes => ucfirst($max->month_name),
    }
  )->as_hash->get_all->each(
    # force numeric values
    sub {
      $_->{salario_base} += 0;
      $_->{salario_total} += 0;
      $_->{salario_fundeb_max} += 0;
      $_->{salario_fundeb_min} += 0;
      $_->{salario_outros} += 0;
    }
  );
}

1;
