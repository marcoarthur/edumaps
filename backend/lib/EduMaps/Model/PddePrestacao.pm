package EduMaps::Model::PddePrestacao;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0);
use Text::CSV;
use Digest::SHA ();

# #717 (épico #712): a prestação de contas assistida do PDDE, por exercício.
#
#   * o calendário: os prazos que a REDE define (clean.rede_pdde_prazos). O FNDE
#     delegou à EEx o prazo da prestação de contas da UEx (Comunicado 72/2021);
#     sem prazo informado, a tela diz isso e nada alerta;
#   * o checklist: a execução registrada, os comprovantes, os dados do
#     pagamento, a ata do conselho e o saldo estimado;
#   * a adimplência: a situação do exercício por programa e a pendência atual
#     (PDDE Info, com a data da carga);
#   * o relatório no formato mais próximo do demonstrativo do FNDE, sem
#     prometer que é o oficial. O EduMaps não envia nada ao FNDE.

# #762 (DE-05): o texto da prestação de contas do PDDE Info diz de quem é a
# pendência: "UEx: Há pendência… | EEx/EM: Não foi identificada pendência…".
# A da UEx é da associação da escola; a da EEx/EM, da própria prefeitura ou
# secretaria. Devolve { uex, eex, alguma } com 1, 0 ou undef ("informação
# indisponível" ou trecho ausente). Texto sem o dono: só "alguma".
sub pendencia_partes ($class, $texto) {
  my %p = (uex => undef, eex => undef, alguma => 0);
  return \%p unless defined $texto;
  my $achou;
  for my $parte (split /\s*\|\s*|\n/, $texto) {
    my ($quem, $txt) = $parte =~ m{^\s*(UEx|EEx(?:/EM)?)\s*:\s*(.*?)\s*$}i or next;
    $achou = 1;
    $p{ lc($quem) eq 'uex' ? 'uex' : 'eex' } =
      $txt =~ /h[áa] pend/i ? 1 : $txt =~ /n[ãa]o foi identificada pend/i ? 0 : undef;
  }
  $p{alguma} = $achou ? (($p{uex} || $p{eex}) ? 1 : 0) : ($texto =~ /h[áa] pend/i ? 1 : 0);
  return \%p;
}

# Os textos das pendências, com o exercício consultado (o ano do registro).
sub _pendencias ($class, $dbh, $ineps) {
  return {} unless @$ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ineps);
    SELECT DISTINCT ON (codigo_inep) codigo_inep, pc_texto, ano
      FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?) AND pc_texto IS NOT NULL
     ORDER BY codigo_inep, ano DESC, carregado_em DESC
    SQL
  return { map { ($_->{codigo_inep} => { %{ $class->pendencia_partes($_->{pc_texto}) }, exercicio => 0 + $_->{ano} }) } @$rows };
}

sub _b ($v) { defined $v ? ($v ? \1 : \0) : undef }

# #788 (DT-01): o PDDE devido e o pago no exercício da pendência, pelo dono
# dela. O FNDE publica o valor devido a cada escola ("Vl Final Devido Total")
# e o pago; a tela mostra a coincidência entre a pendência e a falta de
# pagamento, sem afirmar causa (o FNDE não publica o motivo de cada retenção).
our $METODO_RETIDO = 'pdde-retido-v1';
# o histórico publicado em /fontes; a primeira linha é a atual
our @HISTORICO = (
  { versao => 'pdde-retido-v1', data => '2026-12-07', mudou => 'O PDDE devido e o pago a cada escola no exercício da pendência (o exercício consultado no PDDE Info), somados por dono da pendência: sem pendência, só da escola (UEx) e da prefeitura (EEx/EM; a escola com as duas conta aqui). Escola sem registro no PDDE Info fica fora da conta (#788).' },
);
our $AVISO_RETIDO = 'O FNDE não publica o motivo de cada pagamento retido: a tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.';
my @DONOS = ([sem => 'sem pendência'], [uex => 'pendência só da escola (UEx)'], [eex => 'pendência da prefeitura (EEx/EM)']);

# O devido e o pago de cada escola no exercício da pendência dela (o de $p,
# de _pendencias): { inep => { devido, pago } }. Escola sem registro: ausente.
sub _valores ($class, $dbh, $p) {
  my @ineps = grep { defined $p->{$_}{exercicio} } keys %$p;
  return {} unless @ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@ineps, [ map { $p->{$_}{exercicio} } @ineps ]);
    SELECT r.codigo_inep, sum(r.final_devido)::float8 AS devido, sum(COALESCE(r.pago_total, 0))::float8 AS pago
      FROM clean.pdde_fnde_repasse r
      JOIN unnest(?::bigint[], ?::int[]) AS q(inep, ano) ON q.inep = r.codigo_inep AND q.ano = r.ano
     GROUP BY 1
    SQL
  return { map { ($_->{codigo_inep} => { devido => 0 + ($_->{devido} // 0), pago => 0 + $_->{pago} }) } @$rows };
}

sub _dono ($pp) { $pp->{eex} ? 'eex' : $pp->{uex} ? 'uex' : 'sem' }

# As três linhas (sem pendência, UEx, EEx/EM) das escolas $ineps com registro.
sub retido_por_dono ($class, $dbh, $ineps, $p = undef) {
  $p //= $class->_pendencias($dbh, $ineps);
  my %sel = map { ($_ => $p->{$_}) } grep { $p->{$_} } @$ineps;
  my $v = $class->_valores($dbh, \%sel);
  my %l = map { ($_->[0] => { dono => $_->[0], rotulo => $_->[1], escolas => 0, devido => 0, pago => 0, sem_pagar => 0, escolas_sem_pagamento => 0 }) } @DONOS;
  my %ex;
  for my $i (keys %sel) {
    my $x = $v->{$i} or next;
    my $r = $l{ _dono($sel{$i}) };
    $ex{ $sel{$i}{exercicio} } = 1;
    $r->{escolas}++;
    $r->{devido} += $x->{devido};
    $r->{pago}   += $x->{pago};
    $r->{escolas_sem_pagamento}++ if $x->{devido} > 0 && $x->{pago} <= 0;
  }
  $_->{sem_pagar} = $_->{devido} > $_->{pago} ? $_->{devido} - $_->{pago} : 0 for values %l;
  return { linhas => [ map { $l{ $_->[0] } } @DONOS ], exercicios => [ sort { $b <=> $a } map { 0 + $_ } keys %ex ],
           metodo => $METODO_RETIDO, aviso => $AVISO_RETIDO, por_escola => $v };
}

# #797 (DU-01 da P5/P6/P2): as prefeituras da UF com escolas municipais com
# pendência da prefeitura (EEx/EM) no PDDE Info, com o devido e o pago no
# exercício da pendência de cada escola (a regra pdde-retido-v1: os mesmos
# números da página do município), na ordem do valor sem pagar; o sem pagar
# das escolas com pendência só da escola (UEx), de contexto (na rede e o
# total da UF no resumo); e a linha do país.
# As escolas: municipais em funcionamento no Censo mais recente da UF (as de
# Redes->redes_municipais_uf). { uf, porte, exercicios, metodo, aviso,
# resumo, pais, redes => [...] }.
sub _soma_retido ($class, $p, $v, $ineps) {
  my %r = (escolas => 0, devido => 0, pago => 0, escolas_sem_pagamento => 0, uex_escolas => 0, uex_devido => 0, uex_pago => 0);
  for my $i (@$ineps) {
    my $pp = $p->{$i} or next;
    my $x  = $v->{$i} or next;
    my $d  = _dono($pp);
    if ($d eq 'eex') {
      $r{escolas}++; $r{devido} += $x->{devido}; $r{pago} += $x->{pago};
      $r{escolas_sem_pagamento}++ if $x->{devido} > 0 && $x->{pago} <= 0;
    } elsif ($d eq 'uex') {
      $r{uex_escolas}++; $r{uex_devido} += $x->{devido}; $r{uex_pago} += $x->{pago};
    }
  }
  $r{sem_pagar}     = $r{devido} > $r{pago} ? $r{devido} - $r{pago} : 0;
  $r{uex_sem_pagar} = $r{uex_devido} > $r{uex_pago} ? $r{uex_devido} - $r{uex_pago} : 0;
  delete @r{qw(uex_devido uex_pago)};
  return \%r;
}

sub retido_uf ($class, $dbh, $uf, %o) {
  require EduMaps::Model::Redes;
  my ($censo, $redes) = EduMaps::Model::Redes->redes_municipais_uf($dbh, $uf);
  my %rede = map { ($_->{codigo_ibge} => $_) } @$redes;
  my $esc = defined $censo ? $dbh->selectall_arrayref(
    'SELECT co_entidade::bigint, co_municipio::text FROM clean.censo_escolas
      WHERE nu_ano_censo = ? AND sg_uf = ? AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1', undef, $censo, $uf) : [];
  my %por_mun;
  push @{ $por_mun{ $_->[1] } }, $_->[0] for @$esc;
  my $p = $class->_pendencias($dbh, [ map { $_->[0] } @$esc ]);
  my %sel = map { ($_ => $p->{$_}) } grep { $p->{$_}{eex} || $p->{$_}{uex} } keys %$p;
  my $v = $class->_valores($dbh, \%sel);
  my %ex = map { ($sel{$_}{exercicio} => 1) } grep { $v->{$_} } keys %sel;
  my (@linhas, %uex);
  for my $c (sort keys %por_mun) {
    my $r = $rede{$c} or next;
    next if defined $o{porte} && ($r->{porte} // '') ne $o{porte};
    my $s = $class->_soma_retido(\%sel, $v, $por_mun{$c});
    # a pendência só da escola (UEx) cai quase sempre em outras redes: o total da UF vai no resumo
    if ($s->{uex_escolas}) { $uex{escolas} += $s->{uex_escolas}; $uex{sem_pagar} += $s->{uex_sem_pagar}; $uex{prefeituras}++ }
    next unless $s->{escolas};
    push @linhas, { codigo_ibge => $c, municipio => $r->{municipio}, porte => $r->{porte}, escolas_rede => $r->{escolas}, %$s };
  }
  @linhas = sort { $b->{sem_pagar} <=> $a->{sem_pagar} || $b->{escolas} <=> $a->{escolas} || $a->{municipio} cmp $b->{municipio} } @linhas;
  my %res = (prefeituras => scalar @linhas, map { my $k = $_; ($k => sum0(map { $_->{$k} } @linhas)) } qw(escolas devido pago sem_pagar escolas_sem_pagamento));
  $res{uex} = { escolas => $uex{escolas} // 0, sem_pagar => $uex{sem_pagar} // 0, redes => $uex{prefeituras} // 0 };
  return { uf => $uf, porte => $o{porte}, ano_censo => (defined $censo ? 0 + $censo : undef),
           exercicios => [ sort { $b <=> $a } map { 0 + $_ } keys %ex ], metodo => $METODO_RETIDO, aviso => $AVISO_RETIDO,
           resumo => \%res, pais => $class->retido_pais($dbh), redes => \@linhas };
}

# A linha do país (sem o filtro de porte), com cache de 10 min no processo:
# o pré-filtro em SQL (o registro mais recente de cada escola municipal com o
# texto de pendência da EEx) evita ler as 107 mil escolas; a regra que decide
# continua a de pendencia_partes.
our %CACHE_PAIS;
our $CACHE_PAIS_TTL = 600;
sub retido_pais ($class, $dbh) {
  my $c = $CACHE_PAIS{x};
  return $c->[1] if $c && time - $c->[0] < $CACHE_PAIS_TTL;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} });
    WITH e AS (
      SELECT co_entidade::bigint AS inep, co_municipio::text AS mun FROM clean.censo_escolas
       WHERE nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas)
         AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1),
    u AS (
      SELECT DISTINCT ON (r.codigo_inep) r.codigo_inep, r.pc_texto, r.ano, e.mun
        FROM clean.pdde_fnde_repasse r JOIN e ON e.inep = r.codigo_inep
       WHERE r.pc_texto IS NOT NULL
       ORDER BY r.codigo_inep, r.ano DESC, r.carregado_em DESC)
    SELECT codigo_inep, pc_texto, ano, mun FROM u WHERE pc_texto ~* 'EEx[^|]*h[áa] pend'
    SQL
  my (%p, %mun);
  for my $r (@$rows) {
    my $pp = $class->pendencia_partes($r->{pc_texto});
    next unless $pp->{eex};
    $p{ $r->{codigo_inep} } = { %$pp, exercicio => 0 + $r->{ano} };
    $mun{ $r->{codigo_inep} } = $r->{mun};
  }
  my $v = $class->_valores($dbh, \%p);
  my $s = $class->_soma_retido(\%p, $v, [ keys %p ]);
  my %pref = map { ($mun{$_} => 1) } grep { $v->{$_} } keys %p;
  my $out = { prefeituras => scalar keys %pref, map { ($_ => $s->{$_}) } qw(escolas devido pago sem_pagar escolas_sem_pagamento) };
  $CACHE_PAIS{x} = [ time, $out ];
  return $out;
}

our $AVISO = 'O EduMaps não envia nada ao FNDE: o relatório é um apoio para a UEx preencher a prestação de contas no sistema oficial.';
our $VENCE_EM_BREVE = 30;    # dias

my %ROTULO_PROGRAMA = (PDDE => 'PDDE Básico', 'PDDE EQUIDADE' => 'PDDE Equidade', 'PDDE QUALIDADE' => 'PDDE Qualidade');

sub _escola ($class, $dbh, $inep) {
  return $dbh->selectrow_hashref(<<~'SQL', undef, 0 + $inep);
    SELECT co_entidade AS codigo_inep, no_entidade AS nome, tp_dependencia, co_municipio, no_municipio, sg_uf
      FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
}

sub prazos ($class, $dbh, $dep, $mun, $ano) {
  return $dbh->selectrow_hashref(<<~'SQL', undef, $dep, $mun, $ano);
    SELECT prazo_execucao::text AS prazo_execucao, prazo_prestacao::text AS prazo_prestacao,
           to_char(definido_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS definido_em
      FROM clean.rede_pdde_prazos WHERE tp_dependencia = ? AND co_municipio = ? AND ano = ?
    SQL
}

# As ações PDDE dos planos não arquivados, sem as canceladas, do exercício
# (prazo ou execução no ano), com as evidências.
sub _acoes ($class, $dbh, $inep, $ano) {
  my $acoes = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, "$ano", "$ano");
    SELECT a.id, p.id AS plano_id, p.titulo AS plano, a.descricao, a.situacao,
           a.custo_previsto::float8 AS custo_previsto, a.custo_executado::float8 AS custo_executado,
           a.executado_em::text AS executado_em, a.prazo::text AS prazo,
           a.documento_fiscal, a.fornecedor_cnpj, a.fornecedor_nome, a.natureza
      FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
     WHERE p.cod_inep = ? AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
       AND (to_char(a.prazo, 'YYYY') = ? OR to_char(a.executado_em, 'YYYY') = ?)
     ORDER BY a.executado_em NULLS LAST, a.prazo NULLS LAST, a.id
    SQL
  return [] unless @$acoes;
  my $ev = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { $_->{id} } @$acoes ]);
    SELECT e.acao_id, e.tipo, r.titulo AS reuniao, to_char(r.quando AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') AS reuniao_em,
           e.origem_titulo
      FROM clean.planos_evidencias e LEFT JOIN clean.reunioes r ON r.id = e.reuniao_id
     WHERE e.acao_id = ANY(?)
    SQL
  my %por;
  push @{ $por{ $_->{acao_id} } }, $_ for @$ev;
  for my $a (@$acoes) {
    my @e = @{ $por{ $a->{id} } // [] };
    $a->{n_comprovantes} = scalar grep { $_->{tipo} eq 'documento' || $_->{tipo} eq 'nota' } @e;
    $a->{atas} = [ map { +{ titulo => $_->{reuniao} // $_->{origem_titulo}, em => $_->{reuniao_em} } } grep { $_->{tipo} eq 'ata' } @e ];
    $a->{executada} = (defined $a->{custo_executado} && defined $a->{executado_em}) ? 1 : 0;
    $a->{dados_pagamento} = ($a->{documento_fiscal} && $a->{fornecedor_cnpj} && $a->{natureza}) ? 1 : 0;
  }
  return $acoes;
}

sub _recebido ($class, $dbh, $inep, $ano) {
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, "$ano");
    SELECT ano_mes, sum(valor)::float8 AS valor FROM analytics.pdde_escola_mes
     WHERE codigo_inep = ? AND left(ano_mes, 4) = ? GROUP BY 1 ORDER BY 1
    SQL
  return { total => 0 + sprintf('%.2f', sum0(map { $_->{valor} } @$rows)), meses => $rows, ligada => scalar(@$rows) ? 1 : 0 };
}

# A adimplência: a situação do exercício por programa e a pendência atual.
sub adimplencia ($class, $dbh, $inep, $ano) {
  my $sit = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep, $ano);
    SELECT programa, situacao_uex, suspensao_uex, situacao_eex, suspensao_eex, nome_eex,
           valor_previsto::float8 AS valor_previsto
      FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ? AND ano = ? ORDER BY programa
    SQL
  for my $x (@$sit) {
    $x->{programa_rotulo} = $ROTULO_PROGRAMA{ uc $x->{programa} } // $x->{programa};
    for my $k (qw(suspensao_uex suspensao_eex)) { $x->{$k} = defined $x->{$k} ? ($x->{$k} ? \1 : \0) : undef }
  }
  my ($pc, $cad, $ano_pc) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $inep);
    SELECT pc_texto, cadastro_texto, ano FROM clean.pdde_fnde_repasse
     WHERE codigo_inep = ? AND (pc_texto IS NOT NULL OR cadastro_texto IS NOT NULL)
     ORDER BY ano DESC, carregado_em DESC LIMIT 1
    SQL
  my ($carga) = $dbh->selectrow_array(<<~'SQL');
    SELECT to_char(max(import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD') FROM clean.import_metadata
     WHERE table_name IN ('clean.pdde_fnde_prestacao', 'clean.pdde_fnde_repasse')
    SQL
  my $pp = $class->pendencia_partes($pc);   # #762
  my @pend = defined $pc ? grep { length } map { s/^\s+|\s+$//gr } split /\n/, $pc : ();
  return {
    fonte       => (@$sit || defined $pc) ? \1 : \0,
    situacao    => $sit,
    inadimplente => (grep { ($_->{situacao_uex} // '') =~ /inadimpl/i } @$sit) ? \1 : \0,
    suspensao   => (grep { $_->{suspensao_uex} && ${ $_->{suspensao_uex} } } @$sit) ? \1 : \0,
    pendencia_atual => \@pend,
    tem_pendencia   => (grep { /h[áa] pend/i } @pend) ? \1 : \0,
    # #762: de quem é a pendência e de que exercício
    pendencia_uex   => _b($pp->{uex}),
    pendencia_eex   => _b($pp->{eex}),
    pendencia_exercicio => defined $ano_pc ? 0 + $ano_pc : undef,
    cadastro    => $cad,
    pendencia_ano_relatorio => $ano_pc,
    data_carga  => $carga,
    nota        => 'A situação do exercício e a pendência de hoje são retratos diferentes do FNDE; os dois aparecem com o seu rótulo.',
  };
}

sub _anos ($class, $dbh, $inep) {
  return $dbh->selectcol_arrayref(<<~'SQL', undef, 0 + $inep, 0 + $inep);
    SELECT DISTINCT a FROM (
      SELECT left(ano_mes, 4)::int AS a FROM analytics.pdde_escola_mes WHERE codigo_inep = ?
      UNION SELECT ano FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ?
    ) x ORDER BY 1
    SQL
}

sub prestacao ($class, $dbh, $inep, $ano = undef, $hoje = undef) {
  my $esc = $class->_escola($dbh, $inep) // return undef;
  my $anos = $class->_anos($dbh, $inep);
  $ano //= $anos->[-1] // ((localtime)[5] + 1900);
  ($hoje) = $dbh->selectrow_array(q{SELECT COALESCE(?::date, (now() AT TIME ZONE 'America/Sao_Paulo')::date)::text}, undef, $hoje);

  my $pz = $class->prazos($dbh, $esc->{tp_dependencia}, $esc->{co_municipio}, $ano);
  my %cal = (informado => $pz ? \1 : \0, prazo_execucao => $pz && $pz->{prazo_execucao}, prazo_prestacao => $pz && $pz->{prazo_prestacao},
             definido_em => $pz && $pz->{definido_em});
  if ($pz && $pz->{prazo_prestacao}) {
    my ($dias) = $dbh->selectrow_array('SELECT (?::date - ?::date)', undef, $pz->{prazo_prestacao}, $hoje);
    $cal{dias_para_prestacao} = 0 + $dias;
    $cal{situacao} = $dias < 0 ? 'vencido' : $dias <= $VENCE_EM_BREVE ? 'vence_em_breve' : 'no_prazo';
  }
  else { $cal{situacao} = 'nao_informado' }

  my $rec   = $class->_recebido($dbh, $inep, $ano);
  my $acoes = $class->_acoes($dbh, $inep, $ano);
  my @exec  = grep { $_->{executada} } @$acoes;
  my $executado = 0 + sprintf('%.2f', sum0(map { $_->{custo_executado} } grep { substr($_->{executado_em}, 0, 4) eq $ano } @exec));
  my @atas = map { @{ $_->{atas} } } @$acoes;
  my %vista;
  @atas = grep { !$vista{ ($_->{titulo} // '') . ($_->{em} // '') }++ } @atas;

  my @check = (
    { item => 'execucao', rotulo => 'Execução registrada nas ações PDDE',
      ok => (@$acoes && @exec == @$acoes) ? \1 : \0, total => scalar @$acoes, feitos => scalar @exec,
      detalhe => @$acoes ? sprintf('%d de %d ações PDDE do ano com o valor e a data da execução.', scalar @exec, scalar @$acoes)
                         : 'Nenhuma ação com a fonte PDDE no plano de gestão para este ano.' },
    { item => 'comprovantes', rotulo => 'Notas e comprovantes anexados',
      ok => (@exec && !grep { !$_->{n_comprovantes} } @exec) ? \1 : \0, total => scalar @exec,
      feitos => scalar(grep { $_->{n_comprovantes} } @exec),
      detalhe => sprintf('%d de %d ações executadas com nota ou documento anexado como evidência.', scalar(grep { $_->{n_comprovantes} } @exec), scalar @exec) },
    { item => 'pagamentos', rotulo => 'Dados do pagamento (documento fiscal, CNPJ do fornecedor e natureza)',
      ok => (@exec && !grep { !$_->{dados_pagamento} } @exec) ? \1 : \0, total => scalar @exec,
      feitos => scalar(grep { $_->{dados_pagamento} } @exec),
      detalhe => sprintf('%d de %d ações executadas com o documento fiscal, o CNPJ do fornecedor e a natureza.', scalar(grep { $_->{dados_pagamento} } @exec), scalar @exec) },
    { item => 'ata', rotulo => 'Ata de aprovação do conselho escolar',
      ok => @atas ? \1 : \0, total => 1, feitos => @atas ? 1 : 0,
      detalhe => @atas ? 'Ata ligada a uma ação PDDE: ' . join('; ', map { ($_->{titulo} // 'ata') . ($_->{em} ? " ($_->{em})" : '') } @atas) . '.'
                       : 'Nenhuma ata ligada às ações PDDE do ano. Ligue a ata da reunião do conselho como evidência de uma ação PDDE.' },
    { item => 'saldo', rotulo => 'Saldo estimado a reprogramar ou devolver',
      ok => $rec->{ligada} ? \1 : \0, total => 1, feitos => $rec->{ligada} ? 1 : 0,
      valor => $rec->{ligada} ? 0 + sprintf('%.2f', $rec->{total} - $executado) : undef,
      detalhe => $rec->{ligada}
        ? 'O recebido do ano menos o executado registrado. Quem decide entre reprogramar e devolver é a EEx ou o FNDE; não é o saldo bancário.'
        : 'Sem UEx ligada à escola, não há recebido para calcular o saldo.' },
  );

  return {
    codigo_inep => 0 + $inep,
    escola      => $esc->{nome},
    ano         => 0 + $ano,
    anos        => $anos,
    calendario  => \%cal,
    recebido    => $rec,
    executado   => $executado,
    checklist   => \@check,
    completo    => (grep { !${ $_->{ok} } } @check) ? \0 : \1,
    acoes       => [ map { +{ %$_, executada => $_->{executada} ? \1 : \0, dados_pagamento => $_->{dados_pagamento} ? \1 : \0 } } @$acoes ],
    adimplencia => $class->adimplencia($dbh, $inep, $ano),
    aviso       => $AVISO,
  };
}

# O relatório: o demonstrativo da receita e da despesa e a relação de
# pagamentos, no formato mais próximo do pedido pelo FNDE.
sub relatorio ($class, $dbh, $inep, $ano) {
  my $p = $class->prestacao($dbh, $inep, $ano) // return undef;
  my @pag = grep { ${ $_->{executada} } && substr($_->{executado_em}, 0, 4) eq $ano } @{ $p->{acoes} };
  my %nat;
  $nat{ $_->{natureza} // 'nao_informada' } += $_->{custo_executado} for @pag;
  return {
    %$p,
    demonstrativo => {
      saldo_anterior   => undef,    # a preencher (o EduMaps não tem o extrato)
      recebido         => $p->{recebido}{total},
      rendimentos      => undef,    # a preencher
      despesa_custeio  => 0 + sprintf('%.2f', $nat{custeio} // 0),
      despesa_capital  => 0 + sprintf('%.2f', $nat{capital} // 0),
      despesa_sem_natureza => 0 + sprintf('%.2f', $nat{nao_informada} // 0),
      despesa_total    => $p->{executado},
      saldo_estimado   => $p->{recebido}{ligada} ? 0 + sprintf('%.2f', $p->{recebido}{total} - $p->{executado}) : undef,
    },
    pagamentos => [ map { +{
      data => $_->{executado_em}, documento_fiscal => $_->{documento_fiscal}, fornecedor_cnpj => $_->{fornecedor_cnpj},
      fornecedor_nome => $_->{fornecedor_nome}, descricao => $_->{descricao}, natureza => $_->{natureza},
      valor => $_->{custo_executado},
    } } @pag ],
  };
}

sub _fmt_cnpj ($c) {
  return '' unless defined $c && length $c == 14;
  return sprintf '%s.%s.%s/%s-%s', substr($c, 0, 2), substr($c, 2, 3), substr($c, 5, 3), substr($c, 8, 4), substr($c, 12, 2);
}

sub _br ($v) {
  return 'a preencher' unless defined $v;
  my $s = sprintf('%.2f', $v) =~ tr/./,/r;
  1 while $s =~ s/^(-?\d+)(\d{3})/$1.$2/;
  return $s;
}

sub relatorio_csv ($class, $rel) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $out = '';
  my $add = sub (@c) { $csv->combine(@c); $out .= $csv->string };
  my $d = $rel->{demonstrativo};
  $add->('Prestação de contas do PDDE — apoio do EduMaps (não é o documento oficial)');
  $add->('Escola', "$rel->{escola} ($rel->{codigo_inep})");
  $add->('Exercício', $rel->{ano});
  $add->($AVISO);
  $add->();
  $add->('Demonstrativo da receita e da despesa', 'Valor (R$)');
  $add->('Saldo do exercício anterior', _br($d->{saldo_anterior}));
  $add->('Valor recebido no exercício', _br($d->{recebido}));
  $add->('Rendimentos de aplicação financeira', _br($d->{rendimentos}));
  $add->('Despesa de custeio', _br($d->{despesa_custeio}));
  $add->('Despesa de capital', _br($d->{despesa_capital}));
  $add->('Despesa sem natureza informada', _br($d->{despesa_sem_natureza})) if $d->{despesa_sem_natureza};
  $add->('Saldo estimado a reprogramar ou devolver', _br($d->{saldo_estimado}));
  $add->();
  $add->('Relação de pagamentos');
  $add->('Data', 'Documento fiscal', 'CNPJ do fornecedor', 'Fornecedor', 'Descrição', 'Natureza', 'Valor (R$)');
  for my $p (@{ $rel->{pagamentos} }) {
    $add->($p->{data}, $p->{documento_fiscal} // 'a preencher', _fmt_cnpj($p->{fornecedor_cnpj}) || 'a preencher',
           $p->{fornecedor_nome} // 'a preencher', $p->{descricao}, $p->{natureza} // 'a preencher', _br($p->{valor}));
  }
  return $out;
}

# A rede: a situação da prestação de contas das escolas vinculadas.
# #758 (DE-01): os exercícios com dado do FNDE (PDDE Info) nas escolas da
# rede, do mais recente ao mais antigo; o padrão da tela é o primeiro.
sub rede_anos_fnde ($class, $dbh, $escolas) {
  my @ineps = map { $_->{cod_inep} } @$escolas;
  return [] unless @ineps;
  return [ map { 0 + $_ } @{ $dbh->selectcol_arrayref(<<~'SQL', undef, \@ineps) } ];
    SELECT DISTINCT ano FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ANY(?) ORDER BY 1 DESC
    SQL
}

sub rede_adimplencia ($class, $dbh, $escolas, $ano) {
  my @ineps = map { $_->{cod_inep} } @$escolas;
  return { ano => $ano, n_escolas => 0, escolas => [], anos => [] } unless @ineps;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ano, \@ineps);
    SELECT codigo_inep, bool_or(situacao_uex ~* 'inadimpl') AS inadimplente, bool_or(suspensao_uex) AS suspensao,
           string_agg(DISTINCT programa || ': ' || coalesce(situacao_uex, '?'), '; ') AS situacoes
      FROM clean.pdde_fnde_prestacao WHERE ano = ? AND codigo_inep = ANY(?) GROUP BY 1
    SQL
  my $p = $class->_pendencias($dbh, \@ineps);
  my $ret = $class->retido_por_dono($dbh, \@ineps, $p);   # #788
  my $pv = delete $ret->{por_escola};
  my %s = map { $_->{codigo_inep} => $_ } @$rows;
  my @lista;
  my %n = (inadimplentes => 0, suspensas => 0, com_pendencia => 0, com_pendencia_uex => 0, com_pendencia_eex => 0, sem_dado => 0);
  my %exercicios_eex;
  for my $e (@$escolas) {
    my $x = $s{ $e->{cod_inep} };
    my $pp = $p->{ $e->{cod_inep} };
    my $pd = $pp && $pp->{alguma};
    $n{sem_dado}++ unless $x || $pp;
    $n{inadimplentes}++ if $x && $x->{inadimplente};
    $n{suspensas}++ if $x && $x->{suspensao};
    $n{com_pendencia}++ if $pd;
    $n{com_pendencia_uex}++ if $pp && $pp->{uex};
    if ($pp && $pp->{eex}) { $n{com_pendencia_eex}++; $exercicios_eex{ $pp->{exercicio} } = 1 }
    next unless ($x && ($x->{inadimplente} || $x->{suspensao})) || $pd;
    push @lista, { cod_inep => $e->{cod_inep}, nome => $e->{nome}, situacoes => $x && $x->{situacoes},
                   inadimplente => ($x && $x->{inadimplente}) ? \1 : \0, suspensao => ($x && $x->{suspensao}) ? \1 : \0,
                   pendencia_atual => $pd ? \1 : \0,
                   pendencia_uex => _b($pp && $pp->{uex}), pendencia_eex => _b($pp && $pp->{eex}),
                   pendencia_exercicio => $pp ? $pp->{exercicio} : undef,
                   devido => $pv->{ $e->{cod_inep} } ? $pv->{ $e->{cod_inep} }{devido} : undef,
                   pago   => $pv->{ $e->{cod_inep} } ? $pv->{ $e->{cod_inep} }{pago} : undef };
  }
  return { ano => 0 + $ano, retido => $ret, n_escolas => scalar @$escolas, %n, escolas => [ sort { $a->{nome} cmp $b->{nome} } @lista ],
           # #762: o exercício consultado nas pendências da EEx (a da rede)
           exercicios_pendencia_eex => [ sort { $b <=> $a } map { 0 + $_ } keys %exercicios_eex ],
           anos => $class->rede_anos_fnde($dbh, $escolas) };
}

# Os prazos das redes da conta (vínculos ativos) num ano.
sub rede_prazos ($class, $dbh, $vinculos, $ano) {
  return [ map {
    my $pz = $class->prazos($dbh, $_->{tp_dependencia}, $_->{co_municipio}, $ano) // {};
    +{ tp_dependencia => $_->{tp_dependencia} + 0, co_municipio => $_->{co_municipio} + 0, municipio => $_->{municipio},
       dependencia => $_->{dependencia}, ano => 0 + $ano, prazo_execucao => $pz->{prazo_execucao},
       prazo_prestacao => $pz->{prazo_prestacao}, definido_em => $pz->{definido_em} }
  } @$vinculos ];
}

sub definir_prazos ($class, $dbh, $gestor_id, $dep, $mun, $ano, $exec, $prest) {
  $dbh->do(<<~'SQL', undef, $dep, $mun, $ano, $exec, $prest, $gestor_id);
    INSERT INTO clean.rede_pdde_prazos (tp_dependencia, co_municipio, ano, prazo_execucao, prazo_prestacao, definido_por)
    VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT (tp_dependencia, co_municipio, ano) DO UPDATE SET
      prazo_execucao = EXCLUDED.prazo_execucao, prazo_prestacao = EXCLUDED.prazo_prestacao,
      definido_por = EXCLUDED.definido_por, definido_em = now()
    SQL
  return 1;
}

# Os gestores com alertas ligados cuja rede informou o prazo e o checklist
# do exercício está incompleto: anexa ao resumo diário (#373).
sub anexar_prazos ($class, $dbh, $resumos, $hoje = undef) {
  my $cand = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $hoje, $VENCE_EM_BREVE);
    WITH hoje AS (SELECT COALESCE(?::date, (now() AT TIME ZONE 'America/Sao_Paulo')::date) AS d)
    SELECT DISTINCT g.id AS gestor_id, g.nome, g.email, p.cod_inep, z.ano, z.prazo_prestacao::text AS prazo,
           (z.prazo_prestacao - (SELECT d FROM hoje)) AS dias
      FROM clean.planos_gestao p
      JOIN clean.gestores g ON g.cod_inep::bigint = p.cod_inep
      JOIN LATERAL (SELECT tp_dependencia, co_municipio FROM clean.censo_escolas c
                     WHERE c.co_entidade = p.cod_inep ORDER BY nu_ano_censo DESC LIMIT 1) e ON true
      JOIN clean.rede_pdde_prazos z ON z.tp_dependencia = e.tp_dependencia AND z.co_municipio = e.co_municipio
     WHERE p.situacao = 'vigente' AND p.arquivado_em IS NULL AND p.alertas_ativos AND g.email IS NOT NULL
       AND z.prazo_prestacao IS NOT NULL AND z.prazo_prestacao - (SELECT d FROM hoje) <= ?
       AND z.prazo_prestacao - (SELECT d FROM hoje) >= -60
    SQL
  return $resumos unless @$cand;
  my %por_gestor = map { $_->{gestor_id} => $_ } @$resumos;
  for my $c (@$cand) {
    my $p = $class->prestacao($dbh, $c->{cod_inep}, $c->{ano}, $hoje) or next;
    next if ${ $p->{completo} };
    my $g = $por_gestor{ $c->{gestor_id} } //= do {
      push @$resumos, { gestor_id => $c->{gestor_id} + 0, nome => $c->{nome}, email => $c->{email},
                        cod_inep => $c->{cod_inep} + 0, planos => [], n_acoes => 0, assinatura => '' };
      $resumos->[-1];
    };
    my $faltam = scalar grep { !${ $_->{ok} } } @{ $p->{checklist} };
    $g->{prestacao_pdde} = { ano => $c->{ano}, prazo => $c->{prazo}, dias => $c->{dias}, faltam => $faltam };
    $g->{assinatura} = Digest::SHA::sha256_hex(join "\n", $g->{assinatura}, "prestacao:$c->{ano}:$c->{prazo}:$faltam");
  }
  return $resumos;
}

1;
