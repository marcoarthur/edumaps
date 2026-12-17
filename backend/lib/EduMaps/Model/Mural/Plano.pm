package EduMaps::Model::Mural::Plano;
use Mojo::Base -strict, -signatures;
use utf8;
use EduMaps::Model::Mural;

# #955 (épico #962): ações e metas do plano de gestão no Mural Público.
#
# A ação vai com o título, a situação, o prazo, o plano e o objetivo, o cargo
# ou a função do responsável (nunca o nome, salvo escolha explícita do gestor
# para servidor no exercício da função: MP-04), o resumo público opcional e a
# lista das evidências (o tipo e o título; o texto da nota e da ata não vão).
# Nunca vão: o custo, o fornecedor, o documento fiscal (o dinheiro é o
# demonstrativo do PDDE, #960).
#
# A meta vai com a descrição, o indicador, a linha de base, o alvo, o prazo e
# a última medição (sem a nota da medição).
#
# Plano em rascunho não publica; plano arquivado ou ação apagada: a entrada
# vira histórico (EduMaps::Model::Mural::atualizar).

my %SITUACAO = (nao_iniciada => 'Não iniciada', em_andamento => 'Em andamento',
                concluida => 'Concluída', cancelada => 'Cancelada');
my %SENTIDO  = (aumentar => 'Aumentar', reduzir => 'Reduzir', manter => 'Manter');
my %EVIDENCIA = (ata => 'Ata de reunião', documento => 'Documento', nota => 'Registro de acompanhamento');

my $RASCUNHO = 'O plano ainda está em rascunho: coloque-o em vigor antes de publicar.';

sub _num ($v) { defined $v ? 0 + $v : undef }

sub _evidencias ($dbh, $col, $id) {
  my $rows = $dbh->selectall_arrayref(
    "SELECT tipo, origem_titulo FROM clean.planos_evidencias WHERE $col = ? ORDER BY created_at, id",
    { Slice => {} }, $id);
  return [ map {
    +{ tipo => $EVIDENCIA{ $_->{tipo} } // $_->{tipo},
       ($_->{tipo} ne 'nota' && defined $_->{origem_titulo} ? (titulo => $_->{origem_titulo}) : ()) }
  } @$rows ];
}

# A ação, se for desta escola e o plano não estiver arquivado.
sub _acao ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep);
    SELECT a.id, a.descricao, a.situacao, a.prazo::text AS prazo,
           to_char(a.concluida_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS concluida_em,
           a.responsavel, o.titulo AS objetivo, p.titulo AS plano, p.situacao AS plano_situacao,
           m.descricao AS meta, mp.responsavel_cargo, mp.mostrar_nome, mp.resumo_publico
      FROM clean.planos_acoes a
      JOIN clean.planos_objetivos o ON o.id = a.objetivo_id
      JOIN clean.planos_gestao p    ON p.id = o.plano_id
      LEFT JOIN clean.planos_metas m ON m.id = a.meta_id
      LEFT JOIN clean.mural_acao_publica mp ON mp.acao_id = a.id
     WHERE a.id = ? AND p.cod_inep = ? AND p.arquivado_em IS NULL
    SQL
}

sub projetar_acao ($dbh, $inep, $id) {
  my $a = _acao($dbh, $inep, $id) or return undef;
  my $resp;
  if (defined $a->{responsavel_cargo}) {
    $resp = ($a->{mostrar_nome} && defined $a->{responsavel} && length $a->{responsavel})
      ? "$a->{responsavel} ($a->{responsavel_cargo})" : $a->{responsavel_cargo};
  }
  return {
    titulo     => $a->{descricao},
    situacao   => $SITUACAO{ $a->{situacao} } // $a->{situacao},
    prazo      => $a->{prazo},
    ($a->{concluida_em} ? (concluida_em => $a->{concluida_em}) : ()),
    plano      => $a->{plano},
    objetivo   => $a->{objetivo},
    (defined $a->{meta} ? (meta => $a->{meta}) : ()),
    (defined $resp ? (responsavel => $resp) : ()),
    (defined $a->{resumo_publico} ? (resumo => $a->{resumo_publico}) : ()),
    evidencias => _evidencias($dbh, 'acao_id', $a->{id}),
  };
}

sub _meta ($dbh, $inep, $id) {
  return undef unless defined $id && $id =~ /^\d+$/;
  $dbh->selectrow_hashref(<<~'SQL', undef, $id, $inep);
    SELECT m.id, m.descricao, m.unidade, m.sentido, m.linha_base, m.alvo, m.prazo::text AS prazo,
           c.rotulo AS indicador, c.fonte AS indicador_fonte,
           o.titulo AS objetivo, p.titulo AS plano, p.situacao AS plano_situacao
      FROM clean.planos_metas m
      JOIN clean.planos_objetivos o ON o.id = m.objetivo_id
      JOIN clean.planos_gestao p    ON p.id = o.plano_id
      LEFT JOIN analytics.indicadores_meta_catalogo c ON c.codigo = m.indicador_codigo
     WHERE m.id = ? AND p.cod_inep = ? AND p.arquivado_em IS NULL
    SQL
}

sub projetar_meta ($dbh, $inep, $id) {
  my $m = _meta($dbh, $inep, $id) or return undef;
  my $u = $dbh->selectrow_hashref(<<~'SQL', undef, $m->{id});
    SELECT valor, origem, COALESCE(ano_ref::text, data_ref::text) AS referencia
      FROM clean.planos_metas_medicoes WHERE meta_id = ?
     ORDER BY data_ref DESC, id DESC LIMIT 1
    SQL
  return {
    titulo     => $m->{descricao},
    indicador  => (defined $m->{indicador} ? "$m->{indicador} ($m->{indicador_fonte})" : 'Meta da própria escola'),
    (defined $m->{unidade} ? (unidade => $m->{unidade}) : ()),
    sentido    => $SENTIDO{ $m->{sentido} } // $m->{sentido},
    linha_base => _num($m->{linha_base}),
    alvo       => _num($m->{alvo}),
    prazo      => $m->{prazo},
    plano      => $m->{plano},
    objetivo   => $m->{objetivo},
    ultima_medicao => ($u ? { valor => 0 + $u->{valor}, referencia => $u->{referencia},
                              origem => ($u->{origem} eq 'oficial' ? 'dado oficial' : 'medição da escola') } : undef),
  };
}

sub _contar ($dbh, $inep, $tabela) {
  my ($n) = $dbh->selectrow_array(<<~"SQL", undef, $inep);
    SELECT count(*) FROM clean.$tabela x
      JOIN clean.planos_objetivos o ON o.id = x.objetivo_id
      JOIN clean.planos_gestao p    ON p.id = o.plano_id
     WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND p.situacao <> 'rascunho'
    SQL
  return $n;
}

sub _campos_ler ($dbh, $inep, $id) {
  my $a = _acao($dbh, $inep, $id) or return {};
  return { responsavel => $a->{responsavel}, responsavel_cargo => $a->{responsavel_cargo},
           mostrar_nome => ($a->{mostrar_nome} ? \1 : \0), resumo_publico => $a->{resumo_publico} };
}

sub _texto ($v) {
  return undef unless defined $v && !ref $v;
  $v =~ s/^\s+|\s+$//g;
  return length $v ? $v : undef;
}

sub _campos_salvar ($dbh, $inep, $id, $d) {
  my $cargo  = _texto($d->{responsavel_cargo});
  my $resumo = _texto($d->{resumo_publico});
  my $nome   = $d->{mostrar_nome} && !(ref $d->{mostrar_nome} && !${ $d->{mostrar_nome} }) ? 1 : 0;
  return 'O cargo ou a função tem de 2 a 80 caracteres.' if defined $cargo && (length $cargo < 2 || length $cargo > 80);
  return 'O resumo público tem até 280 caracteres.' if defined $resumo && length $resumo > 280;
  return 'Para mostrar o nome, informe também o cargo ou a função.' if $nome && !defined $cargo;
  $dbh->do(<<~'SQL', undef, $id, $cargo, $nome ? 1 : 0, $resumo);
    INSERT INTO clean.mural_acao_publica (acao_id, responsavel_cargo, mostrar_nome, resumo_publico)
    VALUES (?, ?, ?::int::boolean, ?)
    ON CONFLICT (acao_id) DO UPDATE
       SET responsavel_cargo = EXCLUDED.responsavel_cargo, mostrar_nome = EXCLUDED.mostrar_nome,
           resumo_publico = EXCLUDED.resumo_publico, atualizado_em = now()
    SQL
  return undef;
}

EduMaps::Model::Mural->registrar_tipo('acao',
  rotulo     => 'Ação do plano',
  projetar   => \&projetar_acao,
  publicavel => sub ($dbh, $inep, $id, $proj) { (_acao($dbh, $inep, $id) // {})->{plano_situacao} eq 'rascunho' ? $RASCUNHO : undef },
  total      => sub ($dbh, $inep) { _contar($dbh, $inep, 'planos_acoes') },
  campos     => { ler => \&_campos_ler, salvar => \&_campos_salvar },
);

EduMaps::Model::Mural->registrar_tipo('meta',
  rotulo     => 'Meta do plano',
  projetar   => \&projetar_meta,
  publicavel => sub ($dbh, $inep, $id, $proj) { (_meta($dbh, $inep, $id) // {})->{plano_situacao} eq 'rascunho' ? $RASCUNHO : undef },
  total      => sub ($dbh, $inep) { _contar($dbh, $inep, 'planos_metas') },
);

1;
