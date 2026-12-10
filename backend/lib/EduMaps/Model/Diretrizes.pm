package EduMaps::Model::Diretrizes;
use Mojo::Base -strict, -signatures;
use utf8;
use Mojo::JSON ();
use EduMaps::Model::Normas;
use EduMaps::Model::Diretrizes::Versao;

# #839 (épico #837, peça 2): o que as normas do PDDE dizem sobre uma ação
# da escola. Junta as peças:
#
#   1. o embedding da descrição da ação (o bge-m3; só o local, sem o Painel
#      liberar o remoto). Sem o modelo, a busca segue só pelo texto;
#   2. a busca híbrida restrita à destinação e ao exercício
#      (EduMaps::Model::Normas);
#   3. os candidatos: os trechos achados e TODAS as vedações das normas da
#      ação (o erro "há base" quando a norma veda é o mais grave);
#   4. a classificação no serviço R (POST /normas/classificar), com as
#      regras duras lá.
#
# Sem norma vigente para a destinação no exercício, a resposta é "não
# encontrei" sem chamar o modelo, e diz isso (`motivo`).

our $LIMITE_BUSCA = 8;

# $q: {acao, destinacao, exercicio}. $deps: {dbh, analytics, config,
# permite_remoto} (o app monta; os testes injetam).
sub classificar ($class, $q, $deps) {
  my ($acao, $dest, $ex) = @{$q}{qw(acao destinacao exercicio)};
  die "acao, destinacao e exercicio são obrigatórios\n" unless length($acao // '') && length($dest // '') && $ex;
  my $remoto = $deps->{permite_remoto} ? 1 : 0;

  my ($emb, $aviso_embed);
  eval {
    my $r = $deps->{analytics}->run_normas_embed([$acao], { local_apenas => !$remoto });
    $emb = $r if $r && $r->{vetores} && @{ $r->{vetores} };
    1;
  } or $aviso_embed = "o embedding não respondeu; a busca foi só pelo texto";

  my $busca = EduMaps::Model::Normas->buscar($deps->{dbh}, {
    texto => $acao, destinacao => $dest, exercicio => $ex, limite => $LIMITE_BUSCA,
    ($emb ? (embedding => $emb->{vetores}[0], modelo => $emb->{modelo}) : ()),
  });

  my %base = (
    versao => $EduMaps::Model::Diretrizes::Versao::VERSAO,
    acao => $acao, destinacao => $dest, exercicio => 0 + $ex,
    modo_busca => $busca->{modo}, propria => $busca->{propria},
    normas => [ map { +{ id => $_->{id}, nome => "$_->{tipo} nº $_->{numero}/$_->{ano}", url_oficial => $_->{url_oficial},
                         situacao => $_->{situacao}, propria => $_->{propria} ? 1 : 0 } } @{ $busca->{normas} } ],
    ($aviso_embed ? (aviso => $aviso_embed) : ()),
  );
  if ($busca->{modo} eq 'sem_norma') {
    return { %base, estado => 'nao_encontrei', motivo => 'sem_norma', citados => [], justificativa => '' };
  }

  # os candidatos: a busca e as vedações, sem repetir
  my (%visto, @cand);
  for my $t (@{ $busca->{trechos} }, @{ $busca->{vedacoes} }) {
    my $id = "$t->{norma_id}#$t->{ordem}";
    next if $visto{$id}++;
    push @cand, { id => $id, norma => $t->{norma}, dispositivo => $t->{dispositivo}, texto => $t->{texto},
                  vedacao => $t->{vedacao} ? Mojo::JSON::true : Mojo::JSON::false,
                  base => $t->{base} ? Mojo::JSON::true : Mojo::JSON::false,
                  url_oficial => $t->{url_oficial}, norma_id => $t->{norma_id}, ordem => $t->{ordem} };
  }
  my $r = $deps->{analytics}->run_normas_classificar({
    acao => $acao, candidatos => [ map { +{ %$_{qw(id norma dispositivo texto vedacao base)} } } @cand ],
    config => $deps->{config} // {}, permite_remoto => $remoto,
  });
  my %por_id = map { ($_->{id} => $_) } @cand;
  my @citados = map {
    my $c = $por_id{$_};
    +{ norma => $c->{norma}, norma_id => $c->{norma_id}, dispositivo => $c->{dispositivo}, texto => $c->{texto},
       vedacao => $c->{vedacao} ? 1 : 0, base => $c->{base} ? 1 : 0, url_oficial => $c->{url_oficial} }
  } grep { $por_id{$_} } (ref $r->{citados} ? @{ $r->{citados} } : grep { defined } $r->{citados});
  return {
    %base,
    estado => $r->{estado}, citados => \@citados, justificativa => $r->{justificativa} // '',
    estado_modelo => $r->{estado_modelo}, regra => $r->{regra}, llm => $r->{llm},
    n_candidatos => scalar @cand,
  };
}

# As dependências a partir do app
sub deps_do_app ($class, $app) {
  my $cfg = $app->model('AppConfig');
  return {
    dbh => $app->schema->storage->dbh,
    analytics => $app->analytics,
    config => $cfg->chat_llm_config || {},
    permite_remoto => $cfg->diretrizes_permite_remoto,
  };
}

1;
