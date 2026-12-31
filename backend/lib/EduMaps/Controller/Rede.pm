package EduMaps::Controller::Rede;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use List::Util ();
use Scalar::Util qw(blessed);
use EduMaps::Model::Mural::Rede;        # #961: o Mural das escolas da rede
use EduMaps::Model::Mural::Plano;       # os tipos do Mural (os rótulos do feed do território)
use EduMaps::Model::Mural::Documento;
use EduMaps::Model::Mural::Parceria;
use EduMaps::Model::Mural::Reuniao;
use EduMaps::Model::Mural::Consulta;
use EduMaps::Model::Mural::Pdde;

# Visão da rede (#394, #375) — /api/rede. Sessão com papel `rede`
# (under gestor#_require_rede). Toda rota com escola confere, A CADA PEDIDO,
# que a escola está num vínculo ativo da conta (_escola_ok): revogar o vínculo
# corta o acesso na hora. Nenhuma rota daqui altera dado de plano.
#
#   GET /api/rede/me                 conta e vínculos ativos
#   GET /api/rede/escolas            escolas em atividade das redes da conta
#   GET /api/rede/escolas/:cod_inep  a escola, se for da rede (403 se não)
#   GET /api/rede/painel             planos das escolas da rede e totais (#396)
#   GET /api/rede/indicadores        metas comparáveis por indicador oficial (#397)
#   GET /api/rede/custos             custo por fonte, previsto × executado (#398; ?exercicio, #404)
#   GET /api/rede/pdde/saldo-parado  escolas da rede com o saldo do PDDE parado (#716)
#   GET/PUT /api/rede/pdde/prazos    os prazos do PDDE que a rede define (#717; ?ano)
#   GET /api/rede/pdde/adimplencia   a situação da prestação de contas das escolas (#717)
#   GET /api/rede/manutencao         necessidades e recurso por escola, sem nota composta (#718; ?ano)
#   GET /api/rede/dinheiro           o dinheiro da rede: totais, escolas com indicadores e alertas,
#                                    UEx não ligadas (#719; ?alerta=1&dep=&mun=&q=)
#   GET /api/rede/dinheiro.csv       a lista de escolas filtrada, em CSV (#719)
#   GET /api/rede/escolas/:cod_inep/planos                 planos não arquivados
#   GET /api/rede/escolas/:cod_inep/planos/:id/relatorio   relatório (só leitura)

sub me($self) {
  my $model = $self->instantiate_model(model => 'Pesquisa');
  $self->render(json => $model->rede_conta($self->stash('gestor')->{id}));
}

sub escolas($self) {
  my $model = $self->instantiate_model(model => 'Pesquisa');
  $self->render(json => { escolas => $model->rede_escolas($self->stash('gestor')->{id}) });
}

sub escola($self) {
  my $e = $self->_escola_ok or return;
  $self->render(json => {
    cod_inep  => $e->{co_entidade} + 0,
    nome      => $e->{no_entidade},
    municipio => $e->{no_municipio},
    uf        => $e->{sg_uf},
  });
}

sub painel($self) {
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => $self->model('Gestor')->rede_painel($escolas));
}

# #1029: o calendário da rede: os prazos dela (PDDE, adesão, período
# eleitoral) e, por dia, as ações das escolas (contagens, decisão de 20/12).
sub _calendario($self, $de, $ate) {
  require EduMaps::Model::Calendario;
  my $M = 'EduMaps::Model::Calendario';
  my $dbh = $self->app->schema->storage->dbh;
  my ($p, $erro) = $M->periodo($dbh, $de, $ate);
  return (undef, $erro) unless $p;
  my (undef, $redes) = $self->_redes_vinculo;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  return ($M->rede($dbh, $redes, $escolas, $p));
}

sub calendario($self) {
  my ($out, $erro) = eval { $self->_calendario($self->param('de'), $self->param('ate')) };
  if ($@) { $self->app->log->error("Rede calendario: $@"); return $self->render(json => { error => 'Não foi possível carregar o calendário agora.' }, status => 500) }
  return $self->render(json => { error => $erro }, status => 400) unless $out;
  $self->render(json => $out);
}

# #1033 (rodada OP, OP-07): a autoavaliação das escolas pelo Indique. O
# agregado por dimensão e indicador (sem nome de escola, com o piso de
# escolas) e os problemas que as escolas encaminharam à secretaria.
sub autoavaliacao ($self) {
  require EduMaps::Model::Autoavaliacao;
  my $M = 'EduMaps::Model::Autoavaliacao';
  my $dbh = $self->app->schema->storage->dbh;
  my $ano = $self->param('ano') // $M->ano_atual($dbh);
  return $self->render(json => { error => 'Ano inválido: de até 10 anos atrás até o atual.' }, status => 400)
    unless $M->ano_valido($dbh, $ano);
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => $M->rede($dbh, $escolas, $ano));
}

# #1043 (OE-02): a autoavaliação no documento do conselho: só os totais.
sub autoavaliacao_conselho ($self) {
  require EduMaps::Model::Autoavaliacao;
  my $M = 'EduMaps::Model::Autoavaliacao';
  my $dbh = $self->app->schema->storage->dbh;
  my $ano = $self->param('ano') // $M->ano_atual($dbh);
  return $self->render(json => { error => 'Ano inválido: de até 10 anos atrás até o atual.' }, status => 400)
    unless $M->ano_valido($dbh, $ano);
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => $M->conselho($dbh, $escolas, $ano));
}

# #1031 (rodada OP, OP-05): os pedidos da rede às escolas.
sub _pedidos_ctx ($self) {
  require EduMaps::Model::PedidosRede;
  my (undef, $redes) = $self->_redes_vinculo;
  return ('EduMaps::Model::PedidosRede', $self->app->schema->storage->dbh, $redes);
}

sub pedidos ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => $M->rede($dbh, $redes, $escolas));
}

sub pedido_criar ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Envie o pedido em JSON.' }, status => 400) unless ref $in eq 'HASH';
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  my ($id, $erro) = $M->criar($dbh, $self->stash('gestor')->{id}, $redes, $escolas, $in);
  return $self->render(json => { error => $erro }, status => 400) unless $id;
  $self->render(json => { id => 0 + $id }, status => 201);
}

sub pedido_prazo ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my ($ok, $err) = $M->alterar_prazo($dbh, $redes, $self->param('id'), ($self->req->json // {})->{prazo});
  return $self->render(json => { error => $err->[1] }, status => $err->[0]) unless $ok;
  $self->render(json => { ok => 1 });
}

sub pedido_cancelar ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my ($ok, $err) = $M->cancelar($dbh, $self->stash('gestor')->{id}, $redes, $self->param('id'));
  return $self->render(json => { error => $err->[1] }, status => $err->[0]) unless $ok;
  $self->render(json => { ok => 1 });
}

# o documento que a escola anexou à resposta: só ele, e só para a rede do pedido
sub pedido_documento ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my $row = $M->documento_da_resposta($dbh, $redes, $self->param('id'), $self->param('cod_inep'));
  return $self->render(json => { error => 'Documento não encontrado.' }, status => 404) unless $row;
  my $abs = ($self->app->config->{upload_dir} // './var/uploads') . "/$row->{caminho}";
  return $self->render(json => { error => 'Arquivo não encontrado no servidor.' }, status => 404) unless -f $abs;
  $self->res->headers->cache_control('no-store');
  $self->reply->file($abs, { filename => $row->{nome_original} });
}

# os totais do ano para o conselho (P5): sem títulos nem textos
sub pedidos_conselho ($self) {
  my ($M, $dbh, $redes) = $self->_pedidos_ctx;
  my $ano = $self->param('ano') // (localtime)[5] + 1900;
  return $self->render(json => { error => 'Ano inválido (AAAA).' }, status => 400) unless $ano =~ /^20\d\d$/;
  $self->render(json => $M->conselho($dbh, $redes, $ano));
}

# #1030: as escolas da rede com mudança forte no Censo (só o que o INEP
# publicou; a rede não corrige nada aqui).
sub conferencia_censo($self) {
  require EduMaps::Model::ConferenciaCenso;
  my $out = eval {
    my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
    EduMaps::Model::ConferenciaCenso->rede($self->app->schema->storage->dbh, $escolas);
  };
  unless ($out) { $self->app->log->error("Rede conferencia_censo: $@"); return $self->render(json => { error => 'Não foi possível carregar a conferência do Censo agora.' }, status => 500) }
  $self->render(json => $out);
}

# #1117 (BP-02): as pessoas com indício de acúmulo na folha das redes do
# vínculo (só a conta da própria rede vê os nomes, D-BP-1).
sub acumulo($self) {
  require EduMaps::Model::FolhaAcumulo;
  my $ano = $self->param('ano');
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano ne '' && $ano !~ /^\d{4}$/;
  my ($v) = $self->_redes_vinculo;
  my $out = eval { EduMaps::Model::FolhaAcumulo->rede($self->app->schema->storage->dbh, $v,
    ano => (defined $ano && $ano ne '' ? $ano : undef)) };
  unless ($out) { $self->app->log->error("Rede acumulo: $@"); return $self->render(json => { error => 'Não foi possível carregar o indício de acúmulo agora.' }, status => 500) }
  $self->render(json => $out);
}

# #1116 (BP-01): a equipe das escolas da rede e a busca pelo nome dentro da
# rede (?nome=, 3 letras ou mais; D-BP-1: só no escopo da conta).
sub equipe($self) {
  require EduMaps::Model::FolhaEquipe;
  my $ano = $self->param('ano');
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano ne '' && $ano !~ /^\d{4}$/;
  my $nome = $self->param('nome');
  return $self->render(status => 400, json => { erro => 'nome_longo' }) if defined $nome && length($nome) > 80;
  my ($v) = $self->_redes_vinculo;
  my $out = eval { EduMaps::Model::FolhaEquipe->rede($self->app->schema->storage->dbh, $v,
    ano => (defined $ano && $ano ne '' ? $ano : undef), nome => $nome) };
  unless ($out) { $self->app->log->error("Rede equipe: $@"); return $self->render(json => { error => 'Não foi possível carregar a equipe da rede agora.' }, status => 500) }
  $self->render(json => $out);
}

sub calendario_ics($self) {
  my ($de, $ate) = ($self->param('de'), $self->param('ate'));
  unless ($de || $ate) {
    ($de, $ate) = $self->app->schema->storage->dbh->selectrow_array(
      q{SELECT ((now() AT TIME ZONE 'America/Sao_Paulo')::date - 30)::text, ((now() AT TIME ZONE 'America/Sao_Paulo')::date + 365)::text});
  }
  my ($out, $erro) = eval { $self->_calendario($de, $ate) };
  if ($@) { $self->app->log->error("Rede calendario: $@"); return $self->render(json => { error => 'Não foi possível carregar o calendário agora.' }, status => 500) }
  return $self->render(json => { error => $erro }, status => 400) unless $out;
  # no arquivo: os prazos da rede e um evento por dia com as ações das escolas
  my @itens = (@{ $out->{itens} }, map { +{
    id => "acoes-$_->{data}", tipo => 'acoes_escolas', data => $_->{data}, situacao => 'no_prazo',
    titulo => sprintf('%d %s de %d %s vence%s', $_->{acoes}, $_->{acoes} == 1 ? 'ação' : 'ações',
                      scalar @{ $_->{escolas} }, @{ $_->{escolas} } == 1 ? 'escola' : 'escolas', $_->{acoes} == 1 ? '' : 'm'),
    detalhe => join('; ', map { "$_->{nome} ($_->{acoes})" } @{ $_->{escolas} }), link => '/rede/escolas',
  } } @{ $out->{acoes_por_dia} });
  $self->_responder_ics('EduMaps::Model::Calendario', 'EduMaps: prazos da rede', \@itens, 'calendario-rede.ics',
    '-rede' . $self->stash('gestor')->{id});
}

# #780 (DS-03): a evolução das matrículas da rede e as escolas que mais ganharam e perderam.
sub matriculas($self) {
  require EduMaps::Model::MatriculasSerie;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => EduMaps::Model::MatriculasSerie->rede($self->app->schema->storage->dbh, $escolas));
}

sub indicadores($self) {
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => $self->model('Gestor')->rede_indicadores($escolas));
}

# ?exercicio=AAAA (#404): previsto pelo ano do prazo, executado pelo da execução.
sub custos($self) {
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  my $out = eval { $self->model('Gestor')->rede_custos($escolas, $self->param('exercicio')) };
  if (my $err = $@) {
    if (blessed $err && $err->isa('EduMaps::Roles::Business::Gestor::Planos::Erro')) {
      return $self->render(json => { error => $err->mensagem }, status => $err->status);
    }
    die $err;
  }
  $self->render(json => $out);
}

# #716: as escolas da rede com repasse do PDDE sem execução registrada há
# mais de N dias (dinheiro.pdde.saldo_parado_dias).
sub pdde_saldo_parado($self) {
  require EduMaps::Model::PddeEscola;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} }
    // $EduMaps::Model::PddeEscola::SALDO_PARADO_DIAS;
  my $sp = EduMaps::Model::PddeEscola->saldo_parado($self->app->schema->storage->dbh,
    [ map { $_->{cod_inep} } @$escolas ], $dias);
  my @lista = sort { $b->{dias} <=> $a->{dias} || $a->{nome} cmp $b->{nome} }
    map { +{ cod_inep => $_->{cod_inep}, nome => $_->{nome}, %{ $sp->{ $_->{cod_inep} } } } }
    grep { $sp->{ $_->{cod_inep} } } @$escolas;
  $self->render(json => { dias => 0 + $dias, n_escolas => scalar @$escolas, escolas => \@lista });
}

# #717: os prazos do PDDE (execução e prestação de contas da UEx) por rede
# vinculada e ano. O FNDE delegou à EEx o prazo da UEx (Comunicado 72/2021).
sub _ano_param($self) {
  my $ano = $self->param('ano') // ((localtime)[5] + 1900);
  return $ano =~ /^\d{4}$/ ? $ano : undef;
}

sub pdde_prazos($self) {
  require EduMaps::Model::PddePrestacao;
  my $ano = $self->_ano_param // return $self->render(json => { error => 'Ano inválido.' }, status => 400);
  my $v = $self->instantiate_model(model => 'Pesquisa')->rede_vinculos_ativos($self->stash('gestor')->{id});
  $self->render(json => { ano => 0 + $ano,
    redes => EduMaps::Model::PddePrestacao->rede_prazos($self->app->schema->storage->dbh, $v, $ano) });
}

sub pdde_prazos_definir($self) {
  require EduMaps::Model::PddePrestacao;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  my ($dep, $mun, $ano) = @{$in}{qw(tp_dependencia co_municipio ano)};
  return $self->render(json => { error => 'Informe a rede (tp_dependencia, co_municipio) e o ano.' }, status => 400)
    unless ($dep // '') =~ /^[123]$/ && ($mun // '') =~ /^\d{7}$/ && ($ano // '') =~ /^\d{4}$/;
  my %d;
  for my $k (qw(prazo_execucao prazo_prestacao)) {
    my $v = $in->{$k};
    $v = undef if defined $v && $v eq '';
    return $self->render(json => { error => "Data inválida em $k (AAAA-MM-DD)." }, status => 400)
      if defined $v && $v !~ /^\d{4}-\d{2}-\d{2}$/;
    $d{$k} = $v;
  }
  return $self->render(json => { error => 'O prazo da prestação de contas não pode ser antes do prazo de execução.' }, status => 400)
    if $d{prazo_execucao} && $d{prazo_prestacao} && $d{prazo_prestacao} lt $d{prazo_execucao};
  my $gid = $self->stash('gestor')->{id};
  my $v = $self->instantiate_model(model => 'Pesquisa')->rede_vinculos_ativos($gid);
  return $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403)
    unless grep { $_->{tp_dependencia} == $dep && $_->{co_municipio} == $mun } @$v;
  my $dbh = $self->app->schema->storage->dbh;
  my $ok = eval { EduMaps::Model::PddePrestacao->definir_prazos($dbh, $gid, $dep, $mun, $ano, @d{qw(prazo_execucao prazo_prestacao)}) };
  return $self->render(json => { error => 'Data inexistente.' }, status => 400) unless $ok;
  $self->render(json => { ano => 0 + $ano, redes => EduMaps::Model::PddePrestacao->rede_prazos($dbh, $v, $ano) });
}

sub pdde_adimplencia($self) {
  require EduMaps::Model::PddePrestacao;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  # #758: sem ?ano=, o último exercício com dado do FNDE nas escolas da rede
  my $ano = defined $self->param('ano') ? $self->_ano_param
    : (EduMaps::Model::PddePrestacao->rede_anos_fnde($self->app->schema->storage->dbh, $escolas)->[0] // $self->_ano_param);
  return $self->render(json => { error => 'Ano inválido.' }, status => 400) unless defined $ano;
  $self->render(json => EduMaps::Model::PddePrestacao->rede_adimplencia($self->app->schema->storage->dbh, $escolas, $ano));
}

# #718: por escola, as necessidades abertas, o custo informado, o repasse por
# aluno e o saldo estimado do PDDE no ano.
sub manutencao($self) {
  require EduMaps::Model::Manutencao;
  my $ano = $self->_ano_param // return $self->render(json => { error => 'Ano inválido.' }, status => 400);
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => EduMaps::Model::Manutencao->rede($self->app->schema->storage->dbh, $escolas, $ano));
}

# #719: o dinheiro da rede.
sub _dinheiro($self) {
  require EduMaps::Model::DinheiroRede;
  require EduMaps::Model::PddeEscola;
  my $gid = $self->stash('gestor')->{id};
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  my $vinculos = $pm->rede_vinculos_ativos($gid);
  my $escolas  = $pm->rede_escolas($gid);
  my $dbh = $self->app->schema->storage->dbh;
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} }
    // $EduMaps::Model::PddeEscola::SALDO_PARADO_DIAS;
  my $M = 'EduMaps::Model::DinheiroRede';
  my $ano = $M->ano_padrao($dbh, $escolas);
  my %f = (alerta => scalar $self->param('alerta'), q => scalar $self->param('q'));
  for my $k (qw(dep mun)) {
    my $v = $self->param($k);
    $f{$k} = $v if defined $v && $v =~ /^\d{1,7}$/;
  }
  my $todas = $M->escolas($dbh, $escolas, $ano, $dias);
  return {
    ano => $ano, saldo_parado_dias => 0 + $dias, n_escolas => scalar @$escolas,
    n_com_alerta => scalar(grep { @{ $_->{alertas} } } @$todas),
    %{ $M->resumo_saldo($todas) },   # #761: n_acompanham, n_sem_acompanhamento, saldo_estimado_acompanhadas
    vinculos => $vinculos, filtros => \%f,
    escolas => $M->filtrar($todas, \%f),
    _todas => $todas,
  }, $M, $dbh, $vinculos, $escolas;
}

sub dinheiro($self) {
  my ($out, $M, $dbh, $vinculos, $escolas) = $self->_dinheiro;
  delete $out->{_todas};
  $out->{totais}      = $M->totais($dbh, $vinculos, $escolas);
  $out->{nao_ligadas} = $M->nao_ligadas($dbh, $vinculos);
  my $exec = $self->_execucao($dbh, $vinculos);
  $out->{n_alertas_execucao} = EduMaps::Model::ExecucaoEducacao->n_alertas($exec);
  $out->{n_alertas_minimos}  = EduMaps::Model::MinimosEducacao->n_alertas($exec);   # #721
  $self->render(json => $out);
}

sub dinheiro_execucao($self) {
  my $vinculos = $self->instantiate_model(model => 'Pesquisa')->rede_vinculos_ativos($self->stash('gestor')->{id});
  my $exec = $self->_execucao($self->app->schema->storage->dbh, $vinculos);
  $self->render(json => { execucao => $exec, n_alertas => EduMaps::Model::ExecucaoEducacao->n_alertas($exec),
    n_alertas_minimos => EduMaps::Model::MinimosEducacao->n_alertas($exec) });
}

# #720: a execução orçamentária da educação de cada ente da rede.
# ?ano_execucao=AAAA escolhe o exercício (senão, o último fechado).
sub _execucao($self, $dbh, $vinculos) {
  require EduMaps::Model::ExecucaoEducacao;
  require EduMaps::Model::MinimosEducacao;
  my $ano = $self->param('ano_execucao');
  $ano = undef unless defined $ano && $ano =~ /^\d{4}$/;
  my $limite = eval { $self->instantiate_model(model => 'AppConfig')->execucao_limite_pago }
    // $EduMaps::Model::ExecucaoEducacao::LIMITE_PAGO;
  return EduMaps::Model::ExecucaoEducacao->da_rede($dbh, $vinculos, $ano, $limite);
}

sub dinheiro_execucao_csv($self) {
  require Encode;
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  my $vinculos = $pm->rede_vinculos_ativos($self->stash('gestor')->{id});
  my $exec = $self->_execucao($self->app->schema->storage->dbh, $vinculos);
  my ($ano) = map { $_->{execucao}{exercicio} } grep { $_->{execucao} } @$exec;
  $self->res->headers->content_disposition(sprintf 'attachment; filename="execucao-da-educacao-%s.csv"', $ano // 'sem-dado');
  $self->render(data => Encode::encode('UTF-8', "\x{FEFF}" . EduMaps::Model::ExecucaoEducacao->csv($exec)), format => 'csv');
}

sub dinheiro_csv($self) {
  require Encode;
  my ($out, $M) = $self->_dinheiro;
  $self->res->headers->content_disposition(sprintf 'attachment; filename="dinheiro-da-rede-%s.csv"', $out->{ano} // 'sem-ano');
  $self->render(data => Encode::encode('UTF-8', "\x{FEFF}" . $M->csv($out->{escolas}, $out->{ano} // '')), format => 'csv');
}

# #842: as normas do PDDE nas ações das escolas (a rede só lê)
sub _diretrizes($self) {
  require EduMaps::Model::Diretrizes::Rede;
  my $ano = $self->_ano_param // return;
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  my $gid = $self->stash('gestor')->{id};
  return EduMaps::Model::Diretrizes::Rede->resumo($self->app->schema->storage->dbh, $pm->rede_escolas($gid),
    $pm->rede_vinculos_ativos($gid), $ano);
}

sub diretrizes($self) {
  my $r = $self->_diretrizes // return $self->render(json => { error => 'Ano inválido.' }, status => 400);
  $self->render(json => $r);
}

sub diretrizes_csv($self) {
  require Encode;
  my $r = $self->_diretrizes // return $self->render(json => { error => 'Ano inválido.' }, status => 400);
  $self->res->headers->content_disposition(sprintf 'attachment; filename="normas-pdde-rede-%s.csv"', $r->{ano});
  $self->render(data => Encode::encode('UTF-8', "\x{FEFF}" . EduMaps::Model::Diretrizes::Rede->csv($r)), format => 'csv');
}

# #859 (épico #854): os apontes do assessor nas escolas da rede, com o desfecho.
sub _assessor($self) {
  require EduMaps::Model::Assessor::Rede;
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  my $gid = $self->stash('gestor')->{id};
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} };
  # #899 (PL-03): lê os apontes gravados; a leitura velha (ou de escola nunca
  # lida) pede o job em segundo plano, e a tela diz que está atualizando.
  require EduMaps::Task::AssessorRede;
  my $r = EduMaps::Model::Assessor::Rede->resumo($self->app->schema->storage->dbh, $pm->rede_escolas($gid),
    $pm->rede_vinculos_ativos($gid), atualizar => 0, (defined $dias ? (saldo_parado_dias => $dias) : ()));
  my $job = EduMaps::Task::AssessorRede::pendente($self->app, $gid);
  $job //= EduMaps::Task::AssessorRede::pedir($self->app, $gid)->{job_id} if $r->{leitura}{pede_atualizacao} && $r->{n_escolas};
  $r->{leitura}{atualizando} = $job ? Mojo::JSON::true : Mojo::JSON::false;
  return $r;
}

sub assessor($self) { $self->render(json => $self->_assessor) }

# POST /api/rede/assessor/atualizar — "atualizar agora": o job em segundo plano.
sub assessor_atualizar($self) {
  require EduMaps::Task::AssessorRede;
  my $r = EduMaps::Task::AssessorRede::pedir($self->app, $self->stash('gestor')->{id});
  $self->render(json => { ok => 1, %$r }, status => 202);
}

# #897, #898: as contas de gestor das escolas da rede.
sub _rce($self, $code, $status = 200) {
  my $out = eval { $code->() };
  if (my $err = $@) {
    return $self->render(json => { error => $err->mensagem }, status => $err->status)
      if Scalar::Util::blessed($err) && $err->isa('EduMaps::Roles::Business::Pesquisa::Rede::Erro');
    die $err;
  }
  $self->render(json => $out, status => $status);
}

sub contas_escolas($self) {
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    my $r = $pm->rede_contas_escolas($self->stash('gestor')->{id});
    $r->{email_pronto} = $self->rede_convite_email_pronto ? Mojo::JSON::true : Mojo::JSON::false;   # #1048
    $r;
  });
}

# #1048 (CV-01): reenvia por e-mail o convite de todas as convidadas da rede
# com o link vencido (um e-mail por conta, a mesma fila do convite).
sub contas_escolas_reenviar_vencidos($self) {
  return $self->render(json => { error => 'O e-mail da plataforma não está configurado.' }, status => 409)
    unless $self->rede_convite_email_pronto;
  my $rede = $self->stash('gestor')->{id};
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    my $ids = $pm->rede_convites_vencidos($rede);
    $self->rede_convite_enfileirar($_, $rede) for @$ids;
    { enfileirados => scalar @$ids };
  }, 202);
}

sub conta_escola_decidir($self) {
  my $in = $self->req->json;
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    $pm->rede_conta_escola_decidir($self->stash('gestor')->{id}, $self->param('id'), ref $in eq 'HASH' ? $in->{situacao} : undef);
  });
}

sub escola_convidar($self) {
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  my $v = $self->app->validator->validation;
  $v->input($in);
  $v->required('nome', 'trim')->size(3, 120);
  $v->required('email', 'trim')->like(qr/^[^@\s]+@[^@\s]+\.[^@\s]+$/);
  $v->optional('cargo', 'trim')->size(0, 80);
  return $self->render(json => { error => 'Informe o nome (3 a 120 letras) e um e-mail válido.', campos => $v->failed }, status => 400)
    if $v->has_error;
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    $pm->rede_escola_convidar($self->stash('gestor')->{id}, $self->param('cod_inep'),
      { nome => $v->param('nome'), email => $v->param('email'), cargo => $v->param('cargo') });
  }, 201);
}

# #1042 (OE-01): o convite das escolas em lote, por e-mail da plataforma.
sub escolas_convites_previa($self) {
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    my $p = $pm->rede_escolas_lote_previa($self->stash('gestor')->{id}, $in->{texto});
    delete $_->{_dig} for @{ $p->{linhas} };
    $p->{email_pronto} = $self->rede_convite_email_pronto ? Mojo::JSON::true : Mojo::JSON::false;
    $p;
  });
}

sub escolas_convites($self) {
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  return $self->render(json => { error => 'O e-mail da plataforma não está configurado: peça à administração antes de convidar em lote.' }, status => 409)
    unless $self->rede_convite_email_pronto;
  my $rede = $self->stash('gestor')->{id};
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    $pm->rede_escolas_lote_convidar($rede, $in->{texto}, sub ($id) { $self->rede_convite_enfileirar($id, $rede) });
  }, 201);
}

sub conta_escola_convite_email($self) {
  return $self->render(json => { error => 'O e-mail da plataforma não está configurado.' }, status => 409)
    unless $self->rede_convite_email_pronto;
  my $rede = $self->stash('gestor')->{id};
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub {
    my $g = $pm->_rce_conta_da_rede($rede, $self->param('id'));
    $pm->_rd_falha(409, 'Esta conta já definiu a senha: não precisa de convite.') if $g->{senha_definida};
    $self->rede_convite_enfileirar($g->{id}, $rede);
    { enfileirado => Mojo::JSON::true };
  }, 202);
}

sub conta_escola_convite($self) {
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  $self->_rce(sub { $pm->rede_escola_convite_novo($self->stash('gestor')->{id}, $self->param('id')) }, 201);
}

sub assessor_csv($self) {
  require Encode;
  my $r = $self->_assessor;
  $self->res->headers->content_disposition(sprintf 'attachment; filename="assessor-rede-%s.csv"', $r->{ano});
  $self->render(data => Encode::encode('UTF-8', "\x{FEFF}" . EduMaps::Model::Assessor::Rede->csv($r)), format => 'csv');
}

sub escola_planos($self) {
  my $e = $self->_escola_ok or return;
  $self->render(json => { planos => $self->model('Gestor')->planos_listar($e->{co_entidade}) });
}

# O mesmo relatório que a escola imprime, só leitura (não sincroniza nada).
# "Emitido por" é o cargo da conta de rede que pediu.
sub relatorio($self) {
  my $e = $self->_escola_ok or return;
  my $out = eval {
    $self->model('Gestor')->plano_relatorio($e->{co_entidade}, $self->param('id'),
      $self->stash('gestor')->{id}, { somente_leitura => 1, exercicio => $self->param('exercicio') });
  };
  if (my $err = $@) {
    if (blessed $err && $err->isa('EduMaps::Roles::Business::Gestor::Planos::Erro')) {
      return $self->render(json => { error => $err->mensagem }, status => $err->status);
    }
    $self->app->log->error("Rede relatorio: $err");
    return $self->render(json => { error => 'Não foi possível gerar o relatório.' }, status => 500);
  }
  $self->render(json => $out);
}

# A escola de :cod_inep, se estiver num vínculo ativo da conta; senão 403.
sub _escola_ok($self) {
  my $e = $self->instantiate_model(model => 'Pesquisa')
    ->rede_escola($self->stash('gestor')->{id}, $self->param('cod_inep'));
  return $e if $e;
  $self->render(json => { error => 'Esta escola não é de uma rede da sua conta.' }, status => 403);
  return;
}


# #869: as janelas de adesão aos programas do PDDE que a rede informa para as
# suas escolas (e as nacionais, do admin, só para ver). Só a rede de um
# vínculo ativo da conta.
sub _redes_vinculo ($self) {
  my $v = $self->instantiate_model(model => 'Pesquisa')->rede_vinculos_ativos($self->stash('gestor')->{id});
  return ($v, [ map { [ 0 + $_->{tp_dependencia}, 0 + $_->{co_municipio} ] } @$v ]);
}

# #697 (épico #689, RF-006): o IDEB das escolas da rede contra o esperado
# pelo contexto. Só a conta de rede (D5, 2026-12-12).
sub ideb_esperado ($self) {
  require EduMaps::Model::IdebEsperado;
  my ($v) = $self->_redes_vinculo;
  $self->render(json => EduMaps::Model::IdebEsperado->para_rede($self->app->schema->storage->dbh, $v));
}

# #992 (PD-02): a gestão no Censo, só o agregado de cada rede vinculada.
sub gestao_censo ($self) {
  require EduMaps::Model::GestaoCenso;
  my ($v) = $self->_redes_vinculo;
  $self->render(json => EduMaps::Model::GestaoCenso->para_rede($self->app->schema->storage->dbh, $v));
}

# #993 (rodada PD): a trilha de formação em gestão. A rede cadastra, edita e
# remove só as formações das próprias redes; as nacionais e as da UF (da
# administração) aparecem só para ver.
sub _hoje { my @t = localtime; sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3] }

sub _formacoes_lista ($self, $redes) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  return { aviso => $M->aviso, formacoes => $M->para_rede($self->app->schema->storage->dbh, $redes, _hoje()) };
}

sub formacoes ($self) {
  my ($v, $redes) = $self->_redes_vinculo;
  $self->render(json => { %{ $self->_formacoes_lista($redes) }, redes => [ map { +{ tp_dependencia => 0 + $_->{tp_dependencia},
    co_municipio => 0 + $_->{co_municipio}, municipio => $_->{municipio}, dependencia => $_->{dependencia} } } @$v ] });
}

sub formacao_criar ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  my $in = $self->req->json;
  my ($d, $erro) = $M->validar($in, _hoje());
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my ($dep, $mun) = @{$in}{qw(tp_dependencia co_municipio)};
  return $self->render(json => { error => 'Informe a rede (tp_dependencia, co_municipio).' }, status => 400)
    unless ($dep // '') =~ /^[123]$/ && ($mun // '') =~ /^\d{7}$/;
  my (undef, $redes) = $self->_redes_vinculo;
  return $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403)
    unless grep { $_->[0] == $dep && $_->[1] == $mun } @$redes;
  my $id = $M->criar($self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $d, [ $dep, $mun ]);
  $self->render(json => { id => $id, %{ $self->_formacoes_lista($redes) } }, status => 201);
}

sub formacao_editar ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  my ($d, $erro) = $M->validar($self->req->json, _hoje());
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my (undef, $redes) = $self->_redes_vinculo;
  my $dbh = $self->app->schema->storage->dbh;
  my $ok = grep { $M->atualizar($dbh, $self->stash('gestor')->{id}, $self->param('id'), $d, $_) } @$redes;
  return $self->render(json => { error => 'Formação não encontrada nas redes da sua conta.' }, status => 404) unless $ok;
  $self->render(json => $self->_formacoes_lista($redes));
}

# #1003 (GM-06): a rede indica uma oferta nacional ou da UF às suas escolas.
# Corpo: { tp_dependencia, co_municipio, indica: true|false }.
sub formacao_indicar ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido.' }, status => 400) unless ref $in eq 'HASH';
  my ($dep, $mun) = @{$in}{qw(tp_dependencia co_municipio)};
  return $self->render(json => { error => 'Informe a rede (tp_dependencia, co_municipio).' }, status => 400)
    unless ($dep // '') =~ /^[123]$/ && ($mun // '') =~ /^\d{7}$/;
  my (undef, $redes) = $self->_redes_vinculo;
  return $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403)
    unless grep { $_->[0] == $dep && $_->[1] == $mun } @$redes;
  my $ok = EduMaps::Model::FormacoesGestao->indicar($self->app->schema->storage->dbh, $self->stash('gestor')->{id},
    $self->param('id'), [ 0 + $dep, 0 + $mun ], $in->{indica} ? 1 : 0);
  return $self->render(json => { error => 'A rede indica só as ofertas nacionais e as da UF dela.' }, status => 404) unless $ok;
  $self->render(json => $self->_formacoes_lista($redes));
}

sub formacao_remover ($self) {
  require EduMaps::Model::FormacoesGestao;
  my $M = 'EduMaps::Model::FormacoesGestao';
  my (undef, $redes) = $self->_redes_vinculo;
  my $dbh = $self->app->schema->storage->dbh;
  my $ok = grep { $M->remover($dbh, $self->param('id'), $_) } @$redes;
  return $self->render(json => { error => 'Formação não encontrada nas redes da sua conta.' }, status => 404) unless $ok;
  $self->render(json => $self->_formacoes_lista($redes));
}

# #894 (AE-02): a que políticas a rede deveria aderir, quantas escolas isso
# abre para os programas do PDDE, e a adesão que a rede informa.
sub politicas ($self) {
  require EduMaps::Model::Assessor::Politicas;
  my ($v) = $self->_redes_vinculo;
  my $escolas = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => EduMaps::Model::Assessor::Politicas->para_rede($self->app->schema->storage->dbh, $v, $escolas));
}

sub politica_informar ($self) {
  require EduMaps::Model::Assessor::Politicas;
  my $M = 'EduMaps::Model::Assessor::Politicas';
  my @t = localtime;
  my ($d, $erro) = $M->validar($self->req->json, sprintf('%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3]));
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my (undef, $redes) = $self->_redes_vinculo;
  return $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403)
    unless grep { $_->[0] == $d->{tp_dependencia} && $_->[1] == $d->{co_municipio} } @$redes;
  my $dbh = $self->app->schema->storage->dbh;
  $M->informar($dbh, $self->stash('gestor')->{id}, $d);
  $self->render(json => { politica => $d->{politica},
    adesao => $M->adesoes($dbh, $d->{tp_dependencia}, $d->{co_municipio})->{ $d->{politica} } });
}

sub adesoes ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my ($v, $redes) = $self->_redes_vinculo;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  $self->render(json => { programas => $M->programas, redes => [ map { +{ tp_dependencia => 0 + $_->{tp_dependencia},
      co_municipio => 0 + $_->{co_municipio}, municipio => $_->{municipio}, dependencia => $_->{dependencia} } } @$v ],
    janelas => $M->listar($self->app->schema->storage->dbh, $redes) });
}

sub adesao_criar ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  my $in = $self->req->json;
  my ($d, $erro) = $M->validar($in);
  return $self->render(json => { error => $erro }, status => 400) unless $d;
  my ($dep, $mun) = @{$in}{qw(tp_dependencia co_municipio)};
  return $self->render(json => { error => 'Informe a rede (tp_dependencia, co_municipio).' }, status => 400)
    unless ($dep // '') =~ /^[123]$/ && ($mun // '') =~ /^\d{7}$/;
  my (undef, $redes) = $self->_redes_vinculo;
  return $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403)
    unless grep { $_->[0] == $dep && $_->[1] == $mun } @$redes;
  my $dbh = $self->app->schema->storage->dbh;
  my $id = eval { $M->criar($dbh, $self->stash('gestor')->{id}, $d, [ $dep, $mun ]) }
    or return $self->render(json => { error => 'Data inexistente.' }, status => 400);
  $self->render(json => { id => $id, janelas => $M->listar($dbh, $redes) }, status => 201);
}

sub adesao_remover ($self) {
  require EduMaps::Model::AdesaoJanelas;
  my $M = 'EduMaps::Model::AdesaoJanelas';
  my (undef, $redes) = $self->_redes_vinculo;
  my $dbh = $self->app->schema->storage->dbh;
  my $ok = grep { $M->remover($dbh, $self->param('id'), $_) } @$redes;
  return $self->render(json => { error => 'Janela não encontrada nas redes da sua conta.' }, status => 404) unless $ok;
  $self->render(json => { janelas => $M->listar($dbh, $redes) });
}

# ---------------------------------------------------------------------------
# #961 (épico #962, MP-05): o Mural das escolas da rede. Ver (o painel e o
# feed do território), suspender uma escola ou a rede, e o modo período
# eleitoral. Só a rede de um vínculo ativo da conta.
# ---------------------------------------------------------------------------

sub _mural_rede_corpo ($self) {
  my $in = $self->req->json;
  $self->render(json => { error => 'Corpo JSON inválido' }, status => 400), return unless ref $in eq 'HASH';
  my ($dep, $mun) = @{$in}{qw(tp_dependencia co_municipio)};
  $self->render(json => { error => 'Informe a rede (tp_dependencia, co_municipio).' }, status => 400), return
    unless ($dep // '') =~ /^[23]$/ && ($mun // '') =~ /^\d{7}$/;
  my ($v) = $self->_redes_vinculo;
  $self->render(json => { error => 'Esta rede não é de um vínculo ativo da sua conta.' }, status => 403), return
    unless grep { $_->{tp_dependencia} == $dep && $_->{co_municipio} == $mun } @$v;
  my $inep = $in->{cod_inep};
  if (defined $inep) {
    my $e = ($inep =~ /^\d{8}$/) && $self->instantiate_model(model => 'Pesquisa')->rede_escola($self->stash('gestor')->{id}, $inep);
    $self->render(json => { error => 'Esta escola não é desta rede.' }, status => 403), return
      unless $e && $e->{tp_dependencia} == $dep && $e->{co_municipio} == $mun;
  }
  return ($in, 0 + $dep, 0 + $mun, defined $inep ? 0 + $inep : undef);
}

sub _mural_painel_json ($self) {
  my $pm = $self->instantiate_model(model => 'Pesquisa');
  my $gid = $self->stash('gestor')->{id};
  my $dbh = $self->app->schema->storage->dbh;
  my $p = EduMaps::Model::Mural::Rede->painel($dbh, $pm->rede_vinculos_ativos($gid), $pm->rede_escolas($gid));
  # #980 (PZ-05, PZ-08, PZ-02): as redes sociais permitidas, as imagens de cada
  # escola (inclusive a retirada) e os pedidos de retirada abertos.
  require EduMaps::Model::Mural::Identidade;
  my $ID = 'EduMaps::Model::Mural::Identidade';
  $_->{redes_sociais} = $ID->redes_permitidas($dbh, $_->{tp_dependencia}, $_->{co_municipio}) for @{ $p->{redes} };
  $p->{redes_sociais_def} = $ID->redes_def;
  $_->{galeria_permitida} = ($ID->galeria_permitida($dbh, $_->{tp_dependencia}, $_->{co_municipio}) ? \1 : \0) for @{ $p->{redes} };
  # #985 (PE-03): a fila primeiro (fora do ar ou com pedido aberto), com a
  # escola; as demais imagens, por escola e sob demanda (mural_escola_imagens).
  my @ineps = map { $_->{cod_inep} } @{ $p->{escolas} };
  my %nome = map { ($_->{cod_inep} => $_->{nome}) } @{ $p->{escolas} };
  my $fila = $ID->fila_rede($dbh, \@ineps);
  $_->{escola} = $nome{ $_->{cod_inep} } for @$fila;
  $p->{fila} = $fila;
  my $n = $ID->contagem_rede($dbh, \@ineps);
  $_->{imagens} = $n->{ $_->{cod_inep} } // { imagens => 0, na_fila => 0 } for @{ $p->{escolas} };
  $p->{totais}{pedidos_retirada} = List::Util::sum0(map { scalar @{ $_->{pedidos} } } @$fila);
  # #984 (PE-01): as imagens revisadas que seguem no ar com pedido na fila
  $p->{totais}{imagens_na_fila} = scalar grep { !$_->{retirada} && @{ $_->{pedidos} } } @$fila;
  return $p;
}

# #980: as redes sociais que as escolas da rede podem ligar no Mural.
sub mural_redes_sociais ($self) {
  my ($in, $dep, $mun) = $self->_mural_rede_corpo or return;
  require EduMaps::Model::Mural::Identidade;
  $self->_mural_resposta(EduMaps::Model::Mural::Identidade->definir_redes(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun, $in->{redes}));
}

# #981: se as escolas da rede podem ter a galeria no Mural ({ permitida }).
sub mural_galeria ($self) {
  my ($in, $dep, $mun) = $self->_mural_rede_corpo or return;
  require EduMaps::Model::Mural::Identidade;
  my $p = $in->{permitida};
  $p = (ref $p ? $$p : $p) if defined $p;
  $self->_mural_resposta(EduMaps::Model::Mural::Identidade->definir_galeria(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun, $p));
}

# #980: a imagem de uma escola da rede (para a rede ver, inclusive retirada).
sub mural_imagem ($self) {
  require EduMaps::Model::Mural::Identidade;
  require EduMaps::Controller::GestorMural;
  my $dbh = $self->app->schema->storage->dbh;
  my ($inep) = $dbh->selectrow_array(q{SELECT cod_inep FROM clean.mural_imagens WHERE id = ? AND removida_em IS NULL}, undef, $self->param('id'));
  my $e = $inep && $self->instantiate_model(model => 'Pesquisa')->rede_escola($self->stash('gestor')->{id}, $inep);
  return $self->render(json => { error => 'Imagem não encontrada nas escolas da sua rede.' }, status => 404) unless $e;
  my $r = EduMaps::Model::Mural::Identidade->imagem($dbh, $inep, $self->param('id'));
  my $abs = ($self->app->config->{upload_dir} // './var/uploads') . "/$r->{caminho}";
  return $self->render(json => { error => 'Imagem não encontrada.' }, status => 404) unless -f $abs;
  EduMaps::Controller::GestorMural::_servir_imagem($self, $abs, $r->{mime}, 'private, no-store');
}

# #980 (PZ-02): a rede retira (com o motivo) ou repõe uma imagem de uma escola
# da rede. Corpo: { tp_dependencia, co_municipio, cod_inep, motivo? }.
sub mural_imagem_retirar ($self) {
  my ($in, $dep, $mun, $inep) = $self->_mural_rede_corpo or return;
  return $self->render(json => { error => 'Informe a escola (cod_inep).' }, status => 400) unless defined $inep;
  require EduMaps::Model::Mural::Identidade;
  $self->_mural_resposta(EduMaps::Model::Mural::Identidade->retirar_rede(
    $self->app->schema->storage->dbh, $inep, $self->param('id'), $in->{motivo}, $self->stash('gestor')->{id}));
}

sub mural_imagem_repor ($self) {
  my ($in, $dep, $mun, $inep) = $self->_mural_rede_corpo or return;
  return $self->render(json => { error => 'Informe a escola (cod_inep).' }, status => 400) unless defined $inep;
  require EduMaps::Model::Mural::Identidade;
  $self->_mural_resposta(EduMaps::Model::Mural::Identidade->repor_rede(
    $self->app->schema->storage->dbh, $inep, $self->param('id'), $self->stash('gestor')->{id}));
}

sub mural ($self) { $self->render(json => $self->_mural_painel_json) }

# #985 (PE-03): as imagens de uma escola da rede, sob demanda.
sub mural_escola_imagens ($self) {
  my $inep = $self->param('cod_inep');
  my $e = $self->instantiate_model(model => 'Pesquisa')->rede_escola($self->stash('gestor')->{id}, $inep);
  return $self->render(json => { error => 'Esta escola não é de uma rede da sua conta.' }, status => 403) unless $e;
  require EduMaps::Model::Mural::Identidade;
  $self->render(json => { cod_inep => 0 + $inep,
    imagens => EduMaps::Model::Mural::Identidade->escola_rede($self->app->schema->storage->dbh, $inep) });
}

# #1004 (GM-03): os pedidos de retirada do ano, em totais da rede, para o
# documento "para o conselho". ?ano=AAAA (padrão: o ano corrente).
sub mural_retiradas ($self) {
  require EduMaps::Model::Mural::Identidade;
  my $ano = $self->param('ano') // (localtime)[5] + 1900;
  return $self->render(json => { error => 'Ano inválido (AAAA).' }, status => 400) unless $ano =~ /^20\d\d$/;
  my $esc = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => EduMaps::Model::Mural::Identidade->retiradas_ano($self->app->schema->storage->dbh,
    [ map { $_->{cod_inep} } @$esc ], $ano));
}

sub mural_feed ($self) {
  my $esc = $self->instantiate_model(model => 'Pesquisa')->rede_escolas($self->stash('gestor')->{id});
  $self->render(json => EduMaps::Model::Mural::Rede->territorio($self->app->schema->storage->dbh, $esc, $self->param('pagina')));
}

sub _mural_resposta ($self, $err) {
  return $self->render(json => { error => $err->[1] }, status => $err->[0]) if $err;
  $self->render(json => $self->_mural_painel_json);
}

sub mural_suspender ($self) {
  my ($in, $dep, $mun, $inep) = $self->_mural_rede_corpo or return;
  $self->_mural_resposta(EduMaps::Model::Mural::Rede->suspender(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun, $inep, $in->{motivo}));
}

sub mural_retomar ($self) {
  my ($in, $dep, $mun, $inep) = $self->_mural_rede_corpo or return;
  $self->_mural_resposta(EduMaps::Model::Mural::Rede->retomar(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun, $inep));
}

sub mural_periodo ($self) {
  my ($in, $dep, $mun) = $self->_mural_rede_corpo or return;
  $self->_mural_resposta(EduMaps::Model::Mural::Rede->periodo_definir(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun, @{$in}{qw(inicio fim)}));
}

sub mural_periodo_cancelar ($self) {
  my ($in, $dep, $mun) = $self->_mural_rede_corpo or return;
  $self->_mural_resposta(EduMaps::Model::Mural::Rede->periodo_cancelar(
    $self->app->schema->storage->dbh, $self->stash('gestor')->{id}, $dep, $mun));
}

1;
