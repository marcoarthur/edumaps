package EduMaps::Model::FormacoesGestao;
use Mojo::Base -strict, -signatures;
use utf8;

# #993 (rodada PD, PD-06): a trilha curta de formação em gestão escolar. Um
# catálogo pequeno e curado que aponta a oferta oficial: o EduMaps não
# hospeda curso. Três abrangências:
#   * nacional e UF: a administração do EduMaps cadastra;
#   * a rede: a conta de rede cadastra as suas, e só as escolas dela veem.
# A ordem é pela abrangência (a rede, a UF, o nacional) e pelo nome: nunca
# por qualidade, nem "recomendado". A carga é a declarada pela oferta; a
# tela não promete o que o Censo vai contar. Item conferido há mais de 6
# meses leva o aviso "confira se ainda há turmas".

our @UFS = qw(AC AL AP AM BA CE DF ES GO MA MT MS MG PA PB PR PE PI RJ RN RS RO RR SC SP SE TO);
our %MODALIDADE = (online => 'a distância (on-line)', presencial => 'presencial', hibrida => 'híbrida');
our $MESES_CONFERENCIA = 6;

my $COLS = q{id, nome, ofertante, url, carga_horaria, modalidade, gratuito, sg_uf, tp_dependencia, co_municipio,
             fonte, observacao, conferido_em::text AS conferido_em,
             conferido_em < (?::date - interval '6 months') AS antiga,
             CASE WHEN tp_dependencia IS NOT NULL THEN 0 WHEN sg_uf IS NOT NULL THEN 1 ELSE 2 END AS ordem};
my $ORDEM = 'ORDER BY ordem, lower(nome), id';

sub _out ($r) {
  $r->{$_} += 0 for grep { defined $r->{$_} } qw(id carga_horaria tp_dependencia co_municipio);
  $r->{gratuito} = $r->{gratuito} ? \1 : \0;
  $r->{antiga}   = $r->{antiga} ? \1 : \0;
  $r->{escopo}   = defined $r->{tp_dependencia} ? 'rede' : defined $r->{sg_uf} ? 'uf' : 'nacional';
  $r->{oitenta_ou_mais} = $r->{carga_horaria} >= 80 ? \1 : \0;
  $r->{modalidade_rotulo} = $MODALIDADE{ $r->{modalidade} };
  delete $r->{ordem};
  return $r;
}

sub _texto ($v, $min, $max) {
  return undef unless defined $v && !ref $v;
  $v =~ s/^\s+|\s+$//g;
  return length($v) >= $min && length($v) <= $max ? $v : undef;
}

# Valida a entrada. Com uf => 1 aceita o sg_uf (a administração). Devolve
# (\%dados) ou (undef, 'mensagem').
sub validar ($class, $in, $hoje, %o) {
  return (undef, 'Corpo JSON inválido.') unless ref $in eq 'HASH';
  my %d;
  $d{nome} = _texto($in->{nome}, 3, 150) // return (undef, 'Informe o nome da formação (3 a 150 caracteres).');
  $d{ofertante} = _texto($in->{ofertante}, 2, 150) // return (undef, 'Informe quem oferece (2 a 150 caracteres).');
  $d{url} = $in->{url} // '';
  $d{url} =~ s/^\s+|\s+$//g;
  return (undef, 'Informe o link oficial da oferta (https://).') unless $d{url} =~ m{^https://\S+$} && length $d{url} <= 500;
  return (undef, 'Informe a carga horária declarada pela oferta, em horas (1 a 2000).')
    unless ($in->{carga_horaria} // '') =~ /^\d{1,4}$/ && $in->{carga_horaria} >= 1 && $in->{carga_horaria} <= 2000;
  $d{carga_horaria} = 0 + $in->{carga_horaria};
  return (undef, 'Modalidade: online, presencial ou hibrida.') unless $MODALIDADE{ $in->{modalidade} // '' };
  $d{modalidade} = $in->{modalidade};
  return (undef, 'Diga se a formação é gratuita.') unless defined $in->{gratuito};
  $d{gratuito} = $in->{gratuito} ? 1 : 0;
  $d{fonte} = _texto($in->{fonte}, 3, 300) // return (undef, 'Informe a fonte: onde a oferta foi conferida (3 a 300 caracteres).');
  return (undef, 'Data da conferência inválida (AAAA-MM-DD).') unless ($in->{conferido_em} // '') =~ /^\d{4}-\d{2}-\d{2}$/;
  return (undef, 'A data da conferência não pode ser futura.') if $in->{conferido_em} gt $hoje;
  $d{conferido_em} = $in->{conferido_em};
  my $obs = $in->{observacao};
  $d{observacao} = defined $obs && $obs =~ /\S/ ? (_texto($obs, 1, 300) // return (undef, 'A observação tem até 300 caracteres.')) : undef;
  $d{sg_uf} = undef;
  if ($o{uf} && defined $in->{sg_uf} && $in->{sg_uf} ne '') {
    return (undef, 'UF desconhecida.') unless grep { $_ eq $in->{sg_uf} } @UFS;
    $d{sg_uf} = $in->{sg_uf};
  }
  return (\%d);
}

# A UF de cada rede ([dep, mun]): pelo Censo das escolas do município.
sub _ufs_das_redes ($dbh, $redes) {
  return [] unless @$redes;
  my %mun = map { ($_->[1] => 1) } @$redes;
  return $dbh->selectcol_arrayref('SELECT DISTINCT sg_uf FROM clean.censo_escolas WHERE co_municipio = ANY(?) AND sg_uf IS NOT NULL',
    undef, [ keys %mun ]);
}

sub _listar ($dbh, $hoje, $ufs, $redes, %o) {
  my @w = $o{sem_nacional} ? () : ('(sg_uf IS NULL AND tp_dependencia IS NULL)');
  my @b = ($hoje);
  if ($o{todas_ufs}) { push @w, 'sg_uf IS NOT NULL' }
  elsif (@$ufs)      { push @w, 'sg_uf = ANY(?)'; push @b, $ufs }
  for my $r (@$redes) { push @w, '(tp_dependencia = ? AND co_municipio = ?)'; push @b, @$r }
  return [] unless @w;
  my $sql = "SELECT $COLS FROM clean.formacoes_gestao WHERE " . join(' OR ', @w) . " $ORDEM";
  return [ map { _out($_) } @{ $dbh->selectall_arrayref($sql, { Slice => {} }, @b) } ];
}

# A administração: as nacionais e as de UF (as das redes não).
sub para_admin ($class, $dbh, $hoje) { _listar($dbh, $hoje, [], [], todas_ufs => 1) }

# #1003 (GM-06): as indicações das redes dadas nas ofertas da lista:
# { formacao_id => [ { tp_dependencia, co_municipio, indicada_em } ] }.
sub _indicacoes ($dbh, $ids, $redes) {
  return {} unless @$ids && @$redes;
  my $w = join ' OR ', ('(tp_dependencia = ? AND co_municipio = ?)') x @$redes;
  my %h;
  for my $r (@{ $dbh->selectall_arrayref(<<~"SQL", { Slice => {} }, $ids, map { @$_ } @$redes) }) {
    SELECT formacao_id, tp_dependencia, co_municipio, indicada_em::text AS indicada_em
      FROM clean.formacoes_gestao_indicacoes WHERE formacao_id = ANY(?) AND ($w)
     ORDER BY tp_dependencia, co_municipio
    SQL
    push @{ $h{ $r->{formacao_id} } }, { tp_dependencia => 0 + $r->{tp_dependencia}, co_municipio => 0 + $r->{co_municipio},
      indicada_em => $r->{indicada_em} };
  }
  return \%h;
}

# A conta de rede: as das suas redes, as da UF delas e as nacionais. As
# nacionais e as da UF levam `indicacoes`: as redes da conta que as indicam.
sub para_rede ($class, $dbh, $redes, $hoje) {
  my $l = _listar($dbh, $hoje, _ufs_das_redes($dbh, $redes), $redes);
  my $ind = _indicacoes($dbh, [ map { $_->{id} } grep { $_->{escopo} ne 'rede' } @$l ], $redes);
  $_->{indicacoes} = $ind->{ $_->{id} } // [] for grep { $_->{escopo} ne 'rede' } @$l;
  return $l;
}

# #1003 (GM-06): a rede indica (ou deixa de indicar) uma oferta nacional ou
# da UF dela às suas escolas. 1, ou 0 se a oferta não é nacional nem da UF
# da rede.
sub indicar ($class, $dbh, $gestor_id, $id, $rede, $sim) {
  my ($ok) = $dbh->selectrow_array(<<~'SQL', undef, $id, $rede->[1]);
    SELECT 1 FROM clean.formacoes_gestao f
     WHERE f.id = ? AND f.tp_dependencia IS NULL
       AND (f.sg_uf IS NULL OR f.sg_uf IN (SELECT DISTINCT sg_uf FROM clean.censo_escolas WHERE co_municipio = ?))
    SQL
  return 0 unless $ok;
  if ($sim) {
    $dbh->do(<<~'SQL', undef, $id, @$rede, $gestor_id);
      INSERT INTO clean.formacoes_gestao_indicacoes (formacao_id, tp_dependencia, co_municipio, definido_por)
      VALUES (?, ?, ?, ?) ON CONFLICT DO NOTHING
      SQL
  } else {
    $dbh->do('DELETE FROM clean.formacoes_gestao_indicacoes WHERE formacao_id = ? AND tp_dependencia = ? AND co_municipio = ?',
      undef, $id, @$rede);
  }
  return 1;
}

# A escola: a rede dela, a UF dela e as nacionais. A escola privada não tem
# rede pública: só a UF e as nacionais.
# #999 (GM-05): sem a conta confirmada pela rede (rede => 0), só as nacionais
# e as da UF, que são públicas; a da rede é para as escolas dela.
sub para_escola ($class, $dbh, $inep, $hoje, %o) {
  my $com_rede = exists $o{rede} ? $o{rede} : 1;
  my $e = $dbh->selectrow_hashref(
    'SELECT tp_dependencia, co_municipio, sg_uf FROM clean.censo_escolas WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1',
    undef, 0 + $inep);
  my @redes = $com_rede && $e && $e->{tp_dependencia} =~ /^[123]$/ ? ([ $e->{tp_dependencia}, $e->{co_municipio} ]) : ();
  my $l = _listar($dbh, $hoje, $e && $e->{sg_uf} ? [ $e->{sg_uf} ] : [], \@redes);
  # #1003 (GM-06): "a sua rede indica", com a data. A ordem não muda.
  my $ind = _indicacoes($dbh, [ map { $_->{id} } @$l ], \@redes);
  for (@$l) { $_->{indicada_pela_rede} = $ind->{ $_->{id} }[0]{indicada_em} if $ind->{ $_->{id} } }
  return $l;
}

sub criar ($class, $dbh, $gestor_id, $d, $rede = undef) {
  my ($id) = $dbh->selectrow_array(<<~'SQL', undef,
    INSERT INTO clean.formacoes_gestao (nome, ofertante, url, carga_horaria, modalidade, gratuito, sg_uf, tp_dependencia, co_municipio,
                                        fonte, conferido_em, observacao, definido_por)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
    SQL
    @$d{qw(nome ofertante url carga_horaria modalidade gratuito)}, $rede ? (undef, @$rede) : ($d->{sg_uf}, undef, undef),
    @$d{qw(fonte conferido_em observacao)}, $gestor_id);
  return 0 + $id;
}

# O filtro do escopo: a rede dada, ou (undef) as da administração.
sub _escopo ($rede) {
  return $rede ? ('tp_dependencia = ? AND co_municipio = ?', @$rede) : ('tp_dependencia IS NULL');
}

# Edita o item do escopo. A rede não muda de rede; a administração pode
# mudar a UF (ou tornar nacional). 1 ou 0.
sub atualizar ($class, $dbh, $gestor_id, $id, $d, $rede = undef) {
  my ($w, @b) = _escopo($rede);
  my $n = $dbh->do(<<~"SQL", undef,
    UPDATE clean.formacoes_gestao
       SET nome = ?, ofertante = ?, url = ?, carga_horaria = ?, modalidade = ?, gratuito = ?, fonte = ?, conferido_em = ?,
           observacao = ?, sg_uf = CASE WHEN tp_dependencia IS NULL THEN ? ELSE NULL END, definido_por = ?, definido_em = now()
     WHERE id = ? AND $w
    SQL
    @$d{qw(nome ofertante url carga_horaria modalidade gratuito fonte conferido_em observacao sg_uf)}, $gestor_id, $id, @b);
  return $n > 0 ? 1 : 0;
}

sub remover ($class, $dbh, $id, $rede = undef) {
  my ($w, @b) = _escopo($rede);
  return $dbh->do("DELETE FROM clean.formacoes_gestao WHERE id = ? AND $w", undef, $id, @b) > 0 ? 1 : 0;
}

# O aviso que acompanha a lista, em toda tela.
sub aviso ($class) {
  return 'As ofertas apontam o site oficial: a inscrição e o curso são lá. A carga horária é a declarada pela oferta; '
    . 'o Censo Escolar pergunta à escola pela formação continuada de 80 horas ou mais, e a escola é quem declara. '
    . 'A ordem é a rede, a UF e o nacional, e depois o nome: não é ranking nem recomendação.';
}

1;
