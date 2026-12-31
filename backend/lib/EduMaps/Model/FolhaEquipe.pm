package EduMaps::Model::FolhaEquipe;
use utf8;
use Mojo::Base -base, -signatures;

# #1116 (rodada BP, BP-01): a equipe da escola e da rede pela folha do SIOPE.
#  * escola (conta do gestor): a composição da equipe por função e vínculo,
#    ao lado da rede, e quem da equipe trabalha também em outra escola da
#    rede, com a outra escola;
#  * rede (conta da rede): a equipe de cada escola, quem está em 2 ou mais
#    escolas, quem está só no total da Secretaria e a busca pelo nome dentro
#    da rede ("onde X está lotado").
# A busca pelo nome fica no escopo da conta (D-BP-1); nenhum CPF sai daqui e
# não há contato de pessoas (D-BP-2). As contagens vêm da
# analytics.folha_equipe_escola; os nomes, da folha, na hora.

our $METODO = 'equipe-v1';
# #1149 (rodada FM): o histórico do método, para o cartão de /fontes.
our @HISTORICO = (
  { versao => 'equipe-v1', data => '2026-12-30', mudou => 'A equipe de cada escola na folha do SIOPE no mês de referência da rede: as pessoas contadas uma vez por escola, por função (magistério, auxiliar, apoio e administração) e por vínculo, e quem está em mais de uma escola da rede (#1116, #1120).' },
);
our $COMO = 'A pessoa é o CPF mascarado mais o nome, contada uma vez por escola (o SIOPE repete a pessoa em linhas '
  . 'por fonte de recurso). Funções: magistério (como o município declarou ao SIOPE), auxiliar educacional, e apoio e '
  . 'administração (secretaria escolar, alimentação, manutenção). Quem tem duas funções ou dois vínculos na escola '
  . 'conta nos dois. O mês é o mais recente com a maior parte da folha em escola, fora janeiro (nas férias, os '
  . 'temporários ainda não foram contratados).';
our $AVISO = 'A folha é a que o município declarou ao SIOPE: quem é pago por outra fonte não aparece, e a escola de '
  . 'cada pessoa é a da declaração.';
our $BUSCA_MIN = 3;
our $BUSCA_MAX = 50;

my $MES_SQL = q{CASE left(r.mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
  WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
  WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END};
my %MES_NOME = (1 => 'Janeiro', 2 => 'Fevereiro', 3 => 'Março', 4 => 'Abril', 5 => 'Maio', 6 => 'Junho',
  7 => 'Julho', 8 => 'Agosto', 9 => 'Setembro', 10 => 'Outubro', 11 => 'Novembro', 12 => 'Dezembro');
my %FUNCAO = (magisterio => 'magistério', auxiliar => 'auxiliar educacional', apoio => 'apoio e administração');
my %VINCULO = (efetivo => 'efetivo', temporario => 'temporário', outro => 'outro vínculo');

sub _pct ($n, $d) { $d ? 0 + sprintf('%.1f', 100 * $n / $d) : undef }

# O ano e o mês. Sem $cod_inep, a regra da analytics.folha_mes_ref (#1120),
# a mesma do indício de acúmulo: o mês mais recente fora janeiro (as férias)
# e com a maior parte das pessoas em escola (um mês que chegou só no total da
# Secretaria, como Cuiabá de julho de 2026 em diante, está parcial). O ano
# padrão é o mais recente com mês completo. Com $cod_inep, o mês também
# precisa ter a escola.
sub _ano_mes ($class, $dbh, $cod6, $ano = undef, $cod_inep = undef) {
  my $m = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $cod_inep, $cod6);
    SELECT e.ano, e.mes,
           (e.mes <> 1 AND coalesce(sum(e.pessoas) FILTER (WHERE e.cod_inep <> 99999999), 0)
                        >= coalesce(sum(e.pessoas) FILTER (WHERE e.cod_inep = 99999999), 0)) AS completo,
           bool_or(e.cod_inep = ?::bigint) AS tem_escola
      FROM analytics.folha_equipe_escola e WHERE e.cod6 = ?
     GROUP BY 1, 2 ORDER BY 1 DESC, 2 DESC
    SQL
  my %vistos; my $anos = [ grep { !$vistos{$_}++ } map { 0 + $_->{ano} } @$m ];
  my $ok = sub ($x) { !defined $cod_inep || $x->{tem_escola} };
  my @cand = defined $ano && grep({ $_ == $ano } @$anos) ? grep { $_->{ano} == $ano } @$m : @$m;
  my ($x) = grep { $_->{completo} && $ok->($_) } @cand;
  ($x) = grep { $ok->($_) } @cand unless $x;
  $x //= $cand[0];
  return ($anos, undef, undef) unless $x;
  return ($anos, 0 + $x->{ano}, 0 + $x->{mes});
}

sub _nome_municipio ($class, $dbh, $cod6) {
  my ($n) = $dbh->selectrow_array(q{SELECT nome_municipio || ' (' || sigla_uf || ')' FROM clean.malha_municipio
    WHERE left(codigo_ibge::text, 6) = ? LIMIT 1}, undef, $cod6);
  ($n) = $dbh->selectrow_array(q{SELECT no_municipio || ' (' || sg_uf || ')' FROM clean.censo_escolas
    WHERE left(co_municipio::text, 6) = ? ORDER BY nu_ano_censo DESC LIMIT 1}, undef, $cod6) unless defined $n;
  return $n // $cod6;
}

sub _escolas_nomes ($class, $dbh, $ineps) {
  return {} unless @$ineps;
  return { map { ($_->[0] => $_->[1]) } @{ $dbh->selectall_arrayref(<<~'SQL', undef, $ineps) } };
    SELECT DISTINCT ON (co_entidade) co_entidade, no_entidade
      FROM clean.censo_escolas WHERE co_entidade = ANY(?) ORDER BY co_entidade, nu_ano_censo DESC
    SQL
}

sub _composicao ($x) {
  return undef unless $x;
  return {
    pessoas => $x->{pessoas},
    funcoes => [ map { { funcao => $_, rotulo => $FUNCAO{$_}, n => $x->{$_ eq 'magisterio' ? 'magisterio' : $_} } } qw(magisterio auxiliar apoio) ],
    vinculos => [ { vinculo => 'efetivo', rotulo => $VINCULO{efetivo}, n => $x->{efetivos} },
                  { vinculo => 'temporario', rotulo => $VINCULO{temporario}, n => $x->{temporarios} },
                  { vinculo => 'outro', rotulo => $VINCULO{outro}, n => $x->{outros} } ],
    pct_temporarios => _pct($x->{temporarios}, $x->{pessoas}),
    multi_escola => $x->{multi_escola},
  };
}

# As linhas da folha de pessoas dadas no mês, numa rede: [pessoa, escola, função, vínculo, carga].
sub _linhas ($class, $dbh, $cod6, $ano, $mes, %f) {
  my (@w, @b) = ();
  if ($f{cod_inep})  { push @w, 'r.cpf || r.nome_profissional IN (SELECT cpf || nome_profissional FROM clean.remuneracao_municipal x WHERE x.cod_inep = ? AND x.cod_municipio = ? AND x.ano = ? AND ' . ($MES_SQL =~ s/r\.mes/x.mes/r) . ' = ?)'; push @b, $f{cod_inep}, $cod6, $ano, $mes }
  if (defined $f{nome}) { push @w, 'r.nome_profissional ILIKE ?'; push @b, '%' . $f{nome} . '%' }
  my $where = join ' AND ', @w;
  return $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $cod6, $ano, $mes, @b);
    SELECT r.cpf || '|' || r.nome_profissional AS chave, r.nome_profissional AS nome,
           CASE WHEN r.cod_inep IS NULL OR r.cod_inep IN (99999999, 99999998) THEN NULL ELSE r.cod_inep END AS cod_inep,
           r.escola, analytics.folha_funcao(r.tipo, r.categoria) AS funcao, analytics.folha_vinculo(r.situacao) AS vinculo,
           max(r.carga_horaria) AS carga
      FROM clean.remuneracao_municipal r
     WHERE r.cod_municipio = ? AND r.ano = ? AND $MES_SQL = ? AND r.cpf IS NOT NULL AND $where
     GROUP BY 1, 2, 3, 4, 5, 6
    SQL
}

# Junta as linhas por pessoa: escolas (com o nome), funções, vínculos e a carga
# (uma vez por escola, função e carga, como no indício de acúmulo).
sub _pessoas ($class, $dbh, $linhas) {
  my %nome_esc = %{ $class->_escolas_nomes($dbh, [ grep { defined } map { $_->{cod_inep} } @$linhas ]) };
  my (%p, @ordem);
  for my $l (@$linhas) {
    my $p = $p{ $l->{chave} } //= do { push @ordem, $l->{chave}; { nome => $l->{nome}, escolas => {}, funcoes => {}, vinculos => {}, carga => 0, secretaria => \0 } };
    if (defined $l->{cod_inep}) { $p->{escolas}{ $l->{cod_inep} } //= $nome_esc{ $l->{cod_inep} } // $l->{escola} // "INEP $l->{cod_inep}" }
    else { $p->{secretaria} = \1 }
    $p->{funcoes}{ $FUNCAO{ $l->{funcao} } } = 1;
    $p->{vinculos}{ $VINCULO{ $l->{vinculo} } } = 1;
    $p->{carga} += $l->{carga} // 0;
  }
  return [ map {
    my $p = $p{$_};
    +{ nome => $p->{nome}, secretaria => $p->{secretaria}, carga => $p->{carga},
       escolas => [ map { { cod_inep => 0 + $_, nome => $p->{escolas}{$_} } } sort { $p->{escolas}{$a} cmp $p->{escolas}{$b} } keys %{ $p->{escolas} } ],
       funcoes => [ sort keys %{ $p->{funcoes} } ], vinculos => [ sort keys %{ $p->{vinculos} } ] }
  } @ordem ];
}

# A equipe da escola, para o gestor dela.
sub escola ($class, $dbh, $cod_inep, %o) {
  my ($cod6) = $dbh->selectrow_array(
    'SELECT cod6 FROM analytics.folha_equipe_escola WHERE cod_inep = ? ORDER BY ano DESC, mes DESC LIMIT 1', undef, $cod_inep);
  return { tem_folha => \0, metodo => $METODO, como => $COMO, aviso => $AVISO } unless defined $cod6;
  my ($anos, $ano, $mes) = $class->_ano_mes($dbh, $cod6, $o{ano}, $cod_inep);
  my $esc = $dbh->selectrow_hashref('SELECT * FROM analytics.folha_equipe_escola WHERE ano = ? AND mes = ? AND cod6 = ? AND cod_inep = ?',
    undef, $ano, $mes, $cod6, $cod_inep);
  my $rede = $dbh->selectrow_hashref(<<~'SQL', undef, $ano, $mes, $cod6);
    SELECT count(*)::int AS escolas, sum(pessoas)::int AS pessoas, sum(temporarios)::int AS temporarios
      FROM analytics.folha_equipe_escola WHERE ano = ? AND mes = ? AND cod6 = ? AND cod_inep <> 99999999
    SQL
  my $pessoas = $esc && !$o{sem_nomes} ? $class->_pessoas($dbh, $class->_linhas($dbh, $cod6, $ano, $mes, cod_inep => $cod_inep)) : [];
  # quem da equipe está também em outra escola da rede
  my @outras = map {
    my $p = $_;
    my @o = grep { $_->{cod_inep} != $cod_inep } @{ $p->{escolas} };
    @o ? { nome => $p->{nome}, outras => \@o, funcoes => $p->{funcoes}, vinculos => $p->{vinculos}, secretaria => $p->{secretaria} } : ()
  } @$pessoas;
  @outras = sort { $a->{nome} cmp $b->{nome} } @outras;
  return {
    tem_folha => ($esc ? \1 : \0), ano => $ano, anos => $anos, mes => $mes, mes_nome => $MES_NOME{$mes},
    escola => _composicao($esc),
    rede => { escolas => $rede->{escolas}, pessoas => $rede->{pessoas},
              pct_temporarios => _pct($rede->{temporarios} // 0, $rede->{pessoas}) },
    tambem_em_outra => \@outras,
    metodo => $METODO, como => $COMO, aviso => $AVISO,
  };
}

# #1122 (rodada EQ, EQ-02): a equipe da escola em público, só contagens (a
# composição, a parte de temporários ao lado da rede e quantos estão em outra
# escola). Os nomes ficam nas contas; a lista da folha pública segue como está.
sub escola_publica ($class, $dbh, $cod_inep, %o) {
  my $r = $class->escola($dbh, $cod_inep, %o, sem_nomes => 1);
  delete $r->{tambem_em_outra};
  return $r;
}

# A equipe das redes municipais do vínculo, para a conta da rede (com a busca
# pelo nome dentro da rede).
sub rede ($class, $dbh, $vinculos, %o) {
  my @mun = grep { 0 + $_->{tp_dependencia} == 3 } @$vinculos;
  my $nome = defined $o{nome} ? ($o{nome} =~ s/^\s+|\s+$//gr) : undef;
  $nome = undef if defined $nome && length($nome) < $BUSCA_MIN;
  my @redes;
  for my $v (@mun) {
    my $cod6 = substr($v->{co_municipio}, 0, 6);
    my ($anos, $ano, $mes) = $class->_ano_mes($dbh, $cod6, $o{ano});
    my $r = { co_municipio => 0 + $v->{co_municipio}, municipio => $v->{no_municipio} // $class->_nome_municipio($dbh, $cod6), anos => $anos, ano => $ano, mes => $mes,
              mes_nome => (defined $mes ? $MES_NOME{$mes} : undef) };
    if (defined $ano) {
      my $linhas = $dbh->selectall_arrayref('SELECT * FROM analytics.folha_equipe_escola WHERE ano = ? AND mes = ? AND cod6 = ?',
        { Slice => {} }, $ano, $mes, $cod6);
      my ($sec) = grep { $_->{cod_inep} == 99999999 } @$linhas;
      my @esc = grep { $_->{cod_inep} != 99999999 } @$linhas;
      my %nomes = %{ $class->_escolas_nomes($dbh, [ map { $_->{cod_inep} } @esc ]) };
      my ($multi) = $dbh->selectrow_array(<<~"SQL", undef, $cod6, $ano, $mes);
        SELECT count(*) FROM (
          SELECT 1 FROM clean.remuneracao_municipal r
           WHERE r.cod_municipio = ? AND r.ano = ? AND $MES_SQL = ? AND r.cpf IS NOT NULL
             AND r.cod_inep IS NOT NULL AND r.cod_inep NOT IN (99999999, 99999998)
           GROUP BY r.cpf, r.nome_profissional HAVING count(DISTINCT r.cod_inep) >= 2) x
        SQL
      my $tot = 0; my $tmp = 0;
      $tot += $_->{pessoas} for @esc;
      $tmp += $_->{temporarios} for @esc;
      $r->{escolas} = [ sort { ($b->{pct_temporarios} // 0) <=> ($a->{pct_temporarios} // 0) || $a->{nome} cmp $b->{nome} }
        map { +{ cod_inep => 0 + $_->{cod_inep}, nome => $nomes{ $_->{cod_inep} } // "INEP $_->{cod_inep}", %{ _composicao($_) } } } @esc ];
      $r->{pessoas_multi_escola} = 0 + ($multi // 0);
      $r->{so_secretaria} = $sec ? $sec->{pessoas} : 0;
      $r->{pct_temporarios} = _pct($tmp, $tot);
      require EduMaps::Model::FolhaEfetivos;   # #1121 (EQ-01): os efetivos do PNE, no mesmo mês
      $r->{efetivos} = EduMaps::Model::FolhaEfetivos->rede_mes($dbh, $cod6, $ano, $mes);
      $r->{busca} = defined $nome ? do {
        my $ps = $class->_pessoas($dbh, $class->_linhas($dbh, $cod6, $ano, $mes, nome => $nome));
        my @ord = sort { $a->{nome} cmp $b->{nome} } @$ps;
        { termo => $nome, total => scalar @ord, pessoas => [ grep { defined } @ord[0 .. ($#ord < $BUSCA_MAX - 1 ? $#ord : $BUSCA_MAX - 1)] ] };
      } : undef;
    }
    push @redes, $r;
  }
  return {
    redes => \@redes, busca_min => $BUSCA_MIN, busca_max => $BUSCA_MAX,
    estadual_sem_folha => ((grep { 0 + $_->{tp_dependencia} == 2 } @$vinculos) ? \1 : \0),
    metodo => $METODO, como => $COMO, aviso => $AVISO,
  };
}

1;
