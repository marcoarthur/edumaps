package EduMaps::Controller::School;
use EduMaps::Model::Mercado ();   # #634: as camadas
use Mojo::Base 'EduMaps::Controller::Base', -signatures;

has default_distance => 10;
has default_limit => 10;

sub _not_found_msg($self, $params) {
  if ( keys $params->%* ) {
    my $params_str = join(
      "\n",
      map { sprintf(qq/%s => %s/, $_, $params->{$_}) } keys $params->%* 
    );
    return "Dados não encontrados com os parametros:\n" . $params_str;
  } else {
    return "Não encontrado";
  }
}

sub info($self){
  my $v = $self->validation;
  my $model = $self->instantiate_model(model => 'School');
  my $params = {codigo_inep => $self->param('cod_inep')};
  my $result = $model->info($params);
  unless($result) {
    return $self->render(
      json => { error => $self->_not_found_msg($params) }, status => 404
    );
  }

  $self->render(json => $result);
};

sub panel_info($self){
  my $v = $self->validation;
  my $model = $self->instantiate_model(model => 'School');
  my $params = {cod_inep => $self->param('cod_inep')};
  my $result = $model->panel_info($params);

  unless($result) {
    return $self->render(
      json => { error => $self->_not_found_msg($params) }, status => 404
    );
  }

  $self->render(json => $result);
}

# Perfil analítico da escola (issue #105): ponte síncrona para o serviço
# edumapsr/Plumber (POST /school_profile). O serviço devolve o payload
# pronto para o painel do gestor. Erro de cliente do serviço
# (co_entidade inexistente -> 400) é propagado como 400; indisponibilidade
# do serviço analítico vira 503.
sub profile($self) {
  my $params = { co_entidade => $self->param('cod_inep') };

  # #1081: o INEP fora do Censo é 404; a escola paralisada ou extinta tem o
  # perfil com a situação dela (o serviço R só compara as em funcionamento).
  require EduMaps::Model::EscolaSituacao;
  my $sit = EduMaps::Model::EscolaSituacao->da_escola($self->app->schema->storage->dbh, $params->{co_entidade});
  return $self->render(status => 404, json => { erro => 'escola_nao_encontrada',
      error => "Escola não encontrada no Censo Escolar: INEP $params->{co_entidade}" })
    unless $sit;
  return $self->render(json => { analysis => 'school_profile', fora_de_funcionamento => $sit })
    unless ${ $sit->{em_funcionamento} };

  my $result = eval { $self->analytics->run_school_profile($params) };

  if (my $err = $@) {
    my $is_client_error = $err =~ /retornou 400/;
    my $status = $is_client_error ? 400 : 503;

    # Limpa prefixo/origem do croak (path/linha) — não vazar interno.
    (my $msg = "$err") =~ s/^\QAnalytics:\E\s*//;
    $msg =~ s/^\Qschool_profile\E\s+retornou\s+\d+:\s*//;
    $msg =~ s/\s+at\s+\S+\s+line\s+\d+.*$//s;
    $msg =~ s/\s+$//;

    $self->app->log->error(
      "school_profile[$params->{co_entidade}]: $err"
    );

    return $self->render(
      json => {
        error => $is_client_error
          ? $msg
          : 'Perfil da escola temporariamente indisponível',
      },
      status => $status,
    );
  }

  $self->render(json => $result);
}

# IVET materializado (#296): última medição vigente da escola em
# analytics.ivet_escola (job refresh_ivet, fila analytics). Escola nunca
# medida -> 404; indisponibilidade do banco -> 500. NULL (ivet/blocos
# ausentes) propaga como JSON null — ausência nunca vira 0 (#154).
sub ivet($self) {
  my $co = $self->param('cod_inep');
  my $model = $self->instantiate_model(model => 'Ivet::Escola');

  my $result = eval { $model->latest($co) };

  if (my $err = $@) {
    $self->app->log->error("school_ivet[$co]: $err");
    return $self->render(
      json   => { error => 'Medição do IVET temporariamente indisponível' },
      status => 500,
    );
  }

  return $self->render(
    json   => { error => 'Escola sem medição do IVET' },
    status => 404,
  ) unless $result;

  $self->render(json => $result);
}

# Isócrona da escola (#296, PR2): células H3 da área de influência
# vigente em clean.isocrona_escolar (15 min a pé, r9; 45 min de carro,
# r7). ?tempo=15|45 filtra a faixa. A conversão célula -> polígono é do
# frontend (h3-js) — o backend não tem H3. Escola fora da cobertura
# (nunca extraída) -> 404; tempo inválido -> 400. populacao NULL = sem
# dado de população na célula (#154), nunca 0.
# #429 (AN-10 da P3): "quantas crianças em idade escolar há em volta da
# unidade, e quem as atende?". Público. raio = 500, 1000 (padrão) ou 2000 m.
# #780 (DS-03): a evolução das matrículas da escola nas edições do Censo.
sub matriculas($self) {
  require EduMaps::Model::MatriculasSerie;
  $self->render(json => EduMaps::Model::MatriculasSerie->escola($self->app->schema->storage->dbh, $self->param('cod_inep')));
}

# #798 (DU-02): as escolas públicas vizinhas na mesma etapa. raio = 500, 1000 (padrão) ou 2000 m.
sub matriculas_vizinhas($self) {
  require EduMaps::Model::MatriculasSerie;
  my $raio = $self->param('raio') // 1000;
  return $self->render(json => { error => 'Parâmetro raio deve ser 500, 1000 ou 2000' }, status => 400)
    unless $raio =~ /^(500|1000|2000)$/;
  $self->render(json => EduMaps::Model::MatriculasSerie->vizinhas($self->app->schema->storage->dbh, $self->param('cod_inep'), 0 + $raio));
}

sub mercado($self) {
  my $raio = $self->param('raio') // 1000;
  return $self->render(json => { error => 'Parâmetro raio deve ser 500, 1000 ou 2000' }, status => 400)
    unless $raio =~ /^(500|1000|2000)$/;
  my $r = $self->instantiate_model(model => 'Mercado')->em_volta($self->param('cod_inep'), 0 + $raio);
  return $self->render(json => { error => 'Escola não encontrada no Censo Escolar' }, status => 404)
    if ($r->{erro} // '') eq 'escola_inexistente';
  $self->render(json => $r);
}

# #634: o mercado em volta de um ponto livre (lat, lon em graus, no Brasil).
sub mercado_ponto($self) {
  my ($lat, $lon, $raio) = map { $self->param($_) } qw(lat lon raio);
  $raio //= 1000;
  my $num = qr/^-?\d{1,3}(?:\.\d+)?$/;
  return $self->render(json => { error => 'Parâmetros lat e lon (graus) obrigatórios; raio deve ser 500, 1000 ou 2000' }, status => 400)
    unless defined $lat && defined $lon && $lat =~ $num && $lon =~ $num && $raio =~ /^(500|1000|2000)$/
      && abs($lat) <= 90 && abs($lon) <= 180;
  # #1088 (MV-02): a escola cujo lugar o mantenedor marcou no mapa (opcional)
  my $inep = $self->param('inep');
  return $self->render(json => { error => 'inep deve ter 8 dígitos' }, status => 400)
    if defined $inep && $inep !~ /^\d{8}$/;
  my $r = $self->instantiate_model(model => 'Mercado')->em_volta_ponto(0 + $lat, 0 + $lon, 0 + $raio, $inep);
  return $self->render(json => { error => 'O ponto não cai em nenhum município do Brasil' }, status => 404)
    if ($r->{erro} // '') eq 'fora_do_brasil';
  $self->render(json => $r);
}

# #634: o município escolhido no mapa: o nome e a caixa, para enquadrar o mapa.
sub mercado_municipio($self) {
  my $m = $self->app->schema->storage->dbh->selectrow_hashref(q{
    SELECT codigo_ibge, nome_municipio AS nome, sigla_uf AS uf,
           ST_XMin(geometry)::float AS oeste, ST_YMin(geometry)::float AS sul,
           ST_XMax(geometry)::float AS leste, ST_YMax(geometry)::float AS norte
      FROM clean.malha_municipio WHERE codigo_ibge = ? AND geometry IS NOT NULL}, undef, $self->param('codigo_ibge'));
  return $self->render(json => { error => 'Município sem malha' }, status => 404) unless $m;
  $self->render(json => { codigo_ibge => $m->{codigo_ibge}, nome => $m->{nome}, uf => $m->{uf},
    bbox => [ @$m{qw(oeste sul leste norte)} ] });
}

# #645 (QV-03 da P6): as crianças do município longe da escola com a etapa.
sub mercado_longe($self) {
  my $camada = $self->param('camada') // 'idade_0_4';
  return $self->render(json => { error => 'camada deve ser uma faixa de idade (idade_0_4, idade_5_9, idade_10_14, idade_15_19)' }, status => 400)
    unless $EduMaps::Model::Mercado::ETAPA_LONGE{$camada};
  my $r = $self->instantiate_model(model => 'Mercado')->longe_da_oferta($self->param('codigo_ibge'), $camada);
  return $self->render(json => { error => 'Município sem malha' }, status => 404) if ($r->{erro} // '') eq 'municipio';
  $self->res->headers->cache_control('public, max-age=3600');
  $self->render(json => $r);
}

# #641 (QM-03 da P3): as escolas da caixa que oferecem a etapa da camada.
sub mercado_escolas($self) {
  my $camada = $self->param('camada') // 'idade_0_4';
  my @b = split /,/, ($self->param('bbox') // '');
  return $self->render(json => { error => 'bbox=oeste,sul,leste,norte (graus) e camada válida obrigatórios' }, status => 400)
    unless @b == 4 && !(grep { !/^-?\d{1,3}(?:\.\d+)?$/ } @b) && $b[0] < $b[2] && $b[1] < $b[3]
      && $EduMaps::Model::Mercado::ETAPA_CAMADA{$camada};
  my $r = $self->instantiate_model(model => 'Mercado')->escolas_na_caixa(@b, $camada);
  return $self->render(json => { error => 'Área grande demais: aproxime o mapa', escolas => $r->{escolas}, maximo => $r->{maximo} }, status => 400)
    if ($r->{erro} // '') eq 'caixa_grande';
  $self->res->headers->cache_control('public, max-age=3600');
  $self->render(json => $r);
}

# #634: a camada guia, os setores do Censo 2022 numa caixa (bbox=oeste,sul,leste,norte).
sub mercado_setores($self) {
  my $camada = $self->param('camada') // 'idade_0_4';
  my @b = split /,/, ($self->param('bbox') // '');
  return $self->render(json => { error => 'bbox=oeste,sul,leste,norte (graus) e camada válida obrigatórios' }, status => 400)
    unless @b == 4 && !(grep { !/^-?\d{1,3}(?:\.\d+)?$/ } @b) && $b[0] < $b[2] && $b[1] < $b[3]
      && $EduMaps::Model::Mercado::CAMADAS{$camada};
  my $r = $self->instantiate_model(model => 'Mercado')->setores_na_caixa(@b, $camada);
  return $self->render(json => { error => 'Área grande demais: aproxime o mapa', setores => $r->{setores}, maximo => $r->{maximo} }, status => 400)
    if ($r->{erro} // '') eq 'caixa_grande';
  $self->res->headers->cache_control('public, max-age=3600');
  $self->render(json => $r);
}

sub isocrona($self) {
  my $co = $self->param('cod_inep');

  my $tempo = $self->param('tempo');
  if (defined $tempo) {
    return $self->render(
      json   => { error => 'Parâmetro tempo deve ser 15 ou 45' },
      status => 400,
    ) unless $tempo =~ /^(15|45)$/;
    $tempo = 0 + $tempo;
  }

  my $model = $self->instantiate_model(model => 'Ivet::Isocrona');
  my $rows = eval { $model->por_escola($co, $tempo) };

  if (my $err = $@) {
    $self->app->log->error("school_isocrona[$co]: $err");
    return $self->render(
      json   => { error => 'Isócrona temporariamente indisponível' },
      status => 500,
    );
  }

  return $self->render(
    json   => { error => 'Escola sem extração de isócrona' },
    status => 404,
  ) unless $rows && @$rows;

  # envelope por faixa de tempo: células + totais da faixa
  my %faixa;
  for my $r (@$rows) {
    my $f = $faixa{$r->{tempo_minutos}} //= {
      tempo_minutos   => 0 + $r->{tempo_minutos},
      resolucao_h3    => 0 + $r->{resolucao_h3},
      n_celulas       => 0,
      populacao_total => undef,
      _pop            => 0,
      _tem_pop        => 0,
      celulas         => [],
    };
    $f->{n_celulas}++;
    if (defined $r->{populacao_grade}) {
      $f->{_pop}     += $r->{populacao_grade};
      $f->{_tem_pop}++;
    }
    push @{$f->{celulas}}, {
      grid_id   => $r->{grid_id},
      populacao => $r->{populacao_grade},
    };
  }

  my @tempos;
  for my $t (sort { $a <=> $b } keys %faixa) {
    my $f = $faixa{$t};
    # total só existe se PELO MENOS uma célula tem população (#154)
    $f->{populacao_total} = $f->{_tem_pop} ? $f->{_pop} : undef;
    delete @{$f}{qw/_pop _tem_pop/};
    push @tempos, $f;
  }

  my $primeiro = $rows->[0];
  $self->render(json => {
    co_entidade => 0 + $co,
    dt_snapshot => "$primeiro->{dt_snapshot}",
    engine      => {
      nome               => $primeiro->{engine},
      versao             => $primeiro->{engine_version},
      tileset_build_date => "$primeiro->{tileset_build_date}",
    },
    tempos => \@tempos,
  });
}

# Série histórica da escola (issue #110, roadmap do #105): ponte síncrona
# para POST /school_evolution. Mesmo tratamento de erro do profile.
sub evolution($self) {
  my $params = { co_entidade => $self->param('cod_inep') };

  my $result = eval { $self->analytics->run_school_evolution($params) };

  if (my $err = $@) {
    my $is_client_error = $err =~ /retornou 400/;
    my $status = $is_client_error ? 400 : 503;

    (my $msg = "$err") =~ s/^\QAnalytics:\E\s*//;
    $msg =~ s/^\Qschool_evolution\E\s+retornou\s+\d+:\s*//;
    $msg =~ s/\s+at\s+\S+\s+line\s+\d+.*$//s;
    $msg =~ s/\s+$//;

    $self->app->log->error(
      "school_evolution[$params->{co_entidade}]: $err"
    );

    return $self->render(
      json => {
        error => $is_client_error
          ? $msg
          : 'Evolução da escola temporariamente indisponível',
      },
      status => $status,
    );
  }

  $self->render(json => $result);
}

# #1122 (rodada EQ, EQ-02): a equipe da escola pela folha do SIOPE, em
# público e só contagens: GET /api/school/:cod_inep/equipe[?ano=AAAA].
sub equipe($self) {
  my $ano = $self->param('ano');
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano ne '' && $ano !~ /^\d{4}$/;
  require EduMaps::Model::FolhaEquipe;
  my $out = eval { EduMaps::Model::FolhaEquipe->escola_publica($self->app->schema->storage->dbh, $self->param('cod_inep'),
    ano => (defined $ano && $ano ne '' ? $ano : undef)) };
  unless ($out) { $self->app->log->error("School equipe: $@"); return $self->render(json => { error => 'Não foi possível carregar a equipe agora.' }, status => 500) }
  $self->render(json => $out);
}

sub payroll($self){
  my $v = $self->validation;
  $v->optional('date', 'trim')->like(qr<\d{2}[-]\d{4}>);
  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $params = {
    cod_inep => $self->param('cod_inep'),
    date     => $self->param('date') // '10-2025',
  };
  my $result = $model->school_payroll($params);

  unless($result->size > 0) {
    return $self->render(
      json => {error => $self->_not_found_msg($params)}, status => 404
    );
  }

  $self->render(json => $result);
};

# #585 (QE-01 da P2): a folha detalhada do total da Secretaria do município
# da escola, no mês (date=MM-AAAA).
sub payroll_secretaria($self){
  my $v = $self->validation;
  $v->optional('date', 'trim')->like(qr<\d{2}[-]\d{4}>);
  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $params = {
    cod_inep => $self->param('cod_inep'),
    date     => $self->param('date') // '10-2025',
  };
  my $result = $model->secretaria_payroll($params);
  unless ($result->size > 0) {
    return $self->render(json => { error => 'Sem folha do total da Secretaria neste mês' }, status => 404);
  }
  $self->render(json => $result);
}

# #610 (QE-01 da P2): a folha detalhada de toda a rede municipal (escolas e
# total da Secretaria) do município da escola, no mês (date=MM-AAAA).
sub payroll_rede($self){
  my $v = $self->validation;
  $v->optional('date', 'trim')->like(qr<\d{2}[-]\d{4}>);
  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $result = $model->rede_payroll({ cod_inep => $self->param('cod_inep'), date => $self->param('date') // '10-2025' });
  unless ($result->size > 0) {
    return $self->render(json => { error => 'Sem folha da rede municipal neste mês' }, status => 404);
  }
  $self->render(json => $result);
}

sub payroll_last($self) {
  my $model = $self->instantiate_model(model => 'School');
  my $params = {
    cod_inep => $self->param('cod_inep'),
  };
  my $result = $model->last_payroll_available($params);
  unless($result->size > 0) {
    return $self->render(
      json => {error => $self->_not_found_msg($params)}, status => 404
    );
  }

  $self->render(json => $result);
}

sub finance($self) {
  my $v = $self->validation;
  $v->optional('ano', 'trim')->like(qr/^\d{4}$/);
  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $result = $model->financial_summary({
    cod_inep => $self->param('cod_inep'),
    (defined $v->param('ano') ? (ano => 0 + $v->param('ano')) : ()),
  });

  # #491: ano pedido sem folha desta escola → 400, com os anos que há.
  return $self->render(json => {
    error => 'Sem folha neste ano', anos => $result->{anos},
  }, status => 400) if ($result->{error} // '') eq 'ano_sem_folha';

  # Sem histórico financeiro é um estado válido (a página mostra "sem dados").
  $self->render(json => $result);
}

sub grades($self) {
  $self->render(json => { error => 'Não implementado: métricas de notas ainda não estão disponíveis.' }, status => 501);
}

sub full_grades($self) {
  $self->render(json => { error => 'Não implementado: métricas de notas ainda não estão disponíveis.' }, status => 501);
}

sub professionals($self){
  ...
}

sub search_all($self){
  ...
}

sub search_suggestion($self) {
  my $v = $self->validation;

  $v->required($_, 'trim')->like(qr/.{3,100}/) for qw/q/;
  $v->optional('limit', 'trim')->num(1,50);

  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $params = {
    no_entidade => $self->param('q'), limit => $self->param('limit') // 50
  };
  my $result = $model->suggests($params);
  return $self->render( json => $result );
}

sub search($self) {
  my $v = $self->validation;

  $v->optional($_, 'trim')->like(qr/.{3,100}/) for qw/escola municipio/;
  $v->optional('limit', 'trim')->num(1,500);

  return $self->bad_req if $self->any_error;

  my $params = {};
  for (qw/escola municipio/) {
    $params->{$_} = $v->param($_) if $v->param($_);
  }

  my $model  = $self->instantiate_model(model => 'School');
  $params->{limit} = $v->param('limit') || $model->default_limit;

  my $result = $model->search($params);
  unless($result || $result->size == 0) {
    return $self->render(
      json => { error => $self->_not_found_msg($params) }, status => 404
    );
  }

  $self->render(json => $result->to_array);
}

sub search_pageable($self) {
  my $v = $self->validation;
  $v->optional($_, 'trim')->like(qr/[1-9]\d*/) for qw(page per_page);
  $v->optional($_, 'trim')->like(qr/.{3,100}/) for qw/escola municipio/;
  $v->optional('codigo_ibge', 'trim')->like(qr/^\d{7}$/);
  return $self->bad_req if $self->any_error;

  my $params = {};
  $params->{codigo_ibge} = $self->param('codigo_ibge');
  $params->{page}       = $self->param('page')        // 1;
  $params->{per_page}   = $self->param('per_page')    // 10;
  $params->{municipio}  = $self->param('municipio')   // '';
  $params->{escola}     = $self->param('escola')      // '';

  my $failed_args = $params->{escola} eq '' && $params->{municipio} eq ''
    && !$params->{codigo_ibge};
  return $self->bad_req if $failed_args;

  my $result = $self->instantiate_model(model => 'School')->search_pageable($params);
  $self->render(json => $result);
}

sub search_nearby($self){
  my $v = $self->validation;
  $v->optional('dist')->num;
  $v->required('lon', 'trim')->is_longitude;
  $v->required('lat', 'trim')->is_latitude;

  my $params = {
    latitude => $self->param('lat'),
    longitude => $self->param('lon'),
    distance => $self->param('dist') || $self->default_distance
  };

  return $self->bad_req if $self->any_error;

  my $model = $self->instantiate_model(model => 'School');
  my $result = $model->search_nearby($params);
  unless($result || $result->size == 0) {
    return $self->render(
      json => { error => $self->_not_found_msg($params) }, status => 404
    );
  }

  $self->render(json => $result->to_array);
}

sub cluster_schools($self, $params = {}) {
  my $v = $self->validation;
  $v->required('codigo_ibge', 'trim')->is_ibge_code;
  return $self->bad_req if $self->any_error;

  $params->{codigo_ibge} = $v->param('codigo_ibge');

  my $model = $self->instantiate_model(model => 'School');
  my $result = $model->simple_cluster_school($params);
  unless($result) {
    return $self->render(
      json => { error => $self->_not_found_msg($params) }, status => 404
    );
  }

  $self->render(json => $result->to_array);
}

sub cover($self){
  ...
}

sub scores($self){
  ...
}

1;

=head1 NAME

EduMaps::Controller::School - API de dados das escolas

=head1 DESCRIPTION

Controlador para endpoints da API das escolas brasileiras, fornecendo informações
geoespaciais, educacionais, incluindo docencias e matrículas fornecidas pelo Censo
Escolar para todo o Brasil.

=head1 AUTHOR

Marco Arthur <arthurpbs@gmail.com>

=cut
