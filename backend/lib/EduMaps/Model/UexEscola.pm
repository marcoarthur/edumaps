package EduMaps::Model::UexEscola;
use Mojo::Base -strict, -signatures;
use utf8;
use Unicode::Normalize qw(NFD);
use List::Util qw(sum0 max min);

# #714 (épico #712, o dinheiro da escola): liga a UEx (a associação que recebe
# o PDDE, clean.pdde_uex) à escola, pelo nome, dentro do município.
#
# O arquivo da CGU não traz o INEP. A UEx põe o tipo da associação antes do
# nome da escola ("CONSELHO ESCOLAR DA EMEFI PROFA MARIA ...") e o Censo usa
# outra ordem ("MARIA ... PROFA EMEFI"); por isso a comparação é por
# CONJUNTO de palavras, com o peso das palavras raras no município, e a
# confiança olha a margem para o segundo candidato: nome igual em escolas
# diferentes nunca é alta nem média.
#
# Entram no repasse por escola (analytics.pdde_escola_mes) a confirmação do
# gestor (vale sobre tudo) e a ligação automática alta ou média. A baixa é só
# sugestão: a UEx conta como "não ligada" até o gestor confirmar.

our $VERSAO = 'uex-escola-v2';
our @HISTORICO = (
  { versao => 'uex-escola-v2', data => '2026-12-02', mudou => 'A ligação oficial do FNDE (PDDE Info: o par INEP ↔ CNPJ da UEx) entra entre a confirmação do gestor e a ligação pelo nome (gestor > FNDE > nome alta ou média); a UEx que representa várias escolas tem o repasse dividido na proporção do pago do FNDE de cada uma no ano (partes iguais sem o pago de todas) (#729).' },
  { versao => 'uex-escola-v1', data => '2026-12-02', mudou => 'A ligação da UEx à escola pelo nome, no município: conjunto de palavras com o peso das raras, o tipo (municipal/estadual, infantil/fundamental/médio) como desempate, e a confiança pela pontuação e pela margem para o segundo candidato; a confirmação do gestor vale sobre a automática (#714).' },
);

# Limiares da confiança (calibrados na carga real; mudar = nova versão).
our %LIMIAR = (
  alta  => { pontuacao => 0.85, margem => 0.15 },
  media => { pontuacao => 0.65, margem => 0.10 },
);

# --------------------------------------------------------------------------
# Normalização do nome
# --------------------------------------------------------------------------

# Palavras da associação (o "quem recebe"), que não são o nome da escola.
my %ASSOCIACAO = map { $_ => 1 } qw(
  CAIXA CX ASSOCIACAO ASSOC ASS PAIS MESTRES PROFESSORES FUNCIONARIOS SERVIDORES
  ALUNOS AMIGOS CONSELHO CONS CONSULTIVO DELIBERATIVO DELIBERATIVA CIRCULO APM
  APMF APMC APMP APP CPM CEC UEX UNIDADE EXECUTORA APOIO COMUNITARIA COMUNITARIO
  ASSOCIAO ESCOLAR ESCOLARES
);

# Siglas e palavras do tipo de escola -> as marcas que elas carregam.
my %TIPO = (
  # municipal
  MUNICIPAL => [qw(municipal)], MUN => [qw(municipal)], EM => [qw(municipal)],
  EMEF  => [qw(municipal fundamental)], EMEI => [qw(municipal infantil)],
  EMEFI => [qw(municipal infantil fundamental)], EMEIF => [qw(municipal infantil fundamental)],
  EMEIEF => [qw(municipal infantil fundamental)], EMIEF => [qw(municipal infantil fundamental)],
  EMEB  => [qw(municipal fundamental)], CMEB => [qw(municipal fundamental)],
  CMEI  => [qw(municipal infantil)], CEMEI => [qw(municipal infantil)], EMI => [qw(municipal infantil)],
  EMEFM => [qw(municipal fundamental medio)],
  # estadual
  ESTADUAL => [qw(estadual)], EST => [qw(estadual)], EE => [qw(estadual)], CE => [qw(estadual)],
  EEEFM => [qw(estadual fundamental medio)], EEEF => [qw(estadual fundamental)],
  EEEM  => [qw(estadual medio)], EEFM => [qw(estadual fundamental medio)],
  EEF   => [qw(estadual fundamental)], EEM => [qw(estadual medio)],
  CEEJA => [qw(estadual)], CEJA => [qw(estadual)],
  # etapa
  INFANTIL => [qw(infantil)], CRECHE => [qw(infantil)], CEI => [qw(infantil)],
  PRE => [qw(infantil)], PREESCOLA => [qw(infantil)],
  FUNDAMENTAL => [qw(fundamental)], FUND => [qw(fundamental)], EF => [qw(fundamental)],
  MEDIO => [qw(medio)],
);

# Palavras genéricas da escola, sem marca.
my %GENERICA = map { $_ => 1 } qw(
  ESCOLA ESC ESCOLAS EDUCACAO EDUCACIONAL ENSINO BASICA BASICO CENTRO COLEGIO
  INTEGRAL TEMPO NUCLEO GRUPO INSTITUTO REGULAR
);

# Títulos e tratamentos: aparecem abreviados ou não, de um lado só.
my %TITULO = map { $_ => 1 } qw(
  PROF PROFA PROFO PROFESSOR PROFESSORA DONA DR DRA DOUTOR DOUTORA PE PADRE MONS
  MONSENHOR IRMA FREI CEL CORONEL MAL MARECHAL GAL GENERAL DEP DEPUTADO VER
  VEREADOR PREF PREFEITO GOV GOVERNADOR SEN SENADOR PRES PRESIDENTE ENG ENGENHEIRO
  MAESTRO MINISTRO DESEMBARGADOR CONEGO VIGARIO SGT SARGENTO CAP CAPITAO TEN
  TENENTE COMENDADOR
);

my %VAZIA = map { $_ => 1 } qw(DA DE DO DAS DOS DI DU NO NA NOS NAS AO AOS PARA COM);

# Abreviações comuns do nome próprio.
my %EXPANDE = (STA => 'SANTA', STO => 'SANTO', SRA => 'SENHORA', NSA => 'NOSSA', N => 'NOSSA');

sub normalizar ($class, $nome) {
  my $s = NFD(uc($nome // ''));
  $s =~ s/\p{Mn}//g;
  $s =~ s/[ºª°]/ /g;
  $s =~ s/[^A-Z0-9]+/ /g;
  my (%marca, @tokens);
  for my $t (split ' ', $s) {
    if    ($TIPO{$t})      { $marca{$_} = 1 for @{ $TIPO{$t} } }
    elsif ($ASSOCIACAO{$t} || $GENERICA{$t} || $TITULO{$t} || $VAZIA{$t}) { next }
    elsif ($t =~ /^[A-Z]$/ && !$EXPANDE{$t}) { next }    # "A P M F", "E"
    else  { push @tokens, $EXPANDE{$t} // $t }
  }
  my %visto;
  @tokens = grep { !$visto{$_}++ } @tokens;
  return { tokens => \@tokens, marcas => \%marca };
}

# --------------------------------------------------------------------------
# Pontuação
# --------------------------------------------------------------------------

# Distância de edição <= 1 (troca, inserção ou remoção de uma letra).
sub _quase ($a, $b) {
  return 1 if $a eq $b;
  my ($la, $lb) = (length $a, length $b);
  return 0 if abs($la - $lb) > 1 || min($la, $lb) < 5;
  ($a, $b, $la, $lb) = ($b, $a, $lb, $la) if $la > $lb;
  my ($i, $j, $dif) = (0, 0, 0);
  while ($i < $la && $j < $lb) {
    if (substr($a, $i, 1) eq substr($b, $j, 1)) { $i++; $j++; next }
    return 0 if ++$dif > 1;
    if ($la == $lb) { $i++; $j++ } else { $j++ }
  }
  $dif += ($lb - $j) + ($la - $i);
  return $dif <= 1 ? 1 : 0;
}

# Pesos das palavras no município: as raras pesam mais (IDF sobre as escolas).
sub pesos ($class, $escolas) {
  my %df;
  for my $e (@$escolas) { $df{$_}++ for @{ $e->{norm}{tokens} } }
  my $n = scalar @$escolas || 1;
  return { df => \%df, n => $n };
}

sub _peso ($p, $t) { log(1 + $p->{n} / ($p->{df}{$t} || 1)) }

# Semelhança (0 a 1) entre o nome normalizado da UEx e o de uma escola:
# Dice ponderado sobre os tokens (iguais ou a uma letra de distância), com o
# tipo como desempate (pode passar de 1; ligar() limita a exibição).
sub pontuar ($class, $u, $e, $p) {
  my @ut = @{ $u->{tokens} };
  my @et = @{ $e->{tokens} };
  return 0 unless @ut && @et;
  my %usado;
  my $comum = 0;
  for my $t (@ut) {
    my ($m) = grep { !$usado{$_} && $_ eq $t } @et;
    ($m) = grep { !$usado{$_} && _quase($t, $_) } @et unless defined $m;
    next unless defined $m;
    $usado{$m} = 1;
    $comum += _peso($p, $m);
  }
  my $total = sum0(map { _peso($p, $_) } @ut, @et);
  my $s = $total ? 2 * $comum / $total : 0;
  return 0 unless $s > 0;

  my ($um, $em) = ($u->{marcas}, $e->{marcas});
  # Dependência: municipal × estadual
  for my $d ([qw(municipal estadual)], [qw(estadual municipal)]) {
    if ($um->{ $d->[0] } && $em->{ $d->[1] } && !$em->{ $d->[0] }) { $s -= 0.25; last }
  }
  $s += 0.05 if ($um->{municipal} && $em->{municipal}) || ($um->{estadual} && $em->{estadual});
  # Etapa: infantil / fundamental / médio
  my @ue = grep { $um->{$_} } qw(infantil fundamental medio);
  my @ee = grep { $em->{$_} } qw(infantil fundamental medio);
  if (@ue && @ee) {
    my %e = map { $_ => 1 } @ee;
    if (grep { $e{$_} } @ue) { $s += 0.03 } else { $s -= 0.20 }
  }
  # Sem teto aqui: o desempate pelo tipo pode passar de 1 e é ele que dá a
  # margem entre "EMEI Ana Maria" e "EMEF Ana Maria". O teto é na exibição.
  $s = 0 if $s < 0;
  return 0 + sprintf('%.4f', $s);
}

sub confianca ($class, $pontuacao, $margem) {
  return 'sem_candidato' unless $pontuacao && $pontuacao > 0;
  for my $nivel (qw(alta media)) {
    my $l = $LIMIAR{$nivel};
    return $nivel if $pontuacao >= $l->{pontuacao} && $margem >= $l->{margem};
  }
  return 'baixa';
}

# Liga cada UEx do município à escola mais parecida.
#   $uexs    = [{ cnpj_uex, nome_uex }]
#   $escolas = [{ codigo_inep, nome, dependencia (1 federal, 2 estadual, 3 municipal) }]
# Devolve [{ cnpj_uex, nome_uex, codigo_inep|undef, pontuacao, margem, confianca, segundo_inep }].
sub ligar ($class, $uexs, $escolas) {
  my @esc = map {
    my $n = $class->normalizar($_->{nome});
    # A dependência do Censo vale sobre a do nome.
    my $dep = $_->{dependencia} // 0;
    if ($dep == 3) { $n->{marcas}{municipal} = 1; delete $n->{marcas}{estadual} }
    elsif ($dep == 2) { $n->{marcas}{estadual} = 1; delete $n->{marcas}{municipal} }
    elsif ($dep == 1) { delete @{ $n->{marcas} }{qw(municipal estadual)} }
    +{ %$_, norm => $n }
  } @$escolas;
  my $p = $class->pesos(\@esc);

  my @out;
  for my $u (@$uexs) {
    my $un = $class->normalizar($u->{nome_uex});
    my @c = sort { $b->[1] <=> $a->[1] || $a->[0]{codigo_inep} <=> $b->[0]{codigo_inep} }
            grep { $_->[1] > 0 }
            map  { [ $_, $class->pontuar($un, $_->{norm}, $p) ] } @esc;
    my ($melhor, $segundo) = @c;
    my $s1 = $melhor  ? $melhor->[1]  : 0;
    my $s2 = $segundo ? $segundo->[1] : 0;
    my $margem = 0 + sprintf('%.4f', $s1 - $s2);
    $s1 = 1 if $s1 > 1;
    push @out, {
      cnpj_uex     => $u->{cnpj_uex},
      nome_uex     => $u->{nome_uex},
      codigo_inep  => $melhor ? $melhor->[0]{codigo_inep} : undef,
      pontuacao    => $s1,
      margem       => $margem,
      confianca    => $class->confianca($s1, $margem),
      segundo_inep => $segundo ? $segundo->[0]{codigo_inep} : undef,
    };
  }
  return \@out;
}

# --------------------------------------------------------------------------
# Banco
# --------------------------------------------------------------------------

# As UEx do município (o nome mais recente de cada CNPJ) e as escolas públicas
# do Censo nele.
sub _dados_municipio ($class, $dbh, $ibge) {
  my $uexs = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, "$ibge");
    SELECT DISTINCT ON (cnpj_uex) cnpj_uex, nome_uex
      FROM clean.pdde_uex
     WHERE codigo_ibge = ?
     ORDER BY cnpj_uex, ano_mes DESC
    SQL
  my $escolas = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $ibge);
    SELECT DISTINCT ON (co_entidade) co_entidade AS codigo_inep, no_entidade AS nome,
           tp_dependencia AS dependencia
      FROM clean.censo_escolas
     WHERE co_municipio = ? AND tp_dependencia IN (1, 2, 3)
     ORDER BY co_entidade, nu_ano_censo DESC
    SQL
  return ($uexs, $escolas);
}

# Recalcula as sugestões de um município e refaz o repasse por escola dele.
sub calcular_municipio ($class, $dbh, $ibge) {
  my ($uexs, $escolas) = $class->_dados_municipio($dbh, $ibge);
  my $lig = $class->ligar($uexs, $escolas);
  $dbh->begin_work;
  eval {
    $dbh->do('DELETE FROM clean.uex_escola_sugestao WHERE codigo_ibge = ?', undef, "$ibge");
    my $sth = $dbh->prepare(<<~'SQL');
      INSERT INTO clean.uex_escola_sugestao
        (cnpj_uex, nome_uex, codigo_ibge, codigo_inep, pontuacao, margem, confianca, segundo_inep, versao)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT (cnpj_uex) DO UPDATE SET
        nome_uex = EXCLUDED.nome_uex, codigo_ibge = EXCLUDED.codigo_ibge, codigo_inep = EXCLUDED.codigo_inep,
        pontuacao = EXCLUDED.pontuacao, margem = EXCLUDED.margem, confianca = EXCLUDED.confianca,
        segundo_inep = EXCLUDED.segundo_inep, versao = EXCLUDED.versao, calculado_em = now()
      SQL
    $sth->execute(@{$_}{qw(cnpj_uex nome_uex)}, "$ibge", @{$_}{qw(codigo_inep pontuacao margem confianca segundo_inep)}, $VERSAO)
      for @$lig;
    $class->_materializar($dbh, $ibge);
    $dbh->commit;
  };
  if (my $err = $@) { eval { $dbh->rollback }; die "UexEscola: município $ibge falhou: $err" }
  my %n;
  $n{ $_->{confianca} }++ for @$lig;
  return { uex => scalar @$lig, escolas => scalar @$escolas, %n };
}

# A ligação oficial do FNDE (#729): os pares INEP ↔ CNPJ da UEx do PDDE Info.
my $FNDE = q{SELECT DISTINCT codigo_inep, cnpj_uex FROM clean.pdde_fnde_repasse WHERE cnpj_uex IS NOT NULL};

# A ligação que vale (uex-escola-v2): a confirmação do gestor; senão o FNDE
# (se a escola não tem confirmação); senão a automática alta ou média, desde
# que nem a escola nem a UEx tenham confirmação nem par do FNDE.
my $EFETIVA = <<~"SQL";
  SELECT c.codigo_inep, c.cnpj_uex, 'gestor'::text AS origem, 'confirmada'::text AS confianca
    FROM clean.uex_escola_confirmacao c
   WHERE c.cnpj_uex IS NOT NULL
  UNION ALL
  SELECT f.codigo_inep, f.cnpj_uex, 'fnde', 'fnde'
    FROM ($FNDE) f
   WHERE NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.codigo_inep = f.codigo_inep)
  UNION ALL
  SELECT s.codigo_inep, s.cnpj_uex, 'automatica', s.confianca
    FROM clean.uex_escola_sugestao s
   WHERE s.confianca IN ('alta', 'media')
     AND NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.codigo_inep = s.codigo_inep)
     AND NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.cnpj_uex = s.cnpj_uex)
     -- duas condições separadas (não um OR sobre o DISTINCT), para usar os
     -- índices por CNPJ e por INEP (#719: o OR levava >30 s)
     AND NOT EXISTS (SELECT 1 FROM clean.pdde_fnde_repasse f WHERE f.cnpj_uex = s.cnpj_uex)
     AND NOT EXISTS (SELECT 1 FROM clean.pdde_fnde_repasse f WHERE f.codigo_inep = s.codigo_inep AND f.cnpj_uex IS NOT NULL)
  SQL

# #755: a mesma ligação efetiva, restrita às UEx de um município (o CTE `u`,
# que quem usa define). Sem o filtro, o DISTINCT dos pares do FNDE e as
# somas eram feitos para o país inteiro a cada município (SP: 1h10).
my $EFETIVA_U = <<~"SQL";
  SELECT c.codigo_inep, c.cnpj_uex, 'gestor'::text AS origem, 'confirmada'::text AS confianca
    FROM clean.uex_escola_confirmacao c
   WHERE c.cnpj_uex IN (SELECT cnpj_uex FROM u)
  UNION ALL
  SELECT f.codigo_inep, f.cnpj_uex, 'fnde', 'fnde'
    FROM (SELECT DISTINCT codigo_inep, cnpj_uex FROM clean.pdde_fnde_repasse
           WHERE cnpj_uex IN (SELECT cnpj_uex FROM u)) f
   WHERE NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.codigo_inep = f.codigo_inep)
  UNION ALL
  SELECT s.codigo_inep, s.cnpj_uex, 'automatica', s.confianca
    FROM clean.uex_escola_sugestao s
   WHERE s.cnpj_uex IN (SELECT cnpj_uex FROM u)
     AND s.confianca IN ('alta', 'media')
     AND NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.codigo_inep = s.codigo_inep)
     AND NOT EXISTS (SELECT 1 FROM clean.uex_escola_confirmacao c WHERE c.cnpj_uex = s.cnpj_uex)
     AND NOT EXISTS (SELECT 1 FROM clean.pdde_fnde_repasse f WHERE f.cnpj_uex = s.cnpj_uex)
     AND NOT EXISTS (SELECT 1 FROM clean.pdde_fnde_repasse f WHERE f.codigo_inep = s.codigo_inep AND f.cnpj_uex IS NOT NULL)
  SQL

# Refaz analytics.pdde_escola_mes do município (dentro da transação de quem chama).
sub _materializar ($class, $dbh, $ibge) {
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', undef, "$ibge");
  # A UEx de várias escolas (#729): a fração de cada escola no ano é a
  # proporção do pago do FNDE, se todas as escolas do grupo tiverem pago
  # positivo no ano; senão, partes iguais.
  $dbh->do(<<~"SQL", undef, "$ibge", "$ibge", $VERSAO, "$ibge");
    WITH u AS (SELECT DISTINCT cnpj_uex FROM clean.pdde_uex WHERE codigo_ibge = ?),
    ef AS ($EFETIVA_U),
    n AS (SELECT cnpj_uex, count(DISTINCT codigo_inep) AS n FROM ef GROUP BY 1),
    anos AS (SELECT DISTINCT left(ano_mes, 4)::int AS ano FROM clean.pdde_uex WHERE codigo_ibge = ?),
    peso AS (
      SELECT ano, cnpj_uex, codigo_inep, sum(pago_total) AS p
        FROM clean.pdde_fnde_repasse WHERE cnpj_uex IN (SELECT cnpj_uex FROM u) GROUP BY 1, 2, 3
    ),
    fr AS (
      SELECT ef.codigo_inep, ef.cnpj_uex, ef.origem, ef.confianca, a.ano, n.n,
             pw.p,
             sum(pw.p) OVER (PARTITION BY ef.cnpj_uex, a.ano) AS soma,
             count(*) FILTER (WHERE pw.p > 0) OVER (PARTITION BY ef.cnpj_uex, a.ano) AS com_pago
        FROM ef JOIN n USING (cnpj_uex) CROSS JOIN anos a
        LEFT JOIN peso pw ON pw.cnpj_uex = ef.cnpj_uex AND pw.codigo_inep = ef.codigo_inep AND pw.ano = a.ano
    ),
    fr2 AS (
      SELECT codigo_inep, cnpj_uex, origem, confianca, ano,
             CASE WHEN n = 1 THEN 1
                  WHEN com_pago = n AND soma > 0 THEN p / soma
                  ELSE 1.0 / n END AS fracao
        FROM fr
    )
    INSERT INTO analytics.pdde_escola_mes
      (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge, fracao)
    SELECT f.codigo_inep, p.ano_mes, p.cnpj_uex, sum(p.valor) * min(f.fracao), min(f.origem), min(f.confianca), ?,
           p.codigo_ibge, min(f.fracao)
      FROM clean.pdde_uex p
      JOIN fr2 f ON f.cnpj_uex = p.cnpj_uex AND f.ano = left(p.ano_mes, 4)::int
     WHERE p.codigo_ibge = ?
     GROUP BY f.codigo_inep, p.ano_mes, p.cnpj_uex, p.codigo_ibge
    SQL
  return;
}

sub municipios_uf ($class, $dbh, $uf) {
  return $dbh->selectcol_arrayref(
    'SELECT DISTINCT codigo_ibge FROM clean.pdde_uex WHERE uf = ? AND codigo_ibge IS NOT NULL ORDER BY 1', undef, uc $uf);
}

sub calcular_uf ($class, $dbh, $uf) {
  my %tot;
  for my $ibge (@{ $class->municipios_uf($dbh, $uf) }) {
    my $r = $class->calcular_municipio($dbh, $ibge);
    $tot{$_} += $r->{$_} for keys %$r;
    $tot{municipios}++;
  }
  return \%tot;
}

# --------------------------------------------------------------------------
# O painel do gestor
# --------------------------------------------------------------------------

sub _municipio_da_escola ($class, $dbh, $inep) {
  my ($ibge) = $dbh->selectrow_array(
    'SELECT co_municipio FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1', undef, 0 + $inep);
  return defined $ibge ? "$ibge" : undef;
}

sub _uex_info ($class, $dbh, $cnpj, $ibge) {
  return undef unless defined $cnpj;
  return $dbh->selectrow_hashref(<<~'SQL', undef, $cnpj, $ibge);
    SELECT cnpj_uex, (array_agg(nome_uex ORDER BY ano_mes DESC))[1] AS nome_uex,
           sum(valor)::float8 AS total, min(ano_mes) AS desde, max(ano_mes) AS ate, count(DISTINCT ano_mes)::int AS meses
      FROM clean.pdde_uex WHERE cnpj_uex = ? AND codigo_ibge = ?
     GROUP BY cnpj_uex
    SQL
}

# A UEx da escola: a ligação que vale, a sugestão, o histórico.
sub da_escola ($class, $dbh, $inep) {
  my $ibge = $class->_municipio_da_escola($dbh, $inep);
  my $conf = $dbh->selectrow_hashref(
    q{SELECT cnpj_uex, to_char(confirmado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD HH24:MI') AS confirmado_em
        FROM clean.uex_escola_confirmacao WHERE codigo_inep = ?}, undef, 0 + $inep);
  my $sugs = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT cnpj_uex, nome_uex, pontuacao::float8 AS pontuacao, margem::float8 AS margem, confianca
      FROM clean.uex_escola_sugestao WHERE codigo_inep = ?
     ORDER BY pontuacao DESC, cnpj_uex
    SQL
  my $sug = $sugs->[0];

  my $ligacao;
  if ($conf && defined $conf->{cnpj_uex}) {
    $ligacao = { %{ $class->_uex_info($dbh, $conf->{cnpj_uex}, $ibge) // { cnpj_uex => $conf->{cnpj_uex} } },
                 origem => 'gestor', confianca => 'confirmada', confirmado_em => $conf->{confirmado_em} };
  }
  elsif (!$conf and my ($fcnpj) = $dbh->selectrow_array(
      'SELECT cnpj_uex FROM clean.pdde_fnde_repasse WHERE codigo_inep = ? AND cnpj_uex IS NOT NULL ORDER BY ano DESC LIMIT 1',
      undef, 0 + $inep)) {
    # #729: a ligação oficial do FNDE
    $ligacao = { %{ $class->_uex_info($dbh, $fcnpj, $ibge) // { cnpj_uex => $fcnpj } }, origem => 'fnde', confianca => 'fnde' };
  }
  elsif (!$conf) {
    my ($auto) = grep { $_->{confianca} =~ /^(alta|media)$/ } @$sugs;
    my ($fnde_tem) = $auto ? $dbh->selectrow_array("SELECT 1 FROM ($FNDE) f WHERE f.cnpj_uex = ? LIMIT 1", undef, $auto->{cnpj_uex}) : ();
    if ($auto && !$fnde_tem) {
      my ($tomada) = $dbh->selectrow_array('SELECT 1 FROM clean.uex_escola_confirmacao WHERE cnpj_uex = ?', undef, $auto->{cnpj_uex});
      $ligacao = { %{ $class->_uex_info($dbh, $auto->{cnpj_uex}, $ibge) // {} }, %$auto, origem => 'automatica' }
        unless $tomada;
    }
  }

  my $aud = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, 0 + $inep);
    SELECT acao, cnpj_anterior, cnpj_novo,
           to_char(criado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM-DD HH24:MI') AS em
      FROM clean.uex_escola_auditoria WHERE codigo_inep = ?
     ORDER BY criado_em DESC, id DESC LIMIT 50
    SQL

  return {
    codigo_inep => 0 + $inep,
    codigo_ibge => $ibge,
    ligacao     => $ligacao,
    sem_uex     => ($conf && !defined $conf->{cnpj_uex}) ? \1 : \0,
    confirmado_em => $conf ? $conf->{confirmado_em} : undef,
    sugestao    => ($sug && !($ligacao && $ligacao->{cnpj_uex} eq $sug->{cnpj_uex}))
                     ? { %{ $class->_uex_info($dbh, $sug->{cnpj_uex}, $ibge) // {} }, %$sug } : undef,
    auditoria   => $aud,
    versao      => $VERSAO,
    tem_pdde    => ($ibge && $dbh->selectrow_array('SELECT 1 FROM clean.pdde_uex WHERE codigo_ibge = ? LIMIT 1', undef, $ibge)) ? \1 : \0,
  };
}

# Busca das UEx do município da escola, por nome ou CNPJ.
sub alternativas ($class, $dbh, $inep, $q) {
  my $ibge = $class->_municipio_da_escola($dbh, $inep) // return [];
  $q //= '';
  $q =~ s/^\s+|\s+$//g;
  my $digitos = $q =~ s/\D//gr;
  my ($where, @bind) = ('', ());
  if (length $digitos >= 4 && $q =~ /^[\d.\/\s-]+$/) {
    ($where, @bind) = ('AND p.cnpj_uex LIKE ?', "$digitos%");
  }
  elsif (length $q) {
    ($where, @bind) = (q{AND unaccent(upper(p.nome_uex)) LIKE '%' || unaccent(upper(?)) || '%'}, $q);
  }
  return $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ibge, @bind);
    SELECT p.cnpj_uex, (array_agg(p.nome_uex ORDER BY p.ano_mes DESC))[1] AS nome_uex,
           sum(p.valor)::float8 AS total, max(p.ano_mes) AS ate,
           max(s.codigo_inep) AS sugerida_para, max(s.confianca) AS confianca_sugestao,
           (SELECT min(f.codigo_inep) FROM clean.pdde_fnde_repasse f WHERE f.cnpj_uex = p.cnpj_uex) AS fnde_para
      FROM clean.pdde_uex p
      LEFT JOIN clean.uex_escola_sugestao s ON s.cnpj_uex = p.cnpj_uex
     WHERE p.codigo_ibge = ? $where
     GROUP BY p.cnpj_uex
     ORDER BY 2
     LIMIT 30
    SQL
}

# Grava a palavra do gestor: { cnpj_uex => '...' } ou { sem_uex => 1 }.
sub confirmar ($class, $dbh, $inep, $gestor_id, $in) {
  my $ibge = $class->_municipio_da_escola($dbh, $inep)
    // die { status => 404, error => 'Escola não encontrada no Censo.' };
  my $cnpj;
  if ($in->{sem_uex}) { $cnpj = undef }
  else {
    $cnpj = ($in->{cnpj_uex} // '') =~ s/\D//gr;
    die { status => 400, error => 'Informe o CNPJ da UEx (14 dígitos) ou marque que a escola não tem UEx.' }
      unless $cnpj =~ /^\d{14}$/;
    my ($existe) = $dbh->selectrow_array(
      'SELECT 1 FROM clean.pdde_uex WHERE cnpj_uex = ? AND codigo_ibge = ? LIMIT 1', undef, $cnpj, $ibge);
    die { status => 422, error => 'Esta UEx não recebeu PDDE no município da escola.' } unless $existe;
  }

  my $antes = $class->da_escola($dbh, $inep);
  my $anterior = $antes->{ligacao} ? $antes->{ligacao}{cnpj_uex} : undef;
  my $sugerida = $antes->{ligacao} ? $antes->{ligacao}{cnpj_uex} : ($antes->{sugestao} ? $antes->{sugestao}{cnpj_uex} : undef);
  my $acao = !defined $cnpj ? 'sem_uex'
           : (defined $sugerida && $sugerida eq $cnpj) ? 'confirmou'
           : 'escolheu_outra';

  $dbh->begin_work;
  eval {
    $dbh->do(<<~'SQL', undef, 0 + $inep, $cnpj, $gestor_id);
      INSERT INTO clean.uex_escola_confirmacao (codigo_inep, cnpj_uex, gestor_id)
      VALUES (?, ?, ?)
      ON CONFLICT (codigo_inep) DO UPDATE SET cnpj_uex = EXCLUDED.cnpj_uex,
        gestor_id = EXCLUDED.gestor_id, confirmado_em = now()
      SQL
    $dbh->do(<<~'SQL', undef, 0 + $inep, $gestor_id, $acao, $anterior, $cnpj);
      INSERT INTO clean.uex_escola_auditoria (codigo_inep, gestor_id, acao, cnpj_anterior, cnpj_novo)
      VALUES (?, ?, ?, ?, ?)
      SQL
    $class->_materializar($dbh, $ibge);
    $dbh->commit;
  };
  if (my $err = $@) { eval { $dbh->rollback }; die $err }
  return $class->da_escola($dbh, $inep);
}

# A rede: as UEx do município sem escola ligada (para a #719).
sub nao_ligadas ($class, $dbh, $ibge) {
  my $rows = $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, "$ibge");
    WITH ef AS ($EFETIVA)
    SELECT p.cnpj_uex, (array_agg(p.nome_uex ORDER BY p.ano_mes DESC))[1] AS nome_uex,
           sum(p.valor)::float8 AS total, max(s.confianca) AS confianca_sugestao
      FROM clean.pdde_uex p
      LEFT JOIN clean.uex_escola_sugestao s ON s.cnpj_uex = p.cnpj_uex
     WHERE p.codigo_ibge = ? AND NOT EXISTS (SELECT 1 FROM ef WHERE ef.cnpj_uex = p.cnpj_uex)
     GROUP BY p.cnpj_uex
     ORDER BY 3 DESC
    SQL
  my ($ligadas) = $dbh->selectrow_array(<<~"SQL", undef, "$ibge");
    WITH ef AS ($EFETIVA)
    SELECT count(DISTINCT p.cnpj_uex) FROM clean.pdde_uex p JOIN ef ON ef.cnpj_uex = p.cnpj_uex WHERE p.codigo_ibge = ?
    SQL
  return {
    codigo_ibge  => "$ibge",
    ligadas      => 0 + ($ligadas // 0),
    nao_ligadas  => scalar @$rows,
    valor_nao_ligado => 0 + sprintf('%.2f', sum0(map { $_->{total} } @$rows)),
    uex          => $rows,
    versao       => $VERSAO,
  };
}

1;
