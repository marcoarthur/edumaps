package EduMaps::Model::PddePrestacao;
use Mojo::Base -strict, -signatures;
use utf8;
use List::Util qw(sum0);
use Text::CSV;
use Digest::SHA ();
use EduMaps::Model::Diretrizes::Consulta ();
use EduMaps::Model::Diretrizes::Versao ();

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
# Sem $exercicio, o registro mais recente de cada escola (a pendência atual);
# com ele (#810, pdde-retido-v2), o registro daquele exercício.
sub _pendencias ($class, $dbh, $ineps, $exercicio = undef) {
  return {} unless @$ineps;
  my $rows = defined $exercicio
    ? $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ineps, $exercicio)
    SELECT DISTINCT ON (codigo_inep) codigo_inep, pc_texto, ano
      FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?) AND ano = ? AND pc_texto IS NOT NULL
     ORDER BY codigo_inep, carregado_em DESC
    SQL
    : $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ineps);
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
our $METODO_RETIDO = 'pdde-retido-v2';
# o histórico publicado em /fontes; a primeira linha é a atual
our @HISTORICO = (
  { versao => 'pdde-retido-v2', data => '2026-12-09', mudou => 'O exercício escolhido: a escola conta no exercício em que o registro daquele ano no PDDE Info diz que há pendência, com o devido e o pago do mesmo ano (antes, valia só o registro mais recente de cada escola, e a pendência de um ano sumia quando o seguinte vinha limpo). A tela abre no exercício mais recente e diz quantas prefeituras com pendência no exercício anterior saíram da lista, com o que segue sem pagamento daquele ano (#810).' },
  { versao => 'pdde-retido-v1', data => '2026-12-07', mudou => 'O PDDE devido e o pago a cada escola no exercício da pendência (o exercício consultado no PDDE Info), somados por dono da pendência: sem pendência, só da escola (UEx) e da prefeitura (EEx/EM; a escola com as duas conta aqui). Escola sem registro no PDDE Info fica fora da conta (#788).' },
);
our $AVISO_RETIDO = 'O FNDE não publica o motivo de cada pagamento retido: a tela mostra que a pendência e a falta de pagamento coincidem, sem afirmar que uma causou a outra.';
# #810: o que o dado não diz sobre o atrasado
our $AVISO_SAIU = 'O PDDE Info não publica o pagamento retroativo à parte: o valor "sem pagamento" do exercício anterior é o que o registro daquele exercício mostra hoje, sem o que possa ter sido pago por outro caminho.';
my @DONOS = ([sem => 'sem pendência'], [uex => 'pendência só da escola (UEx)'], [eex => 'pendência da prefeitura (EEx/EM)']);

# #810: os exercícios com dado no PDDE Info, do mais recente ao mais antigo,
# no escopo: ineps => [...] (as escolas do município ou da rede), uf => 'SP'
# ou o país (cache de 10 min no processo). O padrão de cada tela é o mais
# recente do PRÓPRIO escopo; o pedido fora da lista é inválido (undef).
our %CACHE_EXERCICIOS;
sub exercicios_retido ($class, $dbh, %e) {
  if ($e{ineps}) {
    return [] unless @{ $e{ineps} };
    return [ map { 0 + $_ } @{ $dbh->selectcol_arrayref(
      'SELECT DISTINCT ano FROM clean.pdde_fnde_repasse WHERE codigo_inep = ANY(?) ORDER BY 1 DESC', undef, $e{ineps}) } ];
  }
  my $k = $e{uf} // '';
  my $c = $CACHE_EXERCICIOS{$k};
  return $c->[1] if $c && time - $c->[0] < 600;
  # os anos pelo índice (ano, uf), um a um (o DISTINCT lia as 1,4 mi linhas)
  my $l = [ map { 0 + $_ } @{ $dbh->selectcol_arrayref(<<~'SQL', undef, ($e{uf}) x 4) } ];
    WITH RECURSIVE t AS (
      SELECT max(ano) AS a FROM clean.pdde_fnde_repasse WHERE (?::text IS NULL OR uf = ?)
      UNION ALL
      SELECT (SELECT max(ano) FROM clean.pdde_fnde_repasse WHERE ano < t.a AND (?::text IS NULL OR uf = ?)) FROM t WHERE t.a IS NOT NULL)
    SELECT a FROM t WHERE a IS NOT NULL
    SQL
  $CACHE_EXERCICIOS{$k} = [ time, $l ];
  return $l;
}
sub exercicio_retido ($class, $dbh, $pedido = undef, %e) {
  my $l = $class->exercicios_retido($dbh, %e);
  return $l->[0] unless defined $pedido;
  return (grep { $_ == $pedido } @$l) ? 0 + $pedido : undef;
}
# o exercício anterior com dado (undef no mais antigo)
sub _anterior ($class, $dbh, $ex, %e) { (grep { $_ < $ex } @{ $class->exercicios_retido($dbh, %e) })[0] }

# As escolas municipais em funcionamento (Censo mais recente) com pendência
# da EEx/EM no exercício $ano, pelo pré-filtro do texto (evita ler as 107
# mil escolas): ({ inep => {uex, eex, alguma, exercicio} }, { inep => mun }).
# $uf restringe à UF.
# #948: o mesmo predicado do índice parcial clean.ix_pdde_fnde_repasse_eex_pend
# (change pdde_eex_pendencia_idx). Mudar aqui exige uma change nova do índice;
# t/02-models/pdde_eex_indice.t confere os dois.
our $EEX_PEND_RE = 'EEx[^|]*h[áa] pend';
our %CACHE_EEX;   # #810: por exercício e UF, 10 min (o país e o "saiu" reusam)
sub _eex_do_ano ($class, $dbh, $ano, $uf = undef) {
  my $k = join '|', $ano, $uf // '';
  my $c = $CACHE_EEX{$k};
  return @{ $c->[1] } if $c && time - $c->[0] < ($EduMaps::Model::PddePrestacao::CACHE_PAIS_TTL // 600);
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $uf, $uf, $ano, $uf, $uf);
    WITH e AS (
      SELECT co_entidade::bigint AS inep, co_municipio::text AS mun FROM clean.censo_escolas
       WHERE nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_escolas)
         AND tp_dependencia = 3 AND tp_situacao_funcionamento = 1 AND (?::text IS NULL OR sg_uf = ?))
    SELECT DISTINCT ON (r.codigo_inep) r.codigo_inep, r.pc_texto, r.ano, e.mun
      FROM clean.pdde_fnde_repasse r JOIN e ON e.inep = r.codigo_inep
     WHERE r.ano = ? AND (?::text IS NULL OR r.uf = ?) AND r.pc_texto ~* '$EEX_PEND_RE'
     ORDER BY r.codigo_inep, r.carregado_em DESC
    SQL
  my (%p, %mun);
  for my $r (@$rows) {
    my $pp = $class->pendencia_partes($r->{pc_texto});
    next unless $pp->{eex};
    $p{ $r->{codigo_inep} } = { %$pp, exercicio => 0 + $r->{ano} };
    $mun{ $r->{codigo_inep} } = $r->{mun};
  }
  $CACHE_EEX{$k} = [ time, [ \%p, \%mun ] ];
  return (\%p, \%mun);
}

# #810 (DV-04 da P5/P6): as prefeituras com pendência da EEx/EM no exercício
# anterior a $ex e sem nenhuma em $ex (saíram da lista), com o devido e o
# pago do exercício anterior nas escolas que tinham a pendência. $filtro
# (opcional) decide se o município entra (o porte). undef sem anterior.
sub saiu_da_lista ($class, $dbh, $ex, $uf = undef, $filtro = undef) {
  my $ant = $class->_anterior($dbh, $ex, (defined $uf ? (uf => $uf) : ())) // return undef;
  my ($pa, $ma) = $class->_eex_do_ano($dbh, $ant, $uf);
  my (undef, $mc) = $class->_eex_do_ano($dbh, $ex, $uf);
  my %agora = map { ($_ => 1) } values %$mc;
  my %sai = map { ($_ => 1) } grep { !$agora{$_} && (!$filtro || $filtro->($_)) } values %$ma;
  my %sel = map { ($_ => $pa->{$_}) } grep { $sai{ $ma->{$_} } } keys %$pa;
  my $v = $class->_valores($dbh, \%sel);
  my %pref = map { ($ma->{$_} => 1) } grep { $v->{$_} } keys %sel;
  my ($d, $pg, $n) = (0, 0, 0);
  for (grep { $v->{$_} } keys %sel) { $n++; $d += $v->{$_}{devido}; $pg += $v->{$_}{pago} }
  return { exercicio_anterior => 0 + $ant, exercicio => 0 + $ex, prefeituras => scalar keys %pref, escolas => $n,
           devido => $d, pago => $pg, sem_pagar => ($d > $pg ? $d - $pg : 0) };
}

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
sub retido_por_dono ($class, $dbh, $ineps, $p = undef, $ex = undef) {
  $p //= $class->_pendencias($dbh, $ineps, $ex // $class->exercicio_retido($dbh, undef, ineps => $ineps));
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
# exercício escolhido (a regra pdde-retido-v2, #810: os mesmos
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
  my $ex = $o{exercicio} // $class->exercicio_retido($dbh, undef, uf => $uf);   # #810
  my $p = defined $ex ? $class->_pendencias($dbh, [ map { $_->[0] } @$esc ], $ex) : {};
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
  # #810: as prefeituras do exercício anterior que saíram da lista (com o porte)
  $res{saiu} = defined $ex ? $class->saiu_da_lista($dbh, $ex, $uf,
    defined $o{porte} ? sub ($c) { ($rede{$c} && ($rede{$c}{porte} // '') eq $o{porte}) ? 1 : 0 } : undef) : undef;
  return { uf => $uf, porte => $o{porte}, ano_censo => (defined $censo ? 0 + $censo : undef),
           exercicio => $ex, exercicios_disponiveis => $class->exercicios_retido($dbh, uf => $uf),
           exercicios => [ sort { $b <=> $a } map { 0 + $_ } keys %ex ], metodo => $METODO_RETIDO, aviso => $AVISO_RETIDO,
           aviso_saiu => $AVISO_SAIU, resumo => \%res, pais => (defined $ex ? $class->retido_pais($dbh, $ex) : undef), redes => \@linhas };
}

# A linha do país (sem o filtro de porte) no exercício $ex, com cache de 10
# min no processo por exercício (#810): o pré-filtro em SQL (_eex_do_ano)
# evita ler as 107 mil escolas; a regra que decide continua a de
# pendencia_partes. Inclui as prefeituras que saíram da lista (saiu).
our %CACHE_PAIS;
our $CACHE_PAIS_TTL = 600;
sub retido_pais ($class, $dbh, $ex = undef) {
  $ex //= $class->exercicio_retido($dbh) // return undef;
  my $c = $CACHE_PAIS{$ex};
  return $c->[1] if $c && time - $c->[0] < $CACHE_PAIS_TTL;
  my ($p, $mun) = $class->_eex_do_ano($dbh, $ex);
  my $v = $class->_valores($dbh, $p);
  my $s = $class->_soma_retido($p, $v, [ keys %$p ]);
  my %pref = map { ($mun->{$_} => 1) } grep { $v->{$_} } keys %$p;
  my $out = { exercicio => 0 + $ex, prefeituras => scalar keys %pref, map({ ($_ => $s->{$_}) } qw(escolas devido pago sem_pagar escolas_sem_pagamento)),
              saiu => $class->saiu_da_lista($dbh, $ex) };
  $CACHE_PAIS{$ex} = [ time, $out ];
  return $out;
}

our $AVISO = 'O EduMaps não envia nada ao FNDE: o relatório é um apoio para a UEx preencher a prestação de contas no sistema oficial.';
our $VENCE_EM_BREVE = 30;    # dias
# #841 (DN-09): a seção das normas não é parecer
our $AVISO_NORMAS = 'Trechos indicados por um método automático (%s) e confirmados ou não pelo gestor. Não substituem o parecer da EEx nem a análise do FNDE.';
my %ESTADO_APONTADO = (ha_base => 'o sistema apontou trecho de base', ha_vedacao => 'o sistema apontou vedação',
                       nao_encontrei => 'o sistema não encontrou trecho claro');
my %DECISAO = (confirmada => 'confirmou a ação', seguir_apesar => 'seguiu apesar da vedação');
my %SITUACAO_NORMA = (vigente => 'vigente', alterada => 'alterada', revogada => 'revogada');

our %ROTULO_PROGRAMA = (PDDE => 'PDDE Básico', 'PDDE EQUIDADE' => 'PDDE Equidade', 'PDDE QUALIDADE' => 'PDDE Qualidade');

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
    # #841: a última consulta às normas de cada ação PDDE do exercício
    normas => {
      aviso => sprintf($AVISO_NORMAS, $EduMaps::Model::Diretrizes::Versao::VERSAO),
      acoes => EduMaps::Model::Diretrizes::Consulta->relatorio($dbh, $p->{acoes}),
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
  # #841: as normas indicadas, uma linha por ação e trecho, com a procedência
  $add->();
  $add->('Normas indicadas');
  $add->($rel->{normas}{aviso});
  $add->('Ação', 'Estado apontado', 'Decisão do gestor', 'Motivo', 'Reunião', 'Norma', 'Data do ato', 'Dispositivo',
         'Situação da norma', 'Link oficial', 'Lida em', 'sha256 do trecho', 'Versão do método', 'Consulta em', 'Procedência');
  for my $n (@{ $rel->{normas}{acoes} }) {
    if ($n->{situacao} eq 'nao_consultada') {
      $add->($n->{acao}, 'não consultada', ('') x 13);
      next;
    }
    my $estado = $n->{situacao} eq 'sem_norma' ? 'sem norma vigente para a destinação no exercício'
               : $ESTADO_APONTADO{ $n->{estado} } // $n->{estado};
    $estado .= ' (a descrição mudou depois da consulta)' if $n->{texto_mudou};
    my @dec = ($n->{decisao} ? $DECISAO{ $n->{decisao} } : 'sem decisão', $n->{motivo} // '',
               $n->{reuniao} ? "$n->{reuniao}{titulo} ($n->{reuniao}{em})" : '');
    my @cit = @{ $n->{citados} };
    if (!@cit) { $add->($n->{acao}, $estado, @dec, ('') x 7, $n->{versao} // '', $n->{consultada_em} // '', ''); next }
    for my $c (@cit) {
      $add->($n->{acao}, $estado, @dec, $c->{norma_nome} // $c->{norma} // '', $c->{data_ato} // '', $c->{dispositivo} // '',
             $SITUACAO_NORMA{ $c->{norma_situacao} // '' } // '', $c->{url_oficial} // '', $c->{lida_em} // '',
             $c->{texto_sha256} // '', $n->{versao} // '', $n->{consultada_em} // '',
             ($c->{procedencia} // '') eq 'acervo_atual' ? 'acervo atual (consulta anterior à procedência)' : 'gravada na consulta');
    }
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
  # #788; #810 (pdde-retido-v2): o retido no exercício da tela
  my $ret = $class->retido_por_dono($dbh, \@ineps, $class->_pendencias($dbh, \@ineps, $ano), $ano);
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
                   # #810: o devido e o pago do exercício da tela, só se a pendência é dele
                   devido => ($pp && $pp->{exercicio} == $ano && $pv->{ $e->{cod_inep} }) ? $pv->{ $e->{cod_inep} }{devido} : undef,
                   pago   => ($pp && $pp->{exercicio} == $ano && $pv->{ $e->{cod_inep} }) ? $pv->{ $e->{cod_inep} }{pago} : undef };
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
