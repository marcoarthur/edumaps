package EduMaps::Controller::GestorAutoavaliacao;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Scalar::Util qw(blessed);
use EduMaps::Model::Autoavaliacao;
use EduMaps::Roles::Business::Gestor::Planos ();

# #1033 (rodada OP, OP-07): a autoavaliação da escola pelo Indique.
#   GET  .../:cod_inep/autoavaliacao                       → { ano_atual, catalogo, anos }
#   GET  .../:cod_inep/autoavaliacao/:ano                  → o registro do ano
#   PUT  .../:cod_inep/autoavaliacao/:ano                  grava (o concluído é só leitura)
#   POST .../:cod_inep/autoavaliacao/:ano/concluir         | .../reabrir
#   POST .../:cod_inep/autoavaliacao/:ano/levar-ao-plano   { prioridades?: [id], plano_id? | novo: 1 }
# A escola registra o que o coletivo decidiu; o EduMaps não calcula cor.

my $M = 'EduMaps::Model::Autoavaliacao';
my $P = 'EduMaps::Roles::Business::Gestor::Planos';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _erro($self, $err) { $self->render(json => { error => $err->[1] }, status => $err->[0]) }

sub _ano_ok($self) {
  return 1 if $M->ano_valido($self->_dbh, $self->param('ano'));
  $self->render(json => { error => 'Ano inválido: de até 10 anos atrás até o atual.' }, status => 400);
  return 0;
}

sub lista($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => $M->escola($self->_dbh, $self->param('cod_inep')));
}

sub ver($self) {
  return unless $self->_gestor_inep_ok && $self->_ano_ok;
  $self->render(json => { catalogo => $M->catalogo, %{ $M->detalhe($self->_dbh, $self->param('cod_inep'), $self->param('ano')) } });
}

sub salvar($self) {
  return unless $self->_gestor_inep_ok && $self->_ano_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Envie o registro em JSON.' }, status => 400) unless ref $in eq 'HASH';
  my ($ok, $err) = $M->salvar($self->_dbh, $self->stash('gestor')->{id}, $self->param('cod_inep'), $self->param('ano'), $in);
  return $self->_erro($err) unless $ok;
  $self->render(json => $M->detalhe($self->_dbh, $self->param('cod_inep'), $self->param('ano')));
}

sub concluir($self) {
  return unless $self->_gestor_inep_ok && $self->_ano_ok;
  my ($ok, $err) = $M->concluir($self->_dbh, $self->stash('gestor')->{id}, $self->param('cod_inep'), $self->param('ano'));
  return $self->_erro($err) unless $ok;
  $self->render(json => $M->detalhe($self->_dbh, $self->param('cod_inep'), $self->param('ano')));
}

sub reabrir($self) {
  return unless $self->_gestor_inep_ok && $self->_ano_ok;
  my ($ok, $err) = $M->reabrir($self->_dbh, $self->param('cod_inep'), $self->param('ano'));
  return $self->_erro($err) unless $ok;
  $self->render(json => $M->detalhe($self->_dbh, $self->param('cod_inep'), $self->param('ano')));
}

# Cada prioridade vira um objetivo do plano escolhido (rascunho ou vigente)
# ou de um plano de ação novo. Tudo numa transação: o vínculo e o objetivo.
sub levar_ao_plano($self) {
  return unless $self->_gestor_inep_ok && $self->_ano_ok;
  my $in = $self->req->json // {};
  return $self->render(json => { error => 'Envie o pedido em JSON.' }, status => 400) unless ref $in eq 'HASH';
  my ($inep, $ano, $gid) = ($self->param('cod_inep'), 0 + $self->param('ano'), $self->stash('gestor')->{id});
  my $ids = ref $in->{prioridades} eq 'ARRAY' ? [ grep { /^\d{1,18}$/ } @{ $in->{prioridades} } ] : [];
  my ($prs, $err) = $M->prioridades_para_levar($self->_dbh, $inep, $ano, $ids);
  return $self->_erro($err) unless $prs;
  my $plano_id = $in->{plano_id};
  return $self->render(json => { error => 'Escolha o plano ou peça um plano novo.' }, status => 400)
    unless $in->{novo} || (defined $plano_id && $plano_id =~ /^\d{1,18}$/);
  my $model = $self->model('Gestor');
  my $out = eval {
    my $levadas = 0;
    $self->app->schema->txn_do(sub {
      if ($in->{novo}) {
        my $p = $model->plano_criar($inep, $gid, { tipo => 'acao', titulo => "Plano de ação da autoavaliação $ano",
          descricao => "As prioridades da autoavaliação participativa de $ano, pelos Indicadores da Qualidade na Educação (Indique).",
          situacao => 'rascunho' });
        $plano_id = $p->{id};
      }
      for my $p (@$prs) {
        my $o = $model->objetivo_criar($inep, $gid, $plano_id, { titulo => $p->{problema}, descricao => $p->{descricao} });
        $M->marcar_levada($self->_dbh, $p->{id}, $o->{id});
        $levadas++;
      }
    });
    { plano_id => 0 + $plano_id, levadas => $levadas };
  };
  if (my $e = $@) {
    return $self->render(json => { error => $e->mensagem }, status => $e->status) if blessed $e && $e->isa("${P}::Erro");
    $self->app->log->error("GestorAutoavaliacao: $e");
    return $self->render(json => { error => 'Não foi possível levar as prioridades ao plano. Tente novamente.' }, status => 500);
  }
  $self->render(json => $out);
}

1;
