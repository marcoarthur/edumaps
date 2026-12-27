package EduMaps::Model::EscolaSituacao;
use Mojo::Base -strict, -signatures;
use utf8;

# #1081 (BU-01): a situação de funcionamento da escola no Censo Escolar
# mais recente dela. O perfil analítico compara a escola com as escolas em
# funcionamento; a paralisada ou extinta não tem essas comparações, e antes
# chegava como "Escola não encontrada" (o conselheiro não sabia se a escola
# fechou ou se o EduMaps falhou).

# tp_situacao_funcionamento do Censo: 1 em atividade, 2 paralisada,
# 3 extinta (no ano do Censo), 4 extinta em anos anteriores.
our %SITUACAO = (
  1 => ['em_atividade', 'em atividade'],
  2 => ['paralisada',   'paralisada'],
  3 => ['extinta',      'extinta'],
  4 => ['extinta',      'extinta'],
);
our %ETAPA_IDEB = (fundamental_i => 'anos iniciais', fundamental_ii => 'anos finais', ensino_medio => 'ensino médio');

# A escola no Censo mais recente dela, ou undef se o INEP não está no Censo.
sub da_escola ($class, $dbh, $inep) {
  my $e = $dbh->selectrow_hashref(<<~'SQL', undef, $inep);
    SELECT co_entidade::text AS codigo_inep, no_entidade AS escola, no_municipio AS municipio, sg_uf AS uf,
           nu_ano_censo AS ano_censo, tp_situacao_funcionamento AS codigo
      FROM clean.censo_escolas WHERE co_entidade = ?
     ORDER BY nu_ano_censo DESC LIMIT 1
    SQL
  return undef unless $e;
  my ($situacao, $rotulo) = @{ $SITUACAO{ $e->{codigo} // 0 } // ['sem_informacao', 'sem a situação informada'] };
  my $ativa = $situacao eq 'em_atividade';
  my $r = { %$e, ano_censo => 0 + $e->{ano_censo}, situacao => $situacao, rotulo => $rotulo, em_funcionamento => ($ativa ? \1 : \0) };
  delete $r->{codigo};
  return $r if $ativa;

  my ($ultimo) = $dbh->selectrow_array(
    'SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE co_entidade = ? AND tp_situacao_funcionamento = 1', undef, $inep);
  $r->{ultimo_censo_em_atividade} = defined $ultimo ? 0 + $ultimo : undef;
  my $ideb = $dbh->selectrow_hashref(<<~'SQL', undef, $inep);
    SELECT ano, etapa, ideb_observado::float AS valor FROM clean.ideb_notas_escolas
     WHERE id_escola = ? AND ideb_observado IS NOT NULL
     ORDER BY ano DESC, ideb_observado DESC LIMIT 1
    SQL
  $r->{ultimo_ideb} = $ideb ? { ano => 0 + $ideb->{ano}, etapa => $ideb->{etapa},
    rotulo_etapa => $ETAPA_IDEB{ $ideb->{etapa} } // $ideb->{etapa}, valor => 0 + $ideb->{valor} } : undef;
  $r->{frase} = frase($r);
  return $r;
}

sub _decimal ($v) { (my $s = sprintf '%.1f', $v) =~ tr/./,/; $s }

sub frase ($r) {
  my @f = ("Esta escola está $r->{rotulo} no Censo Escolar de $r->{ano_censo}.");
  push @f, "O último Censo em que ela funcionou é o de $r->{ultimo_censo_em_atividade}."
    if defined $r->{ultimo_censo_em_atividade} && $r->{ultimo_censo_em_atividade} < $r->{ano_censo};
  push @f, sprintf('O último IDEB dela é de %d (%s): %s.', $r->{ultimo_ideb}{ano}, $r->{ultimo_ideb}{rotulo_etapa}, _decimal($r->{ultimo_ideb}{valor}))
    if $r->{ultimo_ideb};
  push @f, 'O perfil compara a escola com as escolas em funcionamento; por isso, sem as comparações.';
  return join ' ', @f;
}

1;
