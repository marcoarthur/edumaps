package EduMaps::Controller::GestorManutencao;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Scalar::Util qw(blessed looks_like_number);
use EduMaps::Model::Manutencao;

# #718 (épico #712): o plano de manutenção da escola.
# Sessão do gestor + posse do cod_inep (outra escola: 403).
#
#   GET  .../manutencao              sincroniza (Censo e inventário) e lista
#   POST .../manutencao              necessidade informada pelo gestor
#   PUT  .../manutencao/:id          custo, fonte, descrição (só a do gestor), descartar/reabrir
#   POST .../manutencao/:id/acao     { plano_id, prazo? } -> ação no plano de gestão

my $M = 'EduMaps::Model::Manutencao';
my @FONTES = qw(pdde fundeb proprio parceria outro);

sub _dbh($self) { $self->app->schema->storage->dbh }

sub _erro($self, $status, $msg) { $self->render(json => { error => $msg }, status => $status); return undef }

# Valida e normaliza os campos (só os presentes).
sub _campos($self, $in, $criando) {
  return $self->_erro(400, 'Corpo JSON inválido') unless ref $in eq 'HASH';
  my %o;
  if (exists $in->{descricao} || $criando) {
    my $d = $in->{descricao} // '';
    $d =~ s/^\s+|\s+$//g;
    return $self->_erro(400, 'Descreva a necessidade (até 300 caracteres).') unless length $d && length $d <= 300;
    $o{descricao} = $d;
  }
  if (exists $in->{categoria} || $criando) {
    my $c = $in->{categoria} // 'essencial';
    return $self->_erro(400, 'Categoria: essencial ou desejavel.') unless $c =~ /^(essencial|desejavel)$/;
    $o{categoria} = $c;
  }
  if (exists $in->{custo_estimado}) {
    my $v = $in->{custo_estimado};
    if (defined $v && $v ne '') {
      $v =~ s/\.//g, $v =~ s/,/./ if $v =~ /,/;
      return $self->_erro(400, 'Custo: um valor em reais, sem sinal negativo.') unless looks_like_number($v) && $v >= 0;
      $o{custo_estimado} = 0 + $v;
    }
    else { $o{custo_estimado} = undef }
  }
  if (exists $in->{fonte_recurso}) {
    my $f = $in->{fonte_recurso};
    $f = undef if defined $f && $f eq '';
    return $self->_erro(400, 'Fonte: ' . join(', ', @FONTES) . '.') if defined $f && !grep { $_ eq $f } @FONTES;
    $o{fonte_recurso} = $f;
  }
  if (exists $in->{natureza}) {
    my $n = $in->{natureza};
    $n = undef if defined $n && $n eq '';
    return $self->_erro(400, 'Natureza: custeio ou capital.') if defined $n && $n !~ /^(custeio|capital)$/;
    $o{natureza} = $n;
  }
  if (exists $in->{descartar}) {
    $o{descartar} = $in->{descartar} ? 1 : 0;
    if ($o{descartar}) {
      my $m = $in->{motivo_descarte} // '';
      $m =~ s/^\s+|\s+$//g;
      return $self->_erro(400, 'Diga por que não se aplica (até 300 caracteres).') unless length $m && length $m <= 300;
      $o{motivo_descarte} = $m;
    }
  }
  return \%o;
}

sub listar($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => $M->listar($self->_dbh, $self->param('cod_inep')));
}

sub criar($self) {
  return unless $self->_gestor_inep_ok;
  my $c = $self->_campos($self->req->json, 1) // return;
  $self->render(json => $M->criar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $c), status => 201);
}

sub atualizar($self) {
  return unless $self->_gestor_inep_ok;
  my $c = $self->_campos($self->req->json, 0) // return;
  my $n = $M->atualizar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $self->param('id'), $c)
    // return $self->_erro(404, 'Necessidade não encontrada nesta escola.');
  $self->render(json => $n);
}

sub virar_acao($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->_erro(400, 'Escolha o plano.') unless ref $in eq 'HASH' && ($in->{plano_id} // '') =~ /^\d{1,18}$/;
  my $prazo = $in->{prazo};
  $prazo = undef if defined $prazo && $prazo eq '';
  return $self->_erro(400, 'Prazo: AAAA-MM-DD.') if defined $prazo && $prazo !~ /^\d{4}-\d{2}-\d{2}$/;
  my $out = eval {
    $M->virar_acao($self->_dbh, $self->model('Gestor'), $self->param('cod_inep'), $self->stash('gestor')->{id},
      $self->param('id'), $in->{plano_id}, $prazo);
  };
  if (my $err = $@) {
    return $self->_erro($err->{status}, $err->{error}) if ref $err eq 'HASH';
    return $self->_erro($err->status, $err->mensagem) if blessed $err && $err->isa('EduMaps::Roles::Business::Gestor::Planos::Erro');
    $self->app->log->error("GestorManutencao: $err");
    return $self->_erro(500, 'Não foi possível criar a ação. Tente novamente.');
  }
  return $self->_erro(404, 'Necessidade não encontrada nesta escola.') unless $out;
  $self->render(json => $out, status => 201);
}

1;
