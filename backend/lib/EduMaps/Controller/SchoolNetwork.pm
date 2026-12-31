package EduMaps::Controller::SchoolNetwork;
use Mojo::Base 'EduMaps::Controller::Base', -signatures;

use EduMaps::BaseAnalise;
use EduMaps::Porte;
use EduMaps::Model::Redes;
use EduMaps::Model::ContextoIdeb;
use EduMaps::Model::Territorio;
use EduMaps::Model::MapaUf;

has default_limit => 100;

# #643 (QG-03 da P5): "quais creches conveniadas a prefeitura mantém, e
# onde?". As escolas privadas em funcionamento com parceria com a prefeitura
# (esfera municipal, ou estadual e municipal: o critério da mv_rede_escolas,
# #518) que têm matrícula de creche ou pré-escola, uma a uma; e quantas
# conveniadas não têm educação infantil. O Censo marca a escola, não a vaga.
sub conveniadas($self) {
  my $ibge = $self->param('codigo_ibge');
  my $dbh  = $self->app->schema->storage->dbh;
  my ($ano) = $dbh->selectrow_array('SELECT max(nu_ano_censo) FROM clean.censo_escolas');
  my ($ano_mat) = $dbh->selectrow_array(
    'SELECT coalesce(max(nu_ano_censo) FILTER (WHERE nu_ano_censo <= ?), max(nu_ano_censo)) FROM clean.censo_matriculas', undef, $ano);
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $ano_mat, $ibge, $ano);
    SELECT e.co_entidade::text AS cod_inep, e.no_entidade AS escola, e.no_bairro AS bairro,
           CASE e.tp_categoria_escola_privada WHEN 1 THEN 'Particular' WHEN 2 THEN 'Comunitária'
             WHEN 3 THEN 'Confessional' WHEN 4 THEN 'Filantrópica' END AS categoria,
           CASE e.tp_poder_publico_parceria WHEN 1 THEN 'Municipal' WHEN 3 THEN 'Estadual e municipal' END AS esfera,
           coalesce(m.qt_mat_inf_cre, 0)::int AS creche, coalesce(m.qt_mat_inf_pre, 0)::int AS pre_escola,
           (e.geometry IS NOT NULL) AS tem_coordenada
      FROM clean.censo_escolas e
      LEFT JOIN clean.censo_matriculas m ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = ?
     WHERE e.co_municipio::text = ? AND e.nu_ano_censo = ? AND e.tp_dependencia = 4
       AND e.tp_situacao_funcionamento = 1 AND e.in_poder_publico_parceria = 1
       AND e.tp_poder_publico_parceria IN (1, 3)
     ORDER BY coalesce(m.qt_mat_inf_cre, 0) + coalesce(m.qt_mat_inf_pre, 0) DESC, e.no_entidade
    SQL
  my @inf = grep { $_->{creche} + $_->{pre_escola} > 0 } @$rows;
  $self->render(json => {
    codigo_ibge    => $ibge,
    ano_censo      => (defined $ano ? 0 + $ano : undef),
    escolas        => [ map { { %$_, tem_coordenada => ($_->{tem_coordenada} ? \1 : \0) } } @inf ],
    sem_infantil   => @$rows - @inf,
    sem_coordenada => scalar(grep { !$_->{tem_coordenada} } @inf),
  });
}

# #648 (QG-04 da P5): as redes municipais da UF lado a lado (folha por
# aluno, Fundeb, piso, IDEB). Público.
sub comparar($self) {
  my $uf    = uc($self->param('uf') // '');
  my $ano   = $self->param('ano');
  my $porte = $self->param('porte');
  $porte = undef if defined $porte && $porte eq '';
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano ne '' && $ano !~ /^\d{4}$/;
  return $self->render(status => 400, json => { erro => 'porte_invalido' })
    if defined $porte && !EduMaps::Porte->valido($porte);
  my $ano_rep = $self->param('ano_repasse');   # #723
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano_rep && $ano_rep ne '' && $ano_rep !~ /^\d{4}$/;
  my $ano_min = $self->param('ano_minimos');   # #770
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano_min && $ano_min ne '' && $ano_min !~ /^\d{4}$/;
  my $dbh = $self->app->schema->storage->dbh;
  $self->render(json => EduMaps::Model::Redes->comparar($dbh, uf => $uf,
    ano_minimos => (defined $ano_min && $ano_min ne '' ? 0 + $ano_min : undef),
    ano => (defined $ano && $ano ne '' ? 0 + $ano : undef), porte => $porte,
    ano_repasse => (defined $ano_rep && $ano_rep ne '' ? 0 + $ano_rep : undef)));
}

# #797 (DU-01): as prefeituras da UF com escolas com pendência da prefeitura
# (EEx/EM) no PDDE Info, o devido e o pago (pdde-retido-v2) e a linha do país.
# #810: ?exercicio=AAAA (padrão: o mais recente com dado; 400 sem dado dele).
sub pdde_retido($self) {
  my $uf    = uc($self->param('uf') // '');
  my $porte = $self->param('porte');
  $porte = undef if defined $porte && $porte eq '';
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  return $self->render(status => 400, json => { erro => 'porte_invalido' })
    if defined $porte && !EduMaps::Porte->valido($porte);
  require EduMaps::Model::PddePrestacao;
  my $dbh = $self->app->schema->storage->dbh;
  my $ex = $self->param('exercicio');
  $ex = undef if defined $ex && $ex eq '';
  return $self->render(status => 400, json => { erro => 'exercicio_invalido' })
    if defined $ex && !($ex =~ /^\d{4}$/ && defined EduMaps::Model::PddePrestacao->exercicio_retido($dbh, $ex, uf => $uf));
  $self->render(json => EduMaps::Model::PddePrestacao->retido_uf($dbh, $uf, porte => $porte, exercicio => $ex));
}

# #1117 (BP-02): o indício de acúmulo na folha do SIOPE, por rede municipal da
# UF. Em público só as contagens (D-BP-1); os nomes ficam na conta da rede.
sub acumulo($self) {
  my $uf    = uc($self->param('uf') // '');
  my $porte = $self->param('porte');
  $porte = undef if defined $porte && $porte eq '';
  my $ano = $self->param('ano');
  $ano = undef if defined $ano && $ano eq '';
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  return $self->render(status => 400, json => { erro => 'porte_invalido' })
    if defined $porte && !EduMaps::Porte->valido($porte);
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano !~ /^\d{4}$/;
  require EduMaps::Model::FolhaAcumulo;
  $self->render(json => EduMaps::Model::FolhaAcumulo->uf($self->app->schema->storage->dbh, $uf, porte => $porte, ano => $ano));
}

# #1121 (rodada EQ, EQ-01): os efetivos da folha das redes municipais da UF,
# pela estratégia 18.1 do PNE. Só contagens.
sub efetivos($self) {
  my $uf    = uc($self->param('uf') // '');
  my $porte = $self->param('porte');
  $porte = undef if defined $porte && $porte eq '';
  my $ano = $self->param('ano');
  $ano = undef if defined $ano && $ano eq '';
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  return $self->render(status => 400, json => { erro => 'porte_invalido' })
    if defined $porte && !EduMaps::Porte->valido($porte);
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano !~ /^\d{4}$/;
  require EduMaps::Model::FolhaEfetivos;
  $self->render(json => EduMaps::Model::FolhaEfetivos->uf($self->app->schema->storage->dbh, $uf, porte => $porte, ano => $ano));
}

# #825 (GE-01): o mapa da UF, os municípios por um indicador com a classe,
# a legenda e a concentração regional. Sem indicador: o catálogo.
sub mapa_uf($self) {
  my $M = 'EduMaps::Model::MapaUf';
  my $uf = uc($self->param('uf') // '');
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  # #826: a rede (municipal, a padrão, ou estadual)
  my $rede = $M->rede($self->param('rede'))
    or return $self->render(status => 400, json => { erro => 'rede_invalida', redes => $M->redes });
  my $ind = $M->indicador($self->param('indicador') // $EduMaps::Model::MapaUf::REDE{$rede}{padrao}, $rede)
    or return $self->render(status => 400, json => { erro => 'indicador_invalido', indicadores => $M->catalogo($rede) });
  return $self->render(status => 400, json => { erro => 'indicador_fora_da_rede', rede => $rede, indicadores => $M->catalogo($rede) })
    unless $M->na_rede($ind, $rede);
  my $pedida = $self->param('etapa');
  my $etapa = $M->etapa($ind, $pedida, $rede);
  return $self->render(status => 400, json => { erro => 'etapa_invalida' })
    if defined $pedida && length $pedida && !defined $etapa;
  my $r = $M->mapa($self->app->schema->storage->dbh, uf => $uf, indicador => $ind, etapa => $etapa, rede => $rede)
    or return $self->render(status => 404, json => { erro => 'uf_sem_malha' });
  $self->render(json => { %$r, indicadores => $M->catalogo($rede), redes => $M->redes });
}

# #825: o GeoJSON dos municípios da UF (estático; o navegador guarda um dia).
sub mapa_uf_malha($self) {
  my $uf = uc($self->param('uf') // '');
  return $self->render(status => 400, json => { erro => 'uf_invalida' })
    unless grep { $_ eq $uf } @EduMaps::BaseAnalise::UFS;
  my $g = EduMaps::Model::MapaUf->malha($self->app->schema->storage->dbh, $uf)
    or return $self->render(status => 404, json => { erro => 'uf_sem_malha' });
  $self->res->headers->cache_control('public, max-age=86400');
  $self->render(text => $g, format => 'json');
}

# #826: a rede (municipal, sem pedir, ou estadual) e a etapa dela, ou o 400.
sub _rede_etapa($self) {
  my $C = 'EduMaps::Model::ContextoIdeb';
  my $rede = $C->rede($self->param('rede'));
  unless ($rede) {
    $self->render(status => 400, json => { erro => 'rede_invalida', redes => [ sort keys %EduMaps::Model::ContextoIdeb::REDE ] });
    return;
  }
  my $etapa = $C->etapa_da_rede($rede, $self->param('etapa') // 'anos_iniciais');
  unless ($etapa) {
    $self->render(status => 400, json => { erro => 'etapa_invalida', etapas => $EduMaps::Model::ContextoIdeb::REDE{$rede}{etapas} });
    return;
  }
  return ($rede, $etapa);
}

# #691 (épico #689): a síntese de correlações da rede na etapa. #826: a rede
# estadual (?rede=estadual), com o ensino médio.
sub contexto_ideb($self) {
  my ($rede, $etapa) = $self->_rede_etapa or return;
  my $r = EduMaps::Model::ContextoIdeb->sintese($self->app->schema->storage->dbh, 0 + $self->param('codigo_ibge'), $etapa, rede => $rede);
  return $self->render(status => 404, json => { erro => 'rede_sem_ideb',
      error => "Sem $EduMaps::Model::ContextoIdeb::REDE{$rede}{escolas} com IDEB nesta rede" })
    unless $r;
  $self->render(json => $r);
}

# #714 (épico #712): as UEx do município sem escola ligada, e quantas estão ligadas.
sub pdde_uex_nao_ligadas($self) {
  require EduMaps::Model::UexEscola;
  $self->render(json => EduMaps::Model::UexEscola->nao_ligadas($self->app->schema->storage->dbh, $self->param('codigo_ibge')));
}

# #693 (épico #689): o mapa da rede no território. #826: a rede estadual.
sub territorio($self) {
  my ($rede, $etapa) = $self->_rede_etapa or return;
  my $ind   = $self->param('indicador') // 'renda_media';
  return $self->render(status => 400, json => { erro => 'indicador_invalido' })
    unless $EduMaps::Model::Territorio::INDICADOR_SQL{$ind};
  my $nivel = $self->param('nivel');
  return $self->render(status => 400, json => { erro => 'nivel_invalido', niveis => [@EduMaps::Model::Territorio::NIVEIS] })
    if defined $nivel && !grep { $_ eq $nivel } @EduMaps::Model::Territorio::NIVEIS;
  my $r = EduMaps::Model::Territorio->mapa($self->app->schema->storage->dbh, 0 + $self->param('codigo_ibge'), $etapa, $ind, $rede, $nivel);
  return $self->render(status => 404, json => { erro => 'rede_sem_escolas',
      error => "Sem $EduMaps::Model::ContextoIdeb::REDE{$rede}{escolas} nesta rede" })
    unless $r;
  $self->render(json => $r);
}

# #695 (épico #689): a rede entre as redes da UF (ou do mesmo porte). Só as
# redes municipais (#826: a tabela pré-calculada não tem a rede estadual).
sub contexto_ideb_entre_redes($self) {
  my $etapa = $self->param('etapa') // 'anos_iniciais';
  my $porte = $self->param('porte') // 'todos';
  return $self->render(status => 400, json => { erro => 'so_rede_municipal',
      error => 'A comparação entre as redes é a das redes municipais.' })
    if ($self->param('rede') // 'municipal') ne 'municipal';
  return $self->render(status => 400, json => { erro => 'etapa_invalida' })
    unless EduMaps::Model::ContextoIdeb->etapa_da_rede('municipal', $etapa);
  return $self->render(status => 400, json => { erro => 'porte_invalido' })
    unless $porte eq 'todos' || $porte eq 'mesmo';
  my $r = EduMaps::Model::ContextoIdeb->entre_redes($self->app->schema->storage->dbh, 0 + $self->param('codigo_ibge'), $etapa,
    mesmo_porte => $porte eq 'mesmo');
  return $self->render(status => 404, json => { erro => 'rede_inexistente', error => 'Rede municipal não encontrada' }) unless $r;
  $self->render(json => $r);
}

# #880/#881 (épico #689): as escolas da rede por caso do IDEB decomposto.
sub ideb_decomposto($self) {
  my ($rede, $etapa) = $self->_rede_etapa or return;
  require EduMaps::Model::IdebDecomposto;
  my $r = EduMaps::Model::IdebDecomposto->para_rede($self->app->schema->storage->dbh, 0 + $self->param('codigo_ibge'), $etapa, $rede);
  return $self->render(status => 404, json => { erro => 'rede_sem_ideb',
      error => "Sem $EduMaps::Model::ContextoIdeb::REDE{$rede}{escolas} com o IDEB decomposto nesta etapa" }) unless $r;
  $self->render(json => $r);
}

# #882: as redes municipais (da UF ou do país) pelo quanto o fluxo tira do IDEB.
sub ideb_decomposto_redes($self) {
  require EduMaps::Model::IdebDecomposto;
  my $etapa = $self->param('etapa') // 'anos_finais';
  return $self->render(status => 400, json => { erro => 'etapa_invalida', etapas => [qw(anos_iniciais anos_finais)] })
    unless $etapa eq 'anos_iniciais' || $etapa eq 'anos_finais';
  my $uf = $self->param('uf');
  $uf = undef if defined $uf && !length $uf;
  return $self->render(status => 400, json => { erro => 'uf_invalida' }) if defined $uf && $uf !~ /^[A-Z]{2}$/;
  my $r = EduMaps::Model::IdebDecomposto->entre_redes($self->app->schema->storage->dbh, $etapa, $uf);
  return $self->render(status => 404, json => { erro => 'sem_ideb' }) unless $r;
  $self->render(json => $r);
}

sub summary($self) {
  my $result = $self->instantiate_model(model => 'SchoolNetwork')
  ->summary({ codigo_ibge => $self->param('codigo_ibge') });

  return $self->render(
    json => { error => "Dados não encontrados para o município: ${\$self->param('codigo_ibge')}" },
    status => 404,
  ) unless $result->@*;

  $self->render(json => $result);
}

sub schools($self) {
  my $v = $self->validation;
  $v->optional('rede', 'trim')->in(qw(federal estadual municipal privada));
  $v->optional('limit', 'trim')->num(1, 500);
  return $self->bad_req if $self->any_error;

  my $params = {
    codigo_ibge => $self->param('codigo_ibge'),
    rede => $self->param('rede'),
    limit => $self->param('limit') // $self->default_limit,
  };

  my $result = $self->instantiate_model(model => 'SchoolNetwork')->schools($params);

  return $self->render(
    json => { error => "Dados não encontrados para o município: $params->{codigo_ibge}" },
    status => 404,
  ) unless $result->@*;

  $self->render(json => $result);
}

sub performance($self) {
  my $v = $self->validation;
  $v->optional('rede', 'trim')->in(qw(federal estadual municipal privada));
  $v->optional('etapa', 'trim')->in(qw(fundamental_i fundamental_ii ensino_medio));
  $v->optional('desde', 'trim')->num(2000, 2030);
  $v->optional('ate', 'trim')->num(2000, 2030);
  return $self->bad_req if $self->any_error;

  my $params = {
    codigo_ibge => $self->param('codigo_ibge'),
    rede => $self->param('rede'),
    etapa => $self->param('etapa'),
    desde => $self->param('desde'),
    ate => $self->param('ate'),
  };

  my $result = $self->instantiate_model(model => 'SchoolNetwork')->performance($params);

  return $self->render(
    json => { error => "Dados não encontrados para o município: $params->{codigo_ibge}" },
    status => 404,
  ) unless $result->@*;

  $self->render(json => $result);
}

sub markers($self) {
  my $v = $self->validation;
  $v->optional('rede', 'trim')->in(qw(federal estadual municipal privada));
  return $self->bad_req if $self->any_error;

  my $params = {
    codigo_ibge => $self->param('codigo_ibge'),
    rede => $self->param('rede'),
  };

  my $result = $self->instantiate_model(model => 'SchoolNetwork')->markers($params);
  return $self->render(json => { type => 'FeatureCollection', features => [] })
  if $result =~ /"features":\[\]/;

  $self->render(text => $result, format => 'json');
}

# Perfil da rede do município (issue #109, roadmap do #105): ponte síncrona
# para POST /network_profile. Mesmo tratamento de erro do perfil da escola.
sub network_profile($self) {
  my $params = {
    codigo_ibge    => $self->param('codigo_ibge'),
    tp_dependencia => $self->param('tp_dependencia'),
  };

  my $result = eval { $self->analytics->run_network_profile($params) };

  if (my $err = $@) {
    my $is_client_error = $err =~ /retornou 400/;
    my $status = $is_client_error ? 400 : 503;

    (my $msg = "$err") =~ s/^\QAnalytics:\E\s*//;
    $msg =~ s/^\Qnetwork_profile\E\s+retornou\s+\d+:\s*//;
    $msg =~ s/\s+at\s+\S+\s+line\s+\d+.*$//s;
    $msg =~ s/\s+$//;

    $self->app->log->error(
      "network_profile[$params->{codigo_ibge}]: $err"
    );

    return $self->render(
      json => {
        error => $is_client_error
          ? $msg
          : 'Perfil da rede temporariamente indisponível',
      },
      status => $status,
    );
  }

  $self->render(json => $result);
}

1;

=head1 NAME

EduMaps::Controller::SchoolNetwork - API da rede de escolas por município

=head1 DESCRIPTION

Controlador para endpoints da API da rede de escolas (SchoolNetwork), fornecendo
o resumo por tipo de administração, escolas, desempenho em exames e GeoJSON de
markers, por município.

=cut