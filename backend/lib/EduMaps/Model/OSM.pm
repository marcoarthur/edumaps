package EduMaps::Model::OSM;

use Mojo::Base 'EduMaps::Model::Base', -signatures;
use EduMaps::Services::OSM;
use EduMaps::Services::OSM::Query;
use Mojo::JSON qw(decode_json encode_json to_json from_json);
use Time::Piece;
use utf8;

=head1 NAME

EduMaps::Model::OSM - Cache e relações do OSM com as entidades do EduMaps

=head1 DESCRIPTION

Usa o L<EduMaps::Services::OSM> para buscar feições do OpenStreetMap e
gerencia o cache em banco (C<clean.osm_query> / C<clean.osm_feature>) e a
relação dessas feições com as entidades do EduMaps:

  * C<osm_for_school>    - buffer (raio) ao redor da escola (censo_escolas);
  * C<osm_for_municipio> - polígono do município (municipios_sp).

O cache é indexado pelo digest da query (Overpass QL) e respeita um TTL
(C<cache_ttl_days>, default 30; 0 desliga a expiração). A relação com a
escola/município é validada no banco por C<ST_DWithin>/C<ST_Within>.

=cut

has rs => 'OsmFeature';
has service_class => 'EduMaps::Services::OSM';
has cache_ttl_days => sub { 30 };
has default_raio   => sub { 1000 };

# Repetição espaçada entre consultas ao Overpass (#131): o serviço limita a
# 2 slots simultâneos e um burst em paralelo é bloqueado. `min_interval`
# (segundos) espaça consultas consecutivas entre processos, via um
# estampilho no `lock_dir` do serviço. O default do serviço é 0 (cliente
# de baixo nível opt-in); aqui o caminho de produção liga o espaçamento e
# permite ajustá-lo por `osm_min_interval` (ver Task/OSM.pm).
has min_interval => sub { 1 };
# #1055: os servidores do Overpass, em ordem (do Painel de Configuração).
has overpass_urls => undef;

# #1044: o raio da consulta das vias (o da medida da confiabilidade).
our $VIAS_RAIO = 500;

# ---------------------------------------------------------------------------
# API principal
# ---------------------------------------------------------------------------

sub osm_for_school($self, %args) {
  my $co   = $args{co_entidade} // die 'Need co_entidade';
  my $raio = $args{raio} // $self->default_raio;

  my $school = $self->_load_school($co, $args{nu_ano_censo});
  die sprintf('Escola não encontrada no censo: %s', $co) unless $school;
  die sprintf('Escola sem coordenadas (latitude/longitude): %s', $co)
    unless defined $school->{latitude} && defined $school->{longitude};

  my $profiles = $args{profiles} // (exists $args{filters} ? [] : ['equipamentos_publicos']);

  # #1044 (OE-03): as vias vão numa consulta própria, só no raio da medida
  # ($VIAS_RAIO), depois da dos equipamentos. Se ela falha (o Overpass
  # estoura em área densa), a busca dos equipamentos fica e a confiabilidade
  # fica "não medida".
  my $pede_vias  = grep { $_ eq 'malha_viaria' } @$profiles;
  my @principais = grep { $_ ne 'malha_viaria' } @$profiles;
  @principais = ('equipamentos_publicos') if $pede_vias && !@principais && !exists $args{filters};
  my %perfis_q = exists $args{profiles} ? (profiles => \@principais) : ();

  $self->_emit_progress(5, 'Preparando consulta OSM');

  my $query = EduMaps::Services::OSM::Query->new(
    target => {
      type => 'around',
      lat  => 0 + $school->{latitude},
      lon  => 0 + $school->{longitude},
      raio => $raio,
    },
    %perfis_q,
    (exists $args{filters}  ? (filters  => $args{filters})  : ()),
    log => $self->log,
  );

  my $run = $self->_ensure_query(
    $query,
    city_fid => $school->{co_municipio},
    refresh  => $args{refresh},
  );

  my $related = $self->_relate_school(
    $co, $school->{nu_ano_censo}, $raio, $run->{digest}
  );

  my $vias_digest;
  if ($pede_vias) {
    $self->_emit_progress(90, 'Medindo as vias em volta');
    $vias_digest = eval {
      my $qv = EduMaps::Services::OSM::Query->new(
        target   => { type => 'around', lat => 0 + $school->{latitude}, lon => 0 + $school->{longitude},
                      raio => ($raio < $VIAS_RAIO ? $raio : $VIAS_RAIO) },
        profiles => ['malha_viaria'],
        log      => $self->log,
      );
      my $rv = $self->_ensure_query($qv, city_fid => $school->{co_municipio}, refresh => $args{refresh});
      $self->_relate_school_vias($co, $school->{nu_ano_censo}, $rv->{digest});
      $rv->{digest};
    };
    $self->log->warn("OSM: a medida das vias falhou na escola $co (a busca dos equipamentos ficou): $@")
      unless $vias_digest;
  }
  my $gravados = [ @principais, ($vias_digest ? 'malha_viaria' : ()) ];
  $gravados = $profiles unless $pede_vias;

  # Sobrescreve a seleção atual (upsert) — raio/perfis/digest/atualizado_em.
  $self->record_selection(
    $co, $school->{nu_ano_censo}, $raio, $gravados, $run->{digest}
  );

  $self->_emit_progress(98, 'Concluindo');

  my $sel = $self->current_selection($co, $school->{nu_ano_censo});

  return {
    digest       => $run->{digest},
    raio         => $raio,
    profiles     => $gravados,
    ($pede_vias ? (vias_digest => $vias_digest, vias_falhou => ($vias_digest ? 0 : 1)) : ()),
    nu_ano_censo => 0 + $school->{nu_ano_censo},
    related      => $related,
    updated_at   => $sel ? $sel->{updated_at} : undef,
    geojson      => $run->{geojson},
  };
}

sub osm_for_municipio($self, %args) {
  my $codigo_ibge = $args{codigo_ibge} // die 'Need codigo_ibge';

  my $geom = $self->_load_municipio_geometry($codigo_ibge)
    or die sprintf('Município sem geometria: %s', $codigo_ibge);

  my $query = EduMaps::Services::OSM::Query->new(
    target => { type => 'poly', geometry => $geom },
    (exists $args{profiles} ? (profiles => $args{profiles}) : ()),
    (exists $args{filters}  ? (filters  => $args{filters})  : ()),
    log => $self->log,
  );

  my $run = $self->_ensure_query(
    $query,
    city_fid => $codigo_ibge,
    refresh  => $args{refresh},
  );

  my $related = $self->_relate_municipio($codigo_ibge, $run->{digest});

  return {
    digest      => $run->{digest},
    codigo_ibge => $codigo_ibge,
    related     => $related,
    geojson     => $run->{geojson},
  };
}

# ---------------------------------------------------------------------------
# Leituras
# ---------------------------------------------------------------------------

sub school_features($self, $co_entidade, $nu_ano_censo = undef) {
  my $search = { 'school_osm_features.co_entidade' => $co_entidade };
  $search->{'school_osm_features.nu_ano_censo'} = $nu_ano_censo if defined $nu_ano_censo;

  return $self->dbic->search_rs(
    $search,
    {
      join     => 'school_osm_features',
      distinct => 1,
    }
  );
}

sub municipio_features($self, $codigo_ibge) {
  return $self->dbic->search_rs(
    { 'municipio_osm_features.codigo_ibge' => $codigo_ibge },
    { join => 'municipio_osm_features', distinct => 1 }
  );
}

sub query_features($self, $digest) {
  return $self->dbic->search_rs(
    { 'osm_query_features.digest' => $digest },
    { join => 'osm_query_features', distinct => 1 }
  );
}

# Seleção atual (raio/perfis/digest/atualizado_em) da escola.
sub current_selection($self, $co_entidade, $nu_ano_censo = undef) {
  my $ano = $nu_ano_censo // $self->_latest_ano($co_entidade);
  return undef unless $ano;

  my $row = $self->schema->resultset('SchoolOsmQuery')
    ->find({ co_entidade => $co_entidade, nu_ano_censo => $ano });
  return undef unless $row;

  my $profiles = eval { decode_json($row->profiles) } || [];

  return {
    co_entidade  => 0 + $row->co_entidade,
    nu_ano_censo => 0 + $row->nu_ano_censo,
    raio         => 0 + $row->raio,
    profiles     => $profiles,
    digest       => $row->digest,
    updated_at   => $row->updated_at,
  };
}

# Grava (upsert) a seleção usada — sobrescreve a anterior.
sub record_selection($self, $co_entidade, $nu_ano_censo, $raio, $profiles, $digest) {
  $self->schema->resultset('SchoolOsmQuery')->update_or_create({
    co_entidade  => $co_entidade,
    nu_ano_censo => $nu_ano_censo,
    raio         => $raio,
    profiles     => encode_json($profiles // []),
    digest       => $digest,
    updated_at   => \'now()',
  });
}

# Resumo dos POIs relacionados à escola, por categoria.
# As vias (highway=* que não são pontos) vêm do perfil `malha_viaria` e só
# servem à completude da malha (#1028): não são equipamentos, ficam fora do
# resumo e do mapa. O ponto de ônibus (highway=bus_stop, nó) continua.
our $SEM_VIAS = q{NOT (f.tags_key = 'highway' AND f.osm_type <> 'node')};

sub school_pois_summary($self, $co_entidade, $nu_ano_censo = undef) {
  my @params = ($co_entidade);
  my $where  = "s.co_entidade = ? AND $SEM_VIAS";
  if (defined $nu_ano_censo) {
    $where .= ' AND s.nu_ano_censo = ?';
    push @params, $nu_ano_censo;
  }

  my $rows = $self->_dbh->selectall_arrayref(qq{
    SELECT COALESCE(f.category, f.tags_key, 'outros') AS category, count(*) AS count
      FROM clean.school_osm_feature s
      JOIN clean.osm_feature f
        ON f.osm_type = s.osm_type AND f.osm_id = s.osm_id
     WHERE $where
     GROUP BY 1
     ORDER BY count DESC, category ASC
  }, { Slice => {} }, @params);

  my $total = 0;
  $total += $_->{count} for @$rows;

  return {
    total  => $total,
    resumo => [ map { { category => $_->{category}, count => 0 + $_->{count} } } @$rows ],
  };
}

# Localização da escola (para desenhar no mapa junto aos POIs).
sub school_location($self, $co_entidade, $nu_ano_censo = undef) {
  my $row = $self->_load_school($co_entidade, $nu_ano_censo);
  return undef unless $row;

  return {
    co_entidade  => 0 + $row->{co_entidade},
    nu_ano_censo => 0 + $row->{nu_ano_censo},
    nome         => $row->{no_entidade},
    latitude     => defined $row->{latitude}  ? 0 + $row->{latitude}  : undef,
    longitude    => defined $row->{longitude} ? 0 + $row->{longitude} : undef,
  };
}

# GeoJSON dos POIs relacionados à escola, com a geometria reduzida ao
# centroide (ST_PointOnSurface) — leve para desenhar no mapa.
sub school_pois_geojson($self, $co_entidade, $nu_ano_censo = undef) {
  my @params = ($co_entidade);
  my $where  = "s.co_entidade = ? AND $SEM_VIAS";
  if (defined $nu_ano_censo) {
    $where .= ' AND s.nu_ano_censo = ?';
    push @params, $nu_ano_censo;
  }

  my $json = $self->_dbh->selectrow_array(qq{
    SELECT json_build_object(
      'type', 'FeatureCollection',
      'features', COALESCE(json_agg(
        json_build_object(
          'type', 'Feature',
          'geometry', ST_AsGeoJSON(ST_PointOnSurface(f.geom))::json,
          'properties', json_build_object(
            'osm_type', f.osm_type,
            'osm_id', f.osm_id,
            'category', COALESCE(f.category, f.tags_key, 'outros'),
            'nome', f.properties->>'name',
            'distance_m', s.distance_m
          )
        )
        ORDER BY s.distance_m NULLS LAST, f.osm_type, f.osm_id
      ), '[]'::json)
    )
    FROM clean.school_osm_feature s
    JOIN clean.osm_feature f
      ON f.osm_type = s.osm_type AND f.osm_id = s.osm_id
   WHERE $where AND f.geom IS NOT NULL
  }, undef, @params);

  # o DBD::Pg devolve texto já decodificado (pg_enable_utf8): from_json, não
  # decode_json, que espera bytes e quebrava com nome acentuado ("Praça")
  return $json ? from_json($json) : { type => 'FeatureCollection', features => [] };
}

# ---------------------------------------------------------------------------
# Indicadores derivados do OSM
# ---------------------------------------------------------------------------

# Indicador de qualidade do dado OSM (#131 e2): completude da malha viária no
# buffer de 500 m da escola, em metros de via (highway=*) por km² (m/km²).
#
# É o viés de cobertura do OSM tornado auditável — deve acompanhar todo
# indicador que dele deriva. Distingue ausência de zero (regra da #154):
#
#   valor => undef, extraido => 0  -> não houve extração de malha viária
#                                     (não há o que afirmar)
#   valor => 0,     extraido => 1  -> extração feita, sem via no buffer
#   valor > 0,      extraido => 1  -> densidade de metros de via por km²
#
# Só calcula quando a extração referida incluiu o perfil `malha_viaria` (a
# única consulta que traz a cláusula sem valor `nwr["highway"]`). Sem isso o
# indicador não tem significado e devolve C<extraido =E<gt> 0>.
#
# Aceita C<digest>/C<profiles>/C<nu_ano_censo> explícitos (o job acabou de rodar
# a extração e já os conhece); sem eles, resolve a seleção corrente da escola.
sub iv_mobilidade_completude_malha($self, %args) {
  my $co = $args{co_entidade} // die 'Need co_entidade';

  my ($ano, $digest, $profiles);
  if (defined $args{digest}) {
    $ano      = $args{nu_ano_censo};
    $digest   = $args{digest};
    $profiles = $args{profiles} // [];
  }
  else {
    my $sel = $self->current_selection($co, $args{nu_ano_censo});
    ($ano, $digest, $profiles) = $sel
      ? ($sel->{nu_ano_censo}, $sel->{digest}, $sel->{profiles})
      : (undef, undef, []);
  }

  my $base = {
    unidade => 'm/km²',
    raio    => 500,
    digest  => $digest,
  };

  # Sem digest ou sem o perfil de malha viária => ausência, não zero.
  return { %$base, valor => undef, extraido => 0 }
    unless $digest && grep { $_ eq 'malha_viaria' } @$profiles;

  # #1044: as vias vêm numa consulta própria; sem o digest explícito (o job
  # passa o das vias), a medida acha o dela. As buscas anteriores traziam as
  # vias no digest da busca, que segue valendo.
  my $dv = defined $args{digest} ? undef : $self->_dbh->selectrow_array(q{
    SELECT sof.digest FROM clean.school_osm_feature sof
      JOIN clean.osm_feature f ON f.osm_type = sof.osm_type AND f.osm_id = sof.osm_id
     WHERE sof.co_entidade = ? AND sof.nu_ano_censo = ? AND f.tags_key = 'highway' AND f.osm_type <> 'node'
     ORDER BY sof.digest = ? LIMIT 1}, undef, $co, $ano, $digest);
  $digest = $dv if $dv;
  $base->{digest} = $digest;

  my $valor = $self->_dbh->selectrow_array(
    'SELECT clean.iv_mobilidade_completude_malha(?, ?, ?)',
    undef, $co, $ano, $digest
  );

  return {
    %$base,
    valor    => defined $valor ? 0 + $valor : undef,
    extraido => defined $valor ? 1 : 0,
  };
}

# ---------------------------------------------------------------------------
# Internos
# ---------------------------------------------------------------------------

sub _dbh($self) { $self->schema->storage->dbh }

sub _latest_ano($self, $co) {
  return $self->_dbh->selectrow_array(
    'SELECT max(nu_ano_censo) FROM clean.censo_escolas WHERE co_entidade = ?',
    undef, $co
  );
}

sub _emit_progress($self, $percent, $message = '') {
  $self->emit(progress => { percent => $percent, message => $message });
}

sub _load_school($self, $co, $ano = undef) {
  my $where  = 'co_entidade = ?';
  my @params = ($co);
  if (defined $ano) {
    $where .= ' AND nu_ano_censo = ?';
    push @params, $ano;
  }

  my $row = $self->_dbh->selectrow_hashref(
    qq{
      SELECT co_entidade, nu_ano_censo, co_municipio, no_entidade, latitude, longitude
        FROM clean.censo_escolas
       WHERE $where
       ORDER BY nu_ano_censo DESC
       LIMIT 1
    },
    undef, @params
  );
  return $row;
}

sub _load_municipio_geometry($self, $codigo_ibge) {
  my $geojson = $self->_dbh->selectrow_array(
    'SELECT ST_AsGeoJSON(geometry) FROM clean.municipios_sp WHERE codigo_ibge = ?',
    undef, $codigo_ibge
  );
  return $geojson ? decode_json($geojson) : undef;
}

sub _cached_raw($self, $digest, $refresh) {
  return undef if $refresh;

  my $row = eval { $self->schema->resultset('OsmQuery')->find($digest) };
  return undef unless $row && defined $row->raw_results;

  if ($self->cache_ttl_days) {
    my $last = $row->last_run // '';
    $last =~ s/\.\d+$//;   # o timestamp do PG pode vir com fração de segundos
    my $epoch = eval { Time::Piece->strptime($last, '%Y-%m-%d %H:%M:%S')->epoch };
    return undef if !$epoch || (time - $epoch) > $self->cache_ttl_days * 86_400;
  }

  return decode_json($row->raw_results);
}

# Garante a execução (cache ou Overpass), persiste features e devolve
# { digest, geojson, raw }.
sub _ensure_query($self, $query, %opts) {
  my $digest   = $query->digest;
  my $cached   = $self->_cached_raw($digest, $opts{refresh});
  my $geojson;
  my $raw;

  if ($cached) {
    $self->log->info("OSM cache HIT para digest $digest");
    $self->_emit_progress(80, 'Usando dados do cache local');
    $raw     = $cached;
    $geojson = $self->service_class->new(query => $query, log => $self->log)->parse($raw);
  }
  else {
    $self->log->info("OSM cache MISS para digest $digest; consultando Overpass");
    my $svc = $self->service_class->new(
      query        => $query,
      log          => $self->log,
      min_interval => $self->min_interval,
      ($self->overpass_urls ? (overpass_urls => $self->overpass_urls) : ()),
    );
    $svc->on(progress => sub ($evt, $p) {
      my $phase = $p->{phase} // '';
      my ($pct, $msg) = (10, 'Consultando o OpenStreetMap');

      if ($phase eq 'download osm') {
        $pct = 10 + int(($p->{processed} // 0) * 0.3);
        $msg = 'Baixando dados do OpenStreetMap';
      }
      elsif ($phase eq 'geojson') {
        my $total = $p->{total} // 0;
        my $proc  = $p->{processed} // 0;
        $pct = 40 + ($total ? int(($proc / $total) * 50) : 0);
        $msg = sprintf 'Processando feições (%d/%d)', $proc, $total;
      }

      $self->_emit_progress($pct, $msg);
    });

    $geojson = $svc->run;
    $raw     = $svc->raw;

    # Garante a linha em clean.osm_query (proveniência/FK) antes das features.
    $self->_save_query(
      $digest,
      {
        query   => $query->to_ql,
        data    => $svc->raw_body // encode_json($raw),
        elapsed => $svc->elapsed,
      },
      $opts{city_fid},
    );
  }

  $self->_emit_progress(92, 'Persistindo POIs');
  $self->_store_features($query, $digest, $geojson);

  return { digest => $digest, geojson => $geojson, raw => $raw };
}

sub _save_query($self, $digest, $info, $city_fid) {
  $self->log->info("Gravando resultado OSM (digest $digest)");
  $self->schema->resultset('OsmQuery')->update_or_create(
    {
      digest       => $digest,
      query        => $info->{query},
      raw_results  => $info->{data},
      elapsed_time => $info->{elapsed},
      city_fid     => $city_fid,
      last_run     => \'now()',
    }
  );
}

sub _store_features($self, $query, $digest, $geojson) {
  my $dbh = $self->_dbh;

  my $sth_feature = $dbh->prepare(q{
    INSERT INTO clean.osm_feature
      (osm_type, osm_id, tags_key, tags_value, category, geom, properties, updated_at)
    VALUES (?, ?, ?, ?, ?, ST_Transform(ST_GeomFromGeoJSON(?::json), 4674), ?::jsonb, now())
    ON CONFLICT (osm_type, osm_id) DO UPDATE SET
      tags_key   = EXCLUDED.tags_key,
      tags_value = EXCLUDED.tags_value,
      category   = EXCLUDED.category,
      geom       = EXCLUDED.geom,
      properties = EXCLUDED.properties,
      updated_at = now()
  });

  my $sth_link = $dbh->prepare(q{
    INSERT INTO clean.osm_query_feature (digest, osm_type, osm_id)
    VALUES (?, ?, ?)
    ON CONFLICT (digest, osm_type, osm_id) DO NOTHING
  });

  my $stored = 0;
  for my $f (@{ $geojson->{features} // [] }) {
    my $props    = $f->{properties} // {};
    my $osm_type = $props->{osm_type} // next;
    my $osm_id   = $props->{osm_id}   // next;
    next unless $f->{geometry};

    my ($key, $value, $category) = $query->classify($props);

    # #945: to_json (texto), não encode_json (bytes UTF-8): o DBD::Pg com
    # pg_enable_utf8 codificaria os bytes de novo ("AÃ§Ã£o" no lugar de
    # "Ação"). O raw_results do osm_query fica como está: a leitura dele
    # (decode_json) desfaz a camada a mais, e o cache existente depende disso.
    $sth_feature->execute(
      $osm_type, $osm_id, $key, $value, $category,
      to_json($f->{geometry}), to_json($props)
    );
    $sth_link->execute($digest, $osm_type, $osm_id);
    $stored++;
  }

  return $stored;
}

# #1044: as ruas da consulta das vias (só ways, até $VIAS_RAIO), sem apagar o
# que a busca dos equipamentos acabou de relacionar.
sub _relate_school_vias($self, $co, $ano, $digest) {
  return 0 + ($self->_dbh->do(q{
    INSERT INTO clean.school_osm_feature
      (co_entidade, nu_ano_censo, osm_type, osm_id, raio, distance_m, digest)
    SELECT ?, ?, f.osm_type, f.osm_id, ?, ST_Distance(f.geom::geography, esc.geom::geography), ?
      FROM clean.osm_feature f
      JOIN (SELECT COALESCE(geometry, ST_SetSRID(ST_MakePoint(longitude::float, latitude::float), 4674)) AS geom
              FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = ?) esc ON TRUE
     WHERE f.geom IS NOT NULL AND f.osm_type <> 'node' AND f.tags_key = 'highway'
       AND ST_DWithin(f.geom::geography, esc.geom::geography, ?)
       AND (f.osm_type, f.osm_id) IN (SELECT osm_type, osm_id FROM clean.osm_query_feature WHERE digest = ?)
    ON CONFLICT (co_entidade, nu_ano_censo, osm_type, osm_id)
      DO UPDATE SET digest = EXCLUDED.digest, raio = EXCLUDED.raio   -- a rua é da medida (fora do resumo pelo $SEM_VIAS)
  }, undef, $co, $ano, $VIAS_RAIO, $digest, $co, $ano, $VIAS_RAIO, $digest) // 0);
}

sub _relate_school($self, $co, $ano, $raio, $digest) {
  my $dbh = $self->_dbh;

  $dbh->do(
    'DELETE FROM clean.school_osm_feature WHERE co_entidade = ? AND nu_ano_censo = ?',
    undef, $co, $ano
  );

  my $n = $dbh->do(q{
    INSERT INTO clean.school_osm_feature
      (co_entidade, nu_ano_censo, osm_type, osm_id, raio, distance_m, digest)
    SELECT ?, ?, f.osm_type, f.osm_id, ?, 
           ST_Distance(f.geom::geography, esc.geom::geography), ?
      FROM clean.osm_feature f
      JOIN (
        SELECT COALESCE(
                 geometry,
                 ST_SetSRID(ST_MakePoint(longitude::float, latitude::float), 4674)
               ) AS geom
          FROM clean.censo_escolas
         WHERE co_entidade = ? AND nu_ano_censo = ?
      ) esc ON TRUE
     WHERE f.geom IS NOT NULL
       AND ST_DWithin(f.geom::geography, esc.geom::geography, ?)
       AND (f.osm_type, f.osm_id) IN (
         SELECT osm_type, osm_id FROM clean.osm_query_feature WHERE digest = ?
       )
    ON CONFLICT (co_entidade, nu_ano_censo, osm_type, osm_id) DO NOTHING
  }, undef, $co, $ano, $raio, $digest, $co, $ano, $raio, $digest);

  return 0 + ($n // 0);
}

sub _relate_municipio($self, $codigo_ibge, $digest) {
  my $dbh = $self->_dbh;

  $dbh->do(
    'DELETE FROM clean.municipio_osm_feature WHERE codigo_ibge = ?',
    undef, $codigo_ibge
  );

  my $n = $dbh->do(q{
    INSERT INTO clean.municipio_osm_feature (codigo_ibge, osm_type, osm_id, digest)
    SELECT ?, f.osm_type, f.osm_id, ?
      FROM clean.osm_feature f
     WHERE f.geom IS NOT NULL
       AND ST_Within(f.geom, (
             SELECT geometry FROM clean.municipios_sp WHERE codigo_ibge = ?
           ))
       AND (f.osm_type, f.osm_id) IN (
         SELECT osm_type, osm_id FROM clean.osm_query_feature WHERE digest = ?
       )
    ON CONFLICT (codigo_ibge, osm_type, osm_id) DO NOTHING
  }, undef, $codigo_ibge, $digest, $codigo_ibge, $digest);

  return 0 + ($n // 0);
}

1;
