package EduMaps::Roles::Business::SchoolNetwork::Analytic;
use Mojo::Base -role, -signatures;
use Carp qw(croak);

requires qw(schema);

=head2 performance($params)

Agregados de desempenho em exames (IDEB/SAEB) da rede de um município.

=head3 Parameters

=over 4

=item * C<codigo_ibge> (String) - Código IBGE do município (7 dígitos)

=item * C<rede> (String, optional) - Tipo de administração
(federal|estadual|municipal|privada)

=item * C<etapa> (String, optional) - Etapa de ensino
(fundamental_i|fundamental_ii|ensino_medio)

=item * C<desde> (Int, optional) - Ano inicial da série

=item * C<ate> (Int, optional) - Ano final da série

=back

=head3 Returns

=over 4

=item * (ArrayRef[HashRef]) - Série agregada por (ano, rede, etapa):
  - rede/etapa/ano: Identificação
  - numero_escolas: Escolas com IDEB no ano (as que estão na planilha do
    INEP sem nota não contam, #479); é o número de escolas da média ideb_medio
  - ideb_medio: o IDEB oficial da rede no município, como o INEP divulga
    (#919); sem ele, a média das escolas. ideb_origem diz qual ('inep' ou
    'media_escolas'); ideb_media_escolas é sempre a média das escolas
  - nota_matematica, nota_portugues, nota_media, aprovacao_media: com o IDEB
    oficial (ideb_origem 'inep'), as da rede como o INEP divulga (#928;
    undef onde o INEP não divulga); sem ele, as médias das escolas.
    nota_matematica_media_escolas, nota_portugues_media_escolas,
    nota_media_escolas e aprovacao_media_escolas são sempre as médias

=back

=cut

my @PARTES = qw(nota_matematica nota_portugues nota_media aprovacao_media);
my %ESCOLAS = (nota_matematica => 'nota_matematica_media_escolas', nota_portugues => 'nota_portugues_media_escolas',
               nota_media => 'nota_media_escolas', aprovacao_media => 'aprovacao_media_escolas');

sub performance($self, $params = {}) {
  my $rs = $self->schema->resultset('IdebNotasEscolas');

  croak "Need codigo_ibge" unless $params->{codigo_ibge};

  my $search = { co_municipio => $params->{codigo_ibge} };
  if (my $rede = $params->{rede}) {
    $search->{rede} = $self->_capitalize(lc $rede);
  }

  my $etapa = $params->{etapa} // [qw/fundamental_i fundamental_ii ensino_medio/];
  $etapa = [$etapa] unless ref $etapa;
  $search->{etapa} = { -in => $etapa };

  if ($params->{desde} || $params->{ate}) {
    my $range = {};
    $range->{'>='} = $params->{desde} if $params->{desde};
    $range->{'<='} = $params->{ate} if $params->{ate};
    $search->{ano} = $range;
  }

  my $results = $rs->search_rs($search)
  ->columns([
    'rede', 'etapa', 'ano',
    # #479 (RP-03): só as escolas com IDEB; a planilha do INEP lista também
    # as escolas sem nota, que não entram na média.
    { numero_escolas => { count => 'ideb_observado' } },
    { ideb_medio => { avg => 'ideb_observado' } },
    { nota_matematica => { avg => 'nota_matematica' } },
    { nota_portugues => { avg => 'nota_portugues' } },
    { nota_media => { avg => 'nota_media' } },
    { aprovacao_media => { avg => 'aprovacao_si_4' } },
  ])
  ->group_by([qw/rede etapa ano/])
  ->order_by({ -asc => 'ano' });

  my @out;
  my $rows = $results->as_hash->get_all;
  $rows->each(sub {
    my $row = $_;
    push @out, {
      rede => $row->{rede},
      etapa => $row->{etapa},
      ano => $row->{ano},
      numero_escolas => $row->{numero_escolas},
      ideb_medio => $self->_num($row->{ideb_medio}),
      nota_matematica => $self->_num($row->{nota_matematica}),
      nota_portugues => $self->_num($row->{nota_portugues}),
      nota_media => $self->_num($row->{nota_media}),
      aprovacao_media => $self->_num($row->{aprovacao_media}),
    };
  });

  # #919 (IO-01): o IDEB oficial da rede (clean.ideb_redes) no lugar da média.
  my $dbh = $self->schema->storage->dbh;
  my %oficial;
  if ($dbh->selectrow_array(q{SELECT to_regclass('clean.ideb_redes')})) {
    my $o = $dbh->selectall_arrayref(<<~'SQL', undef, $params->{codigo_ibge});
      SELECT rede, etapa, ano, ideb_observado::float, nota_matematica, nota_portugues, nota_media, aprovacao_si_4
        FROM clean.ideb_redes
       WHERE codigo_ibge = ?::int AND rede IN ('municipal', 'estadual', 'federal') AND ideb_observado IS NOT NULL
      SQL
    $oficial{"$_->[0]|$_->[1]|$_->[2]"} = [ @$_[3 .. 7] ] for @$o;
  }
  for my $r (@out) {
    $r->{ideb_media_escolas} = $r->{ideb_medio};
    my $of = $oficial{ lc($r->{rede} // '') . "|$r->{etapa}|$r->{ano}" };
    $r->{ideb_origem} = defined $of ? 'inep' : 'media_escolas';
    # #928 (CR-03): as partes (nota, SAEB e aprovação) da mesma fonte do IDEB
    $r->{ $ESCOLAS{$_} } = $r->{$_} for @PARTES;
    next unless defined $of;
    $r->{ideb_medio} = sprintf('%.1f', $of->[0]);
    @$r{@PARTES} = map { defined $_ ? sprintf('%.2f', $_) : undef } @$of[1 .. 4];
  }

  return \@out;
}

sub _num($self, $v) {
  return undef unless defined $v;
  return $v =~ /\./ ? sprintf('%.2f', $v) : $v;
}

sub _capitalize($self, $word) {
  return ucfirst lc $word;
}

1;